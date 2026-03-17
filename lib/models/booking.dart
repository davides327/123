class Booking {
  final int id;
  final String orderNo;
  final int userId;
  final int yardId;
  final int? roomId;
  DateTime checkIn;
  DateTime checkOut;
  int nights;
  int adults;
  int children;
  int guests;
  String? guestName;
  String? guestPhone;
  double total;
  double finalPrice;
  String status;
  String payment;
  DateTime? paymentTime;
  String? note;
  DateTime createdAt;
  String? yardName;
  String? roomName;

  Booking({
    required this.id,
    required this.orderNo,
    required this.userId,
    required this.yardId,
    this.roomId,
    DateTime? checkIn,
    DateTime? checkOut,
    this.nights = 1,
    this.adults = 2,
    this.children = 0,
    this.guests = 2,
    this.guestName,
    this.guestPhone,
    this.total = 0,
    this.finalPrice = 0,
    this.status = 'pending',
    this.payment = 'unpaid',
    this.paymentTime,
    this.note,
    DateTime? createdAt,
    this.yardName,
    this.roomName,
  })  : checkIn = checkIn ?? DateTime.now(),
        checkOut = checkOut ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now();

  factory Booking.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      try {
        return DateTime.tryParse(value.toString());
      } catch (e) {
        return null;
      }
    }

    return Booking(
      id: json['id'] ?? 0,
      orderNo: json['order_no'] ?? '',
      userId: json['user_id'] ?? 0,
      yardId: json['yard_id'] ?? 0,
      roomId: json['room_id'],
      checkIn: parseDate(json['check_in']),
      checkOut: parseDate(json['check_out']),
      nights: json['nights'] ?? 1,
      adults: json['adults'] ?? 2,
      children: json['children'] ?? 0,
      guests: json['guests'] ?? 2,
      guestName: json['guest_name'] ?? json['contact_name'],
      guestPhone: json['guest_phone'] ?? json['contact_phone'],
      total: double.tryParse(json['total']?.toString() ?? json['final_price']?.toString() ?? '0') ?? 0,
      finalPrice: double.tryParse(json['final_price']?.toString() ?? json['total']?.toString() ?? '0') ?? 0,
      status: json['status'] ?? 'pending',
      payment: json['payment'] ?? 'unpaid',
      paymentTime: parseDate(json['payment_time']),
      note: json['note'] ?? json['remark'],
      createdAt: parseDate(json['created_at']),
      yardName: json['yard_name'] ?? json['yardName'],
      roomName: json['room_name'],
    );
  }

  String get statusText {
    switch (status) {
      case 'pending': return '待确认';
      case 'confirmed': return '已确认';
      case 'paid': return '已付款';
      case 'completed': return '已完成';
      case 'cancelled': return '已取消';
      default: return status;
    }
  }

  String get paymentText {
    switch (payment) {
      case 'paid': return '已支付';
      case 'unpaid': return '待支付';
      default: return payment;
    }
  }
}
