// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Mettie';

  @override
  String get commonSave => '保存';

  @override
  String commonSaveCount(int count) {
    return '$count件を保存';
  }

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonClose => '閉じる';

  @override
  String get commonEdit => '編集';

  @override
  String get commonDelete => '削除';

  @override
  String get commonConfirm => 'OK';

  @override
  String get commonRetry => '再試行';

  @override
  String get commonSettings => '設定';

  @override
  String get commonUnset => '未設定';

  @override
  String get commonAdd => '追加';

  @override
  String get commonMe => '自分';

  @override
  String get commonFamily => '家族';

  @override
  String get commonNetworkError => '保存できませんでした。通信状況を確認して、もう一度お試しください。';

  @override
  String get commonLoadError => 'データを読み込めませんでした。';

  @override
  String get navHome => 'ホーム';

  @override
  String get navTrends => '推移';

  @override
  String get navCoach => 'AIコーチ';

  @override
  String get navBook => '健康手帳';

  @override
  String get navHealth => '健康';

  @override
  String get navCommunity => 'コミュニティ';

  @override
  String get healthSegSummary => 'サマリー';

  @override
  String get navAddRecord => '記録を追加';

  @override
  String get needPetFirstForRecord => '記録するには、まずペットを登録してください。';

  @override
  String get switchPet => 'ペットを切り替え';

  @override
  String get unitMgdl => 'mg/dL';

  @override
  String get unitIu => 'IU';

  @override
  String get unitG => 'g';

  @override
  String get unitKg => 'kg';

  @override
  String get speciesDog => '犬';

  @override
  String get speciesCat => '猫';

  @override
  String get glucoseHypo => '低血糖';

  @override
  String get glucoseLow => '低め';

  @override
  String get glucoseInRange => '目標範囲';

  @override
  String get glucoseHigh => '高め';

  @override
  String get glucoseVeryHigh => '非常に高い';

  @override
  String get glucoseTypePreMeal => '食前';

  @override
  String get glucoseTypePostMeal => '食後';

  @override
  String get glucoseTypeFasting => '空腹時';

  @override
  String get glucoseTypeNadir => 'ナディア';

  @override
  String get glucoseTypeSpot => '随時';

  @override
  String get foodWet => 'ウェット';

  @override
  String get foodDry => 'ドライ';

  @override
  String get foodRaw => '生食';

  @override
  String get foodMixed => '混合';

  @override
  String get foodGeneric => 'フード';

  @override
  String get appetiteGood => 'よく食べた';

  @override
  String get appetitePartial => '少し残した';

  @override
  String get appetiteNone => '食べなかった';

  @override
  String get appetitePoor => '食欲低下';

  @override
  String get injectionGiven => '投与済み';

  @override
  String get injectionPartial => '一部投与';

  @override
  String get injectionSkipped => 'スキップ';

  @override
  String get obsDrinkMore => '飲水量が多い';

  @override
  String get obsDrinkLess => '飲水量が少ない';

  @override
  String get obsUrinateMore => '尿が多い';

  @override
  String get obsUrinateLess => '尿が少ない';

  @override
  String get obsNoAppetite => '食欲なし';

  @override
  String get obsVomit => '嘔吐';

  @override
  String obsVomitCount(int count) {
    return '嘔吐$count回';
  }

  @override
  String get obsDiarrhea => '下痢';

  @override
  String get obsConstipation => '便秘';

  @override
  String get obsLethargy => '元気がない';

  @override
  String get obsWalkMore => '散歩がいつもより多い';

  @override
  String get obsWalkLess => '散歩がいつもより少ない';

  @override
  String get obsEyeCloudy => '目の濁り・視覚の異常';

  @override
  String get obsLitterLarge => 'トイレの固まりが大きい';

  @override
  String get obsHindGait => '後ろ足の歩き方の異常';

  @override
  String get writerSubjectMe => '自分が';

  @override
  String writerSubjectOther(String name) {
    return '$nameが';
  }

  @override
  String tlInsulin(String dose) {
    return 'インスリン $dose IU';
  }

  @override
  String tlInsulinPartial(String dose) {
    return 'インスリン一部 $dose IU';
  }

  @override
  String get tlInsulinSkipped => 'インスリンをスキップ';

  @override
  String tlGlucose(int value) {
    return '血糖値 $value';
  }

  @override
  String tlFoodAmount(String grams) {
    return 'フード $grams g';
  }

  @override
  String tlWeight(String kg) {
    return '体重 $kg kg';
  }

  @override
  String get tlEmptyFiltered => 'この条件の記録はありません。';

  @override
  String get tlToday => '今日';

  @override
  String tlHypoCount(int count) {
    return '低血糖 $count回';
  }

  @override
  String tlDoses(int given, int planned) {
    return '投与 $given/$planned';
  }

  @override
  String tlSkippedCount(int count) {
    return 'スキップ $count';
  }

  @override
  String tlGlucoseSingle(int value) {
    return '血糖値 $value';
  }

  @override
  String tlGlucoseAverage(int value) {
    return '血糖値平均 $value';
  }

  @override
  String todayDiagnosisDay(int days) {
    return '診断から$days日目';
  }

  @override
  String get remainingSoon => 'まもなく';

  @override
  String remainingMinutes(int m) {
    return '$m分後';
  }

  @override
  String remainingHours(int h) {
    return '$h時間後';
  }

  @override
  String remainingHoursMinutes(int h, int m) {
    return '$h時間$m分後';
  }

  @override
  String get slotMorning => '朝';

  @override
  String get slotMidday => '昼';

  @override
  String get slotEvening => '夜';

  @override
  String hypoCardTitle(int value, String time) {
    return '低血糖 $value・$time';
  }

  @override
  String get hypoCardSteps =>
      '1. ぐったりしたり震えたりしていたら、はちみつやシロップを歯ぐきに塗ってください。\n2. 15分後にもう一度測り、けいれんや意識の低下があればすぐに動物病院へ。\n3. 獣医師に相談するまで、次のインスリンは投与しないでください。';

  @override
  String hypoCardVet(String name) {
    return '病院：$name';
  }

  @override
  String get setupPlanTitle => '投与時間を設定してください';

  @override
  String get setupPlanBody =>
      '設定すると、次の投与までの時間と家族の投与状況を表示し、同じ回に二重投与しないようお知らせします。';

  @override
  String get setupPlanButton => '管理計画を設定';

  @override
  String get doseDueNow => '今が投与の時間';

  @override
  String get doseNext => '次の投与';

  @override
  String doseSlotLabel(String slot) {
    return '$slotの回';
  }

  @override
  String get doseNoneToday => '今日はまだ投与記録がありません';

  @override
  String doseMissedSlot(String slot, String time) {
    return '$slot $timeの回の記録がありません';
  }

  @override
  String get doseRecordButton => '投与を記録';

  @override
  String doseGivenBy(String slot, String who, String time, String dose) {
    return '$slot：$who$timeに$dose IUを投与済み';
  }

  @override
  String latestGlucoseLabel(String time) {
    return '最新の血糖値・$time';
  }

  @override
  String glucoseVsYesterday(String delta) {
    return '昨日の同じ頃より$delta';
  }

  @override
  String get last48h => '直近48時間';

  @override
  String otherPetNextDose(String time, String remaining) {
    return '次の投与 $time・$remaining';
  }

  @override
  String get todayRecords => '今日の記録';

  @override
  String todayGlucoseCount(int count) {
    return '血糖値 $count回';
  }

  @override
  String get todayEmpty => '今日はまだ記録がありません';

  @override
  String get viewPastRecords => '過去の記録を見る';

  @override
  String get weightLabel => '体重';

  @override
  String weightMeasuredOn(String date) {
    return '$dateに測定';
  }

  @override
  String weightChangeSince(String date, String pct) {
    return '$date比 $pct';
  }

  @override
  String get noPetTitle => 'まだペットが登録されていません';

  @override
  String get noPetBody => '犬も猫も登録できます。\n健康手帳からペットを登録してください。';

  @override
  String get noPetButton => 'ペットを登録';

  @override
  String get kindAll => 'すべて';

  @override
  String get kindGlucose => '血糖値';

  @override
  String get kindInsulin => 'インスリン';

  @override
  String get kindMeal => '食事';

  @override
  String get kindWeight => '体重';

  @override
  String get kindObservation => '観察';

  @override
  String get trendsAddPetFirst => 'まずペットを登録してください。';

  @override
  String trendsTarget(int min, int max) {
    return '目標 $min〜$max';
  }

  @override
  String get trendsNoGlucose => 'この期間の血糖値の記録はありません';

  @override
  String get trendsRecords => '記録';

  @override
  String periodDays(int days) {
    return '$days日';
  }

  @override
  String get legendTarget => '目標範囲';

  @override
  String get legendReading => '測定値';

  @override
  String get legendHypo => '低血糖';

  @override
  String get legendDose => '投与';

  @override
  String get legendSkipped => 'スキップ';

  @override
  String get tirTitle => '目標範囲内の割合';

  @override
  String tirReadings(int count) {
    return '測定 $count回';
  }

  @override
  String get summaryTitle => 'まとめ';

  @override
  String summaryComparedTo(int days) {
    return '直前$days日と比較';
  }

  @override
  String get summaryAverage => '平均';

  @override
  String get summaryLowest => '最低';

  @override
  String get summaryHighest => '最高';

  @override
  String weightTrendTrailing(String kg, String date, String pct) {
    return '$kg kg・$date比 $pct';
  }

  @override
  String get entryNothingToSave => '保存する内容を入力してください。';

  @override
  String entryTitle(String name) {
    return '$nameの記録を追加';
  }

  @override
  String entryEditTitle(String name) {
    return '$nameの記録を編集';
  }

  @override
  String entryGlucoseOutOfRange(int min, int max) {
    return '$min〜$maxの範囲で入力してください';
  }

  @override
  String get entryChangeTime => '時刻を変更';

  @override
  String get entryGlucoseField => '血糖値';

  @override
  String get entryInsulinUnset => 'インスリン未設定';

  @override
  String entryInsulinConcentration(String value) {
    return 'インスリン $value';
  }

  @override
  String entrySyringe(String value) {
    return '$valueシリンジ';
  }

  @override
  String get entryPen => 'ペン';

  @override
  String get entryMismatchTitle => 'インスリンとシリンジの目盛りが違います';

  @override
  String entryMismatchBody(String insulin, String syringe) {
    return 'インスリンは$insulinですが、シリンジは$syringeに設定されています。目盛りどおりに入れると実際の量が大きく変わります。健康手帳の管理計画を確認してください。';
  }

  @override
  String get entryDoseField => '投与量';

  @override
  String get entryNotes => 'メモ';

  @override
  String get dupTitle => 'この回はすでに投与されています';

  @override
  String dupBody(String who, String time, String dose) {
    return '$who$timeに$dose IUの投与を記録しています。もう一度投与すると低血糖の危険があります。';
  }

  @override
  String get dupAcknowledge => '確認しました。別の投与なので記録します。';

  @override
  String get insulinCaninsulin => 'カニンシュリン';

  @override
  String get insulinLantus => 'ランタス';

  @override
  String get insulinLevemir => 'レベミル';

  @override
  String get insulinProZinc => 'プロジンク';

  @override
  String get insulinNph => 'ヒューマリンN／ノボリンN';

  @override
  String get insulinTresiba => 'トレシーバ';

  @override
  String get insulinToujeo => 'ランタスXR';

  @override
  String get insulinOther => 'その他';

  @override
  String get bookAddPet => 'ペットを登録';

  @override
  String get bookManagePets => 'ペットの管理';

  @override
  String get bookAddPetHint => '犬も猫も登録できます';

  @override
  String get bookManagePetsHint => '登録・編集・削除・招待コード';

  @override
  String get sexMale => 'オス';

  @override
  String get sexFemale => 'メス';

  @override
  String get sexMaleNeutered => 'オス（去勢済み）';

  @override
  String get sexFemaleSpayed => 'メス（避妊済み）';

  @override
  String ageYears(int years) {
    return '$years歳';
  }

  @override
  String diagnosedOn(String date) {
    return '$date 診断';
  }

  @override
  String get planTitle => '糖尿病の管理計画';

  @override
  String get planInsulin => 'インスリン';

  @override
  String get planDoseTimes => '量・時刻';

  @override
  String get planTimesUnset => '投与時刻未設定';

  @override
  String get planSyringe => 'シリンジ';

  @override
  String get planTarget => '目標血糖値';

  @override
  String planTargetValue(int min, int max, int hypo) {
    return '$min〜$max・低血糖 $hypo未満';
  }

  @override
  String get planMeter => '血糖測定器';

  @override
  String get planFood => 'フード';

  @override
  String get planVet => '病院';

  @override
  String get conditionTitle => '疾患の管理';

  @override
  String conditionBody(String name) {
    return '$nameが糖尿病と診断されたら、管理計画を作って投与時間や血糖値の目標を設定し、家族間の二重投与を防げます。';
  }

  @override
  String get conditionStartDiabetes => '糖尿病の管理を始める';

  @override
  String planSheetTitle(String name) {
    return '$nameの糖尿病管理計画';
  }

  @override
  String get planErrRange => '目標範囲を確認してください。下限は上限より小さくしてください。';

  @override
  String get planErrHypo => '低血糖の基準は40〜150の間で入力してください。';

  @override
  String get planErrSave => '保存できませんでした。もう一度お試しください。';

  @override
  String get planDosingTimes => '投与時刻';

  @override
  String get planAddTime => '時刻を追加';

  @override
  String get planTwiceDaily => '07:00・19:00（1日2回）';

  @override
  String get planInsulinType => '種類';

  @override
  String get planInsulinName => 'インスリン名';

  @override
  String get planDosePerShot => '1回量';

  @override
  String get planConcentration => '濃度';

  @override
  String planMismatch(String insulin, String syringe) {
    return 'インスリン（$insulin）とシリンジ（$syringe）の目盛りが違います。目盛りどおりに入れると実際の量が大きく変わります。';
  }

  @override
  String get planLower => '下限';

  @override
  String get planUpper => '上限';

  @override
  String get planHypoThreshold => '低血糖の基準';

  @override
  String get planTargetHint => '獣医師に指示された範囲を入力してください。初期値は犬100〜250、猫100〜300です。';

  @override
  String get planMeterFoodVet => '測定器・フード・病院';

  @override
  String get planMeterHint => '血糖測定器（例：アルファトラック3）';

  @override
  String get planDefaultWet => 'いつものウェットフード';

  @override
  String get planDefaultDry => 'いつものドライフード';

  @override
  String get planVetClinic => 'かかりつけの病院';

  @override
  String get errUnknown => '問題が発生しました。しばらくしてからもう一度お試しください。';

  @override
  String get errGoogleToken => 'GoogleのIDトークンを取得できませんでした。もう一度お試しください。';

  @override
  String get errGoogleSignIn => 'Googleでのログインに失敗しました。もう一度お試しください。';

  @override
  String get errAppleToken => 'AppleのIDトークンを取得できませんでした。';

  @override
  String get errAppleSignIn => 'Appleでのログインに失敗しました。もう一度お試しください。';

  @override
  String get errNotSignedIn => 'ログインが必要です。';

  @override
  String get errDeleteAccount => '退会できませんでした。もう一度お試しください。';

  @override
  String get errInviteCreate => '招待コードを作成できませんでした。通信状況を確認してください。';

  @override
  String get errInviteInvalid => '無効な招待コードです。';

  @override
  String get errInviteExpired => '有効期限が切れた招待コードです。';

  @override
  String get errInviteAlreadyJoined => 'すでに参加している家族です。';

  @override
  String get errJoinFailed => '家族に参加できませんでした。通信状況を確認してください。';

  @override
  String get errRecordNotFound => '記録が見つからないか、削除する権限がありません。';

  @override
  String get errSaveFailed => '保存に失敗しました。';

  @override
  String get petDeleteTitle => 'ペットを削除';

  @override
  String get petLeaveTitle => '家族から抜ける';

  @override
  String petDeleteBody(String name) {
    return '$nameのすべてのデータを削除しますか？この操作は取り消せません。';
  }

  @override
  String petLeaveBody(String name) {
    return '$nameの家族スペースから抜けますか？';
  }

  @override
  String get petDeleted => '削除しました。';

  @override
  String get petLeft => '家族から抜けました。';

  @override
  String get petLeave => '抜ける';

  @override
  String get petManageTitle => 'ペットの管理';

  @override
  String get petAddTooltip => 'ペットを登録';

  @override
  String get petNewTitle => '新しいペットを登録';

  @override
  String get petBasicInfo => '基本情報';

  @override
  String get petName => '名前';

  @override
  String get petNameRequired => '名前を入力してください';

  @override
  String get petSpecies => '種類';

  @override
  String get petSex => '性別';

  @override
  String get petBreedOptional => '品種（任意）';

  @override
  String get petNeutered => '避妊・去勢済み';

  @override
  String get petHealthInfo => '健康・管理情報';

  @override
  String get petWeightKg => '体重（kg）';

  @override
  String get petWeightInvalid => '正しい体重を入力してください（0より大きく150以下）';

  @override
  String get petInsulinTypeOptional => 'インスリンの種類（任意）';

  @override
  String get petInsulinOther => 'その他のインスリンを入力';

  @override
  String get petInsulinUnits => '単位（IU）';

  @override
  String get petInsulinUnitsInvalid => '正しい単位（IU）を入力してください（0より大きく150以下）';

  @override
  String get petTargetGlucose => '目標血糖値';

  @override
  String get petSaveAndStart => '保存して始める';

  @override
  String get roleOwner => '飼い主';

  @override
  String get roleCoCaregiver => '共同飼育者';

  @override
  String get breedUnknown => '品種不明';

  @override
  String get familySharing => '家族と共有';

  @override
  String get inviteCreate => '招待コードを発行';

  @override
  String get inviteCodeTitle => '招待コード';

  @override
  String get inviteCodeBody => '下のコードをコピーして家族に送ってください。\nコードの有効期限は24時間です。';

  @override
  String get inviteCopy => 'コピー';

  @override
  String get inviteCopied => '招待コードをコピーしました。';

  @override
  String get familyJoinTitle => '家族に参加';

  @override
  String get familyJoinPrompt => '受け取った6桁の招待コードを入力してください。';

  @override
  String get familyInviteCodeLabel => '招待コード';

  @override
  String get familyCodeRequired => '6桁のコードを入力してください。';

  @override
  String get familyJoined => '家族に参加しました。';

  @override
  String get familyJoin => '参加';

  @override
  String get familyTitle => '家族（共同飼育者）';

  @override
  String get familyIntro => 'ペットの記録を家族とリアルタイムで共有・管理できます。';

  @override
  String get familyInviteTitle => '家族を招待';

  @override
  String familyInviteBody(String name) {
    return '選択中のペット（$name）のスペースにパートナーを招待します。コードの有効期限は24時間です。';
  }

  @override
  String get familyGetCode => '招待コードを発行';

  @override
  String get familyJoinBody => '家族から6桁の招待コードを受け取った場合は、下のボタンから入力してください。';

  @override
  String get familyEnterCode => '招待コードを入力';

  @override
  String get settingsAppInfo => 'アプリ情報と設定';

  @override
  String get settingsVersion => 'バージョン';

  @override
  String get settingsTerms => '利用規約';

  @override
  String get settingsPrivacy => 'プライバシーポリシー';

  @override
  String get settingsLicenses => 'オープンソースライセンス';

  @override
  String get settingsCannotOpenBrowser => 'ブラウザを開けませんでした。';

  @override
  String get settingsDeleteAccount => '退会';

  @override
  String get settingsDeleteAccountBody =>
      'Mettieを退会しますか？\n記録したすべてのペットデータと個人情報はすぐに削除され、復元できません。';

  @override
  String get settingsDeleteAccountConfirm => '退会する';

  @override
  String get accountInfo => 'アカウント';

  @override
  String get accountDefaultName => 'ユーザー';

  @override
  String get accountSignOut => 'ログアウト';

  @override
  String get rowOther => 'その他';

  @override
  String get rowMorning => '朝';

  @override
  String get rowLunch => '昼';

  @override
  String get rowEvening => '夜';

  @override
  String get rowNight => '深夜';

  @override
  String rowPreMeal(String time) {
    return '$time・食前';
  }

  @override
  String rowPostMeal(String time) {
    return '$time・食後';
  }

  @override
  String get rowFasting => '空腹時';

  @override
  String get rowNadir => '最低血糖値（ナディア）';

  @override
  String rowInsulin(String time) {
    return '$timeのインスリン';
  }

  @override
  String rowMeal(String time) {
    return '$timeの食事';
  }

  @override
  String get rowDeleteTitle => '記録を削除';

  @override
  String get rowDeleteBody => 'この記録を削除しますか？\n削除した記録は復元できません。';

  @override
  String get rowDeleted => '記録を削除しました。';

  @override
  String get rowMoreActions => '記録メニュー';

  @override
  String get rowUpdated => '記録を修正しました。';

  @override
  String get rowFood => 'フード';

  @override
  String get selectorTitle => 'ペットを選択';

  @override
  String get selectorEmpty => '登録されたペットはいません。';

  @override
  String get selectorDeleteAction => '削除する';

  @override
  String get loginHeadline => 'うちの子の健康を、\n毎日少しずつ記録';

  @override
  String get loginSubtitle => '血糖・体重からワクチン・お薬の予定まで記録して、\n病院ではレポートで見せられます。';

  @override
  String get loginWithEmail => 'メールで続ける';

  @override
  String get loginOr => 'または';

  @override
  String get loginWithApple => 'Appleで続ける';

  @override
  String loginTermsNotice(String terms, String privacy) {
    return '続けると、Mettieの$termsと$privacyに同意したことになります。';
  }

  @override
  String get loginWithGoogle => 'Googleで続ける';

  @override
  String get emailAgreeRequired => '利用規約とプライバシーポリシーに同意してください。';

  @override
  String get emailVerifyTitle => 'メール認証のご案内';

  @override
  String get emailLinkSent => '登録用のリンクを送信しました。';

  @override
  String emailSentTo(String email) {
    return '$email に登録確認用のリンクを送信しました。';
  }

  @override
  String get emailCheckInbox => 'メール内のリンクをタップすると登録が完了します。（迷惑メールフォルダもご確認ください。）';

  @override
  String get emailSignUpTitle => 'メールで新規登録';

  @override
  String get emailSignInTitle => 'メールでログイン';

  @override
  String get emailNameHint => '名前を入力してください';

  @override
  String get emailName => '名前';

  @override
  String get emailNameRequired => '名前を入力してください。';

  @override
  String get emailEmail => 'メールアドレス';

  @override
  String get emailEmailRequired => 'メールアドレスを入力してください。';

  @override
  String get emailEmailInvalid => 'メールアドレスの形式が正しくありません。';

  @override
  String get emailPasswordHint => 'パスワードを入力してください（6文字以上）';

  @override
  String get emailPassword => 'パスワード';

  @override
  String get emailPasswordRequired => 'パスワードを入力してください。';

  @override
  String get emailPasswordTooShort => 'パスワードは6文字以上にしてください。';

  @override
  String termsAgreement(String terms, String privacy) {
    return 'Mettieの$termsと$privacyに同意します。';
  }

  @override
  String get emailSignUpButton => 'メールで登録';

  @override
  String get emailSignInButton => 'メールでログイン';

  @override
  String get emailHaveAccount => 'アカウントをお持ちの方はログイン';

  @override
  String get emailNoAccount => 'アカウントをお持ちでない方は新規登録';

  @override
  String get updateTitle => '新しいバージョンにアップデートしてください';

  @override
  String get updateBody => '安全に記録するため、このバージョンはサポートを終了しました。ストアから最新版を入手してください。';

  @override
  String get updateButton => 'アップデート';

  @override
  String coachQuota(int used, int limit) {
    return '今日 $used/$limit回';
  }

  @override
  String get coachNewChat => '新しい会話';

  @override
  String coachContextBefore(String name) {
    return '$nameの直近14日間の記録を参考に答えます';
  }

  @override
  String coachContextAfter(String name, int count) {
    return '$name・直近14日間の記録$count件を参照';
  }

  @override
  String get coachEmptyTitle => 'なんでも聞いてください';

  @override
  String get coachSuggestTrend => '今週の血糖値はよくなってる？';

  @override
  String get coachSuggestNadir => 'ナディアはいつ測ればいい？';

  @override
  String get coachSuggestVet => '病院で聞くことをまとめて';

  @override
  String get coachInputHint => 'メッセージを入力';

  @override
  String get coachSend => '送信';

  @override
  String get coachStop => '停止';

  @override
  String get coachDisclaimer => 'Mettieは獣医師の代わりではありません。緊急時はすぐに動物病院へ連絡してください。';

  @override
  String coachRef(String time) {
    return '根拠・$time';
  }

  @override
  String get coachRefused => 'この質問にはお答えできません。別の聞き方をしてみてください。';

  @override
  String get coachModelError => '回答を取得できませんでした。';

  @override
  String get coachRetry => '再試行';

  @override
  String coachQuotaExceeded(int limit) {
    return '今日の質問$limit回をすべて使いました。明日またご利用いただけます。';
  }

  @override
  String get coachNetworkError => '接続できませんでした。通信状況を確認してください。';

  @override
  String get coachUnavailable => 'AIコーチは現在ご利用いただけません。しばらくしてからお試しください。';

  @override
  String get coachNoPet => 'ペットを登録するとAIコーチを使えます。';

  @override
  String get consentTitle => 'AIコーチを始める前に';

  @override
  String get consentBody => 'AIコーチは回答を作成するため、以下の情報をAnthropic（米国）のAIサービスに送信します。';

  @override
  String get consentItemPet => 'ペットのプロフィール（持病の情報と糖尿病の管理計画を含む）';

  @override
  String get consentItemRecords =>
      '直近14日間の記録（血糖値、インスリン、食事、体重、観察・メモ）とケア予定（ワクチン、寄生虫予防、投薬、通院）';

  @override
  String get consentItemQuestion => '入力した質問';

  @override
  String get consentFooter => '送信した情報は回答の作成にのみ使われます。同意は設定からいつでも撤回できます。';

  @override
  String get consentAgree => '同意して始める';

  @override
  String get consentPrivacy => 'プライバシーポリシーを見る';

  @override
  String get settingsAiConsent => 'AIコーチへのデータ提供';

  @override
  String get settingsAiConsentOn => '同意済み';

  @override
  String get settingsAiConsentOff => '未同意';

  @override
  String get settingsAiConsentWithdraw => '同意を撤回';

  @override
  String get settingsAiConsentWithdrawBody =>
      '撤回するとAIコーチは使えなくなります。再度使うには、AIコーチの画面から同意してください。';

  @override
  String get careTodayTitle => '今日のケア';

  @override
  String get careKindVaccine => '予防接種';

  @override
  String get careKindDeworm => '駆虫';

  @override
  String get careKindMedication => '投薬';

  @override
  String get careKindCheckup => '診察';

  @override
  String get careKindCustom => 'その他';

  @override
  String careDueOverdue(int days) {
    return '$days日超過';
  }

  @override
  String get careDueToday => '今日';

  @override
  String careDueInDays(int days) {
    return 'あと$days日';
  }

  @override
  String get careDone => '完了';

  @override
  String careDoneSnack(String title) {
    return '$titleを完了しました';
  }

  @override
  String get careEmptyTitle => '予防接種・駆虫の予定を登録しましょう';

  @override
  String get careEmptyBody => '予定日が近づくとホームに表示します。';

  @override
  String get careAdd => '予定を追加';

  @override
  String get careEdit => '予定を編集';

  @override
  String get careScheduleTitle => '健康の予定';

  @override
  String get careNoSchedules => '登録された予定はありません';

  @override
  String get careFieldTitle => '名前';

  @override
  String get careFieldTitleHint => '例: 混合ワクチン、フィラリア薬';

  @override
  String get careFieldNextDue => '次の予定日';

  @override
  String get careFieldRepeat => '繰り返し';

  @override
  String get careFieldNotes => 'メモ';

  @override
  String get careRepeatOnce => '1回のみ';

  @override
  String get careRepeatDaily => '毎日';

  @override
  String get careRepeatWeekly => '毎週';

  @override
  String get careRepeatMonthly => '毎月';

  @override
  String get careRepeatQuarterly => '3か月ごと';

  @override
  String get careRepeatYearly => '毎年';

  @override
  String careRepeatDays(int days) {
    return '$days日ごと';
  }

  @override
  String get careErrTitle => '名前を入力してください';

  @override
  String get addSheetTitle => '何を記録しますか？';

  @override
  String get addGroupDiabetes => '糖尿病';

  @override
  String get addGroupDaily => '日々の記録';

  @override
  String get addGroupCare => '健康管理';

  @override
  String get kindGlucoseInsulin => '血糖+インスリン';

  @override
  String careLogSheetTitle(String kind) {
    return '$kindを記録';
  }

  @override
  String get careLogPickSchedule => 'どの予定を行いましたか？';

  @override
  String get careLogOther => '直接入力';

  @override
  String get careFieldDoneOn => '実施日';

  @override
  String careLogNextDue(String date) {
    return '次の予定日は$dateになります';
  }

  @override
  String get careLogSaved => '記録しました';

  @override
  String get careRecentLogs => '最近の記録';

  @override
  String get careNotifyChannel => '健康の予定';

  @override
  String careNotifyTitle(String pet, String title) {
    return '$pet · $title';
  }

  @override
  String careNotifyBody(String kind) {
    return '今日は$kindの予定日です';
  }

  @override
  String get coachSuggestWeight => '最近の体重の変化は大丈夫？';

  @override
  String get coachSuggestCare => '次のワクチンと駆虫はいつ？';

  @override
  String get communityCatAll => 'すべて';

  @override
  String get communityCatQuestion => '質問';

  @override
  String get communityCatHealth => '健康・病気';

  @override
  String get communityCatDaily => '日常';

  @override
  String get communityCatInfo => '情報';

  @override
  String get communityEmpty => 'まだ投稿がありません。最初の投稿をしてみましょう。';

  @override
  String get communityWrite => '投稿する';

  @override
  String communityAuthor(String pet) {
    return '$petの飼い主';
  }

  @override
  String get timeJustNow => 'たった今';

  @override
  String timeMinutesAgo(int n) {
    return '$n分前';
  }

  @override
  String timeHoursAgo(int n) {
    return '$n時間前';
  }

  @override
  String get communityHealthNotice => '経験を共有する投稿です。正確な診断と処方はかかりつけの獣医師にご相談ください。';

  @override
  String communityComments(int n) {
    return 'コメント $n';
  }

  @override
  String get communityCommentHint => 'コメントを入力';

  @override
  String get communityNoComments => 'まだコメントはありません';

  @override
  String get communityReport => '通報';

  @override
  String communityBlock(String pet) {
    return '$petの飼い主をブロック';
  }

  @override
  String get communityReportTitle => '通報の理由を選んでください';

  @override
  String get communityReasonSpam => '広告・スパム';

  @override
  String get communityReasonAbuse => '誹謗中傷';

  @override
  String get communityReasonMisinfo => '誤った医療情報';

  @override
  String get communityReasonOther => 'その他';

  @override
  String get communityReported => '通報しました。運営チームが確認します。';

  @override
  String get communityAlreadyReported => 'すでに通報済みです。';

  @override
  String get communityBlocked => 'ブロックしました。この飼い主の投稿とコメントは表示されなくなります。';

  @override
  String get communityDeleteConfirm => 'この投稿を削除しますか？';

  @override
  String get communityRulesTitle => 'コミュニティ利用ルール';

  @override
  String get communityRulesBody =>
      '• お互いを尊重しましょう。誹謗中傷や差別的な表現は非表示になります。\n• 広告・宣伝の投稿はできません。\n• 健康に関する投稿は経験の共有です。診断と処方はかかりつけの獣医師にご相談ください。\n• 不快な投稿は ⋯ メニューから通報したり、投稿者をブロックしたりできます。通報が重なると自動で非表示になり、運営チームが確認します。\n• ルールに違反すると利用が制限される場合があります。';

  @override
  String get communityRulesAgree => '同意してはじめる';

  @override
  String get communityRulesTerms => '利用規約を見る';

  @override
  String get editorTitleHint => 'タイトル';

  @override
  String get editorBodyHint => '内容を入力してください';

  @override
  String get editorTagsHint => 'タグ（スペース区切り、最大5個）';

  @override
  String get editorPost => '投稿';

  @override
  String editorAs(String pet) {
    return '$petの飼い主として投稿します';
  }

  @override
  String get editorErrEmpty => 'タイトルと内容を入力してください';

  @override
  String get communityPostHidden => '通報により非表示になった投稿です。自分だけが見られます。';

  @override
  String get reportEntry => '獣医さん用レポート';

  @override
  String get reportScreenTitle => '獣医さん用レポート';

  @override
  String get reportSharePdf => 'PDFを送る';

  @override
  String get reportPrint => '印刷';

  @override
  String reportTitle(String name) {
    return '$nameの血糖レポート';
  }

  @override
  String get reportBrand => 'Mettie・獣医さん相談用';

  @override
  String reportPeriod(String from, String to, int days) {
    return '$from〜$to・$days日間';
  }

  @override
  String reportCreated(String date) {
    return '$date 作成';
  }

  @override
  String get reportSpecies => '種・品種';

  @override
  String get reportSex => '性別';

  @override
  String get reportAge => '年齢';

  @override
  String get reportWeight => '体重';

  @override
  String get reportDiagnosis => '診断';

  @override
  String get reportInsulin => 'インスリン';

  @override
  String get reportDosingTimes => '投与時刻';

  @override
  String get reportTarget => '目標範囲';

  @override
  String get reportHypoLine => '低血糖の基準';

  @override
  String get reportMeter => '測定器';

  @override
  String get reportTir => '目標範囲内';

  @override
  String reportHypoCount(int count) {
    return '低血糖 $count回';
  }

  @override
  String reportVeryHighCount(int count) {
    return '400超 $count回';
  }

  @override
  String get reportCurveTitle => '血糖カーブ';

  @override
  String get reportCurveHint => '点は測定値、下の棒はインスリン投与です';

  @override
  String get reportTimeOfDayTitle => '時間帯別の血糖';

  @override
  String get reportTimeOfDayHint => '期間中の全測定値を1日24時間に重ねました。縦の点線は投与時刻です';

  @override
  String get reportDoses => 'インスリン投与';

  @override
  String reportDoseCounts(int given, int partial, int skipped) {
    return '投与 $given回・一部 $partial回・スキップ $skipped回';
  }

  @override
  String reportDoseRange(String avg, String min, String max) {
    return '平均 ${avg}U(最小 ${min}U・最大 ${max}U)';
  }

  @override
  String reportWeightChange(String from, String to, String pct) {
    return '$from kg → $to kg($pct)';
  }

  @override
  String get reportObservations => '見られた症状';

  @override
  String reportCount(int count) {
    return '$count回';
  }

  @override
  String get reportNoObservations => 'この期間に記録された症状はありません';

  @override
  String get reportDaily => '日別の記録';

  @override
  String get reportColDate => '日付';

  @override
  String get reportColGlucose => '血糖(時刻 値)';

  @override
  String get reportColRange => '最低–最高';

  @override
  String get reportColDose => '投与';

  @override
  String get reportNotes => 'メモ';

  @override
  String get reportFooter => '飼い主がMettieアプリに記録した値です。診断と処方は担当の獣医師がご判断ください。';

  @override
  String reportPage(int page, int total) {
    return '$page / $total';
  }

  @override
  String get reportShareTitle => 'Webダッシュボードのリンク';

  @override
  String reportShareBody(int days) {
    return 'リンクを受け取った人はログインなしで直近$days日の記録とメモを見られます。30日後に自動で閉じ、いつでも無効にできます。';
  }

  @override
  String get reportShareCreate => 'リンクを作成';

  @override
  String get reportShareCopy => 'コピー';

  @override
  String get reportShareOpen => '開く';

  @override
  String get reportShareCopied => 'リンクをコピーしました';

  @override
  String get reportShareRevoke => '無効にする';

  @override
  String get reportShareRevoked => 'リンクを無効にしました';

  @override
  String get reportShareRevokeTitle => 'このリンクを無効にしますか?';

  @override
  String get reportShareRevokeBody => 'このリンクでは記録を見られなくなります。';

  @override
  String reportShareStatus(String date, int count) {
    return '$dateまで・$count回閲覧';
  }

  @override
  String get cgmLinkTitle => 'リブレ連携';

  @override
  String get cgmLinkHintOff => 'FreeStyle Libreの血糖値を自動で受け取ります';

  @override
  String cgmLinkHintOn(String time) {
    return '連携中 · $time';
  }

  @override
  String get cgmScreenTitle => 'リブレ連携';

  @override
  String get cgmIntroTitle => 'リブレの血糖値をメティに自動で取り込みます';

  @override
  String get cgmIntroBody =>
      'LibreLinkがLibreLinkUpで共有する血糖値を、メティが5分ごとに受け取ります。家族みんなが同じグラフを見られます。';

  @override
  String get cgmStep1Title => 'LibreLinkで共有する';

  @override
  String get cgmStep1Body =>
      'センサーを読み取るスマホのLibreLinkメニューで「接続アプリ」>LibreLinkUpを選び、メティに連携するメールアドレスを招待します。';

  @override
  String get cgmStep2Title => 'LibreLinkUpで招待を受ける';

  @override
  String get cgmStep2Body =>
      'LibreLinkUpアプリをインストールし、そのメールで登録して招待を承認します。利用規約への同意もアプリで済ませてください。';

  @override
  String get cgmStep3Title => 'メティでログインする';

  @override
  String get cgmStep3Body => '下にLibreLinkUpのメールアドレスとパスワードを入力すると連携されます。';

  @override
  String get cgmEmail => 'LibreLinkUpのメールアドレス';

  @override
  String get cgmPassword => 'LibreLinkUpのパスワード';

  @override
  String get cgmConsent =>
      'メティはAbbottとは関係のないアプリです。リブレの血糖値は管理の参考用で、インスリン量などの治療の判断は獣医師と相談してください。連携すると、メティのサーバーがLibreLinkUpにログインして血糖値を受け取ります。パスワードは保存しません。';

  @override
  String get cgmConsentCheck => '内容を確認しました';

  @override
  String get cgmConnect => '連携する';

  @override
  String cgmConnected(int count) {
    return '連携しました。血糖値を$count件受け取りました';
  }

  @override
  String get cgmChooseTitle => 'どのリブレを連携しますか?';

  @override
  String get cgmChooseHint => 'このLibreLinkUpアカウントには複数の人が共有しています';

  @override
  String get cgmStatusActive => '連携中';

  @override
  String get cgmStatusReauth => '再連携が必要です';

  @override
  String get cgmStatusError => '一時的に受け取れません';

  @override
  String get cgmReauthHint =>
      'LibreLinkUpのログインが期限切れです。メールアドレスとパスワードをもう一度入力してください。';

  @override
  String get cgmErrorHint => 'LibreLinkUpから受け取れませんでした。5分後にもう一度試します。';

  @override
  String cgmSharedBy(String name) {
    return '$nameさんが共有中';
  }

  @override
  String cgmAccount(String account) {
    return 'アカウント $account';
  }

  @override
  String cgmLastSynced(String time) {
    return '最後に受け取った時刻 $time';
  }

  @override
  String get cgmSyncNow => '今すぐ受け取る';

  @override
  String cgmSynced(int count) {
    return '新しい血糖値を$count件受け取りました';
  }

  @override
  String get cgmDisconnect => '連携を解除';

  @override
  String get cgmDisconnectConfirm => 'リブレ連携を解除しますか?受け取った血糖値は残ります。';

  @override
  String get cgmErrInvalidCredentials =>
      'メールアドレスまたはパスワードが違います。LibreLinkUpにログインするときの情報を入力してください。';

  @override
  String get cgmErrAcceptTerms => 'LibreLinkUpアプリで利用規約に同意してから、もう一度お試しください。';

  @override
  String get cgmErrVerifyEmail => 'LibreLinkUpの登録メールで認証を済ませてから、もう一度お試しください。';

  @override
  String get cgmErrNoShared =>
      'このアカウントに共有されたリブレがありません。LibreLinkUpで招待を承認したか確認してください。';

  @override
  String get cgmErrRateLimited => 'リクエストが多すぎます。しばらくしてからお試しください。';

  @override
  String get cgmErrUnavailable => 'LibreLinkUpに接続できませんでした。しばらくしてからお試しください。';

  @override
  String get cgmImportTitle => 'LibreViewファイルを取り込む';

  @override
  String get cgmImportHint =>
      'LibreViewのウェブサイトでダウンロードした血糖値CSVで、過去の記録をまとめて追加します。';

  @override
  String get cgmImportPick => 'ファイルを選ぶ';

  @override
  String cgmImportConfirm(int count, String from, String to) {
    return '$fromから$toまでの血糖値$count件を取り込みますか?';
  }

  @override
  String get cgmImportAction => '取り込む';

  @override
  String cgmImportDone(int count) {
    return '血糖値を$count件取り込みました';
  }

  @override
  String get cgmImportBadFile =>
      'LibreViewの血糖値ファイルではありません。LibreViewでダウンロードしたCSVを選んでください。';

  @override
  String get cgmImportEmpty => '取り込む血糖値がありません。';

  @override
  String cgmCardLabel(String time) {
    return 'リブレ · $time';
  }

  @override
  String get cgmLast12h => '直近12時間';

  @override
  String get cgmTrend1 => '急速に下降中';

  @override
  String get cgmTrend2 => '下降中';

  @override
  String get cgmTrend3 => '安定';

  @override
  String get cgmTrend4 => '上昇中';

  @override
  String get cgmTrend5 => '急速に上昇中';

  @override
  String get legendCgm => 'リブレ';

  @override
  String tirFromCgm(int count) {
    return 'リブレ$count件';
  }

  @override
  String get reportCgmTitle => 'リブレ連続血糖';

  @override
  String reportCgmLine(int tir, int avg, int low, int high, int count) {
    return '範囲内 $tir% · 平均 $avg mg/dL · 最低 $low · 最高 $high · $count件';
  }

  @override
  String get reportCgmHint => '線はリブレの15分ごとの値、点は手動の測定値です。';
}
