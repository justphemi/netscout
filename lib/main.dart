import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import 'models/network_reading.dart';
import 'services/cell_service.dart';
import 'services/network_service.dart';
import 'widgets/best_spot_banner.dart';
import 'widgets/live_gauge.dart';
import 'widgets/reading_graph.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const NetworkScoutApp());
}

class NetworkScoutApp extends StatelessWidget {
  const NetworkScoutApp({super.key});

  @override
  Widget build(BuildContext ctx) {
    return MaterialApp(
      title: 'Network Scout',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E676),
          surface: Color(0xFF111111),
        ),
      ),
      home: const ScoutPage(),
    );
  }
}

class ScoutPage extends StatefulWidget {
  const ScoutPage({super.key});

  @override
  State<ScoutPage> createState() => _ScoutPageState();
}

class _ScoutPageState extends State<ScoutPage>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  final _cellSvc = CellService();
  final _netSvc = NetworkService();

  Timer? _signalTimer;
  Timer? _pingTimer;

  NetworkReading? _current;
  NetworkReading? _best;
  final List<NetworkReading> _history = [];

  int _lastSignal = -99;
  String _lastType = 'Unknown';
  String _lastCarrier = 'Unknown';
  int _lastPing = -1;

  bool _scanning = false;
  bool _permissionsGranted = false;
  String _permissionError = '';

  static const _maxHistory = 60;

  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;
  late AnimationController _bgCtrl;
  late Animation<Color?> _bgAnim;
  Color _targetBgColor = const Color(0xFF0A0A0A);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.8).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _bgAnim = ColorTween(
      begin: const Color(0xFF0A0A0A),
      end: const Color(0xFF0A0A0A),
    ).animate(CurvedAnimation(parent: _bgCtrl, curve: Curves.easeInOut));

    _requestPermissionsAndStart();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseCtrl.dispose();
    _bgCtrl.dispose();
    _stopScan();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _stopScan();
    if (state == AppLifecycleState.resumed && _permissionsGranted) _startScan();
  }

  Future<void> _requestPermissionsAndStart() async {
    final statuses = await [
      Permission.phone,
      Permission.location,
    ].request();

    final granted = statuses.values.every((s) => s == PermissionStatus.granted);

    if (!mounted) return;
    setState(() {
      _permissionsGranted = granted;
      if (!granted) {
        _permissionError =
            'Location & Phone permissions are required to read signal and carrier info.';
      }
    });

    if (granted) _startScan();
  }

  void _startScan() {
    if (_scanning) return;
    setState(() => _scanning = true);
    _signalTimer = Timer.periodic(
        const Duration(milliseconds: 500), (_) => _refreshSignal());
    _pingTimer =
        Timer.periodic(const Duration(seconds: 2), (_) => _refreshPing());
    _refreshSignal();
    _refreshPing();
  }

  void _stopScan() {
    _signalTimer?.cancel();
    _pingTimer?.cancel();
    _signalTimer = null;
    _pingTimer = null;
    if (mounted) setState(() => _scanning = false);
  }

  Future<void> _refreshSignal() async {
    final info = await _cellSvc.getCellInfo();
    if (!mounted) return;
    _lastSignal = info['signalDbm'] as int;
    _lastType = info['networkType'] as String;
    _lastCarrier = info['carrier'] as String;
    _buildReading();
  }

  Future<void> _refreshPing() async {
    final ms = await _netSvc.ping();
    if (!mounted) return;
    _lastPing = ms;
    _buildReading();
  }

  void _buildReading() {
    final score = NetworkReading.computeScore(_lastSignal, _lastPing);
    final r = NetworkReading(
      time: DateTime.now(),
      pingMs: _lastPing,
      signalDbm: _lastSignal,
      networkType: _lastType,
      carrier: _lastCarrier,
      score: score,
    );

    final isNewBest = _best == null || r.score > _best!.score;

    setState(() {
      _current = r;
      _history.add(r);
      if (_history.length > _maxHistory) _history.removeAt(0);
      if (isNewBest) {
        _best = r;
        HapticFeedback.mediumImpact();
      }
      _updateBgColor(r.level);
    });
  }

  void _updateBgColor(ScoreLevel level) {
    final next = switch (level) {
      ScoreLevel.great => const Color(0xFF001A0D),
      ScoreLevel.okay  => const Color(0xFF1A1400),
      ScoreLevel.poor  => const Color(0xFF1A0005),
    };
    if (next == _targetBgColor) return;
    _targetBgColor = next;
    final currentColor = _bgAnim.value ?? const Color(0xFF0A0A0A);
    _bgAnim = ColorTween(begin: currentColor, end: next).animate(
      CurvedAnimation(parent: _bgCtrl, curve: Curves.easeInOut),
    );
    _bgCtrl..reset()..forward();
  }

  void _reset() {
    setState(() {
      _history.clear();
      _best = null;
      _current = null;
      _targetBgColor = const Color(0xFF0A0A0A);
      _bgAnim = ColorTween(
        begin: const Color(0xFF0A0A0A),
        end: const Color(0xFF0A0A0A),
      ).animate(_bgCtrl);
    });
  }

  @override
  Widget build(BuildContext ctx) {
    return AnimatedBuilder(
      animation: _bgAnim,
      builder: (ctx, child) {
        return Scaffold(
          backgroundColor: _bgAnim.value ?? const Color(0xFF0A0A0A),
          body: SafeArea(
            child: _permissionsGranted
                ? _buildMain()
                : _buildPermissionWall(),
          ),
        );
      },
    );
  }

  Widget _buildMain() {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: ConstrainedBox(
        // Ensures the column fills at least the full screen height
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height -
              MediaQuery.of(context).padding.top -
              MediaQuery.of(context).padding.bottom,
        ),
        child: IntrinsicHeight(
          child: Column(
            children: [
              // ── Header ──────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Row(
                  children: [
                    const Text(
                      'Network Scout',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const Spacer(),
                    if (_scanning)
                      AnimatedBuilder(
                        animation: _pulseAnim,
                        builder: (_, __) => Transform.scale(
                          scale: _pulseAnim.value,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF00E676),
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white24,
                        ),
                      ),
                    const SizedBox(width: 6),
                    Text(
                      _scanning ? 'Scanning' : 'Paused',
                      style: TextStyle(
                        color: _scanning
                            ? const Color(0xFF00E676)
                            : Colors.white24,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 16),
                    GestureDetector(
                      onTap: _reset,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Reset',
                          style:
                              TextStyle(fontSize: 12, color: Colors.white54),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Live Gauge ────────────────────────────
              LiveGauge(reading: _current, isScanning: _scanning),

              const SizedBox(height: 20),

              // ── Graph ─────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ReadingGraph(history: _history),
              ),
              const SizedBox(height: 6),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Past 2 mins',
                        style: TextStyle(
                            color: Colors.white24, fontSize: 11)),
                    Text('Now',
                        style: TextStyle(
                            color: Colors.white24, fontSize: 11)),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── Best Spot Banner ──────────────────────
              BestSpotBanner(best: _best),

              // Spacer pushes hint to bottom
              const Spacer(),

              // ── Bottom hint ───────────────────────────
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Text(
                  _scanning
                      ? 'Walk around — best spot updates automatically'
                      : 'Scanning paused',
                  style: const TextStyle(
                      color: Colors.white24, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionWall() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.signal_cellular_off,
                size: 64, color: Colors.white24),
            const SizedBox(height: 24),
            const Text(
              'Permissions Needed',
              style:
                  TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              _permissionError,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(color: Colors.white54, fontSize: 14),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _requestPermissionsAndStart,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E676),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text('Grant Permissions',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}