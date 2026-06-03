import 'package:cloud_firestore/cloud_firestore.dart';

/// Builds country filter options from live Firestore catalog data.
abstract final class CountriesCatalog {
  static const allCountriesLabel = 'All countries';

  /// Distinct countries from [markets] and [products], sorted, with [allCountriesLabel] first.
  static Stream<List<String>> watchOptions() {
    return FirebaseFirestore.instance.collection('markets').snapshots().map((snapshot) {
      final countries = <String>{};
      for (final doc in snapshot.docs) {
        final country = doc.data()['country'] as String?;
        if (country != null && country.trim().isNotEmpty) {
          countries.add(country.trim());
        }
      }
      final sorted = countries.toList()..sort();
      return [allCountriesLabel, ...sorted];
    });
  }

  /// True when [query] is empty or the show-all sentinel.
  static bool isShowAll(String query) {
    final trimmed = query.trim();
    return trimmed.isEmpty || trimmed.toLowerCase() == allCountriesLabel.toLowerCase();
  }

  /// Whether [query] exactly matches a known country option (not "All countries").
  static bool isExactCountry(String query, List<String> options) {
    if (isShowAll(query)) {
      return false;
    }
    return options.contains(query.trim());
  }

  /// Case-insensitive match: exact country or typed substring (e.g. "Pak" → Pakistan).
  static bool matchesCountry(String? documentCountry, String query) {
    if (isShowAll(query)) {
      return true;
    }
    final value = (documentCountry ?? '').trim().toLowerCase();
    final needle = query.trim().toLowerCase();
    if (value.isEmpty || needle.isEmpty) {
      return false;
    }
    return value == needle || value.contains(needle);
  }
}
