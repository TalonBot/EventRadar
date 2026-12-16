import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'appearance.dart';

const cartoonSourceId = 'world';
const locationSourceId = 'radar-location';
const cartoonTileJsonUrl = 'https://tiles.openfreemap.org/planet';

const buildingBase = [
  'max',
  0,
  [
    'to-number',
    ['get', 'render_min_height'],
    0,
  ],
];
// Missing source heights receive a clearly documented 9 m visual estimate.
const buildingHeight = [
  'max',
  4,
  [
    'to-number',
    ['get', 'render_height'],
    9,
  ],
  ['+', buildingBase, 2],
];
const buildingFilter = [
  '!',
  ['has', 'hide_3d'],
];

// Tile feature IDs are stable, but their low bits are strongly correlated.
// Reduce before multiplication so the expression remains exactly representable.
const buildingHash = [
  '%',
  [
    '+',
    [
      '*',
      [
        '%',
        [
          'abs',
          [
            'to-number',
            ['id'],
            ['get', 'osm_id'],
            ['get', 'id'],
            0,
          ],
        ],
        104729,
      ],
      48271,
    ],
    12820163,
  ],
  2147483647,
];
// A tiny deterministic offset separates equally high overlapping source parts.
// It never depends on the selected palette or current tile/camera.
const buildingRoofTop = [
  '+',
  buildingHeight,
  [
    '/',
    ['%', buildingHash, 257],
    1024,
  ],
];
const buildingWallTop = ['-', buildingRoofTop, 1.0];
const buildingRoofBase = ['-', buildingRoofTop, .85];

List<Object> _variedColor(List<String> colors) => [
  'match',
  [
    '%',
    [
      'floor',
      [
        '/',
        [
          '%',
          [
            '+',
            [
              '*',
              [
                '%',
                [
                  'abs',
                  [
                    'to-number',
                    [
                      'coalesce',
                      ['feature-state', 'building-unit'],
                      ['id'],
                      ['get', 'osm_id'],
                      ['get', 'id'],
                      0,
                    ],
                    0,
                  ],
                ],
                104729,
              ],
              48271,
            ],
            12820163,
          ],
          2147483647,
        ],
        128,
      ],
    ],
    colors.length,
  ],
  for (var index = 0; index < colors.length - 1; index++) ...[
    index,
    colors[index],
  ],
  colors.last,
];

String colorHex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

Map<String, dynamic> locationFeatures(LatLng? point, Color color) => {
  'type': 'FeatureCollection',
  'features': [
    if (point != null)
      {
        'type': 'Feature',
        'id': 'me',
        'properties': {'color': colorHex(color)},
        'geometry': {
          'type': 'Point',
          'coordinates': [point.longitude, point.latitude],
        },
      },
  ],
};

