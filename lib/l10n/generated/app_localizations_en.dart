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
  String get authErrorInvalidEmail => 'That email address doesn\'t look right.';

  @override
  String get authErrorWrongCredentials => 'Wrong email or password.';

  @override
  String get authErrorEmailInUse =>
      'An account with this email already exists. Try signing in instead.';

  @override
  String get authErrorWeakPassword =>
      'Password is too weak. Use at least 6 characters.';

  @override
  String get authErrorUserDisabled => 'This account has been disabled.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get authErrorNetwork =>
      'Couldn\'t connect. Check your connection and try again.';

  @override
  String get profileOnboardingTitle => 'Your buddy is ready';

  @override
  String get profileOnboardingSubtitle =>
      'Pick a name so friends can spot you in the room';

  @override
  String get profileOnboardingColorLabel =>
      'Pick a color. You can change it later.';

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
  String actionCardAddedToDeck(String deck) {
    return 'Added to “$deck”';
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
  String get actionCardDeleteFailed =>
      'Couldn\'t delete the card. Please try again.';

  @override
  String actionCardMotionTypeDefault(String type) {
    return 'Default for $type';
  }

  @override
  String get actionCardEdit => 'Edit card';

  @override
  String get actionCardDelete => 'Delete card';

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
  String get actionLibraryTabDecks => 'Decks';

  @override
  String get actionLibraryCreateCardHint =>
      'Make it fit how you work out · share with friends';

  @override
  String get actionLibrarySeeAll => 'All ›';

  @override
  String get actionDeckNew => 'New deck';

  @override
  String get actionDeckCreateFailed =>
      'Couldn\'t create the deck. Please try again.';

  @override
  String actionDeckSetActiveDone(String deck) {
    return 'Now using “$deck”';
  }

  @override
  String get actionDeckRenameTitle => 'Rename deck';

  @override
  String get actionDeckRenameFailed =>
      'Couldn\'t rename the deck. Please try again.';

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
  String actionDeckDeleted(String deck) {
    return 'Deleted “$deck”';
  }

  @override
  String actionDeckDeletedSwitched(String deck, String next) {
    return 'Deleted “$deck” · now using “$next”';
  }

  @override
  String get actionDeckDeleteFailed =>
      'Couldn\'t delete the deck. Please try again.';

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
  String get actionDeckSaveFailed => 'Couldn\'t save. Please try again.';

  @override
  String get actionDeckActiveBadge => 'In use';

  @override
  String get actionDeckCardDeleted => 'Deleted card';

  @override
  String get actionDeckRowEmpty => 'Empty · add your first card ›';

  @override
  String get actionDeckMenuSetActive => 'Use as hand';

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
  String get actionCardsLoadFailed =>
      'Couldn\'t load the cards. Check your connection and try again.';

  @override
  String get actionDecksLoadFailed =>
      'Couldn\'t load your decks. Check your connection and try again.';

  @override
  String get actionDeckSectionMine => 'My decks';

  @override
  String get actionDeckSectionOfficial => 'Official decks';

  @override
  String get actionDeckMineEmptyHint =>
      'Pick an official deck and make it your own, or start from scratch.';

  @override
  String actionDeckTraitMinutes(int minutes) {
    return 'about $minutes min';
  }

  @override
  String get actionDeckTraitSeparator => ' · ';

  @override
  String actionDeckCopyNumbered(String name, int number) {
    return '$name $number';
  }

  @override
  String actionDeckDefaultNumbered(int number) {
    return 'My deck $number';
  }

  @override
  String get actionLibrarySourceAll => 'All';

  @override
  String get actionLibrarySourceOfficial => 'Official';

  @override
  String get actionLibrarySourceMine => 'Made by me';

  @override
  String get actionDeckUse => 'Use this deck';

  @override
  String get actionDeckSetAsHand => 'Use as hand';

  @override
  String get actionDeckBuild => 'Build';

  @override
  String actionDeckBasedOnOfficial(String deck) {
    return 'Based on the official deck “$deck”';
  }

  @override
  String get actionDeckCopiesOfThis => 'My decks based on this one';

  @override
  String get actionDeckDetailEmpty => 'No cards in this deck yet';

  @override
  String actionDeckDeleteMessageActiveOfficial(String next) {
    return 'This deck is in use. After deleting it you\'ll be using the official deck “$next”. This can\'t be undone.';
  }

  @override
  String get actionDeckCopyAndEdit => 'Copy and edit';

  @override
  String get actionDeckCopyFailed =>
      'Couldn\'t copy the deck. Please try again.';

  @override
  String get actionDeckStartTitle => 'Where do you want to start?';

  @override
  String get actionDeckStartOfficial => 'From an official deck';

  @override
  String get actionDeckStartOfficialHint =>
      'Pick one and change it as you like';

  @override
  String get actionDeckStartBlank => 'Blank';

  @override
  String get actionDeckStartBlankHint => 'Start with no cards';

  @override
  String get actionDeckStartCopyHand => 'Copy my current hand';

  @override
  String get actionDeckStartPickOfficial => 'Pick an official deck';

  @override
  String get actionCardInMyDecksTitle => 'In my decks';

  @override
  String get actionCardNewDeckWithCard => 'New deck with this card';

  @override
  String get actionCardInOfficialDecks => 'In official decks';

  @override
  String get actionCardRemoveFromHand => 'Remove from this deck';

  @override
  String actionCardRemovedFromDeck(String deck) {
    return 'Removed from “$deck”';
  }

  @override
  String get actionDeckBuilderEmpty => 'Tap a card below to add it';

  @override
  String get actionDeckBuilderSlotsHint => 'Drag to reorder · tap to remove';

  @override
  String get actionDeckBuilderLibraryHint =>
      'Tap to add or remove · long-press for details';

  @override
  String actionDeckBuilderAdded(String card) {
    return 'Added “$card”';
  }

  @override
  String actionDeckBuilderRemoved(String card) {
    return 'Removed “$card”';
  }

  @override
  String get actionDeckBuilderMoved => 'Order changed';

  @override
  String get actionDeckBuilderUndo => 'Undo';

  @override
  String get actionDeckTypeMix => 'Card types';

  @override
  String get roomDeckInUseLabel => 'In use';

  @override
  String get roomDeckRecentLabel => 'Recently used';

  @override
  String get roomDeckEdit => 'Edit';

  @override
  String get roomDeckDetail => 'Details';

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
  String get streakLabel => 'Streak';

  @override
  String streakCountWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks in a row',
      one: '1 week in a row',
    );
    return '$_temp0';
  }

  @override
  String get streakStart => 'Start a streak';

  @override
  String get streakRestart => 'Start again';

  @override
  String get streakWeekQualified => 'This week counts';

  @override
  String streakWeekDaysToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more days this week',
      one: '1 more day this week',
    );
    return '$_temp0';
  }

  @override
  String streakLongestWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Longest: $count weeks',
      one: 'Longest: 1 week',
    );
    return '$_temp0';
  }

  @override
  String streakWeekProgressSemantics(int days, int target) {
    return '$days of $target days this week';
  }

  @override
  String get calendarPreviousMonth => 'Previous month';

  @override
  String get calendarNextMonth => 'Next month';

  @override
  String calendarDayCards(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '1 card',
    );
    return '$date, $_temp0';
  }

  @override
  String cheerSheetDoing(String card) {
    return 'Doing $card';
  }

  @override
  String get cheerRowLabel => 'Cheer them on';

  @override
  String get cheerAlreadySent => 'You already cheered for this card';

  @override
  String get cheerSendFailed => 'Couldn\'t send. Try again.';

  @override
  String get cheerEmojiClap => 'Clap';

  @override
  String get cheerEmojiFire => 'Fire';

  @override
  String get cheerEmojiMuscle => 'Flexed arm';

  @override
  String get cheerEmojiHeart => 'Heart';

  @override
  String get cheerEmojiStar => 'Star';

  @override
  String followAction(String card) {
    return 'Do $card together';
  }

  @override
  String followStarted(String name) {
    return 'Doing it with $name';
  }

  @override
  String get followStartFailed => 'Couldn\'t start. Try again.';

  @override
  String followNotice(String name) {
    return '$name is doing it with you';
  }

  @override
  String get inboxTitle => 'While you were away';

  @override
  String inboxCheer(String name, String emoji) {
    return '$name cheered you on $emoji';
  }

  @override
  String inboxFollowCard(String name, String card) {
    return '$name did $card with you';
  }

  @override
  String inboxFollow(String name) {
    return '$name did a card with you';
  }

  @override
  String inboxMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more',
      one: '1 more',
    );
    return '$_temp0';
  }

  @override
  String get inboxDismiss => 'Got it';

  @override
  String get inboxSomeone => 'Someone';

  @override
  String get growthStageName1 => 'New bean';

  @override
  String get growthStageName2 => 'Warming up';

  @override
  String get growthStageName3 => 'Getting the hang of it';

  @override
  String get growthStageName4 => 'Regular';

  @override
  String get growthStageName5 => 'Full of energy';

  @override
  String growthStageLabel(int stage, String name) {
    return 'Stage $stage · $name';
  }

  @override
  String growthStageNumber(int stage) {
    return 'Stage $stage';
  }

  @override
  String growthToNextStage(int count) {
    return '$count more to the next stage';
  }

  @override
  String growthToNextStar(int count) {
    return '$count more to the next star';
  }

  @override
  String growthStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String growthLevelUp(String label) {
    return 'Grew up: $label';
  }

  @override
  String get factionStrength => 'Strength type';

  @override
  String get factionCardio => 'Cardio type';

  @override
  String get factionCore => 'Core type';

  @override
  String get factionFlexibility => 'Flexibility type';

  @override
  String get factionBalanced => 'All-rounder';

  @override
  String get bodyColorTitle => 'Body color';

  @override
  String get bodyColorHint => 'This is the color friends see in your rooms.';

  @override
  String get bodyColorSaveFailed => 'Couldn\'t save. Try again later.';

  @override
  String get bodyColorWhite => 'White';

  @override
  String get bodyColorCoral => 'Coral';

  @override
  String get bodyColorSun => 'Sunny yellow';

  @override
  String get bodyColorSky => 'Sky blue';

  @override
  String get bodyColorMint => 'Mint';

  @override
  String get bodyColorLilac => 'Lilac';

  @override
  String get characterAppearance => 'Look';

  @override
  String get characterAppearanceUnset => 'Pick a color';

  @override
  String get characterHabit => 'Habit move';

  @override
  String get characterCollection => 'Collection';

  @override
  String characterCollectionValue(int done, int total) {
    return '$done / $total';
  }

  @override
  String get characterHistory => 'Workout log';

  @override
  String get characterSettings => 'Settings';

  @override
  String get masteryTierNew => 'New';

  @override
  String get masteryTierHandy => 'Familiar';

  @override
  String get masteryTierSkilled => 'Skilled';

  @override
  String get masteryTierSignature => 'Signature';

  @override
  String get masteryTierShiny => 'Shiny';

  @override
  String get masterySectionTitle => 'You and this card';

  @override
  String get masteryNeverDone => 'Not done yet';

  @override
  String masteryDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Done $count times',
      one: 'Done once',
    );
    return '$_temp0';
  }

  @override
  String masteryToNext(int count, String tier) {
    return '$count more to $tier';
  }

  @override
  String masteryFirstDone(String date) {
    return 'First time: $date';
  }

  @override
  String masteryTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Done together $count times',
      one: 'Done together once',
    );
    return '$_temp0';
  }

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

  @override
  String get roomConnecting => 'Connecting to the room…';

  @override
  String get roomConnectionOffline =>
      'You\'re offline. We\'ll reconnect automatically.';

  @override
  String get roomConnectionUnavailable =>
      'Live status isn\'t available right now, so you can\'t see what others are doing';

  @override
  String get roomSelfName => 'You';

  @override
  String roomActivityChip(String name, int minutes) {
    return '$name $minutes min';
  }

  @override
  String get roomStateActive => 'Working out';

  @override
  String get roomStatePaused => 'Paused';

  @override
  String get roomStateIdle => 'Idle';

  @override
  String get roomMemberOffline => 'Offline';

  @override
  String get roomMemberOnline => 'Online';

  @override
  String get roomHudTitle => 'Now doing';

  @override
  String roomTopBarCounts(int memberCount, int activeCount) {
    String _temp0 = intl.Intl.pluralLogic(
      memberCount,
      locale: localeName,
      other: '$memberCount members',
      one: '1 member',
    );
    return '$_temp0 · $activeCount working out';
  }

  @override
  String get roomTopBarIndexLabel => 'Room ';

  @override
  String get roomOwnerBadge => 'Owner';

  @override
  String get roomActionEditInfo => 'Edit room info';

  @override
  String get roomActionEditInfoSubtitle => 'Name · description · visibility';

  @override
  String get roomActionInvite => 'Invite friends';

  @override
  String get roomActionInviteSubtitle => 'Share the room link';

  @override
  String get roomActionManageMembers => 'Manage members';

  @override
  String get roomActionManageMembersSubtitle => 'See members · remove members';

  @override
  String get roomActionDissolve => 'Disband room';

  @override
  String get roomActionDissolveSubtitle =>
      'Owners can\'t leave, only disband · can\'t be undone';

  @override
  String get roomActionMembers => 'Members';

  @override
  String get roomActionMembersSubtitle => 'See members · who\'s online';

  @override
  String get roomActionLeave => 'Leave room';

  @override
  String get roomActionLeaveSubtitle =>
      'To come back you\'ll need a new invite or the room ID';

  @override
  String get roomActionMute => 'Mute notifications';

  @override
  String get roomActionMuteSubtitle =>
      'Don\'t notify me when friends start a workout here';

  @override
  String get roomActionUnmute => 'Unmute';

  @override
  String get roomActionUnmuteSubtitle =>
      'Get notified again when friends start a workout';

  @override
  String get roomActionReport => 'Report';

  @override
  String get roomActionReportSubtitle => 'Report room content or a member';

  @override
  String roomMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get roomTileJoined => 'Joined';

  @override
  String get roomTileView => 'View';

  @override
  String roomShareText(String roomName, String link) {
    return 'Work out with me on CoFit! Join my room “$roomName”: $link';
  }

  @override
  String roomCreatedReady(String roomName) {
    return '“$roomName” is ready';
  }

  @override
  String get roomCreatedHint =>
      'Send the link to friends and they can join in one tap';

  @override
  String get roomLinkCopy => 'Copy';

  @override
  String get roomLinkCopied => 'Copied';

  @override
  String get roomCreatedShare => 'Share with friends';

  @override
  String get roomCreatedLater => 'Look around the room first';

  @override
  String roomDissolveTitle(String roomName) {
    return 'Disband “$roomName”?';
  }

  @override
  String get roomDissolveBodyLead =>
      'The room will be deleted and all members will lose access. This ';

  @override
  String get roomDissolveBodyEmphasis => 'can\'t be undone';

  @override
  String get roomDissolveBodyTail => '. Type the room name to confirm:';

  @override
  String get roomDissolveConfirm => 'Disband';

  @override
  String roomPlayed(String cardName) {
    return 'Played “$cardName”. Let’s go!';
  }

  @override
  String get roomPlayFailed => 'Couldn\'t play the card. Please try again.';

  @override
  String roomPushMuted(String roomName) {
    return 'Muted notifications for “$roomName”';
  }

  @override
  String roomPushUnmuted(String roomName) {
    return 'Notifications for “$roomName” are back on';
  }

  @override
  String get roomSettingSaveFailed =>
      'Couldn\'t save the setting. Please try again.';

  @override
  String roomDissolved(String roomName) {
    return 'Disbanded “$roomName”';
  }

  @override
  String get roomDissolveFailed =>
      'Couldn\'t disband the room. Please try again.';

  @override
  String roomLeaveTitle(String roomName) {
    return 'Leave “$roomName”?';
  }

  @override
  String get roomLeaveMessage =>
      'To come back you\'ll need a new invite or the room ID.';

  @override
  String roomLeft(String roomName) {
    return 'Left “$roomName”';
  }

  @override
  String get roomLeaveFailed => 'Couldn\'t leave the room. Please try again.';

  @override
  String roomGoneDissolvedNamed(String roomName) {
    return '“$roomName” was disbanded';
  }

  @override
  String get roomGoneDissolved => 'This room was disbanded';

  @override
  String roomGoneRemovedNamed(String roomName) {
    return 'You were removed from “$roomName”';
  }

  @override
  String get roomGoneRemoved => 'You were removed from this room';

  @override
  String get roomFanFocusTitle => 'Choose your next card';

  @override
  String get roomNoDeck => 'No deck selected';

  @override
  String get roomDeckSheetTitle => 'Choose a deck';

  @override
  String get roomEmptyTitle => 'Your buddy is ready';

  @override
  String get roomEmptyBody =>
      'Create a room and send the link to friends, or join a public room, and play your first card together';

  @override
  String get roomCreateAction => 'Create a room';

  @override
  String get roomDiscoverAction => 'Find public rooms';

  @override
  String get roomHaveInvite => 'Have an invite link or room ID?';

  @override
  String roomRemoveMemberTitle(String name) {
    return 'Remove “$name”?';
  }

  @override
  String get roomRemoveMemberMessage =>
      'They\'ll leave this room. They can still rejoin with an invite link or the room ID.';

  @override
  String get roomRemoveMemberConfirm => 'Remove';

  @override
  String roomRemoveMemberFailed(String name) {
    return 'Couldn\'t remove “$name”. Please try again.';
  }

  @override
  String get roomMembersTitle => 'Members';

  @override
  String roomMembersSummary(int count, int online) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0 · $online online';
  }

  @override
  String roomMemberSelf(String name) {
    return '$name (me)';
  }

  @override
  String get roomJoinFailedNetwork =>
      'Couldn\'t join. Check your connection and try again.';

  @override
  String get roomPublicBadge => 'Public room';

  @override
  String get roomJoinAndEnter => 'Join and enter';

  @override
  String get roomPreviewDismiss => 'Not now';

  @override
  String get roomReportTitle => 'Report';

  @override
  String roomReportFrom(String roomName) {
    return 'From “$roomName” · We’ll look into it soon. The person you report won’t be told.';
  }

  @override
  String get roomReportTarget => 'What are you reporting?';

  @override
  String get roomReportTargetRoom => 'Room content';

  @override
  String get roomReportReasonLabel => 'Reason';

  @override
  String get roomReportReasonHint => 'What happened?';

  @override
  String get roomReportReasonRequired => 'Please describe what happened';

  @override
  String get roomReportSubmit => 'Submit report';

  @override
  String get roomReportFailed => 'Couldn\'t send the report. Please try again.';

  @override
  String get roomEditSaved => 'Saved';

  @override
  String get roomEditSaveFailed => 'Couldn\'t save. Please try again.';

  @override
  String get roomNameLabel => 'Room name (required)';

  @override
  String get roomEditDescriptionLabel => 'Description (optional)';

  @override
  String get roomVisibilityPublic => 'Public';

  @override
  String get roomVisibilityUnlisted => 'Invite only';

  @override
  String get roomCreateIntro =>
      'A room is where you and your friends work out together. Once it\'s created you\'re the owner and can change these details anytime.';

  @override
  String get roomCreateNameHint => 'e.g. Morning stretch crew';

  @override
  String get roomCreateDescriptionLabel => 'About (optional)';

  @override
  String get roomCreateDescriptionHint => 'What you\'ll do together, and when';

  @override
  String get roomCreateVisibilityTitle => 'Who can find this room';

  @override
  String get roomCreatePublicSubtitle =>
      'Shown in Discover rooms. Anyone can find it and join right away';

  @override
  String get roomCreateUnlistedSubtitle =>
      'Not listed. Only people with the invite link or room ID can join';

  @override
  String get roomCreateFailed => 'Couldn\'t create the room. Please try again.';

  @override
  String get roomCreateSubmit => 'Create and enter';

  @override
  String get roomJoinedToast => 'Joined the room';

  @override
  String roomJoinedNamed(String roomName) {
    return 'Joined “$roomName”';
  }

  @override
  String get roomMyRoomsTitle => 'My rooms';

  @override
  String get roomNewShort => 'New';

  @override
  String get roomHaveIdLead => 'Have an invite link or room ID? ';

  @override
  String get roomHaveIdAction => 'Paste or enter it to join';

  @override
  String get roomTileDissolved => 'Room disbanded';

  @override
  String roomTileRemoved(String roomName) {
    return 'Removed from “$roomName”';
  }

  @override
  String get roomTileTapToRemove => 'Tap to remove';

  @override
  String roomTileActive(int active, int online) {
    return '$active working out · $online online';
  }

  @override
  String get roomTileNobodyOnline => 'No one online';

  @override
  String roomTileNobodyActive(int online) {
    return 'No one working out · $online online';
  }

  @override
  String get roomTileCurrent => 'Current';

  @override
  String get roomTileEnter => 'Enter';

  @override
  String get roomMyRoomsEmptyTitle => 'You haven\'t joined any rooms yet';

  @override
  String get roomMyRoomsEmptyBody =>
      'Create one, browse public rooms, or open an invite link from a friend';

  @override
  String get roomManualJoinButton => 'Join with an invite link or room ID';

  @override
  String get roomManualJoinTitle => 'Paste an invite link or enter a room ID';

  @override
  String get roomIdLabel => 'Invite link or room ID';

  @override
  String get roomIdRequired => 'Please enter an invite link or room ID';

  @override
  String get roomJoin => 'Join';

  @override
  String get roomJoinFailed =>
      'Couldn\'t join. Check the room ID and try again.';

  @override
  String get roomDiscoverTitle => 'Discover rooms';

  @override
  String get roomDiscoverSearchHint => 'Search room names or descriptions';

  @override
  String get roomDiscoverClear => 'Clear';

  @override
  String get roomDiscoverLoadFailed => 'Couldn\'t load';

  @override
  String get roomDiscoverLoadFailedBody =>
      'Check your connection and try again';

  @override
  String get roomDiscoverEmptyTitle => 'No public rooms yet';

  @override
  String get roomDiscoverEmptyBody =>
      'Create a public room and invite everyone to work out together';

  @override
  String get roomDiscoverNoMatchTitle => 'No matching rooms';

  @override
  String get roomDiscoverNoMatchBody =>
      'Try another keyword, or create your own';

  @override
  String weekGarlandLabel(int count, int remaining) {
    return 'This week\'s lights: $count lit, $remaining to the next stage';
  }

  @override
  String weekGarlandLabelAllLit(int count) {
    return 'This week\'s lights: all stages lit, $count in total';
  }

  @override
  String get weekGarlandLabelEmpty => 'This week\'s lights: none lit yet';

  @override
  String get weekSheetTitle => 'This week\'s lights';

  @override
  String get weekSheetEmpty =>
      'No lights yet this week. Finish a card to light the first one.';

  @override
  String weekSheetProgress(int count, int remaining) {
    return '$count lit · $remaining to the next stage';
  }

  @override
  String weekSheetAllLit(int count) {
    return 'All stages lit · $count this week';
  }

  @override
  String get weekSheetHow =>
      'Every card anyone in this room finishes lights one bulb in their body colour. It starts over every week.';

  @override
  String weekSegment(int index, int target) {
    return 'Stage $index · $target lights';
  }

  @override
  String weekSegmentReward(int amount) {
    return '+$amount sweat drops each';
  }

  @override
  String get weekPostcardTitle => 'Last week\'s postcard';

  @override
  String weekPostcardLine(int count, int segments) {
    return '$count lights together · reached stage $segments';
  }

  @override
  String get weekPostcardShare => 'Share';

  @override
  String weekPostcardShareText(String room, int count, String link) {
    return 'Last week we lit $count lights together in “$room” on CoFit. Come move with us: $link';
  }

  @override
  String get weekAlbumTitle => 'Stickers';

  @override
  String weekStickerLabel(String date) {
    return 'Sticker for the week of $date';
  }

  @override
  String weekStickerGoldLabel(String date) {
    return 'Gold sticker for the week of $date';
  }

  @override
  String weekGoldWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All stages lit in $count weeks so far',
      one: 'All stages lit in 1 week so far',
    );
    return '$_temp0';
  }

  @override
  String get sweatName => 'Sweat drops';

  @override
  String get sweatSheetHow =>
      'You earn sweat drops by finishing cards: the first few each day give the most, and a bit more when you do one together with a friend. Each stage of a room\'s weekly lights adds some for everyone who lit a bulb.';

  @override
  String get sweatSheetUse =>
      'Spend them on a little something for a friend in your room: tap their character.';

  @override
  String giftRowLabel(int price) {
    return 'Leave a little something · $price sweat drops';
  }

  @override
  String giftBalance(int count) {
    return 'You have $count';
  }

  @override
  String get giftNotEnough => 'Not enough sweat drops yet';

  @override
  String giftSent(String name, String gift) {
    return 'Left $gift for $name';
  }

  @override
  String get giftAlreadySent => 'You already left them something today';

  @override
  String get giftSendFailed => 'Couldn\'t send it. Try again later.';

  @override
  String get giftWater => 'A drink';

  @override
  String get giftTowel => 'A towel';

  @override
  String get giftFlower => 'A flower';

  @override
  String get giftSnack => 'A rice ball';

  @override
  String giftInboxLine(String name, String gift) {
    return '$name left you $gift';
  }

  @override
  String get inviteTitle => 'Room invite';

  @override
  String get inviteRoomNotFound =>
      'This room doesn\'t exist or has been disbanded';

  @override
  String get inviteLinkInvalid => 'This invite link is invalid or has expired';

  @override
  String get inviteResolveFailed =>
      'Couldn\'t open the invite. Check your connection and try again.';

  @override
  String get inviteJoinFailed => 'Couldn\'t join. Please try again.';

  @override
  String get inviteGotIt => 'Got it';

  @override
  String get inviteEnterRoom => 'Enter room';

  @override
  String get inviteJoinRoom => 'Join room';

  @override
  String get inviteNotNow => 'Not now';

  @override
  String get invitePasteTitle => 'Got an invite link?';

  @override
  String get invitePasteBody =>
      'If a friend sent you an invite, paste it here. The whole message works too.';

  @override
  String get invitePasteFieldLabel => 'Invite link';

  @override
  String get invitePasteFromClipboard => 'Paste';

  @override
  String get invitePasteOpen => 'Open invite';

  @override
  String get invitePasteSkip => 'Skip';

  @override
  String get invitePasteNotFound =>
      'No invite link found. Edit it and try again, or skip.';

  @override
  String get invitePasteClipboardEmpty => 'Nothing to paste';

  @override
  String get appUpdateRequiredTitle => 'Please update CoFit';

  @override
  String get appUpdateRequiredBody =>
      'This version of CoFit can no longer be used. Please update to the latest version in the App Store.';

  @override
  String get appUpdateAction => 'Update';

  @override
  String get appUpdateRecommendedTitle => 'A new version is available';

  @override
  String get appUpdateRecommendedBody =>
      'Update to the latest version of CoFit for fixes and improvements.';

  @override
  String get appUpdateLater => 'Later';

  @override
  String get appUpdateStoreOpenFailed =>
      'Couldn\'t open the App Store. Please update CoFit from the App Store app.';

  @override
  String get appNoticeDetails => 'Details';

  @override
  String get appNoticeOpenFailed => 'Couldn\'t open the page.';
}
