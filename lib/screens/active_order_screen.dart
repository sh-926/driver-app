import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../models/offer.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';
import '../widgets/map_widget.dart';

class ActiveOrderScreen extends ConsumerStatefulWidget {
  final int orderId;
  const ActiveOrderScreen({super.key, required this.orderId});
  @override
  ConsumerState<ActiveOrderScreen> createState() => _ActiveOrderScreenState();
}

class _ActiveOrderScreenState extends ConsumerState<ActiveOrderScreen> {
  final _otpController = TextEditingController();
  LocationService? _locationService;
  List<LatLng> _routePoints = [];
  Timer? _etaTimer;
  String? _etaText;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await ref.read(activeOrderProvider.notifier).load(widget.orderId);

    _locationService = LocationService(ref.read(apiServiceProvider));
    try {
      await _locationService!.start();
    } catch (_) {}

    _etaTimer = Timer.periodic(const Duration(seconds: 10), (_) => _updateRoute());
  }

  Future<void> _updateRoute() async {
    final o = ref.read(activeOrderProvider).order;
    if (o == null) return;
    final driver = _locationService?.lastPosition;
    if (driver == null) return;
    try {
      final api = ref.read(apiServiceProvider);
      final res = await api.get('/api/route', query: {
        'from': '${driver.latitude},${driver.longitude}',
        'to': '${o.dropoffLat},${o.dropoffLng}',
      });
      if (res['success'] == true && res['geojson'] != null) {
        final coords = res['geojson']['features']?[0]?['geometry']?['coordinates'];
        if (coords is List) {
          setState(() {
            _routePoints = coords.map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble())).toList();
            _etaText = '${res['duration_min']} دقیقه — ${res['distance_km']} کیلومتر';
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _pickedUp() async {
    final ok = await ref.read(activeOrderProvider.notifier).pickedUp(widget.orderId);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تحویل از فروشگاه ثبت شد'), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> _generateOtp() async {
    final code = await ref.read(activeOrderProvider.notifier).generateOtp(widget.orderId);
    if (code != null && mounted) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('کد تحویل (OTP)'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('این کد را به مشتری بگویید:'),
              const SizedBox(height: 16),
              SelectableText(code, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 4)),
              const SizedBox(height: 8),
              const Text('اعتبار: ۱۵ دقیقه', style: TextStyle(color: Colors.grey)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('باشه'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _deliver() async {
    final otp = _otpController.text.trim();
    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('کد ۶ رقمی را وارد کنید'), backgroundColor: Colors.red),
      );
      return;
    }
    final ok = await ref.read(activeOrderProvider.notifier).deliver(widget.orderId, otp);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تحویل با موفقیت ثبت شد'), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ref.read(activeOrderProvider).error ?? 'خطا'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void dispose() {
    _locationService?.stop();
    _etaTimer?.cancel();
    _otpController.dispose();
    ref.read(activeOrderProvider.notifier).clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderState = ref.watch(activeOrderProvider);
    final o = orderState.order;
    final driver = _locationService?.lastPosition;

    return Scaffold(
      appBar: AppBar(title: const Text('سفارش فعال')),
      body: orderState.loading
          ? const Center(child: CircularProgressIndicator())
          : o == null
              ? const Center(child: Text('سفارش یافت نشد'))
              : Column(
                  children: [
                    Expanded(
                      child: MapWidget(
                        driver: driver != null ? LatLng(driver.latitude, driver.longitude) : null,
                        pickup: o.pickupLat != null ? LatLng(o.pickupLat!, o.pickupLng!) : null,
                        dropoff: o.dropoffLat != null ? LatLng(o.dropoffLat!, o.dropoffLng!) : null,
                        routePoints: _routePoints,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                        boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black12)],
                      ),
                      child: SafeArea(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.circle, color: Colors.orange, size: 12),
                                const SizedBox(width: 8),
                                Text('وضعیت: ${o.status}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                            if (_etaText != null) ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.timer, size: 18, color: Colors.grey),
                                  const SizedBox(width: 6),
                                  Text(_etaText!),
                                ],
                              ),
                            ],
                            const SizedBox(height: 12),
                            if (o.status == 'driver_assigned' || o.status == 'driver_accepted')
                              ElevatedButton.icon(
                                onPressed: _pickedUp,
                                icon: const Icon(Icons.shopping_bag),
                                label: const Text('پیک کردم (تحویل از فروشگاه)'),
                              ),
                            if (o.status == 'picked_up' || o.status == 'in_transit') ...[
                              OutlinedButton.icon(
                                onPressed: _generateOtp,
                                icon: const Icon(Icons.vpn_key),
                                label: const Text('تولید OTP'),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _otpController,
                                      keyboardType: TextInputType.number,
                                      maxLength: 6,
                                      textAlign: TextAlign.center,
                                      decoration: const InputDecoration(
                                        labelText: 'OTP مشتری',
                                        counterText: '',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: _deliver,
                                    child: const Text('تحویل'),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () {
                                ref.read(activeOrderProvider.notifier).cancel(widget.orderId, 'لغو توسط پیک');
                                Navigator.pop(context);
                              },
                              icon: const Icon(Icons.cancel, color: Colors.red),
                              label: const Text('لغو سفارش', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
