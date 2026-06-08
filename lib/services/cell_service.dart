import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_internet_signal/flutter_internet_signal.dart';
import 'package:carrier_info/carrier_info.dart';

class CellService {
  final _sig = FlutterInternetSignal();

  Future<int> getSignalDbm() async {
    try {
      final conn = await Connectivity().checkConnectivity();
      if (conn.contains(ConnectivityResult.wifi)) {
        return await _sig.getWifiSignalStrength() ?? -99;
      }
      return await _sig.getMobileSignalStrength() ?? -99;
    } catch (_) {
      return -99;
    }
  }

  Future<String> getNetworkType() async {
    try {
      final conn = await Connectivity().checkConnectivity();
      if (conn.contains(ConnectivityResult.wifi)) return 'WiFi';
      if (conn.contains(ConnectivityResult.none)) return 'None';

      final info = await CarrierInfo.getAndroidInfo();
      final tel = info?.telephonyInfo;
      if (tel != null && tel.isNotEmpty) {
        // networkGeneration returns "4G", "5G", "3G", "2G" directly
        final gen = tel.first.networkGeneration ?? '';
        if (gen.isNotEmpty) return gen;
        // fallback: radioType
        final radio = tel.first.radioType?.toLowerCase() ?? '';
        if (radio.contains('nr') || radio.contains('5g')) return '5G';
        if (radio.contains('lte') || radio.contains('4g')) return '4G';
        if (radio.contains('hspa') || radio.contains('umts') ||
            radio.contains('3g')) return '3G';
        if (radio.contains('edge') || radio.contains('gprs') ||
            radio.contains('2g')) return '2G';
      }
      return 'Mobile';
    } catch (_) {
      return 'Unknown';
    }
  }

  Future<String> getCarrier() async {
    try {
      final info = await CarrierInfo.getAndroidInfo();
      final tel = info?.telephonyInfo;
      if (tel != null && tel.isNotEmpty) {
        for (final t in tel) {
          final name = t.carrierName ?? t.displayName ?? t.networkOperatorName;
          if (name != null && name.isNotEmpty) return name;
        }
      }
      return 'Unknown';
    } catch (_) {
      return 'Unknown';
    }
  }

  Future<Map<String, dynamic>> getCellInfo() async {
    final results = await Future.wait([
      getSignalDbm(),
      getNetworkType(),
      getCarrier(),
    ]);
    return {
      'signalDbm'   : results[0] as int,
      'networkType' : results[1] as String,
      'carrier'     : results[2] as String,
    };
  }
}