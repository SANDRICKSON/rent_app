import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ka.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
    Locale('ka'),
  ];

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get noAccount;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid credentials'**
  String get invalidCredentials;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'Server error'**
  String get serverError;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @joinToday.
  ///
  /// In en, this message translates to:
  /// **'Join Life Message AI today'**
  String get joinToday;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get invalidEmail;

  /// No description provided for @registrationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Registration successful'**
  String get registrationSuccess;

  /// No description provided for @pleaseLogin.
  ///
  /// In en, this message translates to:
  /// **'Please login'**
  String get pleaseLogin;

  /// No description provided for @autoLoginSuccess.
  ///
  /// In en, this message translates to:
  /// **'Auto login successful'**
  String get autoLoginSuccess;

  /// No description provided for @registrationCompleted.
  ///
  /// In en, this message translates to:
  /// **'Registration completed'**
  String get registrationCompleted;

  /// No description provided for @autoLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Auto login failed'**
  String get autoLoginFailed;

  /// No description provided for @tones_friendly.
  ///
  /// In en, this message translates to:
  /// **'Friendly Tone'**
  String get tones_friendly;

  /// No description provided for @tones_formal.
  ///
  /// In en, this message translates to:
  /// **'Formal Tone'**
  String get tones_formal;

  /// No description provided for @tones_funny.
  ///
  /// In en, this message translates to:
  /// **'Funny Tone'**
  String get tones_funny;

  /// No description provided for @tones_romantic.
  ///
  /// In en, this message translates to:
  /// **'Romantic Tone'**
  String get tones_romantic;

  /// No description provided for @suggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get suggestions;

  /// No description provided for @upgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get upgrade;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @generate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generate;

  /// No description provided for @generateNewVersion.
  ///
  /// In en, this message translates to:
  /// **'Generate New Version'**
  String get generateNewVersion;

  /// No description provided for @refine.
  ///
  /// In en, this message translates to:
  /// **'Refine'**
  String get refine;

  /// No description provided for @createMeme.
  ///
  /// In en, this message translates to:
  /// **'Create Meme'**
  String get createMeme;

  /// No description provided for @regenerateImage.
  ///
  /// In en, this message translates to:
  /// **'Regenerate Image'**
  String get regenerateImage;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Take/Upload Photo'**
  String get upload;

  /// No description provided for @result.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get result;

  /// No description provided for @refinePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Refine text'**
  String get refinePlaceholder;

  /// No description provided for @placeholderContext.
  ///
  /// In en, this message translates to:
  /// **'Describe image context'**
  String get placeholderContext;

  /// No description provided for @placeholderNoImage.
  ///
  /// In en, this message translates to:
  /// **'Enter request'**
  String get placeholderNoImage;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Life Message AI'**
  String get title;

  /// No description provided for @subtitle.
  ///
  /// In en, this message translates to:
  /// **'Create personalized messages'**
  String get subtitle;

  /// No description provided for @tapToCapture.
  ///
  /// In en, this message translates to:
  /// **'Tap to capture photo'**
  String get tapToCapture;

  /// No description provided for @selectTone.
  ///
  /// In en, this message translates to:
  /// **'Select Tone'**
  String get selectTone;

  /// No description provided for @photoCaptured.
  ///
  /// In en, this message translates to:
  /// **'Photo captured successfully'**
  String get photoCaptured;

  /// No description provided for @generationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Message generated successfully'**
  String get generationSuccess;

  /// No description provided for @refineSuccess.
  ///
  /// In en, this message translates to:
  /// **'Text refined successfully'**
  String get refineSuccess;

  /// No description provided for @imageGenerated.
  ///
  /// In en, this message translates to:
  /// **'Image generated successfully'**
  String get imageGenerated;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get processing;

  /// No description provided for @outputLabel.
  ///
  /// In en, this message translates to:
  /// **'Output Language'**
  String get outputLabel;

  /// No description provided for @generateBtn.
  ///
  /// In en, this message translates to:
  /// **'Generate Message'**
  String get generateBtn;

  /// No description provided for @uploadBtn.
  ///
  /// In en, this message translates to:
  /// **'Take Photo 📷'**
  String get uploadBtn;

  /// No description provided for @imageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Error occurred'**
  String get imageLoadFailed;

  /// No description provided for @pro.
  ///
  /// In en, this message translates to:
  /// **'PRO Version'**
  String get pro;

  /// No description provided for @logoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutTitle;

  /// No description provided for @logoutMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutMessage;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @takePhotoDesc.
  ///
  /// In en, this message translates to:
  /// **'Capture a new photo'**
  String get takePhotoDesc;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @chooseFromGalleryDesc.
  ///
  /// In en, this message translates to:
  /// **'Select from your photos'**
  String get chooseFromGalleryDesc;

  /// No description provided for @photoSelected.
  ///
  /// In en, this message translates to:
  /// **'Photo selected successfully'**
  String get photoSelected;

  /// No description provided for @imagePickerError.
  ///
  /// In en, this message translates to:
  /// **'Failed to pick image'**
  String get imagePickerError;

  /// No description provided for @selectPhotoSource.
  ///
  /// In en, this message translates to:
  /// **'Select Photo Source'**
  String get selectPhotoSource;

  /// No description provided for @tapToSelectPhoto.
  ///
  /// In en, this message translates to:
  /// **'Tap to take photo or choose from gallery'**
  String get tapToSelectPhoto;

  /// No description provided for @loginError.
  ///
  /// In en, this message translates to:
  /// **'Login Error! Try Again!'**
  String get loginError;

  /// No description provided for @loginToContinue.
  ///
  /// In en, this message translates to:
  /// **'Login to Continue'**
  String get loginToContinue;

  /// No description provided for @deleteLog.
  ///
  /// In en, this message translates to:
  /// **'DeleteLog'**
  String get deleteLog;

  /// No description provided for @fetchLogsError.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch logs'**
  String get fetchLogsError;

  /// No description provided for @emptySecretWarning.
  ///
  /// In en, this message translates to:
  /// **'Type a secret message first!'**
  String get emptySecretWarning;

  /// No description provided for @transmissionFailed.
  ///
  /// In en, this message translates to:
  /// **'transmission Failed'**
  String get transmissionFailed;

  /// No description provided for @deleteConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this intel?'**
  String get deleteConfirmation;

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Delete Failed'**
  String get deleteFailed;

  /// No description provided for @alert.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get alert;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'ok'**
  String get ok;

  /// No description provided for @confirmation.
  ///
  /// In en, this message translates to:
  /// **'confirmation'**
  String get confirmation;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @secretAgentTitle.
  ///
  /// In en, this message translates to:
  /// **'TOP SECRET PANEL'**
  String get secretAgentTitle;

  /// No description provided for @liveConnection.
  ///
  /// In en, this message translates to:
  /// **'Live Connection'**
  String get liveConnection;

  /// No description provided for @secretInputHint.
  ///
  /// In en, this message translates to:
  /// **'Enter classified info...'**
  String get secretInputHint;

  /// No description provided for @recentTransmissions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transmissions'**
  String get recentTransmissions;

  /// No description provided for @noIntelligenceYet.
  ///
  /// In en, this message translates to:
  /// **'No intelligence gathered yet...'**
  String get noIntelligenceYet;

  /// No description provided for @transmit.
  ///
  /// In en, this message translates to:
  /// **'TRANSMIT'**
  String get transmit;

  /// No description provided for @secretAgent.
  ///
  /// In en, this message translates to:
  /// **'Secret Agent'**
  String get secretAgent;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ka'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ka':
      return AppLocalizationsKa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
