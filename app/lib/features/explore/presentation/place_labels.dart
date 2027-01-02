import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/place.dart';
import '../domain/place_query.dart';

String categoryLabel(AppLocalizations labels, PlaceCategory category) =>
    switch (category) {
      PlaceCategory.attraction => labels.catAttractions,
      PlaceCategory.locality => labels.catLocality,
      PlaceCategory.food => labels.catFood,
      PlaceCategory.shopping => labels.catShopping,
      PlaceCategory.transport => labels.catTransport,
      PlaceCategory.connectivity => labels.catConnectivity,
      PlaceCategory.money => labels.catMoney,
      PlaceCategory.medical => labels.catMedical,
      PlaceCategory.welfare => labels.catWelfare,
      PlaceCategory.facility => labels.catFacility,
      PlaceCategory.entertainment => labels.catEntertainment,
      PlaceCategory.nature => labels.catNature,
    };

IconData categoryIcon(PlaceCategory category) => switch (category) {
  PlaceCategory.attraction => Icons.museum_outlined,
  PlaceCategory.locality => Icons.location_city_outlined,
  PlaceCategory.food => Icons.restaurant_outlined,
  PlaceCategory.shopping => Icons.storefront_outlined,
  PlaceCategory.transport => Icons.directions_bus_outlined,
  PlaceCategory.connectivity => Icons.sim_card_outlined,
  PlaceCategory.money => Icons.atm_outlined,
  PlaceCategory.medical => Icons.medical_services_outlined,
  PlaceCategory.welfare => Icons.handshake_outlined,
  PlaceCategory.facility => Icons.anchor_outlined,
  PlaceCategory.entertainment => Icons.theaters_outlined,
  PlaceCategory.nature => Icons.park_outlined,
};

String travelLabel(AppLocalizations labels, TravelMode mode) => switch (mode) {
  TravelMode.walk => labels.modeWalk,
  TravelMode.taxi => labels.modeTaxi,
  TravelMode.transit => labels.modeTransit,
};

String sortLabel(AppLocalizations labels, PlaceSort sort) => switch (sort) {
  PlaceSort.nearest => labels.sortNearest,
  PlaceSort.cheapest => labels.sortCheapest,
  PlaceSort.popular => labels.sortPopular,
};

String priceLabel(AppLocalizations labels, int? price) => switch (price) {
  null => labels.priceUnknown,
  0 => labels.priceFree,
  _ => labels.priceUsd('$price'),
};

/// Category, price and, only when known, distance.
String placeSummary(AppLocalizations labels, Place place) => [
  categoryLabel(labels, place.category),
  if (place.priceUsd != null) priceLabel(labels, place.priceUsd),
  if (place.distanceKm case final km?) labels.distanceKm('$km'),
].join(' · ');

/// Minutes after midnight as the device writes times.
String clockLabel(BuildContext context, int minutes) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: minutes ~/ 60 % 24, minute: minutes % 60),
    );
