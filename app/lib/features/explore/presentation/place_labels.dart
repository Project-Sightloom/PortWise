import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/place.dart';

String categoryLabel(AppLocalizations labels, PlaceCategory category) =>
    switch (category) {
      PlaceCategory.attraction => labels.catAttractions,
      PlaceCategory.food => labels.catFood,
      PlaceCategory.shopping => labels.catShopping,
      PlaceCategory.transport => labels.catTransport,
      PlaceCategory.medical => labels.catMedical,
      PlaceCategory.welfare => labels.catWelfare,
    };

IconData categoryIcon(PlaceCategory category) => switch (category) {
  PlaceCategory.attraction => Icons.museum_outlined,
  PlaceCategory.food => Icons.restaurant_outlined,
  PlaceCategory.shopping => Icons.storefront_outlined,
  PlaceCategory.transport => Icons.directions_bus_outlined,
  PlaceCategory.medical => Icons.medical_services_outlined,
  PlaceCategory.welfare => Icons.handshake_outlined,
};

String priceLabel(AppLocalizations labels, int? price) => switch (price) {
  null => labels.priceUnknown,
  0 => labels.priceFree,
  _ => labels.priceUsd('$price'),
};

/// Category, price and, only when known, distance.
String placeSummary(AppLocalizations labels, Place place) => [
  categoryLabel(labels, place.category),
  priceLabel(labels, place.priceUsd),
  if (place.distanceKm case final km?) labels.distanceKm('$km'),
].join(' · ');
