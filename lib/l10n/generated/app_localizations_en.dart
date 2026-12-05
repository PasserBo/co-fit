// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonDone => 'Done';

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonClose => 'Close';

  @override
  String commonDurationMinutes(int count) {
    return '$count min';
  }

  @override
  String get navRoom => 'Room';

  @override
  String get navLibrary => 'Cards';

  @override
  String get navMe => 'Me';

  @override
  String get startupFailedTitle => 'CoFit couldn\'t start';

  @override
  String get motionSquat => 'Squat';

  @override
  String get motionLunge => 'Lunge';

  @override
  String get motionPushup => 'Push-up';

  @override
  String get motionRunInPlace => 'Run in place';

  @override
  String get motionJumpingJack => 'Jumping jack';

  @override
  String get motionHighKnees => 'High knees';

  @override
  String get motionPlank => 'Plank';

  @override
  String get motionCrunch => 'Crunch';

  @override
  String get motionLegRaise => 'Leg raise';

  @override
  String get motionSideStretch => 'Side stretch';

  @override
  String get motionCatCow => 'Cat-cow';

  @override
  String get motionForwardFold => 'Forward fold';

  @override
  String get motionSitToStand => 'Sit-to-stand';

  @override
  String get motionDeskPushup => 'Desk push-up';

  @override
  String get motionWallSit => 'Wall sit';

  @override
  String get motionCalfRaise => 'Calf raise';

  @override
  String get motionGluteBridge => 'Glute bridge';

  @override
  String get motionBicepsCurl => 'Dumbbell curl';

  @override
  String get motionShoulderPress => 'Shoulder press';

  @override
  String get motionStepJack => 'Step jack';

  @override
  String get motionFastMarch => 'Fast march';

  @override
  String get motionWalk => 'Walk';

  @override
  String get motionSkater => 'Skater hop';

  @override
  String get motionBurpee => 'Burpee';

  @override
  String get motionMountainClimber => 'Mountain climber';

  @override
  String get motionJumpRope => 'Jump rope';

  @override
  String get motionStandingCrossCrunch => 'Standing cross crunch';

  @override
  String get motionSidePlank => 'Side plank';

  @override
  String get motionBicycleCrunch => 'Bicycle crunch';

  @override
  String get motionRussianTwist => 'Russian twist';

  @override
  String get motionDeadBug => 'Dead bug';

  @override
  String get motionBirdDog => 'Bird dog';

  @override
  String get motionShoulderSqueeze => 'Shoulder blade squeeze';

  @override
  String get motionSeatedTwist => 'Seated twist';

  @override
  String get motionNeckStretch => 'Neck and shoulder stretch';

  @override
  String get motionBreathing => 'Deep breathing';

  @override
  String get motionDownwardDog => 'Downward dog';

  @override
  String get motionChildPose => 'Child\'s pose';

  @override
  String get motionHipStretch => 'Hip stretch';

  @override
  String get intensityEasy => 'Easy';

  @override
  String get intensityModerate => 'Moderate';

  @override
  String get intensityChallenging => 'Challenging';

  @override
  String get authBootstrapConnecting => 'Connecting…';

  @override
  String get authBootstrapLoadingRooms => 'Loading your rooms…';

  @override
  String get authBootstrapLoadingCards => 'Getting your cards ready…';

  @override
  String get authBootstrapRestoringSession => 'Restoring your workout…';

  @override
  String get authBootstrapReady => 'Ready';

  @override
  String get authBootstrapFailed =>
      'Trouble connecting. Let\'s head in anyway.';

  @override
  String get authTagline => 'Work out with friends in one virtual gym';

  @override
  String get authSignInWithApple => 'Sign in with Apple';

  @override
  String get authSignInWithGoogle => 'Sign in with Google';

  @override
  String get authOrDivider => 'or';

  @override
  String get authUseEmail => 'Sign in with email';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authEmailRequired => 'Enter your email.';

  @override
  String get authEmailInvalid => 'Enter a valid email.';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPasswordRequired => 'Enter your password.';

  @override
  String authPasswordTooShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Use at least $count characters.',
      one: 'Use at least 1 character.',
    );
    return '$_temp0';
  }

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authRegister => 'Sign up';

  @override
  String get authSwitchToSignIn => 'Have an account? Sign in';

  @override
  String get authSwitchToRegister => 'No account? Sign up';

  @override
  String get authForgotPassword => 'Forgot password';

  @override
  String get authAppleSignInFailed =>
      'Couldn\'t sign in with Apple. Please try again.';

  @override
  String get authGoogleSignInFailed =>
      'Couldn\'t sign in with Google. Please try again.';

  @override
  String get authEmailAuthFailed => 'Authentication failed. Please try again.';

  @override
  String get authUnknownError => 'Something went wrong. Please try again.';

  @override
  String get authResetNeedsEmail =>
      'Enter a valid email in the email field first, then tap “Forgot password”.';

  @override
  String authResetEmailSent(String email) {
    return 'We sent a password reset email to $email. Check your inbox.';
  }

  @override
  String get authResetEmailFailed =>
      'Couldn\'t send the reset email. Please try again.';

  @override
  String get authLegalConsent =>
      'By signing in, you agree to the <terms>Terms of Use</terms> and <privacy>Privacy Policy</privacy>.';

  @override
  String get authMeTitle => 'Me';

  @override
  String get authMeStatRooms => 'Rooms';

  @override
  String get authMeStatDecks => 'Decks';

  @override
  String get authMeStatCards => 'Cards';

  @override
  String get authMeGroupWorkouts => 'Workouts';

  @override
  String get authMeTotalDuration => 'Total time';

  @override
  String authMeTotalDurationValue(int minutes) {
    return '$minutes min';
  }

  @override
  String get authMeSessionCount => 'Workouts completed';

  @override
  String authMeSessionCountValue(int count) {
    return '$count';
  }

  @override
  String get authMeGroupRooms => 'Rooms';

  @override
  String get authMeMyRooms => 'My rooms';

  @override
  String authMeRoomCountValue(int count) {
    return '$count';
  }

  @override
  String get authMeDiscoverRooms => 'Find public rooms';

  @override
  String get authMeCreateRoom => 'Create a room';

  @override
  String get authMeGroupNotifications => 'Notifications';

  @override
  String get authMePartnerStartPush =>
      'Notify me when a friend starts a workout';

  @override
  String get authMeSystemNotificationsOff =>
      'Notifications are off in system settings';

  @override
  String get authMeOpenSettings => 'Open Settings';

  @override
  String get authMeGroupAccount => 'Account';

  @override
  String get authNicknameLabel => 'Nickname';

  @override
  String get authMeEmailNotLinked => 'Not linked';

  @override
  String get authMeGroupAbout => 'About';

  @override
  String get authPrivacyPolicy => 'Privacy policy';

  @override
  String get authTermsOfUse => 'Terms of use';

  @override
  String get authSignOut => 'Sign out';

  @override
  String get authDeleteAccount => 'Delete account';

  @override
  String get authMeEditBuddy => 'Edit buddy';

  @override
  String get authAnonymousName => 'Anonymous';

  @override
  String get authEditNicknameTitle => 'Edit nickname';

  @override
  String get authNicknameSaveFailed =>
      'Couldn\'t save your nickname. Please try again.';

  @override
  String authOpenLinkFailed(String url) {
    return 'Couldn\'t open $url';
  }

  @override
  String get authSettingSaveFailed =>
      'Couldn\'t save the setting. Please try again.';

  @override
  String get authEnableNotificationsHint =>
      'Allow notifications in Settings → CoFit → Notifications.';

  @override
  String get authDeleteAccountConfirmTitle => 'Delete your account?';

  @override
  String get authDeleteAccountConfirmMessage =>
      'This permanently deletes your profile and nickname, all your decks and custom cards, and your workout history. You\'ll also leave every room, and rooms you created will be deleted. This can\'t be undone.';

  @override
  String get authDeleteAccountReauthRequired =>
      'For your security, sign out and sign in again before deleting your account.';

  @override
  String get authDeleteAccountFailed =>
      'Couldn\'t delete your account. Check your connection and try again.';

  @override
  String get profileOnboardingTitle => 'Your buddy is ready';

  @override
  String get profileOnboardingSubtitle =>
      'Pick a name so friends can spot you in the room';

  @override
  String get profileNicknameLabel => 'Nickname';

  @override
  String get profileNicknameRequired => 'Enter a nickname.';

  @override
  String profileNicknameTooLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nicknames can be at most $count characters.',
      one: 'Nicknames can be at most 1 character.',
    );
    return '$_temp0';
  }

  @override
  String get profileEnterApp => 'Enter CoFit';

  @override
  String get profileSaveFailed => 'Couldn\'t save. Please try again.';

  @override
  String get tourTitle => 'Demo room';

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourFocusTitle => 'Choose your next card';

  @override
  String get tourHintSelf => 'The glowing buddy is you';

  @override
  String get tourHintPlay =>
      'Tap your hand at the bottom, then swipe the middle card up to start a workout';

  @override
  String get tourHintFriends =>
      'Friends show up as buddies in the same room, and you can all see what each other is doing in real time';

  @override
  String tourShortenedNote(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other:
          'Shortened to $seconds seconds for the demo. In a real room, the timer follows the card.',
      one:
          'Shortened to 1 second for the demo. In a real room, the timer follows the card.',
    );
    return '$_temp0';
  }

  @override
  String get tourFinishTitle => 'That\'s one workout in CoFit';

  @override
  String get tourFinishBody =>
      'Sign in, create a room, and invite your friends to work out together in the same room.';

  @override
  String get tourFinishCta => 'Sign in and invite friends';

  @override
  String tourSampleNickname(String label) {
    return 'Sample $label';
  }

  @override
  String get tourSelfName => 'You';

  @override
  String get tourSelfIdleChip => 'Idle';

  @override
  String get actionTypeStrength => 'Strength';

  @override
  String get actionTypeCardio => 'Cardio';

  @override
  String get actionTypeCore => 'Core';

  @override
  String get actionTypeFlexibility => 'Flexibility';

  @override
  String get actionLibrarySectionStrength => 'Strength training';

  @override
  String get actionLibrarySectionCardio => 'Cardio';

  @override
  String get actionCardSourceOfficial => 'Official';

  @override
  String get actionCardSourceCustom => 'Custom';

  @override
  String get actionCardSourceFriend => 'Friend';

  @override
  String get actionCardUnnamed => 'Untitled';

  @override
  String actionDurationSeconds(int seconds) {
    return '$seconds sec';
  }

  @override
  String get actionAmountKindReps => 'Reps';

  @override
  String get actionAmountKindWeight => 'Weight';

  @override
  String get actionAmountKindDistance => 'Distance';

  @override
  String actionAmountReps(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value reps',
      one: '$value rep',
    );
    return '$_temp0';
  }

  @override
  String actionAmountWeight(String value) {
    return '$value kg';
  }

  @override
  String actionAmountDistance(String value) {
    return '$value m';
  }

  @override
  String get actionCardFormAmountInputReps => 'Reps';

  @override
  String get actionCardFormAmountInputWeight => 'Weight (kg)';

  @override
  String get actionCardFormAmountInputDistance => 'Distance (m)';

  @override
  String actionCardFormAmountInputOther(String kind, String unit) {
    return '$kind ($unit)';
  }

  @override
  String actionCardFormAmountChipSelected(String kind, String amount) {
    return '$kind: $amount';
  }

  @override
  String get actionCardFormAmountConfirm => 'OK';

  @override
  String get actionCardFormAmountInvalid => 'Enter a number greater than 0';

  @override
  String get actionCardNoDecksYet =>
      'No decks yet. Create one under My decks first.';

  @override
  String actionCardAddedToDeck(String deck) {
    return 'Added to “$deck”';
  }

  @override
  String actionCardAddToDeckFailed(String error) {
    return 'Couldn\'t add the card: $error';
  }

  @override
  String actionCardDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get actionCardDeleteMessageNoDecks =>
      'This card isn\'t in any deck. This can\'t be undone.';

  @override
  String actionCardDeleteMessageInDecks(int count, String decks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'It will also be removed from $count decks ($decks).',
      one: 'It will also be removed from 1 deck ($decks).',
    );
    return '$_temp0 This can\'t be undone.';
  }

  @override
  String get actionNameListSeparator => ', ';

  @override
  String actionCardDeleted(String name) {
    return 'Deleted “$name”';
  }

  @override
  String actionCardDeleteFailed(String error) {
    return 'Couldn\'t delete the card: $error';
  }

  @override
  String actionCardMotionTypeDefault(String type) {
    return 'Default for $type';
  }

  @override
  String get actionCardNotInAnyDeck => 'Not in any deck yet';

  @override
  String actionCardInDecks(int count, String decks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count decks: $decks',
      one: 'In 1 deck: $decks',
    );
    return '$_temp0';
  }

  @override
  String get actionCardAddToDeck => 'Add to deck';

  @override
  String get actionCardEdit => 'Edit card';

  @override
  String get actionCardDelete => 'Delete card';

  @override
  String get actionCardPickDeckTitle => 'Add to which deck?';

  @override
  String actionCardPickDeckAlreadyIn(int count) {
    return 'Already ×$count · add another';
  }

  @override
  String actionDeckCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '1 card',
    );
    return '$_temp0';
  }

  @override
  String get actionCardCreate => 'Create card';

  @override
  String get actionCardCreated => 'Card created';

  @override
  String get actionLibraryTabCards => 'Cards';

  @override
  String get actionLibraryTabDecks => 'My decks';

  @override
  String get actionLibraryCreateCardHint =>
      'Make it fit how you work out · share with friends';

  @override
  String get actionLibrarySeeAll => 'All ›';

  @override
  String get actionDeckNew => 'New deck';

  @override
  String get actionDeckCreateConfirm => 'Create';

  @override
  String actionDeckCreateFailed(String error) {
    return 'Couldn\'t create the deck: $error';
  }

  @override
  String actionDeckSetActiveDone(String deck) {
    return 'Now using “$deck”';
  }

  @override
  String get actionDeckRenameTitle => 'Rename deck';

  @override
  String actionDeckRenameFailed(String error) {
    return 'Couldn\'t rename the deck: $error';
  }

  @override
  String actionDeckDeleteTitle(String deck) {
    return 'Delete the deck “$deck”?';
  }

  @override
  String get actionDeckDeleteMessage => 'This can\'t be undone.';

  @override
  String actionDeckDeleteMessageActiveNext(String next) {
    return 'This deck is in use. After deleting it you\'ll be using “$next”. This can\'t be undone.';
  }

  @override
  String get actionDeckDeleteMessageActiveNone =>
      'This deck is in use. After deleting it no deck will be in use. This can\'t be undone.';

  @override
  String actionDeckDeleted(String deck) {
    return 'Deleted “$deck”';
  }

  @override
  String actionDeckDeletedSwitched(String deck, String next) {
    return 'Deleted “$deck” · now using “$next”';
  }

  @override
  String actionDeckDeleteFailed(String error) {
    return 'Couldn\'t delete the deck: $error';
  }

  @override
  String actionCardFormMotionTypeDefault(String type) {
    return 'Type default ($type)';
  }

  @override
  String get actionCardFormSaveFailed => 'Couldn\'t save. Please try again.';

  @override
  String get actionCardFormName => 'Name';

  @override
  String get actionCardFormNameHint => 'e.g. Kettlebell swing';

  @override
  String get actionCardFormType => 'Type';

  @override
  String get actionCardFormMotion => 'Movement';

  @override
  String get actionCardFormDuration => 'Duration';

  @override
  String actionCardFormPresetSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String actionCardFormPresetMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get actionCardFormDurationCustom => 'Custom';

  @override
  String get actionCardFormDurationCustomLabel => 'Custom duration (seconds)';

  @override
  String get actionCardFormIntensity => 'Intensity (optional)';

  @override
  String get actionCardFormAmounts => 'How much (optional, pick any)';

  @override
  String get actionCardFormSaveChanges => 'Save changes';

  @override
  String get actionDeckAddCardsTitle => 'Add cards';

  @override
  String get actionDeckAddCardsHint =>
      'The same card can be added more than once';

  @override
  String get actionDeckAddCardsFilterAll => 'All';

  @override
  String get actionDeckAddCardsPick => 'Pick cards';

  @override
  String actionDeckAddCardsConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count cards',
      one: 'Add 1 card',
    );
    return '$_temp0';
  }

  @override
  String get actionDeckAddCardsEmpty => 'No cards of this type yet';

  @override
  String actionDeckSaveFailed(String error) {
    return 'Couldn\'t save: $error';
  }

  @override
  String get actionDeckActiveBadge => 'In use';

  @override
  String actionDeckDetailSummary(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '1 card',
    );
    return '$_temp0 · about $minutes min · press and hold to reorder';
  }

  @override
  String get actionDeckCardDeleted => 'Deleted card';

  @override
  String actionDeckCardOccurrence(int n) {
    return 'No. $n';
  }

  @override
  String get actionDeckAddCard => 'Add cards';

  @override
  String get actionDeckListEmpty =>
      'No decks yet — create one to keep your go-to exercises together';

  @override
  String get actionDeckRowEmpty => 'Empty · add your first card ›';

  @override
  String actionDeckSummary(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '1 card',
    );
    return '$_temp0 · about $minutes min';
  }

  @override
  String get actionDeckMenuSetActive => 'Use this deck';

  @override
  String get actionDeckMenuRename => 'Rename';

  @override
  String get actionDeckMenuDelete => 'Delete deck';

  @override
  String get actionDeckNameLabel => 'Deck name';

  @override
  String actionDeckNameInvalid(int max) {
    return 'Use 1–$max characters';
  }

  @override
  String get actionDeckSwitcherSeeAll => 'See all decks →';

  @override
  String get actionMotionPickerTitle => 'Choose a movement';

  @override
  String get actionMotionPickerHint =>
      'Your buddy does this movement in the room. Skip it to use the default for the card\'s type.';

  @override
  String get actionMotionPickerDefaultSection => 'Default';

  @override
  String get actionMotionPickerTypeDefault => 'Type default';

  @override
  String get actionFanEmpty => 'This deck has no cards yet';

  @override
  String actionFanSwipeHint(String card) {
    return '↑ Swipe up to play · $card';
  }

  @override
  String get actionHistoryTitle => 'Workout history';

  @override
  String get actionHistoryCoachEntry => 'AI coach';

  @override
  String get actionHistoryLoadFailed => 'Couldn\'t load your workouts';

  @override
  String get actionHistoryEmptyTitle => 'No workouts yet';

  @override
  String get actionHistoryEmptyBody =>
      'Head back to the room and play your first exercise card';

  @override
  String get actionHistoryGoToRoom => 'Go to room';

  @override
  String get actionHistoryToday => 'Today';

  @override
  String get actionHistoryYesterday => 'Yesterday';

  @override
  String get actionHistoryLimitNote => 'Showing your 100 most recent workouts';

  @override
  String get actionHistoryThisWeek => 'This week';

  @override
  String actionHistoryWeekWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '1 workout',
    );
    return '$_temp0';
  }

  @override
  String get actionTagQuiet => 'Quiet';

  @override
  String get actionTagDesk => 'At your desk';

  @override
  String get actionTagNoSweat => 'No sweat';

  @override
  String get actionTagBed => 'Bed or sofa';

  @override
  String get actionTagWalk => 'Walking';

  @override
  String get actionLibraryFilterEmpty => 'No cards fit all of these';

  @override
  String get actionLibraryFilterClear => 'Clear filters';

  @override
  String get actionDeckSeedFallback => 'My deck';

  @override
  String get homeSheetHandleLabel => 'Today panel handle';

  @override
  String get homeSheetRecommendationTitle => 'Today\'s pick';

  @override
  String homeSheetRecommendationMeta(String type, int minutes) {
    return '$type · $minutes min';
  }

  @override
  String get dailyGoalProgressTitle => 'Today\'s progress';

  @override
  String dailyGoalValueCards(int current, int target) {
    return '$current / $target cards';
  }

  @override
  String dailyGoalValueMinutes(int current, int target) {
    return '$current / $target min';
  }

  @override
  String dailyGoalRemainingCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more cards to go',
      one: '1 more card to go',
    );
    return '$_temp0';
  }

  @override
  String dailyGoalRemainingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more minutes to go',
      one: '1 more minute to go',
    );
    return '$_temp0';
  }

  @override
  String get dailyGoalReached => 'Today\'s goal reached';

  @override
  String get dailyGoalStartFromRecommendation => 'Start with today\'s pick';

  @override
  String get dailyGoalEditTargetTooltip => 'Change today\'s goal';

  @override
  String get dailyGoalTargetTitle => 'Today\'s goal';

  @override
  String get dailyGoalTargetHint =>
      'Stays the same every day. You can change it anytime.';

  @override
  String dailyGoalChoiceCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '1 card',
    );
    return '$_temp0';
  }

  @override
  String dailyGoalChoiceMinutes(int count) {
    return '$count min';
  }

  @override
  String get memoFeelEasy => 'Easy';

  @override
  String get memoFeelOk => 'Just right';

  @override
  String get memoFeelHard => 'Tough';

  @override
  String get memoJustNowLabel => 'Just now';

  @override
  String get memoNotePlaceholder => 'Add a note…';

  @override
  String get memoNoteTitle => 'Add a note';

  @override
  String get memoNoteLabel => 'How did it feel?';

  @override
  String get memoNoteTooLong => 'Too long';

  @override
  String get memoSaveFailed => 'Couldn\'t save. Please try again later.';

  @override
  String get memoDeleteAction => 'Delete memo';

  @override
  String get memoDeleteTitle => 'Delete this memo?';

  @override
  String get memoDeleteMessage =>
      'Your workout stays in your history. Only the feeling and note you added will be removed.';

  @override
  String get memoDeleteFailed => 'Couldn\'t delete. Please try again later.';

  @override
  String get pushOfferTitle => 'Get notified when friends start a workout?';

  @override
  String pushOfferBodyNewRoomNamed(String room) {
    return 'Turn on notifications and you\'ll know right away when a friend joins “$room” and starts a workout. We won\'t spam you, and you can turn it off anytime in Me.';
  }

  @override
  String get pushOfferBodyNewRoom =>
      'Turn on notifications and you\'ll know right away when a friend joins your room and starts a workout. We won\'t spam you, and you can turn it off anytime in Me.';

  @override
  String pushOfferBodyJoinedNamed(String room) {
    return 'Turn on notifications and you\'ll know right away when someone in “$room” starts a workout, so you can join in. We won\'t spam you, and you can turn it off anytime in Me.';
  }

  @override
  String get pushOfferBodyJoined =>
      'Turn on notifications and you\'ll know right away when someone in your room starts a workout, so you can join in. We won\'t spam you, and you can turn it off anytime in Me.';

  @override
  String get pushOfferConfirm => 'Turn on notifications';

  @override
  String get pushOfferLater => 'Not now';

  @override
  String get blockActionBlock => 'Block';

  @override
  String get blockActionBlockSubtitle =>
      'Stop seeing them and getting notifications about them';

  @override
  String get blockActionReport => 'Report';

  @override
  String get blockActionReportSubtitle => 'Tell us what happened';

  @override
  String get blockActionRemove => 'Remove from room';

  @override
  String get blockActionRemoveSubtitle => 'They\'ll leave this room';

  @override
  String blockConfirmTitle(String name) {
    return 'Block “$name”?';
  }

  @override
  String get blockConfirmEffects =>
      'You\'ll no longer see their buddy, nickname or workout status, and you won\'t get notifications about them. They won\'t be told.';

  @override
  String get blockConfirmStillVisible =>
      'They may still see you in rooms you share. If you don\'t want that, you can leave the room.';

  @override
  String get blockConfirmOwnerHint =>
      'This is their room. You can also leave it.';

  @override
  String get blockConfirmAlsoReport => 'Also report';

  @override
  String get blockConfirmReportNoteHint => 'What happened? (optional)';

  @override
  String get blockConfirmAlsoRemove => 'Also remove from this room';

  @override
  String blockDone(String name) {
    return 'Blocked “$name”';
  }

  @override
  String get blockFailed => 'Couldn\'t block. Please try again.';

  @override
  String get blockRemovalFailed =>
      'Blocked, but they couldn\'t be removed from the room. You can try again from the member list.';

  @override
  String get blockReportFailed =>
      'Blocked, but the report wasn\'t sent. You can report again from the room menu.';

  @override
  String blockMembersHiddenRow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blocked users',
      one: '1 blocked user',
    );
    return '$_temp0';
  }

  @override
  String get blockListTitle => 'Blocked users';

  @override
  String get blockListEmpty =>
      'No one here. You can block someone from a room\'s member list.';

  @override
  String get blockListUnblock => 'Unblock';

  @override
  String get blockListDeletedUser => 'Deleted account';

  @override
  String get blockListUnblockFailed => 'Couldn\'t unblock. Please try again.';

  @override
  String get blockReportAlsoBlock => 'Also block this person';

  @override
  String get blockReportReceived => 'Report received. Thank you.';
}
