
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class ApiService {
  // BASE URL
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000/api';
    } else if (Platform.isAndroid) {
      return 'http://10.0.2.2:3000/api';
    } else {
      return 'http://localhost:3000/api';
    }
  }

  // ==========================================
  // AUTH FUNCTIONS
  // ==========================================

  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    required String role,
    String? phoneNumber,
    String? icNumber,
  }) async {
    final url = Uri.parse('$baseUrl/auth/register');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'fullName': fullName,
        'email': email,
        'phoneNumber': phoneNumber,
        'password': password,
        'role': role,
        'icNumber': icNumber,
      }),
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return responseData;
    } else {
      throw Exception(responseData['message'] ?? 'Registration failed.');
    }
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/auth/login');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return responseData;
    } else {
      throw Exception(responseData['message'] ?? 'Login failed.');
    }
  }


  // VERIFY CURRENT PASSWORD
  static Future<void> verifyCurrentPassword({
    required int userID,
    required String userRole,
    required String currentPassword,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/verify-current-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userID': userID,
        'userRole': userRole,
        'currentPassword': currentPassword,
      }),
    );

    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        data['message'] ?? 'Incorrect current password.',
      );
    }
  }

  // CHANGE PASSWORD
  static Future<void> changePassword({
    required int userID,
    required String userRole,
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/auth/change-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userID': userID,
        'userRole': userRole,
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      }),
    );

    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        data['message'] ?? 'Failed to change password.',
      );
    }
  }

  // ==========================================
  // STUDENT FUNCTIONS
  // ==========================================

  static Future<Map<String, dynamic>> verifyStudent({
    required int studentID,
    required String formLevel,
    required String schoolName,
  }) async {
    final url = Uri.parse('$baseUrl/auth/verify-student');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'studentID': studentID,
        'formLevel': formLevel,
        'schoolName': schoolName,
      }),
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return responseData;
    } else {
      throw Exception(responseData['message'] ?? 'Verification failed.');
    }
  }

  static Future<Map<String, dynamic>> getStudentDashboard({
    required int studentID,
  }) async {
    final url = Uri.parse('$baseUrl/student/dashboard/$studentID');

    final response = await http.get(url);
    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(responseData);
    } else {
      throw Exception(responseData['message'] ?? 'Failed to load dashboard.');
    }
  }

  static Future<Map<String, dynamic>> updateStudentProfile({
    required int studentID,
    required String studentName,
    required String email,
    required String phoneNo,
    required String formLevel,
    required String schoolName,
  }) async {
    final url = Uri.parse('$baseUrl/student/profile/$studentID');

    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'studentName': studentName,
        'email': email,
        'phoneNo': phoneNo,
        'formLevel': formLevel,
        'schoolName': schoolName,
      }),
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(responseData);
    } else {
      throw Exception(responseData['message'] ?? 'Failed to update profile.');
    }
  }

  // GET SUBJECTS FOR STUDENT BOOKING
  static Future<Map<String, dynamic>> getStudentBookingSubjects({
    required int studentID,
  }) async {
    final url = Uri.parse(
      '$baseUrl/student/booking-subjects/$studentID',
    );

    final response = await http.get(url);
    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(responseData);
    } else {
      throw Exception(
        responseData['message'] ?? 'Failed to load booking subjects.',
      );
    }
  }


  // GET STUDENT BOOKING STATUS
  static Future<List<Map<String, dynamic>>> getStudentBookingStatus({
    required int studentID,
  }) async {
    final url = Uri.parse(
      '$baseUrl/student/booking-status/$studentID',
    );

    final response = await http.get(url);
    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(
        responseData['bookings'],
      );
    } else {
      throw Exception(
        responseData['message'] ?? 'Failed to load booking status.',
      );
    }
  }

  // CANCEL STUDENT BOOKING
