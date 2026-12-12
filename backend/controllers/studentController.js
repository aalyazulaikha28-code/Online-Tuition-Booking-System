
const db = require('../config/db');

// GET STUDENT DASHBOARD
const getStudentDashboard = async (req, res) => {
  try {
    const { studentID } = req.params;

    if (!studentID || !Number.isInteger(Number(studentID))) {
      return res.status(400).json({
        message: 'Invalid student ID'
      });
    }

    // 1. Retrieve student profile
    const [studentRows] = await db.query(
      `SELECT studentID, studentName, email, phoneNo,
              schoolName, formLevel
       FROM student
       WHERE studentID = ?`,
      [studentID]
    );

    if (studentRows.length === 0) {
      return res.status(404).json({
        message: 'Student not found'
      });
    }

    // 2. Retrieve latest payment
    const [paymentRows] = await db.query(
    `SELECT
        p.paymentID,
        p.studentID,
        p.tutorID,
        p.bookingDate,
        p.subjectCode,
        p.paymentDate,
        p.paymentStatus,
        p.amount,
        s.subjectName,
        t.tutorName
    FROM payment p
    LEFT JOIN subject s
        ON p.subjectCode = s.subjectCode
    LEFT JOIN tutor t
        ON p.tutorID = t.tutorID
    WHERE p.studentID = ?
    ORDER BY p.paymentID DESC
    LIMIT 1`,
    [studentID]
    );


    // 3. Retrieve upcoming bookings
    const [bookingRows] = await db.query(
    `SELECT
        b.studentID,
        b.tutorID,
        b.bookingDate,
        b.subjectCode,
        b.availabilityID,
        b.status AS bookingStatus,
        s.subjectName,
        t.tutorName,
        a.startTime,
        a.endTime
    FROM booking b
    LEFT JOIN subject s
        ON b.subjectCode = s.subjectCode
    LEFT JOIN tutor t
        ON b.tutorID = t.tutorID
    LEFT JOIN availability a
        ON b.availabilityID = a.availabilityID
    WHERE b.studentID = ?
        AND b.bookingDate >= CURDATE()
    ORDER BY b.bookingDate ASC
    LIMIT 10`,
    [studentID]
    );


    return res.status(200).json({
      message: 'Dashboard data retrieved successfully',
      student: studentRows[0],
      latestPayment: paymentRows.length > 0
        ? paymentRows[0]
        : null,
      upcomingSessions: bookingRows
    });

  } catch (error) {
    console.error('Student dashboard error:', error);

    return res.status(500).json({
      message: 'Failed to retrieve dashboard data'
    });
  }
};

// UPDATE STUDENT PROFILE
const updateStudentProfile = async (req, res) => {
  try {
    const { studentID } = req.params;
    const {
      studentName,
      email,
      phoneNo,
      formLevel,
      schoolName
    } = req.body;

    if (!studentID || !Number.isInteger(Number(studentID))) {
      return res.status(400).json({
        message: 'Invalid student ID'
      });
    }

    if (
      !studentName?.trim() ||
      !email?.trim() ||
      !phoneNo?.trim() ||
      !formLevel?.trim() ||
      !schoolName?.trim()
    ) {
      return res.status(400).json({
        message: 'Please fill in all profile fields'
      });
    }

    // Check whether student exists
    const [existingStudent] = await db.query(
      'SELECT studentID FROM student WHERE studentID = ?',
      [studentID]
    );

    if (existingStudent.length === 0) {
      return res.status(404).json({
        message: 'Student not found'
      });
    }

    // Update student information
    await db.query(
      `UPDATE student
       SET studentName = ?,
           email = ?,
           phoneNo = ?,
           formLevel = ?,
           schoolName = ?
       WHERE studentID = ?`,
      [
        studentName.trim(),
        email.trim(),
        phoneNo.trim(),
        formLevel.trim(),
        schoolName.trim(),
        studentID
      ]
    );

    // Retrieve updated student information
    const [updatedRows] = await db.query(
      `SELECT studentID, studentName, email, phoneNo,
              schoolName, formLevel
       FROM student
       WHERE studentID = ?`,
      [studentID]
    );

    return res.status(200).json({
      message: 'Profile updated successfully',
      student: updatedRows[0]
    });

  } catch (error) {
    console.error('Update student profile error:', error);

    if (error.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({
        message: 'This email is already registered'
      });
    }

    return res.status(500).json({
      message: 'Failed to update student profile'
    });
  }
};

