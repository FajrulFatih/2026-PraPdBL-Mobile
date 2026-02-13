import 'booking_status.dart';

class Booking {
  Booking({
    required this.id,
    required this.roomId,
    required this.userId,
    required this.statusId,
    required this.purpose,
    required this.startTime,
    required this.endTime,
    this.createdAt,
    this.updatedAt,
    this.status,
  });

  final int id;
  final int roomId;
  final int userId;
  final int statusId;
  final String purpose;
  final DateTime startTime;
  final DateTime endTime;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final BookingStatus? status;

  factory Booking.fromJson(Map<String, dynamic> json) {
    final statusJson = json['status'];
    return Booking(
      id: (json['id'] as num?)?.toInt() ?? 0,
      roomId: (json['roomId'] as num?)?.toInt() ?? 0,
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      statusId: (json['statusId'] as num?)?.toInt() ?? 0,
      purpose: (json['purpose'] as String?) ?? '',
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      createdAt: _tryParse(json['createdAt'] as String?),
      updatedAt: _tryParse(json['updatedAt'] as String?),
      status: statusJson is Map<String, dynamic>
          ? BookingStatus.fromJson(statusJson)
          : null,
    );
  }

  static DateTime? _tryParse(String? value) {
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }
}

class BookingCreateRequest {
  BookingCreateRequest({
    this.bookingId,
    required this.roomId,
    required this.userId,
    required this.purpose,
    required this.startTime,
    required this.endTime,
  });

  final int? bookingId;
  final int roomId;
  final int userId;
  final String purpose;
  final DateTime startTime;
  final DateTime endTime;

  Map<String, dynamic> toJson() {
    final payload = <String, dynamic>{
      if (bookingId != null) 'bookingId': bookingId,
      'roomId': roomId,
      'userId': userId,
      'purpose': purpose,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
    };
    return payload;
  }
}