static Future<void> cancelStudentBooking({
  required int studentID,
  required int tutorID,
  required String bookingDate,
  required int subjectCode,
}) async {
  final url = Uri.parse(
    '$baseUrl/student/booking-status/$studentID/cancel',
  );

  final response = await http.put(
    url,
    headers: {
      'Content-Type': 'application/json',
    },
    body: jsonEncode({
      'tutorID': tutorID,
      'bookingDate': bookingDate,
      'subjectCode': subjectCode,
    }),
  );

  final responseData = jsonDecode(response.body);

  if (response.statusCode != 200) {
    throw Exception(
      responseData['message'] ?? 'Failed to cancel booking.',
    );
  }
}

  // ==========================================
  // TUTOR FUNCTIONS
  // ==========================================

  // VERIFY TUTOR
  static Future<Map<String, dynamic>> verifyTutor({
    required int tutorID,
    required String education,
    required String university,
    required String major,
    required String experience,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/verify-tutor'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'tutorID': tutorID,
        'education': education,
        'university': university,
        'major': major,
        'experience': experience,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(data);
    } else {
      throw Exception(
        data['message'] ?? 'Tutor registration failed.',
      );
    }
  }

  // GET ALL SUBJECTS FOR TUTOR DROPDOWN
  static Future<List<dynamic>> getAllSubjects() async {
    final response = await http.get(
      Uri.parse('$baseUrl/tutor/all-subjects'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load all subjects.');
    }
  }

  // GET SUBJECTS BELONGING TO A TUTOR
  static Future<List<dynamic>> getTutorSubjects(int tutorID) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tutor/$tutorID/subjects'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load subjects.');
    }
  }

  // ADD SUBJECT FOR TUTOR
  static Future<void> addTutorSubject(
    int tutorID,
    String subjectCode,
    double rate,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tutor/$tutorID/subjects'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'subjectCode': subjectCode,
        'rate': rate,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to add subject.');
    }
  }


  // UPDATE TUTOR SUBJECT RATE
  static Future<void> updateTutorSubject(
    int tutorID,
    String subjectCode,
    double rate,
  ) async {
    final response = await http.put(
      Uri.parse(
        '$baseUrl/tutor/$tutorID/subjects/$subjectCode',
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'rate': rate,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        data['message'] ?? 'Failed to update subject rate.',
      );
    }
  }

  // DELETE TUTOR SUBJECT
  static Future<void> deleteTutorSubject(
    int tutorID,
    String subjectCode,
  ) async {
    final response = await http.delete(
      Uri.parse(
        '$baseUrl/tutor/$tutorID/subjects/$subjectCode',
      ),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        data['message'] ?? 'Failed to delete subject.',
      );
    }
  }


  // GET TUTORS BASED ON SELECTED SUBJECT
  static Future<List<Map<String, dynamic>>> getTutorsBySubject({
    required int subjectCode,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tutor/subject/$subjectCode/tutors'),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(data);
    } else {
      throw Exception(
        data['message'] ?? 'Failed to load tutors.',
      );
    }
  }

  // GET TUTOR PROFILE
  static Future<Map<String, dynamic>> getTutorProfile({
    required int tutorID,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tutor/profile/$tutorID'),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(data);
    } else {
      throw Exception('Failed to load tutor profile.');
    }
  }

  // GET TUTOR RATING (AVERAGE)
  static Future<Map<String, dynamic>> getTutorRating(
    int tutorID,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tutor/$tutorID/rating'),
    );

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(
        jsonDecode(response.body),
      );
    } else {
      throw Exception('Failed to load tutor rating.');
    }
  }

  // GET TUTOR RATINGS (DETAILS)
  static Future<List<dynamic>> getTutorRatings(
    int tutorID,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tutor/$tutorID/ratings'),
    );

    if (response.statusCode == 200) {
      return List<dynamic>.from(
        jsonDecode(response.body),
      );
    } else {
      throw Exception('Failed to load tutor ratings.');
    }
  }

  // GET TUTOR RATINGS BY SUBJECT (STUDENT BOOKING)
