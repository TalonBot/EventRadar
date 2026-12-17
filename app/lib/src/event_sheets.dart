import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'appearance.dart';
import 'events.dart';
import 'event_time.dart';

String eventDate(BuildContext context, DateTime value) {
  final local = venueTime(value);
  final format = MaterialLocalizations.of(context);
  return '${local.day}. ${local.month}. ${local.year} · ${format.formatTimeOfDay(TimeOfDay.fromDateTime(local), alwaysUse24HourFormat: true)}';
}

class EventListSheet extends StatefulWidget {
  const EventListSheet({
    super.key,
    required this.events,
    required this.location,
    required this.onMaribor,
  });

  final List<RadarEvent> events;
  final LatLng? location;
  final VoidCallback onMaribor;

  @override
  State<EventListSheet> createState() => _EventListSheetState();
}

class _EventListSheetState extends State<EventListSheet> {
  late final _city = TextEditingController();
  bool _nearby = false;

  @override
  void dispose() {
    _city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = filterEvents(
      widget.events,
      city: _city.text,
      near: _nearby ? widget.location : null,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .62,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dogodki',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _city,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Poišči po mestu',
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: () {
                            _city.text = 'Maribor';
                            setState(() => _nearby = false);
                            widget.onMaribor();
                          },
                          child: const Text('Maribor'),
                        ),
                        FilterChip(
                          label: const Text('V bližini · 15 km'),
                          selected: _nearby,
                          onSelected: widget.location == null
                              ? null
                              : (value) => setState(() => _nearby = value),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (list.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text('Ni prihodnjih dogodkov.')),
                )
              else
                SliverList.builder(
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final event = list[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.event_outlined,
                        color: context.palette.signal,
                      ),
                      title: Text(event.title),
                      subtitle: Text(
                        [
                          eventDate(
                            context,
                            event.venueLocalStart ?? event.startsAt,
                          ),
                          ?event.city,
                        ].join(' · '),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.pop(context, event),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class EventDetailsSheet extends StatelessWidget {
  const EventDetailsSheet({
    super.key,
    required this.event,
    required this.onOpen,
  });

  final RadarEvent event;
  final ValueChanged<Uri> onOpen;

  @override
  Widget build(BuildContext context) {
    final place = [event.venue, event.address, event.city].nonNulls.join(' · ');
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (event.isSample)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Sintetični testni dogodek',
                  style: TextStyle(color: context.palette.signal),
                ),
              ),
            Text(event.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Text(eventDate(context, event.venueLocalStart ?? event.startsAt)),
            if (event.endsAt case final end?)
              Text('Do ${eventDate(context, end)}'),
            if (place.isNotEmpty) Text(place),
            if (event.category case final category?) Text(category),
            if (event.sourceUrl case final url?)
              TextButton.icon(
                onPressed: () => onOpen(url),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Odpri originalno objavo'),
              ),
          ],
        ),
      ),
    );
  }
}
