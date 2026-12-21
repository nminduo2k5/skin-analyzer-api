// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'Use phone setting';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageEnglish => 'English';

  @override
  String consentWelcome(String appName) {
    return 'Welcome to $appName';
  }

  @override
  String get consentIntro =>
      'Take a photo and AI will mark skin concerns and help you track changes over time.';

  @override
  String get consentUploadTitle => 'Photos are sent to our server for analysis';

  @override
  String get consentUploadBody =>
      'The photo you choose is uploaded to our server so the AI can process it and return results.';

  @override
  String get consentLocalTitle => 'History stays on your device';

  @override
  String get consentLocalBody =>
      'Your photos and analysis results are kept in the app\'s storage. You can delete them at any time.';

  @override
  String get consentNotMedicalTitle => 'Not a medical diagnosis';

  @override
  String get consentPrivacyLink => 'Read the privacy details';

  @override
  String get consentAgree =>
      'I agree to send my photos to the server for analysis and understand that the results are for reference only.';

  @override
  String get consentStart => 'Get started';

  @override
  String get shellHome => 'Home';

  @override
  String get shellHistory => 'History';

  @override
  String get shellScan => 'Scan';

  @override
  String get shellProducts => 'Products';

  @override
  String get shellAccount => 'Account';

  @override
  String get commonStatTotal => 'Analyses';

  @override
  String get commonStatAverage => 'Avg. score';

  @override
  String get commonStatChange => 'vs. last time';

  @override
  String get commonLogoLabel => 'Clever Skincare logo';

  @override
  String get commonMedicalDisclaimer =>
      'Results are AI estimates from your photo. They are for reference only and do not replace a diagnosis or advice from a dermatologist.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get homeGreeting => 'Hi there';

  @override
  String homeGreetingName(String name) {
    return 'Hi $name';
  }

  @override
  String get homeSubtitle => 'How is your skin today?';

  @override
  String get homeShortcuts => 'Shortcuts';

  @override
  String get homeShortcutHistory => 'History';

  @override
  String get homeShortcutPhotoGuide => 'How to take a photo';

  @override
  String get homeShortcutProducts => 'Products';

  @override
  String get homeShortcutAbout => 'About the app';

  @override
  String get homeRecent => 'Recent';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeEmptyRecent =>
      'No analyses yet.\nTap \"Scan now\" to get started.';

  @override
  String get homeIntro =>
      'Take a photo of your face to see where your skin needs care.';

  @override
  String get homeNoIssues => 'No concerns found';

  @override
  String homeAreasToCare(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas need care',
      one: '1 area needs care',
    );
    return '$_temp0';
  }

  @override
  String homeLastScan(String when) {
    return 'Last scan $when';
  }

  @override
  String homeScoreUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Up $count points from last time',
      one: 'Up 1 point from last time',
    );
    return '$_temp0';
  }

  @override
  String homeScoreDown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Down $count points from last time',
      one: 'Down 1 point from last time',
    );
    return '$_temp0';
  }

  @override
  String get homeScanNow => 'Scan now';

  @override
  String homeTodayAt(String time) {
    return 'today, $time';
  }

  @override
  String homeYesterdayAt(String time) {
    return 'yesterday, $time';
  }

  @override
  String get homeRecentTitle => 'Skin analysis';

  @override
  String homeAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas',
      one: '1 area',
    );
    return '$_temp0';
  }

  @override
  String get analyzeTitle => 'Skin analysis';

  @override
  String get analyzePrompt =>
      'Take or choose a clear photo of your face to start the analysis';

  @override
  String get analyzeTakePhoto => 'Take photo';

  @override
  String get analyzePickGallery => 'Choose from library';

  @override
  String get analyzeTipsTitle => 'Tips for accurate results';

  @override
  String get analyzeTipsBody =>
      'Use natural light, bare skin and no filters. Tap to see the full guide.';

  @override
  String get cameraTitle => 'AI skin analysis';

  @override
  String get cameraSourceCamera => 'camera';

  @override
  String get cameraSourceGallery => 'photo library';

  @override
  String cameraPermissionDenied(String source) {
    return 'The app doesn\'t have permission to use the $source. Turn it on in your phone\'s Settings.';
  }

  @override
  String cameraOpenFailed(String source) {
    return 'Couldn\'t open the $source. Please try again.';
  }

  @override
  String get cameraReadFailed =>
      'Couldn\'t read the photo. Please choose another one.';

  @override
  String get cameraSaveFailed =>
      'Couldn\'t save the analysis result. Please try again.';

  @override
  String get cameraSelectedImageLabel => 'Photo selected for analysis';

  @override
  String get cameraAnalyzing => 'Analyzing...';

  @override
  String get cameraRetry => 'Try again';

  @override
  String get cameraAnalyzeNow => 'Analyze now';

  @override
  String get cameraTakePhoto => 'Take photo';

  @override
  String get cameraRetake => 'Retake';

  @override
  String get cameraGallery => 'Library';

  @override
  String get cameraEmptyPreview => 'Take or choose a photo to analyze';

  @override
  String get cameraOverlayTitle => 'AI is analyzing your photo';

  @override
  String get cameraOverlayBody =>
      'This usually takes a few seconds, sometimes up to a minute.';

  @override
  String get resultSavedWeb => 'Image downloaded.';

  @override
  String resultSavedAlbum(String album) {
    return 'Image saved to the \"$album\" album.';
  }

  @override
  String get resultSaveFailed => 'Couldn\'t save the image. Please try again.';

  @override
  String get resultDeleteTitle => 'Delete this result?';

  @override
  String get resultDeleteMessage =>
      'The photo and results of this analysis will be permanently deleted.';

  @override
  String get resultDeleteConfirm => 'Delete';

  @override
  String get resultTitle => 'Analysis results';

  @override
  String get resultSaveImageTooltip => 'Save image to device';

  @override
  String get resultDeleteTooltip => 'Delete this result';

  @override
  String get resultAnnotatedSegment => 'Marked';

  @override
  String get resultOriginalSegment => 'Original';

  @override
  String get resultSaveAnnotated => 'Save marked image';

  @override
  String get resultSaveOriginal => 'Save original image';

  @override
  String get resultNoAreas => 'No areas detected';

  @override
  String resultAreasDetected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas detected',
      one: '1 area detected',
    );
    return '$_temp0';
  }

  @override
  String resultIssueTypes(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count issue types',
      one: '1 issue type',
    );
    return '$_temp0 • $when';
  }

  @override
  String get resultNoIssuesBody =>
      'The AI didn\'t find any issues in this photo. If it\'s dark or blurry, try retaking it in good light.';

  @override
  String get resultDetailsTitle => 'Detection details';

  @override
  String get resultDetailsHint =>
      'Tap an item to see helpful habits, care tips and suggested products.';

  @override
  String get resultAnalyzeAnother => 'Analyze another photo';

  @override
  String get resultImageOtherDevice =>
      'The photo is only stored on the device that took it and isn\'t backed up to your account';

  @override
  String get resultImageMissing => 'The photo is no longer on this device';

  @override
  String resultAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas',
      one: '1 area',
    );
    return '$_temp0';
  }

  @override
  String get resultHabitsTitle => 'Helpful habits';

  @override
  String get resultDailyCareTitle => 'Daily skin care';

  @override
  String get resultSeeDoctorLabel => 'When to see a doctor: ';

  @override
  String get resultProductsTitle => 'Suggested products';

  @override
  String resultScoreSemantics(int score, String grade) {
    return 'Skin score $score out of 100, rated $grade';
  }

  @override
  String get historyTitle => 'History';

  @override
  String get historyLoadError => 'Couldn\'t load your analysis history.';

  @override
  String get historyRetry => 'Try again';

  @override
  String get historyEmptyTitle => 'No analyses yet';

  @override
  String get historyEmptyBody =>
      'Your results are saved here after each analysis, so you can track how your skin changes over time.';

  @override
  String get historyEmptyAction => 'Run your first analysis';

  @override
  String get historyTrendTitle => 'Skin score trend';

  @override
  String historyTrendRecent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last $count analyses',
      one: 'Last analysis',
    );
    return '$_temp0';
  }

  @override
  String historyTrendSemantics(
    int firstScore,
    String firstDate,
    int lastScore,
    String lastDate,
  ) {
    return 'Skin score chart: from $firstScore points on $firstDate to $lastScore points on $lastDate';
  }

  @override
  String get historyCompareTitle => 'Compared with last time';

  @override
  String get historyCompareNone => 'No issues were found in either analysis.';

  @override
  String get historyDiffUnchanged => 'no change';

  @override
  String historyDiffUp(int count) {
    return 'up $count';
  }

  @override
  String historyDiffDown(int count) {
    return 'down $count';
  }

  @override
  String historyCompareSemantics(String label, int count, String change) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas',
      one: '1 area',
    );
    return '$label: $_temp0, $change from last time';
  }

  @override
  String historyAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas',
      one: '1 area',
    );
    return '$_temp0';
  }

  @override
  String get historyListTitle => 'Analysis history';

  @override
  String historyListCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count analyses',
      one: '1 analysis',
    );
    return '$_temp0';
  }

  @override
  String historyRowSummary(int count, String time, String grade) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas',
      one: '1 area',
    );
    return '$_temp0 • $time • $grade';
  }

  @override
  String get productsTitle => 'Products';

  @override
  String get productsMatchedTitle => 'Matches your results';

  @override
  String get productsAllTitle => 'All products';

  @override
  String get productsOthersTitle => 'Other products';

  @override
  String get productsBasicCareTitle => 'Basic care';

  @override
  String productsForCondition(String name) {
    return 'For $name';
  }

  @override
  String get productsBannerTitleMatched => 'Picks for your skin';

  @override
  String get productsBannerTitleDefault => 'Skin care products';

  @override
  String get productsBannerSubtitleNoAnalysis =>
      'Analyze your skin to get suggestions that suit you';

  @override
  String get productsBannerSubtitleMatched => 'Based on your latest analysis';

  @override
  String get productsBannerSubtitleNoIssues =>
      'Your latest analysis found nothing that needs specific suggestions';

  @override
  String get productsFilterAll => 'All';

  @override
  String get productsFilterBasic => 'Basic';

  @override
  String productsNote(String credit) {
    return 'Suggestions are based on ingredients and for reference only. Clever Skincare is not paid by these brands. Patch-test on a small area of skin before use. $credit';
  }

  @override
  String get authRegisteredSnack =>
      'Account created. Your history will be backed up.';

  @override
  String get authSignedInSnack => 'Signed in. Your history will be synced.';

  @override
  String get authGoogleSignedInSnack =>
      'Signed in with Google. Your history will be synced.';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authIntro =>
      'An account backs up your analysis results so you can see them on another phone. Face photos are never uploaded; they stay on this phone only.';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authNameLabel => 'Name (optional)';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authEmailInvalid => 'Enter a valid email, e.g. name@gmail.com';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPasswordHelper => 'At least 8 characters';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authPasswordEmpty => 'Enter your password';

  @override
  String get authPasswordTooShort => 'Password must be at least 8 characters';

  @override
  String get authSwitchToSignIn => 'Already have an account? Sign in';

  @override
  String get authSwitchToRegister => 'No account yet? Create one';

  @override
  String get authForgotPassword =>
      'Forgot your password? Contact iClever support to reset it.';

  @override
  String get authBackupTitle => 'Back up history';

  @override
  String get authBackupSubtitle =>
      'Sign in to keep your results when you switch phones';

  @override
  String get authSyncing => 'Syncing...';

  @override
  String get authNotSynced => 'Not synced yet';

  @override
  String authSyncedAt(String time) {
    return 'Synced at $time';
  }

  @override
  String get authSyncNow => 'Sync now';

  @override
  String get authChangePassword => 'Change password';

  @override
  String get authSetPassword => 'Set password';

  @override
  String get authSignOut => 'Sign out';

  @override
  String get authDeleteAccount => 'Delete account';

  @override
  String get authSignedOutSnack =>
      'Signed out. Your history is still on this phone.';

  @override
  String get authCurrentPassword => 'Current password';

  @override
  String get authNewPassword => 'New password (at least 8 characters)';

  @override
  String get authSetPasswordMessage =>
      'You\'re signed in with Google. Set a password so you can sign in with email on other phones.';

  @override
  String get authPasswordChangedSnack =>
      'Password changed. Other devices have been signed out.';

  @override
  String get authPasswordSetSnack =>
      'Password set. You can now sign in with email.';

  @override
  String get authDeleteTitle => 'Delete account?';

  @override
  String get authDeleteMessage =>
      'Your account and all history backed up on the server will be deleted for good. History on this phone stays as is.';

  @override
  String get authDeleteConfirmField => 'Enter your password to confirm';

  @override
  String get authDeletedSnack => 'Account and backup data deleted.';

  @override
  String get authFillAllFields => 'Please fill in all fields.';

  @override
  String get authCancel => 'Cancel';

  @override
  String get authOrUseEmail => 'or use email';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountProfileFallback => 'Your profile';

  @override
  String get accountProfileHint =>
      'Tap to add your name, skin type and birth year';

  @override
  String accountAge(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age years old',
      one: '1 year old',
    );
    return '$_temp0';
  }

  @override
  String get accountStatAnalyses => 'Analyses';

  @override
  String get accountStatAverageScore => 'Avg score';

  @override
  String get accountStatDaysUsed => 'Days used';

  @override
  String get accountMenuProfile => 'Personal info';

  @override
  String get accountMenuProfileSubtitle => 'Name, skin type, birth year';

  @override
  String get accountMenuPrivacy => 'Privacy & data';

  @override
  String get accountMenuPrivacySubtitle =>
      'How photos are handled, delete data';

  @override
  String get accountMenuPhotoGuide => 'Photo tips';

  @override
  String get accountMenuPhotoGuideSubtitle => 'For more accurate results';

  @override
  String get accountMenuAbout => 'About the app';

  @override
  String get accountMenuAboutSubtitle => 'How scores work and their limits';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get profileTitle => 'Personal info';

  @override
  String get profileNameLabel => 'Display name';

  @override
  String get profileNameHint => 'e.g. Alex';

  @override
  String get profileSkinTypeLabel => 'Skin type';

  @override
  String get profileBirthYearLabel => 'Birth year';

  @override
  String get profileBirthYearNone => 'Not set';

  @override
  String get profilePrivacyNote =>
      'This info is only stored on your phone and is never sent anywhere.';

  @override
  String get profileSave => 'Save';

  @override
  String get infoPrivacyTitle => 'Privacy & data';

  @override
  String get infoDeleteHistoryTitle => 'Delete all history?';

  @override
  String get infoDeleteHistoryMessageSignedIn =>
      'All photos and analysis results on this device, along with the backup in your account, will be permanently deleted.';

  @override
  String get infoDeleteHistoryMessageLocal =>
      'All photos and analysis results stored on this device will be permanently deleted.';

  @override
  String get infoDeleteHistoryConfirm => 'Delete history';

  @override
  String get infoDeleteHistoryDone => 'All analysis history deleted';

  @override
  String get infoDeleteAllTitle => 'Delete all data and withdraw consent?';

  @override
  String get infoDeleteAllMessage =>
      'Your history, photos and profile will be permanently deleted, including the backup in your account, and you will be signed out. The app will return to the welcome screen. To delete your account completely, use \"Delete account\" in the Account tab.';

  @override
  String get infoDeleteAllConfirm => 'Delete everything';

  @override
  String get infoPrivacyProcessingTitle => 'Where your photos are processed';

  @override
  String get infoPrivacyProcessingBody =>
      'When you tap \"Analyze now\", your photo is sent over the network to the analysis server. The server processes the photo in memory to produce the results and does not keep the photo after returning them.';

  @override
  String get infoPrivacyDeviceTitle => 'Data stored on your device';

  @override
  String get infoPrivacyDeviceBody =>
      'Original photos, marked-up photos, scores and your profile (name, skin type, year of birth) are stored in the app\'s private storage on your device. Uninstalling the app deletes all of this data.';

  @override
  String get infoPrivacyAccountTitle => 'Account (optional)';

  @override
  String get infoPrivacyAccountBody =>
      'If you sign in, iClever\'s server stores your email, a one-way hashed password, your profile and your analysis results (score, issue types, number of areas, time) to back them up and sync them across devices. If you sign in with Google, we only receive your email, name and Google account ID, never your Google password. Face photos are never uploaded to your account. You can delete your account and all of this data at any time in the Account tab.';

  @override
  String get infoPrivacyPermissionsTitle => 'Permissions';

  @override
  String get infoPrivacyPermissionsBody =>
      'The app only opens the camera or photo library when you choose to take or pick a photo, and only receives the photo you select. The app only writes to your photo library when you tap \"Save image\"; photos saved to the library are not deleted when you delete history or uninstall the app.';

  @override
  String get infoPrivacyLimitsTitle => 'Limits of the results';

  @override
  String get infoDeleteHistoryButton => 'Delete all analysis history';

  @override
  String get infoDeleteAllButton => 'Delete all data and withdraw consent';

  @override
  String get infoPhotoGuideTitle => 'Photo tips';

  @override
  String get infoPhotoLightTitle => 'Even, natural light';

  @override
  String get infoPhotoLightBody =>
      'Face a window or an evenly lit spot. Avoid harsh sunlight, yellow light and shadows on your face, and don\'t use the flash.';

  @override
  String get infoPhotoFramingTitle => 'Let your face fill most of the frame';

  @override
  String get infoPhotoFramingBody =>
      'Hold the phone about one and a half hand spans from your face and look straight ahead, so your whole face is in the photo and in focus.';

  @override
  String get infoPhotoBareSkinTitle => 'Clean, bare skin';

  @override
  String get infoPhotoBareSkinBody =>
      'Wash your face, skip makeup, take off your glasses and keep hair off your forehead and cheeks so the AI can see your skin clearly.';

  @override
  String get infoPhotoNoFilterTitle => 'No filters';

  @override
  String get infoPhotoNoFilterBody =>
      'Turn off beauty mode and camera filters; edited photos give inaccurate results.';

  @override
  String get infoPhotoConsistentTitle => 'Take photos the same way each time';

  @override
  String get infoPhotoConsistentBody =>
      'To make comparisons over time meaningful, take photos in the same place, at the same time of day and in the same lighting.';

  @override
  String get infoAboutTitle => 'About';

  @override
  String get infoAboutAppBody =>
      'The app uses a computer vision model to detect and count skin areas showing signs of: dull skin, age spots, aging, enlarged pores, visible capillaries, acne, melasma and freckles.';

  @override
  String get infoAboutScoreTitle => 'How the skin score works';

  @override
  String get infoAboutScoreBody =>
      'The score starts at 100 and goes down with the number of areas detected in the photo. The score depends on lighting and camera angle, so compare photos taken under the same conditions.';

  @override
  String get infoAboutDeveloperTitle => 'Developer';

  @override
  String get infoAboutNotMedicalTitle => 'Not a medical device';

  @override
  String infoAboutNotMedicalBody(String disclaimer) {
    return '$disclaimer If you are worried about an area of skin, or notice a mole or spot changing quickly, see a doctor.';
  }

  @override
  String get licenseTitle => 'License';

  @override
  String get licenseIntro =>
      'To analyze your skin, start the free trial or enter a license key bought from iClever.';

  @override
  String get licenseTrialButton => 'Start free trial';

  @override
  String get licenseTrialNote => 'One free trial per device.';

  @override
  String get licenseKeyLabel => 'License key';

  @override
  String get licenseKeyHint => 'e.g. CLEV-XXXX-XXXX';

  @override
  String get licenseActivate => 'Activate key';

  @override
  String licenseBuyHint(String url) {
    return 'To buy a key, contact iClever at $url';
  }

  @override
  String get licenseStatusTrial => 'Free trial';

  @override
  String get licenseStatusActive => 'Activated';

  @override
  String get licenseStatusExpired => 'Expired';

  @override
  String get licenseStatusRefresh => 'Connect to the internet to refresh';

  @override
  String get licenseStatusNone => 'Not activated';

  @override
  String licensePlan(String plan) {
    return 'Plan: $plan';
  }

  @override
  String licenseExpires(String date) {
    return 'Expires: $date';
  }

  @override
  String get licenseLifetime => 'No expiry';

  @override
  String licenseKeyShown(String key) {
    return 'Key: $key';
  }

  @override
  String get licenseRefresh => 'Refresh';

  @override
  String get licenseActivated => 'License activated.';

  @override
  String get licenseTrialStarted => 'Free trial started.';

  @override
  String get licenseRefreshed => 'License refreshed.';

  @override
  String get licenseNewKeyTitle => 'Enter another key';

  @override
  String get licenseDataNote =>
      'When you start the trial or activate a key, the app sends iClever\'s license server: the key (if any), a random device ID created by the app, the device type (Android/iPhone) and the app version. No photos are sent.';
}
