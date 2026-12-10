import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('ja'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// Dismisses a sheet or dialog without doing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Default confirm label of the single-field text input sheet.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// Generic destructive confirm label.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// Generic label to finish or close a flow.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// Generic acknowledgement button.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// Generic retry button after a failed action.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// Generic edit button.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// Generic close button or tooltip.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// A duration in whole minutes, abbreviated, as shown on cards, decks and history rows ("10 min"). The Chinese UI deliberately uses the Latin abbreviation too.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String commonDurationMinutes(int count);

  /// Dock tab: the room the user is in.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get navRoom;

  /// Dock tab: the card library and decks.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get navLibrary;

  /// Dock tab: profile, history and settings.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get navMe;

  /// Title of the fallback screen shown when app initialisation fails; the raw error is shown below it.
  ///
  /// In en, this message translates to:
  /// **'CoFit couldn\'t start'**
  String get startupFailedTitle;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Squat'**
  String get motionSquat;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Lunge'**
  String get motionLunge;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Push-up'**
  String get motionPushup;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Run in place'**
  String get motionRunInPlace;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Jumping jack'**
  String get motionJumpingJack;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'High knees'**
  String get motionHighKnees;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Plank'**
  String get motionPlank;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Crunch'**
  String get motionCrunch;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Leg raise'**
  String get motionLegRaise;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Side stretch'**
  String get motionSideStretch;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Cat-cow'**
  String get motionCatCow;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Forward fold'**
  String get motionForwardFold;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Sit-to-stand'**
  String get motionSitToStand;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Desk push-up'**
  String get motionDeskPushup;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Wall sit'**
  String get motionWallSit;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Calf raise'**
  String get motionCalfRaise;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Glute bridge'**
  String get motionGluteBridge;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Dumbbell curl'**
  String get motionBicepsCurl;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Shoulder press'**
  String get motionShoulderPress;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Step jack'**
  String get motionStepJack;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Fast march'**
  String get motionFastMarch;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get motionWalk;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Skater hop'**
  String get motionSkater;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Burpee'**
  String get motionBurpee;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Mountain climber'**
  String get motionMountainClimber;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Jump rope'**
  String get motionJumpRope;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Standing cross crunch'**
  String get motionStandingCrossCrunch;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Side plank'**
  String get motionSidePlank;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Bicycle crunch'**
  String get motionBicycleCrunch;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Russian twist'**
  String get motionRussianTwist;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Dead bug'**
  String get motionDeadBug;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Bird dog'**
  String get motionBirdDog;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Shoulder blade squeeze'**
  String get motionShoulderSqueeze;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Seated twist'**
  String get motionSeatedTwist;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Neck and shoulder stretch'**
  String get motionNeckStretch;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Deep breathing'**
  String get motionBreathing;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Downward dog'**
  String get motionDownwardDog;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Child\'s pose'**
  String get motionChildPose;

  /// Name of an exercise movement, shown in the movement picker, card detail and the pre-sign-in demo room.
  ///
  /// In en, this message translates to:
  /// **'Hip stretch'**
  String get motionHipStretch;

  /// Intensity label of a card (how hard it is). Used by the demo room; official cards carry their own labels as data.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get intensityEasy;

  /// Intensity label of a card (how hard it is). Used by the demo room; official cards carry their own labels as data.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get intensityModerate;

  /// Intensity label of a card (how hard it is). Used by the demo room; official cards carry their own labels as data.
  ///
  /// In en, this message translates to:
  /// **'Challenging'**
  String get intensityChallenging;

  /// Status line on the splash screen right after sign-in, while the realtime connection is being set up.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get authBootstrapConnecting;

  /// Status line on the splash screen right after sign-in, while the rooms the user has joined are being loaded.
  ///
  /// In en, this message translates to:
  /// **'Loading your rooms…'**
  String get authBootstrapLoadingRooms;

  /// Status line on the splash screen right after sign-in, while the user's cards and decks are being loaded.
  ///
  /// In en, this message translates to:
  /// **'Getting your cards ready…'**
  String get authBootstrapLoadingCards;

  /// Status line on the splash screen right after sign-in, while a workout that was interrupted when the app was closed is being restored.
  ///
  /// In en, this message translates to:
  /// **'Restoring your workout…'**
  String get authBootstrapRestoringSession;

  /// Status line on the splash screen when start-up loading has finished, just before the main screen appears.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get authBootstrapReady;

  /// Status line on the splash screen when start-up loading failed; the app opens anyway and loads what it can.
  ///
  /// In en, this message translates to:
  /// **'Trouble connecting. Let\'s head in anyway.'**
  String get authBootstrapFailed;

  /// Tagline under the CoFit logo on the sign-in page.
  ///
  /// In en, this message translates to:
  /// **'Work out with friends in one virtual gym'**
  String get authTagline;

  /// Label of the Sign in with Apple button on the sign-in page. Use Apple's approved wording for the language.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get authSignInWithApple;

  /// Label of the Sign in with Google button on the sign-in page.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get authSignInWithGoogle;

  /// Divider between the Apple / Google buttons and the email sign-in option on the sign-in page.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOrDivider;

  /// Text button on the sign-in page that reveals the email and password form.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get authUseEmail;

  /// Label of the email field on the sign-in form, and of the email row in the Account section of the Me page.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// Validation message under the email field when it is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter your email.'**
  String get authEmailRequired;

  /// Validation message under the email field when the text is not an email address.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email.'**
  String get authEmailInvalid;

  /// Label of the password field on the sign-in form.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// Validation message under the password field when it is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get authPasswordRequired;

  /// Validation message under the password field when the password is shorter than the minimum length {count}.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Use at least 1 character.} other{Use at least {count} characters.}}'**
  String authPasswordTooShort(int count);

  /// Submit button of the email form when signing in to an existing account.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// Submit button of the email form when creating a new account.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get authRegister;

  /// Text button under the email form, shown while creating an account; switches the form to sign-in.
  ///
  /// In en, this message translates to:
  /// **'Have an account? Sign in'**
  String get authSwitchToSignIn;

  /// Text button under the email form, shown while signing in; switches the form to account creation.
  ///
  /// In en, this message translates to:
  /// **'No account? Sign up'**
  String get authSwitchToRegister;

  /// Text button under the email form that sends a password reset email to the address typed in the email field.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get authForgotPassword;

  /// Error shown on the sign-in page when Sign in with Apple fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in with Apple. Please try again.'**
  String get authAppleSignInFailed;

  /// Error shown on the sign-in page when Sign in with Google fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in with Google. Please try again.'**
  String get authGoogleSignInFailed;

  /// Error shown on the sign-in page when signing in or signing up with email and password is rejected and no more specific reason is available.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Please try again.'**
  String get authEmailAuthFailed;

  /// Error shown on the sign-in page when email sign-in or sign-up fails for an unknown reason.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authUnknownError;

  /// Error shown when the user taps the Forgot password button (authForgotPassword — quote the same wording) while the email field is empty or invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email in the email field first, then tap “Forgot password”.'**
  String get authResetNeedsEmail;

  /// Confirmation shown on the sign-in page after the password reset email was sent. {email} is the address the user typed.
  ///
  /// In en, this message translates to:
  /// **'We sent a password reset email to {email}. Check your inbox.'**
  String authResetEmailSent(String email);

  /// Error shown on the sign-in page when sending the password reset email fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the reset email. Please try again.'**
  String get authResetEmailFailed;

  /// Footer of the sign-in page. The text inside <terms>…</terms> and inside <privacy>…</privacy> becomes a tappable link to that document. Keep both tag pairs exactly as written; move them wherever the sentence needs them.
  ///
  /// In en, this message translates to:
  /// **'By signing in, you agree to the <terms>Terms of Use</terms> and <privacy>Privacy Policy</privacy>.'**
  String get authLegalConsent;

  /// Title at the top of the Me page (profile, stats and settings); matches the dock tab.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get authMeTitle;

  /// Caption under the number of rooms the user has joined, in the three-tile stats row of the Me page. Must be very short (one line in a narrow tile).
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get authMeStatRooms;

  /// Caption under the number of decks the user has, in the stats row of the Me page. Must be very short.
  ///
  /// In en, this message translates to:
  /// **'Decks'**
  String get authMeStatDecks;

  /// Caption under the number of exercise cards the user has, in the stats row of the Me page. Must be very short.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get authMeStatCards;

  /// Section heading on the Me page above the workout totals.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get authMeGroupWorkouts;

  /// Row label on the Me page: total time the user has spent working out. Tapping opens workout history.
  ///
  /// In en, this message translates to:
  /// **'Total time'**
  String get authMeTotalDuration;

  /// Value at the end of the Total time row: total workout time in whole minutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String authMeTotalDurationValue(int minutes);

  /// Row label on the Me page: how many workouts (cards played to the end) the user has completed.
  ///
  /// In en, this message translates to:
  /// **'Workouts completed'**
  String get authMeSessionCount;

  /// Value at the end of the Workouts completed row: the number of completed workouts. Add a counter word if the language needs one; English shows the bare number.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String authMeSessionCountValue(int count);

  /// Section heading on the Me page above the room entries.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get authMeGroupRooms;

  /// Row on the Me page that opens the list of rooms the user has joined.
  ///
  /// In en, this message translates to:
  /// **'My rooms'**
  String get authMeMyRooms;

  /// Value at the end of the My rooms row: how many rooms the user has joined. Add a counter word if the language needs one; English shows the bare number.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String authMeRoomCountValue(int count);

  /// Row on the Me page that opens the public room directory.
  ///
  /// In en, this message translates to:
  /// **'Find public rooms'**
  String get authMeDiscoverRooms;

  /// Row on the Me page that opens the page for creating a new room.
  ///
  /// In en, this message translates to:
  /// **'Create a room'**
  String get authMeCreateRoom;

  /// Section heading on the Me page above the notification settings.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get authMeGroupNotifications;

  /// Label of the switch on the Me page that turns push notifications on or off for when someone in one of the user's rooms starts a workout. May wrap to two lines.
  ///
  /// In en, this message translates to:
  /// **'Notify me when a friend starts a workout'**
  String get authMePartnerStartPush;

  /// Row on the Me page shown when notifications for CoFit are disabled in the iOS Settings app.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off in system settings'**
  String get authMeSystemNotificationsOff;

  /// Action text at the end of the row authMeSystemNotificationsOff; tapping opens the iOS Settings page for CoFit.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get authMeOpenSettings;

  /// Section heading on the Me page above nickname and email.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get authMeGroupAccount;

  /// Label of the nickname row on the Me page, and of the text field in the sheet for editing the nickname.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get authNicknameLabel;

  /// Value of the email row on the Me page when the account has no email address.
  ///
  /// In en, this message translates to:
  /// **'Not linked'**
  String get authMeEmailNotLinked;

  /// Section heading on the Me page above the links to the legal documents.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get authMeGroupAbout;

  /// Row on the Me page that opens the privacy policy in the browser.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get authPrivacyPolicy;

  /// Row on the Me page that opens the terms of use in the browser.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get authTermsOfUse;

  /// Button at the bottom of the Me page that signs the user out.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get authSignOut;

  /// Link at the bottom of the Me page that starts account deletion, and the confirm button of the confirmation that follows.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get authDeleteAccount;

  /// Button under the user's buddy (their character) on the Me page that opens buddy customisation.
  ///
  /// In en, this message translates to:
  /// **'Edit buddy'**
  String get authMeEditBuddy;

  /// Display name shown on the Me page when the user has neither a nickname nor an email address.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get authAnonymousName;

  /// Title of the sheet for changing the nickname, opened from the Me page.
  ///
  /// In en, this message translates to:
  /// **'Edit nickname'**
  String get authEditNicknameTitle;

  /// Snackbar on the Me page when saving the new nickname fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your nickname. Please try again.'**
  String get authNicknameSaveFailed;

  /// Snackbar on the Me page when a legal document link could not be opened in the browser. {url} is the web address.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open {url}'**
  String authOpenLinkFailed(String url);

  /// Snackbar on the Me page when changing the notification switch fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the setting. Please try again.'**
  String get authSettingSaveFailed;

  /// Snackbar on the Me page when the iOS Settings app could not be opened automatically; tells the user where to allow notifications. Use the names the iOS Settings app shows in this language.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications in Settings → CoFit → Notifications.'**
  String get authEnableNotificationsHint;

  /// Title of the confirmation shown before deleting the account.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get authDeleteAccountConfirmTitle;

  /// Body of the confirmation shown before deleting the account: lists what is removed and that it cannot be undone.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your profile and nickname, all your decks and custom cards, and your workout history. You\'ll also leave every room, and rooms you created will be deleted. This can\'t be undone.'**
  String get authDeleteAccountConfirmMessage;

  /// Snackbar when account deletion needs a recent sign-in and the app cannot re-authenticate silently (email accounts).
  ///
  /// In en, this message translates to:
  /// **'For your security, sign out and sign in again before deleting your account.'**
  String get authDeleteAccountReauthRequired;

  /// Snackbar when account deletion fails for any other reason.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete your account. Check your connection and try again.'**
  String get authDeleteAccountFailed;

  /// Sign-in error: the email address is malformed.
  ///
  /// In en, this message translates to:
  /// **'That email address doesn\'t look right.'**
  String get authErrorInvalidEmail;

  /// Sign-in error: no account with this email, or the password is wrong (Firebase does not say which).
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get authErrorWrongCredentials;

  /// Sign-up error: the email is already registered.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Try signing in instead.'**
  String get authErrorEmailInUse;

  /// Sign-up error: the password does not meet the minimum strength (6 characters).
  ///
  /// In en, this message translates to:
  /// **'Password is too weak. Use at least 6 characters.'**
  String get authErrorWeakPassword;

  /// Sign-in error: the account was disabled by the developer.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get authErrorUserDisabled;

  /// Sign-in error: rate limited by the server.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get authErrorTooManyRequests;

  /// Sign-in error: no network.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect. Check your connection and try again.'**
  String get authErrorNetwork;

  /// Headline of the first-run page shown after the first sign-in, above the user's new buddy (their character).
  ///
  /// In en, this message translates to:
  /// **'Your buddy is ready'**
  String get profileOnboardingTitle;

  /// Line under the headline of the first-run page, asking the user to choose a nickname.
  ///
  /// In en, this message translates to:
  /// **'Pick a name so friends can spot you in the room'**
  String get profileOnboardingSubtitle;

  /// Label above the row of body color swatches on the first-run page.
  ///
  /// In en, this message translates to:
  /// **'Pick a color. You can change it later.'**
  String get profileOnboardingColorLabel;

  /// Label of the nickname field on the first-run page.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get profileNicknameLabel;

  /// Validation message under the nickname field on the first-run page when it is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter a nickname.'**
  String get profileNicknameRequired;

  /// Validation message under the nickname field on the first-run page when the nickname is longer than the maximum length {count}.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Nicknames can be at most 1 character.} other{Nicknames can be at most {count} characters.}}'**
  String profileNicknameTooLong(int count);

  /// Button on the first-run page that saves the nickname and opens the app.
  ///
  /// In en, this message translates to:
  /// **'Enter CoFit'**
  String get profileEnterApp;

  /// Error on the first-run page when saving the nickname fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Please try again.'**
  String get profileSaveFailed;

  /// Small title at the top of the demo room, an interactive preview shown before sign-in.
  ///
  /// In en, this message translates to:
  /// **'Demo room'**
  String get tourTitle;

  /// Button at the top of the demo room that leaves the demo and goes to the sign-in page.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get tourSkip;

  /// Title shown at the top of the demo room while the user's hand of exercise cards is open for picking.
  ///
  /// In en, this message translates to:
  /// **'Choose your next card'**
  String get tourFocusTitle;

  /// First hint bubble in the demo room, pointing at the user's own character (buddy), which has a glow around it.
  ///
  /// In en, this message translates to:
  /// **'The glowing buddy is you'**
  String get tourHintSelf;

  /// Second hint bubble in the demo room: how to play an exercise card from the hand at the bottom of the screen.
  ///
  /// In en, this message translates to:
  /// **'Tap your hand at the bottom, then swipe the middle card up to start a workout'**
  String get tourHintPlay;

  /// Third hint bubble in the demo room, shown after the user plays a card: explains the other characters in the room.
  ///
  /// In en, this message translates to:
  /// **'Friends show up as buddies in the same room, and you can all see what each other is doing in real time'**
  String get tourHintFriends;

  /// Note under the countdown in the demo room: the demo workout only lasts {seconds} seconds, whereas a real workout lasts as long as the card says.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{Shortened to 1 second for the demo. In a real room, the timer follows the card.} other{Shortened to {seconds} seconds for the demo. In a real room, the timer follows the card.}}'**
  String tourShortenedNote(int seconds);

  /// Title of the card shown in the demo room after the demo workout ends.
  ///
  /// In en, this message translates to:
  /// **'That\'s one workout in CoFit'**
  String get tourFinishTitle;

  /// Body of the card shown in the demo room after the demo workout ends.
  ///
  /// In en, this message translates to:
  /// **'Sign in, create a room, and invite your friends to work out together in the same room.'**
  String get tourFinishBody;

  /// Main button of the card shown after the demo workout ends; goes to the sign-in page.
  ///
  /// In en, this message translates to:
  /// **'Sign in and invite friends'**
  String get tourFinishCta;

  /// Name under a made-up character in the demo room. It must be obvious that this is an example, not a real person. {label} is a single letter: A, B or C.
  ///
  /// In en, this message translates to:
  /// **'Sample {label}'**
  String tourSampleNickname(String label);

  /// Name under the user's own character (buddy) in the demo room.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get tourSelfName;

  /// Status chip above the user's own character in the demo room while they are not working out. Keep it to one short word.
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get tourSelfIdleChip;

  /// Exercise card type name. Shown on cards, filters, the card form and workout history.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get actionTypeStrength;

  /// Exercise card type name. Shown on cards, filters, the card form and workout history.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get actionTypeCardio;

  /// Exercise card type name. Shown on cards, filters, the card form and workout history.
  ///
  /// In en, this message translates to:
  /// **'Core'**
  String get actionTypeCore;

  /// Exercise card type name. Shown on cards, filters, the card form and workout history.
  ///
  /// In en, this message translates to:
  /// **'Flexibility'**
  String get actionTypeFlexibility;

  /// Card library: heading of the section listing strength cards.
  ///
  /// In en, this message translates to:
  /// **'Strength training'**
  String get actionLibrarySectionStrength;

  /// Card library: heading of the section listing cardio cards.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get actionLibrarySectionCardio;

  /// Small badge on a card: the card ships with the app.
  ///
  /// In en, this message translates to:
  /// **'Official'**
  String get actionCardSourceOfficial;

  /// Small badge on a card: the user made this card themselves.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get actionCardSourceCustom;

  /// Small badge on a card: the card was shared by a friend.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get actionCardSourceFriend;

  /// Card preview in the card form: shown in place of the name while the name field is empty.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get actionCardUnnamed;

  /// Compact duration in seconds, shown on the card preview for cards shorter than a minute. Example: 45 sec.
  ///
  /// In en, this message translates to:
  /// **'{seconds} sec'**
  String actionDurationSeconds(int seconds);

  /// Name of an amount kind on a card: number of repetitions. Chip label in the card form and title of the input sheet.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get actionAmountKindReps;

  /// Name of an amount kind on a card: weight used. Chip label in the card form and title of the input sheet.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get actionAmountKindWeight;

  /// Name of an amount kind on a card: distance covered. Chip label in the card form and title of the input sheet.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get actionAmountKindDistance;

  /// An amount of repetitions shown on cards and workout history. {value} is the number already formatted as text (15 or 2.5); {count} is the same number, only used to pick singular or plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{value} rep} other{{value} reps}}'**
  String actionAmountReps(num count, String value);

  /// A weight in kilograms shown on cards and workout history. {value} is the number as text. Example: 5 kg.
  ///
  /// In en, this message translates to:
  /// **'{value} kg'**
  String actionAmountWeight(String value);

  /// A distance in metres shown on cards and workout history. {value} is the number as text. Example: 200 m.
  ///
  /// In en, this message translates to:
  /// **'{value} m'**
  String actionAmountDistance(String value);

  /// Card form: label of the number field when entering how many repetitions.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get actionCardFormAmountInputReps;

  /// Card form: label of the number field when entering the weight, with its unit.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get actionCardFormAmountInputWeight;

  /// Card form: label of the number field when entering the distance, with its unit.
  ///
  /// In en, this message translates to:
  /// **'Distance (m)'**
  String get actionCardFormAmountInputDistance;

  /// Card form: label of the number field for an amount kind this app version has no name for. {kind} is the raw kind id, {unit} its unit.
  ///
  /// In en, this message translates to:
  /// **'{kind} ({unit})'**
  String actionCardFormAmountInputOther(String kind, String unit);

  /// Card form: chip of an amount kind that already has a value. {kind} is the kind name (Reps), {amount} the formatted amount (15 reps).
  ///
  /// In en, this message translates to:
  /// **'{kind}: {amount}'**
  String actionCardFormAmountChipSelected(String kind, String amount);

  /// Card form: confirm button of the sheet where the user types an amount.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get actionCardFormAmountConfirm;

  /// Card form: validation error when the typed amount is not a number above zero.
  ///
  /// In en, this message translates to:
  /// **'Enter a number greater than 0'**
  String get actionCardFormAmountInvalid;

  /// Card detail: snackbar after the card was added to a deck. {deck} is the deck name typed by the user.
  ///
  /// In en, this message translates to:
  /// **'Added to “{deck}”'**
  String actionCardAddedToDeck(String deck);

  /// Card detail: title of the confirmation before deleting a card the user made. {name} is the card name.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String actionCardDeleteTitle(String name);

  /// Card detail: body of the delete confirmation when the card is not in any deck.
  ///
  /// In en, this message translates to:
  /// **'This card isn\'t in any deck. This can\'t be undone.'**
  String get actionCardDeleteMessageNoDecks;

  /// Card detail: body of the delete confirmation when the card is used in decks. {count} is how many decks, {decks} their names joined by the list separator.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{It will also be removed from 1 deck ({decks}).} other{It will also be removed from {count} decks ({decks}).}} This can\'t be undone.'**
  String actionCardDeleteMessageInDecks(int count, String decks);

  /// Separator placed between names when several deck names are listed inside a sentence. Keep the trailing space in languages that use one.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get actionNameListSeparator;

  /// Card detail: snackbar after a card was deleted. {name} is the card name.
  ///
  /// In en, this message translates to:
  /// **'Deleted “{name}”'**
  String actionCardDeleted(String name);

  /// Card detail: snackbar when deleting a card failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the card. Please try again.'**
  String get actionCardDeleteFailed;

  /// Card detail: caption under the buddy preview when the card has no movement of its own and uses the default movement of its type. {type} is the type name (Strength).
  ///
  /// In en, this message translates to:
  /// **'Default for {type}'**
  String actionCardMotionTypeDefault(String type);

  /// Button on the card detail that opens the edit form for a card the user made; also the title of that form.
  ///
  /// In en, this message translates to:
  /// **'Edit card'**
  String get actionCardEdit;

  /// Card detail: destructive button that deletes a card the user made.
  ///
  /// In en, this message translates to:
  /// **'Delete card'**
  String get actionCardDelete;

  /// Number of cards in a deck, shown at the end of a deck row in pickers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card} other{{count} cards}}'**
  String actionDeckCardCount(int count);

  /// Create a new exercise card: banner in the card library, title of the form and its submit button.
  ///
  /// In en, this message translates to:
  /// **'Create card'**
  String get actionCardCreate;

  /// Card library: snackbar after a new card was created.
  ///
  /// In en, this message translates to:
  /// **'Card created'**
  String get actionCardCreated;

  /// Card library: first tab, all cards grouped by type.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get actionLibraryTabCards;

  /// Card library: second tab, the decks the user put together.
  ///
  /// In en, this message translates to:
  /// **'Decks'**
  String get actionLibraryTabDecks;

  /// Card library: one line under the Create card banner title.
  ///
  /// In en, this message translates to:
  /// **'Make it fit how you work out · share with friends'**
  String get actionLibraryCreateCardHint;

  /// Card library: link at the end of a type section heading that opens the full list of that type.
  ///
  /// In en, this message translates to:
  /// **'All ›'**
  String get actionLibrarySeeAll;

  /// Create a new deck: the dashed row at the end of the deck list and the title of the naming dialog.
  ///
  /// In en, this message translates to:
  /// **'New deck'**
  String get actionDeckNew;

  /// Snackbar when creating a deck failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the deck. Please try again.'**
  String get actionDeckCreateFailed;

  /// Snackbar after a deck was made the one whose cards are in the hand. {deck} is the deck name.
  ///
  /// In en, this message translates to:
  /// **'Now using “{deck}”'**
  String actionDeckSetActiveDone(String deck);

  /// Title of the dialog for renaming a deck.
  ///
  /// In en, this message translates to:
  /// **'Rename deck'**
  String get actionDeckRenameTitle;

  /// Snackbar when renaming a deck failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t rename the deck. Please try again.'**
  String get actionDeckRenameFailed;

  /// Title of the confirmation before deleting a deck. {deck} is the deck name.
  ///
  /// In en, this message translates to:
  /// **'Delete the deck “{deck}”?'**
  String actionDeckDeleteTitle(String deck);

  /// Body of the delete-deck confirmation when the deck is not the one in use.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get actionDeckDeleteMessage;

  /// Body of the delete-deck confirmation when the deck is the one in use and another deck will take over. {next} is the name of the deck that takes over.
  ///
  /// In en, this message translates to:
  /// **'This deck is in use. After deleting it you\'ll be using “{next}”. This can\'t be undone.'**
  String actionDeckDeleteMessageActiveNext(String next);

  /// Snackbar after a deck was deleted. {deck} is the deck name.
  ///
  /// In en, this message translates to:
  /// **'Deleted “{deck}”'**
  String actionDeckDeleted(String deck);

  /// Snackbar after the deck in use was deleted and another deck took over. {deck} is the deleted deck, {next} the deck now in use.
  ///
  /// In en, this message translates to:
  /// **'Deleted “{deck}” · now using “{next}”'**
  String actionDeckDeletedSwitched(String deck, String next);

  /// Snackbar when deleting a deck failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the deck. Please try again.'**
  String get actionDeckDeleteFailed;

  /// Card form: text of the Movement row when no movement is chosen, so the default movement of the card type is used. {type} is the type name.
  ///
  /// In en, this message translates to:
  /// **'Type default ({type})'**
  String actionCardFormMotionTypeDefault(String type);

  /// Card form: error under the submit button when saving the card failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Please try again.'**
  String get actionCardFormSaveFailed;

  /// Card form: label of the card name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get actionCardFormName;

  /// Card form: placeholder of the card name field, an example exercise name.
  ///
  /// In en, this message translates to:
  /// **'e.g. Kettlebell swing'**
  String get actionCardFormNameHint;

  /// Card form: label above the four type choices.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get actionCardFormType;

  /// Card form: label above the row that picks which movement the buddy performs.
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get actionCardFormMotion;

  /// Card form: label above the duration choices.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get actionCardFormDuration;

  /// Card form: duration choice chip in seconds. Keep it as short as possible. Example: 30s.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String actionCardFormPresetSeconds(int seconds);

  /// Card form: duration choice chip in minutes. Keep it as short as possible. Example: 2 min.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String actionCardFormPresetMinutes(int minutes);

  /// Card form: duration chip that lets the user type their own duration.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get actionCardFormDurationCustom;

  /// Card form: label of the field where the user types a duration in seconds.
  ///
  /// In en, this message translates to:
  /// **'Custom duration (seconds)'**
  String get actionCardFormDurationCustomLabel;

  /// Card form: label above the optional intensity choices (Easy / Moderate / Challenging).
  ///
  /// In en, this message translates to:
  /// **'Intensity (optional)'**
  String get actionCardFormIntensity;

  /// Card form: label above the optional amount chips (reps, weight, distance); several can be chosen.
  ///
  /// In en, this message translates to:
  /// **'How much (optional, pick any)'**
  String get actionCardFormAmounts;

  /// Card form: submit button when editing an existing card.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get actionCardFormSaveChanges;

  /// Deck detail: snackbar when saving the card order or the card list failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Please try again.'**
  String get actionDeckSaveFailed;

  /// Badge on the deck whose cards are currently in the hand.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get actionDeckActiveBadge;

  /// Deck detail: name shown for a row whose card no longer exists.
  ///
  /// In en, this message translates to:
  /// **'Deleted card'**
  String get actionDeckCardDeleted;

  /// My decks tab: second line of a deck that has no cards; tapping the row opens it.
  ///
  /// In en, this message translates to:
  /// **'Empty · add your first card ›'**
  String get actionDeckRowEmpty;

  /// Deck row menu: make this the deck whose cards are in the hand.
  ///
  /// In en, this message translates to:
  /// **'Use as hand'**
  String get actionDeckMenuSetActive;

  /// Deck row menu: rename the deck.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get actionDeckMenuRename;

  /// Deck row menu: delete the deck.
  ///
  /// In en, this message translates to:
  /// **'Delete deck'**
  String get actionDeckMenuDelete;

  /// Deck naming dialog: label of the name field.
  ///
  /// In en, this message translates to:
  /// **'Deck name'**
  String get actionDeckNameLabel;

  /// Deck naming dialog: validation error. {max} is the maximum number of characters.
  ///
  /// In en, this message translates to:
  /// **'Use 1–{max} characters'**
  String actionDeckNameInvalid(int max);

  /// Deck switcher popover in the room: last row, opens the full deck list.
  ///
  /// In en, this message translates to:
  /// **'See all decks →'**
  String get actionDeckSwitcherSeeAll;

  /// Movement picker in the card form: title.
  ///
  /// In en, this message translates to:
  /// **'Choose a movement'**
  String get actionMotionPickerTitle;

  /// Movement picker: explanation under the title. The buddy is the user's little character in the room.
  ///
  /// In en, this message translates to:
  /// **'Your buddy does this movement in the room. Skip it to use the default for the card\'s type.'**
  String get actionMotionPickerHint;

  /// Movement picker: heading of the section holding the "type default" choice.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get actionMotionPickerDefaultSection;

  /// Movement picker: the choice that uses the default movement of the card type.
  ///
  /// In en, this message translates to:
  /// **'Type default'**
  String get actionMotionPickerTypeDefault;

  /// Hand of cards in the room: shown when the deck in use has no cards.
  ///
  /// In en, this message translates to:
  /// **'This deck has no cards yet'**
  String get actionFanEmpty;

  /// Hand of cards in the room: hint above the focused card. {card} is the card name.
  ///
  /// In en, this message translates to:
  /// **'↑ Swipe up to play · {card}'**
  String actionFanSwipeHint(String card);

  /// Workout history page: title.
  ///
  /// In en, this message translates to:
  /// **'Workout history'**
  String get actionHistoryTitle;

  /// Workout history page: button in the top bar that opens the AI coach (beta).
  ///
  /// In en, this message translates to:
  /// **'AI coach'**
  String get actionHistoryCoachEntry;

  /// Workout history page: shown when the list could not be loaded, above a retry button.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your workouts'**
  String get actionHistoryLoadFailed;

  /// Workout history page: title of the empty state.
  ///
  /// In en, this message translates to:
  /// **'No workouts yet'**
  String get actionHistoryEmptyTitle;

  /// Workout history page: body of the empty state.
  ///
  /// In en, this message translates to:
  /// **'Head back to the room and play your first exercise card'**
  String get actionHistoryEmptyBody;

  /// Workout history page: button of the empty state, goes to the room.
  ///
  /// In en, this message translates to:
  /// **'Go to room'**
  String get actionHistoryGoToRoom;

  /// Workout history: heading of the group of workouts done today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get actionHistoryToday;

  /// Workout history: heading of the group of workouts done yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get actionHistoryYesterday;

  /// Workout history: note at the end of the list.
  ///
  /// In en, this message translates to:
  /// **'Showing your 100 most recent workouts'**
  String get actionHistoryLimitNote;

  /// Workout history: label of the summary card for the last 7 days.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get actionHistoryThisWeek;

  /// Workout history: number of workouts in the last 7 days, shown large in the summary card next to the total minutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 workout} other{{count} workouts}}'**
  String actionHistoryWeekWorkouts(int count);

  /// Scene tag on an exercise card: no jumping or stomping, neighbours will not hear it. Short label on filter chips in the card library and on the card detail.
  ///
  /// In en, this message translates to:
  /// **'Quiet'**
  String get actionTagQuiet;

  /// Scene tag on an exercise card: can be done at the office next to your desk, standing or sitting, no mat. Short label on filter chips and on the card detail.
  ///
  /// In en, this message translates to:
  /// **'At your desk'**
  String get actionTagDesk;

  /// Scene tag on an exercise card: you will not break a sweat, fine in work clothes. Short label on filter chips and on the card detail.
  ///
  /// In en, this message translates to:
  /// **'No sweat'**
  String get actionTagNoSweat;

  /// Scene tag on an exercise card: can be done on a bed or sofa. Short label on filter chips and on the card detail.
  ///
  /// In en, this message translates to:
  /// **'Bed or sofa'**
  String get actionTagBed;

  /// Scene tag on an exercise card: the move is walking or marching, phone can stay in your pocket. Short label on filter chips and on the card detail.
  ///
  /// In en, this message translates to:
  /// **'Walking'**
  String get actionTagWalk;

  /// Card library: shown when the selected scene filters match no card.
  ///
  /// In en, this message translates to:
  /// **'No cards fit all of these'**
  String get actionLibraryFilterEmpty;

  /// Card library: button that clears the selected scene filters, shown with the empty state.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get actionLibraryFilterClear;

  /// Name of the single deck created for a new user when the official decks could not be prepared. After creation it is the user's own content.
  ///
  /// In en, this message translates to:
  /// **'My deck'**
  String get actionDeckSeedFallback;

  /// Card library: shown instead of the card list when loading failed; a retry button follows.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the cards. Check your connection and try again.'**
  String get actionCardsLoadFailed;

  /// Card library, decks tab: shown instead of the deck list when loading failed; a retry button follows.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your decks. Check your connection and try again.'**
  String get actionDecksLoadFailed;

  /// Heading of the user's own decks in the Decks tab of the card library.
  ///
  /// In en, this message translates to:
  /// **'My decks'**
  String get actionDeckSectionMine;

  /// Heading of the official decks in the Decks tab of the card library.
  ///
  /// In en, this message translates to:
  /// **'Official decks'**
  String get actionDeckSectionOfficial;

  /// Shown in place of the user's decks when they have none yet.
  ///
  /// In en, this message translates to:
  /// **'Pick an official deck and make it your own, or start from scratch.'**
  String get actionDeckMineEmptyHint;

  /// Approximate total length of a deck, part of its one-line summary.
  ///
  /// In en, this message translates to:
  /// **'about {minutes} min'**
  String actionDeckTraitMinutes(int minutes);

  /// Separator between the parts of a deck's one-line summary (scenes and length).
  ///
  /// In en, this message translates to:
  /// **' · '**
  String get actionDeckTraitSeparator;

  /// Name of the second (third…) unrenamed copy of the same official deck. {name} is the official deck name, {number} counts from 2.
  ///
  /// In en, this message translates to:
  /// **'{name} {number}'**
  String actionDeckCopyNumbered(String name, int number);

  /// Default name of a new deck when “My deck” is already taken. {number} starts at 2.
  ///
  /// In en, this message translates to:
  /// **'My deck {number}'**
  String actionDeckDefaultNumbered(int number);

  /// Card library source filter: show every card.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get actionLibrarySourceAll;

  /// Card library source filter: only official cards.
  ///
  /// In en, this message translates to:
  /// **'Official'**
  String get actionLibrarySourceOfficial;

  /// Card library source filter: only cards the user created.
  ///
  /// In en, this message translates to:
  /// **'Made by me'**
  String get actionLibrarySourceMine;

  /// Button on an official deck that makes it the hand without copying it.
  ///
  /// In en, this message translates to:
  /// **'Use this deck'**
  String get actionDeckUse;

  /// Button on the user's own deck that makes it the hand.
  ///
  /// In en, this message translates to:
  /// **'Use as hand'**
  String get actionDeckSetAsHand;

  /// Button that opens the deck builder for one of the user's decks.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get actionDeckBuild;

  /// Shown on a copy of an official deck. {deck} is the official deck name.
  ///
  /// In en, this message translates to:
  /// **'Based on the official deck “{deck}”'**
  String actionDeckBasedOnOfficial(String deck);

  /// Heading on an official deck listing the user's copies of it.
  ///
  /// In en, this message translates to:
  /// **'My decks based on this one'**
  String get actionDeckCopiesOfThis;

  /// Shown on a deck's page when it has no cards.
  ///
  /// In en, this message translates to:
  /// **'No cards in this deck yet'**
  String get actionDeckDetailEmpty;

  /// Confirmation before deleting the deck in use when the user has no other deck. {next} is the official deck that becomes the hand.
  ///
  /// In en, this message translates to:
  /// **'This deck is in use. After deleting it you\'ll be using the official deck “{next}”. This can\'t be undone.'**
  String actionDeckDeleteMessageActiveOfficial(String next);

  /// Button on an official deck (its deck page, and the room's deck switcher when it is the deck in use). Official decks can't be edited directly, so this copies it into the user's decks and opens the copy in the deck builder, without asking again.
  ///
  /// In en, this message translates to:
  /// **'Copy and edit'**
  String get actionDeckCopyAndEdit;

  /// Snackbar when copying a deck failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t copy the deck. Please try again.'**
  String get actionDeckCopyFailed;

  /// Title of the sheet that asks how to start a new deck.
  ///
  /// In en, this message translates to:
  /// **'Where do you want to start?'**
  String get actionDeckStartTitle;

  /// New deck option: copy an official deck.
  ///
  /// In en, this message translates to:
  /// **'From an official deck'**
  String get actionDeckStartOfficial;

  /// Explanation under the “From an official deck” option.
  ///
  /// In en, this message translates to:
  /// **'Pick one and change it as you like'**
  String get actionDeckStartOfficialHint;

  /// New deck option: start with no cards.
  ///
  /// In en, this message translates to:
  /// **'Blank'**
  String get actionDeckStartBlank;

  /// Explanation under the “Blank” option.
  ///
  /// In en, this message translates to:
  /// **'Start with no cards'**
  String get actionDeckStartBlankHint;

  /// New deck option: copy the deck that is the hand right now.
  ///
  /// In en, this message translates to:
  /// **'Copy my current hand'**
  String get actionDeckStartCopyHand;

  /// Title of the list of official decks when starting a new deck from one.
  ///
  /// In en, this message translates to:
  /// **'Pick an official deck'**
  String get actionDeckStartPickOfficial;

  /// Heading of the checklist of the user's decks on a card's details.
  ///
  /// In en, this message translates to:
  /// **'In my decks'**
  String get actionCardInMyDecksTitle;

  /// Row on a card's details that creates a new deck holding just this card.
  ///
  /// In en, this message translates to:
  /// **'New deck with this card'**
  String get actionCardNewDeckWithCard;

  /// Heading of the official decks that contain this card.
  ///
  /// In en, this message translates to:
  /// **'In official decks'**
  String get actionCardInOfficialDecks;

  /// Button on a card opened from the hand: removes it from the deck in use.
  ///
  /// In en, this message translates to:
  /// **'Remove from this deck'**
  String get actionCardRemoveFromHand;

  /// Snackbar after a card was taken out of a deck. {deck} is the deck name.
  ///
  /// In en, this message translates to:
  /// **'Removed from “{deck}”'**
  String actionCardRemovedFromDeck(String deck);

  /// Shown in the deck builder when the deck has no cards.
  ///
  /// In en, this message translates to:
  /// **'Tap a card below to add it'**
  String get actionDeckBuilderEmpty;

  /// Hint above the cards of the deck in the deck builder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder · tap to remove'**
  String get actionDeckBuilderSlotsHint;

  /// Hint above the card library in the deck builder.
  ///
  /// In en, this message translates to:
  /// **'Tap to add or remove · long-press for details'**
  String get actionDeckBuilderLibraryHint;

  /// Snackbar in the deck builder after a card was added. {card} is the card name.
  ///
  /// In en, this message translates to:
  /// **'Added “{card}”'**
  String actionDeckBuilderAdded(String card);

  /// Snackbar in the deck builder after a card was removed. {card} is the card name.
  ///
  /// In en, this message translates to:
  /// **'Removed “{card}”'**
  String actionDeckBuilderRemoved(String card);

  /// Snackbar in the deck builder after a card was moved.
  ///
  /// In en, this message translates to:
  /// **'Order changed'**
  String get actionDeckBuilderMoved;

  /// Snackbar action that undoes the last change in the deck builder.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionDeckBuilderUndo;

  /// Accessibility label of the bar showing the share of each card type in a deck.
  ///
  /// In en, this message translates to:
  /// **'Card types'**
  String get actionDeckTypeMix;

  /// Label of the deck in use at the top of the room's deck switcher.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get roomDeckInUseLabel;

  /// Heading of the recently used decks in the room's deck switcher.
  ///
  /// In en, this message translates to:
  /// **'Recently used'**
  String get roomDeckRecentLabel;

  /// Small button in the room's deck switcher: open the deck in use in the builder.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get roomDeckEdit;

  /// Small button in the room's deck switcher: open the deck in use.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get roomDeckDetail;

  /// Accessibility label of the grabber at the top of the Today panel in the room (tap or drag to open and close it).
  ///
  /// In en, this message translates to:
  /// **'Today panel handle'**
  String get homeSheetHandleLabel;

  /// Today panel: small heading of the module that suggests one card from the hand.
  ///
  /// In en, this message translates to:
  /// **'Today\'s pick'**
  String get homeSheetRecommendationTitle;

  /// Today panel: line under the suggested card name. {type} is the type name (Strength), {minutes} the duration in minutes.
  ///
  /// In en, this message translates to:
  /// **'{type} · {minutes} min'**
  String homeSheetRecommendationMeta(String type, int minutes);

  /// Label above the progress value in the daily progress module (home sheet and workout history).
  ///
  /// In en, this message translates to:
  /// **'Today\'s progress'**
  String get dailyGoalProgressTitle;

  /// Daily progress value when the goal is counted in cards: done so far / goal.
  ///
  /// In en, this message translates to:
  /// **'{current} / {target} cards'**
  String dailyGoalValueCards(int current, int target);

  /// Daily progress value when the goal is counted in minutes of exercise: done so far / goal.
  ///
  /// In en, this message translates to:
  /// **'{current} / {target} min'**
  String dailyGoalValueMinutes(int current, int target);

  /// Hint under the daily progress value: how many cards are left to reach today's goal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more card to go} other{{count} more cards to go}}'**
  String dailyGoalRemainingCards(int count);

  /// Hint under the daily progress value: how many minutes are left to reach today's goal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more minute to go} other{{count} more minutes to go}}'**
  String dailyGoalRemainingMinutes(int count);

  /// Hint under the daily progress value once today's goal is met.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal reached'**
  String get dailyGoalReached;

  /// Hint shown when nothing is done yet today; tapping the module focuses the hand on today's recommended card.
  ///
  /// In en, this message translates to:
  /// **'Start with today\'s pick'**
  String get dailyGoalStartFromRecommendation;

  /// Tooltip of the button that opens the daily goal picker.
  ///
  /// In en, this message translates to:
  /// **'Change today\'s goal'**
  String get dailyGoalEditTargetTooltip;

  /// Title of the sheet where the user picks the daily goal.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal'**
  String get dailyGoalTargetTitle;

  /// Subtitle of the daily goal picker: the chosen goal carries over to the following days.
  ///
  /// In en, this message translates to:
  /// **'Stays the same every day. You can change it anytime.'**
  String get dailyGoalTargetHint;

  /// One selectable goal in the daily goal picker, counted in cards.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card} other{{count} cards}}'**
  String dailyGoalChoiceCards(int count);

  /// One selectable goal in the daily goal picker, counted in minutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String dailyGoalChoiceMinutes(int count);

  /// One of the three built-in answers to "how did it feel" after a workout: it felt easy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get memoFeelEasy;

  /// Built-in feeling answer: the effort was just right.
  ///
  /// In en, this message translates to:
  /// **'Just right'**
  String get memoFeelOk;

  /// Built-in feeling answer: it was hard.
  ///
  /// In en, this message translates to:
  /// **'Tough'**
  String get memoFeelHard;

  /// Label before the card name in the memo module shown right after finishing a card ("Just now · Squat").
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get memoJustNowLabel;

  /// Placeholder in the memo row when no note has been written yet.
  ///
  /// In en, this message translates to:
  /// **'Add a note…'**
  String get memoNotePlaceholder;

  /// Title of the sheet for writing a one-line note about the workout just done.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get memoNoteTitle;

  /// Field label in the note sheet.
  ///
  /// In en, this message translates to:
  /// **'How did it feel?'**
  String get memoNoteLabel;

  /// Validation message when the note exceeds the maximum length.
  ///
  /// In en, this message translates to:
  /// **'Too long'**
  String get memoNoteTooLong;

  /// Snackbar when saving the memo fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Please try again later.'**
  String get memoSaveFailed;

  /// Button in the memo detail sheet that deletes the memo (feeling and note) of one workout.
  ///
  /// In en, this message translates to:
  /// **'Delete memo'**
  String get memoDeleteAction;

  /// Title of the confirmation before deleting a memo.
  ///
  /// In en, this message translates to:
  /// **'Delete this memo?'**
  String get memoDeleteTitle;

  /// Body of the confirmation before deleting a memo.
  ///
  /// In en, this message translates to:
  /// **'Your workout stays in your history. Only the feeling and note you added will be removed.'**
  String get memoDeleteMessage;

  /// Snackbar when deleting the memo fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete. Please try again later.'**
  String get memoDeleteFailed;

  /// Label above the streak value in the streak module (home sheet and workout history).
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streakLabel;

  /// Streak value: how many consecutive weeks counted (a week counts when the user exercised on enough days).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week in a row} other{{count} weeks in a row}}'**
  String streakCountWeeks(int count);

  /// Streak value when the user has no streak yet and never had one.
  ///
  /// In en, this message translates to:
  /// **'Start a streak'**
  String get streakStart;

  /// Streak value after a streak ended. Shown instead of a zero; gentle, not blaming.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get streakRestart;

  /// Hint under the streak value once the user has exercised on enough days this week.
  ///
  /// In en, this message translates to:
  /// **'This week counts'**
  String get streakWeekQualified;

  /// Hint under the streak value: on how many more days the user needs to exercise this week for the week to count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more day this week} other{{count} more days this week}}'**
  String streakWeekDaysToGo(int count);

  /// The user's longest streak ever, in weeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Longest: 1 week} other{Longest: {count} weeks}}'**
  String streakLongestWeeks(int count);

  /// Screen-reader label for the row of dots showing on how many days the user exercised this week out of the days needed.
  ///
  /// In en, this message translates to:
  /// **'{days} of {target} days this week'**
  String streakWeekProgressSemantics(int days, int target);

  /// Tooltip of the button that moves the workout calendar to the previous month.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get calendarPreviousMonth;

  /// Tooltip of the button that moves the workout calendar to the next month.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calendarNextMonth;

  /// Screen-reader label for one day in the workout calendar on which the user completed cards. date is already formatted, e.g. Dec 5.
  ///
  /// In en, this message translates to:
  /// **'{date}, {count, plural, =1{1 card} other{{count} cards}}'**
  String calendarDayCards(String date, int count);

  /// Subtitle of the sheet shown after tapping a friend who is exercising: the card they are doing right now.
  ///
  /// In en, this message translates to:
  /// **'Doing {card}'**
  String cheerSheetDoing(String card);

  /// Label above the row of emoji in the friend sheet. Tapping an emoji sends it to the friend as encouragement.
  ///
  /// In en, this message translates to:
  /// **'Cheer them on'**
  String get cheerRowLabel;

  /// Replaces the label above the emoji row when the user has already cheered for the card the friend is doing; the emoji are disabled.
  ///
  /// In en, this message translates to:
  /// **'You already cheered for this card'**
  String get cheerAlreadySent;

  /// Snackbar when a cheer could not be sent (offline or disconnected).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send. Try again.'**
  String get cheerSendFailed;

  /// Screen-reader name of the clapping hands emoji button.
  ///
  /// In en, this message translates to:
  /// **'Clap'**
  String get cheerEmojiClap;

  /// Screen-reader name of the fire emoji button.
  ///
  /// In en, this message translates to:
  /// **'Fire'**
  String get cheerEmojiFire;

  /// Screen-reader name of the flexed biceps emoji button.
  ///
  /// In en, this message translates to:
  /// **'Flexed arm'**
  String get cheerEmojiMuscle;

  /// Screen-reader name of the heart emoji button.
  ///
  /// In en, this message translates to:
  /// **'Heart'**
  String get cheerEmojiHeart;

  /// Screen-reader name of the star emoji button.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get cheerEmojiStar;

  /// Button in the friend sheet: start the same card the friend is doing, timed to finish together.
  ///
  /// In en, this message translates to:
  /// **'Do {card} together'**
  String followAction(String card);

  /// Snackbar after the user started the same card as a friend.
  ///
  /// In en, this message translates to:
  /// **'Doing it with {name}'**
  String followStarted(String name);

  /// Snackbar when following a friend's card could not start (offline, or the friend just finished).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start. Try again.'**
  String get followStartFailed;

  /// Snackbar shown to a user who is exercising when a friend starts the same card to do it together.
  ///
  /// In en, this message translates to:
  /// **'{name} is doing it with you'**
  String followNotice(String name);

  /// Title of the home sheet module listing what friends did for the user while the app was not open.
  ///
  /// In en, this message translates to:
  /// **'While you were away'**
  String get inboxTitle;

  /// One line in the while-you-were-away module: a friend sent an emoji as encouragement. emoji is the emoji character.
  ///
  /// In en, this message translates to:
  /// **'{name} cheered you on {emoji}'**
  String inboxCheer(String name, String emoji);

  /// One line in the while-you-were-away module: a friend did the same card at the same time as the user.
  ///
  /// In en, this message translates to:
  /// **'{name} did {card} with you'**
  String inboxFollowCard(String name, String card);

  /// Same as inboxFollowCard when the card name is unknown.
  ///
  /// In en, this message translates to:
  /// **'{name} did a card with you'**
  String inboxFollow(String name);

  /// Last line of the while-you-were-away module when there are more entries than shown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more} other{{count} more}}'**
  String inboxMore(int count);

  /// Button that clears the while-you-were-away module.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get inboxDismiss;

  /// Stands in for a friend's name when it cannot be read (for example the account was deleted).
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get inboxSomeone;

  /// Name of growth stage 1 of the user's character (a little bean-shaped figure). Seed wording, may change.
  ///
  /// In en, this message translates to:
  /// **'New bean'**
  String get growthStageName1;

  /// Name of growth stage 2 of the user's character.
  ///
  /// In en, this message translates to:
  /// **'Warming up'**
  String get growthStageName2;

  /// Name of growth stage 3 of the user's character.
  ///
  /// In en, this message translates to:
  /// **'Getting the hang of it'**
  String get growthStageName3;

  /// Name of growth stage 4 of the user's character: someone who shows up regularly.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get growthStageName4;

  /// Name of growth stage 5 (the top stage) of the user's character.
  ///
  /// In en, this message translates to:
  /// **'Full of energy'**
  String get growthStageName5;

  /// Growth stage with its number and name.
  ///
  /// In en, this message translates to:
  /// **'Stage {stage} · {name}'**
  String growthStageLabel(int stage, String name);

  /// Growth stage when it has no name.
  ///
  /// In en, this message translates to:
  /// **'Stage {stage}'**
  String growthStageNumber(int stage);

  /// Under the growth progress bar: growth points still needed for the next stage. One completed card gives 1 point, 2 when done together with a friend.
  ///
  /// In en, this message translates to:
  /// **'{count} more to the next stage'**
  String growthToNextStage(int count);

  /// Under the growth progress bar once the top stage is reached: growth points needed for the next star.
  ///
  /// In en, this message translates to:
  /// **'{count} more to the next star'**
  String growthToNextStar(int count);

  /// Number of stars earned after reaching the top growth stage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String growthStars(int count);

  /// Snackbar when the user's character reaches a new growth stage. label is the stage label, e.g. Stage 2 · Warming up.
  ///
  /// In en, this message translates to:
  /// **'Grew up: {label}'**
  String growthLevelUp(String label);

  /// One line describing which kind of exercise the user does most: strength.
  ///
  /// In en, this message translates to:
  /// **'Strength type'**
  String get factionStrength;

  /// The user mostly does cardio cards.
  ///
  /// In en, this message translates to:
  /// **'Cardio type'**
  String get factionCardio;

  /// The user mostly does core cards.
  ///
  /// In en, this message translates to:
  /// **'Core type'**
  String get factionCore;

  /// The user mostly does flexibility cards.
  ///
  /// In en, this message translates to:
  /// **'Flexibility type'**
  String get factionFlexibility;

  /// The user does all kinds of cards about equally.
  ///
  /// In en, this message translates to:
  /// **'All-rounder'**
  String get factionBalanced;

  /// Title of the sheet where the user picks the body color of their character.
  ///
  /// In en, this message translates to:
  /// **'Body color'**
  String get bodyColorTitle;

  /// Subtitle of the body color sheet.
  ///
  /// In en, this message translates to:
  /// **'This is the color friends see in your rooms.'**
  String get bodyColorHint;

  /// Snackbar when saving the body color failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Try again later.'**
  String get bodyColorSaveFailed;

  /// Screen-reader name of a body color.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get bodyColorWhite;

  /// Screen-reader name of a body color.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get bodyColorCoral;

  /// Screen-reader name of a body color.
  ///
  /// In en, this message translates to:
  /// **'Sunny yellow'**
  String get bodyColorSun;

  /// Screen-reader name of a body color.
  ///
  /// In en, this message translates to:
  /// **'Sky blue'**
  String get bodyColorSky;

  /// Screen-reader name of a body color.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get bodyColorMint;

  /// Screen-reader name of a body color.
  ///
  /// In en, this message translates to:
  /// **'Lilac'**
  String get bodyColorLilac;

  /// Row on the character page that opens the appearance (body color) picker.
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get characterAppearance;

  /// Shown on the Look row of the character page when the user has never chosen a body color; invites them to choose.
  ///
  /// In en, this message translates to:
  /// **'Pick a color'**
  String get characterAppearanceUnset;

  /// Row on the character page: the move the character does now and then while idle, taken from the user's most played card. The value is the name of the move.
  ///
  /// In en, this message translates to:
  /// **'Habit move'**
  String get characterHabit;

  /// Row on the character page: how many different cards the user has done out of all available cards.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get characterCollection;

  /// Cards done at least once / all available cards.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total}'**
  String characterCollectionValue(int done, int total);

  /// Row on the character page that opens the workout history.
  ///
  /// In en, this message translates to:
  /// **'Workout log'**
  String get characterHistory;

  /// Tooltip of the gear button on the character page and title of the settings page (account, rooms, notifications, legal).
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get characterSettings;

  /// Mastery tier of a card the user has done fewer than 3 times.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get masteryTierNew;

  /// Mastery tier of a card done at least 3 times.
  ///
  /// In en, this message translates to:
  /// **'Familiar'**
  String get masteryTierHandy;

  /// Mastery tier of a card done at least 10 times.
  ///
  /// In en, this message translates to:
  /// **'Skilled'**
  String get masteryTierSkilled;

  /// Mastery tier of a card done at least 25 times: the user's signature move.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get masteryTierSignature;

  /// Top mastery tier of a card (done at least 60 times), like a shiny trading card.
  ///
  /// In en, this message translates to:
  /// **'Shiny'**
  String get masteryTierShiny;

  /// Title of the section in card details about the user's history with this card.
  ///
  /// In en, this message translates to:
  /// **'You and this card'**
  String get masterySectionTitle;

  /// Shown in card details when the user has never completed this card.
  ///
  /// In en, this message translates to:
  /// **'Not done yet'**
  String get masteryNeverDone;

  /// How many times the user completed this card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Done once} other{Done {count} times}}'**
  String masteryDoneCount(int count);

  /// How many more completions until the next mastery tier. tier is the tier name.
  ///
  /// In en, this message translates to:
  /// **'{count} more to {tier}'**
  String masteryToNext(int count, String tier);

  /// Date the user first completed this card; date is already formatted.
  ///
  /// In en, this message translates to:
  /// **'First time: {date}'**
  String masteryFirstDone(String date);

  /// How many times the user did this card together with a friend.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Done together once} other{Done together {count} times}}'**
  String masteryTogether(int count);

  /// Title of the in-app prompt shown before the system notification permission request.
  ///
  /// In en, this message translates to:
  /// **'Get notified when friends start a workout?'**
  String get pushOfferTitle;

  /// Body of the notification prompt right after the user created a room. {room} is the room name.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications and you\'ll know right away when a friend joins “{room}” and starts a workout. We won\'t spam you, and you can turn it off anytime in Me.'**
  String pushOfferBodyNewRoomNamed(String room);

  /// Same as pushOfferBodyNewRoomNamed when the room name is not available.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications and you\'ll know right away when a friend joins your room and starts a workout. We won\'t spam you, and you can turn it off anytime in Me.'**
  String get pushOfferBodyNewRoom;

  /// Body of the notification prompt after the user joined a room (or already is in one). {room} is the room name.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications and you\'ll know right away when someone in “{room}” starts a workout, so you can join in. We won\'t spam you, and you can turn it off anytime in Me.'**
  String pushOfferBodyJoinedNamed(String room);

  /// Same as pushOfferBodyJoinedNamed when the room name is not available.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications and you\'ll know right away when someone in your room starts a workout, so you can join in. We won\'t spam you, and you can turn it off anytime in Me.'**
  String get pushOfferBodyJoined;

  /// Confirm button of the notification prompt; leads to the system permission request.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get pushOfferConfirm;

  /// Dismiss button of the notification prompt; the prompt comes back after a while.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get pushOfferLater;

  /// Action that blocks another room member: in the per-member action list, and as the confirm button of the block confirmation.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockActionBlock;

  /// Subtitle under the Block action in the per-member action list.
  ///
  /// In en, this message translates to:
  /// **'Stop seeing them and getting notifications about them'**
  String get blockActionBlockSubtitle;

  /// Action in the per-member action list that opens the report form for this member.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get blockActionReport;

  /// Subtitle under the Report action in the per-member action list.
  ///
  /// In en, this message translates to:
  /// **'Tell us what happened'**
  String get blockActionReportSubtitle;

  /// Action in the per-member action list, only for the room owner: removes this member from the room.
  ///
  /// In en, this message translates to:
  /// **'Remove from room'**
  String get blockActionRemove;

  /// Subtitle under the Remove from room action.
  ///
  /// In en, this message translates to:
  /// **'They\'ll leave this room'**
  String get blockActionRemoveSubtitle;

  /// Title of the confirmation shown before blocking. {name} is the other member's nickname.
  ///
  /// In en, this message translates to:
  /// **'Block “{name}”?'**
  String blockConfirmTitle(String name);

  /// First paragraph of the block confirmation: what blocking does. 'buddy' is the user's character in the room.
  ///
  /// In en, this message translates to:
  /// **'You\'ll no longer see their buddy, nickname or workout status, and you won\'t get notifications about them. They won\'t be told.'**
  String get blockConfirmEffects;

  /// Second paragraph of the block confirmation: an honest note that the blocked person can still see the user in shared rooms.
  ///
  /// In en, this message translates to:
  /// **'They may still see you in rooms you share. If you don\'t want that, you can leave the room.'**
  String get blockConfirmStillVisible;

  /// Extra line in the block confirmation when the person being blocked owns the current room.
  ///
  /// In en, this message translates to:
  /// **'This is their room. You can also leave it.'**
  String get blockConfirmOwnerHint;

  /// Switch in the block confirmation (off by default): also send a report about this person.
  ///
  /// In en, this message translates to:
  /// **'Also report'**
  String get blockConfirmAlsoReport;

  /// Hint of the optional text field that appears when 'Also report' is on.
  ///
  /// In en, this message translates to:
  /// **'What happened? (optional)'**
  String get blockConfirmReportNoteHint;

  /// Switch in the block confirmation, only for the room owner (on by default): also remove this member from the current room.
  ///
  /// In en, this message translates to:
  /// **'Also remove from this room'**
  String get blockConfirmAlsoRemove;

  /// Brief message after blocking succeeded. {name} is the blocked member's nickname.
  ///
  /// In en, this message translates to:
  /// **'Blocked “{name}”'**
  String blockDone(String name);

  /// Error in the block confirmation when blocking failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t block. Please try again.'**
  String get blockFailed;

  /// Message after blocking succeeded but removing the member from the room failed.
  ///
  /// In en, this message translates to:
  /// **'Blocked, but they couldn\'t be removed from the room. You can try again from the member list.'**
  String get blockRemovalFailed;

  /// Message after blocking succeeded but the accompanying report could not be sent.
  ///
  /// In en, this message translates to:
  /// **'Blocked, but the report wasn\'t sent. You can report again from the room menu.'**
  String get blockReportFailed;

  /// Last row of a room's member list when {count} members of this room are blocked by the user; their names are not shown. Tapping opens the blocked users list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 blocked user} other{{count} blocked users}}'**
  String blockMembersHiddenRow(int count);

  /// Title of the blocked users page, and the label of the row on the Me tab that opens it.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get blockListTitle;

  /// Empty state of the blocked users page.
  ///
  /// In en, this message translates to:
  /// **'No one here. You can block someone from a room\'s member list.'**
  String get blockListEmpty;

  /// Button on each row of the blocked users page.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get blockListUnblock;

  /// Name shown on the blocked users page for a blocked person whose account no longer exists.
  ///
  /// In en, this message translates to:
  /// **'Deleted account'**
  String get blockListDeletedUser;

  /// Error on the blocked users page when unblocking failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t unblock. Please try again.'**
  String get blockListUnblockFailed;

  /// Switch in the report form (off by default), shown when the report is about a member: also block that member.
  ///
  /// In en, this message translates to:
  /// **'Also block this person'**
  String get blockReportAlsoBlock;

  /// Brief message in the member list after a report about a member was sent.
  ///
  /// In en, this message translates to:
  /// **'Report received. Thank you.'**
  String get blockReportReceived;

  /// Banner at the top of the room while the live connection is being set up.
  ///
  /// In en, this message translates to:
  /// **'Connecting to the room…'**
  String get roomConnecting;

  /// Banner at the top of the room when the device has no network.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. We\'ll reconnect automatically.'**
  String get roomConnectionOffline;

  /// Banner at the top of the room when the realtime service is down or not configured.
  ///
  /// In en, this message translates to:
  /// **'Live status isn\'t available right now, so you can\'t see what others are doing'**
  String get roomConnectionUnavailable;

  /// Name label under the user's own buddy in the room.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get roomSelfName;

  /// Status line under a buddy who is working out: the exercise card's name and the minutes left (rounded up). Keep it short.
  ///
  /// In en, this message translates to:
  /// **'{name} {minutes} min'**
  String roomActivityChip(String name, int minutes);

  /// Status line under a buddy who is working out when the exercise name is unknown; also the fallback title in the 'now doing' badge.
  ///
  /// In en, this message translates to:
  /// **'Working out'**
  String get roomStateActive;

  /// Status line under a buddy whose workout is paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get roomStatePaused;

  /// Status line under a buddy who is online but not working out.
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get roomStateIdle;

  /// Status line under a dimmed buddy of a member who is not online; also the status in the member list.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get roomMemberOffline;

  /// Status of a member who is online, in the member list.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get roomMemberOnline;

  /// Small caption above the exercise name in the badge that shows the user's own workout in progress.
  ///
  /// In en, this message translates to:
  /// **'Now doing'**
  String get roomHudTitle;

  /// Line under the room name at the top of the room: how many members, and how many are working out now.
  ///
  /// In en, this message translates to:
  /// **'{memberCount, plural, =1{1 member} other{{memberCount} members}} · {activeCount} working out'**
  String roomTopBarCounts(int memberCount, int activeCount);

  /// Label before 'n / m' at the top right of the room (which of the user's rooms is shown). Keep the trailing space.
  ///
  /// In en, this message translates to:
  /// **'Room '**
  String get roomTopBarIndexLabel;

  /// Small badge next to the room owner's name, and on rooms the user owns.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roomOwnerBadge;

  /// Room menu row (owner only) and title of the sheet for changing the room's name, description and visibility.
  ///
  /// In en, this message translates to:
  /// **'Edit room info'**
  String get roomActionEditInfo;

  /// Subtitle of roomActionEditInfo in the room menu.
  ///
  /// In en, this message translates to:
  /// **'Name · description · visibility'**
  String get roomActionEditInfoSubtitle;

  /// Room menu row that opens the share sheet with the invite link.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get roomActionInvite;

  /// Subtitle of roomActionInvite.
  ///
  /// In en, this message translates to:
  /// **'Share the room link'**
  String get roomActionInviteSubtitle;

  /// Room menu row (owner) that opens the member list, where members can be removed.
  ///
  /// In en, this message translates to:
  /// **'Manage members'**
  String get roomActionManageMembers;

  /// Subtitle of roomActionManageMembers.
  ///
  /// In en, this message translates to:
  /// **'See members · remove members'**
  String get roomActionManageMembersSubtitle;

  /// Room menu row (owner only) that deletes the room for everyone.
  ///
  /// In en, this message translates to:
  /// **'Disband room'**
  String get roomActionDissolve;

  /// Subtitle of roomActionDissolve.
  ///
  /// In en, this message translates to:
  /// **'Owners can\'t leave, only disband · can\'t be undone'**
  String get roomActionDissolveSubtitle;

  /// Room menu row (non-owner) that opens the member list.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get roomActionMembers;

  /// Subtitle of roomActionMembers.
  ///
  /// In en, this message translates to:
  /// **'See members · who\'s online'**
  String get roomActionMembersSubtitle;

  /// Room menu row (non-owner), and confirm button of the leave confirmation.
  ///
  /// In en, this message translates to:
  /// **'Leave room'**
  String get roomActionLeave;

  /// Subtitle of roomActionLeave.
  ///
  /// In en, this message translates to:
  /// **'To come back you\'ll need a new invite or the room ID'**
  String get roomActionLeaveSubtitle;

  /// Room menu row that stops notifications about friends starting a workout in this room.
  ///
  /// In en, this message translates to:
  /// **'Mute notifications'**
  String get roomActionMute;

  /// Subtitle of roomActionMute.
  ///
  /// In en, this message translates to:
  /// **'Don\'t notify me when friends start a workout here'**
  String get roomActionMuteSubtitle;

  /// Room menu row shown instead of roomActionMute when the room is already muted.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get roomActionUnmute;

  /// Subtitle of roomActionUnmute.
  ///
  /// In en, this message translates to:
  /// **'Get notified again when friends start a workout'**
  String get roomActionUnmuteSubtitle;

  /// Room menu row that opens the report form.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get roomActionReport;

  /// Subtitle of roomActionReport.
  ///
  /// In en, this message translates to:
  /// **'Report room content or a member'**
  String get roomActionReportSubtitle;

  /// Number of members of a public room, in the room directory and the room preview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String roomMemberCount(int count);

  /// Tag on a public room in the directory that the user has already joined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get roomTileJoined;

  /// Tag on a public room in the directory that the user has not joined; tapping opens a preview.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get roomTileView;

  /// Message put into the system share sheet when inviting friends. {link} is the invite URL.
  ///
  /// In en, this message translates to:
  /// **'Work out with me on CoFit! Join my room “{roomName}”: {link}'**
  String roomShareText(String roomName, String link);

  /// Title of the sheet shown right after a room is created.
  ///
  /// In en, this message translates to:
  /// **'“{roomName}” is ready'**
  String roomCreatedReady(String roomName);

  /// Line under roomCreatedReady.
  ///
  /// In en, this message translates to:
  /// **'Send the link to friends and they can join in one tap'**
  String get roomCreatedHint;

  /// Small button next to the invite link that copies it.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get roomLinkCopy;

  /// Snackbar after the invite link was copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get roomLinkCopied;

  /// Main button of the room-created sheet; opens the system share sheet.
  ///
  /// In en, this message translates to:
  /// **'Share with friends'**
  String get roomCreatedShare;

  /// Secondary button of the room-created sheet; closes it.
  ///
  /// In en, this message translates to:
  /// **'Look around the room first'**
  String get roomCreatedLater;

  /// Title of the dialog that confirms disbanding a room.
  ///
  /// In en, this message translates to:
  /// **'Disband “{roomName}”?'**
  String roomDissolveTitle(String roomName);

  /// First part of one sentence in the disband dialog; followed by roomDissolveBodyEmphasis (shown in red) and roomDissolveBodyTail.
  ///
  /// In en, this message translates to:
  /// **'The room will be deleted and all members will lose access. This '**
  String get roomDissolveBodyLead;

  /// Middle part (red, bold) of the sentence in the disband dialog. See roomDissolveBodyLead.
  ///
  /// In en, this message translates to:
  /// **'can\'t be undone'**
  String get roomDissolveBodyEmphasis;

  /// Last part of the sentence in the disband dialog; a text field for the room name follows. See roomDissolveBodyLead.
  ///
  /// In en, this message translates to:
  /// **'. Type the room name to confirm:'**
  String get roomDissolveBodyTail;

  /// Red confirm button in the disband dialog.
  ///
  /// In en, this message translates to:
  /// **'Disband'**
  String get roomDissolveConfirm;

  /// Snackbar after the user played an exercise card and the workout started.
  ///
  /// In en, this message translates to:
  /// **'Played “{cardName}”. Let’s go!'**
  String roomPlayed(String cardName);

  /// Snackbar when starting a workout from a card failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play the card. Please try again.'**
  String get roomPlayFailed;

  /// Snackbar after muting the room.
  ///
  /// In en, this message translates to:
  /// **'Muted notifications for “{roomName}”'**
  String roomPushMuted(String roomName);

  /// Snackbar after unmuting the room.
  ///
  /// In en, this message translates to:
  /// **'Notifications for “{roomName}” are back on'**
  String roomPushUnmuted(String roomName);

  /// Snackbar when muting or unmuting the room failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the setting. Please try again.'**
  String get roomSettingSaveFailed;

  /// Snackbar after the owner disbanded the room.
  ///
  /// In en, this message translates to:
  /// **'Disbanded “{roomName}”'**
  String roomDissolved(String roomName);

  /// Snackbar when disbanding failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t disband the room. Please try again.'**
  String get roomDissolveFailed;

  /// Title of the sheet that confirms leaving a room.
  ///
  /// In en, this message translates to:
  /// **'Leave “{roomName}”?'**
  String roomLeaveTitle(String roomName);

  /// Body of the leave confirmation.
  ///
  /// In en, this message translates to:
  /// **'To come back you\'ll need a new invite or the room ID.'**
  String get roomLeaveMessage;

  /// Snackbar after leaving a room.
  ///
  /// In en, this message translates to:
  /// **'Left “{roomName}”'**
  String roomLeft(String roomName);

  /// Snackbar when leaving a room failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t leave the room. Please try again.'**
  String get roomLeaveFailed;

  /// Snackbar when a room the user is in was disbanded by its owner.
  ///
  /// In en, this message translates to:
  /// **'“{roomName}” was disbanded'**
  String roomGoneDissolvedNamed(String roomName);

  /// Same as roomGoneDissolvedNamed when the room name is unknown.
  ///
  /// In en, this message translates to:
  /// **'This room was disbanded'**
  String get roomGoneDissolved;

  /// Snackbar when the room owner removed the user from a room.
  ///
  /// In en, this message translates to:
  /// **'You were removed from “{roomName}”'**
  String roomGoneRemovedNamed(String roomName);

  /// Same as roomGoneRemovedNamed when the room name is unknown.
  ///
  /// In en, this message translates to:
  /// **'You were removed from this room'**
  String get roomGoneRemoved;

  /// Title above the hand of cards when it is opened.
  ///
  /// In en, this message translates to:
  /// **'Choose your next card'**
  String get roomFanFocusTitle;

  /// Shown in the deck chip when the user has no active deck.
  ///
  /// In en, this message translates to:
  /// **'No deck selected'**
  String get roomNoDeck;

  /// Title of the sheet listing all decks to switch the hand.
  ///
  /// In en, this message translates to:
  /// **'Choose a deck'**
  String get roomDeckSheetTitle;

  /// Title of the room tab when the user hasn't joined any room yet.
  ///
  /// In en, this message translates to:
  /// **'Your buddy is ready'**
  String get roomEmptyTitle;

  /// Body under roomEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a room and send the link to friends, or join a public room, and play your first card together'**
  String get roomEmptyBody;

  /// Button that opens the create-room page (empty states), and the title of that page.
  ///
  /// In en, this message translates to:
  /// **'Create a room'**
  String get roomCreateAction;

  /// Button / tooltip that opens the public room directory.
  ///
  /// In en, this message translates to:
  /// **'Find public rooms'**
  String get roomDiscoverAction;

  /// Text button in the empty room tab that opens My rooms, where a room ID can be entered.
  ///
  /// In en, this message translates to:
  /// **'Have an invite link or room ID?'**
  String get roomHaveInvite;

  /// Title of the sheet confirming that the owner removes a member. {name} is the nickname.
  ///
  /// In en, this message translates to:
  /// **'Remove “{name}”?'**
  String roomRemoveMemberTitle(String name);

  /// Body of roomRemoveMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'They\'ll leave this room. They can still rejoin with an invite link or the room ID.'**
  String get roomRemoveMemberMessage;

  /// Confirm button of roomRemoveMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get roomRemoveMemberConfirm;

  /// Error in the member list when removing a member failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove “{name}”. Please try again.'**
  String roomRemoveMemberFailed(String name);

  /// Title of the member list sheet.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get roomMembersTitle;

  /// Line under roomMembersTitle: number of members and how many are online.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}} · {online} online'**
  String roomMembersSummary(int count, int online);

  /// The user's own row in the member list.
  ///
  /// In en, this message translates to:
  /// **'{name} (me)'**
  String roomMemberSelf(String name);

  /// Error in the public room preview when joining failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t join. Check your connection and try again.'**
  String get roomJoinFailedNetwork;

  /// Small heading of the public room preview sheet.
  ///
  /// In en, this message translates to:
  /// **'Public room'**
  String get roomPublicBadge;

  /// Main button of the public room preview sheet.
  ///
  /// In en, this message translates to:
  /// **'Join and enter'**
  String get roomJoinAndEnter;

  /// Secondary button of the public room preview sheet; closes it.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get roomPreviewDismiss;

  /// Title of the report form.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get roomReportTitle;

  /// Line under the report form title.
  ///
  /// In en, this message translates to:
  /// **'From “{roomName}” · We’ll look into it soon. The person you report won’t be told.'**
  String roomReportFrom(String roomName);

  /// Heading above the choices of what to report (the room or a member).
  ///
  /// In en, this message translates to:
  /// **'What are you reporting?'**
  String get roomReportTarget;

  /// Choice in the report form: report the room itself (name, description).
  ///
  /// In en, this message translates to:
  /// **'Room content'**
  String get roomReportTargetRoom;

  /// Label of the text field in the report form.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get roomReportReasonLabel;

  /// Hint inside the reason field of the report form.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get roomReportReasonHint;

  /// Error when the report is submitted without a reason.
  ///
  /// In en, this message translates to:
  /// **'Please describe what happened'**
  String get roomReportReasonRequired;

  /// Submit button of the report form.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get roomReportSubmit;

  /// Error when sending the report failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the report. Please try again.'**
  String get roomReportFailed;

  /// Snackbar after saving the room info.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get roomEditSaved;

  /// Error in the edit-room sheet when saving failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Please try again.'**
  String get roomEditSaveFailed;

  /// Label of the room name field when creating or editing a room.
  ///
  /// In en, this message translates to:
  /// **'Room name (required)'**
  String get roomNameLabel;

  /// Label of the description field in the edit-room sheet.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get roomEditDescriptionLabel;

  /// Room visibility: anyone can find and join it in the directory.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get roomVisibilityPublic;

  /// Room visibility: not listed; only people with the link or room ID can join.
  ///
  /// In en, this message translates to:
  /// **'Invite only'**
  String get roomVisibilityUnlisted;

  /// Intro at the top of the create-room page.
  ///
  /// In en, this message translates to:
  /// **'A room is where you and your friends work out together. Once it\'s created you\'re the owner and can change these details anytime.'**
  String get roomCreateIntro;

  /// Example inside the room name field on the create-room page.
  ///
  /// In en, this message translates to:
  /// **'e.g. Morning stretch crew'**
  String get roomCreateNameHint;

  /// Label of the description field on the create-room page.
  ///
  /// In en, this message translates to:
  /// **'About (optional)'**
  String get roomCreateDescriptionLabel;

  /// Hint inside the description field on the create-room page.
  ///
  /// In en, this message translates to:
  /// **'What you\'ll do together, and when'**
  String get roomCreateDescriptionHint;

  /// Heading above the visibility choices on the create-room page.
  ///
  /// In en, this message translates to:
  /// **'Who can find this room'**
  String get roomCreateVisibilityTitle;

  /// Explanation under the Public choice. Mentions the directory title roomDiscoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Shown in Discover rooms. Anyone can find it and join right away'**
  String get roomCreatePublicSubtitle;

  /// Explanation under the Invite only choice.
  ///
  /// In en, this message translates to:
  /// **'Not listed. Only people with the invite link or room ID can join'**
  String get roomCreateUnlistedSubtitle;

  /// Error on the create-room page.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the room. Please try again.'**
  String get roomCreateFailed;

  /// Submit button of the create-room page.
  ///
  /// In en, this message translates to:
  /// **'Create and enter'**
  String get roomCreateSubmit;

  /// Snackbar after joining a room by room ID.
  ///
  /// In en, this message translates to:
  /// **'Joined the room'**
  String get roomJoinedToast;

  /// Snackbar after joining a public room.
  ///
  /// In en, this message translates to:
  /// **'Joined “{roomName}”'**
  String roomJoinedNamed(String roomName);

  /// Title of the page listing the user's rooms.
  ///
  /// In en, this message translates to:
  /// **'My rooms'**
  String get roomMyRoomsTitle;

  /// Short button in the app bar that opens the create-room page.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get roomNewShort;

  /// Start of a line at the bottom of My rooms; followed by the link roomHaveIdAction. Keep the trailing space.
  ///
  /// In en, this message translates to:
  /// **'Have an invite link or room ID? '**
  String get roomHaveIdLead;

  /// Underlined link after roomHaveIdLead; opens the field for an invite link or room ID.
  ///
  /// In en, this message translates to:
  /// **'Paste or enter it to join'**
  String get roomHaveIdAction;

  /// Shown instead of the name of a room in My rooms that was disbanded.
  ///
  /// In en, this message translates to:
  /// **'Room disbanded'**
  String get roomTileDissolved;

  /// Shown instead of the name of a room in My rooms that the user was removed from.
  ///
  /// In en, this message translates to:
  /// **'Removed from “{roomName}”'**
  String roomTileRemoved(String roomName);

  /// Hint on a disbanded / removed room in My rooms: tap to clear it from the list.
  ///
  /// In en, this message translates to:
  /// **'Tap to remove'**
  String get roomTileTapToRemove;

  /// Line on a room in My rooms when someone is working out.
  ///
  /// In en, this message translates to:
  /// **'{active} working out · {online} online'**
  String roomTileActive(int active, int online);

  /// Line on a room in My rooms when nobody is online.
  ///
  /// In en, this message translates to:
  /// **'No one online'**
  String get roomTileNobodyOnline;

  /// Line on a room in My rooms when people are online but nobody is working out.
  ///
  /// In en, this message translates to:
  /// **'No one working out · {online} online'**
  String roomTileNobodyActive(int online);

  /// Tag on the room in My rooms that is currently shown in the room tab.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get roomTileCurrent;

  /// Button on a room in My rooms that switches the room tab to it.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get roomTileEnter;

  /// Empty state of My rooms.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t joined any rooms yet'**
  String get roomMyRoomsEmptyTitle;

  /// Body of the My rooms empty state.
  ///
  /// In en, this message translates to:
  /// **'Create one, browse public rooms, or open an invite link from a friend'**
  String get roomMyRoomsEmptyBody;

  /// Text button in the My rooms empty state that opens the field for an invite link or room ID.
  ///
  /// In en, this message translates to:
  /// **'Join with an invite link or room ID'**
  String get roomManualJoinButton;

  /// Title of the sheet for joining a room with an invite link or its ID.
  ///
  /// In en, this message translates to:
  /// **'Paste an invite link or enter a room ID'**
  String get roomManualJoinTitle;

  /// Label of the field that takes an invite link or a room ID.
  ///
  /// In en, this message translates to:
  /// **'Invite link or room ID'**
  String get roomIdLabel;

  /// Error when joining with an empty field (invite link or room ID).
  ///
  /// In en, this message translates to:
  /// **'Please enter an invite link or room ID'**
  String get roomIdRequired;

  /// Confirm button of the join-by-ID sheet.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get roomJoin;

  /// Error in the join-by-ID sheet.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t join. Check the room ID and try again.'**
  String get roomJoinFailed;

  /// Title of the public room directory.
  ///
  /// In en, this message translates to:
  /// **'Discover rooms'**
  String get roomDiscoverTitle;

  /// Hint in the search field of the directory.
  ///
  /// In en, this message translates to:
  /// **'Search room names or descriptions'**
  String get roomDiscoverSearchHint;

  /// Tooltip of the button that clears the search field.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get roomDiscoverClear;

  /// Title of the directory error state.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load'**
  String get roomDiscoverLoadFailed;

  /// Body of the directory error state.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again'**
  String get roomDiscoverLoadFailedBody;

  /// Directory empty state when there are no public rooms.
  ///
  /// In en, this message translates to:
  /// **'No public rooms yet'**
  String get roomDiscoverEmptyTitle;

  /// Body of roomDiscoverEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a public room and invite everyone to work out together'**
  String get roomDiscoverEmptyBody;

  /// Directory state when a search has no results.
  ///
  /// In en, this message translates to:
  /// **'No matching rooms'**
  String get roomDiscoverNoMatchTitle;

  /// Body of roomDiscoverNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Try another keyword, or create your own'**
  String get roomDiscoverNoMatchBody;

  /// Screen reader label of the string of lights at the top of a room. Each card a member finishes lights one bulb; remaining is how many more bulbs until the next stage.
  ///
  /// In en, this message translates to:
  /// **'This week\'s lights: {count} lit, {remaining} to the next stage'**
  String weekGarlandLabel(int count, int remaining);

  /// Screen reader label of the string of lights when every stage is lit this week.
  ///
  /// In en, this message translates to:
  /// **'This week\'s lights: all stages lit, {count} in total'**
  String weekGarlandLabelAllLit(int count);

  /// Screen reader label of the string of lights when nobody has finished a card in this room this week.
  ///
  /// In en, this message translates to:
  /// **'This week\'s lights: none lit yet'**
  String get weekGarlandLabelEmpty;

  /// Title of the sheet that explains the room's weekly string of lights.
  ///
  /// In en, this message translates to:
  /// **'This week\'s lights'**
  String get weekSheetTitle;

  /// Shown in the weekly lights sheet when nobody has lit a bulb this week.
  ///
  /// In en, this message translates to:
  /// **'No lights yet this week. Finish a card to light the first one.'**
  String get weekSheetEmpty;

  /// Progress line in the weekly lights sheet.
  ///
  /// In en, this message translates to:
  /// **'{count} lit · {remaining} to the next stage'**
  String weekSheetProgress(int count, int remaining);

  /// Progress line in the weekly lights sheet when every stage is lit.
  ///
  /// In en, this message translates to:
  /// **'All stages lit · {count} this week'**
  String weekSheetAllLit(int count);

  /// Explains the weekly lights. Body colour is the colour the member chose for their character.
  ///
  /// In en, this message translates to:
  /// **'Every card anyone in this room finishes lights one bulb in their body colour. It starts over every week.'**
  String get weekSheetHow;

  /// One stage of the weekly lights: its number and how many bulbs it needs.
  ///
  /// In en, this message translates to:
  /// **'Stage {index} · {target} lights'**
  String weekSegment(int index, int target);

  /// What everyone who lit a bulb this week gets when a stage is lit. Sweat drops are the app's earn-only currency.
  ///
  /// In en, this message translates to:
  /// **'+{amount} sweat drops each'**
  String weekSegmentReward(int amount);

  /// Title of the recap card for the week that just ended.
  ///
  /// In en, this message translates to:
  /// **'Last week\'s postcard'**
  String get weekPostcardTitle;

  /// Recap line on last week's postcard.
  ///
  /// In en, this message translates to:
  /// **'{count} lights together · reached stage {segments}'**
  String weekPostcardLine(int count, int segments);

  /// Button on last week's postcard that opens the system share sheet.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get weekPostcardShare;

  /// Text shared from last week's postcard. link is the room invite link.
  ///
  /// In en, this message translates to:
  /// **'Last week we lit {count} lights together in “{room}” on CoFit. Come move with us: {link}'**
  String weekPostcardShareText(String room, int count, String link);

  /// Heading above the room's collected weekly stickers.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get weekAlbumTitle;

  /// Screen reader label of a weekly sticker. date is the first day of that week.
  ///
  /// In en, this message translates to:
  /// **'Sticker for the week of {date}'**
  String weekStickerLabel(String date);

  /// Screen reader label of a gold weekly sticker (every stage was lit that week).
  ///
  /// In en, this message translates to:
  /// **'Gold sticker for the week of {date}'**
  String weekStickerGoldLabel(String date);

  /// How many weeks this room has lit every stage, in total.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{All stages lit in 1 week so far} other{All stages lit in {count} weeks so far}}'**
  String weekGoldWeeks(int count);

  /// Name of the app's earn-only currency, earned by finishing workout cards. Provisional name.
  ///
  /// In en, this message translates to:
  /// **'Sweat drops'**
  String get sweatName;

  /// Explains how sweat drops are earned.
  ///
  /// In en, this message translates to:
  /// **'You earn sweat drops by finishing cards: the first few each day give the most, and a bit more when you do one together with a friend. Each stage of a room\'s weekly lights adds some for everyone who lit a bulb.'**
  String get sweatSheetHow;

  /// Explains what sweat drops can be spent on today.
  ///
  /// In en, this message translates to:
  /// **'Spend them on a little something for a friend in your room: tap their character.'**
  String get sweatSheetUse;

  /// Label above the row of small gifts in the friend sheet. price is the cost in sweat drops.
  ///
  /// In en, this message translates to:
  /// **'Leave a little something · {price} sweat drops'**
  String giftRowLabel(int price);

  /// The user's sweat drop balance, shown next to the gift row.
  ///
  /// In en, this message translates to:
  /// **'You have {count}'**
  String giftBalance(int count);

  /// Shown when the user does not have enough sweat drops for a gift.
  ///
  /// In en, this message translates to:
  /// **'Not enough sweat drops yet'**
  String get giftNotEnough;

  /// Confirmation after a small gift was left for a friend. gift is an emoji.
  ///
  /// In en, this message translates to:
  /// **'Left {gift} for {name}'**
  String giftSent(String name, String gift);

  /// Shown when the user already sent this friend a gift today (one per friend per day).
  ///
  /// In en, this message translates to:
  /// **'You already left them something today'**
  String get giftAlreadySent;

  /// Shown when sending a gift failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send it. Try again later.'**
  String get giftSendFailed;

  /// Name of a small gift: a drink.
  ///
  /// In en, this message translates to:
  /// **'A drink'**
  String get giftWater;

  /// Name of a small gift: a towel.
  ///
  /// In en, this message translates to:
  /// **'A towel'**
  String get giftTowel;

  /// Name of a small gift: a flower.
  ///
  /// In en, this message translates to:
  /// **'A flower'**
  String get giftFlower;

  /// Name of a small gift: a rice ball.
  ///
  /// In en, this message translates to:
  /// **'A rice ball'**
  String get giftSnack;

  /// One line in the while-you-were-away module: a friend left a small gift. gift is an emoji.
  ///
  /// In en, this message translates to:
  /// **'{name} left you {gift}'**
  String giftInboxLine(String name, String gift);

  /// Heading of the sheet shown when the app is opened from an invite link.
  ///
  /// In en, this message translates to:
  /// **'Room invite'**
  String get inviteTitle;

  /// Shown in the invite sheet when the room in the link no longer exists.
  ///
  /// In en, this message translates to:
  /// **'This room doesn\'t exist or has been disbanded'**
  String get inviteRoomNotFound;

  /// Shown in the invite sheet when the link does not match the room any more.
  ///
  /// In en, this message translates to:
  /// **'This invite link is invalid or has expired'**
  String get inviteLinkInvalid;

  /// Shown in the invite sheet when the room could not be loaded (usually no network).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the invite. Check your connection and try again.'**
  String get inviteResolveFailed;

  /// Shown in the invite sheet when joining the room failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t join. Please try again.'**
  String get inviteJoinFailed;

  /// Button that closes the invite sheet after an error.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get inviteGotIt;

  /// Main button of the invite sheet when the user is already a member.
  ///
  /// In en, this message translates to:
  /// **'Enter room'**
  String get inviteEnterRoom;

  /// Main button of the invite sheet.
  ///
  /// In en, this message translates to:
  /// **'Join room'**
  String get inviteJoinRoom;

  /// Secondary button of the invite sheet; closes it.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get inviteNotNow;

  /// Title of the sheet shown once after a new user picks a nickname and has no room yet.
  ///
  /// In en, this message translates to:
  /// **'Got an invite link?'**
  String get invitePasteTitle;

  /// Explanation under invitePasteTitle.
  ///
  /// In en, this message translates to:
  /// **'If a friend sent you an invite, paste it here. The whole message works too.'**
  String get invitePasteBody;

  /// Label of the text field in the paste-invite sheet.
  ///
  /// In en, this message translates to:
  /// **'Invite link'**
  String get invitePasteFieldLabel;

  /// Button that pastes the clipboard into the paste-invite sheet. The system may ask to allow pasting.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get invitePasteFromClipboard;

  /// Main button of the paste-invite sheet; opens the room invite found in the text.
  ///
  /// In en, this message translates to:
  /// **'Open invite'**
  String get invitePasteOpen;

  /// Closes the paste-invite sheet; it is not shown again.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get invitePasteSkip;

  /// Shown in the paste-invite sheet when the text contains no invite link.
  ///
  /// In en, this message translates to:
  /// **'No invite link found. Edit it and try again, or skip.'**
  String get invitePasteNotFound;

  /// Shown in the paste-invite sheet when Paste is tapped but the clipboard has no text.
  ///
  /// In en, this message translates to:
  /// **'Nothing to paste'**
  String get invitePasteClipboardEmpty;

  /// Title of the full-screen page shown when this app version is no longer supported.
  ///
  /// In en, this message translates to:
  /// **'Please update CoFit'**
  String get appUpdateRequiredTitle;

  /// Body of the update-required page.
  ///
  /// In en, this message translates to:
  /// **'This version of CoFit can no longer be used. Please update to the latest version in the App Store.'**
  String get appUpdateRequiredBody;

  /// Button that opens CoFit's App Store page (update-required page and update prompt).
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get appUpdateAction;

  /// Title of the dismissible prompt shown once when a newer recommended version exists.
  ///
  /// In en, this message translates to:
  /// **'A new version is available'**
  String get appUpdateRecommendedTitle;

  /// Body of the recommended-update prompt.
  ///
  /// In en, this message translates to:
  /// **'Update to the latest version of CoFit for fixes and improvements.'**
  String get appUpdateRecommendedBody;

  /// Dismiss button of the recommended-update prompt.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get appUpdateLater;

  /// Shown when tapping Update could not open the App Store.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the App Store. Please update CoFit from the App Store app.'**
  String get appUpdateStoreOpenFailed;

  /// Button on the room-page announcement bar; opens the linked web page in the browser.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get appNoticeDetails;

  /// Shown when the announcement's Details link could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the page.'**
  String get appNoticeOpenFailed;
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
      <String>['en', 'ja', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