static Future<List<Map<String, dynamic>>> getTutorRatingsBySubject({
  required int tutorID,
  required int subjectCode,
}) async {
  final response = await http.get(
    Uri.parse(
      '$baseUrl/tutor/ratings/$tutorID/$subjectCode',
    ),
  );

  if (response.statusCode == 200) {
    return List<Map<String, dynamic>>.from(
      jsonDecode(response.body),
    );
  } else {
    throw Exception('Failed to load tutor ratings.');
  }
}

  // GET TUTOR BOOKINGS
  static Future<List<dynamic>> getTutorBookings(
    int tutorID,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tutor/bookings/$tutorID'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to load tutor bookings: ${response.body}',
      );
    }
  }

// UPDATE BOOKING STATUS
static Future<void> updateBookingStatus(
  int studentID,
  int tutorID,
  String bookingDate,
  int subjectCode,
  String newStatus,
) async {
  final response = await http.put(
    Uri.parse('$baseUrl/tutor/booking-status'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'studentID': studentID,
      'tutorID': tutorID,
      'bookingDate': bookingDate,
      'subjectCode': subjectCode,
      'newStatus': newStatus,
    }),
  );

  print('UPDATE STATUS CODE: ${response.statusCode}');
  print('UPDATE STATUS RESPONSE: ${response.body}');

  if (response.statusCode != 200) {
    throw Exception(
      'Failed to update booking status: ${response.body}',
    );
  }
}
 
