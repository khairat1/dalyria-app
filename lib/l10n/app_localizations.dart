import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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
    Locale('ar'),
    Locale('en'),
  ];

  /// The app name
  ///
  /// In ar, this message translates to:
  /// **'دليريا'**
  String get appName;

  /// Bottom bar: Home tab
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navHome;

  /// Bottom bar: Discover tab
  ///
  /// In ar, this message translates to:
  /// **'اكتشف'**
  String get navDiscover;

  /// Bottom bar: Map tab
  ///
  /// In ar, this message translates to:
  /// **'الخريطة'**
  String get navMap;

  /// Bottom bar: Saved places tab
  ///
  /// In ar, this message translates to:
  /// **'المحفوظات'**
  String get navSaved;

  /// Bottom bar: Profile tab
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get navProfile;

  /// Small grey label above the area name in the Home header
  ///
  /// In ar, this message translates to:
  /// **'موقعك الحالي'**
  String get currentLocation;

  /// Hint in the Discover search field
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن مكان أو منطقة'**
  String get searchPlacesHint;

  /// Hint in the area picker search field
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن منطقة'**
  String get searchAreaHint;

  /// Title of the area picker
  ///
  /// In ar, this message translates to:
  /// **'اختر المنطقة'**
  String get chooseArea;

  /// Area picker: no area filter
  ///
  /// In ar, this message translates to:
  /// **'جميع المناطق'**
  String get allAreas;

  /// Section title: popular area chips
  ///
  /// In ar, this message translates to:
  /// **'مناطق شائعة'**
  String get popularAreas;

  /// Section title: neighborhoods without a confirmed district
  ///
  /// In ar, this message translates to:
  /// **'مناطق أخرى'**
  String get otherAreas;

  /// Category chip: no category filter
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get allCategories;

  /// Empty list message
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أماكن مطابقة'**
  String get noPlacesFound;

  /// Empty area search message
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مناطق مطابقة'**
  String get noAreasFound;

  /// Shown when loading from the server fails
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل البيانات'**
  String get loadError;

  /// Retry button
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// Title of the place detail screen
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل المكان'**
  String get placeDetails;

  /// Place detail: address label
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get addressLabel;

  /// Place detail: phone label
  ///
  /// In ar, this message translates to:
  /// **'الهاتف'**
  String get phoneLabel;

  /// Shown when a place has no ratings
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تقييمات بعد'**
  String get noRatingsYet;

  /// Home: categories section title
  ///
  /// In ar, this message translates to:
  /// **'تصفح حسب الفئة'**
  String get browseByCategory;

  /// Home: short welcome line
  ///
  /// In ar, this message translates to:
  /// **'اكتشف أماكن الطعام في دمشق'**
  String get homeTagline;

  /// City name on Home
  ///
  /// In ar, this message translates to:
  /// **'دمشق'**
  String get cityDamascus;

  /// Home: featured places section title
  ///
  /// In ar, this message translates to:
  /// **'مختارات لك'**
  String get featuredPlaces;

  /// Link next to a section title: show everything
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get seeAll;

  /// Discover: title above the category cards
  ///
  /// In ar, this message translates to:
  /// **'ماذا تريد أن تأكل؟'**
  String get whatToEat;

  /// Discover: card/title for every category
  ///
  /// In ar, this message translates to:
  /// **'كل الفئات'**
  String get allCategoriesTitle;

  /// Place detail: open directions in Google Maps
  ///
  /// In ar, this message translates to:
  /// **'الاتجاهات'**
  String get directions;

  /// Place detail: call the place
  ///
  /// In ar, this message translates to:
  /// **'اتصال'**
  String get callAction;

  /// Place detail: description title
  ///
  /// In ar, this message translates to:
  /// **'عن المكان'**
  String get aboutPlace;

  /// Place detail: info card title
  ///
  /// In ar, this message translates to:
  /// **'معلومات المكان'**
  String get placeInfo;

  /// Place detail: location row label
  ///
  /// In ar, this message translates to:
  /// **'العنوان والموقع'**
  String get locationLabel;

  /// Place detail: price row label
  ///
  /// In ar, this message translates to:
  /// **'مستوى الأسعار'**
  String get priceLevelLabel;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get signIn;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخولك لحفظ الأماكن'**
  String get signInToSave;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخولك لكتابة تقييم'**
  String get signInToReview;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخولك لتحفظ أماكنك المفضلة وتقيّم الأماكن.'**
  String get signInPrompt;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'فشل تسجيل الدخول. حاول مرة أخرى.'**
  String get signInFailed;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بك في دليريا'**
  String get welcomeTitle;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'المتابعة عبر Google'**
  String get continueWithGoogle;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'التفضيلات'**
  String get preferencesTitle;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get languageLabel;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'الدعم'**
  String get supportTitle;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'فحص الإعدادات'**
  String get setupCheck;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'مستخدم دليريا'**
  String get anonymousUser;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ ما. حاول مرة أخرى.'**
  String get genericError;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخولك لعرض محفوظاتك'**
  String get savedSignInTitle;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أماكن محفوظة بعد'**
  String get savedEmptyTitle;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'اضغط على علامة الحفظ في أي مكان ليظهر هنا.'**
  String get savedEmptyBody;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'التقييمات والآراء'**
  String get reviewsTitle;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'اكتب تقييماً'**
  String get writeReview;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'عدّل تقييمك'**
  String get editReview;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'تقييمك'**
  String get yourRating;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'شاركنا تجربتك (اختياري)'**
  String get reviewHint;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get submitReview;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'حذف تقييمي'**
  String get deleteReview;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'كن أول من يقيّم هذا المكان'**
  String get noReviewsYet;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'شكراً! تم حفظ تقييمك.'**
  String get reviewSaved;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'تم حذف تقييمك.'**
  String get reviewDeleted;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'مفتوح الآن'**
  String get openNow;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'مغلق'**
  String get closedNow;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'ساعات العمل'**
  String get hoursLabel;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notificationsLabel;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'المنطقة الافتراضية'**
  String get defaultAreaLabel;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'عن دليريا'**
  String get aboutApp;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'دليريا تساعدك على اكتشاف أماكن الطعام في دمشق. الإصدار 1.0، مشروع تخرج.'**
  String get aboutBody;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'محفوظات'**
  String get savedStat;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'تقييماتي'**
  String get ratingsStat;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'ابحث في هذه المنطقة'**
  String get mapSearchHint;

  /// UI text
  ///
  /// In ar, this message translates to:
  /// **'الأقرب'**
  String get nearestSort;

  /// Small tag on the ad banner
  ///
  /// In ar, this message translates to:
  /// **'إعلان'**
  String get adTag;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
