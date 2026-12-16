import 'dart:convert';

import 'package:eventradar/src/building_units.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> rectangle(
  int id,
  double x,
  double y,
  double width,
  double height, {
  bool hidden = false,
  List<List<double>>? hole,
}) => {
  'type': 'Feature',
  'id': id,
  'properties': {'hide_3d': hidden},
  'geometry': {
    'type': 'Polygon',
    'coordinates': [
      [
        [x, y],
        [x + width, y],
        [x + width, y + height],
        [x, y + height],
        [x, y],
      ],
      ?hole,
    ],
  },
};

void main() {
  test(
    'one building outline gives all its wings the same material identity',
    () {
      final index = BuildingUnitIndex();
      final units = index.resolve([
        rectangle(100, 14, 46, .001, .001, hidden: true),
        rectangle(101, 14, 46, .0005, .001),
        rectangle(102, 14.0005, 46, .0005, .001),
        rectangle(103, 14.0002, 46.0002, .0003, .0003),
      ]);
      expect(units['101'], 100);
      expect(units['102'], 100);
      expect(units['103'], 100);
    },
  );

  test('touching neighbouring houses remain separate building units', () {
    final units = BuildingUnitIndex().resolve([
      rectangle(11, 14, 46, .0005, .001),
      rectangle(12, 14.0005, 46, .0005, .001),
    ]);
    expect(units['11'], 11);
    expect(units['12'], 12);
  });

  test(
    'courtyard holes do not recolor a detached building inside the courtyard',
    () {
      final units = BuildingUnitIndex().resolve([
        rectangle(
          100,
          14,
          46,
          .002,
          .002,
          hidden: true,
          hole: [
            [14.0005, 46.0005],
            [14.0015, 46.0005],
            [14.0015, 46.0015],
            [14.0005, 46.0015],
            [14.0005, 46.0005],
          ],
        ),
        rectangle(200, 14.0007, 46.0007, .0002, .0002),
        // A wing sharing the courtyard boundary still belongs to the building.
        rectangle(201, 14, 46.0005, .0005, .001),
      ]);
      expect(units['200'], 200);
      expect(units['201'], 100);
    },
  );

  test(
    'tile duplicates and source ordering do not change a building color seed',
    () {
      final parent = rectangle(100, 14, 46, .001, .001, hidden: true);
      final part = rectangle(101, 14, 46, .0005, .001);
      final index = BuildingUnitIndex();
      final before = index.resolve([parent, part]);
      final after = index.resolve([
        jsonEncode(part),
        part,
        jsonEncode(parent),
        parent,
      ]);
      expect(after['101'], before['101']);
      expect(index.resolve([part])['101'], 100);
    },
  );
}