// UPDATE TUTOR PROFILE
static Future<Map<String, dynamic>> updateTutorProfile({
  required int tutorID,
  required String tutorName,
  required String email,
  required String phoneNo,
  required String education,
  required String university,
  required String major,
  required String experience,
  String? profileImagePath,
  String? transcriptPath,
}) async {
  final request = http.MultipartRequest(
    'PUT',
    Uri.parse('$baseUrl/tutor/profile/$tutorID'),
  );

  request.fields.addAll({
    'tutorName': tutorName,
    'email': email,
    'phoneNo': phoneNo,
    'education': education,
    'university': university,
    'major': major,
    'experience': experience,
  });

  if (profileImagePath != null) {
    request.files.add(
      await http.MultipartFile.fromPath(
        'profileImage',
        profileImagePath,
      ),
    );
  }

  if (transcriptPath != null) {
    request.files.add(
      await http.MultipartFile.fromPath(
        'transcript',
        transcriptPath,
      ),
    );
  }

  final streamedResponse = await request.send();
  final response = await http.Response.fromStream(streamedResponse);

  final data = jsonDecode(response.body);

  if (response.statusCode == 200) {
    return Map<String, dynamic>.from(data);
  } else {
    throw Exception(
      data['message'] ?? 'Failed to update tutor profile.',
    );
  }
}

  // GET TUTOR AVAILABILITY
  static Future<List<dynamic>> getTutorAvailability(
    int tutorID,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tutor/availability/$tutorID'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to load tutor availability: ${response.body}',
      );
    }
  }


  // ADD TUTOR AVAILABILITY
  static Future<void> addTutorAvailability(
    int tutorID,
    String availableDate,
    String startTime,
    String endTime,
    int subjectCode,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tutor/availability/$tutorID'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'availableDate': availableDate,
        'startTime': startTime,
        'endTime': endTime,
        'subjectCode': subjectCode,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception(
        'Failed to add availability: ${response.body}',
      );
    }
  }

  // UPDATE TUTOR AVAILABILITY
  static Future<void> updateTutorAvailability(
    int availabilityID,
    String availableDate,
    String startTime,
    String endTime,
    int subjectCode,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/tutor/availability/$availabilityID'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'availableDate': availableDate,
        'startTime': startTime,
        'endTime': endTime,
        'subjectCode': subjectCode,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to update availability: ${response.body}',
      );
    }
  }

  // DELETE TUTOR AVAILABILITY
  static Future<void> deleteTutorAvailability(
    int availabilityID,
  ) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/tutor/availability/$availabilityID'),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to delete availability: ${response.body}',
      );
    }
  }

  // ==========================================
  // ADMIN FUNCTIONS
  // ==========================================

  // ADMIN DASHBOARD
  static Future<Map<String, dynamic>> getAdminDashboard() async {
    final url = Uri.parse('$baseUrl/admin/dashboard');

    final response = await http.get(url);
    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(responseData);
    } else {
      throw Exception(
        responseData['message'] ?? 'Failed to load admin dashboard.',
      );
    }
  }

  // GET ALL SUBJECTS FOR ADMIN
  static Future<List<Map<String, dynamic>>> getAdminSubjects() async {
    final url = Uri.parse('$baseUrl/admin/subjects');

    final response = await http.get(url);
    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(responseData);
    } else {
      throw Exception(
        responseData['message'] ?? 'Failed to load subjects.',
      );
    }
  }

  // ADD SUBJECT
  static Future<void> addSubject({
    required String subjectCode,
    required String subjectName,
    required String category,
  }) async {
    final url = Uri.parse('$baseUrl/admin/subjects');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'subjectCode': subjectCode,
        'subjectName': subjectName,
        'category': category,
      }),
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode != 201) {
      throw Exception(
        responseData['message'] ?? 'Failed to add subject.',
      );
    }
  }

  // UPDATE SUBJECT
  static Future<void> updateSubject({
    required String subjectCode,
    required String subjectName,
    required String category,
  }) async {
    final url = Uri.parse(
      '$baseUrl/admin/subjects/${Uri.encodeComponent(subjectCode)}',
    );

    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'subjectName': subjectName,
        'category': category,
      }),
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        responseData['message'] ?? 'Failed to update subject.',
      );
    }
  }

  // DELETE SUBJECT
  static Future<void> deleteSubject(String subjectCode) async {
    final url = Uri.parse(
      '$baseUrl/admin/subjects/${Uri.encodeComponent(subjectCode)}',
    );

    final response = await http.delete(url);
    final responseData = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        responseData['message'] ?? 'Failed to delete subject.',
      );
    }
  }


  // ==========================================
  // ADMIN STUDENT FUNCTIONS
  // ==========================================

  // GET ALL STUDENTS FROM DATABASE
  static Future<List<Map<String, dynamic>>> getAdminStudents() async {
    final url = Uri.parse('$baseUrl/admin/students');

    final response = await http.get(url);
    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(responseData);
    } else {
      throw Exception(
        responseData['message'] ?? 'Failed to load students.',
      );
    }
  }

  // ADD STUDENT
  static Future<void> addAdminStudent({
    required String studentName,
    required String email,
    required String password,
    String? phoneNo,
    String? formLevel,
    String? schoolName,
  }) async {
    final url = Uri.parse('$baseUrl/admin/students');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'studentName': studentName,
        'email': email,
        'password': password,
        'phoneNo': phoneNo,
        'formLevel': formLevel,
        'schoolName': schoolName,
      }),
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode != 201) {
      throw Exception(
        responseData['message'] ?? 'Failed to add student.',
      );
    }
  }

  // DELETE STUDENT
  static Future<void> deleteAdminStudent(int studentID) async {
    final url = Uri.parse('$baseUrl/admin/students/$studentID');

    final response = await http.delete(url);
    final responseData = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        responseData['message'] ?? 'Failed to delete student.',
      );
    }
  }

  // ==========================================
// ADMIN TUTOR FUNCTIONS
// ==========================================

// GET ALL TUTORS
static Future<List<Map<String, dynamic>>> getAdminTutors() async {
  final response = await http.get(Uri.parse('$baseUrl/admin/tutors'));
  final data = jsonDecode(response.body);
  if (response.statusCode == 200) return List<Map<String, dynamic>>.from(data);
  throw Exception(data['message'] ?? 'Failed to load tutors.');
}

// ADD TUTOR
static Future<void> addAdminTutor({
  required String tutorName, required String email,
  required String icTutor, required String password,
  String? phoneNo, String? education, String? experience,
  String? university, String? major,
}) async {
  final response = await http.post(
    Uri.parse('$baseUrl/admin/tutors'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'tutorName': tutorName, 'email': email, 'icTutor': icTutor,
      'password': password, 'phoneNo': phoneNo, 'education': education,
      'experience': experience, 'university': university, 'major': major,
    }),
  );
  final data = jsonDecode(response.body);
  if (response.statusCode != 201) throw Exception(data['message'] ?? 'Failed to add tutor.');
}

