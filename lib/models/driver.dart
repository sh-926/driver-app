class Driver {
  final int id;
  final String fullName;
  final String mobile;
  final bool isAvailable;
  final double? lastLat;
  final double? lastLng;
  final String? lastSeenAt;

  Driver({
    required this.id,
    required this.fullName,
    required this.mobile,
    required this.isAvailable,
    this.lastLat,
    this.lastLng,
    this.lastSeenAt,
  });

  factory Driver.fromJson(Map<String, dynamic> j) => Driver(
        id: (j['id'] as num).toInt(),
        fullName: (j['full_name'] ?? '').toString(),
        mobile: (j['mobile'] ?? '').toString(),
        isAvailable: (j['is_available'] ?? 0).toString() == '1' ||
            j['is_available'] == true,
        lastLat: j['last_lat'] != null ? double.tryParse(j['last_lat'].toString()) : null,
        lastLng: j['last_lng'] != null ? double.tryParse(j['last_lng'].toString()) : null,
        lastSeenAt: j['last_seen_at']?.toString(),
      );
}
