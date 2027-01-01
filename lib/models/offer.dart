class Offer {
  final int id;
  final int orderId;
  final String? driverName;
  final double distanceKm;
  final int secondsLeft;
  final double? pickupLat;
  final double? pickupLng;
  final double? dropoffLat;
  final double? dropoffLng;
  final String? vendorName;

  Offer({
    required this.id,
    required this.orderId,
    this.driverName,
    required this.distanceKm,
    required this.secondsLeft,
    this.pickupLat,
    this.pickupLng,
    this.dropoffLat,
    this.dropoffLng,
    this.vendorName,
  });

  factory Offer.fromJson(Map<String, dynamic> j) => Offer(
        id: (j['id'] as num).toInt(),
        orderId: (j['order_id'] as num).toInt(),
        driverName: j['driver_name']?.toString(),
        distanceKm: double.tryParse(j['distance_km'].toString()) ?? 0,
        secondsLeft: (j['seconds_left'] as num?)?.toInt() ?? 30,
        pickupLat: j['pickup_lat'] != null ? double.tryParse(j['pickup_lat'].toString()) : null,
        pickupLng: j['pickup_lng'] != null ? double.tryParse(j['pickup_lng'].toString()) : null,
        dropoffLat: j['dropoff_lat'] != null ? double.tryParse(j['dropoff_lat'].toString()) : null,
        dropoffLng: j['dropoff_lng'] != null ? double.tryParse(j['dropoff_lng'].toString()) : null,
        vendorName: j['vendor_name']?.toString(),
      );
}