// DELETE TUTOR
static Future<void> deleteAdminTutor(int tutorID) async {
  final response = await http.delete(Uri.parse('$baseUrl/admin/tutors/$tutorID'));
  final data = jsonDecode(response.body);
  if (response.statusCode != 200) throw Exception(data['message'] ?? 'Failed to delete tutor.');
}


  // ==========================================
  // ADMIN PAYMENT FUNCTIONS
  // ==========================================

  // GET ALL PAYMENT RECORDS
  static Future<List<Map<String, dynamic>>> getAdminPayments() async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/payments'),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(data);
    }

    throw Exception(
      data['message'] ?? 'Failed to load payment records.',
    );
  }

  // UPDATE PAYMENT STATUS
  static Future<void> updateAdminPaymentStatus({
    required int paymentID,
    required String paymentStatus,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/admin/payments/$paymentID/status'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'paymentStatus': paymentStatus,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        data['message'] ?? 'Failed to update payment status.',
      );
    }
  }

// GET ADMIN PROFILE
  static Future<Map<String, dynamic>> getAdminProfile({
    required int adminID,
  }) async {
    final url = Uri.parse('$baseUrl/admin/profile/$adminID');
    final response = await http.get(url);
    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(responseData);
    } else {
      throw Exception(
        responseData['message'] ?? 'Failed to load admin profile.',
      );
    }
  }

  // UPDATE ADMIN PROFILE
  static Future<Map<String, dynamic>> updateAdminProfile({
    required int adminID,
    required String adminName,
    required String phoneNo,
  }) async {
    final url = Uri.parse('$baseUrl/admin/profile/$adminID');
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'adminName': adminName,
        'phoneNo': phoneNo,
      }),
    );

    final responseData = response.body.isNotEmpty
        ? jsonDecode(response.body)
        : <String, dynamic>{};

    if (response.statusCode == 200 || response.statusCode == 201) {
      return responseData is Map<String, dynamic>
          ? responseData
          : {'data': responseData};
    } else {
      final msg = responseData is Map && responseData['message'] != null
          ? responseData['message'].toString()
          : 'Failed to update admin profile (HTTP ${response.statusCode}).';
      throw Exception(msg);
    }
  }

  // CHANGE ADMIN PASSWORD
  static Future<Map<String, dynamic>> changeAdminPassword({
    required int adminID,
    required String currentPassword,
    required String newPassword,
  }) async {
    final url = Uri.parse('$baseUrl/admin/profile/$adminID/password');
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      }),
    );
    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(responseData);
    } else {
      throw Exception(
        responseData['message'] ?? 'Failed to change password.',
      );
    }
  }


  // GET AVAILABLE SLOTS
  static Future<List<Map<String, dynamic>>> getAvailableSlots({
    required int tutorID,
    required int subjectCode,
  }) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/booking/availability/$tutorID/$subjectCode',
      ),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load available slots.');
    }
  }

  // CREATE BOOKING
  static Future<Map<String, dynamic>> createBooking({
    required int studentID,
    required int tutorID,
    required int subjectCode,
    required int availabilityID,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/booking'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'studentID': studentID,
        'tutorID': tutorID,
        'subjectCode': subjectCode,
        'availabilityID': availabilityID,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return data;
    } else {
      throw Exception(
        data['message'] ?? 'Failed to create booking.',
      );
    }
  }

  // GET STUDENT PAYMENT RECORDS
static Future<List<Map<String, dynamic>>> getStudentPayments({
  required int studentID,
}) async {
  final url = Uri.parse(
    '$baseUrl/student/payments/$studentID',
  );

  final response = await http.get(url);
  final responseData = jsonDecode(response.body);

  if (response.statusCode == 200) {
    return List<Map<String, dynamic>>.from(
      responseData['payments'],
    );
  } else {
    throw Exception(
      responseData['message'] ?? 'Failed to load payment records.',
    );
  }
}

}
