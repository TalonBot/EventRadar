import 'package:latlong2/latlong.dart';

/// Exact reviewed source venue aliases. These are venue positions, not stages,
/// entrances or inferred event coordinates. Unknown names never get a city pin.
class ReviewedVenue {
  const ReviewedVenue(this.aliases, this.point, this.source);
  final List<String> aliases;
  final LatLng point;
  final String source;
}

const mariborVenues = [
  ReviewedVenue(
    ['Glavni trg Maribor', 'Glavni trg, Maribor'],
    LatLng(46.5574944, 15.6453583),
    'https://www.wikidata.org/wiki/Q15243871',
  ),
  ReviewedVenue(
    ['Trg Leona Štuklja Maribor', 'Trg Leona Štuklja, Maribor'],
    LatLng(46.5590523, 15.6496901),
    'https://si.near-place.com/trg-leona-stuklja-ulica-slovenske-osamosvojitve-9-maribor/en',
  ),
  ReviewedVenue(
    ['Dvorana Tabor Maribor', 'Dvorana Tabor, Maribor'],
    LatLng(46.549488, 15.635699),
    'https://diskografija.com/nastup/prostor/dvorana-tabor-294.htm',
  ),
  ReviewedVenue(
    ['Hotel City Maribor', 'Hotel City, Maribor'],
    LatLng(46.557295, 15.650512),
    'https://www.hotelcitymb.si/en/contact/',
  ),
  ReviewedVenue(
    ['Vetrinjski dvor', 'Vetrinjski dvor Maribor'],
    LatLng(46.55969, 15.6485),
    'https://portal.kulturnik.si/info/Vetrinjski%20dvor',
  ),
  ReviewedVenue(
    ['Dvorana Gustaf', 'Dvorana Gustaf Maribor'],
    LatLng(46.55151, 15.6441),
    'https://portal.kulturnik.si/info/Dvorana%20Gustaf',
  ),
  ReviewedVenue(
    [
      'Dvorana Ondine Otta Klasinc, SNG Maribor',
      'SNG Maribor, Dvorana Frana Žižka',
      'SNG Maribor',
    ],
    LatLng(46.559886, 15.643968),
    'https://www.openstreetmap.org/way/159954898',
  ),
];

ReviewedVenue? reviewedMariborVenue(String value) {
  String clean(String s) =>
      s.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  final query = clean(value);
  final matches = mariborVenues.where(
    (v) => v.aliases.any((name) => clean(name) == query),
  );
  return matches.length == 1 ? matches.single : null;
}
