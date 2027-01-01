import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/offer_provider.dart';
import '../services/storage_service.dart';
import '../services/websocket_service.dart';
import '../widgets/offer_card.dart';
import 'active_order_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});
  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final WebSocketService _ws = WebSocketService();
  StreamSubscription? _msgSub;
  StreamSubscription? _statusSub;
  bool _online = false;
  WsStatus _wsStatus = WsStatus.disconnected;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final driverId = await StorageService.getDriverId();
    if (driverId != null) {
      _ws.connect(driverId);
      _msgSub = _ws.messageStream.listen(_onWsMessage);
      _statusSub = _ws.statusStream.listen((s) {
        if (mounted) setState(() => _wsStatus = s);
      });
    }
    await ref.read(authProvider.notifier).loadProfile();
    final d = ref.read(authProvider).driver;
    if (d != null) {
      setState(() => _online = d.isAvailable);
    }
    await ref.read(offerProvider.notifier).load();
    _initialized = true;
  }

  void _onWsMessage(Map<String, dynamic> msg) {
    final type = msg['type'];
    if (type == 'new_offer') {
      ref.read(offerProvider.notifier).addFromWs(msg);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('پیشنهاد جدید رسید!'),
            backgroundColor: Color(0xFF43A047),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _toggleOnline() async {
    final newVal = !_online;
    try {
      final api = ref.read(apiServiceProvider);
      final res = await api.post('/api/driver/status', data: {'is_available': newVal ? 1 : 0});
      if (res['success'] == true) {
        setState(() => _online = newVal);
        if (newVal) {
          await ref.read(offerProvider.notifier).load();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _acceptOffer(int offerId) async {
    final ok = await ref.read(offerProvider.notifier).accept(offerId);
    if (ok && mounted) {
      final offer = ref.read(offerProvider).offers.where((o) => o.id == offerId).firstOrNull;
      if (offer != null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ActiveOrderScreen(orderId: offer.orderId),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _msgSub?.cancel();
    _statusSub?.cancel();
    _ws.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final offers = ref.watch(offerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(auth.driver?.fullName ?? 'پیک'),
        actions: [
          // وضعیت WebSocket
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(
              Icons.circle,
              color: _wsStatus == WsStatus.connected
                  ? const Color(0xFF43A047)
                  : const Color(0xFFE53935),
              size: 14,
            ),
          ),
          // toggle آنلاین
          Switch(
            value: _online,
            onChanged: (_) => _toggleOnline(),
            activeColor: const Color(0xFF43A047),
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: _online ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
            child: Text(
              _online ? 'شما آنلاین هستید — منتظر پیشنهاد' : 'شما آفلاین هستید — برای دریافت پیشنهاد آنلاین شوید',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _online ? const Color(0xFF2E7D32) : const Color(0xFFC62828),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: offers.loading
                ? const Center(child: CircularProgressIndicator())
                : offers.offers.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox, size: 64, color: Colors.grey),
                            SizedBox(height: 12),
                            Text('پیشنهادی نیست — منتظر بمانید', style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 16),
                        itemCount: offers.offers.length,
                        itemBuilder: (_, i) {
                          final o = offers.offers[i];
                          return OfferCard(
                            offer: o,
                            onAccept: () => _acceptOffer(o.id),
                            onReject: () => ref.read(offerProvider.notifier).reject(o.id),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
