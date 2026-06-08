import 'package:flutter/material.dart';
import 'package:network_scout/models/network_reading.dart';

class BestSpotBanner extends StatelessWidget {
  final NetworkReading? best;

  const BestSpotBanner({super.key, this.best});

  @override
  Widget build(BuildContext ctx) {
    if (best == null) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          children: [
            Icon(Icons.location_searching, color: Colors.white38),
            SizedBox(width: 12),
            Text(
              'Walk around — best spot will appear here',
              style: TextStyle(color: Colors.white38, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF00E676).withOpacity(0.15),
            const Color(0xFF00E676).withOpacity(0.05),
          ],
        ),
        border: Border.all(color: const Color(0xFF00E676).withOpacity(0.4)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, color: Color(0xFF00E676), size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BEST SPOT SO FAR',
                  style: TextStyle(
                    color: Color(0xFF00E676),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Score ${best!.score}/100  •  ${best!.pingMs < 0 ? "No internet" : "${best!.pingMs}ms"}  •  ${best!.signalDbm} dBm',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                Text(
                  '${best!.carrier}  •  ${best!.networkType}  •  ${best!.signalLabel}',
                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}