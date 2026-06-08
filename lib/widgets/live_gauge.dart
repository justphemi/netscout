import 'package:flutter/material.dart';
import 'package:network_scout/models/network_reading.dart';

class LiveGauge extends StatelessWidget {
  final NetworkReading? reading;
  final bool isScanning;

  const LiveGauge({super.key, this.reading, required this.isScanning});

  @override
  Widget build(BuildContext ctx) {
    final score = reading?.score ?? 0;
    final level = reading?.level ?? ScoreLevel.poor;

    final color = switch (level) {
      ScoreLevel.great => const Color(0xFF00E676),
      ScoreLevel.okay  => const Color(0xFFFFD600),
      ScoreLevel.poor  => const Color(0xFFFF1744),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 200,
              height: 200,
              child: CircularProgressIndicator(
                value: score / 100,
                strokeWidth: 14,
                backgroundColor: Colors.white10,
                valueColor: AlwaysStoppedAnimation(color),
                strokeCap: StrokeCap.round,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: Text(
                    isScanning && reading == null ? '...' : '$score',
                    key: ValueKey(score),
                    style: TextStyle(
                      fontSize: 58,
                      fontWeight: FontWeight.w900,
                      color: color,
                      letterSpacing: -2,
                    ),
                  ),
                ),
                Text(
                  'out of 100',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white38,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (reading != null) ...[
          Text(
            reading!.signalLabel,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${reading!.carrier}  •  ${reading!.networkType}',
            style: const TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _chip(
                Icons.network_ping,
                reading!.pingMs < 0 ? 'No internet' : '${reading!.pingMs}ms',
                reading!.pingMs < 0 ? Colors.red : Colors.white70,
              ),
              const SizedBox(width: 12),
              _chip(
                Icons.signal_cellular_alt,
                '${reading!.signalDbm} dBm',
                Colors.white70,
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _chip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontSize: 13)),
        ],
      ),
    );
  }
}