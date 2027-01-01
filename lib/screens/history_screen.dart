import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/api_config.dart';
import '../models/order.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});
  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final List<DeliveryOrder> _orders = [];
  bool _loading = false;
  int _page = 1;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);
    try {
      final api = ref.read(apiServiceProvider);
      final res = await api.get(ApiConfig.orders, query: {'page': _page, 'limit': 20});
      if (res['success'] == true && res['orders'] is List) {
        final list = (res['orders'] as List)
            .map((e) => DeliveryOrder.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        setState(() {
          _orders.addAll(list);
          _hasMore = list.length == 20;
          _page++;
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: Colors.red),
        );
      }
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تاریخچه سفارش‌ها')),
      body: _orders.isEmpty && !_loading
          ? const Center(child: Text('سفارشی ثبت نشده'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _orders.length + (_hasMore ? 1 : 0),
              itemBuilder: (_, i) {
                if (i == _orders.length) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: _loading
                          ? const CircularProgressIndicator()
                          : TextButton(onPressed: _load, child: const Text('بیشتر')),
                    ),
                  );
                }
                final o = _orders[i];
                final isDelivered = o.status == 'delivered';
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(
                      isDelivered ? Icons.check_circle : Icons.cancel,
                      color: isDelivered ? Colors.green : Colors.red,
                    ),
                    title: Text('سفارش #${o.orderId}'),
                    subtitle: Text('${o.status} — ${o.deliveredAt ?? o.cancelledAt ?? o.assignedAt ?? ''}'),
                    trailing: Text(o.status == 'delivered' ? 'تحویل' : 'لغو'),
                  ),
                );
              },
            ),
    );
  }
}