/// Same schema and drawing rules for every location; no hand-authored city scene.
Map<String, dynamic> buildCartoonStyle({
  required RadarPalette palette,
  Map<String, dynamic>? tileJson,
  LatLng? location,
  Color locationColor = const Color(0xFF52C2FF),
}) {
  Map<String, dynamic> fill(
    String id,
    String sourceLayer,
    String color, {
    Object? filter,
  }) => {
    'id': id,
    'type': 'fill',
    'source': cartoonSourceId,
    'source-layer': sourceLayer,
    'filter': ?filter,
    'paint': {'fill-color': color, 'fill-antialias': true},
  };
  Map<String, dynamic> line(
    String id,
    String sourceLayer,
    String color,
    List<Object> width, {
    Object? filter,
    List<double>? dash,
  }) => {
    'id': id,
    'type': 'line',
    'source': cartoonSourceId,
    'source-layer': sourceLayer,
    'filter': ?filter,
    'layout': {'line-cap': 'round', 'line-join': 'round'},
    'paint': {
      'line-color': color,
      'line-width': width,
      'line-dasharray': ?dash,
    },
  };
  List<Object> width(double small, double large) => [
    'interpolate',
    ['exponential', 1.4],
    ['zoom'],
    10,
    small,
    18,
    large,
  ];
  const majorRoads = [
    'in',
    ['get', 'class'],
    [
      'literal',
      ['motorway', 'trunk', 'primary', 'secondary', 'tertiary'],
    ],
  ];
  const minorRoads = [
    'in',
    ['get', 'class'],
    [
      'literal',
      ['minor', 'service', 'track'],
    ],
  ];
  final roadEdge = colorHex(
    Color.lerp(palette.accent, const Color(0xFF65707F), .65)!,
  );
  final road = colorHex(
    Color.lerp(palette.background, const Color(0xFF3B4254), .65)!,
  );
  final source = tileJson == null
      ? <String, dynamic>{'type': 'vector', 'url': cartoonTileJsonUrl}
      : <String, dynamic>{
          'type': 'vector',
          'tiles': tileJson['tiles'],
          'minzoom': tileJson['minzoom'] ?? 0,
          'maxzoom': tileJson['maxzoom'] ?? 14,
          'attribution':
              '© OpenStreetMap contributors · OpenMapTiles · OpenFreeMap',
        };
  return {
    'version': 8,
    'name': 'EventRadar Cartoon / ${palette.id.name}',
    'metadata': {
      'eventradar:version': 2,
      'eventradar:height-fallback-metres': 9,
    },
    'glyphs': 'https://tiles.openfreemap.org/fonts/{fontstack}/{range}.pbf',
    'light': {
      'anchor': 'viewport',
      'color': palette.mapLight,
      'intensity': .46,
      'position': [1.5, 210, 35],
    },
    'sources': {
      cartoonSourceId: source,
      locationSourceId: {
        'type': 'geojson',
        'data': locationFeatures(location, locationColor),
      },
    },
    'layers': [
      {
        'id': 'ground',
        'type': 'background',
        'paint': {'background-color': palette.mapGround},
      },
      fill(
        'districts',
        'landuse',
        colorHex(palette.raised),
        filter: [
          '==',
          ['get', 'class'],
          'residential',
        ],
      ),
      fill(
        'grass',
        'landcover',
        palette.mapPark,
        filter: [
          'in',
          ['get', 'class'],
          [
            'literal',
            ['grass', 'farmland'],
          ],
        ],
      ),
      fill(
        'forest',
        'landcover',
        colorHex(
          Color.lerp(
            Color(int.parse('ff${palette.mapPark.substring(1)}', radix: 16)),
            Colors.black,
            .18,
          )!,
        ),
        filter: [
          '==',
          ['get', 'class'],
          'wood',
        ],
      ),
      fill('parks', 'park', palette.mapPark),
      fill('water', 'water', palette.mapWater),
      line('rivers', 'waterway', palette.mapWater, width(.3, 10)),
      line(
        'minor-road-edge',
        'transportation',
        roadEdge,
        width(.3, 11),
        filter: minorRoads,
      ),
      line(
        'minor-roads',
        'transportation',
        road,
        width(.2, 8),
        filter: minorRoads,
      ),
      line(
        'major-road-edge',
        'transportation',
        roadEdge,
        width(.8, 24),
        filter: majorRoads,
      ),
      line(
        'major-roads',
        'transportation',
        road,
        width(.5, 20),
        filter: majorRoads,
      ),
      line(
        'road-centres',
        'transportation',
        palette.id == RadarThemeId.monochrome ? '#a4a8ae' : '#c4bcb0',
        width(0, .6),
        filter: majorRoads,
        dash: [2, 5],
      ),
      line(
        'paths',
        'transportation',
        palette.id == RadarThemeId.monochrome ? '#888e96' : '#9d9c9b',
        width(.1, 2),
        filter: [
          'in',
          ['get', 'class'],
          [
            'literal',
            ['path', 'pedestrian'],
          ],
        ],
      ),
      {
        'id': 'building-shadows',
        'type': 'fill',
        'source': cartoonSourceId,
        'source-layer': 'building',
        'minzoom': 14,
        'filter': buildingFilter,
        'paint': {
          'fill-color': '#080e1b',
          'fill-opacity': .4,
          'fill-translate': [4, 6],
        },
      },
      for (final (kind, condition) in <(String, Object)>[
        ('houses', ['<', buildingHeight, 12]),
        (
          'blocks',
          [
            'all',
            ['>=', buildingHeight, 12],
            ['<', buildingHeight, 28],
          ],
        ),
        ('towers', ['>=', buildingHeight, 28]),
      ])
        {
          'id': 'buildings-$kind',
          'type': 'fill-extrusion',
          'source': cartoonSourceId,
          'source-layer': 'building',
          'minzoom': 14,
          'filter': ['all', buildingFilter, condition],
          'paint': {
            'fill-extrusion-color': _variedColor(palette.buildingWalls),
            'fill-extrusion-base': buildingBase,
            'fill-extrusion-height': buildingWallTop,
            'fill-extrusion-opacity': 1,
            'fill-extrusion-vertical-gradient': true,
          },
        },
      // Walls finish 1 m below the roof surface; the cap starts .15 m above
      // the wall top. No shared faces between separate extrusion draw calls.
      {
        'id': 'building-roofs',
        'type': 'fill-extrusion',
        'source': cartoonSourceId,
        'source-layer': 'building',
        'minzoom': 14,
        'filter': buildingFilter,
        'paint': {
          'fill-extrusion-color': _variedColor(palette.buildingRoofs),
          'fill-extrusion-base': buildingRoofBase,
          'fill-extrusion-height': buildingRoofTop,
          'fill-extrusion-opacity': 1,
          'fill-extrusion-vertical-gradient': false,
        },
      },
      {
        'id': 'place-labels',
        'type': 'symbol',
        'source': cartoonSourceId,
        'source-layer': 'place',
        'layout': {
          'text-field': [
            'coalesce',
            ['get', 'name:latin'],
            ['get', 'name'],
          ],
          'text-font': ['Noto Sans Regular'],
          'text-size': [
            'interpolate',
            ['linear'],
            ['zoom'],
            2,
            11,
            16,
            15,
          ],
          'text-max-width': 8,
          'text-padding': 15,
        },
        'paint': {
          'text-color': palette.id == RadarThemeId.monochrome
              ? '#e9edf0'
              : '#eee8fa',
          'text-halo-color': colorHex(palette.background),
          'text-halo-width': 1.5,
        },
      },
      {
        'id': 'street-labels',
        'type': 'symbol',
        'source': cartoonSourceId,
        'source-layer': 'transportation_name',
        'minzoom': 15,
        'layout': {
          'symbol-placement': 'line',
          'text-field': ['get', 'name'],
          'text-font': ['Noto Sans Regular'],
          'text-size': 11,
          'text-padding': 25,
        },
        'paint': {
          'text-color': palette.id == RadarThemeId.monochrome
              ? '#c5cbd1'
              : '#d5cedc',
          'text-halo-color': colorHex(palette.background),
          'text-halo-width': 1,
        },
      },
      for (final (id, radius, opacity, blur) in [
        ('location-glow', 22, .18, .4),
        ('location-ring', 13, .25, 0.0),
        ('location-dot', 7, 1.0, 0.0),
      ])
        {
          'id': id,
          'type': 'circle',
          'source': locationSourceId,
          'paint': {
            'circle-color': ['get', 'color'],
            'circle-radius': radius,
            'circle-opacity': opacity,
            'circle-blur': blur,
            'circle-pitch-alignment': 'viewport',
            if (id == 'location-dot') ...{
              'circle-stroke-color': '#ffffff',
              'circle-stroke-width': 2.5,
            },
          },
        },
    ],
  };
}
