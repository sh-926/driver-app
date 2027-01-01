import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/api_config.dart';
import '../models/offer.dart';
import '../services/api_service.dart';
import 'auth_provider.dart';

class OfferState {
  final List<Offer> offers;
  final bool loading;
  final String? error;

  const OfferState({
    this.offers = const [],
    this.loading = false,
    this.error,
  });

  OfferState copyWith({
    List<Offer>? offers,
    bool? loading,
    String? error,
  }) =>
      OfferState(
        offers: offers ?? this.offers,
        loading: loading ?? this.loading,
        error: error,
      );
}

class OfferNotifier extends StateNotifier<OfferState> {
  final ApiService _api;
  Timer? _countdownTimer;

  OfferNotifier(this._api) : super(const OfferState());

  Future<void> load() async {
    state = state.copyWith(loading: true, error: null);
    try {
      final res = await _api.get(ApiConfig.offers);
      if (res['success'] == true && res['offers'] is List) {
        final list = (res['offers'] as List)
            .map((e) => Offer.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        state = state.copyWith(loading: false, offers: list);
        _startCountdown();
      }
    } on ApiException catch (e) {
      state = state.copyWith(loading: false, error: e.message);
    }
  }

  void addFromWs(Map<String, dynamic> msg) {
    final offer = Offer(
      id: (msg['offer_id'] as num).toInt(),
      orderId: (msg['order_id'] as num).toInt(),
      distanceKm: double.tryParse(msg['distance_km'].toString()) ?? 0,
      secondsLeft: (msg['seconds_left'] as num?)?.toInt() ?? 30,
    );
    state = state.copyWith(offers: [...state.offers, offer]);
    _startCountdown();
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final updated = state.offers
          .map((o) {
            if (o.secondsLeft <= 0) return o;
            return Offer(
              id: o.id,
              orderId: o.orderId,
              driverName: o.driverName,
              distanceKm: o.distanceKm,
              secondsLeft: o.secondsLeft - 1,
              pickupLat: o.pickupLat,
              pickupLng: o.pickupLng,
              dropoffLat: o.dropoffLat,
              dropoffLng: o.dropoffLng,
              vendorName: o.vendorName,
            );
          })
          .where((o) => o.secondsLeft > 0)
          .toList();
      state = state.copyWith(offers: updated);
      if (updated.isEmpty) _countdownTimer?.cancel();
    });
  }

  Future<bool> accept(int offerId) async {
    try {
      final res = await _api.post(ApiConfig.offerAccept(offerId));
      if (res['success'] == true) {
        state = state.copyWith(
          offers: state.offers.where((o) => o.id != offerId).toList(),
        );
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<void> reject(int offerId) async {
    try {
      await _api.post(ApiConfig.offerReject(offerId));
    } catch (_) {}
    state = state.copyWith(
      offers: state.offers.where((o) => o.id != offerId).toList(),
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }
}

final offerProvider =
    StateNotifierProvider<OfferNotifier, OfferState>((ref) {
  return OfferNotifier(ref.read(apiServiceProvider));
});
