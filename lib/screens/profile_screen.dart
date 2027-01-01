import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final d = auth.driver;

    return Scaffold(
      appBar: AppBar(title: const Text('پروفایل')),
      body: d == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 16),
                const Center(
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Color(0xFF1E88E5),
                    child: Icon(Icons.person, size: 60, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 24),
                _row(Icons.person, 'نام', d.fullName),
                _row(Icons.phone, 'موبایل', d.mobile),
                _row(
                  Icons.circle,
                  'وضعیت',
                  d.isAvailable ? 'آنلاین' : 'آفلاین',
                  color: d.isAvailable ? Colors.green : Colors.red,
                ),
                if (d.lastLat != null && d.lastLng != null)
                  _row(Icons.location_on, 'آخرین موقعیت', '${d.lastLat}, ${d.lastLng}'),
                if (d.lastSeenAt != null) _row(Icons.access_time, 'آخرین حضور', d.lastSeenAt!),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('خروج از حساب'),
                        content: const Text('آیا مطمئن هستید؟'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('انصراف')),
                          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('خروج')),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await ref.read(authProvider.notifier).logout();
                      if (context.mounted) {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                          (_) => false,
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('خروج از حساب'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                ),
              ],
            ),
    );
  }

  Widget _row(IconData icon, String label, String value, {Color? color}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: color ?? Colors.grey[700]),
        title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        subtitle: Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
