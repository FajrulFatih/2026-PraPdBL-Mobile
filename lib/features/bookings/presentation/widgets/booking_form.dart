import 'package:flutter/material.dart';

import '../../../../core/utils/date_time_format.dart';
import '../../model/booking.dart';

class BookingFormData {
  BookingFormData({
    required this.roomId,
    required this.userId,
    required this.purpose,
    required this.startTime,
    required this.endTime,
  });

  final int roomId;
  final int userId;
  final String purpose;
  final DateTime startTime;
  final DateTime endTime;
}

class BookingForm extends StatefulWidget {
  const BookingForm({
    super.key,
    required this.onSubmit,
    this.initialBooking,
    this.submitLabel = 'Submit',
  });

  final Booking? initialBooking;
  final String submitLabel;
  final Future<void> Function(BookingFormData data) onSubmit;

  @override
  State<BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends State<BookingForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _roomIdController;
  late final TextEditingController _userIdController;
  late final TextEditingController _purposeController;

  DateTime? _startTime;
  DateTime? _endTime;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final booking = widget.initialBooking;
    _roomIdController = TextEditingController(text: booking?.roomId.toString() ?? '');
    _userIdController = TextEditingController(text: booking?.userId.toString() ?? '');
    _purposeController = TextEditingController(text: booking?.purpose ?? '');
    _startTime = booking?.startTime;
    _endTime = booking?.endTime;
  }

  @override
  void dispose() {
    _roomIdController.dispose();
    _userIdController.dispose();
    _purposeController.dispose();
    super.dispose();
  }

  Future<void> _pickStartTime() async {
    final selected = await _pickDateTime(initial: _startTime);
    if (selected != null) {
      setState(() {
        _startTime = selected;
      });
    }
  }

  Future<void> _pickEndTime() async {
    final selected = await _pickDateTime(initial: _endTime);
    if (selected != null) {
      setState(() {
        _endTime = selected;
      });
    }
  }

  Future<DateTime?> _pickDateTime({DateTime? initial}) async {
    final now = DateTime.now();
    final initialDate = initial ?? now;
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (date == null) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startTime == null || _endTime == null) {
      _showMessage('Please select start and end time.');
      return;
    }
    if (!_endTime!.isAfter(_startTime!)) {
      _showMessage('End time must be after start time.');
      return;
    }

    final roomId = int.tryParse(_roomIdController.text.trim());
    final userId = int.tryParse(_userIdController.text.trim());

    if (roomId == null || roomId <= 0 || userId == null || userId <= 0) {
      _showMessage('Room ID and User ID must be valid numbers.');
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      await widget.onSubmit(
        BookingFormData(
          roomId: roomId,
          userId: userId,
          purpose: _purposeController.text.trim(),
          startTime: _startTime!,
          endTime: _endTime!,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _roomIdController,
            decoration: const InputDecoration(
              labelText: 'Room ID',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Room ID is required.';
              }
              if (int.tryParse(value.trim()) == null) {
                return 'Enter a valid number.';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _userIdController,
            decoration: const InputDecoration(
              labelText: 'User ID',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'User ID is required.';
              }
              if (int.tryParse(value.trim()) == null) {
                return 'Enter a valid number.';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _purposeController,
            decoration: const InputDecoration(
              labelText: 'Purpose',
              border: OutlineInputBorder(),
            ),
            maxLines: 2,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Purpose is required.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          _DateField(
            label: 'Start Time',
            value: _startTime,
            onTap: _pickStartTime,
          ),
          const SizedBox(height: 12),
          _DateField(
            label: 'End Time',
            value: _endTime,
            onTap: _pickEndTime,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(widget.submitLabel),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final display = value == null ? 'Select date & time' : formatDateTime(value!);
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        child: Text(display),
      ),
    );
  }
}
