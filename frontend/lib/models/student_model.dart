class Student {
  final int studentID;
  final String code;
  String studentName;
  String email;
  String phoneNo;
  String currentForm;
  String schoolName;
  final String registeredDate;
  int totalBookings;
  double totalPayments;
  List<String> enrolledSubjects;
  String status;
  String initials;
  final int avatarBgHex;
  final int avatarTextHex;

  Student({
    required this.studentID,
    required this.code,
    required this.studentName,
    required this.email,
    required this.phoneNo,
    required this.currentForm,
    required this.schoolName,
    required this.registeredDate,
    required this.totalBookings,
    required this.totalPayments,
    required this.enrolledSubjects,
    required this.status,
    required this.initials,
    required this.avatarBgHex,
    required this.avatarTextHex,
  });

  String get displayInitials {
    if (initials.trim().isNotEmpty) return initials.trim();
    final parts = studentName.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}