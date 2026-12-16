import 'dart:convert';
import 'dart:math' as math;

/// Vector tiles split one physical building into an outline and several parts.
/// Prefer a containing outline as their shared identity. Mere contact between
/// neighbouring houses is deliberately not enough to merge them.
class BuildingUnitIndex {
  BuildingUnitIndex({Map<String, int>? initialOwners}) {
    if (initialOwners != null) _knownOwners.addAll(initialOwners);
  }
  final Map<String, int> _knownOwners = {};
  Map<String, int> get owners => Map.unmodifiable(_knownOwners);
  void remember(Map<String, int> owners) {
    if (_knownOwners.length > 50000) _knownOwners.clear();
    _knownOwners.addAll(owners);
  }

  Map<String, int> resolve(List<dynamic> sourceFeatures) {
    final outlines = <String, _Outline>{};
    for (final raw in sourceFeatures) {
      final decoded = raw is String ? jsonDecode(raw) : raw;
      if (decoded is! Map || decoded['id'] == null) continue;
      final outline = _Outline.fromFeature(decoded);
      if (outline == null) continue;
      final previous = outlines[outline.id];
      if (previous == null) {
        outlines[outline.id] = outline;
      } else {
        previous.merge(outline);
      }
    }
    // A geographic grid keeps the containment checks local at city scale.
    const cell = .002;
    final buckets = <(int, int), List<_Outline>>{};
    final large = <_Outline>[];
    for (final outline in outlines.values) {
      final left = (outline.west / cell).floor(),
          right = (outline.east / cell).floor();
      final bottom = (outline.south / cell).floor(),
          top = (outline.north / cell).floor();
      if ((right - left + 1) * (top - bottom + 1) > 64) {
        large.add(outline);
        continue;
      }
      for (var x = left; x <= right; x++) {
        for (var y = bottom; y <= top; y++) {
          (buckets[(x, y)] ??= []).add(outline);
        }
      }
    }
    final result = <String, int>{};
    for (final part in outlines.values) {
      var owner = part;
      final center = (
        (part.west + part.east) / 2,
        (part.south + part.north) / 2,
      );
      final nearby =
          buckets[((center.$1 / cell).floor(), (center.$2 / cell).floor())] ??
          [];
      for (final parent in [...nearby, ...large]) {
        if (parent.id == part.id || parent.area < part.area * .98) continue;
        if (!parent.hidden && parent.area < part.area * 1.02) continue;
        if (parent.containsPart(part) &&
            (owner == part ||
                (parent.hidden && !owner.hidden) ||
                (parent.hidden == owner.hidden && parent.area > owner.area))) {
          owner = parent;
        }
      }
      final seed = owner != part
          ? owner.seed
          : (_knownOwners[part.id] ?? part.seed);
      _knownOwners[part.id] = seed;
      result[part.id] = seed;
    }
    // Bound the session cache without changing deterministic building identities.
    if (_knownOwners.length > 50000) {
      _knownOwners.clear();
      _knownOwners.addAll(result);
    }
    return result;
  }
}

/// Runs in a worker isolate so geometric containment never blocks map gestures.
Map<String, int> resolveBuildingUnitBatch(
  (List<dynamic>, Map<String, int>) request,
) => BuildingUnitIndex(initialOwners: request.$2).resolve(request.$1);

typedef _Point = (double, double);

class _Outline {
  _Outline(this.id, this.hidden, this.polygons) {
    recalculate();
  }
  final String id;
  final bool hidden;
  final List<List<List<_Point>>> polygons;
  late double west, east, south, north, area;
  void merge(_Outline other) {
    final seen = polygons.map((polygon) => polygon.toString()).toSet();
    for (final polygon in other.polygons) {
      if (seen.add(polygon.toString())) polygons.add(polygon);
    }
    recalculate();
  }

  int get seed {
    final numeric = int.tryParse(id);
    if (numeric != null) return numeric.abs();
    var hash = 2166136261;
    for (final code in id.codeUnits) {
      hash = ((hash ^ code) * 16777619) & 0x7fffffff;
    }
    return hash;
  }

