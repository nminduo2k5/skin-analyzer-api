import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @languageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo máy'**
  String get languageSystem;

  /// No description provided for @languageVietnamese.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVietnamese;

  /// No description provided for @languageEnglish.
  ///
  /// In vi, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @consentWelcome.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng đến với {appName}'**
  String consentWelcome(String appName);

  /// No description provided for @consentIntro.
  ///
  /// In vi, this message translates to:
  /// **'Chụp một tấm ảnh, AI sẽ đánh dấu các vấn đề da và giúp bạn theo dõi thay đổi theo thời gian.'**
  String get consentIntro;

  /// No description provided for @consentUploadTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh được gửi lên máy chủ để phân tích'**
  String get consentUploadTitle;

  /// No description provided for @consentUploadBody.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh bạn chọn sẽ được tải lên máy chủ của chúng tôi để AI xử lý và trả kết quả.'**
  String get consentUploadBody;

  /// No description provided for @consentLocalTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử chỉ lưu trên máy bạn'**
  String get consentLocalTitle;

  /// No description provided for @consentLocalBody.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh và kết quả các lần phân tích nằm trong bộ nhớ của ứng dụng. Bạn có thể xoá bất cứ lúc nào.'**
  String get consentLocalBody;

  /// No description provided for @consentNotMedicalTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không phải chẩn đoán y khoa'**
  String get consentNotMedicalTitle;

  /// No description provided for @consentPrivacyLink.
  ///
  /// In vi, this message translates to:
  /// **'Đọc chi tiết về quyền riêng tư'**
  String get consentPrivacyLink;

  /// No description provided for @consentAgree.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đồng ý gửi ảnh của mình lên máy chủ để phân tích và hiểu rằng kết quả chỉ mang tính tham khảo.'**
  String get consentAgree;

  /// No description provided for @consentStart.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get consentStart;

  /// No description provided for @shellHome.
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get shellHome;

  /// No description provided for @shellHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử'**
  String get shellHistory;

  /// No description provided for @shellScan.
  ///
  /// In vi, this message translates to:
  /// **'Soi da'**
  String get shellScan;

  /// No description provided for @shellProducts.
  ///
  /// In vi, this message translates to:
  /// **'Sản phẩm'**
  String get shellProducts;

  /// No description provided for @shellAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get shellAccount;

  /// No description provided for @commonStatTotal.
  ///
  /// In vi, this message translates to:
  /// **'Lần phân tích'**
  String get commonStatTotal;

  /// No description provided for @commonStatAverage.
  ///
  /// In vi, this message translates to:
  /// **'Điểm TB'**
  String get commonStatAverage;

  /// No description provided for @commonStatChange.
  ///
  /// In vi, this message translates to:
  /// **'So với lần trước'**
  String get commonStatChange;

  /// No description provided for @commonLogoLabel.
  ///
  /// In vi, this message translates to:
  /// **'Logo Clever Skincare'**
  String get commonLogoLabel;

  /// No description provided for @commonMedicalDisclaimer.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả do AI ước lượng từ ảnh, chỉ mang tính tham khảo và không thay thế chẩn đoán hay tư vấn của bác sĩ da liễu.'**
  String get commonMedicalDisclaimer;

  /// No description provided for @commonCancel.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ'**
  String get commonCancel;

  /// No description provided for @homeGreeting.
  ///
  /// In vi, this message translates to:
  /// **'Chào bạn'**
  String get homeGreeting;

  /// No description provided for @homeGreetingName.
  ///
  /// In vi, this message translates to:
  /// **'Chào {name}'**
  String homeGreetingName(String name);

  /// No description provided for @homeSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay làn da của bạn thế nào?'**
  String get homeSubtitle;

  /// No description provided for @homeShortcuts.
  ///
  /// In vi, this message translates to:
  /// **'Lối tắt'**
  String get homeShortcuts;

  /// No description provided for @homeShortcutHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử'**
  String get homeShortcutHistory;

  /// No description provided for @homeShortcutPhotoGuide.
  ///
  /// In vi, this message translates to:
  /// **'Cách chụp ảnh'**
  String get homeShortcutPhotoGuide;

  /// No description provided for @homeShortcutProducts.
  ///
  /// In vi, this message translates to:
  /// **'Sản phẩm'**
  String get homeShortcutProducts;

  /// No description provided for @homeShortcutAbout.
  ///
  /// In vi, this message translates to:
  /// **'Về ứng dụng'**
  String get homeShortcutAbout;

  /// No description provided for @homeRecent.
  ///
  /// In vi, this message translates to:
  /// **'Gần đây'**
  String get homeRecent;

  /// No description provided for @homeSeeAll.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả'**
  String get homeSeeAll;

  /// No description provided for @homeEmptyRecent.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lần phân tích nào.\nBấm \"Soi da ngay\" để bắt đầu.'**
  String get homeEmptyRecent;

  /// No description provided for @homeIntro.
  ///
  /// In vi, this message translates to:
  /// **'Chụp một tấm ảnh khuôn mặt để biết làn da của bạn đang cần chăm sóc ở đâu.'**
  String get homeIntro;

  /// No description provided for @homeNoIssues.
  ///
  /// In vi, this message translates to:
  /// **'Không thấy vấn đề nào'**
  String get homeNoIssues;

  /// No description provided for @homeAreasToCare.
  ///
  /// In vi, this message translates to:
  /// **'{count} vùng cần chăm sóc'**
  String homeAreasToCare(int count);

  /// No description provided for @homeLastScan.
  ///
  /// In vi, this message translates to:
  /// **'Lần soi gần nhất {when}'**
  String homeLastScan(String when);

  /// No description provided for @homeScoreUp.
  ///
  /// In vi, this message translates to:
  /// **'Tăng {count} điểm so với lần trước'**
  String homeScoreUp(int count);

  /// No description provided for @homeScoreDown.
  ///
  /// In vi, this message translates to:
  /// **'Giảm {count} điểm so với lần trước'**
  String homeScoreDown(int count);

  /// No description provided for @homeScanNow.
  ///
  /// In vi, this message translates to:
  /// **'Soi da ngay'**
  String get homeScanNow;

  /// No description provided for @homeTodayAt.
  ///
  /// In vi, this message translates to:
  /// **'hôm nay, {time}'**
  String homeTodayAt(String time);

  /// No description provided for @homeYesterdayAt.
  ///
  /// In vi, this message translates to:
  /// **'hôm qua, {time}'**
  String homeYesterdayAt(String time);

  /// No description provided for @homeRecentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phân tích da'**
  String get homeRecentTitle;

  /// No description provided for @homeAreaCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} vùng'**
  String homeAreaCount(int count);

  /// No description provided for @analyzeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phân tích da'**
  String get analyzeTitle;

  /// No description provided for @analyzePrompt.
  ///
  /// In vi, this message translates to:
  /// **'Chụp hoặc chọn một ảnh khuôn mặt rõ nét để bắt đầu phân tích'**
  String get analyzePrompt;

  /// No description provided for @analyzeTakePhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh'**
  String get analyzeTakePhoto;

  /// No description provided for @analyzePickGallery.
  ///
  /// In vi, this message translates to:
  /// **'Chọn từ thư viện'**
  String get analyzePickGallery;

  /// No description provided for @analyzeTipsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mẹo để kết quả chính xác'**
  String get analyzeTipsTitle;

  /// No description provided for @analyzeTipsBody.
  ///
  /// In vi, this message translates to:
  /// **'Chụp trong ánh sáng tự nhiên, da mộc, không dùng bộ lọc. Bấm để xem hướng dẫn đầy đủ.'**
  String get analyzeTipsBody;

  /// No description provided for @cameraTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phân tích da AI'**
  String get cameraTitle;

  /// No description provided for @cameraSourceCamera.
  ///
  /// In vi, this message translates to:
  /// **'máy ảnh'**
  String get cameraSourceCamera;

  /// No description provided for @cameraSourceGallery.
  ///
  /// In vi, this message translates to:
  /// **'thư viện ảnh'**
  String get cameraSourceGallery;

  /// No description provided for @cameraPermissionDenied.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng chưa được cấp quyền dùng {source}. Hãy bật quyền trong phần Cài đặt của điện thoại.'**
  String cameraPermissionDenied(String source);

  /// No description provided for @cameraOpenFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được {source}. Vui lòng thử lại.'**
  String cameraOpenFailed(String source);

  /// No description provided for @cameraReadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được ảnh. Vui lòng chọn ảnh khác.'**
  String get cameraReadFailed;

  /// No description provided for @cameraSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được kết quả phân tích. Vui lòng thử lại.'**
  String get cameraSaveFailed;

  /// No description provided for @cameraSelectedImageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh đã chọn để phân tích'**
  String get cameraSelectedImageLabel;

  /// No description provided for @cameraAnalyzing.
  ///
  /// In vi, this message translates to:
  /// **'Đang phân tích...'**
  String get cameraAnalyzing;

  /// No description provided for @cameraRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get cameraRetry;

  /// No description provided for @cameraAnalyzeNow.
  ///
  /// In vi, this message translates to:
  /// **'Phân tích ngay'**
  String get cameraAnalyzeNow;

  /// No description provided for @cameraTakePhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh'**
  String get cameraTakePhoto;

  /// No description provided for @cameraRetake.
  ///
  /// In vi, this message translates to:
  /// **'Chụp lại'**
  String get cameraRetake;

  /// No description provided for @cameraGallery.
  ///
  /// In vi, this message translates to:
  /// **'Thư viện'**
  String get cameraGallery;

  /// No description provided for @cameraEmptyPreview.
  ///
  /// In vi, this message translates to:
  /// **'Chụp hoặc chọn ảnh để phân tích'**
  String get cameraEmptyPreview;

  /// No description provided for @cameraOverlayTitle.
  ///
  /// In vi, this message translates to:
  /// **'AI đang phân tích ảnh của bạn'**
  String get cameraOverlayTitle;

  /// No description provided for @cameraOverlayBody.
  ///
  /// In vi, this message translates to:
  /// **'Thường mất vài giây, đôi khi đến một phút.'**
  String get cameraOverlayBody;

  /// No description provided for @resultSavedWeb.
  ///
  /// In vi, this message translates to:
  /// **'Đã tải ảnh xuống.'**
  String get resultSavedWeb;

  /// No description provided for @resultSavedAlbum.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu ảnh vào album \"{album}\".'**
  String resultSavedAlbum(String album);

  /// No description provided for @resultSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được ảnh. Vui lòng thử lại.'**
  String get resultSaveFailed;

  /// No description provided for @resultDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xoá kết quả này?'**
  String get resultDeleteTitle;

  /// No description provided for @resultDeleteMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh và kết quả của lần phân tích này sẽ bị xoá vĩnh viễn.'**
  String get resultDeleteMessage;

  /// No description provided for @resultDeleteConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get resultDeleteConfirm;

  /// No description provided for @resultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả phân tích'**
  String get resultTitle;

  /// No description provided for @resultSaveImageTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ảnh về máy'**
  String get resultSaveImageTooltip;

  /// No description provided for @resultDeleteTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Xoá kết quả này'**
  String get resultDeleteTooltip;

  /// No description provided for @resultAnnotatedSegment.
  ///
  /// In vi, this message translates to:
  /// **'Đã đánh dấu'**
  String get resultAnnotatedSegment;

  /// No description provided for @resultOriginalSegment.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh gốc'**
  String get resultOriginalSegment;

  /// No description provided for @resultSaveAnnotated.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ảnh đã đánh dấu'**
  String get resultSaveAnnotated;

  /// No description provided for @resultSaveOriginal.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ảnh gốc'**
  String get resultSaveOriginal;

  /// No description provided for @resultNoAreas.
  ///
  /// In vi, this message translates to:
  /// **'Không phát hiện vùng nào'**
  String get resultNoAreas;

  /// No description provided for @resultAreasDetected.
  ///
  /// In vi, this message translates to:
  /// **'{count} vùng được phát hiện'**
  String resultAreasDetected(int count);

  /// No description provided for @resultIssueTypes.
  ///
  /// In vi, this message translates to:
  /// **'{count} loại vấn đề • {when}'**
  String resultIssueTypes(int count, String when);

  /// No description provided for @resultNoIssuesBody.
  ///
  /// In vi, this message translates to:
  /// **'AI không tìm thấy vấn đề nào trong ảnh này. Nếu ảnh bị tối hoặc mờ, hãy thử chụp lại ở nơi đủ sáng.'**
  String get resultNoIssuesBody;

  /// No description provided for @resultDetailsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết phát hiện'**
  String get resultDetailsTitle;

  /// No description provided for @resultDetailsHint.
  ///
  /// In vi, this message translates to:
  /// **'Bấm vào từng mục để xem thói quen nên có, cách chăm sóc và sản phẩm gợi ý.'**
  String get resultDetailsHint;

  /// No description provided for @resultAnalyzeAnother.
  ///
  /// In vi, this message translates to:
  /// **'Phân tích ảnh khác'**
  String get resultAnalyzeAnother;

  /// No description provided for @resultImageOtherDevice.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh chỉ lưu trên máy đã chụp, không được sao lưu lên tài khoản'**
  String get resultImageOtherDevice;

  /// No description provided for @resultImageMissing.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh không còn trên thiết bị'**
  String get resultImageMissing;

  /// No description provided for @resultAreaCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} vùng'**
  String resultAreaCount(int count);

  /// No description provided for @resultHabitsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thói quen nên có'**
  String get resultHabitsTitle;

  /// No description provided for @resultDailyCareTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chăm sóc da mỗi ngày'**
  String get resultDailyCareTitle;

  /// No description provided for @resultSeeDoctorLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khi nào nên đi khám: '**
  String get resultSeeDoctorLabel;

  /// No description provided for @resultProductsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sản phẩm tham khảo'**
  String get resultProductsTitle;

  /// No description provided for @resultScoreSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Điểm da {score} trên 100, xếp loại {grade}'**
  String resultScoreSemantics(int score, String grade);

  /// No description provided for @historyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử'**
  String get historyTitle;

  /// No description provided for @historyLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được lịch sử phân tích.'**
  String get historyLoadError;

  /// No description provided for @historyRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get historyRetry;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lịch sử phân tích'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyBody.
  ///
  /// In vi, this message translates to:
  /// **'Sau mỗi lần phân tích, kết quả sẽ được lưu ở đây để bạn theo dõi làn da thay đổi theo thời gian.'**
  String get historyEmptyBody;

  /// No description provided for @historyEmptyAction.
  ///
  /// In vi, this message translates to:
  /// **'Phân tích lần đầu'**
  String get historyEmptyAction;

  /// No description provided for @historyTrendTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xu hướng điểm da'**
  String get historyTrendTitle;

  /// No description provided for @historyTrendRecent.
  ///
  /// In vi, this message translates to:
  /// **'{count} lần gần nhất'**
  String historyTrendRecent(int count);

  /// No description provided for @historyTrendSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Biểu đồ điểm da: từ {firstScore} điểm ngày {firstDate} đến {lastScore} điểm ngày {lastDate}'**
  String historyTrendSemantics(
    int firstScore,
    String firstDate,
    int lastScore,
    String lastDate,
  );

  /// No description provided for @historyCompareTitle.
  ///
  /// In vi, this message translates to:
  /// **'So sánh với lần trước'**
  String get historyCompareTitle;

  /// No description provided for @historyCompareNone.
  ///
  /// In vi, this message translates to:
  /// **'Cả hai lần đều không phát hiện vấn đề nào.'**
  String get historyCompareNone;

  /// No description provided for @historyDiffUnchanged.
  ///
  /// In vi, this message translates to:
  /// **'không đổi'**
  String get historyDiffUnchanged;

  /// No description provided for @historyDiffUp.
  ///
  /// In vi, this message translates to:
  /// **'tăng {count}'**
  String historyDiffUp(int count);

  /// No description provided for @historyDiffDown.
  ///
  /// In vi, this message translates to:
  /// **'giảm {count}'**
  String historyDiffDown(int count);

  /// No description provided for @historyCompareSemantics.
  ///
  /// In vi, this message translates to:
  /// **'{label}: {count} vùng, {change} so với lần trước'**
  String historyCompareSemantics(String label, int count, String change);

  /// No description provided for @historyAreaCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} vùng'**
  String historyAreaCount(int count);

  /// No description provided for @historyListTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử phân tích'**
  String get historyListTitle;

  /// No description provided for @historyListCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} lần'**
  String historyListCount(int count);

  /// No description provided for @historyRowSummary.
  ///
  /// In vi, this message translates to:
  /// **'{count} vùng • {time} • {grade}'**
  String historyRowSummary(int count, String time, String grade);

  /// No description provided for @productsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sản phẩm'**
  String get productsTitle;

  /// No description provided for @productsMatchedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phù hợp với kết quả của bạn'**
  String get productsMatchedTitle;

  /// No description provided for @productsAllTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả sản phẩm'**
  String get productsAllTitle;

  /// No description provided for @productsOthersTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sản phẩm khác'**
  String get productsOthersTitle;

  /// No description provided for @productsBasicCareTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chăm sóc cơ bản'**
  String get productsBasicCareTitle;

  /// No description provided for @productsForCondition.
  ///
  /// In vi, this message translates to:
  /// **'Cho {name}'**
  String productsForCondition(String name);

  /// No description provided for @productsBannerTitleMatched.
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý cho làn da của bạn'**
  String get productsBannerTitleMatched;

  /// No description provided for @productsBannerTitleDefault.
  ///
  /// In vi, this message translates to:
  /// **'Sản phẩm chăm sóc da'**
  String get productsBannerTitleDefault;

  /// No description provided for @productsBannerSubtitleNoAnalysis.
  ///
  /// In vi, this message translates to:
  /// **'Hãy phân tích da để nhận gợi ý phù hợp với bạn'**
  String get productsBannerSubtitleNoAnalysis;

  /// No description provided for @productsBannerSubtitleMatched.
  ///
  /// In vi, this message translates to:
  /// **'Dựa trên lần phân tích gần nhất của bạn'**
  String get productsBannerSubtitleMatched;

  /// No description provided for @productsBannerSubtitleNoIssues.
  ///
  /// In vi, this message translates to:
  /// **'Lần phân tích gần nhất không có vấn đề cần gợi ý riêng'**
  String get productsBannerSubtitleNoIssues;

  /// No description provided for @productsFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get productsFilterAll;

  /// No description provided for @productsFilterBasic.
  ///
  /// In vi, this message translates to:
  /// **'Cơ bản'**
  String get productsFilterBasic;

  /// No description provided for @productsNote.
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý tham khảo theo thành phần, Clever Skincare không nhận tiền từ các hãng này. Hãy thử trên một vùng da nhỏ trước khi dùng. {credit}'**
  String productsNote(String credit);

  /// No description provided for @authRegisteredSnack.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo tài khoản. Lịch sử của bạn sẽ được sao lưu.'**
  String get authRegisteredSnack;

  /// No description provided for @authSignedInSnack.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng nhập. Lịch sử của bạn sẽ được đồng bộ.'**
  String get authSignedInSnack;

  /// No description provided for @authGoogleSignedInSnack.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng nhập bằng Google. Lịch sử của bạn sẽ được đồng bộ.'**
  String get authGoogleSignedInSnack;

  /// No description provided for @authCreateAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản'**
  String get authCreateAccount;

  /// No description provided for @authSignIn.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get authSignIn;

  /// No description provided for @authIntro.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản giúp sao lưu kết quả phân tích và xem lại trên máy khác. Ảnh khuôn mặt không được tải lên, chỉ lưu trên máy này.'**
  String get authIntro;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục với Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên (không bắt buộc)'**
  String get authNameLabel;

  /// No description provided for @authEmailLabel.
  ///
  /// In vi, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authEmailInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Nhập email hợp lệ, ví dụ ten@gmail.com'**
  String get authEmailInvalid;

  /// No description provided for @authPasswordLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get authPasswordLabel;

  /// No description provided for @authPasswordHelper.
  ///
  /// In vi, this message translates to:
  /// **'Ít nhất 8 ký tự'**
  String get authPasswordHelper;

  /// No description provided for @authHidePassword.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn mật khẩu'**
  String get authHidePassword;

  /// No description provided for @authShowPassword.
  ///
  /// In vi, this message translates to:
  /// **'Hiện mật khẩu'**
  String get authShowPassword;

  /// No description provided for @authPasswordEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu'**
  String get authPasswordEmpty;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu cần ít nhất 8 ký tự'**
  String get authPasswordTooShort;

  /// No description provided for @authSwitchToSignIn.
  ///
  /// In vi, this message translates to:
  /// **'Đã có tài khoản? Đăng nhập'**
  String get authSwitchToSignIn;

  /// No description provided for @authSwitchToRegister.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản? Tạo tài khoản'**
  String get authSwitchToRegister;

  /// No description provided for @authForgotPassword.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu? Liên hệ bộ phận hỗ trợ của iClever để được cấp lại.'**
  String get authForgotPassword;

  /// No description provided for @authBackupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sao lưu lịch sử'**
  String get authBackupTitle;

  /// No description provided for @authBackupSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập để giữ kết quả khi đổi máy'**
  String get authBackupSubtitle;

  /// No description provided for @authSyncing.
  ///
  /// In vi, this message translates to:
  /// **'Đang đồng bộ...'**
  String get authSyncing;

  /// No description provided for @authNotSynced.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đồng bộ'**
  String get authNotSynced;

  /// No description provided for @authSyncedAt.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ lúc {time}'**
  String authSyncedAt(String time);

  /// No description provided for @authSyncNow.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ ngay'**
  String get authSyncNow;

  /// No description provided for @authChangePassword.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu'**
  String get authChangePassword;

  /// No description provided for @authSetPassword.
  ///
  /// In vi, this message translates to:
  /// **'Đặt mật khẩu'**
  String get authSetPassword;

  /// No description provided for @authSignOut.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get authSignOut;

  /// No description provided for @authDeleteAccount.
  ///
  /// In vi, this message translates to:
  /// **'Xoá tài khoản'**
  String get authDeleteAccount;

  /// No description provided for @authSignedOutSnack.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng xuất. Lịch sử vẫn còn trên máy này.'**
  String get authSignedOutSnack;

  /// No description provided for @authCurrentPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại'**
  String get authCurrentPassword;

  /// No description provided for @authNewPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới (ít nhất 8 ký tự)'**
  String get authNewPassword;

  /// No description provided for @authSetPasswordMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang đăng nhập bằng Google. Đặt mật khẩu để có thể đăng nhập bằng email trên máy khác.'**
  String get authSetPasswordMessage;

  /// No description provided for @authPasswordChangedSnack.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi mật khẩu. Các máy khác đã được đăng xuất.'**
  String get authPasswordChangedSnack;

  /// No description provided for @authPasswordSetSnack.
  ///
  /// In vi, this message translates to:
  /// **'Đã đặt mật khẩu. Bạn có thể đăng nhập bằng email.'**
  String get authPasswordSetSnack;

  /// No description provided for @authDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xoá tài khoản?'**
  String get authDeleteTitle;

  /// No description provided for @authDeleteMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản và toàn bộ lịch sử đã sao lưu trên máy chủ sẽ bị xoá vĩnh viễn. Lịch sử trên máy này vẫn giữ nguyên.'**
  String get authDeleteMessage;

  /// No description provided for @authDeleteConfirmField.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu để xác nhận'**
  String get authDeleteConfirmField;

  /// No description provided for @authDeletedSnack.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá tài khoản và dữ liệu sao lưu.'**
  String get authDeletedSnack;

  /// No description provided for @authFillAllFields.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập đủ thông tin.'**
  String get authFillAllFields;

  /// No description provided for @authCancel.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ'**
  String get authCancel;

  /// No description provided for @authOrUseEmail.
  ///
  /// In vi, this message translates to:
  /// **'hoặc dùng email'**
  String get authOrUseEmail;

  /// No description provided for @accountTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get accountTitle;

  /// No description provided for @accountProfileFallback.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ của bạn'**
  String get accountProfileFallback;

  /// No description provided for @accountProfileHint.
  ///
  /// In vi, this message translates to:
  /// **'Bấm để thêm tên, loại da và năm sinh'**
  String get accountProfileHint;

  /// No description provided for @accountAge.
  ///
  /// In vi, this message translates to:
  /// **'{age} tuổi'**
  String accountAge(int age);

  /// No description provided for @accountStatAnalyses.
  ///
  /// In vi, this message translates to:
  /// **'Phân tích'**
  String get accountStatAnalyses;

  /// No description provided for @accountStatAverageScore.
  ///
  /// In vi, this message translates to:
  /// **'Điểm TB'**
  String get accountStatAverageScore;

  /// No description provided for @accountStatDaysUsed.
  ///
  /// In vi, this message translates to:
  /// **'Ngày dùng'**
  String get accountStatDaysUsed;

  /// No description provided for @accountMenuProfile.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cá nhân'**
  String get accountMenuProfile;

  /// No description provided for @accountMenuProfileSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tên, loại da, năm sinh'**
  String get accountMenuProfileSubtitle;

  /// No description provided for @accountMenuPrivacy.
  ///
  /// In vi, this message translates to:
  /// **'Quyền riêng tư & dữ liệu'**
  String get accountMenuPrivacy;

  /// No description provided for @accountMenuPrivacySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Cách ảnh được xử lý, xoá dữ liệu'**
  String get accountMenuPrivacySubtitle;

  /// No description provided for @accountMenuPhotoGuide.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn chụp ảnh'**
  String get accountMenuPhotoGuide;

  /// No description provided for @accountMenuPhotoGuideSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Để kết quả phân tích chính xác hơn'**
  String get accountMenuPhotoGuideSubtitle;

  /// No description provided for @accountMenuAbout.
  ///
  /// In vi, this message translates to:
  /// **'Về ứng dụng'**
  String get accountMenuAbout;

  /// No description provided for @accountMenuAboutSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Cách tính điểm và giới hạn của kết quả'**
  String get accountMenuAboutSubtitle;

  /// No description provided for @profileSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu hồ sơ'**
  String get profileSaved;

  /// No description provided for @profileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cá nhân'**
  String get profileTitle;

  /// No description provided for @profileNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên hiển thị'**
  String get profileNameLabel;

  /// No description provided for @profileNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Minh Anh'**
  String get profileNameHint;

  /// No description provided for @profileSkinTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Loại da'**
  String get profileSkinTypeLabel;

  /// No description provided for @profileBirthYearLabel.
  ///
  /// In vi, this message translates to:
  /// **'Năm sinh'**
  String get profileBirthYearLabel;

  /// No description provided for @profileBirthYearNone.
  ///
  /// In vi, this message translates to:
  /// **'Không chọn'**
  String get profileBirthYearNone;

  /// No description provided for @profilePrivacyNote.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin này chỉ được lưu trên máy của bạn và không được gửi đi đâu.'**
  String get profilePrivacyNote;

  /// No description provided for @profileSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get profileSave;

  /// No description provided for @infoPrivacyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền riêng tư & dữ liệu'**
  String get infoPrivacyTitle;

  /// No description provided for @infoDeleteHistoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xoá toàn bộ lịch sử?'**
  String get infoDeleteHistoryTitle;

  /// No description provided for @infoDeleteHistoryMessageSignedIn.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả ảnh và kết quả phân tích trên máy, cùng bản sao lưu trên tài khoản, sẽ bị xoá vĩnh viễn.'**
  String get infoDeleteHistoryMessageSignedIn;

  /// No description provided for @infoDeleteHistoryMessageLocal.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả ảnh và kết quả phân tích lưu trên máy sẽ bị xoá vĩnh viễn.'**
  String get infoDeleteHistoryMessageLocal;

  /// No description provided for @infoDeleteHistoryConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Xoá lịch sử'**
  String get infoDeleteHistoryConfirm;

  /// No description provided for @infoDeleteHistoryDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá toàn bộ lịch sử phân tích'**
  String get infoDeleteHistoryDone;

  /// No description provided for @infoDeleteAllTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xoá mọi dữ liệu và rút lại đồng ý?'**
  String get infoDeleteAllTitle;

  /// No description provided for @infoDeleteAllMessage.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử, ảnh và hồ sơ của bạn sẽ bị xoá vĩnh viễn, kể cả bản sao lưu trên tài khoản, và bạn sẽ được đăng xuất. Ứng dụng sẽ quay về màn hình chào mừng. Muốn xoá hẳn tài khoản, dùng \"Xoá tài khoản\" ở tab Tài khoản.'**
  String get infoDeleteAllMessage;

  /// No description provided for @infoDeleteAllConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Xoá tất cả'**
  String get infoDeleteAllConfirm;

  /// No description provided for @infoPrivacyProcessingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh được xử lý ở đâu'**
  String get infoPrivacyProcessingTitle;

  /// No description provided for @infoPrivacyProcessingBody.
  ///
  /// In vi, this message translates to:
  /// **'Khi bạn bấm \"Phân tích ngay\", ảnh được gửi qua kết nối mạng tới máy chủ phân tích. Máy chủ xử lý ảnh trong bộ nhớ để tạo kết quả và không lưu lại ảnh sau khi trả kết quả.'**
  String get infoPrivacyProcessingBody;

  /// No description provided for @infoPrivacyDeviceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu lưu trên thiết bị'**
  String get infoPrivacyDeviceTitle;

  /// No description provided for @infoPrivacyDeviceBody.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh gốc, ảnh đã đánh dấu, điểm số và hồ sơ (tên, loại da, năm sinh) được lưu trong bộ nhớ riêng của ứng dụng trên máy bạn. Gỡ ứng dụng sẽ xoá toàn bộ dữ liệu này.'**
  String get infoPrivacyDeviceBody;

  /// No description provided for @infoPrivacyAccountTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản (không bắt buộc)'**
  String get infoPrivacyAccountTitle;

  /// No description provided for @infoPrivacyAccountBody.
  ///
  /// In vi, this message translates to:
  /// **'Nếu bạn đăng nhập, máy chủ của iClever lưu email, mật khẩu đã mã hoá một chiều, hồ sơ và kết quả phân tích (điểm, loại vấn đề, số vùng, thời gian) để sao lưu và đồng bộ giữa các máy. Đăng nhập bằng Google thì chỉ nhận email, tên và mã tài khoản Google, không nhận mật khẩu Google. Ảnh khuôn mặt không bao giờ được tải lên tài khoản. Bạn có thể xoá tài khoản cùng toàn bộ dữ liệu này bất cứ lúc nào ở tab Tài khoản.'**
  String get infoPrivacyAccountBody;

  /// No description provided for @infoPrivacyPermissionsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền truy cập'**
  String get infoPrivacyPermissionsTitle;

  /// No description provided for @infoPrivacyPermissionsBody.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng chỉ mở máy ảnh hoặc thư viện ảnh khi bạn chủ động chọn chụp hoặc chọn ảnh, và chỉ nhận đúng tấm ảnh bạn chọn. Ứng dụng chỉ ghi vào thư viện ảnh khi bạn bấm \"Lưu ảnh\"; ảnh đã lưu ra thư viện không bị xoá khi xoá lịch sử hay gỡ ứng dụng.'**
  String get infoPrivacyPermissionsBody;

  /// No description provided for @infoPrivacyLimitsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giới hạn của kết quả'**
  String get infoPrivacyLimitsTitle;

  /// No description provided for @infoDeleteHistoryButton.
  ///
  /// In vi, this message translates to:
  /// **'Xoá toàn bộ lịch sử phân tích'**
  String get infoDeleteHistoryButton;

  /// No description provided for @infoDeleteAllButton.
  ///
  /// In vi, this message translates to:
  /// **'Xoá mọi dữ liệu và rút lại đồng ý'**
  String get infoDeleteAllButton;

  /// No description provided for @infoPhotoGuideTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn chụp ảnh'**
  String get infoPhotoGuideTitle;

  /// No description provided for @infoPhotoLightTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ánh sáng tự nhiên, đều'**
  String get infoPhotoLightTitle;

  /// No description provided for @infoPhotoLightBody.
  ///
  /// In vi, this message translates to:
  /// **'Đứng đối diện cửa sổ hoặc nơi sáng đều. Tránh nắng gắt, đèn vàng, bóng đổ trên mặt và không dùng đèn flash.'**
  String get infoPhotoLightBody;

  /// No description provided for @infoPhotoFramingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mặt chiếm phần lớn khung hình'**
  String get infoPhotoFramingTitle;

  /// No description provided for @infoPhotoFramingBody.
  ///
  /// In vi, this message translates to:
  /// **'Giữ máy cách mặt khoảng một gang tay rưỡi, nhìn thẳng, để toàn bộ khuôn mặt nằm trong ảnh và nét.'**
  String get infoPhotoFramingBody;

  /// No description provided for @infoPhotoBareSkinTitle.
  ///
  /// In vi, this message translates to:
  /// **'Da mộc, sạch'**
  String get infoPhotoBareSkinTitle;

  /// No description provided for @infoPhotoBareSkinBody.
  ///
  /// In vi, this message translates to:
  /// **'Rửa mặt, không trang điểm, tháo kính và vén tóc khỏi trán, má để AI nhìn rõ bề mặt da.'**
  String get infoPhotoBareSkinBody;

  /// No description provided for @infoPhotoNoFilterTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không dùng bộ lọc'**
  String get infoPhotoNoFilterTitle;

  /// No description provided for @infoPhotoNoFilterBody.
  ///
  /// In vi, this message translates to:
  /// **'Tắt chế độ làm đẹp và bộ lọc của máy ảnh; ảnh đã chỉnh sửa sẽ cho kết quả sai lệch.'**
  String get infoPhotoNoFilterBody;

  /// No description provided for @infoPhotoConsistentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chụp giống nhau mỗi lần'**
  String get infoPhotoConsistentTitle;

  /// No description provided for @infoPhotoConsistentBody.
  ///
  /// In vi, this message translates to:
  /// **'Để so sánh theo thời gian có ý nghĩa, hãy chụp cùng vị trí, cùng thời điểm trong ngày và cùng điều kiện ánh sáng.'**
  String get infoPhotoConsistentBody;

  /// No description provided for @infoAboutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Về ứng dụng'**
  String get infoAboutTitle;

  /// No description provided for @infoAboutAppBody.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng dùng mô hình thị giác máy tính để phát hiện và đếm các vùng da có dấu hiệu: da sạm, đồi mồi, lão hóa, lỗ chân lông to, mao mạch, mụn trứng cá, nám và tàn nhang.'**
  String get infoAboutAppBody;

  /// No description provided for @infoAboutScoreTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điểm da được tính thế nào'**
  String get infoAboutScoreTitle;

  /// No description provided for @infoAboutScoreBody.
  ///
  /// In vi, this message translates to:
  /// **'Điểm bắt đầu từ 100 và giảm dần theo số vùng được phát hiện trong ảnh. Điểm phụ thuộc vào ánh sáng và góc chụp, nên hãy so sánh giữa các ảnh chụp trong điều kiện giống nhau.'**
  String get infoAboutScoreBody;

  /// No description provided for @infoAboutDeveloperTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhà phát triển'**
  String get infoAboutDeveloperTitle;

  /// No description provided for @infoAboutNotMedicalTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không phải thiết bị y tế'**
  String get infoAboutNotMedicalTitle;

  /// No description provided for @infoAboutNotMedicalBody.
  ///
  /// In vi, this message translates to:
  /// **'{disclaimer} Nếu bạn lo lắng về một vùng da, hoặc thấy nốt, đốm thay đổi nhanh, hãy đi khám.'**
  String infoAboutNotMedicalBody(String disclaimer);

  /// No description provided for @licenseTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bản quyền'**
  String get licenseTitle;

  /// No description provided for @licenseIntro.
  ///
  /// In vi, this message translates to:
  /// **'Để phân tích da, bạn có thể dùng thử miễn phí hoặc nhập key bản quyền mua từ iClever.'**
  String get licenseIntro;

  /// No description provided for @licenseTrialButton.
  ///
  /// In vi, this message translates to:
  /// **'Dùng thử miễn phí'**
  String get licenseTrialButton;

  /// No description provided for @licenseTrialNote.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi máy được dùng thử một lần.'**
  String get licenseTrialNote;

  /// No description provided for @licenseKeyLabel.
  ///
  /// In vi, this message translates to:
  /// **'Key bản quyền'**
  String get licenseKeyLabel;

  /// No description provided for @licenseKeyHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: CLEV-XXXX-XXXX'**
  String get licenseKeyHint;

  /// No description provided for @licenseActivate.
  ///
  /// In vi, this message translates to:
  /// **'Kích hoạt key'**
  String get licenseActivate;

  /// No description provided for @licenseBuyHint.
  ///
  /// In vi, this message translates to:
  /// **'Mua key: liên hệ iClever tại {url}'**
  String licenseBuyHint(String url);

  /// No description provided for @licenseStatusTrial.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng thử'**
  String get licenseStatusTrial;

  /// No description provided for @licenseStatusActive.
  ///
  /// In vi, this message translates to:
  /// **'Đã kích hoạt'**
  String get licenseStatusActive;

  /// No description provided for @licenseStatusExpired.
  ///
  /// In vi, this message translates to:
  /// **'Đã hết hạn'**
  String get licenseStatusExpired;

  /// No description provided for @licenseStatusRefresh.
  ///
  /// In vi, this message translates to:
  /// **'Cần kết nối mạng để làm mới'**
  String get licenseStatusRefresh;

  /// No description provided for @licenseStatusNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kích hoạt'**
  String get licenseStatusNone;

  /// No description provided for @licensePlan.
  ///
  /// In vi, this message translates to:
  /// **'Gói: {plan}'**
  String licensePlan(String plan);

  /// No description provided for @licenseExpires.
  ///
  /// In vi, this message translates to:
  /// **'Hết hạn: {date}'**
  String licenseExpires(String date);

  /// No description provided for @licenseLifetime.
  ///
  /// In vi, this message translates to:
  /// **'Không giới hạn thời gian'**
  String get licenseLifetime;

  /// No description provided for @licenseKeyShown.
  ///
  /// In vi, this message translates to:
  /// **'Key: {key}'**
  String licenseKeyShown(String key);

  /// No description provided for @licenseRefresh.
  ///
  /// In vi, this message translates to:
  /// **'Làm mới'**
  String get licenseRefresh;

  /// No description provided for @licenseActivated.
  ///
  /// In vi, this message translates to:
  /// **'Đã kích hoạt bản quyền.'**
  String get licenseActivated;

  /// No description provided for @licenseTrialStarted.
  ///
  /// In vi, this message translates to:
  /// **'Đã bắt đầu dùng thử.'**
  String get licenseTrialStarted;

  /// No description provided for @licenseRefreshed.
  ///
  /// In vi, this message translates to:
  /// **'Đã làm mới bản quyền.'**
  String get licenseRefreshed;

  /// No description provided for @licenseNewKeyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập key khác'**
  String get licenseNewKeyTitle;

  /// No description provided for @licenseDataNote.
  ///
  /// In vi, this message translates to:
  /// **'Khi dùng thử hoặc kích hoạt, app gửi tới máy chủ bản quyền của iClever: key (nếu có), một mã thiết bị ngẫu nhiên do app tạo, loại máy (Android/iPhone) và phiên bản app. Không gửi ảnh.'**
  String get licenseDataNote;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'vi':
      return L10nVi();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
