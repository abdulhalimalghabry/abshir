import 'package:abshir_ui/abshir_ui.dart';

/// Customer screen inventory. IDs are stable.
abstract final class S {
  static const s01 = ScreenSpec('S01', 'Splash', 'Load config, check sign-in, force-update gate.');
  static const s02 = ScreenSpec('S02', 'Language & zone', 'Pick a language and Moyale Kenya or Ethiopia.');
  static const s03 = ScreenSpec('S03', 'Welcome', 'Three short slides about food, tracking and paying.');
  static const s04 = ScreenSpec('S04', 'Phone sign-in', 'Enter your phone number.');
  static const s05 = ScreenSpec('S05', 'Verify code', 'Enter the SMS code.');
  static const s06 = ScreenSpec('S06', 'Your name', 'Finish your profile.');
  static const s07 = ScreenSpec('S07', 'Location access', 'Explain and request GPS, or enter manually.');
  static const s08 = ScreenSpec('S08', 'Pick on map', 'Drop a pin for delivery.');
  static const s09 = ScreenSpec('S09', 'Address details', 'Landmark, directions and label.');
  static const s10 = ScreenSpec('S10', 'Home', 'Discover food and offers nearby.');
  static const s11 = ScreenSpec('S11', 'Campaign', 'A themed collection of offers.');
  static const s12 = ScreenSpec('S12', 'Search', 'Type a dish or restaurant.');
  static const s13 = ScreenSpec('S13', 'Search results', 'Restaurants and dishes matching your search.');
  static const s14 = ScreenSpec('S14', 'Sort & filter', 'Narrow the results.');
  static const s15 = ScreenSpec('S15', 'Category', 'Restaurants in one category.');
  static const s16 = ScreenSpec('S16', 'Restaurant', 'Browse the menu.');
  static const s17 = ScreenSpec('S17', 'Dish options', 'Customise and add to basket.');
  static const s18 = ScreenSpec('S18', 'Basket', 'Review what you are ordering.');
  static const s19 = ScreenSpec('S19', 'Checkout', 'Confirm address, payment and place the order.');
  static const s20 = ScreenSpec('S20', 'Payment method', 'Cash, M-Pesa, Telebirr or wallet.');
  static const s21 = ScreenSpec('S21', 'Vouchers', 'Apply a voucher.');
  static const s22 = ScreenSpec('S22', 'Waiting for payment', 'Approve the payment on your phone.');
  static const s23 = ScreenSpec('S23', 'Order placed', 'Confirmation.');
  static const s24 = ScreenSpec('S24', 'Track order', 'Follow your order live.');
  static const s25 = ScreenSpec('S25', 'Orders', 'Active and past orders.');
  static const s26 = ScreenSpec('S26', 'Order details', 'Receipt and timeline.');
  static const s27 = ScreenSpec('S27', 'Rate order', 'Rate the food and the rider.');
  static const s28 = ScreenSpec('S28', 'Help centre', 'Answers and contact options.');
  static const s29 = ScreenSpec('S29', 'Report a problem', 'Missing items, wrong items, never arrived.');
  static const s30 = ScreenSpec('S30', 'Support chat', 'Talk to the Abshir team.');
  static const s31 = ScreenSpec('S31', 'Account', 'Your profile and settings.');
  static const s32 = ScreenSpec('S32', 'Saved addresses', 'Manage delivery addresses.');
  static const s33 = ScreenSpec('S33', 'Wallet', 'Balance and refunds.');
  static const s34 = ScreenSpec('S34', 'My vouchers', 'Available, used and expired.');
  static const s35 = ScreenSpec('S35', 'Favourites', 'Saved restaurants.');
  static const s36 = ScreenSpec('S36', 'Notifications', 'Order and offer messages.');
  static const s37 = ScreenSpec('S37', 'Settings', 'Language, notifications, data saver, legal.');
  static const s38 = ScreenSpec('S38', 'Delete account', 'Remove your account and data.');
  static const s39 = ScreenSpec('S39', 'Offer terms', 'Rules for a campaign.');
  static const s41 = ScreenSpec('S41', 'Outside delivery area', 'We do not deliver here yet.');
  static const s43 = ScreenSpec('S43', 'Update required', 'A newer version is needed.');
  static const s44 = ScreenSpec('S44', 'Invite friends', 'Share your invite code.');
}
