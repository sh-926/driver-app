import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/api_config.dart';
import '../models/order.dart';
import '../services/api_service.dart';
import 'auth_provider.dart';

class ActiveOrderState {
  final DeliveryOrder? order;
  final bool loading;
  final String? error;
  final String? otp;

  const ActiveOrderState({
    this.order,
    this.loading = false,
    this.error,
    this.otp,
  });

  ActiveOrderState copyWith({
    DeliveryOrder? order,
    bool? loading,
    String? error,
    String? otp,
    bool clearOrder = false,
    bool clearOtp = false,
  }) =>
      ActiveOrderState(
        order: clearOrder ? null : (order ?? this.order),
        loading: loading ?? this.loading,
        error: error,
        otp: clearOtp ? null : (otp ?? this.otp),
      );
}

class ActiveOrderNotifier extends StateNotifier<ActiveOrderState> {
  final ApiService _api;
  ActiveOrderNotifier(this._api) : super(const ActiveOrderState());

  Future<void> load(int orderId) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final res = await _api.get(ApiConfig.orderTrack(orderId));
      if (res['success'] == true && res['order'] != null) {
        state = state.copyWith(
          loading: false,
          order: DeliveryOrder.fromJson(Map<String, dynamic>.from(res['order'])),
        );
      }
    } on ApiException catch (e) {
      state = state.copyWith(loading: false, error: e.message);
    }
  }

  Future<bool> pickedUp(int orderId) async {
    try {
      final res = await _api.post(ApiConfig.orderPickedUp(orderId));
      if (res['success'] == true) {
        await load(orderId);
        return true;
      }
    } on ApiException catch (e) {
      state = state.copyWith(error: e.message);
    }
    return false;
  }

  Future<String?> generateOtp(int orderId) async {
    try {
      final res = await _api.post(ApiConfig.orderGenerateOtp(orderId));
      if (res['success'] == true) {
        final code = res['otp_code']?.toString();
        state = state.copyWith(otp: code);
        return code;
      }
    } on ApiException catch (e) {
      state = state.copyWith(error: e.message);
    }
    return null;
  }

  Future<bool> deliver(int orderId, String otp) async {
    try {
      final res = await _api.post(ApiConfig.orderDelivered(orderId), data: {'otp': otp});
      if (res['success'] == true) {
        state = state.copyWith(clearOrder: true, clearOtp: true);
        return true;
      } else {
        state = state.copyWith(error: res['error']?.toString() ?? 'OTP نامعتبر');
      }
    } on ApiException catch (e) {
      state = state.copyWith(error: e.message);
    }
    return false;
  }

  Future<void> cancel(int orderId, String reason) async {
    try {
      await _api.post(ApiConfig.orderCancel(orderId), data: {'reason': reason});
      state = state.copyWith(clearOrder: true);
    } catch (_) {}
  }

  void clear() => state = const ActiveOrderState();
}

final activeOrderProvider =
    StateNotifierProvider<ActiveOrderNotifier, ActiveOrderState>((ref) {
  return ActiveOrderNotifier(ref.read(apiServiceProvider));
});
