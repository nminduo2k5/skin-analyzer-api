import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_config.dart';
import '../app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class _InfoSection extends StatelessWidget {
  final IconData? icon;
  final Widget? leading;
  final String title;
  final String body;

  const _InfoSection({
    this.icon,
    this.leading,
    required this.title,
    required this.body,
  }) : assert(icon != null || leading != null);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: WhiteCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            leading ?? IconBadge(icon: icon!, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    body,
                    style: const TextStyle(color: AppColors.muted, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Quyền riêng tư và quản lý dữ liệu.
///
/// LƯU Ý TRƯỚC KHI PHÁT HÀNH: nội dung dưới đây mô tả đúng cách ứng dụng và
/// máy chủ hiện tại hoạt động, nhưng chưa phải chính sách pháp lý. Bộ phận
/// pháp chế cần duyệt và bổ sung thông tin liên hệ của công ty.
class PrivacyInfoScreen extends StatelessWidget {
  /// Hiện các nút xoá dữ liệu (khi mở từ tab Tài khoản).
  final bool showDataControls;

  const PrivacyInfoScreen({super.key, this.showDataControls = false});

  Future<void> _deleteHistory(BuildContext context) async {
    final scope = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await confirmDestructive(
      context,
      title: 'Xoá toàn bộ lịch sử?',
      message: scope.account.isSignedIn
          ? 'Tất cả ảnh và kết quả phân tích trên máy, cùng bản sao lưu trên '
                'tài khoản, sẽ bị xoá vĩnh viễn.'
          : 'Tất cả ảnh và kết quả phân tích lưu trên máy sẽ bị xoá vĩnh viễn.',
      confirmLabel: 'Xoá lịch sử',
    );
    if (!ok) return;
    await scope.history.clear();
    messenger.showSnackBar(
      const SnackBar(content: Text('Đã xoá toàn bộ lịch sử phân tích')),
    );
  }

  Future<void> _deleteEverything(BuildContext context) async {
    final scope = AppScope.of(context);
    final navigator = Navigator.of(context);
    final ok = await confirmDestructive(
      context,
      title: 'Xoá mọi dữ liệu và rút lại đồng ý?',
      message:
          'Lịch sử, ảnh và hồ sơ của bạn sẽ bị xoá vĩnh viễn, kể cả bản sao '
          'lưu trên tài khoản, và bạn sẽ được đăng xuất. Ứng dụng sẽ quay về '
          'màn hình chào mừng. Muốn xoá hẳn tài khoản, dùng "Xoá tài khoản" ở '
          'tab Tài khoản.',
      confirmLabel: 'Xoá tất cả',
    );
    if (!ok) return;
    await scope.history.clear();
    if (scope.account.isSignedIn) {
      try {
        await scope.account.sync();
      } catch (_) {
        // Không có mạng: vẫn xoá trên máy và đăng xuất.
      }
      await scope.account.logout();
    }
    navigator.popUntil((route) => route.isFirst);
    await scope.prefs.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quyền riêng tư & dữ liệu')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _InfoSection(
            icon: LucideIcons.cloud,
            title: 'Ảnh được xử lý ở đâu',
            body:
                'Khi bạn bấm "Phân tích ngay", ảnh được gửi qua kết nối mạng '
                'tới máy chủ phân tích. Máy chủ xử lý ảnh trong bộ nhớ để tạo '
                'kết quả và không lưu lại ảnh sau khi trả kết quả.',
          ),
          const _InfoSection(
            icon: LucideIcons.lock,
            title: 'Dữ liệu lưu trên thiết bị',
            body:
                'Ảnh gốc, ảnh đã đánh dấu, điểm số và hồ sơ (tên, loại da, năm '
                'sinh) được lưu trong bộ nhớ riêng của ứng dụng trên máy bạn. '
                'Gỡ ứng dụng sẽ xoá toàn bộ dữ liệu này.',
          ),
          const _InfoSection(
            icon: LucideIcons.user,
            title: 'Tài khoản (không bắt buộc)',
            body:
                'Nếu bạn đăng nhập, máy chủ của iClever lưu email, mật khẩu đã '
                'mã hoá một chiều, hồ sơ và kết quả phân tích (điểm, loại vấn '
                'đề, số vùng, thời gian) để sao lưu và đồng bộ giữa các máy. '
                'Đăng nhập bằng Google thì chỉ nhận email, tên và mã tài khoản '
                'Google, không nhận mật khẩu Google. '
                'Ảnh khuôn mặt không bao giờ được tải lên tài khoản. Bạn có thể '
                'xoá tài khoản cùng toàn bộ dữ liệu này bất cứ lúc nào ở tab '
                'Tài khoản.',
          ),
          const _InfoSection(
            icon: LucideIcons.camera,
            title: 'Quyền truy cập',
            body:
                'Ứng dụng chỉ mở máy ảnh hoặc thư viện ảnh khi bạn chủ động '
                'chọn chụp hoặc chọn ảnh, và chỉ nhận đúng tấm ảnh bạn chọn. '
                'Ứng dụng chỉ ghi vào thư viện ảnh khi bạn bấm "Lưu ảnh"; ảnh '
                'đã lưu ra thư viện không bị xoá khi xoá lịch sử hay gỡ ứng dụng.',
          ),
          const _InfoSection(
            icon: LucideIcons.stethoscope,
            title: 'Giới hạn của kết quả',
            body: MedicalDisclaimer.text,
          ),
          if (showDataControls) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _deleteHistory(context),
              icon: const Icon(LucideIcons.trash2, size: 18),
              label: const Text('Xoá toàn bộ lịch sử phân tích'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _deleteEverything(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
              ),
              icon: const Icon(LucideIcons.shield, size: 18),
              label: const Text('Xoá mọi dữ liệu và rút lại đồng ý'),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

class PhotoGuideScreen extends StatelessWidget {
  const PhotoGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hướng dẫn chụp ảnh')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _InfoSection(
            icon: LucideIcons.sun,
            title: 'Ánh sáng tự nhiên, đều',
            body:
                'Đứng đối diện cửa sổ hoặc nơi sáng đều. Tránh nắng gắt, đèn '
                'vàng, bóng đổ trên mặt và không dùng đèn flash.',
          ),
          _InfoSection(
            icon: LucideIcons.scanFace,
            title: 'Mặt chiếm phần lớn khung hình',
            body:
                'Giữ máy cách mặt khoảng một gang tay rưỡi, nhìn thẳng, để '
                'toàn bộ khuôn mặt nằm trong ảnh và nét.',
          ),
          _InfoSection(
            icon: LucideIcons.droplet,
            title: 'Da mộc, sạch',
            body:
                'Rửa mặt, không trang điểm, tháo kính và vén tóc khỏi trán, má '
                'để AI nhìn rõ bề mặt da.',
          ),
          _InfoSection(
            icon: LucideIcons.imageOff,
            title: 'Không dùng bộ lọc',
            body:
                'Tắt chế độ làm đẹp và bộ lọc của máy ảnh; ảnh đã chỉnh sửa sẽ '
                'cho kết quả sai lệch.',
          ),
          _InfoSection(
            icon: LucideIcons.history,
            title: 'Chụp giống nhau mỗi lần',
            body:
                'Để so sánh theo thời gian có ý nghĩa, hãy chụp cùng vị trí, '
                'cùng thời điểm trong ngày và cùng điều kiện ánh sáng.',
          ),
        ],
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Về ứng dụng')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _InfoSection(
            leading: AppLogo(size: 40),
            title: AppConfig.appName,
            body:
                'Ứng dụng dùng mô hình thị giác máy tính để phát hiện và đếm '
                'các vùng da có dấu hiệu: da sạm, đồi mồi, lão hóa, lỗ chân '
                'lông to, mao mạch, mụn trứng cá, nám và tàn nhang.',
          ),
          _InfoSection(
            icon: LucideIcons.barChart3,
            title: 'Điểm da được tính thế nào',
            body:
                'Điểm bắt đầu từ 100 và giảm dần theo số vùng được phát hiện '
                'trong ảnh. Điểm phụ thuộc vào ánh sáng và góc chụp, nên hãy '
                'so sánh giữa các ảnh chụp trong điều kiện giống nhau.',
          ),
          _InfoSection(
            icon: LucideIcons.building,
            title: 'Nhà phát triển',
            body: '${AppConfig.companyName}\n${AppConfig.companyWebsite}',
          ),
          _InfoSection(
            icon: LucideIcons.stethoscope,
            title: 'Không phải thiết bị y tế',
            body:
                '${MedicalDisclaimer.text} Nếu bạn lo lắng về một vùng da, '
                'hoặc thấy nốt, đốm thay đổi nhanh, hãy đi khám.',
          ),
        ],
      ),
    );
  }
}
