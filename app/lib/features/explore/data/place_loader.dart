import '../domain/place.dart';

/// Supplies the places Explore shows. Connect verified data here.
typedef PlaceLoader = Future<List<Place>> Function();

/// No verified source is connected yet.
Future<List<Place>> noVerifiedPlaces() async => const [];
