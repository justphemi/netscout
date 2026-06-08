class NetworkReading {
  final DateTime time;
  final int pingMs;        // latency in milliseconds (-1 = failed)
  final int signalDbm;     // raw signal in dBm (e.g. -72)
  final String networkType; // 4G, 3G, 2G, WiFi, None
  final String carrier;    // MTN, Glo, Airtel etc
  final int score;         // 0–100 composite score

  NetworkReading({
    required this.time,
    required this.pingMs,
    required this.signalDbm,
    required this.networkType,
    required this.carrier,
    required this.score,
  });

  /// Human readable signal label
  String get signalLabel {
    if (signalDbm >= -60) return 'Excellent';
    if (signalDbm >= -70) return 'Good';
    if (signalDbm >= -80) return 'Fair';
    if (signalDbm >= -90) return 'Weak';
    return 'Very Weak';
  }

  /// Ping label
  String get pingLabel {
    if (pingMs < 0) return 'No Internet';
    if (pingMs < 80) return 'Excellent';
    if (pingMs < 150) return 'Good';
    if (pingMs < 300) return 'Fair';
    return 'Poor';
  }

  /// Score color bucket
  ScoreLevel get level {
    if (score >= 75) return ScoreLevel.great;
    if (score >= 45) return ScoreLevel.okay;
    return ScoreLevel.poor;
  }

  /// Compute composite score from signal and ping
  static int computeScore(int signalDbm, int pingMs) {
    // Signal component: 0–60 points
    // dBm range we care about: -50 (perfect) to -110 (dead)
    final sigClamped = signalDbm.clamp(-110, -50);
    final sigScore = ((sigClamped + 110) / 60 * 60).round(); // 0–60

    // Ping component: 0–40 points
    int pingScore;
    if (pingMs < 0) {
      pingScore = 0; // no internet
    } else if (pingMs < 80) {
      pingScore = 40;
    } else if (pingMs < 150) {
      pingScore = 30;
    } else if (pingMs < 300) {
      pingScore = 20;
    } else if (pingMs < 600) {
      pingScore = 10;
    } else {
      pingScore = 5;
    }

    return (sigScore + pingScore).clamp(0, 100);
  }
}

enum ScoreLevel { great, okay, poor }