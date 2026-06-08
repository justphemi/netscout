import 'dart:async';
import 'package:http/http.dart' as http;

class NetworkService {
  // Lightweight public endpoints — we just need response time, not content
  static const _pingTargets = [
    'https://www.google.com',
    'https://www.cloudflare.com',
    'https://dns.google',
  ];

  /// Pings all targets concurrently, returns the fastest successful ms.
  /// Returns -1 if all fail (no internet).
  Future<int> ping() async {
    final futures = _pingTargets.map(_pingOne);
    final results = await Future.wait(futures);
    final successes = results.where((ms) => ms >= 0).toList();
    if (successes.isEmpty) return -1;
    successes.sort();
    return successes.first;
  }

  Future<int> _pingOne(String url) async {
    try {
      final sw = Stopwatch()..start();
      final resp = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 4));
      sw.stop();
      if (resp.statusCode < 500) return sw.elapsedMilliseconds;
      return -1;
    } catch (_) {
      return -1;
    }
  }
}