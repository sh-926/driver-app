import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/api_config.dart';
import '../models/driver.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AuthState {
  final bool loading;
  final Driver? driver;
  final String? error;
  final bool loggedIn;

  const AuthState({
    this.loading = false,
    this.driver,
    this.error,
    this.loggedIn = false,
  });

  AuthState copyWith({
    bool? loading,
    Driver? driver,
    String? error,
    bool? loggedIn,
  }) =>
      AuthState(
        loading: loading ?? this.loading,
        driver: driver ?? this.driver,
        error: error,
        loggedIn: loggedIn ?? this.loggedIn,
      );
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiService _api;
  AuthNotifier(this._api) : super(const AuthState());

  Future<void> checkAuth() async {
    state = state.copyWith(loading: true);
    final ok = await StorageService.isLoggedIn();
    if (!ok) {
      state = state.copyWith(loading: false, loggedIn: false);
      return;
    }
    await loadProfile();
  }

  Future<void> login(String mobile) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final res = await _api.post(ApiConfig.login, data: {'mobile': mobile});
      if (res['success'] != true) {
        state = state.copyWith(
          loading: false,
          error: res['error']?.toString() ?? 'ورود ناموفق',
        );
        return;
      }
      await StorageService.saveAuth(
        token: res['token'].toString(),
        driverId: (res['driver_id'] as num).toInt(),
        driverName: (res['driver_name'] ?? '').toString(),
      );
      await loadProfile();
    } on ApiException catch (e) {
      state = state.copyWith(loading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(loading: false, error: 'خطای ناشناخته');
    }
  }

  Future<void> loadProfile() async {
    try {
      final res = await _api.get(ApiConfig.profile);
      if (res['success'] == true && res['driver'] != null) {
        state = state.copyWith(
          loading: false,
          loggedIn: true,
          driver: Driver.fromJson(Map<String, dynamic>.from(res['driver'])),
        );
      } else {
        state = state.copyWith(loading: false, loggedIn: false);
      }
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await StorageService.clear();
        state = state.copyWith(loading: false, loggedIn: false);
      } else {
        state = state.copyWith(loading: false, error: e.message);
      }
    }
  }

  Future<void> logout() async {
    await StorageService.clear();
    state = const AuthState(loggedIn: false);
  }
}

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(apiServiceProvider));
});
