import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('ko'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ko, this message translates to:
  /// **'메티'**
  String get appTitle;

  /// No description provided for @commonSave.
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get commonSave;

  /// No description provided for @commonSaveCount.
  ///
  /// In ko, this message translates to:
  /// **'{count}건 저장'**
  String commonSaveCount(int count);

  /// No description provided for @commonCancel.
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In ko, this message translates to:
  /// **'닫기'**
  String get commonClose;

  /// No description provided for @commonEdit.
  ///
  /// In ko, this message translates to:
  /// **'수정'**
  String get commonEdit;

  /// No description provided for @commonDelete.
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get commonDelete;

  /// No description provided for @commonConfirm.
  ///
  /// In ko, this message translates to:
  /// **'확인'**
  String get commonConfirm;

  /// No description provided for @commonRetry.
  ///
  /// In ko, this message translates to:
  /// **'다시 시도'**
  String get commonRetry;

  /// No description provided for @commonSettings.
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get commonSettings;

  /// No description provided for @commonUnset.
  ///
  /// In ko, this message translates to:
  /// **'미설정'**
  String get commonUnset;

  /// No description provided for @commonAdd.
  ///
  /// In ko, this message translates to:
  /// **'추가'**
  String get commonAdd;

  /// No description provided for @commonMe.
  ///
  /// In ko, this message translates to:
  /// **'나'**
  String get commonMe;

  /// No description provided for @commonFamily.
  ///
  /// In ko, this message translates to:
  /// **'가족'**
  String get commonFamily;

  /// No description provided for @commonNetworkError.
  ///
  /// In ko, this message translates to:
  /// **'저장하지 못했어요. 네트워크를 확인하고 다시 시도해 주세요.'**
  String get commonNetworkError;

  /// No description provided for @commonLoadError.
  ///
  /// In ko, this message translates to:
  /// **'데이터를 불러오지 못했습니다.'**
  String get commonLoadError;

  /// No description provided for @navHome.
  ///
  /// In ko, this message translates to:
  /// **'홈'**
  String get navHome;

  /// No description provided for @navTrends.
  ///
  /// In ko, this message translates to:
  /// **'추이'**
  String get navTrends;

  /// No description provided for @navCoach.
  ///
  /// In ko, this message translates to:
  /// **'AI 코치'**
  String get navCoach;

  /// No description provided for @navBook.
  ///
  /// In ko, this message translates to:
  /// **'건강수첩'**
  String get navBook;

  /// No description provided for @navHealth.
  ///
  /// In ko, this message translates to:
  /// **'건강'**
  String get navHealth;

  /// No description provided for @navCommunity.
  ///
  /// In ko, this message translates to:
  /// **'커뮤니티'**
  String get navCommunity;

  /// No description provided for @healthSegSummary.
  ///
  /// In ko, this message translates to:
  /// **'요약'**
  String get healthSegSummary;

  /// No description provided for @navAddRecord.
  ///
  /// In ko, this message translates to:
  /// **'기록 추가'**
  String get navAddRecord;

  /// No description provided for @needPetFirstForRecord.
  ///
  /// In ko, this message translates to:
  /// **'기록을 추가하려면 먼저 반려동물을 등록해주세요.'**
  String get needPetFirstForRecord;

  /// No description provided for @switchPet.
  ///
  /// In ko, this message translates to:
  /// **'반려동물 바꾸기'**
  String get switchPet;

  /// No description provided for @unitMgdl.
  ///
  /// In ko, this message translates to:
  /// **'mg/dL'**
  String get unitMgdl;

  /// No description provided for @unitIu.
  ///
  /// In ko, this message translates to:
  /// **'IU'**
  String get unitIu;

  /// No description provided for @unitG.
  ///
  /// In ko, this message translates to:
  /// **'g'**
  String get unitG;

  /// No description provided for @unitKg.
  ///
  /// In ko, this message translates to:
  /// **'kg'**
  String get unitKg;

  /// No description provided for @speciesDog.
  ///
  /// In ko, this message translates to:
  /// **'강아지'**
  String get speciesDog;

  /// No description provided for @speciesCat.
  ///
  /// In ko, this message translates to:
  /// **'고양이'**
  String get speciesCat;

  /// No description provided for @glucoseHypo.
  ///
  /// In ko, this message translates to:
  /// **'저혈당'**
  String get glucoseHypo;

  /// No description provided for @glucoseLow.
  ///
  /// In ko, this message translates to:
  /// **'낮음'**
  String get glucoseLow;

  /// No description provided for @glucoseInRange.
  ///
  /// In ko, this message translates to:
  /// **'목표 범위'**
  String get glucoseInRange;

  /// No description provided for @glucoseHigh.
  ///
  /// In ko, this message translates to:
  /// **'높음'**
  String get glucoseHigh;

  /// No description provided for @glucoseVeryHigh.
  ///
  /// In ko, this message translates to:
  /// **'매우 높음'**
  String get glucoseVeryHigh;

  /// No description provided for @glucoseTypePreMeal.
  ///
  /// In ko, this message translates to:
  /// **'식전'**
  String get glucoseTypePreMeal;

  /// No description provided for @glucoseTypePostMeal.
  ///
  /// In ko, this message translates to:
  /// **'식후'**
  String get glucoseTypePostMeal;

  /// No description provided for @glucoseTypeFasting.
  ///
  /// In ko, this message translates to:
  /// **'공복'**
  String get glucoseTypeFasting;

  /// No description provided for @glucoseTypeNadir.
  ///
  /// In ko, this message translates to:
  /// **'nadir'**
  String get glucoseTypeNadir;

  /// No description provided for @glucoseTypeSpot.
  ///
  /// In ko, this message translates to:
  /// **'임의'**
  String get glucoseTypeSpot;

  /// No description provided for @foodWet.
  ///
  /// In ko, this message translates to:
  /// **'습식'**
  String get foodWet;

  /// No description provided for @foodDry.
  ///
  /// In ko, this message translates to:
  /// **'건식'**
  String get foodDry;

  /// No description provided for @foodRaw.
  ///
  /// In ko, this message translates to:
  /// **'생식'**
  String get foodRaw;

  /// No description provided for @foodMixed.
  ///
  /// In ko, this message translates to:
  /// **'혼합'**
  String get foodMixed;

  /// No description provided for @foodGeneric.
  ///
  /// In ko, this message translates to:
  /// **'사료'**
  String get foodGeneric;

  /// No description provided for @appetiteGood.
  ///
  /// In ko, this message translates to:
  /// **'잘 먹음'**
  String get appetiteGood;

  /// No description provided for @appetitePartial.
  ///
  /// In ko, this message translates to:
  /// **'조금 남김'**
  String get appetitePartial;

  /// No description provided for @appetiteNone.
  ///
  /// In ko, this message translates to:
  /// **'안 먹음'**
  String get appetiteNone;

  /// No description provided for @appetitePoor.
  ///
  /// In ko, this message translates to:
  /// **'식욕 저하'**
  String get appetitePoor;

  /// No description provided for @injectionGiven.
  ///
  /// In ko, this message translates to:
  /// **'투여 완료'**
  String get injectionGiven;

  /// No description provided for @injectionPartial.
  ///
  /// In ko, this message translates to:
  /// **'일부 투여'**
  String get injectionPartial;

  /// No description provided for @injectionSkipped.
  ///
  /// In ko, this message translates to:
  /// **'생략'**
  String get injectionSkipped;

  /// No description provided for @obsDrinkMore.
  ///
  /// In ko, this message translates to:
  /// **'물 많이 마심'**
  String get obsDrinkMore;

  /// No description provided for @obsDrinkLess.
  ///
  /// In ko, this message translates to:
  /// **'물 적게 마심'**
  String get obsDrinkLess;

  /// No description provided for @obsUrinateMore.
  ///
  /// In ko, this message translates to:
  /// **'소변 많음'**
  String get obsUrinateMore;

  /// No description provided for @obsUrinateLess.
  ///
  /// In ko, this message translates to:
  /// **'소변 적음'**
  String get obsUrinateLess;

  /// No description provided for @obsNoAppetite.
  ///
  /// In ko, this message translates to:
  /// **'식욕 없음'**
  String get obsNoAppetite;

  /// No description provided for @obsVomit.
  ///
  /// In ko, this message translates to:
  /// **'구토'**
  String get obsVomit;

  /// No description provided for @obsVomitCount.
  ///
  /// In ko, this message translates to:
  /// **'구토 {count}회'**
  String obsVomitCount(int count);

  /// No description provided for @obsDiarrhea.
  ///
  /// In ko, this message translates to:
  /// **'설사'**
  String get obsDiarrhea;

  /// No description provided for @obsConstipation.
  ///
  /// In ko, this message translates to:
  /// **'변비'**
  String get obsConstipation;

  /// No description provided for @obsLethargy.
  ///
  /// In ko, this message translates to:
  /// **'무기력'**
  String get obsLethargy;

  /// No description provided for @obsWalkMore.
  ///
  /// In ko, this message translates to:
  /// **'산책 평소보다 많음'**
  String get obsWalkMore;

  /// No description provided for @obsWalkLess.
  ///
  /// In ko, this message translates to:
  /// **'산책 평소보다 적음'**
  String get obsWalkLess;

  /// No description provided for @obsEyeCloudy.
  ///
  /// In ko, this message translates to:
  /// **'눈 혼탁·시야 이상'**
  String get obsEyeCloudy;

  /// No description provided for @obsLitterLarge.
  ///
  /// In ko, this message translates to:
  /// **'화장실 덩어리 큼'**
  String get obsLitterLarge;

  /// No description provided for @obsHindGait.
  ///
  /// In ko, this message translates to:
  /// **'뒷다리 걸음 이상'**
  String get obsHindGait;

  /// 문장 주어로 쓰는 '나'
  ///
  /// In ko, this message translates to:
  /// **'내가'**
  String get writerSubjectMe;

  /// 문장 주어로 쓰는 가족 이름. 한국어 조사는 코드에서 붙인다
  ///
  /// In ko, this message translates to:
  /// **'{name}'**
  String writerSubjectOther(String name);

  /// No description provided for @tlInsulin.
  ///
  /// In ko, this message translates to:
  /// **'인슐린 {dose} IU'**
  String tlInsulin(String dose);

  /// No description provided for @tlInsulinPartial.
  ///
  /// In ko, this message translates to:
  /// **'인슐린 일부 {dose} IU'**
  String tlInsulinPartial(String dose);

  /// No description provided for @tlInsulinSkipped.
  ///
  /// In ko, this message translates to:
  /// **'인슐린 생략'**
  String get tlInsulinSkipped;

  /// No description provided for @tlGlucose.
  ///
  /// In ko, this message translates to:
  /// **'혈당 {value}'**
  String tlGlucose(int value);

  /// No description provided for @tlFoodAmount.
  ///
  /// In ko, this message translates to:
  /// **'사료 {grams} g'**
  String tlFoodAmount(String grams);

  /// No description provided for @tlWeight.
  ///
  /// In ko, this message translates to:
  /// **'체중 {kg} kg'**
  String tlWeight(String kg);

  /// No description provided for @tlEmptyFiltered.
  ///
  /// In ko, this message translates to:
  /// **'이 조건의 기록이 없습니다.'**
  String get tlEmptyFiltered;

  /// No description provided for @tlToday.
  ///
  /// In ko, this message translates to:
  /// **'오늘'**
  String get tlToday;

  /// No description provided for @tlHypoCount.
  ///
  /// In ko, this message translates to:
  /// **'저혈당 {count}회'**
  String tlHypoCount(int count);

  /// No description provided for @tlDoses.
  ///
  /// In ko, this message translates to:
  /// **'투여 {given}/{planned}'**
  String tlDoses(int given, int planned);

  /// No description provided for @tlSkippedCount.
  ///
  /// In ko, this message translates to:
  /// **'생략 {count}'**
  String tlSkippedCount(int count);

  /// No description provided for @tlGlucoseSingle.
  ///
  /// In ko, this message translates to:
  /// **'혈당 {value}'**
  String tlGlucoseSingle(int value);

  /// No description provided for @tlGlucoseAverage.
  ///
  /// In ko, this message translates to:
  /// **'혈당 평균 {value}'**
  String tlGlucoseAverage(int value);

  /// No description provided for @todayDiagnosisDay.
  ///
  /// In ko, this message translates to:
  /// **'진단 {days}일째'**
  String todayDiagnosisDay(int days);

  /// No description provided for @remainingSoon.
  ///
  /// In ko, this message translates to:
  /// **'곧'**
  String get remainingSoon;

  /// No description provided for @remainingMinutes.
  ///
  /// In ko, this message translates to:
  /// **'{m}분 후'**
  String remainingMinutes(int m);

  /// No description provided for @remainingHours.
  ///
  /// In ko, this message translates to:
  /// **'{h}시간 후'**
  String remainingHours(int h);

  /// No description provided for @remainingHoursMinutes.
  ///
  /// In ko, this message translates to:
  /// **'{h}시간 {m}분 후'**
  String remainingHoursMinutes(int h, int m);

  /// No description provided for @slotMorning.
  ///
  /// In ko, this message translates to:
  /// **'아침'**
  String get slotMorning;

  /// No description provided for @slotMidday.
  ///
  /// In ko, this message translates to:
  /// **'낮'**
  String get slotMidday;

  /// No description provided for @slotEvening.
  ///
  /// In ko, this message translates to:
  /// **'저녁'**
  String get slotEvening;

  /// No description provided for @hypoCardTitle.
  ///
  /// In ko, this message translates to:
  /// **'저혈당 {value} · {time}'**
  String hypoCardTitle(int value, String time);

  /// No description provided for @hypoCardSteps.
  ///
  /// In ko, this message translates to:
  /// **'1. 기운이 없거나 떨면 꿀·시럽을 잇몸에 바르세요.\n2. 15분 뒤 다시 재고, 경련·의식 저하가 있으면 바로 병원으로 가세요.\n3. 다음 인슐린은 수의사와 상의하기 전까지 투여하지 마세요.'**
  String get hypoCardSteps;

  /// No description provided for @hypoCardVet.
  ///
  /// In ko, this message translates to:
  /// **'병원: {name}'**
  String hypoCardVet(String name);

  /// No description provided for @setupPlanTitle.
  ///
  /// In ko, this message translates to:
  /// **'투여 시간을 정해 주세요'**
  String get setupPlanTitle;

  /// No description provided for @setupPlanBody.
  ///
  /// In ko, this message translates to:
  /// **'정해 두면 다음 투여까지 남은 시간과 가족의 투여 현황을 보여 드리고, 같은 회차에 두 번 투여하지 않도록 막아 드려요.'**
  String get setupPlanBody;

  /// No description provided for @setupPlanButton.
  ///
  /// In ko, this message translates to:
  /// **'관리 계획 설정'**
  String get setupPlanButton;

  /// No description provided for @doseDueNow.
  ///
  /// In ko, this message translates to:
  /// **'지금 투여할 시간'**
  String get doseDueNow;

  /// No description provided for @doseNext.
  ///
  /// In ko, this message translates to:
  /// **'다음 투여'**
  String get doseNext;

  /// No description provided for @doseSlotLabel.
  ///
  /// In ko, this message translates to:
  /// **'{slot} 회차'**
  String doseSlotLabel(String slot);

  /// No description provided for @doseNoneToday.
  ///
  /// In ko, this message translates to:
  /// **'오늘 아직 투여 기록이 없어요'**
  String get doseNoneToday;

  /// No description provided for @doseMissedSlot.
  ///
  /// In ko, this message translates to:
  /// **'{slot} {time} 회차 기록이 없어요'**
  String doseMissedSlot(String slot, String time);

  /// No description provided for @doseRecordButton.
  ///
  /// In ko, this message translates to:
  /// **'투여 기록하기'**
  String get doseRecordButton;

  /// No description provided for @doseGivenBy.
  ///
  /// In ko, this message translates to:
  /// **'{slot} {who} {time}에 {dose} IU 투여 완료'**
  String doseGivenBy(String slot, String who, String time, String dose);

  /// No description provided for @latestGlucoseLabel.
  ///
  /// In ko, this message translates to:
  /// **'최신 혈당 · {time}'**
  String latestGlucoseLabel(String time);

  /// No description provided for @glucoseVsYesterday.
  ///
  /// In ko, this message translates to:
  /// **'어제 이맘때보다 {delta}'**
  String glucoseVsYesterday(String delta);

  /// No description provided for @last48h.
  ///
  /// In ko, this message translates to:
  /// **'최근 48시간'**
  String get last48h;

  /// No description provided for @otherPetNextDose.
  ///
  /// In ko, this message translates to:
  /// **'다음 투여 {time} · {remaining}'**
  String otherPetNextDose(String time, String remaining);

  /// No description provided for @todayRecords.
  ///
  /// In ko, this message translates to:
  /// **'오늘 기록'**
  String get todayRecords;

  /// No description provided for @todayGlucoseCount.
  ///
  /// In ko, this message translates to:
  /// **'혈당 {count}회'**
  String todayGlucoseCount(int count);

  /// No description provided for @todayEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 오늘 기록이 없어요'**
  String get todayEmpty;

  /// No description provided for @viewPastRecords.
  ///
  /// In ko, this message translates to:
  /// **'지난 기록 보기'**
  String get viewPastRecords;

  /// No description provided for @weightLabel.
  ///
  /// In ko, this message translates to:
  /// **'체중'**
  String get weightLabel;

  /// No description provided for @weightMeasuredOn.
  ///
  /// In ko, this message translates to:
  /// **'{date} 측정'**
  String weightMeasuredOn(String date);

  /// No description provided for @weightChangeSince.
  ///
  /// In ko, this message translates to:
  /// **'{date} 대비 {pct}'**
  String weightChangeSince(String date, String pct);

  /// No description provided for @noPetTitle.
  ///
  /// In ko, this message translates to:
  /// **'아직 등록된 반려동물이 없어요'**
  String get noPetTitle;

  /// No description provided for @noPetBody.
  ///
  /// In ko, this message translates to:
  /// **'강아지, 고양이 모두 등록할 수 있어요.\n건강수첩에서 우리 아이를 등록해 주세요.'**
  String get noPetBody;

  /// No description provided for @noPetButton.
  ///
  /// In ko, this message translates to:
  /// **'반려동물 등록하기'**
  String get noPetButton;

  /// No description provided for @kindAll.
  ///
  /// In ko, this message translates to:
  /// **'전체'**
  String get kindAll;

  /// No description provided for @kindGlucose.
  ///
  /// In ko, this message translates to:
  /// **'혈당'**
  String get kindGlucose;

  /// No description provided for @kindInsulin.
  ///
  /// In ko, this message translates to:
  /// **'인슐린'**
  String get kindInsulin;

  /// No description provided for @kindMeal.
  ///
  /// In ko, this message translates to:
  /// **'식사'**
  String get kindMeal;

  /// No description provided for @kindWeight.
  ///
  /// In ko, this message translates to:
  /// **'체중'**
  String get kindWeight;

  /// No description provided for @kindObservation.
  ///
  /// In ko, this message translates to:
  /// **'관찰'**
  String get kindObservation;

  /// No description provided for @trendsAddPetFirst.
  ///
  /// In ko, this message translates to:
  /// **'반려동물을 먼저 등록해 주세요.'**
  String get trendsAddPetFirst;

  /// No description provided for @trendsTarget.
  ///
  /// In ko, this message translates to:
  /// **'목표 {min}–{max}'**
  String trendsTarget(int min, int max);

  /// No description provided for @trendsNoGlucose.
  ///
  /// In ko, this message translates to:
  /// **'이 기간에 혈당 기록이 없어요'**
  String get trendsNoGlucose;

  /// No description provided for @trendsRecords.
  ///
  /// In ko, this message translates to:
  /// **'기록'**
  String get trendsRecords;

  /// No description provided for @periodDays.
  ///
  /// In ko, this message translates to:
  /// **'{days}일'**
  String periodDays(int days);

  /// No description provided for @legendTarget.
  ///
  /// In ko, this message translates to:
  /// **'목표 범위'**
  String get legendTarget;

  /// No description provided for @legendReading.
  ///
  /// In ko, this message translates to:
  /// **'측정값'**
  String get legendReading;

  /// No description provided for @legendHypo.
  ///
  /// In ko, this message translates to:
  /// **'저혈당'**
  String get legendHypo;

  /// No description provided for @legendDose.
  ///
  /// In ko, this message translates to:
  /// **'투여'**
  String get legendDose;

  /// No description provided for @legendSkipped.
  ///
  /// In ko, this message translates to:
  /// **'생략'**
  String get legendSkipped;

  /// No description provided for @tirTitle.
  ///
  /// In ko, this message translates to:
  /// **'목표 범위 내 비율'**
  String get tirTitle;

  /// No description provided for @tirReadings.
  ///
  /// In ko, this message translates to:
  /// **'측정 {count}회'**
  String tirReadings(int count);

  /// No description provided for @summaryTitle.
  ///
  /// In ko, this message translates to:
  /// **'요약'**
  String get summaryTitle;

  /// No description provided for @summaryComparedTo.
  ///
  /// In ko, this message translates to:
  /// **'직전 {days}일과 비교'**
  String summaryComparedTo(int days);

  /// No description provided for @summaryAverage.
  ///
  /// In ko, this message translates to:
  /// **'평균'**
  String get summaryAverage;

  /// No description provided for @summaryLowest.
  ///
  /// In ko, this message translates to:
  /// **'최저'**
  String get summaryLowest;

  /// No description provided for @summaryHighest.
  ///
  /// In ko, this message translates to:
  /// **'최고'**
  String get summaryHighest;

  /// No description provided for @weightTrendTrailing.
  ///
  /// In ko, this message translates to:
  /// **'{kg} kg · {date} 대비 {pct}'**
  String weightTrendTrailing(String kg, String date, String pct);

  /// No description provided for @entryNothingToSave.
  ///
  /// In ko, this message translates to:
  /// **'저장할 내용을 입력해 주세요.'**
  String get entryNothingToSave;

  /// No description provided for @entryTitle.
  ///
  /// In ko, this message translates to:
  /// **'{name} 기록 추가'**
  String entryTitle(String name);

  /// No description provided for @entryEditTitle.
  ///
  /// In ko, this message translates to:
  /// **'{name} 기록 수정'**
  String entryEditTitle(String name);

  /// No description provided for @entryGlucoseOutOfRange.
  ///
  /// In ko, this message translates to:
  /// **'{min}~{max} 사이로 입력해 주세요'**
  String entryGlucoseOutOfRange(int min, int max);

  /// No description provided for @entryChangeTime.
  ///
  /// In ko, this message translates to:
  /// **'시각 변경'**
  String get entryChangeTime;

  /// No description provided for @entryGlucoseField.
  ///
  /// In ko, this message translates to:
  /// **'혈당'**
  String get entryGlucoseField;

  /// No description provided for @entryInsulinUnset.
  ///
  /// In ko, this message translates to:
  /// **'인슐린 미설정'**
  String get entryInsulinUnset;

  /// No description provided for @entryInsulinConcentration.
  ///
  /// In ko, this message translates to:
  /// **'인슐린 {value}'**
  String entryInsulinConcentration(String value);

  /// No description provided for @entrySyringe.
  ///
  /// In ko, this message translates to:
  /// **'주사기 {value}'**
  String entrySyringe(String value);

  /// No description provided for @entryPen.
  ///
  /// In ko, this message translates to:
  /// **'펜'**
  String get entryPen;

  /// No description provided for @entryMismatchTitle.
  ///
  /// In ko, this message translates to:
  /// **'인슐린과 주사기 눈금이 달라요'**
  String get entryMismatchTitle;

  /// No description provided for @entryMismatchBody.
  ///
  /// In ko, this message translates to:
  /// **'인슐린은 {insulin}인데 주사기는 {syringe}로 설정돼 있어요. 눈금대로 넣으면 실제 용량이 크게 달라집니다. 건강수첩의 관리 계획을 확인해 주세요.'**
  String entryMismatchBody(String insulin, String syringe);

  /// No description provided for @entryDoseField.
  ///
  /// In ko, this message translates to:
  /// **'투여량'**
  String get entryDoseField;

  /// No description provided for @entryNotes.
  ///
  /// In ko, this message translates to:
  /// **'메모'**
  String get entryNotes;

  /// No description provided for @dupTitle.
  ///
  /// In ko, this message translates to:
  /// **'이번 회차는 이미 투여됐어요'**
  String get dupTitle;

  /// No description provided for @dupBody.
  ///
  /// In ko, this message translates to:
  /// **'{who} {time}에 {dose} IU를 투여했다고 기록했어요. 한 번 더 투여하면 저혈당 위험이 있어요.'**
  String dupBody(String who, String time, String dose);

  /// No description provided for @dupAcknowledge.
  ///
  /// In ko, this message translates to:
  /// **'확인했어요. 별도 투여가 맞아서 기록할게요.'**
  String get dupAcknowledge;

  /// No description provided for @insulinCaninsulin.
  ///
  /// In ko, this message translates to:
  /// **'캐닌슐린'**
  String get insulinCaninsulin;

  /// No description provided for @insulinLantus.
  ///
  /// In ko, this message translates to:
  /// **'란투스'**
  String get insulinLantus;

  /// No description provided for @insulinLevemir.
  ///
  /// In ko, this message translates to:
  /// **'레베미어'**
  String get insulinLevemir;

  /// No description provided for @insulinProZinc.
  ///
  /// In ko, this message translates to:
  /// **'프로징크'**
  String get insulinProZinc;

  /// No description provided for @insulinNph.
  ///
  /// In ko, this message translates to:
  /// **'휴물린N/노볼린N'**
  String get insulinNph;

  /// No description provided for @insulinTresiba.
  ///
  /// In ko, this message translates to:
  /// **'트레시바'**
  String get insulinTresiba;

  /// No description provided for @insulinToujeo.
  ///
  /// In ko, this message translates to:
  /// **'투제오'**
  String get insulinToujeo;

  /// No description provided for @insulinOther.
  ///
  /// In ko, this message translates to:
  /// **'기타'**
  String get insulinOther;

  /// No description provided for @bookAddPet.
  ///
  /// In ko, this message translates to:
  /// **'반려동물 등록하기'**
  String get bookAddPet;

  /// No description provided for @bookManagePets.
  ///
  /// In ko, this message translates to:
  /// **'반려동물 관리'**
  String get bookManagePets;

  /// No description provided for @bookAddPetHint.
  ///
  /// In ko, this message translates to:
  /// **'강아지, 고양이 모두 등록할 수 있어요'**
  String get bookAddPetHint;

  /// No description provided for @bookManagePetsHint.
  ///
  /// In ko, this message translates to:
  /// **'등록 · 정보 수정 · 삭제 · 초대 코드'**
  String get bookManagePetsHint;

  /// No description provided for @sexMale.
  ///
  /// In ko, this message translates to:
  /// **'수컷'**
  String get sexMale;

  /// No description provided for @sexFemale.
  ///
  /// In ko, this message translates to:
  /// **'암컷'**
  String get sexFemale;

  /// No description provided for @sexMaleNeutered.
  ///
  /// In ko, this message translates to:
  /// **'수컷(중성화)'**
  String get sexMaleNeutered;

  /// No description provided for @sexFemaleSpayed.
  ///
  /// In ko, this message translates to:
  /// **'암컷(중성화)'**
  String get sexFemaleSpayed;

  /// No description provided for @ageYears.
  ///
  /// In ko, this message translates to:
  /// **'{years}살'**
  String ageYears(int years);

  /// No description provided for @diagnosedOn.
  ///
  /// In ko, this message translates to:
  /// **'{date} 진단'**
  String diagnosedOn(String date);

  /// No description provided for @planTitle.
  ///
  /// In ko, this message translates to:
  /// **'당뇨 관리 계획'**
  String get planTitle;

  /// No description provided for @planInsulin.
  ///
  /// In ko, this message translates to:
  /// **'인슐린'**
  String get planInsulin;

  /// No description provided for @planDoseTimes.
  ///
  /// In ko, this message translates to:
  /// **'용량 · 시각'**
  String get planDoseTimes;

  /// No description provided for @planTimesUnset.
  ///
  /// In ko, this message translates to:
  /// **'투여 시각 미설정'**
  String get planTimesUnset;

  /// No description provided for @planSyringe.
  ///
  /// In ko, this message translates to:
  /// **'주사기'**
  String get planSyringe;

  /// No description provided for @planTarget.
  ///
  /// In ko, this message translates to:
  /// **'목표 혈당'**
  String get planTarget;

  /// No description provided for @planTargetValue.
  ///
  /// In ko, this message translates to:
  /// **'{min} – {max} · 저혈당 {hypo} 미만'**
  String planTargetValue(int min, int max, int hypo);

  /// No description provided for @planMeter.
  ///
  /// In ko, this message translates to:
  /// **'측정기'**
  String get planMeter;

  /// No description provided for @planFood.
  ///
  /// In ko, this message translates to:
  /// **'사료'**
  String get planFood;

  /// No description provided for @planVet.
  ///
  /// In ko, this message translates to:
  /// **'병원'**
  String get planVet;

  /// No description provided for @conditionTitle.
  ///
  /// In ko, this message translates to:
  /// **'질환 관리'**
  String get conditionTitle;

  /// No description provided for @conditionBody.
  ///
  /// In ko, this message translates to:
  /// **'{name}이(가) 당뇨 진단을 받았다면 관리 계획을 만들어 투여 시간, 혈당 목표, 가족 간 중복 투여 방지를 시작할 수 있어요.'**
  String conditionBody(String name);

  /// No description provided for @conditionStartDiabetes.
  ///
  /// In ko, this message translates to:
  /// **'당뇨 관리 시작'**
  String get conditionStartDiabetes;

  /// No description provided for @planSheetTitle.
  ///
  /// In ko, this message translates to:
  /// **'{name} 당뇨 관리 계획'**
  String planSheetTitle(String name);

  /// No description provided for @planErrRange.
  ///
  /// In ko, this message translates to:
  /// **'목표 범위를 확인해 주세요. 하한이 상한보다 작아야 해요.'**
  String get planErrRange;

  /// No description provided for @planErrHypo.
  ///
  /// In ko, this message translates to:
  /// **'저혈당 기준은 40–150 사이로 입력해 주세요.'**
  String get planErrHypo;

  /// No description provided for @planErrSave.
  ///
  /// In ko, this message translates to:
  /// **'저장하지 못했어요. 다시 시도해 주세요.'**
  String get planErrSave;

  /// No description provided for @planDosingTimes.
  ///
  /// In ko, this message translates to:
  /// **'투여 시각'**
  String get planDosingTimes;

  /// No description provided for @planAddTime.
  ///
  /// In ko, this message translates to:
  /// **'시각 추가'**
  String get planAddTime;

  /// No description provided for @planTwiceDaily.
  ///
  /// In ko, this message translates to:
  /// **'07:00 · 19:00 (하루 2회)'**
  String get planTwiceDaily;

  /// No description provided for @planInsulinType.
  ///
  /// In ko, this message translates to:
  /// **'종류'**
  String get planInsulinType;

  /// No description provided for @planInsulinName.
  ///
  /// In ko, this message translates to:
  /// **'인슐린 이름'**
  String get planInsulinName;

  /// No description provided for @planDosePerShot.
  ///
  /// In ko, this message translates to:
  /// **'1회 용량'**
  String get planDosePerShot;

  /// No description provided for @planConcentration.
  ///
  /// In ko, this message translates to:
  /// **'인슐린 농도'**
  String get planConcentration;

  /// No description provided for @planMismatch.
  ///
  /// In ko, this message translates to:
  /// **'인슐린({insulin})과 주사기({syringe}) 눈금이 달라요. 눈금대로 넣으면 실제 용량이 크게 달라집니다.'**
  String planMismatch(String insulin, String syringe);

  /// No description provided for @planLower.
  ///
  /// In ko, this message translates to:
  /// **'하한'**
  String get planLower;

  /// No description provided for @planUpper.
  ///
  /// In ko, this message translates to:
  /// **'상한'**
  String get planUpper;

  /// No description provided for @planHypoThreshold.
  ///
  /// In ko, this message translates to:
  /// **'저혈당 기준'**
  String get planHypoThreshold;

  /// No description provided for @planTargetHint.
  ///
  /// In ko, this message translates to:
  /// **'수의사가 정해 준 범위를 넣어 주세요. 기본값은 강아지 100–250, 고양이 100–300입니다.'**
  String get planTargetHint;

  /// No description provided for @planMeterFoodVet.
  ///
  /// In ko, this message translates to:
  /// **'측정기 · 사료 · 병원'**
  String get planMeterFoodVet;

  /// No description provided for @planMeterHint.
  ///
  /// In ko, this message translates to:
  /// **'혈당 측정기 (예: 알파트랙 3)'**
  String get planMeterHint;

  /// No description provided for @planDefaultWet.
  ///
  /// In ko, this message translates to:
  /// **'기본 습식 사료'**
  String get planDefaultWet;

  /// No description provided for @planDefaultDry.
  ///
  /// In ko, this message translates to:
  /// **'기본 건식 사료'**
  String get planDefaultDry;

  /// No description provided for @planVetClinic.
  ///
  /// In ko, this message translates to:
  /// **'다니는 병원'**
  String get planVetClinic;

  /// No description provided for @errUnknown.
  ///
  /// In ko, this message translates to:
  /// **'문제가 생겼어요. 잠시 후 다시 시도해 주세요.'**
  String get errUnknown;

  /// No description provided for @errGoogleToken.
  ///
  /// In ko, this message translates to:
  /// **'구글 ID 토큰을 찾을 수 없습니다. 다시 시도해주세요.'**
  String get errGoogleToken;

  /// No description provided for @errGoogleSignIn.
  ///
  /// In ko, this message translates to:
  /// **'구글 로그인에 실패했습니다. 다시 시도해주세요.'**
  String get errGoogleSignIn;

  /// No description provided for @errAppleToken.
  ///
  /// In ko, this message translates to:
  /// **'애플 ID 토큰을 찾을 수 없습니다.'**
  String get errAppleToken;

  /// No description provided for @errAppleSignIn.
  ///
  /// In ko, this message translates to:
  /// **'애플 로그인에 실패했습니다. 다시 시도해주세요.'**
  String get errAppleSignIn;

  /// No description provided for @errNotSignedIn.
  ///
  /// In ko, this message translates to:
  /// **'로그인이 필요합니다.'**
  String get errNotSignedIn;

  /// No description provided for @errDeleteAccount.
  ///
  /// In ko, this message translates to:
  /// **'회원탈퇴에 실패했습니다. 데이터를 다시 확인해주세요.'**
  String get errDeleteAccount;

  /// No description provided for @errInviteCreate.
  ///
  /// In ko, this message translates to:
  /// **'초대 코드를 생성할 수 없습니다. 네트워크를 확인해주세요.'**
  String get errInviteCreate;

  /// No description provided for @errInviteInvalid.
  ///
  /// In ko, this message translates to:
  /// **'유효하지 않은 초대 코드입니다.'**
  String get errInviteInvalid;

  /// No description provided for @errInviteExpired.
  ///
  /// In ko, this message translates to:
  /// **'만료된 초대 코드입니다.'**
  String get errInviteExpired;

  /// No description provided for @errInviteAlreadyJoined.
  ///
  /// In ko, this message translates to:
  /// **'이미 연결된 가족입니다.'**
  String get errInviteAlreadyJoined;

  /// No description provided for @errJoinFailed.
  ///
  /// In ko, this message translates to:
  /// **'가족 참여에 실패했습니다. 네트워크를 확인해주세요.'**
  String get errJoinFailed;

  /// No description provided for @errRecordNotFound.
  ///
  /// In ko, this message translates to:
  /// **'기록을 찾을 수 없거나 삭제할 권한이 없습니다.'**
  String get errRecordNotFound;

  /// No description provided for @errSaveFailed.
  ///
  /// In ko, this message translates to:
  /// **'저장에 실패했습니다.'**
  String get errSaveFailed;

  /// No description provided for @petDeleteTitle.
  ///
  /// In ko, this message translates to:
  /// **'반려동물 삭제'**
  String get petDeleteTitle;

  /// No description provided for @petLeaveTitle.
  ///
  /// In ko, this message translates to:
  /// **'가족 나가기'**
  String get petLeaveTitle;

  /// No description provided for @petDeleteBody.
  ///
  /// In ko, this message translates to:
  /// **'{name}의 모든 데이터를 정말 삭제하시겠습니까? 이 작업은 되돌릴 수 없습니다.'**
  String petDeleteBody(String name);

  /// No description provided for @petLeaveBody.
  ///
  /// In ko, this message translates to:
  /// **'{name}의 가족 공간에서 나가시겠습니까?'**
  String petLeaveBody(String name);

  /// No description provided for @petDeleted.
  ///
  /// In ko, this message translates to:
  /// **'삭제되었습니다.'**
  String get petDeleted;

  /// No description provided for @petLeft.
  ///
  /// In ko, this message translates to:
  /// **'가족에서 나왔습니다.'**
  String get petLeft;

  /// No description provided for @petLeave.
  ///
  /// In ko, this message translates to:
  /// **'나가기'**
  String get petLeave;

  /// No description provided for @petManageTitle.
  ///
  /// In ko, this message translates to:
  /// **'반려동물 관리'**
  String get petManageTitle;

  /// No description provided for @petAddTooltip.
  ///
  /// In ko, this message translates to:
  /// **'새 반려동물 등록'**
  String get petAddTooltip;

  /// No description provided for @petNewTitle.
  ///
  /// In ko, this message translates to:
  /// **'새로운 반려동물 등록'**
  String get petNewTitle;

  /// No description provided for @petBasicInfo.
  ///
  /// In ko, this message translates to:
  /// **'기본 정보'**
  String get petBasicInfo;

  /// No description provided for @petName.
  ///
  /// In ko, this message translates to:
  /// **'이름'**
  String get petName;

  /// No description provided for @petNameRequired.
  ///
  /// In ko, this message translates to:
  /// **'이름을 입력하세요'**
  String get petNameRequired;

  /// No description provided for @petSpecies.
  ///
  /// In ko, this message translates to:
  /// **'종류'**
  String get petSpecies;

  /// No description provided for @petSex.
  ///
  /// In ko, this message translates to:
  /// **'성별'**
  String get petSex;

  /// No description provided for @petBreedOptional.
  ///
  /// In ko, this message translates to:
  /// **'품종 (선택)'**
  String get petBreedOptional;

  /// No description provided for @petNeutered.
  ///
  /// In ko, this message translates to:
  /// **'중성화 완료'**
  String get petNeutered;

  /// No description provided for @petHealthInfo.
  ///
  /// In ko, this message translates to:
  /// **'건강 및 관리 정보'**
  String get petHealthInfo;

  /// No description provided for @petWeightKg.
  ///
  /// In ko, this message translates to:
  /// **'체중 (kg)'**
  String get petWeightKg;

  /// No description provided for @petWeightInvalid.
  ///
  /// In ko, this message translates to:
  /// **'올바른 체중을 입력하세요 (0 초과, 150 이하)'**
  String get petWeightInvalid;

  /// No description provided for @petInsulinTypeOptional.
  ///
  /// In ko, this message translates to:
  /// **'인슐린 종류 (선택)'**
  String get petInsulinTypeOptional;

  /// No description provided for @petInsulinOther.
  ///
  /// In ko, this message translates to:
  /// **'기타 인슐린 직접 입력'**
  String get petInsulinOther;

  /// No description provided for @petInsulinUnits.
  ///
  /// In ko, this message translates to:
  /// **'단위 (IU)'**
  String get petInsulinUnits;

  /// No description provided for @petInsulinUnitsInvalid.
  ///
  /// In ko, this message translates to:
  /// **'올바른 단위(IU)를 입력하세요 (0 초과, 150 이하)'**
  String get petInsulinUnitsInvalid;

  /// No description provided for @petTargetGlucose.
  ///
  /// In ko, this message translates to:
  /// **'목표 혈당 설정'**
  String get petTargetGlucose;

  /// No description provided for @petSaveAndStart.
  ///
  /// In ko, this message translates to:
  /// **'저장하고 시작하기'**
  String get petSaveAndStart;

  /// No description provided for @roleOwner.
  ///
  /// In ko, this message translates to:
  /// **'보호자'**
  String get roleOwner;

  /// No description provided for @roleCoCaregiver.
  ///
  /// In ko, this message translates to:
  /// **'공동양육자'**
  String get roleCoCaregiver;

  /// No description provided for @breedUnknown.
  ///
  /// In ko, this message translates to:
  /// **'품종 모름'**
  String get breedUnknown;

  /// No description provided for @familySharing.
  ///
  /// In ko, this message translates to:
  /// **'가족 공유'**
  String get familySharing;

  /// No description provided for @inviteCreate.
  ///
  /// In ko, this message translates to:
  /// **'초대 코드 발급'**
  String get inviteCreate;

  /// No description provided for @inviteCodeTitle.
  ///
  /// In ko, this message translates to:
  /// **'초대 코드'**
  String get inviteCodeTitle;

  /// No description provided for @inviteCodeBody.
  ///
  /// In ko, this message translates to:
  /// **'아래 코드를 복사하여 가족에게 전달하세요.\n코드는 24시간 동안 유효합니다.'**
  String get inviteCodeBody;

  /// No description provided for @inviteCopy.
  ///
  /// In ko, this message translates to:
  /// **'복사하기'**
  String get inviteCopy;

  /// No description provided for @inviteCopied.
  ///
  /// In ko, this message translates to:
  /// **'초대 코드가 복사되었습니다.'**
  String get inviteCopied;

  /// No description provided for @familyJoinTitle.
  ///
  /// In ko, this message translates to:
  /// **'가족 참여하기'**
  String get familyJoinTitle;

  /// No description provided for @familyJoinPrompt.
  ///
  /// In ko, this message translates to:
  /// **'전달받은 6자리 초대 코드를 입력하세요.'**
  String get familyJoinPrompt;

  /// No description provided for @familyInviteCodeLabel.
  ///
  /// In ko, this message translates to:
  /// **'초대 코드'**
  String get familyInviteCodeLabel;

  /// No description provided for @familyCodeRequired.
  ///
  /// In ko, this message translates to:
  /// **'6자리 코드를 입력해주세요.'**
  String get familyCodeRequired;

  /// No description provided for @familyJoined.
  ///
  /// In ko, this message translates to:
  /// **'가족에 성공적으로 참여했습니다.'**
  String get familyJoined;

  /// No description provided for @familyJoin.
  ///
  /// In ko, this message translates to:
  /// **'참여'**
  String get familyJoin;

  /// No description provided for @familyTitle.
  ///
  /// In ko, this message translates to:
  /// **'가족 관리 (공동 양육자)'**
  String get familyTitle;

  /// No description provided for @familyIntro.
  ///
  /// In ko, this message translates to:
  /// **'반려동물 데이터를 가족과 함께 실시간으로 공유하고 관리하세요.'**
  String get familyIntro;

  /// No description provided for @familyInviteTitle.
  ///
  /// In ko, this message translates to:
  /// **'가족 초대하기'**
  String get familyInviteTitle;

  /// No description provided for @familyInviteBody.
  ///
  /// In ko, this message translates to:
  /// **'현재 선택된 반려동물({name})의 공간에 파트너를 초대합니다. 생성된 코드는 24시간 동안 유효합니다.'**
  String familyInviteBody(String name);

  /// No description provided for @familyGetCode.
  ///
  /// In ko, this message translates to:
  /// **'초대 코드 발급받기'**
  String get familyGetCode;

  /// No description provided for @familyJoinBody.
  ///
  /// In ko, this message translates to:
  /// **'가족에게 전달받은 6자리 초대 코드가 있다면 아래 버튼을 눌러 입력하세요.'**
  String get familyJoinBody;

  /// No description provided for @familyEnterCode.
  ///
  /// In ko, this message translates to:
  /// **'초대 코드 입력'**
  String get familyEnterCode;

  /// No description provided for @settingsAppInfo.
  ///
  /// In ko, this message translates to:
  /// **'앱 정보 및 설정'**
  String get settingsAppInfo;

  /// No description provided for @settingsVersion.
  ///
  /// In ko, this message translates to:
  /// **'버전 정보'**
  String get settingsVersion;

  /// No description provided for @settingsTerms.
  ///
  /// In ko, this message translates to:
  /// **'이용약관'**
  String get settingsTerms;

  /// No description provided for @settingsPrivacy.
  ///
  /// In ko, this message translates to:
  /// **'개인정보처리방침'**
  String get settingsPrivacy;

  /// No description provided for @settingsLicenses.
  ///
  /// In ko, this message translates to:
  /// **'오픈소스 라이선스'**
  String get settingsLicenses;

  /// No description provided for @settingsCannotOpenBrowser.
  ///
  /// In ko, this message translates to:
  /// **'웹 브라우저를 열 수 없습니다.'**
  String get settingsCannotOpenBrowser;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In ko, this message translates to:
  /// **'회원 탈퇴'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteAccountBody.
  ///
  /// In ko, this message translates to:
  /// **'정말로 Mettie 앱을 탈퇴하시겠습니까?\n기록된 모든 반려동물 데이터와 개인정보가 즉시 삭제되며 복구할 수 없습니다.'**
  String get settingsDeleteAccountBody;

  /// No description provided for @settingsDeleteAccountConfirm.
  ///
  /// In ko, this message translates to:
  /// **'탈퇴하기'**
  String get settingsDeleteAccountConfirm;

  /// No description provided for @accountInfo.
  ///
  /// In ko, this message translates to:
  /// **'계정 정보'**
  String get accountInfo;

  /// No description provided for @accountDefaultName.
  ///
  /// In ko, this message translates to:
  /// **'사용자'**
  String get accountDefaultName;

  /// No description provided for @accountSignOut.
  ///
  /// In ko, this message translates to:
  /// **'로그아웃'**
  String get accountSignOut;

  /// No description provided for @rowOther.
  ///
  /// In ko, this message translates to:
  /// **'기타'**
  String get rowOther;

  /// No description provided for @rowMorning.
  ///
  /// In ko, this message translates to:
  /// **'아침'**
  String get rowMorning;

  /// No description provided for @rowLunch.
  ///
  /// In ko, this message translates to:
  /// **'점심'**
  String get rowLunch;

  /// No description provided for @rowEvening.
  ///
  /// In ko, this message translates to:
  /// **'저녁'**
  String get rowEvening;

  /// No description provided for @rowNight.
  ///
  /// In ko, this message translates to:
  /// **'야간'**
  String get rowNight;

  /// No description provided for @rowPreMeal.
  ///
  /// In ko, this message translates to:
  /// **'{time} 식전'**
  String rowPreMeal(String time);

  /// No description provided for @rowPostMeal.
  ///
  /// In ko, this message translates to:
  /// **'{time} 식후'**
  String rowPostMeal(String time);

  /// No description provided for @rowFasting.
  ///
  /// In ko, this message translates to:
  /// **'공복'**
  String get rowFasting;

  /// No description provided for @rowNadir.
  ///
  /// In ko, this message translates to:
  /// **'최저 혈당(Nadir)'**
  String get rowNadir;

  /// No description provided for @rowInsulin.
  ///
  /// In ko, this message translates to:
  /// **'{time} 인슐린'**
  String rowInsulin(String time);

  /// No description provided for @rowMeal.
  ///
  /// In ko, this message translates to:
  /// **'{time} 식사'**
  String rowMeal(String time);

  /// No description provided for @rowDeleteTitle.
  ///
  /// In ko, this message translates to:
  /// **'기록 삭제'**
  String get rowDeleteTitle;

  /// No description provided for @rowDeleteBody.
  ///
  /// In ko, this message translates to:
  /// **'이 기록을 정말 삭제하시겠습니까?\n삭제된 기록은 다시 복구할 수 없습니다.'**
  String get rowDeleteBody;

  /// No description provided for @rowDeleted.
  ///
  /// In ko, this message translates to:
  /// **'기록이 삭제되었습니다.'**
  String get rowDeleted;

  /// No description provided for @rowMoreActions.
  ///
  /// In ko, this message translates to:
  /// **'기록 메뉴'**
  String get rowMoreActions;

  /// No description provided for @rowUpdated.
  ///
  /// In ko, this message translates to:
  /// **'기록을 수정했어요.'**
  String get rowUpdated;

  /// No description provided for @rowFood.
  ///
  /// In ko, this message translates to:
  /// **'사료'**
  String get rowFood;

  /// No description provided for @selectorTitle.
  ///
  /// In ko, this message translates to:
  /// **'반려동물 선택'**
  String get selectorTitle;

  /// No description provided for @selectorEmpty.
  ///
  /// In ko, this message translates to:
  /// **'등록된 반려동물이 없습니다.'**
  String get selectorEmpty;

  /// No description provided for @selectorDeleteAction.
  ///
  /// In ko, this message translates to:
  /// **'삭제하기'**
  String get selectorDeleteAction;

  /// No description provided for @loginHeadline.
  ///
  /// In ko, this message translates to:
  /// **'우리 아이 건강,\n매일 조금씩 기록해요'**
  String get loginHeadline;

  /// No description provided for @loginSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'혈당·체중부터 접종·약 일정까지 기록하고\n병원에 갈 땐 리포트로 보여주세요.'**
  String get loginSubtitle;

  /// No description provided for @loginWithEmail.
  ///
  /// In ko, this message translates to:
  /// **'이메일로 계속하기'**
  String get loginWithEmail;

  /// No description provided for @loginOr.
  ///
  /// In ko, this message translates to:
  /// **'또는'**
  String get loginOr;

  /// No description provided for @loginWithApple.
  ///
  /// In ko, this message translates to:
  /// **'Apple로 계속하기'**
  String get loginWithApple;

  /// 소셜·이메일 로그인 버튼 아래 안내. {terms}와 {privacy} 자리에 링크가 들어간다. terms가 먼저여야 한다
  ///
  /// In ko, this message translates to:
  /// **'계속하면 Mettie의 {terms} 및 {privacy}에 동의하게 됩니다.'**
  String loginTermsNotice(String terms, String privacy);

  /// No description provided for @loginWithGoogle.
  ///
  /// In ko, this message translates to:
  /// **'Google로 계속하기'**
  String get loginWithGoogle;

  /// No description provided for @emailAgreeRequired.
  ///
  /// In ko, this message translates to:
  /// **'이용약관 및 개인정보처리방침에 동의해주세요.'**
  String get emailAgreeRequired;

  /// No description provided for @emailVerifyTitle.
  ///
  /// In ko, this message translates to:
  /// **'이메일 인증 안내'**
  String get emailVerifyTitle;

  /// No description provided for @emailLinkSent.
  ///
  /// In ko, this message translates to:
  /// **'회원가입 링크가 전송되었습니다.'**
  String get emailLinkSent;

  /// No description provided for @emailSentTo.
  ///
  /// In ko, this message translates to:
  /// **'{email} 이메일로 가입 승인을 위한 링크를 발송했습니다.'**
  String emailSentTo(String email);

  /// No description provided for @emailCheckInbox.
  ///
  /// In ko, this message translates to:
  /// **'수신된 이메일의 링크를 클릭하시면 회원가입이 완료됩니다. (스팸 메일함도 함께 확인해주세요.)'**
  String get emailCheckInbox;

  /// No description provided for @emailSignUpTitle.
  ///
  /// In ko, this message translates to:
  /// **'이메일 회원가입'**
  String get emailSignUpTitle;

  /// No description provided for @emailSignInTitle.
  ///
  /// In ko, this message translates to:
  /// **'이메일 로그인'**
  String get emailSignInTitle;

  /// No description provided for @emailNameHint.
  ///
  /// In ko, this message translates to:
  /// **'이름을 입력하세요'**
  String get emailNameHint;

  /// No description provided for @emailName.
  ///
  /// In ko, this message translates to:
  /// **'이름'**
  String get emailName;

  /// No description provided for @emailNameRequired.
  ///
  /// In ko, this message translates to:
  /// **'이름을 입력해주세요.'**
  String get emailNameRequired;

  /// No description provided for @emailEmail.
  ///
  /// In ko, this message translates to:
  /// **'이메일'**
  String get emailEmail;

  /// No description provided for @emailEmailRequired.
  ///
  /// In ko, this message translates to:
  /// **'이메일을 입력해주세요.'**
  String get emailEmailRequired;

  /// No description provided for @emailEmailInvalid.
  ///
  /// In ko, this message translates to:
  /// **'올바른 이메일 형식이 아닙니다.'**
  String get emailEmailInvalid;

  /// No description provided for @emailPasswordHint.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호를 입력하세요 (6자 이상)'**
  String get emailPasswordHint;

  /// No description provided for @emailPassword.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호'**
  String get emailPassword;

  /// No description provided for @emailPasswordRequired.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호를 입력해주세요.'**
  String get emailPasswordRequired;

  /// No description provided for @emailPasswordTooShort.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호는 최소 6자 이상이어야 합니다.'**
  String get emailPasswordTooShort;

  /// {terms}와 {privacy} 자리에 링크가 들어간다. 두 자리의 순서는 terms가 먼저여야 한다
  ///
  /// In ko, this message translates to:
  /// **'Mettie의 {terms} 및 {privacy}에 동의합니다.'**
  String termsAgreement(String terms, String privacy);

  /// No description provided for @emailSignUpButton.
  ///
  /// In ko, this message translates to:
  /// **'이메일로 회원가입'**
  String get emailSignUpButton;

  /// No description provided for @emailSignInButton.
  ///
  /// In ko, this message translates to:
  /// **'이메일로 로그인'**
  String get emailSignInButton;

  /// No description provided for @emailHaveAccount.
  ///
  /// In ko, this message translates to:
  /// **'이미 계정이 있으신가요? 로그인'**
  String get emailHaveAccount;

  /// No description provided for @emailNoAccount.
  ///
  /// In ko, this message translates to:
  /// **'계정이 없으신가요? 회원가입'**
  String get emailNoAccount;

  /// No description provided for @updateTitle.
  ///
  /// In ko, this message translates to:
  /// **'새 버전으로 업데이트해 주세요'**
  String get updateTitle;

  /// No description provided for @updateBody.
  ///
  /// In ko, this message translates to:
  /// **'안전한 기록을 위해 이 버전은 더 이상 지원하지 않아요. 스토어에서 최신 버전을 받아 주세요.'**
  String get updateBody;

  /// No description provided for @updateButton.
  ///
  /// In ko, this message translates to:
  /// **'업데이트하기'**
  String get updateButton;

  /// No description provided for @coachQuota.
  ///
  /// In ko, this message translates to:
  /// **'오늘 {used}/{limit}회'**
  String coachQuota(int used, int limit);

  /// No description provided for @coachNewChat.
  ///
  /// In ko, this message translates to:
  /// **'새 대화'**
  String get coachNewChat;

  /// No description provided for @coachContextBefore.
  ///
  /// In ko, this message translates to:
  /// **'{name}의 최근 14일 기록을 참고해 답해요'**
  String coachContextBefore(String name);

  /// No description provided for @coachContextAfter.
  ///
  /// In ko, this message translates to:
  /// **'{name} · 최근 14일 기록 {count}건 참고'**
  String coachContextAfter(String name, int count);

  /// No description provided for @coachEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'무엇이든 물어보세요'**
  String get coachEmptyTitle;

  /// No description provided for @coachSuggestTrend.
  ///
  /// In ko, this message translates to:
  /// **'이번 주 혈당 좋아진 거 맞아?'**
  String get coachSuggestTrend;

  /// No description provided for @coachSuggestNadir.
  ///
  /// In ko, this message translates to:
  /// **'nadir는 언제 재야 해?'**
  String get coachSuggestNadir;

  /// No description provided for @coachSuggestVet.
  ///
  /// In ko, this message translates to:
  /// **'병원에 물어볼 것 정리해 줘'**
  String get coachSuggestVet;

  /// No description provided for @coachInputHint.
  ///
  /// In ko, this message translates to:
  /// **'메시지 입력'**
  String get coachInputHint;

  /// No description provided for @coachSend.
  ///
  /// In ko, this message translates to:
  /// **'보내기'**
  String get coachSend;

  /// No description provided for @coachStop.
  ///
  /// In ko, this message translates to:
  /// **'멈추기'**
  String get coachStop;

  /// No description provided for @coachDisclaimer.
  ///
  /// In ko, this message translates to:
  /// **'메티는 수의사를 대신하지 않아요. 응급 상황에서는 바로 병원에 연락하세요.'**
  String get coachDisclaimer;

  /// No description provided for @coachRef.
  ///
  /// In ko, this message translates to:
  /// **'근거 · {time}'**
  String coachRef(String time);

  /// No description provided for @coachRefused.
  ///
  /// In ko, this message translates to:
  /// **'이 질문에는 답할 수 없어요. 다른 방식으로 물어봐 주세요.'**
  String get coachRefused;

  /// No description provided for @coachModelError.
  ///
  /// In ko, this message translates to:
  /// **'답변을 받지 못했어요.'**
  String get coachModelError;

  /// No description provided for @coachRetry.
  ///
  /// In ko, this message translates to:
  /// **'다시 시도'**
  String get coachRetry;

  /// No description provided for @coachQuotaExceeded.
  ///
  /// In ko, this message translates to:
  /// **'오늘 질문 {limit}회를 모두 썼어요. 내일 다시 이용할 수 있어요.'**
  String coachQuotaExceeded(int limit);

  /// No description provided for @coachNetworkError.
  ///
  /// In ko, this message translates to:
  /// **'연결에 실패했어요. 네트워크를 확인해 주세요.'**
  String get coachNetworkError;

  /// No description provided for @coachUnavailable.
  ///
  /// In ko, this message translates to:
  /// **'AI 코치를 잠시 사용할 수 없어요. 잠시 후 다시 시도해 주세요.'**
  String get coachUnavailable;

  /// No description provided for @coachNoPet.
  ///
  /// In ko, this message translates to:
  /// **'반려동물을 등록하면 AI 코치를 쓸 수 있어요.'**
  String get coachNoPet;

  /// No description provided for @consentTitle.
  ///
  /// In ko, this message translates to:
  /// **'AI 코치를 시작하기 전에'**
  String get consentTitle;

  /// No description provided for @consentBody.
  ///
  /// In ko, this message translates to:
  /// **'AI 코치는 답변을 만들기 위해 아래 정보를 Anthropic(미국)의 AI 서비스로 보냅니다.'**
  String get consentBody;

  /// No description provided for @consentItemPet.
  ///
  /// In ko, this message translates to:
  /// **'반려동물 프로필 (질환 정보와 당뇨 관리 계획 포함)'**
  String get consentItemPet;

  /// No description provided for @consentItemRecords.
  ///
  /// In ko, this message translates to:
  /// **'최근 14일 기록 (혈당, 인슐린, 식사, 체중, 관찰·메모)과 접종·구충·투약·병원 일정'**
  String get consentItemRecords;

  /// No description provided for @consentItemQuestion.
  ///
  /// In ko, this message translates to:
  /// **'내가 입력한 질문'**
  String get consentItemQuestion;

  /// No description provided for @consentFooter.
  ///
  /// In ko, this message translates to:
  /// **'보낸 정보는 답변을 만드는 데에만 쓰입니다. 동의는 설정에서 언제든 철회할 수 있어요.'**
  String get consentFooter;

  /// No description provided for @consentAgree.
  ///
  /// In ko, this message translates to:
  /// **'동의하고 시작하기'**
  String get consentAgree;

  /// No description provided for @consentPrivacy.
  ///
  /// In ko, this message translates to:
  /// **'개인정보처리방침 보기'**
  String get consentPrivacy;

  /// No description provided for @settingsAiConsent.
  ///
  /// In ko, this message translates to:
  /// **'AI 코치 데이터 제공'**
  String get settingsAiConsent;

  /// No description provided for @settingsAiConsentOn.
  ///
  /// In ko, this message translates to:
  /// **'동의함'**
  String get settingsAiConsentOn;

  /// No description provided for @settingsAiConsentOff.
  ///
  /// In ko, this message translates to:
  /// **'동의 안 함'**
  String get settingsAiConsentOff;

  /// No description provided for @settingsAiConsentWithdraw.
  ///
  /// In ko, this message translates to:
  /// **'동의 철회'**
  String get settingsAiConsentWithdraw;

  /// No description provided for @settingsAiConsentWithdrawBody.
  ///
  /// In ko, this message translates to:
  /// **'철회하면 AI 코치를 쓸 수 없어요. 다시 쓰려면 AI 코치 화면에서 동의하면 돼요.'**
  String get settingsAiConsentWithdrawBody;

  /// No description provided for @careTodayTitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘 챙길 것'**
  String get careTodayTitle;

  /// No description provided for @careKindVaccine.
  ///
  /// In ko, this message translates to:
  /// **'예방접종'**
  String get careKindVaccine;

  /// No description provided for @careKindDeworm.
  ///
  /// In ko, this message translates to:
  /// **'구충'**
  String get careKindDeworm;

  /// No description provided for @careKindMedication.
  ///
  /// In ko, this message translates to:
  /// **'투약'**
  String get careKindMedication;

  /// No description provided for @careKindCheckup.
  ///
  /// In ko, this message translates to:
  /// **'진료'**
  String get careKindCheckup;

  /// No description provided for @careKindCustom.
  ///
  /// In ko, this message translates to:
  /// **'기타'**
  String get careKindCustom;

  /// No description provided for @careDueOverdue.
  ///
  /// In ko, this message translates to:
  /// **'{days}일 지남'**
  String careDueOverdue(int days);

  /// No description provided for @careDueToday.
  ///
  /// In ko, this message translates to:
  /// **'오늘'**
  String get careDueToday;

  /// No description provided for @careDueInDays.
  ///
  /// In ko, this message translates to:
  /// **'D-{days}'**
  String careDueInDays(int days);

  /// No description provided for @careDone.
  ///
  /// In ko, this message translates to:
  /// **'완료'**
  String get careDone;

  /// No description provided for @careDoneSnack.
  ///
  /// In ko, this message translates to:
  /// **'{title} 완료했어요'**
  String careDoneSnack(String title);

  /// No description provided for @careEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'접종·구충 일정을 등록해 보세요'**
  String get careEmptyTitle;

  /// No description provided for @careEmptyBody.
  ///
  /// In ko, this message translates to:
  /// **'예정일이 다가오면 홈에서 먼저 보여 드려요.'**
  String get careEmptyBody;

  /// No description provided for @careAdd.
  ///
  /// In ko, this message translates to:
  /// **'일정 추가'**
  String get careAdd;

  /// No description provided for @careEdit.
  ///
  /// In ko, this message translates to:
  /// **'일정 수정'**
  String get careEdit;

  /// No description provided for @careScheduleTitle.
  ///
  /// In ko, this message translates to:
  /// **'건강 일정'**
  String get careScheduleTitle;

  /// No description provided for @careNoSchedules.
  ///
  /// In ko, this message translates to:
  /// **'등록된 일정이 없어요'**
  String get careNoSchedules;

  /// No description provided for @careFieldTitle.
  ///
  /// In ko, this message translates to:
  /// **'이름'**
  String get careFieldTitle;

  /// No description provided for @careFieldTitleHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 종합백신, 심장사상충 약'**
  String get careFieldTitleHint;

  /// No description provided for @careFieldNextDue.
  ///
  /// In ko, this message translates to:
  /// **'다음 예정일'**
  String get careFieldNextDue;

  /// No description provided for @careFieldRepeat.
  ///
  /// In ko, this message translates to:
  /// **'반복'**
  String get careFieldRepeat;

  /// No description provided for @careFieldNotes.
  ///
  /// In ko, this message translates to:
  /// **'메모'**
  String get careFieldNotes;

  /// No description provided for @careRepeatOnce.
  ///
  /// In ko, this message translates to:
  /// **'한 번'**
  String get careRepeatOnce;

  /// No description provided for @careRepeatDaily.
  ///
  /// In ko, this message translates to:
  /// **'매일'**
  String get careRepeatDaily;

  /// No description provided for @careRepeatWeekly.
  ///
  /// In ko, this message translates to:
  /// **'매주'**
  String get careRepeatWeekly;

  /// No description provided for @careRepeatMonthly.
  ///
  /// In ko, this message translates to:
  /// **'매달'**
  String get careRepeatMonthly;

  /// No description provided for @careRepeatQuarterly.
  ///
  /// In ko, this message translates to:
  /// **'3개월마다'**
  String get careRepeatQuarterly;

  /// No description provided for @careRepeatYearly.
  ///
  /// In ko, this message translates to:
  /// **'매년'**
  String get careRepeatYearly;

  /// No description provided for @careRepeatDays.
  ///
  /// In ko, this message translates to:
  /// **'{days}일마다'**
  String careRepeatDays(int days);

  /// No description provided for @careErrTitle.
  ///
  /// In ko, this message translates to:
  /// **'이름을 입력해 주세요'**
  String get careErrTitle;

  /// No description provided for @addSheetTitle.
  ///
  /// In ko, this message translates to:
  /// **'무엇을 기록할까요?'**
  String get addSheetTitle;

  /// No description provided for @addGroupDiabetes.
  ///
  /// In ko, this message translates to:
  /// **'당뇨'**
  String get addGroupDiabetes;

  /// No description provided for @addGroupDaily.
  ///
  /// In ko, this message translates to:
  /// **'일상 기록'**
  String get addGroupDaily;

  /// No description provided for @addGroupCare.
  ///
  /// In ko, this message translates to:
  /// **'건강 관리'**
  String get addGroupCare;

  /// No description provided for @kindGlucoseInsulin.
  ///
  /// In ko, this message translates to:
  /// **'혈당+인슐린'**
  String get kindGlucoseInsulin;

  /// No description provided for @careLogSheetTitle.
  ///
  /// In ko, this message translates to:
  /// **'{kind} 기록'**
  String careLogSheetTitle(String kind);

  /// No description provided for @careLogPickSchedule.
  ///
  /// In ko, this message translates to:
  /// **'어떤 일정을 했나요?'**
  String get careLogPickSchedule;

  /// No description provided for @careLogOther.
  ///
  /// In ko, this message translates to:
  /// **'직접 입력'**
  String get careLogOther;

  /// No description provided for @careFieldDoneOn.
  ///
  /// In ko, this message translates to:
  /// **'한 날짜'**
  String get careFieldDoneOn;

  /// No description provided for @careLogNextDue.
  ///
  /// In ko, this message translates to:
  /// **'다음 예정일은 {date}로 바뀌어요'**
  String careLogNextDue(String date);

  /// No description provided for @careLogSaved.
  ///
  /// In ko, this message translates to:
  /// **'기록했어요'**
  String get careLogSaved;

  /// No description provided for @careRecentLogs.
  ///
  /// In ko, this message translates to:
  /// **'최근 기록'**
  String get careRecentLogs;

  /// No description provided for @careNotifyChannel.
  ///
  /// In ko, this message translates to:
  /// **'건강 일정'**
  String get careNotifyChannel;

  /// No description provided for @careNotifyTitle.
  ///
  /// In ko, this message translates to:
  /// **'{pet} · {title}'**
  String careNotifyTitle(String pet, String title);

  /// No description provided for @careNotifyBody.
  ///
  /// In ko, this message translates to:
  /// **'오늘은 {kind} 예정일이에요'**
  String careNotifyBody(String kind);

  /// No description provided for @coachSuggestWeight.
  ///
  /// In ko, this message translates to:
  /// **'요즘 체중 변화 괜찮은 거야?'**
  String get coachSuggestWeight;

  /// No description provided for @coachSuggestCare.
  ///
  /// In ko, this message translates to:
  /// **'다음 접종이랑 구충은 언제야?'**
  String get coachSuggestCare;

  /// No description provided for @communityCatAll.
  ///
  /// In ko, this message translates to:
  /// **'전체'**
  String get communityCatAll;

  /// No description provided for @communityCatQuestion.
  ///
  /// In ko, this message translates to:
  /// **'질문'**
  String get communityCatQuestion;

  /// No description provided for @communityCatHealth.
  ///
  /// In ko, this message translates to:
  /// **'건강·질병'**
  String get communityCatHealth;

  /// No description provided for @communityCatDaily.
  ///
  /// In ko, this message translates to:
  /// **'일상'**
  String get communityCatDaily;

  /// No description provided for @communityCatInfo.
  ///
  /// In ko, this message translates to:
  /// **'정보'**
  String get communityCatInfo;

  /// No description provided for @communityEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 글이 없어요. 첫 글을 남겨 보세요.'**
  String get communityEmpty;

  /// No description provided for @communityWrite.
  ///
  /// In ko, this message translates to:
  /// **'글쓰기'**
  String get communityWrite;

  /// No description provided for @communityAuthor.
  ///
  /// In ko, this message translates to:
  /// **'{pet} 보호자'**
  String communityAuthor(String pet);

  /// No description provided for @timeJustNow.
  ///
  /// In ko, this message translates to:
  /// **'방금'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In ko, this message translates to:
  /// **'{n}분 전'**
  String timeMinutesAgo(int n);

  /// No description provided for @timeHoursAgo.
  ///
  /// In ko, this message translates to:
  /// **'{n}시간 전'**
  String timeHoursAgo(int n);

  /// No description provided for @communityHealthNotice.
  ///
  /// In ko, this message translates to:
  /// **'경험을 나누는 글이에요. 정확한 진단과 처방은 담당 수의사와 상의하세요.'**
  String get communityHealthNotice;

  /// No description provided for @communityComments.
  ///
  /// In ko, this message translates to:
  /// **'댓글 {n}'**
  String communityComments(int n);

  /// No description provided for @communityCommentHint.
  ///
  /// In ko, this message translates to:
  /// **'댓글을 남겨 보세요'**
  String get communityCommentHint;

  /// No description provided for @communityNoComments.
  ///
  /// In ko, this message translates to:
  /// **'아직 댓글이 없어요'**
  String get communityNoComments;

  /// No description provided for @communityReport.
  ///
  /// In ko, this message translates to:
  /// **'신고'**
  String get communityReport;

  /// No description provided for @communityBlock.
  ///
  /// In ko, this message translates to:
  /// **'{pet} 보호자 차단'**
  String communityBlock(String pet);

  /// No description provided for @communityReportTitle.
  ///
  /// In ko, this message translates to:
  /// **'신고 사유를 골라 주세요'**
  String get communityReportTitle;

  /// No description provided for @communityReasonSpam.
  ///
  /// In ko, this message translates to:
  /// **'광고·도배'**
  String get communityReasonSpam;

  /// No description provided for @communityReasonAbuse.
  ///
  /// In ko, this message translates to:
  /// **'욕설·비방'**
  String get communityReasonAbuse;

  /// No description provided for @communityReasonMisinfo.
  ///
  /// In ko, this message translates to:
  /// **'잘못된 의료 정보'**
  String get communityReasonMisinfo;

  /// No description provided for @communityReasonOther.
  ///
  /// In ko, this message translates to:
  /// **'기타'**
  String get communityReasonOther;

  /// No description provided for @communityReported.
  ///
  /// In ko, this message translates to:
  /// **'신고했어요. 운영팀이 확인할게요.'**
  String get communityReported;

  /// No description provided for @communityAlreadyReported.
  ///
  /// In ko, this message translates to:
  /// **'이미 신고한 글이에요.'**
  String get communityAlreadyReported;

  /// No description provided for @communityBlocked.
  ///
  /// In ko, this message translates to:
  /// **'차단했어요. 이 보호자의 글과 댓글이 더 이상 보이지 않아요.'**
  String get communityBlocked;

  /// No description provided for @communityDeleteConfirm.
  ///
  /// In ko, this message translates to:
  /// **'이 글을 삭제할까요?'**
  String get communityDeleteConfirm;

  /// No description provided for @communityRulesTitle.
  ///
  /// In ko, this message translates to:
  /// **'커뮤니티 이용 규칙'**
  String get communityRulesTitle;

  /// No description provided for @communityRulesBody.
  ///
  /// In ko, this message translates to:
  /// **'• 서로 존중해 주세요. 욕설·비방·차별 표현은 숨김 처리돼요.\n• 광고·홍보 글은 올릴 수 없어요.\n• 건강 글은 경험 공유예요. 진단과 처방은 담당 수의사와 상의하세요.\n• 불쾌한 글은 ⋯ 메뉴에서 신고하거나 작성자를 차단할 수 있어요. 신고가 쌓이면 자동으로 숨겨지고 운영팀이 확인해요.\n• 규칙을 어기면 이용이 제한될 수 있어요.'**
  String get communityRulesBody;

  /// No description provided for @communityRulesAgree.
  ///
  /// In ko, this message translates to:
  /// **'동의하고 시작하기'**
  String get communityRulesAgree;

  /// No description provided for @communityRulesTerms.
  ///
  /// In ko, this message translates to:
  /// **'이용약관 보기'**
  String get communityRulesTerms;

  /// No description provided for @editorTitleHint.
  ///
  /// In ko, this message translates to:
  /// **'제목'**
  String get editorTitleHint;

  /// No description provided for @editorBodyHint.
  ///
  /// In ko, this message translates to:
  /// **'내용을 입력하세요'**
  String get editorBodyHint;

  /// No description provided for @editorTagsHint.
  ///
  /// In ko, this message translates to:
  /// **'태그 (띄어쓰기로 구분, 최대 5개)'**
  String get editorTagsHint;

  /// No description provided for @editorPost.
  ///
  /// In ko, this message translates to:
  /// **'올리기'**
  String get editorPost;

  /// No description provided for @editorAs.
  ///
  /// In ko, this message translates to:
  /// **'{pet} 보호자로 올려요'**
  String editorAs(String pet);

  /// No description provided for @editorErrEmpty.
  ///
  /// In ko, this message translates to:
  /// **'제목과 내용을 입력해 주세요'**
  String get editorErrEmpty;

  /// No description provided for @communityPostHidden.
  ///
  /// In ko, this message translates to:
  /// **'신고가 쌓여 숨겨진 글이에요. 나만 볼 수 있어요.'**
  String get communityPostHidden;

  /// No description provided for @reportEntry.
  ///
  /// In ko, this message translates to:
  /// **'수의사용 리포트'**
  String get reportEntry;

  /// No description provided for @reportScreenTitle.
  ///
  /// In ko, this message translates to:
  /// **'수의사용 리포트'**
  String get reportScreenTitle;

  /// No description provided for @reportSharePdf.
  ///
  /// In ko, this message translates to:
  /// **'PDF 보내기'**
  String get reportSharePdf;

  /// No description provided for @reportPrint.
  ///
  /// In ko, this message translates to:
  /// **'인쇄'**
  String get reportPrint;

  /// No description provided for @reportTitle.
  ///
  /// In ko, this message translates to:
  /// **'{name} 혈당 리포트'**
  String reportTitle(String name);

  /// No description provided for @reportBrand.
  ///
  /// In ko, this message translates to:
  /// **'메티 · 수의사 상담용'**
  String get reportBrand;

  /// No description provided for @reportPeriod.
  ///
  /// In ko, this message translates to:
  /// **'{from} – {to} · {days}일'**
  String reportPeriod(String from, String to, int days);

  /// No description provided for @reportCreated.
  ///
  /// In ko, this message translates to:
  /// **'{date} 작성'**
  String reportCreated(String date);

  /// No description provided for @reportSpecies.
  ///
  /// In ko, this message translates to:
  /// **'종·품종'**
  String get reportSpecies;

  /// No description provided for @reportSex.
  ///
  /// In ko, this message translates to:
  /// **'성별'**
  String get reportSex;

  /// No description provided for @reportAge.
  ///
  /// In ko, this message translates to:
  /// **'나이'**
  String get reportAge;

  /// No description provided for @reportWeight.
  ///
  /// In ko, this message translates to:
  /// **'체중'**
  String get reportWeight;

  /// No description provided for @reportDiagnosis.
  ///
  /// In ko, this message translates to:
  /// **'진단'**
  String get reportDiagnosis;

  /// No description provided for @reportInsulin.
  ///
  /// In ko, this message translates to:
  /// **'인슐린'**
  String get reportInsulin;

  /// No description provided for @reportDosingTimes.
  ///
  /// In ko, this message translates to:
  /// **'투여 시각'**
  String get reportDosingTimes;

  /// No description provided for @reportTarget.
  ///
  /// In ko, this message translates to:
  /// **'목표 범위'**
  String get reportTarget;

  /// No description provided for @reportHypoLine.
  ///
  /// In ko, this message translates to:
  /// **'저혈당 기준'**
  String get reportHypoLine;

  /// No description provided for @reportMeter.
  ///
  /// In ko, this message translates to:
  /// **'측정기'**
  String get reportMeter;

  /// No description provided for @reportTir.
  ///
  /// In ko, this message translates to:
  /// **'목표 범위 안'**
  String get reportTir;

  /// No description provided for @reportHypoCount.
  ///
  /// In ko, this message translates to:
  /// **'저혈당 {count}회'**
  String reportHypoCount(int count);

  /// No description provided for @reportVeryHighCount.
  ///
  /// In ko, this message translates to:
  /// **'400 초과 {count}회'**
  String reportVeryHighCount(int count);

  /// No description provided for @reportCurveTitle.
  ///
  /// In ko, this message translates to:
  /// **'혈당 곡선'**
  String get reportCurveTitle;

  /// No description provided for @reportCurveHint.
  ///
  /// In ko, this message translates to:
  /// **'점은 측정값이고, 아래 막대는 인슐린 투여예요'**
  String get reportCurveHint;

  /// No description provided for @reportTimeOfDayTitle.
  ///
  /// In ko, this message translates to:
  /// **'하루 시간대별 혈당'**
  String get reportTimeOfDayTitle;

  /// No description provided for @reportTimeOfDayHint.
  ///
  /// In ko, this message translates to:
  /// **'기간 안 모든 측정값을 하루 24시간 위에 겹쳤어요. 세로 점선은 투여 시각이에요'**
  String get reportTimeOfDayHint;

  /// No description provided for @reportDoses.
  ///
  /// In ko, this message translates to:
  /// **'인슐린 투여'**
  String get reportDoses;

  /// No description provided for @reportDoseCounts.
  ///
  /// In ko, this message translates to:
  /// **'투여 {given}회 · 일부 {partial}회 · 생략 {skipped}회'**
  String reportDoseCounts(int given, int partial, int skipped);

  /// No description provided for @reportDoseRange.
  ///
  /// In ko, this message translates to:
  /// **'평균 {avg}U (최소 {min}U · 최대 {max}U)'**
  String reportDoseRange(String avg, String min, String max);

  /// No description provided for @reportWeightChange.
  ///
  /// In ko, this message translates to:
  /// **'{from} kg → {to} kg ({pct})'**
  String reportWeightChange(String from, String to, String pct);

  /// No description provided for @reportObservations.
  ///
  /// In ko, this message translates to:
  /// **'관찰된 증상'**
  String get reportObservations;

  /// No description provided for @reportCount.
  ///
  /// In ko, this message translates to:
  /// **'{count}회'**
  String reportCount(int count);

  /// No description provided for @reportNoObservations.
  ///
  /// In ko, this message translates to:
  /// **'이 기간에 기록된 증상이 없어요'**
  String get reportNoObservations;

  /// No description provided for @reportDaily.
  ///
  /// In ko, this message translates to:
  /// **'날짜별 기록'**
  String get reportDaily;

  /// No description provided for @reportColDate.
  ///
  /// In ko, this message translates to:
  /// **'날짜'**
  String get reportColDate;

  /// No description provided for @reportColGlucose.
  ///
  /// In ko, this message translates to:
  /// **'혈당 (시각 값)'**
  String get reportColGlucose;

  /// No description provided for @reportColRange.
  ///
  /// In ko, this message translates to:
  /// **'최저–최고'**
  String get reportColRange;

  /// No description provided for @reportColDose.
  ///
  /// In ko, this message translates to:
  /// **'투여'**
  String get reportColDose;

  /// No description provided for @reportNotes.
  ///
  /// In ko, this message translates to:
  /// **'메모'**
  String get reportNotes;

  /// No description provided for @reportFooter.
  ///
  /// In ko, this message translates to:
  /// **'보호자가 메티 앱에 기록한 값이에요. 진단과 처방은 담당 수의사가 판단해 주세요.'**
  String get reportFooter;

  /// No description provided for @reportPage.
  ///
  /// In ko, this message translates to:
  /// **'{page} / {total}'**
  String reportPage(int page, int total);

  /// No description provided for @reportShareTitle.
  ///
  /// In ko, this message translates to:
  /// **'웹 대시보드 링크'**
  String get reportShareTitle;

  /// No description provided for @reportShareBody.
  ///
  /// In ko, this message translates to:
  /// **'링크를 받은 사람은 로그인 없이 최근 {days}일 기록과 메모를 볼 수 있어요. 30일 뒤 자동으로 닫히고, 언제든 끊을 수 있어요.'**
  String reportShareBody(int days);

  /// No description provided for @reportShareCreate.
  ///
  /// In ko, this message translates to:
  /// **'링크 만들기'**
  String get reportShareCreate;

  /// No description provided for @reportShareCopy.
  ///
  /// In ko, this message translates to:
  /// **'복사'**
  String get reportShareCopy;

  /// No description provided for @reportShareOpen.
  ///
  /// In ko, this message translates to:
  /// **'열기'**
  String get reportShareOpen;

  /// No description provided for @reportShareCopied.
  ///
  /// In ko, this message translates to:
  /// **'링크를 복사했어요'**
  String get reportShareCopied;

  /// No description provided for @reportShareRevoke.
  ///
  /// In ko, this message translates to:
  /// **'끊기'**
  String get reportShareRevoke;

  /// No description provided for @reportShareRevoked.
  ///
  /// In ko, this message translates to:
  /// **'링크를 끊었어요'**
  String get reportShareRevoked;

  /// No description provided for @reportShareRevokeTitle.
  ///
  /// In ko, this message translates to:
  /// **'링크를 끊을까요?'**
  String get reportShareRevokeTitle;

  /// No description provided for @reportShareRevokeBody.
  ///
  /// In ko, this message translates to:
  /// **'이 링크로는 더 이상 기록을 볼 수 없어요.'**
  String get reportShareRevokeBody;

  /// No description provided for @reportShareStatus.
  ///
  /// In ko, this message translates to:
  /// **'{date}까지 · {count}번 열림'**
  String reportShareStatus(String date, int count);

  /// No description provided for @cgmLinkTitle.
  ///
  /// In ko, this message translates to:
  /// **'리브레 연결'**
  String get cgmLinkTitle;

  /// No description provided for @cgmLinkHintOff.
  ///
  /// In ko, this message translates to:
  /// **'FreeStyle Libre 혈당을 자동으로 받아요'**
  String get cgmLinkHintOff;

  /// No description provided for @cgmLinkHintOn.
  ///
  /// In ko, this message translates to:
  /// **'연결됨 · {time}'**
  String cgmLinkHintOn(String time);

  /// No description provided for @cgmScreenTitle.
  ///
  /// In ko, this message translates to:
  /// **'리브레 연결'**
  String get cgmScreenTitle;

  /// No description provided for @cgmIntroTitle.
  ///
  /// In ko, this message translates to:
  /// **'리브레 혈당을 메티로 자동으로 받아요'**
  String get cgmIntroTitle;

  /// No description provided for @cgmIntroBody.
  ///
  /// In ko, this message translates to:
  /// **'LibreLink 앱이 LibreLinkUp으로 공유하는 혈당을 메티가 5분마다 받아 와요. 가족 모두 같은 그래프를 봐요.'**
  String get cgmIntroBody;

  /// No description provided for @cgmStep1Title.
  ///
  /// In ko, this message translates to:
  /// **'LibreLink에서 공유하기'**
  String get cgmStep1Title;

  /// No description provided for @cgmStep1Body.
  ///
  /// In ko, this message translates to:
  /// **'센서를 읽는 폰의 LibreLink 앱 메뉴에서 연결된 앱 > LibreLinkUp을 고르고, 메티에 연결할 이메일로 초대해요.'**
  String get cgmStep1Body;

  /// No description provided for @cgmStep2Title.
  ///
  /// In ko, this message translates to:
  /// **'LibreLinkUp에서 초대 받기'**
  String get cgmStep2Title;

  /// No description provided for @cgmStep2Body.
  ///
  /// In ko, this message translates to:
  /// **'LibreLinkUp 앱을 설치해 그 이메일로 가입하고 초대를 수락해요. 약관 동의도 앱에서 마쳐 주세요.'**
  String get cgmStep2Body;

  /// No description provided for @cgmStep3Title.
  ///
  /// In ko, this message translates to:
  /// **'메티에서 로그인하기'**
  String get cgmStep3Title;

  /// No description provided for @cgmStep3Body.
  ///
  /// In ko, this message translates to:
  /// **'아래에 LibreLinkUp 이메일과 비밀번호를 넣으면 바로 연결돼요.'**
  String get cgmStep3Body;

  /// No description provided for @cgmEmail.
  ///
  /// In ko, this message translates to:
  /// **'LibreLinkUp 이메일'**
  String get cgmEmail;

  /// No description provided for @cgmPassword.
  ///
  /// In ko, this message translates to:
  /// **'LibreLinkUp 비밀번호'**
  String get cgmPassword;

  /// No description provided for @cgmConsent.
  ///
  /// In ko, this message translates to:
  /// **'메티는 Abbott와 관계없는 앱이에요. 리브레 혈당은 관리를 돕는 참고용이고, 인슐린 용량 같은 치료 결정은 수의사와 상의해요. 연결하면 메티 서버가 LibreLinkUp에 로그인해 혈당을 받아 와요. 비밀번호는 저장하지 않아요.'**
  String get cgmConsent;

  /// No description provided for @cgmConsentCheck.
  ///
  /// In ko, this message translates to:
  /// **'위 내용을 확인했어요'**
  String get cgmConsentCheck;

  /// No description provided for @cgmConnect.
  ///
  /// In ko, this message translates to:
  /// **'연결하기'**
  String get cgmConnect;

  /// No description provided for @cgmConnected.
  ///
  /// In ko, this message translates to:
  /// **'연결됐어요. 혈당 {count}개를 받았어요'**
  String cgmConnected(int count);

  /// No description provided for @cgmChooseTitle.
  ///
  /// In ko, this message translates to:
  /// **'누구의 리브레를 연결할까요?'**
  String get cgmChooseTitle;

  /// No description provided for @cgmChooseHint.
  ///
  /// In ko, this message translates to:
  /// **'이 LibreLinkUp 계정에 공유한 사람이 여럿이에요'**
  String get cgmChooseHint;

  /// No description provided for @cgmStatusActive.
  ///
  /// In ko, this message translates to:
  /// **'연결됨'**
  String get cgmStatusActive;

  /// No description provided for @cgmStatusReauth.
  ///
  /// In ko, this message translates to:
  /// **'다시 연결해 주세요'**
  String get cgmStatusReauth;

  /// No description provided for @cgmStatusError.
  ///
  /// In ko, this message translates to:
  /// **'잠시 받지 못했어요'**
  String get cgmStatusError;

  /// No description provided for @cgmReauthHint.
  ///
  /// In ko, this message translates to:
  /// **'LibreLinkUp 로그인이 만료됐어요. 이메일과 비밀번호를 다시 넣어 주세요.'**
  String get cgmReauthHint;

  /// No description provided for @cgmErrorHint.
  ///
  /// In ko, this message translates to:
  /// **'LibreLinkUp에서 받지 못했어요. 5분 뒤에 다시 받아요.'**
  String get cgmErrorHint;

  /// No description provided for @cgmSharedBy.
  ///
  /// In ko, this message translates to:
  /// **'{name}님이 공유 중'**
  String cgmSharedBy(String name);

  /// No description provided for @cgmAccount.
  ///
  /// In ko, this message translates to:
  /// **'계정 {account}'**
  String cgmAccount(String account);

  /// No description provided for @cgmLastSynced.
  ///
  /// In ko, this message translates to:
  /// **'마지막으로 받은 때 {time}'**
  String cgmLastSynced(String time);

  /// No description provided for @cgmSyncNow.
  ///
  /// In ko, this message translates to:
  /// **'지금 받기'**
  String get cgmSyncNow;

  /// No description provided for @cgmSynced.
  ///
  /// In ko, this message translates to:
  /// **'새 혈당 {count}개를 받았어요'**
  String cgmSynced(int count);

  /// No description provided for @cgmDisconnect.
  ///
  /// In ko, this message translates to:
  /// **'연결 끊기'**
  String get cgmDisconnect;

  /// No description provided for @cgmDisconnectConfirm.
  ///
  /// In ko, this message translates to:
  /// **'리브레 연결을 끊을까요? 이미 받은 혈당은 남아요.'**
  String get cgmDisconnectConfirm;

  /// No description provided for @cgmErrInvalidCredentials.
  ///
  /// In ko, this message translates to:
  /// **'이메일이나 비밀번호가 맞지 않아요. LibreLinkUp 앱에 로그인할 때 쓰는 정보를 넣어 주세요.'**
  String get cgmErrInvalidCredentials;

  /// No description provided for @cgmErrAcceptTerms.
  ///
  /// In ko, this message translates to:
  /// **'LibreLinkUp 앱을 열어 약관에 동의한 뒤 다시 시도해 주세요.'**
  String get cgmErrAcceptTerms;

  /// No description provided for @cgmErrVerifyEmail.
  ///
  /// In ko, this message translates to:
  /// **'LibreLinkUp 가입 메일의 인증을 마친 뒤 다시 시도해 주세요.'**
  String get cgmErrVerifyEmail;

  /// No description provided for @cgmErrNoShared.
  ///
  /// In ko, this message translates to:
  /// **'이 계정에 공유된 리브레가 없어요. LibreLinkUp 앱에서 초대를 수락했는지 확인해 주세요.'**
  String get cgmErrNoShared;

  /// No description provided for @cgmErrRateLimited.
  ///
  /// In ko, this message translates to:
  /// **'요청이 많아요. 잠시 뒤에 다시 시도해 주세요.'**
  String get cgmErrRateLimited;

  /// No description provided for @cgmErrUnavailable.
  ///
  /// In ko, this message translates to:
  /// **'LibreLinkUp에 연결하지 못했어요. 잠시 뒤에 다시 시도해 주세요.'**
  String get cgmErrUnavailable;

  /// No description provided for @cgmImportTitle.
  ///
  /// In ko, this message translates to:
  /// **'LibreView 파일 가져오기'**
  String get cgmImportTitle;

  /// No description provided for @cgmImportHint.
  ///
  /// In ko, this message translates to:
  /// **'LibreView 웹사이트에서 내려받은 혈당 CSV 파일로 지난 기록을 한 번에 넣어요.'**
  String get cgmImportHint;

  /// No description provided for @cgmImportPick.
  ///
  /// In ko, this message translates to:
  /// **'파일 고르기'**
  String get cgmImportPick;

  /// No description provided for @cgmImportConfirm.
  ///
  /// In ko, this message translates to:
  /// **'{from}부터 {to}까지 혈당 {count}개를 가져올까요?'**
  String cgmImportConfirm(int count, String from, String to);

  /// No description provided for @cgmImportAction.
  ///
  /// In ko, this message translates to:
  /// **'가져오기'**
  String get cgmImportAction;

  /// No description provided for @cgmImportDone.
  ///
  /// In ko, this message translates to:
  /// **'혈당 {count}개를 새로 가져왔어요'**
  String cgmImportDone(int count);

  /// No description provided for @cgmImportBadFile.
  ///
  /// In ko, this message translates to:
  /// **'LibreView 혈당 파일이 아니에요. LibreView에서 받은 CSV 파일을 골라 주세요.'**
  String get cgmImportBadFile;

  /// No description provided for @cgmImportEmpty.
  ///
  /// In ko, this message translates to:
  /// **'가져올 혈당이 없어요.'**
  String get cgmImportEmpty;

  /// No description provided for @cgmCardLabel.
  ///
  /// In ko, this message translates to:
  /// **'리브레 · {time}'**
  String cgmCardLabel(String time);

  /// No description provided for @cgmLast12h.
  ///
  /// In ko, this message translates to:
  /// **'최근 12시간'**
  String get cgmLast12h;

  /// No description provided for @cgmTrend1.
  ///
  /// In ko, this message translates to:
  /// **'빠르게 내려가요'**
  String get cgmTrend1;

  /// No description provided for @cgmTrend2.
  ///
  /// In ko, this message translates to:
  /// **'내려가요'**
  String get cgmTrend2;

  /// No description provided for @cgmTrend3.
  ///
  /// In ko, this message translates to:
  /// **'안정적이에요'**
  String get cgmTrend3;

  /// No description provided for @cgmTrend4.
  ///
  /// In ko, this message translates to:
  /// **'올라가요'**
  String get cgmTrend4;

  /// No description provided for @cgmTrend5.
  ///
  /// In ko, this message translates to:
  /// **'빠르게 올라가요'**
  String get cgmTrend5;

  /// No description provided for @legendCgm.
  ///
  /// In ko, this message translates to:
  /// **'리브레'**
  String get legendCgm;

  /// No description provided for @tirFromCgm.
  ///
  /// In ko, this message translates to:
  /// **'리브레 {count}개 값'**
  String tirFromCgm(int count);

  /// No description provided for @reportCgmTitle.
  ///
  /// In ko, this message translates to:
  /// **'리브레 연속 혈당'**
  String get reportCgmTitle;

  /// No description provided for @reportCgmLine.
  ///
  /// In ko, this message translates to:
  /// **'범위 안 {tir}% · 평균 {avg} mg/dL · 최저 {low} · 최고 {high} · {count}개 값'**
  String reportCgmLine(int tir, int avg, int low, int high, int count);

  /// No description provided for @reportCgmHint.
  ///
  /// In ko, this message translates to:
  /// **'선은 리브레가 15분마다 잰 값, 점은 직접 잰 값이에요.'**
  String get reportCgmHint;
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
      <String>['en', 'ja', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
