import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'ab_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AbL10n
/// returned by `AbL10n.of(context)`.
///
/// Applications need to include `AbL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/ab_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AbL10n.localizationsDelegates,
///   supportedLocales: AbL10n.supportedLocales,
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
/// be consistent with the languages listed in the AbL10n.supportedLocales
/// property.
abstract class AbL10n {
  AbL10n(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AbL10n of(BuildContext context) {
    return Localizations.of<AbL10n>(context, AbL10n)!;
  }

  static const LocalizationsDelegate<AbL10n> delegate = _AbL10nDelegate();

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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Abshir'**
  String get appName;

  /// No description provided for @slogan.
  ///
  /// In en, this message translates to:
  /// **'Good Food • A Brighter Day'**
  String get slogan;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get actionSeeAll;

  /// No description provided for @actionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// No description provided for @actionApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get actionApply;

  /// No description provided for @actionReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get actionReset;

  /// No description provided for @actionContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get actionContactSupport;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @navMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get navMenu;

  /// No description provided for @navStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get navStore;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navInsights;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search dishes or restaurants'**
  String get searchHint;

  /// No description provided for @searchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search restaurants and dishes'**
  String get searchLabel;

  /// No description provided for @deliverTo.
  ///
  /// In en, this message translates to:
  /// **'Deliver to'**
  String get deliverTo;

  /// No description provided for @setLocation.
  ///
  /// In en, this message translates to:
  /// **'Set your location'**
  String get setLocation;

  /// No description provided for @storeOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get storeOpen;

  /// No description provided for @storeBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get storeBusy;

  /// No description provided for @storeClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get storeClosed;

  /// No description provided for @storeBusyLonger.
  ///
  /// In en, this message translates to:
  /// **'Busy · longer wait'**
  String get storeBusyLonger;

  /// No description provided for @storeOpensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens {time}'**
  String storeOpensAt(String time);

  /// No description provided for @storeNew.
  ///
  /// In en, this message translates to:
  /// **'New on Abshir'**
  String get storeNew;

  /// No description provided for @freeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Free delivery'**
  String get freeDelivery;

  /// No description provided for @deliveryFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery {fee}'**
  String deliveryFee(String fee);

  /// No description provided for @minOrder.
  ///
  /// In en, this message translates to:
  /// **'Min. order {amount}'**
  String minOrder(String amount);

  /// No description provided for @etaRange.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max} min'**
  String etaRange(int min, int max);

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKm(String km);

  /// No description provided for @ratingValue.
  ///
  /// In en, this message translates to:
  /// **'{rating}'**
  String ratingValue(String rating);

  /// No description provided for @storeCardSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name}, {status}, {eta}, {fee}'**
  String storeCardSemantics(String name, String status, String eta, String fee);

  /// No description provided for @soldOut.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get soldOut;

  /// No description provided for @customisable.
  ///
  /// In en, this message translates to:
  /// **'Customisable'**
  String get customisable;

  /// No description provided for @popular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get popular;

  /// No description provided for @addToCartLabel.
  ///
  /// In en, this message translates to:
  /// **'Add {item} to basket'**
  String addToCartLabel(String item);

  /// No description provided for @removeOneLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove one {item}'**
  String removeOneLabel(String item);

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity {count}'**
  String quantityLabel(int count);

  /// No description provided for @discountBadge.
  ///
  /// In en, this message translates to:
  /// **'−{percent}%'**
  String discountBadge(int percent);

  /// No description provided for @viewBasket.
  ///
  /// In en, this message translates to:
  /// **'View basket'**
  String get viewBasket;

  /// No description provided for @basketItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String basketItems(int count);

  /// No description provided for @addMoreForMinimum.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} more to order'**
  String addMoreForMinimum(String amount);

  /// No description provided for @priceSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get priceSubtotal;

  /// No description provided for @priceDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get priceDelivery;

  /// No description provided for @priceService.
  ///
  /// In en, this message translates to:
  /// **'Service fee'**
  String get priceService;

  /// No description provided for @priceDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get priceDiscount;

  /// No description provided for @priceTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get priceTotal;

  /// No description provided for @stepPlaced.
  ///
  /// In en, this message translates to:
  /// **'Order placed'**
  String get stepPlaced;

  /// No description provided for @stepPreparing.
  ///
  /// In en, this message translates to:
  /// **'Restaurant is preparing'**
  String get stepPreparing;

  /// No description provided for @stepReady.
  ///
  /// In en, this message translates to:
  /// **'Ready for pickup'**
  String get stepReady;

  /// No description provided for @stepOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get stepOnTheWay;

  /// No description provided for @stepDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get stepDelivered;

  /// No description provided for @stepReadyToCollect.
  ///
  /// In en, this message translates to:
  /// **'Ready to collect'**
  String get stepReadyToCollect;

  /// No description provided for @orderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get orderCancelled;

  /// No description provided for @stepSemantics.
  ///
  /// In en, this message translates to:
  /// **'Step {index} of {total}, {label}'**
  String stepSemantics(int index, int total, String label);

  /// No description provided for @deliveryPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Your delivery code'**
  String get deliveryPinTitle;

  /// No description provided for @deliveryPinHint.
  ///
  /// In en, this message translates to:
  /// **'Share this code with your rider only once your food is in your hands.'**
  String get deliveryPinHint;

  /// No description provided for @orderAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get orderAccept;

  /// No description provided for @orderMarkReady.
  ///
  /// In en, this message translates to:
  /// **'Mark ready'**
  String get orderMarkReady;

  /// No description provided for @orderReadyIn.
  ///
  /// In en, this message translates to:
  /// **'Ready in {minutes} min'**
  String orderReadyIn(int minutes);

  /// No description provided for @orderItemsTotal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}} · {total}'**
  String orderItemsTotal(int count, String total);

  /// No description provided for @tagLargeOrder.
  ///
  /// In en, this message translates to:
  /// **'Large order'**
  String get tagLargeOrder;

  /// No description provided for @tagAbshirDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery by Abshir'**
  String get tagAbshirDelivery;

  /// No description provided for @tagOwnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Own delivery'**
  String get tagOwnDelivery;

  /// No description provided for @tagPickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get tagPickup;

  /// No description provided for @tagNeedsFix.
  ///
  /// In en, this message translates to:
  /// **'Needs fix'**
  String get tagNeedsFix;

  /// No description provided for @expiresIn.
  ///
  /// In en, this message translates to:
  /// **'expires in {time}'**
  String expiresIn(String time);

  /// No description provided for @statusOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get statusOnline;

  /// No description provided for @statusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get statusOffline;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing saved info.'**
  String get offlineBanner;

  /// No description provided for @offlineBannerPartner.
  ///
  /// In en, this message translates to:
  /// **'No connection. You could miss new orders.'**
  String get offlineBannerPartner;

  /// No description provided for @errorGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGenericTitle;

  /// No description provided for @errorGenericBody.
  ///
  /// In en, this message translates to:
  /// **'Please try again in a moment.'**
  String get errorGenericBody;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach Abshir. Check your connection.'**
  String get errorNetwork;

  /// No description provided for @vsPrevious.
  ///
  /// In en, this message translates to:
  /// **'vs previous period'**
  String get vsPrevious;

  /// No description provided for @noDataYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get noDataYet;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'This screen is planned and will arrive in a later build.'**
  String get comingSoonBody;

  /// No description provided for @screenNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that page.'**
  String get screenNotFound;

  /// No description provided for @homeNearbyTitle.
  ///
  /// In en, this message translates to:
  /// **'Restaurants near you'**
  String get homeNearbyTitle;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No restaurants here yet'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'We\'re adding kitchens in your area. Check back soon.'**
  String get homeEmptyBody;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @partnerTabNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get partnerTabNew;

  /// No description provided for @partnerTabPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get partnerTabPreparing;

  /// No description provided for @partnerTabReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get partnerTabReady;

  /// No description provided for @partnerEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get partnerEmptyTitle;

  /// No description provided for @partnerEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'New orders will appear here with a sound alert.'**
  String get partnerEmptyBody;

  /// No description provided for @riderGoOnline.
  ///
  /// In en, this message translates to:
  /// **'Go online'**
  String get riderGoOnline;

  /// No description provided for @riderGoOffline.
  ///
  /// In en, this message translates to:
  /// **'Go offline'**
  String get riderGoOffline;

  /// No description provided for @riderWaiting.
  ///
  /// In en, this message translates to:
  /// **'Looking for deliveries near you…'**
  String get riderWaiting;

  /// No description provided for @riderOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Go online to start receiving deliveries.'**
  String get riderOfflineHint;
}

class _AbL10nDelegate extends LocalizationsDelegate<AbL10n> {
  const _AbL10nDelegate();

  @override
  Future<AbL10n> load(Locale locale) {
    return SynchronousFuture<AbL10n>(lookupAbL10n(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AbL10nDelegate old) => false;
}

AbL10n lookupAbL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AbL10nEn();
  }

  throw FlutterError(
    'AbL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
