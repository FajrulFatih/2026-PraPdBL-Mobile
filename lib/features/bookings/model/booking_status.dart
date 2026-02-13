class BookingStatus {
  BookingStatus({
    required this.id,
    required this.code,
    required this.label,
  });

  final int id;
  final String? code;
  final String? label;

  factory BookingStatus.fromJson(Map<String, dynamic> json) {
    return BookingStatus(
      id: (json['id'] as num?)?.toInt() ?? 0,
      code: json['code'] as String?,
      label: json['label'] as String?,
    );
  }
}
