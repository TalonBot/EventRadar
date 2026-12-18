import 'package:flutter/material.dart';

import 'appearance.dart';
import 'events.dart';
import 'event_time.dart';
import 'event_sheets.dart';
import 'visuals.dart';

class EventTimeline extends StatelessWidget {
  const EventTimeline({
    super.key,
    required this.days,
    required this.now,
    required this.events,
    required this.loading,
    required this.failed,
    required this.onDays,
    required this.onReload,
    required this.onClose,
    required this.onOpen,
    this.selected,
    this.sourceNote,
    this.areaLabel = 'Maribor · Slovenija',
    this.covered = true,
    this.onShowMaribor,
  });
  final int days;
  final DateTime now;
  final List<RadarEvent> events;
  final bool loading, failed;
  final ValueChanged<int> onDays;
  final VoidCallback onReload, onClose;
  final ValueChanged<Uri> onOpen;
  final RadarEvent? selected;
  final String? sourceNote;
  final String areaLabel;
  final bool covered;
  final VoidCallback? onShowMaribor;

  @override
  Widget build(BuildContext context) {
    final event = selected;
    final palette = context.palette;
    final count = events.length;
    final noPin = events.where((e) => e.point == null).length;
    return GlassPanel(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            areaLabel,
            key: const Key('event-area'),
            style: TextStyle(color: palette.muted, fontSize: 11),
          ),
          if (event != null) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    event.title,
                    key: const Key('selected-event-title'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onClose,
                  tooltip: 'Zapri dogodek',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Text(
              '${eventDate(context, event.startsAt)} · Europe/Ljubljana',
              style: TextStyle(
                color: palette.signal,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (event.venue != null)
              Text(
                event.venue!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            if (event.point == null)
              Text(
                'Lokacija še ni potrjena · samo na seznamu',
                style: TextStyle(color: palette.muted, fontSize: 11),
              ),
            if (event.isSample)
              Text(
                'Sintetični testni dogodek',
                style: TextStyle(color: palette.signal, fontSize: 11),
              ),
            if (event.sourceUrl case final url?)
              SizedBox(
                height: 36,
                child: TextButton.icon(
                  onPressed: () => onOpen(url),
                  icon: const Icon(Icons.open_in_new, size: 14),
                  label: const Text('Mariborinfo · izvorna objava'),
                ),
              ),
            const Divider(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  days == 0 ? 'Danes' : 'Zdaj → +$days dni',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                covered ? '$count dogodkov' : 'Ni vira',
                key: const Key('event-count'),
                style: TextStyle(color: palette.signal, fontSize: 12),
              ),
              SizedBox(
                width: 38,
                height: 38,
                child: IconButton(
                  tooltip: 'Osveži dogodke',
                  onPressed: loading || !covered ? null : onReload,
                  icon: const Icon(Icons.refresh_rounded, size: 19),
                ),
              ),
            ],
          ),
          Text(
            'Dogodki do ${horizonLabel(now, days)} · še 1 h po začetku',
            style: TextStyle(color: palette.muted, fontSize: 11),
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              tickMarkShape: const RoundSliderTickMarkShape(tickMarkRadius: 0),
              activeTrackColor: palette.signal,
              thumbColor: palette.signal,
              inactiveTrackColor: palette.line,
              overlayColor: palette.signal.withValues(alpha: .12),
            ),
            child: Slider(
              key: const Key('event-horizon'),
              value: days.toDouble(),
              min: 0,
              max: 30,
              divisions: 30,
              label: days == 0 ? 'Danes' : 'Do +$days dni',
              onChanged: (v) => onDays(v.round()),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) => SizedBox(
              height: 18,
              child: Stack(
                children: [
                  for (final (label, fraction) in [
                    ('Danes', 0.0),
                    ('+7 dni', 7 / 30),
                    ('+14 dni', 14 / 30),
                    ('+30 dni', 1.0),
                  ])
                    Positioned(
                      left: fraction == 1
                          ? null
                          : (constraints.maxWidth - 28) * fraction,
                      right: fraction == 1 ? 0 : null,
                      child: Text(
                        label,
                        style: TextStyle(fontSize: 10, color: palette.muted),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (loading) ...[
            const SizedBox(height: 7),
            LinearProgressIndicator(minHeight: 2, color: palette.signal),
            Text(
              'Berem koledar Mariborinfo …',
              style: TextStyle(fontSize: 10, color: palette.muted),
            ),
          ] else if (failed)
            Text(
              'Dogodkov ni mogoče naložiti. Poskusi osvežiti.',
              key: const Key('events-error'),
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.error,
              ),
            )
          else ...[
            if (!covered) ...[
              Text(
                'Za to območje še nimamo vira dogodkov.',
                key: const Key('events-uncovered'),
                style: TextStyle(fontSize: 11, color: palette.muted),
              ),
              if (onShowMaribor != null)
                SizedBox(
                  height: 36,
                  child: TextButton(
                    onPressed: onShowMaribor,
                    child: const Text('Pokaži Maribor'),
                  ),
                ),
            ],
            if (count == 0 && covered)
              Text(
                'V tem obdobju ni najdenih dogodkov.',
                style: TextStyle(fontSize: 11, color: palette.muted),
              ),
            if (noPin > 0)
              Text(
                '$noPin brez potrjene lokacije · odpri seznam Dogodki',
                style: TextStyle(fontSize: 10, color: palette.muted),
              ),
            if (sourceNote != null)
              Text(
                sourceNote!,
                maxLines: 3,
                style: TextStyle(fontSize: 10, color: palette.muted),
              ),
          ],
        ],
      ),
    );
  }
}