// GET ALL SUBJECTS FOR STUDENT BOOKING
const getStudentBookingSubjects = async (req, res) => {
  try {
    const { studentID } = req.params;

    if (!studentID || !Number.isInteger(Number(studentID))) {
      return res.status(400).json({
        message: 'Invalid student ID'
      });
    }

    // 1. Check whether student exists
    const [studentRows] = await db.query(
      `SELECT studentID, formLevel
       FROM student
       WHERE studentID = ?`,
      [studentID]
    );

    if (studentRows.length === 0) {
      return res.status(404).json({
        message: 'Student not found'
      });
    }

    // 2. Retrieve ALL subjects from database
    const [subjectRows] = await db.query(
      `SELECT
          s.subjectCode,
          s.subjectName,
          s.category,
          COUNT(DISTINCT ts.tutorID) AS tutorCount
       FROM subject s
       LEFT JOIN teaching_subject ts
          ON s.subjectCode = ts.subjectCode
       LEFT JOIN tutor t
          ON ts.tutorID = t.tutorID
       GROUP BY
          s.subjectCode,
          s.subjectName,
          s.category
       ORDER BY
          s.category ASC,
          s.subjectName ASC`
    );

    return res.status(200).json({
      message: 'Booking subjects retrieved successfully',
      formLevel: studentRows[0].formLevel,
      subjects: subjectRows
    });

  } catch (error) {
    console.error('Get student booking subjects error:', error);

    return res.status(500).json({
      message: 'Failed to retrieve booking subjects'
    });
  }
};

// GET STUDENT BOOKING STATUS
const getStudentBookingStatus = async (req, res) => {
  try {
    const { studentID } = req.params;

    if (!studentID || !Number.isInteger(Number(studentID))) {
      return res.status(400).json({
        message: 'Invalid student ID'
      });
    }

    // Check whether student exists
    const [studentRows] = await db.query(
      'SELECT studentID FROM student WHERE studentID = ?',
      [studentID]
    );

    if (studentRows.length === 0) {
      return res.status(404).json({
        message: 'Student not found'
      });
    }

    // Retrieve student's booking records
    const [bookingRows] = await db.query(
      `SELECT
          b.studentID,
          b.tutorID,
          b.bookingDate,
          b.subjectCode,
          b.availabilityID,
          b.status AS bookingStatus,
          s.subjectName,
          t.tutorName,
          a.startTime,
          a.endTime,
          ts.teachingRate AS teachingRate
       FROM booking b
       LEFT JOIN subject s
          ON b.subjectCode = s.subjectCode
       LEFT JOIN tutor t
          ON b.tutorID = t.tutorID
       LEFT JOIN availability a
          ON b.availabilityID = a.availabilityID
       LEFT JOIN teaching_subject ts
          ON b.tutorID = ts.tutorID
          AND b.subjectCode = ts.subjectCode
       WHERE b.studentID = ?
       ORDER BY b.bookingDate DESC`,
      [studentID]
    );

    return res.status(200).json({
      message: 'Booking status retrieved successfully',
      bookings: bookingRows
    });

  } catch (error) {
    console.error('Get student booking status error:', error);

    return res.status(500).json({
      message: 'Failed to retrieve booking status'
    });
  }
};

// CANCEL STUDENT BOOKING
const cancelStudentBooking = async (req, res) => {
  try {
    const { studentID } = req.params;
    const { tutorID, bookingDate, subjectCode } = req.body;

    const [result] = await db.query(
      `UPDATE booking
       SET status = 'Cancelled'
       WHERE studentID = ?
       AND tutorID = ?
       AND bookingDate = ?
       AND subjectCode = ?
       AND status IN ('Pending', 'Confirmed')`,
      [studentID, tutorID, bookingDate, subjectCode]
    );

    if (result.affectedRows === 0) {
      return res.status(400).json({
        message: 'Booking cannot be cancelled.',
      });
    }

    return res.status(200).json({
      message: 'Booking cancelled successfully',
    });

  } catch (error) {
    console.error('Cancel booking error:', error);

    return res.status(500).json({
      message: 'Failed to cancel booking',
    });
  }
};

// GET STUDENT PAYMENT RECORDS
const getStudentPayments = async (req, res) => {
  try {
    const { studentID } = req.params;

    if (!studentID || !Number.isInteger(Number(studentID))) {
      return res.status(400).json({
        message: 'Invalid student ID'
      });
    }

    const [studentRows] = await db.query(
      'SELECT studentID FROM student WHERE studentID = ?',
      [studentID]
    );

    if (studentRows.length === 0) {
      return res.status(404).json({
        message: 'Student not found'
      });
    }

    const [paymentRows] = await db.query(
      `SELECT
          p.paymentID,
          p.studentID,
          p.tutorID,
          p.bookingDate,
          p.subjectCode,
          p.paymentDate,
          p.paymentStatus,
          p.amount,
          s.subjectName,
          t.tutorName
       FROM payment p
       LEFT JOIN subject s
          ON p.subjectCode = s.subjectCode
       LEFT JOIN tutor t
          ON p.tutorID = t.tutorID
       WHERE p.studentID = ?
       ORDER BY p.paymentID DESC`,
      [studentID]
    );

    return res.status(200).json({
      message: 'Student payments retrieved successfully',
      payments: paymentRows
    });

  } catch (error) {
    console.error('Get student payments error:', error);

    return res.status(500).json({
      message: 'Failed to retrieve student payments'
    });
  }
};

module.exports = {
  getStudentDashboard,
  updateStudentProfile,
  getStudentBookingSubjects,
  getStudentBookingStatus,
  cancelStudentBooking,
  getStudentPayments
};