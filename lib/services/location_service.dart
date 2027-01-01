import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../config/api_config.dart';
import 'api_service.dart';

class LocationService {
  final ApiService _api;
  LocationService(this._api);

  StreamSubscription<Position>? _sub;
  Timer? _sendTimer;
  Position? _lastPosition;

  Position? get lastPosition => _lastPosition;

  Future<bool> requestPermissions() async {
    bool enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) return false;
    LocationPermission p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) {
      p = await Geolocator.requestPermission();
    }
    if (p == LocationPermission.deniedForever) return false;
    return p == LocationPermission.whileInUse || p == LocationPermission.always;
  }

  Future<void> start() async {
    if (!await requestPermissions()) {
      throw Exception('دسترسی موقعیت مکانی داده نشد');
    }

    final settings = const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    );

    _sub = Geolocator.getPositionStream(locationSettings: settings).listen((pos) {
      _lastPosition = pos;
    });

    // ارسال هر ۵ ثانیه
    _sendTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      final p = _lastPosition;
      if (p == null) return;
      try {
        await _api.post(ApiConfig.location, data: {
          'lat': p.latitude,
          'lng': p.longitude,
          'speed': p.speed,
          'heading': p.heading,
          'accuracy': p.accuracy,
        });
      } catch (_) {
        // silent — بعداً retry
      }
    });
  }

  void stop() {
    _sub?.cancel();
    _sendTimer?.cancel();
    _sub = null;
    _sendTimer = null;
  }
}