  static _Outline? fromFeature(Map feature) {
    final geometry = feature['geometry'];
    if (geometry is! Map) return null;
    final coordinates = geometry['coordinates'];
    if (coordinates is! List) return null;
    final rawPolygons = geometry['type'] == 'Polygon'
        ? [coordinates]
        : geometry['type'] == 'MultiPolygon'
        ? coordinates
        : null;
    if (rawPolygons == null) return null;
    final polygons = <List<List<_Point>>>[];
    for (final polygon in rawPolygons) {
      final rings = <List<_Point>>[];
      for (final ring in polygon as List) {
        final points = <_Point>[];
        for (final position in ring as List) {
          if (position is List &&
              position.length >= 2 &&
              position[0] is num &&
              position[1] is num) {
            points.add((
              (position[0] as num).toDouble(),
              (position[1] as num).toDouble(),
            ));
          }
        }
        if (points.length >= 3) rings.add(points);
      }
      if (rings.isNotEmpty) polygons.add(rings);
    }
    if (polygons.isEmpty) return null;
    final properties = feature['properties'];
    final hidden =
        properties is Map &&
        (properties['hide_3d'] == true || properties['hide_3d'] == 1);
    final rawId = feature['id'];
    return _Outline(
      rawId is num ? rawId.toInt().toString() : rawId.toString(),
      hidden,
      polygons,
    );
  }

  void recalculate() {
    west = south = double.infinity;
    east = north = double.negativeInfinity;
    area = 0;
    for (final polygon in polygons) {
      final ring = polygon.first;
      double twiceArea = 0;
      for (var i = 0; i < ring.length; i++) {
        final p = ring[i], q = ring[(i + 1) % ring.length];
        west = math.min(west, p.$1);
        east = math.max(east, p.$1);
        south = math.min(south, p.$2);
        north = math.max(north, p.$2);
        twiceArea += p.$1 * q.$2 - q.$1 * p.$2;
      }
      area += twiceArea.abs() / 2;
    }
  }

  bool containsPart(_Outline part) {
    const epsilon = 1e-7;
    if (part.west < west - epsilon ||
        part.east > east + epsilon ||
        part.south < south - epsilon ||
        part.north > north + epsilon) {
      return false;
    }
    var tested = 0, inside = 0;
    for (final polygon in part.polygons) {
      final ring = polygon.first;
      final stride = math.max(1, ring.length ~/ 12);
      for (var index = 0; index < ring.length; index += stride) {
        tested++;
        if (contains(ring[index])) inside++;
      }
    }
    return tested > 0 && inside / tested >= .9;
  }

  bool contains(_Point point) => polygons.any(
    (polygon) =>
        _inRing(point, polygon.first) &&
        !polygon.skip(1).any((hole) => _inRing(point, hole, boundary: false)),
  );

  static bool _inRing(_Point p, List<_Point> ring, {bool boundary = true}) {
    var inside = false;
    for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
      final a = ring[j], b = ring[i];
      // Include shared boundary points, which are normal for building parts.
      final dx = b.$1 - a.$1, dy = b.$2 - a.$2;
      final cross = (p.$1 - a.$1) * dy - (p.$2 - a.$2) * dx;
      final scale = dx.abs() + dy.abs();
      if (scale > 0 &&
          cross.abs() <= 1e-9 * scale &&
          p.$1 >= math.min(a.$1, b.$1) - 1e-9 &&
          p.$1 <= math.max(a.$1, b.$1) + 1e-9 &&
          p.$2 >= math.min(a.$2, b.$2) - 1e-9 &&
          p.$2 <= math.max(a.$2, b.$2) + 1e-9) {
        return boundary;
      }
      if ((a.$2 > p.$2) != (b.$2 > p.$2) &&
          p.$1 < (b.$1 - a.$1) * (p.$2 - a.$2) / (b.$2 - a.$2) + a.$1) {
        inside = !inside;
      }
    }
    return inside;
  }
}
