
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AddAvailabilityScreen extends StatefulWidget {
  final int tutorID;

  const AddAvailabilityScreen({
    super.key,
    required this.tutorID,
  });

  @override
  State<AddAvailabilityScreen> createState() =>
      _AddAvailabilityScreenState();
}

class _AddAvailabilityScreenState
    extends State<AddAvailabilityScreen> {
  final Color primaryColor = const Color(0xFF4F6F88);
  final Color backgroundColor = const Color(0xFFE3EBFA);

  List<dynamic> subjects = [];
  int? selectedSubjectCode;

  DateTime? selectedDate;
  TimeOfDay? startTime;
  TimeOfDay? endTime;

  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    try {
      final result =
          await ApiService.getTutorSubjects(widget.tutorID);

      if (!mounted) return;

      setState(() {
        subjects = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load subjects: $e')),
      );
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

  Future<void> _pickDate() async {
    final today = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? today,
      firstDate: DateTime(today.year, today.month, today.day),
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

  int _minutes(TimeOfDay time) {
    return time.hour * 60 + time.minute;
  }

  void _resetForm() {
    setState(() {
      selectedSubjectCode = null;
      selectedDate = null;
      startTime = null;
      endTime = null;
    });
  }

  Future<void> _register() async {
    if (selectedSubjectCode == null ||
        selectedDate == null ||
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
      await ApiService.addTutorAvailability(
        widget.tutorID,
        _formatDateForApi(selectedDate!),
        _formatTimeForApi(startTime!),
        _formatTimeForApi(endTime!),
        selectedSubjectCode!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Availability registered successfully.'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() => isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to register: $e')),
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
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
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
                    'Add Availability',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 42),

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
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                _fieldLabel('Select Subject'),

                                DropdownButtonFormField<int>(
                                  value: selectedSubjectCode,
                                  isExpanded: true,
                                  decoration: _decoration(
                                    '-choose subject-',
                                  ),
                                  items: subjects.map((subject) {
                                    final code = int.parse(
                                      subject['subjectCode'].toString(),
                                    );

                                    return DropdownMenuItem<int>(
                                      value: code,
                                      child: Text(
                                        '${subject['subjectName']} '
                                        '($code)',
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      selectedSubjectCode = value;
                                    });
                                  },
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
                                    backgroundColor:
                                        Colors.grey.shade300,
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
                                      isSaving ? null : _register,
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
                                      : const Text('REGISTER'),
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
