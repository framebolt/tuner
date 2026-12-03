import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ne.dart';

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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ne')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Tuner'**
  String get appTitle;

  /// No description provided for @guitarMode.
  ///
  /// In en, this message translates to:
  /// **'Guitar'**
  String get guitarMode;

  /// No description provided for @fluteMode.
  ///
  /// In en, this message translates to:
  /// **'Flute'**
  String get fluteMode;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @tuning.
  ///
  /// In en, this message translates to:
  /// **'Tuning'**
  String get tuning;

  /// No description provided for @standard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standard;

  /// No description provided for @dropD.
  ///
  /// In en, this message translates to:
  /// **'Drop D'**
  String get dropD;

  /// No description provided for @halfStepDown.
  ///
  /// In en, this message translates to:
  /// **'Half Step Down'**
  String get halfStepDown;

  /// No description provided for @fullStepDown.
  ///
  /// In en, this message translates to:
  /// **'Full Step Down'**
  String get fullStepDown;

  /// No description provided for @openG.
  ///
  /// In en, this message translates to:
  /// **'Open G'**
  String get openG;

  /// No description provided for @openD.
  ///
  /// In en, this message translates to:
  /// **'Open D'**
  String get openD;

  /// No description provided for @dadgad.
  ///
  /// In en, this message translates to:
  /// **'DADGAD'**
  String get dadgad;

  /// No description provided for @autoDetect.
  ///
  /// In en, this message translates to:
  /// **'Auto Detect'**
  String get autoDetect;

  /// No description provided for @string.
  ///
  /// In en, this message translates to:
  /// **'String'**
  String get string;

  /// No description provided for @a4Calibration.
  ///
  /// In en, this message translates to:
  /// **'A4 Calibration'**
  String get a4Calibration;

  /// No description provided for @hertz.
  ///
  /// In en, this message translates to:
  /// **'Hz'**
  String get hertz;

  /// No description provided for @inTune.
  ///
  /// In en, this message translates to:
  /// **'In Tune'**
  String get inTune;

  /// No description provided for @flat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get flat;

  /// No description provided for @sharp.
  ///
  /// In en, this message translates to:
  /// **'Sharp'**
  String get sharp;

  /// No description provided for @cents.
  ///
  /// In en, this message translates to:
  /// **'cents'**
  String get cents;

  /// No description provided for @playReferenceTone.
  ///
  /// In en, this message translates to:
  /// **'Play Reference Tone'**
  String get playReferenceTone;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @nepali.
  ///
  /// In en, this message translates to:
  /// **'Nepali'**
  String get nepali;

  /// No description provided for @keepScreenOn.
  ///
  /// In en, this message translates to:
  /// **'Keep Screen On'**
  String get keepScreenOn;

  /// No description provided for @showCents.
  ///
  /// In en, this message translates to:
  /// **'Show Cents'**
  String get showCents;

  /// No description provided for @microphonePermission.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is required for tuning'**
  String get microphonePermission;

  /// No description provided for @grantPermission.
  ///
  /// In en, this message translates to:
  /// **'Grant Permission'**
  String get grantPermission;

  /// No description provided for @lowPa.
  ///
  /// In en, this message translates to:
  /// **'Low Pa'**
  String get lowPa;

  /// No description provided for @lowDha.
  ///
  /// In en, this message translates to:
  /// **'Low Dha'**
  String get lowDha;

  /// No description provided for @lowNi.
  ///
  /// In en, this message translates to:
  /// **'Low Ni'**
  String get lowNi;

  /// No description provided for @sa.
  ///
  /// In en, this message translates to:
  /// **'Sa'**
  String get sa;

  /// No description provided for @re.
  ///
  /// In en, this message translates to:
  /// **'Re'**
  String get re;

  /// No description provided for @ga.
  ///
  /// In en, this message translates to:
  /// **'Ga'**
  String get ga;

  /// No description provided for @tivraMa.
  ///
  /// In en, this message translates to:
  /// **'Tivra Ma'**
  String get tivraMa;

  /// No description provided for @shuddhaMa.
  ///
  /// In en, this message translates to:
  /// **'Shuddha Ma'**
  String get shuddhaMa;

  /// No description provided for @holesClosed.
  ///
  /// In en, this message translates to:
  /// **'Holes Closed'**
  String get holesClosed;

  /// No description provided for @blowingEnd.
  ///
  /// In en, this message translates to:
  /// **'Blowing End'**
  String get blowingEnd;

  /// No description provided for @fluteInfo.
  ///
  /// In en, this message translates to:
  /// **'C Medium Bansuri (Sa = C5)'**
  String get fluteInfo;

  /// No description provided for @guitarInfo.
  ///
  /// In en, this message translates to:
  /// **'Acoustic Guitar Tuner'**
  String get guitarInfo;

  /// No description provided for @noiseGate.
  ///
  /// In en, this message translates to:
  /// **'Noise Gate'**
  String get noiseGate;

  /// No description provided for @sensitivity.
  ///
  /// In en, this message translates to:
  /// **'Sensitivity'**
  String get sensitivity;

  /// No description provided for @resetSettings.
  ///
  /// In en, this message translates to:
  /// **'Reset Settings'**
  String get resetSettings;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @audioProcessedLocally.
  ///
  /// In en, this message translates to:
  /// **'Audio is processed on your device and never saved or uploaded.'**
  String get audioProcessedLocally;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ne'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'ne': return AppLocalizationsNe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
