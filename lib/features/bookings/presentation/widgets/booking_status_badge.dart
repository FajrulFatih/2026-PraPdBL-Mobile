import 'package:flutter/material.dart';

import '../../model/booking_status.dart';

class BookingStatusBadge extends StatelessWidget {
  const BookingStatusBadge({
    super.key,
    this.status,
    this.statusId,
  });

  final BookingStatus? status;
  final int? statusId;

  @override
  Widget build(BuildContext context) {
    final label = _buildLabel();
    final color = _statusColor(status?.code ?? status?.label ?? '');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }

  String _buildLabel() {
    if (status?.label != null && status!.label!.trim().isNotEmpty) {
      return status!.label!.trim();
    }
    if (status?.code != null && status!.code!.trim().isNotEmpty) {
      return status!.code!.trim();
    }
    if (statusId != null && statusId! > 0) {
      return 'Status $statusId';
    }
    return 'Unknown';
  }

  Color _statusColor(String raw) {
    final code = raw.toUpperCase();
    if (code.contains('PENDING')) return Colors.amber.shade700;
    if (code.contains('APPROVED')) return Colors.green.shade700;
    if (code.contains('REJECTED')) return Colors.red.shade700;
    return Colors.blueGrey.shade600;
  }
}
