import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'theme.dart';

/// VIEW 2: Activity Detail Sheet + Free Live GPS Map (flutter_map)
class RunView extends StatefulWidget {
  final PulseTheme t;
  const RunView({super.key, required this.t});

  @override
  State<RunView> createState() => _RunViewState();
}

class _RunViewState extends State<RunView> {
  String _range = 'Week';

  final List<double> _weekBars = const [0.40, 0.75, 0.55, 0.92, 0.60, 0.30, 0.68];
  final List<double> _monthBars = const [0.52, 0.66, 0.80, 0.72, 0.95, 0.58, 0.84];
  final List<String> _days = const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  // Sample route coordinates (Itarsi, MP)
  static const LatLng _startPoint = LatLng(22.6140, 77.7628);
  static const List<LatLng> _routePoints = [
    LatLng(22.6140, 77.7628),
    LatLng(22.6156, 77.7642),
    LatLng(22.6171, 77.7658),
    LatLng(22.6184, 77.7649),
    LatLng(22.6196, 77.7661),
  ];

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final bars = _range == 'Week' ? _weekBars : _monthBars;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 104),
      children: [
        // Header + Week/Month Toggle
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Activity Sheet', style: TextStyle(color: t.muted, fontSize: 12)),
                Text('Running', style: TextStyle(color: t.text, fontSize: 24, fontWeight: FontWeight.w800)),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: t.border),
              ),
              child: Row(
                children: ['Week', 'Month'].map((label) {
                  final active = _range == label;
                  return GestureDetector(
                    onTap: () => setState(() => _range = label),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: active ? t.surface2 : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: active ? t.text : t.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Distance Bar Chart Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: t.border),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Distance Overview', style: TextStyle(color: t.text, fontSize: 13, fontWeight: FontWeight.w600)),
                  Text(
                    _range == 'Week' ? '21.4 km' : '86.2 km',
                    style: TextStyle(color: t.accent, fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 100,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(bars.length, (i) {
                    final isPeak = bars[i] >= 0.90;
                    return Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: 18,
                            height: 76 * bars[i],
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              gradient: isPeak
                                  ? LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [t.accent, t.accent2],
                                    )
                                  : null,
                              color: isPeak ? null : t.surface2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(_days[i], style: TextStyle(color: t.muted, fontSize: 11)),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Free Leaflet/OSM Dark-Mode Map Card
        Container(
          height: 240,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: t.border),
          ),
          child: FlutterMap(
            options: const MapOptions(
              initialCenter: _startPoint,
              initialZoom: 15.0,
            ),
            children: [
              TileLayer(
                urlTemplate: t.mapTileUrl,
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.pulsesky.app',
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: _routePoints,
                    strokeWidth: 4.5,
                    color: t.accent,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _routePoints.last,
                    width: 22,
                    height: 22,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: t.accent,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Live Stats Strip
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: t.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _statCol('0.94', 'km', t),
              _statCol('5\'35"', 'pace', t),
              _statCol('05:14', 'time', t),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Recent History
        Text('History', style: TextStyle(color: t.text, fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        _historyTile('Morning Run • 5.0 km', 'Yesterday, 6:30 AM', '5\'28"', t),
        const SizedBox(height: 8),
        _historyTile('Evening Jog • 3.2 km', 'Mon, 5:45 PM', '5\'55"', t),
      ],
    );
  }

  Widget _statCol(String val, String label, PulseTheme t) {
    return Column(
      children: [
        Text(val, style: TextStyle(color: t.text, fontSize: 18, fontWeight: FontWeight.w800)),
        Text(label, style: TextStyle(color: t.muted, fontSize: 11)),
      ],
    );
  }

  Widget _historyTile(String title, String sub, String pace, PulseTheme t) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(shape: BoxShape.circle, color: t.accent),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: t.text, fontWeight: FontWeight.w700, fontSize: 13)),
                  Text(sub, style: TextStyle(color: t.muted, fontSize: 11)),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: t.accentSoft,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(pace, style: TextStyle(color: t.accent, fontWeight: FontWeight.w700, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
