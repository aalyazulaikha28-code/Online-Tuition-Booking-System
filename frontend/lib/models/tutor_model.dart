class Tutor {
  final int tutorID;
  final String code;
  String tutorName;
  String email;
  String phoneNo;
  String qualification;
  String registeredDate;
  int studentsTaught;
  double hourlyRate;
  double rating;
  List<String> teachingSubjects;
  Map<String, String> weeklyAvailability;
  String status;
  String initials;
  int avatarBgHex;
  int avatarTextHex;

  Tutor({
    required this.tutorID,
    required this.code,
    required this.tutorName,
    required this.email,
    required this.phoneNo,
    required this.qualification,
    required this.registeredDate,
    required this.studentsTaught,
    required this.hourlyRate,
    required this.rating,
    required this.teachingSubjects,
    required this.weeklyAvailability,
    required this.status,
    required this.initials,
    required this.avatarBgHex,
    required this.avatarTextHex,
  });

  String get displayInitials {
    if (initials.trim().isNotEmpty) return initials.trim().toUpperCase();
    final parts = tutorName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'T';
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get formattedHourlyRate {
    if (hourlyRate == hourlyRate.roundToDouble()) {
      return 'RM ${hourlyRate.toInt()} / hr';
    }
    return 'RM ${hourlyRate.toStringAsFixed(2)} / hr';
  }
}