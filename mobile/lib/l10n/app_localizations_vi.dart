// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class L10nVi extends L10n {
  L10nVi([String locale = 'vi']) : super(locale);

  @override
  String get languageTitle => 'Ngôn ngữ';

  @override
  String get languageSystem => 'Theo máy';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageEnglish => 'English';

  @override
  String consentWelcome(String appName) {
    return 'Chào mừng đến với $appName';
  }

  @override
  String get consentIntro =>
      'Chụp một tấm ảnh, AI sẽ đánh dấu các vấn đề da và giúp bạn theo dõi thay đổi theo thời gian.';

  @override
  String get consentUploadTitle => 'Ảnh được gửi lên máy chủ để phân tích';

  @override
  String get consentUploadBody =>
      'Ảnh bạn chọn sẽ được tải lên máy chủ của chúng tôi để AI xử lý và trả kết quả.';

  @override
  String get consentLocalTitle => 'Lịch sử chỉ lưu trên máy bạn';

  @override
  String get consentLocalBody =>
      'Ảnh và kết quả các lần phân tích nằm trong bộ nhớ của ứng dụng. Bạn có thể xoá bất cứ lúc nào.';

  @override
  String get consentNotMedicalTitle => 'Không phải chẩn đoán y khoa';

  @override
  String get consentPrivacyLink => 'Đọc chi tiết về quyền riêng tư';

  @override
  String get consentAgree =>
      'Tôi đồng ý gửi ảnh của mình lên máy chủ để phân tích và hiểu rằng kết quả chỉ mang tính tham khảo.';

  @override
  String get consentStart => 'Bắt đầu';

  @override
  String get shellHome => 'Trang chủ';

  @override
  String get shellHistory => 'Lịch sử';

  @override
  String get shellScan => 'Soi da';

  @override
  String get shellProducts => 'Sản phẩm';

  @override
  String get shellAccount => 'Tài khoản';

  @override
  String get commonStatTotal => 'Lần phân tích';

  @override
  String get commonStatAverage => 'Điểm TB';

  @override
  String get commonStatChange => 'So với lần trước';

  @override
  String get commonLogoLabel => 'Logo Clever Skincare';

  @override
  String get commonMedicalDisclaimer =>
      'Kết quả do AI ước lượng từ ảnh, chỉ mang tính tham khảo và không thay thế chẩn đoán hay tư vấn của bác sĩ da liễu.';

  @override
  String get commonCancel => 'Huỷ';

  @override
  String get homeGreeting => 'Chào bạn';

  @override
  String homeGreetingName(String name) {
    return 'Chào $name';
  }

  @override
  String get homeSubtitle => 'Hôm nay làn da của bạn thế nào?';

  @override
  String get homeShortcuts => 'Lối tắt';

  @override
  String get homeShortcutHistory => 'Lịch sử';

  @override
  String get homeShortcutPhotoGuide => 'Cách chụp ảnh';

  @override
  String get homeShortcutProducts => 'Sản phẩm';

  @override
  String get homeShortcutAbout => 'Về ứng dụng';

  @override
  String get homeRecent => 'Gần đây';

  @override
  String get homeSeeAll => 'Xem tất cả';

  @override
  String get homeEmptyRecent =>
      'Chưa có lần phân tích nào.\nBấm \"Soi da ngay\" để bắt đầu.';

  @override
  String get homeIntro =>
      'Chụp một tấm ảnh khuôn mặt để biết làn da của bạn đang cần chăm sóc ở đâu.';

  @override
  String get homeNoIssues => 'Không thấy vấn đề nào';

  @override
  String homeAreasToCare(int count) {
    return '$count vùng cần chăm sóc';
  }

  @override
  String homeLastScan(String when) {
    return 'Lần soi gần nhất $when';
  }

  @override
  String homeScoreUp(int count) {
    return 'Tăng $count điểm so với lần trước';
  }

  @override
  String homeScoreDown(int count) {
    return 'Giảm $count điểm so với lần trước';
  }

  @override
  String get homeScanNow => 'Soi da ngay';

  @override
  String homeTodayAt(String time) {
    return 'hôm nay, $time';
  }

  @override
  String homeYesterdayAt(String time) {
    return 'hôm qua, $time';
  }

  @override
  String get homeRecentTitle => 'Phân tích da';

  @override
  String homeAreaCount(int count) {
    return '$count vùng';
  }

  @override
  String get analyzeTitle => 'Phân tích da';

  @override
  String get analyzePrompt =>
      'Chụp hoặc chọn một ảnh khuôn mặt rõ nét để bắt đầu phân tích';

  @override
  String get analyzeTakePhoto => 'Chụp ảnh';

  @override
  String get analyzePickGallery => 'Chọn từ thư viện';

  @override
  String get analyzeTipsTitle => 'Mẹo để kết quả chính xác';

  @override
  String get analyzeTipsBody =>
      'Chụp trong ánh sáng tự nhiên, da mộc, không dùng bộ lọc. Bấm để xem hướng dẫn đầy đủ.';

  @override
  String get cameraTitle => 'Phân tích da AI';

  @override
  String get cameraSourceCamera => 'máy ảnh';

  @override
  String get cameraSourceGallery => 'thư viện ảnh';

  @override
  String cameraPermissionDenied(String source) {
    return 'Ứng dụng chưa được cấp quyền dùng $source. Hãy bật quyền trong phần Cài đặt của điện thoại.';
  }

  @override
  String cameraOpenFailed(String source) {
    return 'Không mở được $source. Vui lòng thử lại.';
  }

  @override
  String get cameraReadFailed => 'Không đọc được ảnh. Vui lòng chọn ảnh khác.';

  @override
  String get cameraSaveFailed =>
      'Không lưu được kết quả phân tích. Vui lòng thử lại.';

  @override
  String get cameraSelectedImageLabel => 'Ảnh đã chọn để phân tích';

  @override
  String get cameraAnalyzing => 'Đang phân tích...';

  @override
  String get cameraRetry => 'Thử lại';

  @override
  String get cameraAnalyzeNow => 'Phân tích ngay';

  @override
  String get cameraTakePhoto => 'Chụp ảnh';

  @override
  String get cameraRetake => 'Chụp lại';

  @override
  String get cameraGallery => 'Thư viện';

  @override
  String get cameraEmptyPreview => 'Chụp hoặc chọn ảnh để phân tích';

  @override
  String get cameraOverlayTitle => 'AI đang phân tích ảnh của bạn';

  @override
  String get cameraOverlayBody => 'Thường mất vài giây, đôi khi đến một phút.';

  @override
  String get resultSavedWeb => 'Đã tải ảnh xuống.';

  @override
  String resultSavedAlbum(String album) {
    return 'Đã lưu ảnh vào album \"$album\".';
  }

  @override
  String get resultSaveFailed => 'Không lưu được ảnh. Vui lòng thử lại.';

  @override
  String get resultDeleteTitle => 'Xoá kết quả này?';

  @override
  String get resultDeleteMessage =>
      'Ảnh và kết quả của lần phân tích này sẽ bị xoá vĩnh viễn.';

  @override
  String get resultDeleteConfirm => 'Xoá';

  @override
  String get resultTitle => 'Kết quả phân tích';

  @override
  String get resultSaveImageTooltip => 'Lưu ảnh về máy';

  @override
  String get resultDeleteTooltip => 'Xoá kết quả này';

  @override
  String get resultAnnotatedSegment => 'Đã đánh dấu';

  @override
  String get resultOriginalSegment => 'Ảnh gốc';

  @override
  String get resultSaveAnnotated => 'Lưu ảnh đã đánh dấu';

  @override
  String get resultSaveOriginal => 'Lưu ảnh gốc';

  @override
  String get resultNoAreas => 'Không phát hiện vùng nào';

  @override
  String resultAreasDetected(int count) {
    return '$count vùng được phát hiện';
  }

  @override
  String resultIssueTypes(int count, String when) {
    return '$count loại vấn đề • $when';
  }

  @override
  String get resultNoIssuesBody =>
      'AI không tìm thấy vấn đề nào trong ảnh này. Nếu ảnh bị tối hoặc mờ, hãy thử chụp lại ở nơi đủ sáng.';

  @override
  String get resultDetailsTitle => 'Chi tiết phát hiện';

  @override
  String get resultDetailsHint =>
      'Bấm vào từng mục để xem thói quen nên có, cách chăm sóc và sản phẩm gợi ý.';

  @override
  String get resultAnalyzeAnother => 'Phân tích ảnh khác';

  @override
  String get resultImageOtherDevice =>
      'Ảnh chỉ lưu trên máy đã chụp, không được sao lưu lên tài khoản';

  @override
  String get resultImageMissing => 'Ảnh không còn trên thiết bị';

  @override
  String resultAreaCount(int count) {
    return '$count vùng';
  }

  @override
  String get resultHabitsTitle => 'Thói quen nên có';

  @override
  String get resultDailyCareTitle => 'Chăm sóc da mỗi ngày';

  @override
  String get resultSeeDoctorLabel => 'Khi nào nên đi khám: ';

  @override
  String get resultProductsTitle => 'Sản phẩm tham khảo';

  @override
  String resultScoreSemantics(int score, String grade) {
    return 'Điểm da $score trên 100, xếp loại $grade';
  }

  @override
  String get historyTitle => 'Lịch sử';

  @override
  String get historyLoadError => 'Không tải được lịch sử phân tích.';

  @override
  String get historyRetry => 'Thử lại';

  @override
  String get historyEmptyTitle => 'Chưa có lịch sử phân tích';

  @override
  String get historyEmptyBody =>
      'Sau mỗi lần phân tích, kết quả sẽ được lưu ở đây để bạn theo dõi làn da thay đổi theo thời gian.';

  @override
  String get historyEmptyAction => 'Phân tích lần đầu';

  @override
  String get historyTrendTitle => 'Xu hướng điểm da';

  @override
  String historyTrendRecent(int count) {
    return '$count lần gần nhất';
  }

  @override
  String historyTrendSemantics(
    int firstScore,
    String firstDate,
    int lastScore,
    String lastDate,
  ) {
    return 'Biểu đồ điểm da: từ $firstScore điểm ngày $firstDate đến $lastScore điểm ngày $lastDate';
  }

  @override
  String get historyCompareTitle => 'So sánh với lần trước';

  @override
  String get historyCompareNone => 'Cả hai lần đều không phát hiện vấn đề nào.';

  @override
  String get historyDiffUnchanged => 'không đổi';

  @override
  String historyDiffUp(int count) {
    return 'tăng $count';
  }

  @override
  String historyDiffDown(int count) {
    return 'giảm $count';
  }

  @override
  String historyCompareSemantics(String label, int count, String change) {
    return '$label: $count vùng, $change so với lần trước';
  }

  @override
  String historyAreaCount(int count) {
    return '$count vùng';
  }

  @override
  String get historyListTitle => 'Lịch sử phân tích';

  @override
  String historyListCount(int count) {
    return '$count lần';
  }

  @override
  String historyRowSummary(int count, String time, String grade) {
    return '$count vùng • $time • $grade';
  }

  @override
  String get productsTitle => 'Sản phẩm';

  @override
  String get productsMatchedTitle => 'Phù hợp với kết quả của bạn';

  @override
  String get productsAllTitle => 'Tất cả sản phẩm';

  @override
  String get productsOthersTitle => 'Sản phẩm khác';

  @override
  String get productsBasicCareTitle => 'Chăm sóc cơ bản';

  @override
  String productsForCondition(String name) {
    return 'Cho $name';
  }

  @override
  String get productsBannerTitleMatched => 'Gợi ý cho làn da của bạn';

  @override
  String get productsBannerTitleDefault => 'Sản phẩm chăm sóc da';

  @override
  String get productsBannerSubtitleNoAnalysis =>
      'Hãy phân tích da để nhận gợi ý phù hợp với bạn';

  @override
  String get productsBannerSubtitleMatched =>
      'Dựa trên lần phân tích gần nhất của bạn';

  @override
  String get productsBannerSubtitleNoIssues =>
      'Lần phân tích gần nhất không có vấn đề cần gợi ý riêng';

  @override
  String get productsFilterAll => 'Tất cả';

  @override
  String get productsFilterBasic => 'Cơ bản';

  @override
  String productsNote(String credit) {
    return 'Gợi ý tham khảo theo thành phần, Clever Skincare không nhận tiền từ các hãng này. Hãy thử trên một vùng da nhỏ trước khi dùng. $credit';
  }

  @override
  String get authRegisteredSnack =>
      'Đã tạo tài khoản. Lịch sử của bạn sẽ được sao lưu.';

  @override
  String get authSignedInSnack =>
      'Đã đăng nhập. Lịch sử của bạn sẽ được đồng bộ.';

  @override
  String get authGoogleSignedInSnack =>
      'Đã đăng nhập bằng Google. Lịch sử của bạn sẽ được đồng bộ.';

  @override
  String get authCreateAccount => 'Tạo tài khoản';

  @override
  String get authSignIn => 'Đăng nhập';

  @override
  String get authIntro =>
      'Tài khoản giúp sao lưu kết quả phân tích và xem lại trên máy khác. Ảnh khuôn mặt không được tải lên, chỉ lưu trên máy này.';

  @override
  String get authContinueWithGoogle => 'Tiếp tục với Google';

  @override
  String get authNameLabel => 'Tên (không bắt buộc)';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authEmailInvalid => 'Nhập email hợp lệ, ví dụ ten@gmail.com';

  @override
  String get authPasswordLabel => 'Mật khẩu';

  @override
  String get authPasswordHelper => 'Ít nhất 8 ký tự';

  @override
  String get authHidePassword => 'Ẩn mật khẩu';

  @override
  String get authShowPassword => 'Hiện mật khẩu';

  @override
  String get authPasswordEmpty => 'Nhập mật khẩu';

  @override
  String get authPasswordTooShort => 'Mật khẩu cần ít nhất 8 ký tự';

  @override
  String get authSwitchToSignIn => 'Đã có tài khoản? Đăng nhập';

  @override
  String get authSwitchToRegister => 'Chưa có tài khoản? Tạo tài khoản';

  @override
  String get authForgotPassword =>
      'Quên mật khẩu? Liên hệ bộ phận hỗ trợ của iClever để được cấp lại.';

  @override
  String get authBackupTitle => 'Sao lưu lịch sử';

  @override
  String get authBackupSubtitle => 'Đăng nhập để giữ kết quả khi đổi máy';

  @override
  String get authSyncing => 'Đang đồng bộ...';

  @override
  String get authNotSynced => 'Chưa đồng bộ';

  @override
  String authSyncedAt(String time) {
    return 'Đồng bộ lúc $time';
  }

  @override
  String get authSyncNow => 'Đồng bộ ngay';

  @override
  String get authChangePassword => 'Đổi mật khẩu';

  @override
  String get authSetPassword => 'Đặt mật khẩu';

  @override
  String get authSignOut => 'Đăng xuất';

  @override
  String get authDeleteAccount => 'Xoá tài khoản';

  @override
  String get authSignedOutSnack =>
      'Đã đăng xuất. Lịch sử vẫn còn trên máy này.';

  @override
  String get authCurrentPassword => 'Mật khẩu hiện tại';

  @override
  String get authNewPassword => 'Mật khẩu mới (ít nhất 8 ký tự)';

  @override
  String get authSetPasswordMessage =>
      'Bạn đang đăng nhập bằng Google. Đặt mật khẩu để có thể đăng nhập bằng email trên máy khác.';

  @override
  String get authPasswordChangedSnack =>
      'Đã đổi mật khẩu. Các máy khác đã được đăng xuất.';

  @override
  String get authPasswordSetSnack =>
      'Đã đặt mật khẩu. Bạn có thể đăng nhập bằng email.';

  @override
  String get authDeleteTitle => 'Xoá tài khoản?';

  @override
  String get authDeleteMessage =>
      'Tài khoản và toàn bộ lịch sử đã sao lưu trên máy chủ sẽ bị xoá vĩnh viễn. Lịch sử trên máy này vẫn giữ nguyên.';

  @override
  String get authDeleteConfirmField => 'Nhập mật khẩu để xác nhận';

  @override
  String get authDeletedSnack => 'Đã xoá tài khoản và dữ liệu sao lưu.';

  @override
  String get authFillAllFields => 'Vui lòng nhập đủ thông tin.';

  @override
  String get authCancel => 'Huỷ';

  @override
  String get authOrUseEmail => 'hoặc dùng email';

  @override
  String get accountTitle => 'Tài khoản';

  @override
  String get accountProfileFallback => 'Hồ sơ của bạn';

  @override
  String get accountProfileHint => 'Bấm để thêm tên, loại da và năm sinh';

  @override
  String accountAge(int age) {
    return '$age tuổi';
  }

  @override
  String get accountStatAnalyses => 'Phân tích';

  @override
  String get accountStatAverageScore => 'Điểm TB';

  @override
  String get accountStatDaysUsed => 'Ngày dùng';

  @override
  String get accountMenuProfile => 'Thông tin cá nhân';

  @override
  String get accountMenuProfileSubtitle => 'Tên, loại da, năm sinh';

  @override
  String get accountMenuPrivacy => 'Quyền riêng tư & dữ liệu';

  @override
  String get accountMenuPrivacySubtitle => 'Cách ảnh được xử lý, xoá dữ liệu';

  @override
  String get accountMenuPhotoGuide => 'Hướng dẫn chụp ảnh';

  @override
  String get accountMenuPhotoGuideSubtitle =>
      'Để kết quả phân tích chính xác hơn';

  @override
  String get accountMenuAbout => 'Về ứng dụng';

  @override
  String get accountMenuAboutSubtitle =>
      'Cách tính điểm và giới hạn của kết quả';

  @override
  String get profileSaved => 'Đã lưu hồ sơ';

  @override
  String get profileTitle => 'Thông tin cá nhân';

  @override
  String get profileNameLabel => 'Tên hiển thị';

  @override
  String get profileNameHint => 'Ví dụ: Minh Anh';

  @override
  String get profileSkinTypeLabel => 'Loại da';

  @override
  String get profileBirthYearLabel => 'Năm sinh';

  @override
  String get profileBirthYearNone => 'Không chọn';

  @override
  String get profilePrivacyNote =>
      'Thông tin này chỉ được lưu trên máy của bạn và không được gửi đi đâu.';

  @override
  String get profileSave => 'Lưu';

  @override
  String get infoPrivacyTitle => 'Quyền riêng tư & dữ liệu';

  @override
  String get infoDeleteHistoryTitle => 'Xoá toàn bộ lịch sử?';

  @override
  String get infoDeleteHistoryMessageSignedIn =>
      'Tất cả ảnh và kết quả phân tích trên máy, cùng bản sao lưu trên tài khoản, sẽ bị xoá vĩnh viễn.';

  @override
  String get infoDeleteHistoryMessageLocal =>
      'Tất cả ảnh và kết quả phân tích lưu trên máy sẽ bị xoá vĩnh viễn.';

  @override
  String get infoDeleteHistoryConfirm => 'Xoá lịch sử';

  @override
  String get infoDeleteHistoryDone => 'Đã xoá toàn bộ lịch sử phân tích';

  @override
  String get infoDeleteAllTitle => 'Xoá mọi dữ liệu và rút lại đồng ý?';

  @override
  String get infoDeleteAllMessage =>
      'Lịch sử, ảnh và hồ sơ của bạn sẽ bị xoá vĩnh viễn, kể cả bản sao lưu trên tài khoản, và bạn sẽ được đăng xuất. Ứng dụng sẽ quay về màn hình chào mừng. Muốn xoá hẳn tài khoản, dùng \"Xoá tài khoản\" ở tab Tài khoản.';

  @override
  String get infoDeleteAllConfirm => 'Xoá tất cả';

  @override
  String get infoPrivacyProcessingTitle => 'Ảnh được xử lý ở đâu';

  @override
  String get infoPrivacyProcessingBody =>
      'Khi bạn bấm \"Phân tích ngay\", ảnh được gửi qua kết nối mạng tới máy chủ phân tích. Máy chủ xử lý ảnh trong bộ nhớ để tạo kết quả và không lưu lại ảnh sau khi trả kết quả.';

  @override
  String get infoPrivacyDeviceTitle => 'Dữ liệu lưu trên thiết bị';

  @override
  String get infoPrivacyDeviceBody =>
      'Ảnh gốc, ảnh đã đánh dấu, điểm số và hồ sơ (tên, loại da, năm sinh) được lưu trong bộ nhớ riêng của ứng dụng trên máy bạn. Gỡ ứng dụng sẽ xoá toàn bộ dữ liệu này.';

  @override
  String get infoPrivacyAccountTitle => 'Tài khoản (không bắt buộc)';

  @override
  String get infoPrivacyAccountBody =>
      'Nếu bạn đăng nhập, máy chủ của iClever lưu email, mật khẩu đã mã hoá một chiều, hồ sơ và kết quả phân tích (điểm, loại vấn đề, số vùng, thời gian) để sao lưu và đồng bộ giữa các máy. Đăng nhập bằng Google thì chỉ nhận email, tên và mã tài khoản Google, không nhận mật khẩu Google. Ảnh khuôn mặt không bao giờ được tải lên tài khoản. Bạn có thể xoá tài khoản cùng toàn bộ dữ liệu này bất cứ lúc nào ở tab Tài khoản.';

  @override
  String get infoPrivacyPermissionsTitle => 'Quyền truy cập';

  @override
  String get infoPrivacyPermissionsBody =>
      'Ứng dụng chỉ mở máy ảnh hoặc thư viện ảnh khi bạn chủ động chọn chụp hoặc chọn ảnh, và chỉ nhận đúng tấm ảnh bạn chọn. Ứng dụng chỉ ghi vào thư viện ảnh khi bạn bấm \"Lưu ảnh\"; ảnh đã lưu ra thư viện không bị xoá khi xoá lịch sử hay gỡ ứng dụng.';

  @override
  String get infoPrivacyLimitsTitle => 'Giới hạn của kết quả';

  @override
  String get infoDeleteHistoryButton => 'Xoá toàn bộ lịch sử phân tích';

  @override
  String get infoDeleteAllButton => 'Xoá mọi dữ liệu và rút lại đồng ý';

  @override
  String get infoPhotoGuideTitle => 'Hướng dẫn chụp ảnh';

  @override
  String get infoPhotoLightTitle => 'Ánh sáng tự nhiên, đều';

  @override
  String get infoPhotoLightBody =>
      'Đứng đối diện cửa sổ hoặc nơi sáng đều. Tránh nắng gắt, đèn vàng, bóng đổ trên mặt và không dùng đèn flash.';

  @override
  String get infoPhotoFramingTitle => 'Mặt chiếm phần lớn khung hình';

  @override
  String get infoPhotoFramingBody =>
      'Giữ máy cách mặt khoảng một gang tay rưỡi, nhìn thẳng, để toàn bộ khuôn mặt nằm trong ảnh và nét.';

  @override
  String get infoPhotoBareSkinTitle => 'Da mộc, sạch';

  @override
  String get infoPhotoBareSkinBody =>
      'Rửa mặt, không trang điểm, tháo kính và vén tóc khỏi trán, má để AI nhìn rõ bề mặt da.';

  @override
  String get infoPhotoNoFilterTitle => 'Không dùng bộ lọc';

  @override
  String get infoPhotoNoFilterBody =>
      'Tắt chế độ làm đẹp và bộ lọc của máy ảnh; ảnh đã chỉnh sửa sẽ cho kết quả sai lệch.';

  @override
  String get infoPhotoConsistentTitle => 'Chụp giống nhau mỗi lần';

  @override
  String get infoPhotoConsistentBody =>
      'Để so sánh theo thời gian có ý nghĩa, hãy chụp cùng vị trí, cùng thời điểm trong ngày và cùng điều kiện ánh sáng.';

  @override
  String get infoAboutTitle => 'Về ứng dụng';

  @override
  String get infoAboutAppBody =>
      'Ứng dụng dùng mô hình thị giác máy tính để phát hiện và đếm các vùng da có dấu hiệu: da sạm, đồi mồi, lão hóa, lỗ chân lông to, mao mạch, mụn trứng cá, nám và tàn nhang.';

  @override
  String get infoAboutScoreTitle => 'Điểm da được tính thế nào';

  @override
  String get infoAboutScoreBody =>
      'Điểm bắt đầu từ 100 và giảm dần theo số vùng được phát hiện trong ảnh. Điểm phụ thuộc vào ánh sáng và góc chụp, nên hãy so sánh giữa các ảnh chụp trong điều kiện giống nhau.';

  @override
  String get infoAboutDeveloperTitle => 'Nhà phát triển';

  @override
  String get infoAboutNotMedicalTitle => 'Không phải thiết bị y tế';

  @override
  String infoAboutNotMedicalBody(String disclaimer) {
    return '$disclaimer Nếu bạn lo lắng về một vùng da, hoặc thấy nốt, đốm thay đổi nhanh, hãy đi khám.';
  }

  @override
  String get licenseTitle => 'Bản quyền';

  @override
  String get licenseIntro =>
      'Để phân tích da, bạn có thể dùng thử miễn phí hoặc nhập key bản quyền mua từ iClever.';

  @override
  String get licenseTrialButton => 'Dùng thử miễn phí';

  @override
  String get licenseTrialNote => 'Mỗi máy được dùng thử một lần.';

  @override
  String get licenseKeyLabel => 'Key bản quyền';

  @override
  String get licenseKeyHint => 'Ví dụ: CLEV-XXXX-XXXX';

  @override
  String get licenseActivate => 'Kích hoạt key';

  @override
  String licenseBuyHint(String url) {
    return 'Mua key: liên hệ iClever tại $url';
  }

  @override
  String get licenseStatusTrial => 'Đang dùng thử';

  @override
  String get licenseStatusActive => 'Đã kích hoạt';

  @override
  String get licenseStatusExpired => 'Đã hết hạn';

  @override
  String get licenseStatusRefresh => 'Cần kết nối mạng để làm mới';

  @override
  String get licenseStatusNone => 'Chưa kích hoạt';

  @override
  String licensePlan(String plan) {
    return 'Gói: $plan';
  }

  @override
  String licenseExpires(String date) {
    return 'Hết hạn: $date';
  }

  @override
  String get licenseLifetime => 'Không giới hạn thời gian';

  @override
  String licenseKeyShown(String key) {
    return 'Key: $key';
  }

  @override
  String get licenseRefresh => 'Làm mới';

  @override
  String get licenseActivated => 'Đã kích hoạt bản quyền.';

  @override
  String get licenseTrialStarted => 'Đã bắt đầu dùng thử.';

  @override
  String get licenseRefreshed => 'Đã làm mới bản quyền.';

  @override
  String get licenseNewKeyTitle => 'Nhập key khác';

  @override
  String get licenseDataNote =>
      'Khi dùng thử hoặc kích hoạt, app gửi tới máy chủ bản quyền của iClever: key (nếu có), một mã thiết bị ngẫu nhiên do app tạo, loại máy (Android/iPhone) và phiên bản app. Không gửi ảnh.';
}
