class Logistics {
  final int id;
  final String orderNo;
  final String courierName;
  final String courierPhone;
  final String trackingNumber;
  final String status;
  final String? currentLocation;
  final DateTime? estimatedTime;
  final List<LogisticsEvent> events;

  Logistics({
    required this.id,
    required this.orderNo,
    required this.courierName,
    required this.courierPhone,
    required this.trackingNumber,
    required this.status,
    this.currentLocation,
    this.estimatedTime,
    required this.events,
  });

  factory Logistics.fromJson(Map<String, dynamic> json) {
    return Logistics(
      id: json['id'] ?? 0,
      orderNo: json['order_no'] ?? '',
      courierName: json['courier_name'] ?? '',
      courierPhone: json['courier_phone'] ?? '',
      trackingNumber: json['tracking_number'] ?? '',
      status: json['status'] ?? 'pending',
      currentLocation: json['current_location'],
      estimatedTime: json['estimated_time'] != null
          ? DateTime.tryParse(json['estimated_time'].toString())
          : null,
      events: (json['events'] as List?)
              ?.map((e) => LogisticsEvent.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class LogisticsEvent {
  final DateTime time;
  final String status;
  final String location;
  final String description;

  LogisticsEvent({
    required this.time,
    required this.status,
    required this.location,
    required this.description,
  });

  factory LogisticsEvent.fromJson(Map<String, dynamic> json) {
    return LogisticsEvent(
      time: DateTime.tryParse(json['time']?.toString() ?? '') ?? DateTime.now(),
      status: json['status'] ?? '',
      location: json['location'] ?? '',
      description: json['description'] ?? '',
    );
  }
}
