import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'events.dart';
import 'visuals.dart';

class TestLocationChoice {
  const TestLocationChoice(this.point, this.label);
  final LatLng? point;
  final String label;
}

class TestLocationSheet extends StatefulWidget {
  const TestLocationSheet({super.key, required this.initial});
  final LatLng initial;
  @override
  State<TestLocationSheet> createState() => _TestLocationSheetState();
}

class _TestLocationSheetState extends State<TestLocationSheet> {
  late final _lat = TextEditingController(
    text: widget.initial.latitude.toStringAsFixed(6),
  );
  late final _lon = TextEditingController(
    text: widget.initial.longitude.toStringAsFixed(6),
  );
  String? _error;
  @override
  void dispose() {
    _lat.dispose();
    _lon.dispose();
    super.dispose();
  }

  void _choose(LatLng? point, String label) =>
      Navigator.pop(context, TestLocationChoice(point, label));
  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        22,
        0,
        22,
        MediaQuery.viewInsetsOf(context).bottom + 22,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Testna lokacija',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const Text(
            'Simulacija samo v aplikaciji. GPS naprave ostane nespremenjen.',
            style: TextStyle(fontSize: 12),
          ),
          Wrap(
            spacing: 8,
            children: [
              TextButton(
                onPressed: () => _choose(mariborCenter, 'Maribor'),
                child: const Text('Maribor'),
              ),
              TextButton(
                onPressed: () =>
                    _choose(const LatLng(46.0514, 14.5060), 'Ljubljana'),
                child: const Text('Ljubljana'),
              ),
              TextButton(
                onPressed: () => _choose(null, 'GPS naprave'),
                child: const Text('Uporabi GPS naprave'),
              ),
            ],
          ),
          TextField(
            key: const Key('test-latitude'),
            controller: _lat,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Zemljepisna širina (−90 do 90)',
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('test-longitude'),
            controller: _lon,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Zemljepisna dolžina (−180 do 180)',
            ),
          ),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 12),
          NeonButton(
            label: 'Uporabi testno lokacijo',
            onPressed: () {
              final a = double.tryParse(_lat.text.replaceAll(',', '.'));
              final b = double.tryParse(_lon.text.replaceAll(',', '.'));
              if (a == null ||
                  b == null ||
                  !a.isFinite ||
                  !b.isFinite ||
                  a.abs() > 90 ||
                  b.abs() > 180) {
                setState(() => _error = 'Vnesi veljavni koordinati.');
                return;
              }
              _choose(LatLng(a, b), 'Ročno izbrana');
            },
          ),
        ],
      ),
    ),
  );
}
