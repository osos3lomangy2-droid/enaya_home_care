import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/logging/app_logger.dart';

/// Persists returning-customer booking preferences (city, ID type, address,
/// preferred prepaid payment method) so repeat bookings take seconds.
class BookingPreferences {
  final String cityKey;
  final String idType;
  final String address;
  final String paymentMethod;

  const BookingPreferences({
    this.cityKey = 'riyadh',
    this.idType = 'citizen',
    this.address = '',
    this.paymentMethod = 'card_pos',
  });
}

class BookingPreferencesStore {
  static const _kCityKey = 'hc_booking_last_city';
  static const _kIdTypeKey = 'hc_booking_last_id_type';
  static const _kAddressKey = 'hc_booking_last_address';
  static const _kPaymentKey = 'hc_booking_last_payment';

  static Future<BookingPreferences> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return BookingPreferences(
        cityKey: prefs.getString(_kCityKey) ?? 'riyadh',
        idType: prefs.getString(_kIdTypeKey) ?? 'citizen',
        address: prefs.getString(_kAddressKey) ?? '',
        paymentMethod: prefs.getString(_kPaymentKey) ?? 'card_pos',
      );
    } catch (e) {
      AppLogger.warn('BookingPreferencesStore', 'Failed to load preferences', e);
      return const BookingPreferences();
    }
  }

  static Future<void> save({
    required String cityKey,
    required String idType,
    required String address,
    required String paymentMethod,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kCityKey, cityKey);
      await prefs.setString(_kIdTypeKey, idType);
      if (address.trim().isNotEmpty) {
        await prefs.setString(_kAddressKey, address.trim());
      }
      await prefs.setString(_kPaymentKey, paymentMethod);
    } catch (e) {
      AppLogger.warn('BookingPreferencesStore', 'Failed to save preferences', e);
    }
  }
}
