// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'ab_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AbL10nEn extends AbL10n {
  AbL10nEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Abshir';

  @override
  String get slogan => 'Good Food • A Brighter Day';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionClose => 'Close';

  @override
  String get actionSeeAll => 'See all';

  @override
  String get actionClear => 'Clear';

  @override
  String get actionApply => 'Apply';

  @override
  String get actionReset => 'Reset';

  @override
  String get actionContactSupport => 'Contact support';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navOrders => 'Orders';

  @override
  String get navAccount => 'Account';

  @override
  String get navMenu => 'Menu';

  @override
  String get navStore => 'Store';

  @override
  String get navInsights => 'Insights';

  @override
  String get navMore => 'More';

  @override
  String get searchHint => 'Search dishes or restaurants';

  @override
  String get searchLabel => 'Search restaurants and dishes';

  @override
  String get deliverTo => 'Deliver to';

  @override
  String get setLocation => 'Set your location';

  @override
  String get storeOpen => 'Open';

  @override
  String get storeBusy => 'Busy';

  @override
  String get storeClosed => 'Closed';

  @override
  String get storeBusyLonger => 'Busy · longer wait';

  @override
  String storeOpensAt(String time) {
    return 'Opens $time';
  }

  @override
  String get storeNew => 'New on Abshir';

  @override
  String get freeDelivery => 'Free delivery';

  @override
  String deliveryFee(String fee) {
    return 'Delivery $fee';
  }

  @override
  String minOrder(String amount) {
    return 'Min. order $amount';
  }

  @override
  String etaRange(int min, int max) {
    return '$min–$max min';
  }

  @override
  String distanceKm(String km) {
    return '$km km';
  }

  @override
  String ratingValue(String rating) {
    return '$rating';
  }

  @override
  String storeCardSemantics(String name, String status, String eta, String fee) {
    return '$name, $status, $eta, $fee';
  }

  @override
  String get soldOut => 'Sold out';

  @override
  String get customisable => 'Customisable';

  @override
  String get popular => 'Popular';

  @override
  String addToCartLabel(String item) {
    return 'Add $item to basket';
  }

  @override
  String removeOneLabel(String item) {
    return 'Remove one $item';
  }

  @override
  String quantityLabel(int count) {
    return 'Quantity $count';
  }

  @override
  String discountBadge(int percent) {
    return '−$percent%';
  }

  @override
  String get viewBasket => 'View basket';

  @override
  String basketItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count items', one: '1 item');
    return '$_temp0';
  }

  @override
  String addMoreForMinimum(String amount) {
    return 'Add $amount more to order';
  }

  @override
  String get priceSubtotal => 'Subtotal';

  @override
  String get priceDelivery => 'Delivery';

  @override
  String get priceService => 'Service fee';

  @override
  String get priceDiscount => 'Discount';

  @override
  String get priceTotal => 'Total';

  @override
  String get stepPlaced => 'Order placed';

  @override
  String get stepPreparing => 'Restaurant is preparing';

  @override
  String get stepReady => 'Ready for pickup';

  @override
  String get stepOnTheWay => 'On the way';

  @override
  String get stepDelivered => 'Delivered';

  @override
  String get stepReadyToCollect => 'Ready to collect';

  @override
  String get orderCancelled => 'Order cancelled';

  @override
  String stepSemantics(int index, int total, String label) {
    return 'Step $index of $total, $label';
  }

  @override
  String get deliveryPinTitle => 'Your delivery code';

  @override
  String get deliveryPinHint => 'Share this code with your rider only once your food is in your hands.';

  @override
  String get orderAccept => 'Accept';

  @override
  String get orderMarkReady => 'Mark ready';

  @override
  String orderReadyIn(int minutes) {
    return 'Ready in $minutes min';
  }

  @override
  String orderItemsTotal(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count items', one: '1 item');
    return '$_temp0 · $total';
  }

  @override
  String get tagLargeOrder => 'Large order';

  @override
  String get tagAbshirDelivery => 'Delivery by Abshir';

  @override
  String get tagOwnDelivery => 'Own delivery';

  @override
  String get tagPickup => 'Pickup';

  @override
  String get tagNeedsFix => 'Needs fix';

  @override
  String expiresIn(String time) {
    return 'expires in $time';
  }

  @override
  String get statusOnline => 'Online';

  @override
  String get statusOffline => 'Offline';

  @override
  String get offlineBanner => 'You\'re offline. Showing saved info.';

  @override
  String get offlineBannerPartner => 'No connection. You could miss new orders.';

  @override
  String get errorGenericTitle => 'Something went wrong';

  @override
  String get errorGenericBody => 'Please try again in a moment.';

  @override
  String get errorNetwork => 'Can\'t reach Abshir. Check your connection.';

  @override
  String get vsPrevious => 'vs previous period';

  @override
  String get noDataYet => 'Nothing yet';

  @override
  String get comingSoonTitle => 'Coming soon';

  @override
  String get comingSoonBody => 'This screen is planned and will arrive in a later build.';

  @override
  String get screenNotFound => 'We couldn\'t find that page.';

  @override
  String get homeNearbyTitle => 'Restaurants near you';

  @override
  String get homeEmptyTitle => 'No restaurants here yet';

  @override
  String get homeEmptyBody => 'We\'re adding kitchens in your area. Check back soon.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get partnerTabNew => 'New';

  @override
  String get partnerTabPreparing => 'Preparing';

  @override
  String get partnerTabReady => 'Ready';

  @override
  String get partnerEmptyTitle => 'All caught up';

  @override
  String get partnerEmptyBody => 'New orders will appear here with a sound alert.';

  @override
  String get riderGoOnline => 'Go online';

  @override
  String get riderGoOffline => 'Go offline';

  @override
  String get riderWaiting => 'Looking for deliveries near you…';

  @override
  String get riderOfflineHint => 'You\'re offline. Go online to start receiving deliveries.';
}
