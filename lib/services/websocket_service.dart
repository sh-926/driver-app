import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../config/api_config.dart';

enum WsStatus { disconnected, connecting, connected }

class WebSocketService {
  WebSocketChannel? _channel;
  Timer? _pingTimer;
  Timer? _reconnectTimer;
  int _reconnectAttempt = 0;
  bool _intentionalClose = false;
  int? _driverId;

  final _statusController = StreamController<WsStatus>.broadcast();
  final _messageController = StreamController<Map<String, dynamic>>.broadcast();

  Stream<WsStatus> get statusStream => _statusController.stream;
  Stream<Map<String, dynamic>> get messageStream => _messageController.stream;

  WsStatus _status = WsStatus.disconnected;
  WsStatus get status => _status;

  void connect(int driverId) {
    _driverId = driverId;
    _intentionalClose = false;
    _reconnectAttempt = 0;
    _open();
  }

  void _open() {
    if (_driverId == null) return;
    _setStatus(WsStatus.connecting);

    try {
      final url = '${ApiConfig.wsUrl}?driver_id=$_driverId';
      _channel = WebSocketChannel.connect(Uri.parse(url));

      _channel!.stream.listen(
        (data) {
          _reconnectAttempt = 0;
          _setStatus(WsStatus.connected);
          _startPing();
          try {
            final msg = jsonDecode(data.toString());
            if (msg is Map<String, dynamic>) {
              _messageController.add(msg);
            }
          } catch (_) {}
        },
        onDone: _onDisconnect,
        onError: (_) => _onDisconnect(),
      );
    } catch (_) {
      _onDisconnect();
    }
  }

  void _onDisconnect() {
    _pingTimer?.cancel();
    _setStatus(WsStatus.disconnected);
    if (_intentionalClose) return;
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    _reconnectAttempt++;
    // exponential backoff: 1s, 2s, 4s, 8s, 16s, 30s (cap)
    final seconds = [1, 2, 4, 8, 16, 30][_reconnectAttempt.clamp(0, 5)];
    _reconnectTimer = Timer(Duration(seconds: seconds), _open);
  }

  void _startPing() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 25), (_) {
      try {
        _channel?.sink.add(jsonEncode({'type': 'ping'}));
      } catch (_) {}
    });
  }

  void _setStatus(WsStatus s) {
    _status = s;
    _statusController.add(s);
  }

  void disconnect() {
    _intentionalClose = true;
    _pingTimer?.cancel();
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _channel = null;
    _setStatus(WsStatus.disconnected);
  }

  void dispose() {
    disconnect();
    _statusController.close();
    _messageController.close();
  }
}
