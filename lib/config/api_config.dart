class ApiConfig {
  // Base URL — production
  static const String baseUrl = 'https://hotdbuy.ir';
  
  // WebSocket — با driver_id در query string
  static const String wsUrl = 'wss://hotdbuy.ir/ws/location/';
  
  // API endpoints
  static const String login = '/api/driver/login';
  static const String profile = '/api/driver/profile';
  static const String status = '/api/driver/status';
  static const String fcmToken = '/api/driver/fcm-token';
  static const String orders = '/api/driver/orders';
  static const String offers = '/api/driver/offers';
  static const String location = '/api/driver/location';
  static const String route = '/api/route';
  
  // Order endpoints (need orderId)
  static String orderTrack(int id) => '/api/order/$id/track';
  static String orderPickedUp(int id) => '/api/order/$id/picked-up';
  static String orderDelivered(int id) => '/api/order/$id/delivered';
  static String orderCancel(int id) => '/api/order/$id/cancel';
  static String orderGenerateOtp(int id) => '/api/order/$id/generate-otp';
  
  // Offer endpoints (need offerId)
  static String offerAccept(int id) => '/api/driver/offers/$id/accept';
  static String offerReject(int id) => '/api/driver/offers/$id/reject';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
