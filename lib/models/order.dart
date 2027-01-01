class DeliveryOrder {
  final int id;
  final int orderId;
  final String status;
  final String? deliveryType;
  final double? pickupLat;
  final double? pickupLng;
  final double? dropoffLat;
  final double? dropoffLng;
  final String? deliveredAt;
  final String? cancelledAt;
  final String? assignedAt;

  DeliveryOrder({
    required this.id,
    required this.orderId,
    required this.status,
    this.deliveryType,
    this.pickupLat,
    this.pickupLng,
    this.dropoffLat,
    this.dropoffLng,
    this.deliveredAt,
    this.cancelledAt,
    this.assignedAt,
  });

  factory DeliveryOrder.fromJson(Map<String, dynamic> j) => DeliveryOrder(
        id: (j['id'] as num).toInt(),
        orderId: (j['order_id'] as num).toInt(),
        status: (j['status'] ?? '').toString(),
        deliveryType: j['delivery_type']?.toString(),
        pickupLat: j['pickup_lat'] != null ? double.tryParse(j['pickup_lat'].toString()) : null,
        pickupLng: j['pickup_lng'] != null ? double.tryParse(j['pickup_lng'].toString()) : null,
        dropoffLat: j['dropoff_lat'] != null ? double.tryParse(j['dropoff_lat'].toString()) : null,
        dropoffLng: j['dropoff_lng'] != null ? double.tryParse(j['dropoff_lng'].toString()) : null,
        deliveredAt: j['delivered_at']?.toString(),
        cancelledAt: j['cancelled_at']?.toString(),
        assignedAt: j['assigned_at']?.toString(),
      );
}
