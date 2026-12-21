import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_config.dart';
import '../app_scope.dart';
import '../l10n/l10n.dart';
import '../models/analysis_history.dart';
import '../services/image_store.dart';
import '../services/license_service.dart';
import '../services/skin_api_client.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'license_screen.dart';
import 'result_screen.dart';

/// Chọn ảnh, xem trước và gửi đi phân tích.
class CameraAnalysisScreen extends StatefulWidget {
  /// Nếu có, mở ngay máy ảnh hoặc thư viện khi vào màn hình.
  final ImageSource? initialSource;

  const CameraAnalysisScreen({super.key, this.initialSource});

  static Future<void> open(BuildContext context, {ImageSource? initialSource}) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CameraAnalysisScreen(initialSource: initialSource),
      ),
    );
  }

  @override
  State<CameraAnalysisScreen> createState() => _CameraAnalysisScreenState();
}

class _CameraAnalysisScreenState extends State<CameraAnalysisScreen> {
  final ImagePicker _picker = ImagePicker();
  Uint8List? _imageBytes;
  bool _isPicking = false;
  bool _isAnalyzing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final source = widget.initialSource;
    if (source != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _pickImage(source));
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_isPicking || _isAnalyzing) return;
    _isPicking = true;
    try {
      final image = await _picker.pickImage(
        source: source,
        maxWidth: AppConfig.maxImageSide,
        maxHeight: AppConfig.maxImageSide,
        imageQuality: 88,
        preferredCameraDevice: CameraDevice.front,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _imageBytes = bytes;
        _error = null;
      });
    } on PlatformException catch (e) {
      if (!mounted) return;
      final denied = e.code.contains('denied');
      final l10n = context.l10n;
      final sourceName = source == ImageSource.camera
          ? l10n.cameraSourceCamera
          : l10n.cameraSourceGallery;
      setState(() {
        _error = denied
            ? l10n.cameraPermissionDenied(sourceName)
            : l10n.cameraOpenFailed(sourceName);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = context.l10n.cameraReadFailed);
    } finally {
      _isPicking = false;
    }
  }

  Future<void> _analyzeImage() async {
    final bytes = _imageBytes;
    if (bytes == null || _isAnalyzing) return;

    final scope = AppScope.of(context);
    final license = scope.license;
    // License iClever: chưa dùng thử/kích hoạt thì mở màn bản quyền trước.
    if (license.status == LicenseStatus.needsRefresh) {
      await license.onRejectedByServer();
      if (!mounted) return;
    }
    if (!license.canAnalyze) {
      final ok = await openLicenseScreen(context);
      if (!ok || !mounted) return;
    }

    setState(() {
      _isAnalyzing = true;
      _error = null;
    });

    try {
      final response = await scope.api.analyze(bytes);

      // Lưu ảnh vào kho của ứng dụng để lịch sử không phụ thuộc vào tệp tạm
      // của máy ảnh (hệ điều hành có thể xoá bất cứ lúc nào).
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final imagePath = await ImageStore.save('${stamp}_original.jpg', bytes);
      final annotated = response.annotatedImage;
      final annotatedPath = annotated == null
          ? ''
          : await ImageStore.save('${stamp}_annotated.jpg', annotated);

      final saved = await scope.history.add(
        AnalysisHistory(
          imagePath: imagePath,
          annotatedPath: annotatedPath,
          score: response.score,
          totalIssues: response.totalIssues,
          detections: response.detections,
          createdAt: DateTime.now(),
        ),
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ResultScreen(history: saved)),
      );
    } on ApiException catch (e) {
      debugPrint('Phân tích thất bại: $e');
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _error = e.userMessage;
      });
      // Máy chủ từ chối giấy phép (hết hạn, cần làm mới...): làm mới rồi mở
      // màn bản quyền để người dùng xử lý.
      if (e.kind == ApiErrorKind.license &&
          e.detail != 'license_unavailable' &&
          license.enabled) {
        await license.onRejectedByServer();
        if (!mounted) return;
        if (!license.canAnalyze) await openLicenseScreen(context);
      }
    } catch (e) {
      debugPrint('Lưu kết quả thất bại: $e');
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _error = context.l10n.cameraSaveFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _imageBytes;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.cameraTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WhiteCard(
                padding: const EdgeInsets.all(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: bytes != null
                      ? Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.memory(
                              bytes,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                              semanticLabel: l10n.cameraSelectedImageLabel,
                            ),
                            if (_isAnalyzing)
                              const Positioned.fill(child: _AnalyzingOverlay()),
                          ],
                        )
                      : const _EmptyPreview(),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                _ErrorBanner(message: _error!),
              ],
              const SizedBox(height: 16),
              if (bytes != null) ...[
                FilledButton.icon(
                  onPressed: _isAnalyzing ? null : _analyzeImage,
                  icon: const Icon(LucideIcons.sparkles, size: 18),
                  label: Text(
                    _isAnalyzing
                        ? l10n.cameraAnalyzing
                        : (_error != null
                              ? l10n.cameraRetry
                              : l10n.cameraAnalyzeNow),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  Expanded(
                    child: _sourceButton(
                      source: ImageSource.camera,
                      icon: LucideIcons.camera,
                      label: bytes == null
                          ? l10n.cameraTakePhoto
                          : l10n.cameraRetake,
                      filled: bytes == null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _sourceButton(
                      source: ImageSource.gallery,
                      icon: LucideIcons.image,
                      label: l10n.cameraGallery,
                      filled: false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const MedicalDisclaimer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sourceButton({
    required ImageSource source,
    required IconData icon,
    required String label,
    required bool filled,
  }) {
    final onPressed = _isAnalyzing ? null : () => _pickImage(source);
    final iconWidget = Icon(icon, size: 18);
    return filled
        ? FilledButton.icon(
            onPressed: onPressed,
            icon: iconWidget,
            label: Text(label),
          )
        : OutlinedButton.icon(
            onPressed: onPressed,
            icon: iconWidget,
            label: Text(label),
          );
  }
}

class _EmptyPreview extends StatelessWidget {
  const _EmptyPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      color: AppColors.background,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(LucideIcons.camera, size: 56, color: AppColors.faint),
          const SizedBox(height: 16),
          Text(
            context.l10n.cameraEmptyPreview,
            style: const TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _AnalyzingOverlay extends StatelessWidget {
  const _AnalyzingOverlay();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        color: const Color(0xB30B1220),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Colors.white),
            const SizedBox(height: 16),
            Text(
              context.l10n.cameraOverlayTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              context.l10n.cameraOverlayBody,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.danger.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              LucideIcons.alertTriangle,
              color: AppColors.danger,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: AppColors.danger, height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
