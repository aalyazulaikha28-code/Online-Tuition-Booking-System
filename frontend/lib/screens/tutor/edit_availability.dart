
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class EditAvailabilityScreen extends StatefulWidget {
  final Map<String, dynamic> availability;

  const EditAvailabilityScreen({
    super.key,
    required this.availability,
  });

  @override
  State<EditAvailabilityScreen> createState() =>
      _EditAvailabilityScreenState();
}

class _EditAvailabilityScreenState
    extends State<EditAvailabilityScreen> {
  final Color primaryColor = const Color(0xFF4F6F88);
  final Color backgroundColor = const Color(0xFFE3EBFA);

  DateTime? selectedDate;
  TimeOfDay? startTime;
  TimeOfDay? endTime;

  DateTime? originalDate;
  TimeOfDay? originalStartTime;
  TimeOfDay? originalEndTime;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    originalDate = _parseDate(
      widget.availability['availableDate'],
    );

    originalStartTime = _parseTime(
      widget.availability['startTime'],
    );

    originalEndTime = _parseTime(
      widget.availability['endTime'],
    );

    _resetForm();
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;

    try {
      final text = value.toString().substring(0, 10);
      final parts = text.split('-');

      return DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
    } catch (_) {
      return null;
    }
  }

  TimeOfDay? _parseTime(dynamic value) {
    if (value == null) return null;

    try {
      final parts = value.toString().split(':');

      return TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    } catch (_) {
      return null;
    }
  }

  String _dateText(DateTime? date) {
    if (date == null) return 'DD / MM / YYYY';

    return '${date.day.toString().padLeft(2, '0')} / '
        '${date.month.toString().padLeft(2, '0')} / '
        '${date.year}';
  }

  String _timeText(TimeOfDay? time) {
    if (time == null) return '';

    return time.format(context);
  }

  String _formatDateForApi(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String _formatTimeForApi(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}:00';
  }

  int _minutes(TimeOfDay time) {
    return time.hour * 60 + time.minute;
  }

  void _resetForm() {
    setState(() {
      selectedDate = originalDate;
      startTime = originalStartTime;
      endTime = originalEndTime;
    });
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 2),
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  Future<void> _pickTime(bool isStart) async {
    final time = await showTimePicker(
      context: context,
      initialTime: isStart
          ? startTime ?? const TimeOfDay(hour: 9, minute: 0)
          : endTime ?? const TimeOfDay(hour: 10, minute: 0),
    );

    if (time != null) {
      setState(() {
        if (isStart) {
          startTime = time;
        } else {
          endTime = time;
        }
      });
    }
  }

  Future<void> _update() async {
    if (selectedDate == null ||
        startTime == null ||
        endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all fields.'),
        ),
      );
      return;
    }

    if (_minutes(startTime!) >= _minutes(endTime!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End time must be later than start time.'),
        ),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      await ApiService.updateTutorAvailability(
        int.parse(
          widget.availability['availabilityID'].toString(),
        ),
        _formatDateForApi(selectedDate!),
        _formatTimeForApi(startTime!),
        _formatTimeForApi(endTime!),
        int.parse(
          widget.availability['subjectCode'].toString(),
        ),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Availability updated successfully.'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() => isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update: $e')),
      );
    }
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: Colors.grey.shade500,
        fontSize: 11,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 11,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _timeField({
    required String label,
    required TimeOfDay? value,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        InkWell(
          onTap: onTap,
          child: InputDecorator(
            decoration: _decoration('Select time'),
            child: Text(
              _timeText(value),
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final subjectName =
        widget.availability['subjectName']?.toString() ??
        widget.availability['subjectCode']?.toString() ??
        'Unknown Subject';

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 15, 18, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_new),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white70,
                      foregroundColor: primaryColor,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            const Text(
              'Update Availability',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

              Image.asset(
                'assets/images/update.png',
                height: 210,
                fit: BoxFit.contain,
              ),

              const SizedBox(height: 15),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                ),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Subject'),

                          InputDecorator(
                            decoration: _decoration('Subject'),
                            child: Text(
                              subjectName,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black87,
                              ),
                            ),
                          ),

                          const SizedBox(height: 13),

                          _fieldLabel('Available Date'),

                          InkWell(
                            onTap: _pickDate,
                            child: InputDecorator(
                              decoration: _decoration(
                                'DD / MM / YYYY',
                              ).copyWith(
                                suffixIcon: const Icon(
                                  Icons.calendar_month,
                                  size: 18,
                                ),
                              ),
                              child: Text(
                                _dateText(selectedDate),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 13),

                          _timeField(
                            label: 'Start Time',
                            value: startTime,
                            onTap: () => _pickTime(true),
                          ),

                          const SizedBox(height: 13),

                          _timeField(
                            label: 'End Time',
                            value: endTime,
                            onTap: () => _pickTime(false),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed:
                                isSaving ? null : _resetForm,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.grey.shade300,
                              foregroundColor: Colors.black54,
                              side: BorderSide.none,
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                            child: const Text('RESET'),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed:
                                isSaving ? null : _update,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFF5145E5),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                            child: isSaving
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child:
                                        CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('UPDATE'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
