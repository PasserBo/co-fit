// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonSave => '保存';

  @override
  String get commonDelete => '削除';

  @override
  String get commonDone => '完了';

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => 'もう一度試す';

  @override
  String get commonEdit => '編集';

  @override
  String get commonClose => '閉じる';

  @override
  String commonDurationMinutes(int count) {
    return '$count分';
  }

  @override
  String get navRoom => 'ルーム';

  @override
  String get navLibrary => 'カード';

  @override
  String get navMe => 'マイページ';

  @override
  String get startupFailedTitle => 'CoFit を起動できませんでした';

  @override
  String get motionSquat => 'スクワット';

  @override
  String get motionLunge => 'ランジ';

  @override
  String get motionPushup => '腕立て伏せ';

  @override
  String get motionRunInPlace => 'その場ランニング';

  @override
  String get motionJumpingJack => 'ジャンピングジャック';

  @override
  String get motionHighKnees => 'もも上げ';

  @override
  String get motionPlank => 'プランク';

  @override
  String get motionCrunch => 'クランチ';

  @override
  String get motionLegRaise => 'レッグレイズ';

  @override
  String get motionSideStretch => '体側ストレッチ';

  @override
  String get motionCatCow => 'キャット&カウ';

  @override
  String get motionForwardFold => '立位前屈';

  @override
  String get motionSitToStand => 'イス立ち座り';

  @override
  String get motionDeskPushup => '机で腕立て伏せ';

  @override
  String get motionWallSit => '空気イス';

  @override
  String get motionCalfRaise => 'カーフレイズ';

  @override
  String get motionGluteBridge => 'ヒップリフト';

  @override
  String get motionBicepsCurl => 'ダンベルカール';

  @override
  String get motionShoulderPress => 'ショルダープレス';

  @override
  String get motionStepJack => 'ステップジャック';

  @override
  String get motionFastMarch => 'すばやく足踏み';

  @override
  String get motionWalk => 'ウォーキング';

  @override
  String get motionSkater => 'スケータージャンプ';

  @override
  String get motionBurpee => 'バーピー';

  @override
  String get motionMountainClimber => 'マウンテンクライマー';

  @override
  String get motionJumpRope => '縄跳び';

  @override
  String get motionStandingCrossCrunch => 'スタンディングクロスクランチ';

  @override
  String get motionSidePlank => 'サイドプランク';

  @override
  String get motionBicycleCrunch => 'バイシクルクランチ';

  @override
  String get motionRussianTwist => 'ロシアンツイスト';

  @override
  String get motionDeadBug => 'デッドバグ';

  @override
  String get motionBirdDog => 'バードドッグ';

  @override
  String get motionShoulderSqueeze => '肩甲骨寄せ';

  @override
  String get motionSeatedTwist => 'イスでツイスト';

  @override
  String get motionNeckStretch => '首・肩ストレッチ';

  @override
  String get motionBreathing => '深呼吸';

  @override
  String get motionDownwardDog => 'ダウンドッグ';

  @override
  String get motionChildPose => 'チャイルドポーズ';

  @override
  String get motionHipStretch => '股関節ストレッチ';

  @override
  String get intensityEasy => 'らくらく';

  @override
  String get intensityModerate => 'ふつう';

  @override
  String get intensityChallenging => 'チャレンジ';

  @override
  String get authBootstrapConnecting => '接続中…';

  @override
  String get authBootstrapLoadingRooms => 'ルームを読み込み中…';

  @override
  String get authBootstrapLoadingCards => 'カードを準備中…';

  @override
  String get authBootstrapRestoringSession => '運動を復元中…';

  @override
  String get authBootstrapReady => '準備完了';

  @override
  String get authBootstrapFailed => '接続に問題が発生しました。このまま進みます';

  @override
  String get authTagline => '友だちと同じバーチャルジムで';

  @override
  String get authSignInWithApple => 'Appleでサインイン';

  @override
  String get authSignInWithGoogle => 'Googleでログイン';

  @override
  String get authOrDivider => 'または';

  @override
  String get authUseEmail => 'メールアドレスでログイン';

  @override
  String get authEmailLabel => 'メールアドレス';

  @override
  String get authEmailRequired => 'メールアドレスを入力してください。';

  @override
  String get authEmailInvalid => '有効なメールアドレスを入力してください。';

  @override
  String get authPasswordLabel => 'パスワード';

  @override
  String get authPasswordRequired => 'パスワードを入力してください。';

  @override
  String authPasswordTooShort(int count) {
    return 'パスワードは$count文字以上で入力してください。';
  }

  @override
  String get authSignIn => 'ログイン';

  @override
  String get authRegister => '新規登録';

  @override
  String get authSwitchToSignIn => 'アカウントをお持ちの方はログイン';

  @override
  String get authSwitchToRegister => 'アカウントをお持ちでない方は新規登録';

  @override
  String get authForgotPassword => 'パスワードを忘れた場合';

  @override
  String get authAppleSignInFailed => 'Appleでログインできませんでした。もう一度お試しください。';

  @override
  String get authGoogleSignInFailed => 'Googleでログインできませんでした。もう一度お試しください。';

  @override
  String get authEmailAuthFailed => '認証に失敗しました。もう一度お試しください。';

  @override
  String get authUnknownError => 'エラーが発生しました。もう一度お試しください。';

  @override
  String get authResetNeedsEmail =>
      '先にメールアドレス欄に有効なメールアドレスを入力してから、「パスワードを忘れた場合」をタップしてください。';

  @override
  String authResetEmailSent(String email) {
    return 'パスワード再設定メールを$emailに送信しました。ご確認ください。';
  }

  @override
  String get authResetEmailFailed => '再設定メールを送信できませんでした。もう一度お試しください。';

  @override
  String get authLegalConsent =>
      'ログインすると、<terms>利用規約</terms>と<privacy>プライバシーポリシー</privacy>に同意したことになります。';

  @override
  String get authMeTitle => 'マイページ';

  @override
  String get authMeStatRooms => '参加ルーム';

  @override
  String get authMeStatDecks => 'デッキ';

  @override
  String get authMeStatCards => 'カード';

  @override
  String get authMeGroupWorkouts => '運動';

  @override
  String get authMeTotalDuration => '合計時間';

  @override
  String authMeTotalDurationValue(int minutes) {
    return '$minutes分';
  }

  @override
  String get authMeSessionCount => '完了した運動';

  @override
  String authMeSessionCountValue(int count) {
    return '$count回';
  }

  @override
  String get authMeGroupRooms => 'ルーム';

  @override
  String get authMeMyRooms => 'マイルーム';

  @override
  String authMeRoomCountValue(int count) {
    return '$count件';
  }

  @override
  String get authMeDiscoverRooms => '公開ルームを探す';

  @override
  String get authMeCreateRoom => 'ルームを作成';

  @override
  String get authMeGroupNotifications => '通知';

  @override
  String get authMePartnerStartPush => '友だちが運動を始めたら通知する';

  @override
  String get authMeSystemNotificationsOff => 'システムの通知がオフです';

  @override
  String get authMeOpenSettings => '設定を開く';

  @override
  String get authMeGroupAccount => 'アカウント';

  @override
  String get authNicknameLabel => 'ニックネーム';

  @override
  String get authMeEmailNotLinked => '未登録';

  @override
  String get authMeGroupAbout => 'このアプリについて';

  @override
  String get authPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get authTermsOfUse => '利用規約';

  @override
  String get authSignOut => 'ログアウト';

  @override
  String get authDeleteAccount => 'アカウントを削除';

  @override
  String get authMeEditBuddy => 'バディを編集';

  @override
  String get authAnonymousName => '匿名ユーザー';

  @override
  String get authEditNicknameTitle => 'ニックネームを編集';

  @override
  String get authNicknameSaveFailed => 'ニックネームを保存できませんでした。もう一度お試しください。';

  @override
  String authOpenLinkFailed(String url) {
    return '開けませんでした：$url';
  }

  @override
  String get authSettingSaveFailed => '設定を保存できませんでした。もう一度お試しください。';

  @override
  String get authEnableNotificationsHint => '「設定 → CoFit → 通知」で通知を許可してください。';

  @override
  String get authDeleteAccountConfirmTitle => 'アカウントを削除しますか？';

  @override
  String get authDeleteAccountConfirmMessage =>
      'プロフィールとニックネーム、すべてのデッキと自作カード、運動の記録が完全に削除され、すべてのルームから退出します（あなたが作成したルームは解散されます）。この操作は取り消せません。';

  @override
  String get authDeleteAccountReauthRequired =>
      '安全のため、一度ログアウトしてログインし直してから、アカウントを削除してください。';

  @override
  String get authDeleteAccountFailed => '削除できませんでした。通信環境を確認して、もう一度お試しください。';

  @override
  String get authErrorInvalidEmail => 'メールアドレスの形式が正しくありません。';

  @override
  String get authErrorWrongCredentials => 'メールアドレスまたはパスワードが違います。';

  @override
  String get authErrorEmailInUse => 'このメールアドレスのアカウントはすでにあります。ログインしてください。';

  @override
  String get authErrorWeakPassword => 'パスワードが弱すぎます。6文字以上にしてください。';

  @override
  String get authErrorUserDisabled => 'このアカウントは無効になっています。';

  @override
  String get authErrorTooManyRequests => '試行回数が多すぎます。しばらくしてからもう一度お試しください。';

  @override
  String get authErrorNetwork => '接続できませんでした。通信環境を確認して、もう一度お試しください。';

  @override
  String get profileOnboardingTitle => 'あなたのバディの準備ができました';

  @override
  String get profileOnboardingSubtitle => '名前を付けて、ルームで友だちに見つけてもらいましょう';

  @override
  String get profileOnboardingColorLabel => '色を選びましょう。あとで変えられます';

  @override
  String get profileNicknameLabel => 'ニックネーム';

  @override
  String get profileNicknameRequired => 'ニックネームを入力してください。';

  @override
  String profileNicknameTooLong(int count) {
    return 'ニックネームは$count文字以内で入力してください。';
  }

  @override
  String get profileEnterApp => 'CoFitを始める';

  @override
  String get profileSaveFailed => '保存できませんでした。もう一度お試しください。';

  @override
  String get tourTitle => 'デモルーム';

  @override
  String get tourSkip => 'スキップ';

  @override
  String get tourFocusTitle => '次のカードを選ぶ';

  @override
  String get tourHintSelf => '光っているバディがあなたです';

  @override
  String get tourHintPlay => '下の手札をタップして、真ん中のカードを上にスワイプすると運動が始まります';

  @override
  String get tourHintFriends => '友だちはバディとして同じルームに現れ、お互いの運動をリアルタイムで見られます';

  @override
  String tourShortenedNote(int seconds) {
    return 'デモでは$seconds秒に短縮しています。実際のルームではカードの時間どおりに計測します';
  }

  @override
  String get tourFinishTitle => 'これがCoFitでの1回の運動です';

  @override
  String get tourFinishBody => 'ログインしてルームを作り、友だちを招待して、同じルームで一緒に運動しましょう。';

  @override
  String get tourFinishCta => 'ログインして友だちを招待';

  @override
  String tourSampleNickname(String label) {
    return 'サンプル$label';
  }

  @override
  String get tourSelfName => 'あなた';

  @override
  String get tourSelfIdleChip => '待機中';

  @override
  String get actionTypeStrength => '筋力';

  @override
  String get actionTypeCardio => '有酸素';

  @override
  String get actionTypeCore => '体幹';

  @override
  String get actionTypeFlexibility => '柔軟';

  @override
  String get actionLibrarySectionStrength => '筋力トレーニング';

  @override
  String get actionLibrarySectionCardio => '有酸素運動';

  @override
  String get actionCardSourceOfficial => '公式';

  @override
  String get actionCardSourceCustom => '自作';

  @override
  String get actionCardSourceFriend => '友だち';

  @override
  String get actionCardUnnamed => '名前なし';

  @override
  String actionDurationSeconds(int seconds) {
    return '$seconds秒';
  }

  @override
  String get actionAmountKindReps => '回数';

  @override
  String get actionAmountKindWeight => '重量';

  @override
  String get actionAmountKindDistance => '距離';

  @override
  String actionAmountReps(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value回',
    );
    return '$_temp0';
  }

  @override
  String actionAmountWeight(String value) {
    return '${value}kg';
  }

  @override
  String actionAmountDistance(String value) {
    return '${value}m';
  }

  @override
  String get actionCardFormAmountInputReps => '回数';

  @override
  String get actionCardFormAmountInputWeight => '重量（kg）';

  @override
  String get actionCardFormAmountInputDistance => '距離（m）';

  @override
  String actionCardFormAmountInputOther(String kind, String unit) {
    return '$kind($unit)';
  }

  @override
  String actionCardFormAmountChipSelected(String kind, String amount) {
    return '$kind $amount';
  }

  @override
  String get actionCardFormAmountConfirm => '決定';

  @override
  String get actionCardFormAmountInvalid => '0より大きい数字を入力してください';

  @override
  String actionCardAddedToDeck(String deck) {
    return '「$deck」に追加しました';
  }

  @override
  String actionCardDeleteTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get actionCardDeleteMessageNoDecks =>
      'このカードはどのデッキにも入っていません。この操作は取り消せません。';

  @override
  String actionCardDeleteMessageInDecks(int count, String decks) {
    return 'このカードは$count個のデッキ（$decks）からも外されます。この操作は取り消せません。';
  }

  @override
  String get actionNameListSeparator => '、';

  @override
  String actionCardDeleted(String name) {
    return '「$name」を削除しました';
  }

  @override
  String get actionCardDeleteFailed => '削除できませんでした。もう一度お試しください。';

  @override
  String actionCardMotionTypeDefault(String type) {
    return '$typeの基本動作';
  }

  @override
  String get actionCardEdit => 'カードを編集';

  @override
  String get actionCardDelete => 'このカードを削除';

  @override
  String actionDeckCardCount(int count) {
    return '$count枚';
  }

  @override
  String get actionCardCreate => 'カードを作成';

  @override
  String get actionCardCreated => 'カードを作成しました';

  @override
  String get actionLibraryTabCards => 'カード';

  @override
  String get actionLibraryTabDecks => 'デッキ';

  @override
  String get actionLibraryCreateCardHint => '自分の運動に合わせて作成 · 友だちとシェアも';

  @override
  String get actionLibrarySeeAll => 'すべて ›';

  @override
  String get actionDeckNew => '新しいデッキ';

  @override
  String get actionDeckCreateFailed => '作成できませんでした。もう一度お試しください。';

  @override
  String actionDeckSetActiveDone(String deck) {
    return '「$deck」を手札にしました';
  }

  @override
  String get actionDeckRenameTitle => 'デッキ名を変更';

  @override
  String get actionDeckRenameFailed => '名前を変更できませんでした。もう一度お試しください。';

  @override
  String actionDeckDeleteTitle(String deck) {
    return 'デッキ「$deck」を削除しますか？';
  }

  @override
  String get actionDeckDeleteMessage => 'この操作は取り消せません。';

  @override
  String actionDeckDeleteMessageActiveNext(String next) {
    return 'このデッキは使用中です。削除すると「$next」に切り替わります。この操作は取り消せません。';
  }

  @override
  String actionDeckDeleted(String deck) {
    return '「$deck」を削除しました';
  }

  @override
  String actionDeckDeletedSwitched(String deck, String next) {
    return '「$deck」を削除しました · 「$next」に切り替えました';
  }

  @override
  String get actionDeckDeleteFailed => '削除できませんでした。もう一度お試しください。';

  @override
  String actionCardFormMotionTypeDefault(String type) {
    return 'タイプの基本動作（$type）';
  }

  @override
  String get actionCardFormSaveFailed => '保存できませんでした。もう一度お試しください。';

  @override
  String get actionCardFormName => '名前';

  @override
  String get actionCardFormNameHint => '例：ケトルベルスイング';

  @override
  String get actionCardFormType => 'タイプ';

  @override
  String get actionCardFormMotion => '動作';

  @override
  String get actionCardFormDuration => '時間';

  @override
  String actionCardFormPresetSeconds(int seconds) {
    return '$seconds秒';
  }

  @override
  String actionCardFormPresetMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String get actionCardFormDurationCustom => 'カスタム';

  @override
  String get actionCardFormDurationCustomLabel => 'カスタム時間（秒）';

  @override
  String get actionCardFormIntensity => '強度（任意）';

  @override
  String get actionCardFormAmounts => 'どのくらい（任意・複数選択可）';

  @override
  String get actionCardFormSaveChanges => '変更を保存';

  @override
  String get actionDeckSaveFailed => '保存できませんでした。もう一度お試しください。';

  @override
  String get actionDeckActiveBadge => '使用中';

  @override
  String get actionDeckCardDeleted => '削除されたカード';

  @override
  String get actionDeckRowEmpty => '空のデッキ · 最初のカードを追加 ›';

  @override
  String get actionDeckMenuSetActive => '手札にする';

  @override
  String get actionDeckMenuRename => '名前を変更';

  @override
  String get actionDeckMenuDelete => 'デッキを削除';

  @override
  String get actionDeckNameLabel => 'デッキ名';

  @override
  String actionDeckNameInvalid(int max) {
    return '1〜$max文字で入力してください';
  }

  @override
  String get actionDeckSwitcherSeeAll => 'すべてのデッキを見る →';

  @override
  String get actionMotionPickerTitle => '動作を選ぶ';

  @override
  String get actionMotionPickerHint =>
      'ルームでバディがこの動作をします。選ばない場合はタイプごとの基本動作になります。';

  @override
  String get actionMotionPickerDefaultSection => 'デフォルト';

  @override
  String get actionMotionPickerTypeDefault => 'タイプの基本動作';

  @override
  String get actionFanEmpty => 'このデッキにはまだカードがありません';

  @override
  String actionFanSwipeHint(String card) {
    return '↑ 上にスワイプして出す · $card';
  }

  @override
  String get actionHistoryTitle => '運動の記録';

  @override
  String get actionHistoryCoachEntry => 'AIコーチ';

  @override
  String get actionHistoryLoadFailed => '運動の記録を読み込めませんでした';

  @override
  String get actionHistoryEmptyTitle => 'まだ運動の記録がありません';

  @override
  String get actionHistoryEmptyBody => 'ルームに戻って、最初のエクササイズカードを出してみましょう';

  @override
  String get actionHistoryGoToRoom => 'ルームへ';

  @override
  String get actionHistoryToday => '今日';

  @override
  String get actionHistoryYesterday => '昨日';

  @override
  String get actionHistoryLimitNote => '直近100件のみ表示しています';

  @override
  String get actionHistoryThisWeek => '今週';

  @override
  String actionHistoryWeekWorkouts(int count) {
    return '$count回';
  }

  @override
  String get actionTagQuiet => '静か';

  @override
  String get actionTagDesk => 'デスクで';

  @override
  String get actionTagNoSweat => '汗をかかない';

  @override
  String get actionTagBed => 'ベッド・ソファ';

  @override
  String get actionTagWalk => '歩く';

  @override
  String get actionLibraryFilterEmpty => 'すべてに当てはまるカードはありません';

  @override
  String get actionLibraryFilterClear => '絞り込みを解除';

  @override
  String get actionDeckSeedFallback => 'マイデッキ';

  @override
  String get actionCardsLoadFailed => 'カードを読み込めませんでした。通信環境を確認して、もう一度お試しください。';

  @override
  String get actionDecksLoadFailed => 'デッキを読み込めませんでした。通信環境を確認して、もう一度お試しください。';

  @override
  String get actionDeckSectionMine => 'マイデッキ';

  @override
  String get actionDeckSectionOfficial => '公式デッキ';

  @override
  String get actionDeckMineEmptyHint => '公式デッキを選んで自分用にするか、白紙から作れます。';

  @override
  String actionDeckTraitMinutes(int minutes) {
    return '約$minutes分';
  }

  @override
  String get actionDeckTraitSeparator => ' · ';

  @override
  String actionDeckCopyNumbered(String name, int number) {
    return '$name $number';
  }

  @override
  String actionDeckDefaultNumbered(int number) {
    return 'マイデッキ $number';
  }

  @override
  String get actionLibrarySourceAll => 'すべて';

  @override
  String get actionLibrarySourceOfficial => '公式';

  @override
  String get actionLibrarySourceMine => '自分で作った';

  @override
  String get actionDeckUse => 'このデッキを使う';

  @override
  String get actionDeckSetAsHand => '手札にする';

  @override
  String get actionDeckBuild => 'デッキを組む';

  @override
  String actionDeckBasedOnOfficial(String deck) {
    return '公式デッキ「$deck」がもと';
  }

  @override
  String get actionDeckCopiesOfThis => 'このデッキをもとにしたマイデッキ';

  @override
  String get actionDeckDetailEmpty => 'このデッキにはまだカードがありません';

  @override
  String actionDeckDeleteMessageActiveOfficial(String next) {
    return 'このデッキは使用中です。削除すると公式デッキ「$next」に切り替わります。この操作は取り消せません。';
  }

  @override
  String get actionDeckCopyAndEdit => 'コピーして編集';

  @override
  String get actionDeckCopyFailed => 'デッキをコピーできませんでした。もう一度お試しください。';

  @override
  String get actionDeckStartTitle => 'どこから始めますか?';

  @override
  String get actionDeckStartOfficial => '公式デッキから';

  @override
  String get actionDeckStartOfficialHint => '1つ選んで、好きに変えられます';

  @override
  String get actionDeckStartBlank => '白紙から';

  @override
  String get actionDeckStartBlankHint => 'カードなしで始めます';

  @override
  String get actionDeckStartCopyHand => '今の手札をコピー';

  @override
  String get actionDeckStartPickOfficial => '公式デッキを選ぶ';

  @override
  String get actionCardInMyDecksTitle => 'マイデッキに入れる';

  @override
  String get actionCardNewDeckWithCard => 'このカードで新しいデッキ';

  @override
  String get actionCardInOfficialDecks => '収録されている公式デッキ';

  @override
  String get actionCardRemoveFromHand => 'このデッキから外す';

  @override
  String actionCardRemovedFromDeck(String deck) {
    return '「$deck」から外しました';
  }

  @override
  String get actionDeckBuilderEmpty => '下のカードをタップして追加';

  @override
  String get actionDeckBuilderSlotsHint => 'ドラッグで並べ替え · タップで外す';

  @override
  String get actionDeckBuilderLibraryHint => 'タップで追加・外す · 長押しで詳細';

  @override
  String actionDeckBuilderAdded(String card) {
    return '「$card」を追加しました';
  }

  @override
  String actionDeckBuilderRemoved(String card) {
    return '「$card」を外しました';
  }

  @override
  String get actionDeckBuilderMoved => '並び順を変えました';

  @override
  String get actionDeckBuilderUndo => '元に戻す';

  @override
  String get actionDeckTypeMix => 'カードの種類';

  @override
  String get roomDeckInUseLabel => '使用中';

  @override
  String get roomDeckRecentLabel => '最近使ったデッキ';

  @override
  String get roomDeckEdit => '編集';

  @override
  String get roomDeckDetail => '詳細';

  @override
  String get homeSheetHandleLabel => '今日のパネルのハンドル';

  @override
  String get homeSheetRecommendationTitle => '今日のおすすめ';

  @override
  String homeSheetRecommendationMeta(String type, int minutes) {
    return '$type · $minutes分';
  }

  @override
  String get dailyGoalProgressTitle => '今日の進み具合';

  @override
  String dailyGoalValueCards(int current, int target) {
    return '$current / $target 枚';
  }

  @override
  String dailyGoalValueMinutes(int current, int target) {
    return '$current / $target 分';
  }

  @override
  String dailyGoalRemainingCards(int count) {
    return 'あと$count枚';
  }

  @override
  String dailyGoalRemainingMinutes(int count) {
    return 'あと$count分';
  }

  @override
  String get dailyGoalReached => '今日の目標を達成しました';

  @override
  String get dailyGoalStartFromRecommendation => '今日のおすすめから始める';

  @override
  String get dailyGoalEditTargetTooltip => '今日の目標を変更';

  @override
  String get dailyGoalTargetTitle => '今日の目標';

  @override
  String get dailyGoalTargetHint => '毎日同じ目標で続きます。いつでも変更できます。';

  @override
  String dailyGoalChoiceCards(int count) {
    return '$count枚';
  }

  @override
  String dailyGoalChoiceMinutes(int count) {
    return '$count分';
  }

  @override
  String get memoFeelEasy => 'らく';

  @override
  String get memoFeelOk => 'ちょうどいい';

  @override
  String get memoFeelHard => 'きつい';

  @override
  String get memoJustNowLabel => 'さっき';

  @override
  String get memoNotePlaceholder => 'ひとことメモ…';

  @override
  String get memoNoteTitle => 'ひとことメモ';

  @override
  String get memoNoteLabel => '今回はどうでしたか？';

  @override
  String get memoNoteTooLong => '長すぎます';

  @override
  String get memoSaveFailed => '保存できませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get memoDeleteAction => 'メモを削除';

  @override
  String get memoDeleteTitle => 'このメモを削除しますか？';

  @override
  String get memoDeleteMessage => '運動の記録は残ります。記録した感想とメモだけが削除されます。';

  @override
  String get memoDeleteFailed => '削除できませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get streakLabel => '連続記録';

  @override
  String streakCountWeeks(int count) {
    return '$count週連続';
  }

  @override
  String get streakStart => '連続記録を始めよう';

  @override
  String get streakRestart => 'もう一度始めよう';

  @override
  String get streakWeekQualified => '今週は達成';

  @override
  String streakWeekDaysToGo(int count) {
    return '今週あと$count日で達成';
  }

  @override
  String streakLongestWeeks(int count) {
    return '最長 $count週連続';
  }

  @override
  String streakWeekProgressSemantics(int days, int target) {
    return '今週 $target日中 $days日';
  }

  @override
  String get calendarPreviousMonth => '前の月';

  @override
  String get calendarNextMonth => '次の月';

  @override
  String calendarDayCards(String date, int count) {
    return '$date、$count枚';
  }

  @override
  String cheerSheetDoing(String card) {
    return '「$card」をやっています';
  }

  @override
  String get cheerRowLabel => '応援する';

  @override
  String get cheerAlreadySent => 'このカードは応援済みです';

  @override
  String get cheerSendFailed => '送信できませんでした。もう一度お試しください';

  @override
  String get cheerEmojiClap => '拍手';

  @override
  String get cheerEmojiFire => '炎';

  @override
  String get cheerEmojiMuscle => '力こぶ';

  @override
  String get cheerEmojiHeart => 'ハート';

  @override
  String get cheerEmojiStar => '星';

  @override
  String followAction(String card) {
    return '一緒に「$card」をやる';
  }

  @override
  String followStarted(String name) {
    return '$nameと一緒にスタート';
  }

  @override
  String get followStartFailed => '開始できませんでした。もう一度お試しください';

  @override
  String followNotice(String name) {
    return '$nameが一緒にやっています';
  }

  @override
  String get inboxTitle => 'いない間に';

  @override
  String inboxCheer(String name, String emoji) {
    return '$nameが応援してくれました $emoji';
  }

  @override
  String inboxFollowCard(String name, String card) {
    return '$nameが一緒に「$card」をやりました';
  }

  @override
  String inboxFollow(String name) {
    return '$nameが一緒にカードをやりました';
  }

  @override
  String inboxMore(int count) {
    return 'ほか$count件';
  }

  @override
  String get inboxDismiss => 'OK';

  @override
  String get inboxSomeone => 'だれか';

  @override
  String get growthStageName1 => '新まめ';

  @override
  String get growthStageName2 => 'ウォームアップ';

  @override
  String get growthStageName3 => '慣れてきた';

  @override
  String get growthStageName4 => '常連';

  @override
  String get growthStageName5 => '元気いっぱい';

  @override
  String growthStageLabel(int stage, String name) {
    return 'ステージ$stage · $name';
  }

  @override
  String growthStageNumber(int stage) {
    return 'ステージ$stage';
  }

  @override
  String growthToNextStage(int count) {
    return '次のステージまであと$count';
  }

  @override
  String growthToNextStar(int count) {
    return '次の星まであと$count';
  }

  @override
  String growthStars(int count) {
    return '星$count個';
  }

  @override
  String growthLevelUp(String label) {
    return '成長しました:$label';
  }

  @override
  String get factionStrength => '筋力派';

  @override
  String get factionCardio => '有酸素派';

  @override
  String get factionCore => '体幹派';

  @override
  String get factionFlexibility => '柔軟派';

  @override
  String get factionBalanced => 'バランス派';

  @override
  String get bodyColorTitle => 'からだの色';

  @override
  String get bodyColorHint => 'ルームで友だちに見える色です';

  @override
  String get bodyColorSaveFailed => '保存できませんでした。あとでもう一度お試しください';

  @override
  String get bodyColorWhite => 'ホワイト';

  @override
  String get bodyColorCoral => 'コーラル';

  @override
  String get bodyColorSun => 'サニーイエロー';

  @override
  String get bodyColorSky => 'スカイブルー';

  @override
  String get bodyColorMint => 'ミント';

  @override
  String get bodyColorLilac => 'ライラック';

  @override
  String get characterAppearance => '見た目';

  @override
  String get characterAppearanceUnset => '色を選ぶ';

  @override
  String get characterHabit => 'いつもの動き';

  @override
  String get characterCollection => '図鑑';

  @override
  String characterCollectionValue(int done, int total) {
    return '$done / $total';
  }

  @override
  String get characterHistory => '運動記録';

  @override
  String get characterSettings => '設定';

  @override
  String get masteryTierNew => 'はじめて';

  @override
  String get masteryTierHandy => '慣れた';

  @override
  String get masteryTierSkilled => '得意';

  @override
  String get masteryTierSignature => '十八番';

  @override
  String get masteryTierShiny => 'キラ';

  @override
  String get masterySectionTitle => 'このカードとわたし';

  @override
  String get masteryNeverDone => 'まだやっていません';

  @override
  String masteryDoneCount(int count) {
    return '$count回やりました';
  }

  @override
  String masteryToNext(int count, String tier) {
    return 'あと$count回で「$tier」';
  }

  @override
  String masteryFirstDone(String date) {
    return 'はじめて:$date';
  }

  @override
  String masteryTogether(int count) {
    return '一緒に$count回';
  }

  @override
  String get pushOfferTitle => '友だちが運動を始めたらお知らせしますか？';

  @override
  String pushOfferBodyNewRoomNamed(String room) {
    return '通知をオンにすると、友だちが「$room」に参加して運動を始めたときにすぐわかります。通知が多すぎることはなく、「マイページ」からいつでもオフにできます。';
  }

  @override
  String get pushOfferBodyNewRoom =>
      '通知をオンにすると、友だちがルームに参加して運動を始めたときにすぐわかります。通知が多すぎることはなく、「マイページ」からいつでもオフにできます。';

  @override
  String pushOfferBodyJoinedNamed(String room) {
    return '通知をオンにすると、「$room」でだれかが運動を始めたときにすぐわかります。いっしょに体を動かしましょう。通知が多すぎることはなく、「マイページ」からいつでもオフにできます。';
  }

  @override
  String get pushOfferBodyJoined =>
      '通知をオンにすると、ルームでだれかが運動を始めたときにすぐわかります。いっしょに体を動かしましょう。通知が多すぎることはなく、「マイページ」からいつでもオフにできます。';

  @override
  String get pushOfferConfirm => '通知をオンにする';

  @override
  String get pushOfferLater => 'あとで';

  @override
  String get blockActionBlock => 'ブロック';

  @override
  String get blockActionBlockSubtitle => '相手が表示されなくなり、通知も届かなくなります';

  @override
  String get blockActionReport => '通報';

  @override
  String get blockActionReportSubtitle => '何があったかを運営に知らせます';

  @override
  String get blockActionRemove => 'ルームから外す';

  @override
  String get blockActionRemoveSubtitle => '相手はこのルームから外れます';

  @override
  String blockConfirmTitle(String name) {
    return '「$name」さんをブロックしますか?';
  }

  @override
  String get blockConfirmEffects =>
      '相手のバディ、ニックネーム、運動の状況が表示されなくなり、相手についての通知も届かなくなります。相手には知らされません。';

  @override
  String get blockConfirmStillVisible =>
      '同じルームでは、相手からあなたが見えることがあります。見られたくない場合は、ルームを退出できます。';

  @override
  String get blockConfirmOwnerHint => 'ここは相手のルームです。退出することもできます。';

  @override
  String get blockConfirmAlsoReport => 'あわせて通報する';

  @override
  String get blockConfirmReportNoteHint => '何がありましたか?(任意)';

  @override
  String get blockConfirmAlsoRemove => 'このルームからも外す';

  @override
  String blockDone(String name) {
    return '「$name」さんをブロックしました';
  }

  @override
  String get blockFailed => 'ブロックできませんでした。もう一度お試しください。';

  @override
  String get blockRemovalFailed =>
      'ブロックしましたが、ルームから外せませんでした。メンバー一覧からもう一度お試しください。';

  @override
  String get blockReportFailed =>
      'ブロックしましたが、通報を送信できませんでした。ルームのメニューからもう一度通報できます。';

  @override
  String blockMembersHiddenRow(int count) {
    return 'ブロック中のユーザー $count人';
  }

  @override
  String get blockListTitle => 'ブロックしたユーザー';

  @override
  String get blockListEmpty => 'まだ誰もいません。ルームのメンバー一覧からブロックできます。';

  @override
  String get blockListUnblock => 'ブロック解除';

  @override
  String get blockListDeletedUser => '退会したユーザー';

  @override
  String get blockListUnblockFailed => '解除できませんでした。もう一度お試しください。';

  @override
  String get blockReportAlsoBlock => 'この人をブロックする';

  @override
  String get blockReportReceived => '通報を受け付けました。ありがとうございます。';

  @override
  String get roomConnecting => 'ルームに接続しています…';

  @override
  String get roomConnectionOffline => 'オフラインです。回復すると自動で再接続します。';

  @override
  String get roomConnectionUnavailable => 'リアルタイム機能が使えないため、ほかの人の状態が見えません';

  @override
  String get roomSelfName => 'あなた';

  @override
  String roomActivityChip(String name, int minutes) {
    return '$name $minutes分';
  }

  @override
  String get roomStateActive => '運動中';

  @override
  String get roomStatePaused => '一時停止中';

  @override
  String get roomStateIdle => '待機中';

  @override
  String get roomMemberOffline => 'オフライン';

  @override
  String get roomMemberOnline => 'オンライン';

  @override
  String get roomHudTitle => 'いまの動き';

  @override
  String roomTopBarCounts(int memberCount, int activeCount) {
    return 'メンバー $memberCount人 · 運動中 $activeCount人';
  }

  @override
  String get roomTopBarIndexLabel => 'ルーム ';

  @override
  String get roomOwnerBadge => 'オーナー';

  @override
  String get roomActionEditInfo => 'ルーム情報を編集';

  @override
  String get roomActionEditInfoSubtitle => '名前・説明・公開設定';

  @override
  String get roomActionInvite => '友だちを招待';

  @override
  String get roomActionInviteSubtitle => 'ルームのリンクを共有';

  @override
  String get roomActionManageMembers => 'メンバー管理';

  @override
  String get roomActionManageMembersSubtitle => 'メンバーを見る・外す';

  @override
  String get roomActionDissolve => 'ルームを解散';

  @override
  String get roomActionDissolveSubtitle => 'オーナーは退出できず、解散のみ・取り消せません';

  @override
  String get roomActionMembers => 'メンバー';

  @override
  String get roomActionMembersSubtitle => 'メンバー・オンライン状況';

  @override
  String get roomActionLeave => 'ルームを退出';

  @override
  String get roomActionLeaveSubtitle => '戻るには、もう一度招待を受けるかルームIDが必要です';

  @override
  String get roomActionMute => '通知をミュート';

  @override
  String get roomActionMuteSubtitle => 'ここで仲間が運動を始めても通知しない';

  @override
  String get roomActionUnmute => 'ミュートを解除';

  @override
  String get roomActionUnmuteSubtitle => '仲間が運動を始めたときの通知を再開';

  @override
  String get roomActionReport => '通報';

  @override
  String get roomActionReportSubtitle => 'ルームの内容やメンバーを通報';

  @override
  String roomMemberCount(int count) {
    return 'メンバー $count人';
  }

  @override
  String get roomTileJoined => '参加中';

  @override
  String get roomTileView => '見る';

  @override
  String roomShareText(String roomName, String link) {
    return 'CoFitで一緒に運動しよう！ルーム「$roomName」に参加してね：$link';
  }

  @override
  String roomCreatedReady(String roomName) {
    return '「$roomName」の準備ができました';
  }

  @override
  String get roomCreatedHint => 'リンクを友だちに送れば、タップひとつで参加できます';

  @override
  String get roomLinkCopy => 'コピー';

  @override
  String get roomLinkCopied => 'コピーしました';

  @override
  String get roomCreatedShare => '友だちに送る';

  @override
  String get roomCreatedLater => 'まずルームを見てみる';

  @override
  String roomDissolveTitle(String roomName) {
    return '「$roomName」を解散しますか？';
  }

  @override
  String get roomDissolveBodyLead => 'ルームは削除され、メンバー全員が入れなくなります。この操作は';

  @override
  String get roomDissolveBodyEmphasis => '取り消せません';

  @override
  String get roomDissolveBodyTail => '。確認のためルーム名を入力してください：';

  @override
  String get roomDissolveConfirm => '解散';

  @override
  String roomPlayed(String cardName) {
    return '「$cardName」を出しました。スタート！';
  }

  @override
  String get roomPlayFailed => 'カードを出せませんでした。もう一度お試しください。';

  @override
  String roomPushMuted(String roomName) {
    return '「$roomName」の通知をミュートしました';
  }

  @override
  String roomPushUnmuted(String roomName) {
    return '「$roomName」の通知を再開しました';
  }

  @override
  String get roomSettingSaveFailed => '設定を保存できませんでした。もう一度お試しください。';

  @override
  String roomDissolved(String roomName) {
    return '「$roomName」を解散しました';
  }

  @override
  String get roomDissolveFailed => '解散できませんでした。もう一度お試しください。';

  @override
  String roomLeaveTitle(String roomName) {
    return '「$roomName」から退出しますか？';
  }

  @override
  String get roomLeaveMessage => '戻るには、もう一度招待を受けるかルームIDを入力する必要があります。';

  @override
  String roomLeft(String roomName) {
    return '「$roomName」から退出しました';
  }

  @override
  String get roomLeaveFailed => '退出できませんでした。もう一度お試しください。';

  @override
  String roomGoneDissolvedNamed(String roomName) {
    return '「$roomName」は解散されました';
  }

  @override
  String get roomGoneDissolved => 'このルームは解散されました';

  @override
  String roomGoneRemovedNamed(String roomName) {
    return '「$roomName」から外されました';
  }

  @override
  String get roomGoneRemoved => 'このルームから外されました';

  @override
  String get roomFanFocusTitle => '次のカードを選ぶ';

  @override
  String get roomNoDeck => 'デッキ未選択';

  @override
  String get roomDeckSheetTitle => 'デッキを選ぶ';

  @override
  String get roomEmptyTitle => 'バディの準備ができました';

  @override
  String get roomEmptyBody => 'ルームを作ってリンクを友だちに送るか、公開ルームに参加して、一緒に最初のカードを出しましょう';

  @override
  String get roomCreateAction => 'ルームを作成';

  @override
  String get roomDiscoverAction => '公開ルームを探す';

  @override
  String get roomHaveInvite => '招待リンクやルームIDをお持ちですか？';

  @override
  String roomRemoveMemberTitle(String name) {
    return '「$name」さんをルームから外しますか？';
  }

  @override
  String get roomRemoveMemberMessage => 'このルームから外れます。招待リンクやルームIDがあれば、また参加できます。';

  @override
  String get roomRemoveMemberConfirm => '外す';

  @override
  String roomRemoveMemberFailed(String name) {
    return '「$name」さんを外せませんでした。もう一度お試しください。';
  }

  @override
  String get roomMembersTitle => 'メンバー';

  @override
  String roomMembersSummary(int count, int online) {
    return 'メンバー $count人 · オンライン $online人';
  }

  @override
  String roomMemberSelf(String name) {
    return '$name（自分）';
  }

  @override
  String get roomJoinFailedNetwork => '参加できませんでした。通信環境を確認して、もう一度お試しください。';

  @override
  String get roomPublicBadge => '公開ルーム';

  @override
  String get roomJoinAndEnter => '参加して入る';

  @override
  String get roomPreviewDismiss => 'やめておく';

  @override
  String get roomReportTitle => '通報';

  @override
  String roomReportFrom(String roomName) {
    return '「$roomName」より · できるだけ早く対応します。通報したことは相手に知らされません';
  }

  @override
  String get roomReportTarget => '通報の対象';

  @override
  String get roomReportTargetRoom => 'ルームの内容';

  @override
  String get roomReportReasonLabel => '理由';

  @override
  String get roomReportReasonHint => '何がありましたか？';

  @override
  String get roomReportReasonRequired => '通報の理由を入力してください';

  @override
  String get roomReportSubmit => '通報する';

  @override
  String get roomReportFailed => '通報を送信できませんでした。もう一度お試しください。';

  @override
  String get roomEditSaved => '保存しました';

  @override
  String get roomEditSaveFailed => '保存できませんでした。もう一度お試しください。';

  @override
  String get roomNameLabel => 'ルーム名（必須）';

  @override
  String get roomEditDescriptionLabel => '説明（任意）';

  @override
  String get roomVisibilityPublic => '公開';

  @override
  String get roomVisibilityUnlisted => '招待のみ';

  @override
  String get roomCreateIntro =>
      'ルームは友だちと一緒に運動する場所です。作成するとあなたがオーナーになり、これらの情報はいつでも変更できます。';

  @override
  String get roomCreateNameHint => '例：朝ストレッチ部';

  @override
  String get roomCreateDescriptionLabel => '紹介（任意）';

  @override
  String get roomCreateDescriptionHint => '何を、いつ一緒にやるか';

  @override
  String get roomCreateVisibilityTitle => 'このルームを見つけられる人';

  @override
  String get roomCreatePublicSubtitle => '「ルームを探す」に表示され、誰でも検索してすぐ参加できます';

  @override
  String get roomCreateUnlistedSubtitle => '一覧には表示されず、招待リンクかルームIDを持つ人だけが参加できます';

  @override
  String get roomCreateFailed => 'ルームを作成できませんでした。もう一度お試しください。';

  @override
  String get roomCreateSubmit => '作成して入る';

  @override
  String get roomJoinedToast => 'ルームに参加しました';

  @override
  String roomJoinedNamed(String roomName) {
    return '「$roomName」に参加しました';
  }

  @override
  String get roomMyRoomsTitle => 'マイルーム';

  @override
  String get roomNewShort => '作成';

  @override
  String get roomHaveIdLead => '招待リンクやルームIDをお持ちですか？ ';

  @override
  String get roomHaveIdAction => '貼り付けか入力で参加';

  @override
  String get roomTileDissolved => 'ルームは解散されました';

  @override
  String roomTileRemoved(String roomName) {
    return '「$roomName」から外されました';
  }

  @override
  String get roomTileTapToRemove => 'タップで削除';

  @override
  String roomTileActive(int active, int online) {
    return '運動中 $active人 · オンライン $online人';
  }

  @override
  String get roomTileNobodyOnline => 'オンラインの人はいません';

  @override
  String roomTileNobodyActive(int online) {
    return '運動中の人なし · オンライン $online人';
  }

  @override
  String get roomTileCurrent => '表示中';

  @override
  String get roomTileEnter => '入る';

  @override
  String get roomMyRoomsEmptyTitle => 'まだどのルームにも参加していません';

  @override
  String get roomMyRoomsEmptyBody =>
      'ルームを作るか、公開ルームを見てみるか、友だちから届いた招待リンクを開いてください';

  @override
  String get roomManualJoinButton => '招待リンクかルームIDで参加';

  @override
  String get roomManualJoinTitle => '招待リンクを貼り付けるか、ルームIDを入力';

  @override
  String get roomIdLabel => '招待リンクまたはルームID';

  @override
  String get roomIdRequired => '招待リンクまたはルームIDを入力してください';

  @override
  String get roomJoin => '参加';

  @override
  String get roomJoinFailed => '参加できませんでした。ルームIDを確認して、もう一度お試しください。';

  @override
  String get roomDiscoverTitle => 'ルームを探す';

  @override
  String get roomDiscoverSearchHint => 'ルーム名や紹介で検索';

  @override
  String get roomDiscoverClear => 'クリア';

  @override
  String get roomDiscoverLoadFailed => '読み込めませんでした';

  @override
  String get roomDiscoverLoadFailedBody => '通信環境を確認して、もう一度お試しください';

  @override
  String get roomDiscoverEmptyTitle => '公開ルームはまだありません';

  @override
  String get roomDiscoverEmptyBody => '公開ルームを作って、みんなで一緒に運動しましょう';

  @override
  String get roomDiscoverNoMatchTitle => '一致するルームが見つかりません';

  @override
  String get roomDiscoverNoMatchBody => '別のキーワードを試すか、自分で作ってみましょう';

  @override
  String weekGarlandLabel(int count, int remaining) {
    return '今週のライト:$count個点灯、次の段まであと$remaining個';
  }

  @override
  String weekGarlandLabelAllLit(int count) {
    return '今週のライト:すべての段が点灯、合計$count個';
  }

  @override
  String get weekGarlandLabelEmpty => '今週のライト:まだ点灯していません';

  @override
  String get weekSheetTitle => '今週のライト';

  @override
  String get weekSheetEmpty => '今週はまだ点灯していません。カードを1枚やって、最初の1個を点けましょう。';

  @override
  String weekSheetProgress(int count, int remaining) {
    return '$count個点灯 · 次の段まであと$remaining個';
  }

  @override
  String weekSheetAllLit(int count) {
    return 'すべての段が点灯 · 今週は$count個';
  }

  @override
  String get weekSheetHow =>
      'このルームの誰かがカードを1枚終えるたびに、その人のボディカラーで1個点灯します。毎週リセットされます。';

  @override
  String weekSegment(int index, int target) {
    return '第$index段 · $target個';
  }

  @override
  String weekSegmentReward(int amount) {
    return 'それぞれ +$amount 汗のしずく';
  }

  @override
  String get weekPostcardTitle => '先週のポストカード';

  @override
  String weekPostcardLine(int count, int segments) {
    return 'みんなで$count個点灯 · 第$segments段まで';
  }

  @override
  String get weekPostcardShare => 'シェア';

  @override
  String weekPostcardShareText(String room, int count, String link) {
    return '先週、CoFit の「$room」でみんなで$count個のライトを点けました。一緒に動きませんか:$link';
  }

  @override
  String get weekAlbumTitle => 'ステッカー';

  @override
  String weekStickerLabel(String date) {
    return '$dateの週のステッカー';
  }

  @override
  String weekStickerGoldLabel(String date) {
    return '$dateの週のゴールドステッカー';
  }

  @override
  String weekGoldWeeks(int count) {
    return 'すべての段が点灯した週:$count';
  }

  @override
  String get sweatName => '汗のしずく';

  @override
  String get sweatSheetHow =>
      'カードを終えると汗のしずくがもらえます。毎日最初の数枚がいちばん多く、友だちと一緒にやるともう少し増えます。ルームの今週のライトが1段点くたび、点灯した人みんなにも入ります。';

  @override
  String get sweatSheetUse => 'ルームの友だちにちょっとしたものを贈れます。友だちのキャラクターをタップしてください。';

  @override
  String giftRowLabel(int price) {
    return 'ちょっとしたものを贈る · $price 汗のしずく';
  }

  @override
  String giftBalance(int count) {
    return '手持ち $count';
  }

  @override
  String get giftNotEnough => '汗のしずくが足りません';

  @override
  String giftSent(String name, String gift) {
    return '$nameに $gift を贈りました';
  }

  @override
  String get giftAlreadySent => '今日はもう贈りました';

  @override
  String get giftSendFailed => '贈れませんでした。あとでもう一度お試しください。';

  @override
  String get giftWater => 'ドリンク';

  @override
  String get giftTowel => 'タオル';

  @override
  String get giftFlower => 'お花';

  @override
  String get giftSnack => 'おにぎり';

  @override
  String giftInboxLine(String name, String gift) {
    return '$nameが $gift を贈ってくれました';
  }

  @override
  String get inviteTitle => 'ルームへの招待';

  @override
  String get inviteRoomNotFound => 'ルームが存在しないか、解散されています';

  @override
  String get inviteLinkInvalid => '招待リンクが無効か、期限が切れています';

  @override
  String get inviteResolveFailed => '招待を読み込めませんでした。通信環境を確認して、もう一度お試しください。';

  @override
  String get inviteJoinFailed => '参加できませんでした。もう一度お試しください。';

  @override
  String get inviteGotIt => 'OK';

  @override
  String get inviteEnterRoom => 'ルームに入る';

  @override
  String get inviteJoinRoom => 'ルームに参加';

  @override
  String get inviteNotNow => '今はしない';

  @override
  String get invitePasteTitle => '招待リンクはありますか？';

  @override
  String get invitePasteBody =>
      '友だちから招待が届いていたら、ここに貼り付けてください。メッセージ全体のままでも大丈夫です。';

  @override
  String get invitePasteFieldLabel => '招待リンク';

  @override
  String get invitePasteFromClipboard => '貼り付け';

  @override
  String get invitePasteOpen => '招待を開く';

  @override
  String get invitePasteSkip => 'スキップ';

  @override
  String get invitePasteNotFound => '招待リンクが見つかりません。直してもう一度試すか、スキップしてください。';

  @override
  String get invitePasteClipboardEmpty => '貼り付けるものがありません';

  @override
  String get appUpdateRequiredTitle => 'CoFit をアップデートしてください';

  @override
  String get appUpdateRequiredBody =>
      'このバージョンの CoFit はご利用いただけなくなりました。App Store で最新バージョンにアップデートしてください。';

  @override
  String get appUpdateAction => 'アップデート';

  @override
  String get appUpdateRecommendedTitle => '新しいバージョンがあります';

  @override
  String get appUpdateRecommendedBody =>
      '最新バージョンの CoFit には修正と改善が含まれています。アップデートをおすすめします。';

  @override
  String get appUpdateLater => 'あとで';

  @override
  String get appUpdateStoreOpenFailed =>
      'App Store を開けませんでした。App Store アプリから CoFit をアップデートしてください。';

  @override
  String get appNoticeDetails => '詳細';

  @override
  String get appNoticeOpenFailed => 'ページを開けませんでした。';
}
