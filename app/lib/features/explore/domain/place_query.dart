import 'place.dart';

enum PlaceSort { nearest, cheapest, popular }

/// What the user is looking for. Null filters are switched off.
class PlaceQuery {
  const PlaceQuery({
    this.text = '',
    this.category,
    this.maxPriceUsd,
    this.maxKm,
    this.openNow = false,
    this.openAt,
    this.mode,
    this.maxVisitMinutes,
    this.recommendedOnly = false,
    this.recentOnly = false,
    this.offlineOnly = false,
    this.savedOnly = false,
    this.sort = PlaceSort.nearest,
  });

  final String text;
  final PlaceCategory? category;

  /// Zero asks for free places only.
  final int? maxPriceUsd;
  final double? maxKm;
  final bool openNow;

  /// A chosen time in minutes after midnight. Takes priority over [openNow].
  final int? openAt;
  final TravelMode? mode;
  final int? maxVisitMinutes;
  final bool recommendedOnly;
  final bool recentOnly;
  final bool offlineOnly;
  final bool savedOnly;
  final PlaceSort sort;

  /// How many filters from the filter sheet are switched on.
  int get activeFilters => [
    maxPriceUsd != null,
    maxKm != null,
    openNow || openAt != null,
    mode != null,
    maxVisitMinutes != null,
    recommendedOnly,
    recentOnly,
    offlineOnly,
    savedOnly,
  ].where((on) => on).length;

  /// Keeps every filter and changes only the search box or category.
  PlaceQuery browse({String? text, required PlaceCategory? category}) =>
      PlaceQuery(
        text: text ?? this.text,
        category: category,
        maxPriceUsd: maxPriceUsd,
        maxKm: maxKm,
        openNow: openNow,
        openAt: openAt,
        mode: mode,
        maxVisitMinutes: maxVisitMinutes,
        recommendedOnly: recommendedOnly,
        recentOnly: recentOnly,
        offlineOnly: offlineOnly,
        savedOnly: savedOnly,
        sort: sort,
      );
}
