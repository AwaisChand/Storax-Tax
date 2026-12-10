import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../view_models/auth_view_model/auth_view_model.dart';

/// Gasoline-only distance labels. US accounts see miles; Canada stays in KM.
class GasolineDistance {
  static const double kmToMiles = 0.621371;

  static bool isUsAccount(BuildContext context) {
    final country =
        Provider.of<AuthViewModel>(context, listen: false).user?.regCountry ??
        '';
    return country.toLowerCase() == 'us';
  }

  static String unitLabel(BuildContext context, {bool uppercase = false}) {
    if (isUsAccount(context)) {
      return uppercase ? 'MILES' : 'miles';
    }
    return uppercase ? 'KM' : 'km';
  }

  static String replaceKmWord(String text, BuildContext context) {
    if (!isUsAccount(context)) return text;
    return text.replaceAll('KM', 'MILES').replaceAll('km', 'miles');
  }

  static double fromKm(num? km, BuildContext context) {
    final value = (km ?? 0).toDouble().abs();
    if (!isUsAccount(context)) return value;
    return value * kmToMiles;
  }

  /// Value posted to `total_distance_km`. USA sends miles; Canada sends km.
  static double toApiDistance(num? km, BuildContext context) {
    return double.parse(fromKm(km, context).toStringAsFixed(1));
  }

  static double storedValue(dynamic value) {
    if (value is num) return value.toDouble().abs();
    final match = RegExp(r'[\d.]+').firstMatch(value?.toString() ?? '');
    return (double.tryParse(match?.group(0) ?? '') ?? 0).abs();
  }

  static String formatFromKm(
    num? km,
    BuildContext context, {
    int fractionDigits = 1,
    bool uppercase = false,
  }) {
    return '${fromKm(km, context).toStringAsFixed(fractionDigits)} '
        '${unitLabel(context, uppercase: uppercase)}';
  }

  static String formatNumberFromKm(
    dynamic value,
    BuildContext context, {
    int fractionDigits = 2,
  }) {
    return storedValue(value).toStringAsFixed(fractionDigits);
  }

  static String formatStored(
    dynamic value,
    BuildContext context, {
    int fractionDigits = 1,
    bool uppercase = false,
  }) {
    return '${storedValue(value).toStringAsFixed(fractionDigits)} '
        '${unitLabel(context, uppercase: uppercase)}';
  }

  /// API / list strings. Strings labeled km are converted for USA.
  static String formatMixedDistance(String? raw, BuildContext context) {
    if (raw == null || raw.trim().isEmpty) return '';
    if (!isUsAccount(context)) return raw;
    final kmMatch = RegExp(r'([\d.]+)\s*(km|KM)\b').firstMatch(raw);
    if (kmMatch != null) {
      return formatFromKm(
        double.tryParse(kmMatch.group(1)!) ?? 0,
        context,
        fractionDigits: 2,
        uppercase: kmMatch.group(2) == 'KM',
      );
    }
    final asNum = double.tryParse(raw.trim());
    if (asNum != null) {
      return formatStored(asNum, context, fractionDigits: 2);
    }
    return replaceKmWord(raw, context);
  }
}
