const db = require('../config/db');
const bcrypt = require('bcrypt');

const getAdminDashboard = async (req, res) => {
  try {
    // 1. Total Students
    const [studentResult] = await db.query(
      'SELECT COUNT(*) AS totalStudents FROM student'
    );

    // 2. Total Tutors
    const [tutorResult] = await db.query(
      'SELECT COUNT(*) AS totalTutors FROM tutor'
    );

    // 3. Total Subjects
    const [subjectResult] = await db.query(
      'SELECT COUNT(*) AS totalSubjects FROM subject'
    );

    // 4. Total Revenue (Paid payments only)
    const [revenueResult] = await db.query(`
      SELECT COALESCE(SUM(amount), 0) AS totalRevenue
      FROM payment
      WHERE LOWER(paymentStatus) = 'paid'
    `);

    res.status(200).json({
      totalStudents: studentResult[0].totalStudents,
      totalTutors: tutorResult[0].totalTutors,
      totalSubjects: subjectResult[0].totalSubjects,
      totalRevenue: revenueResult[0].totalRevenue,
      verificationRequests: []
    });

  } catch (error) {
    console.error('Admin dashboard error:', error);

    res.status(500).json({
      message: 'Failed to load admin dashboard.'
    });
  }
};

// GET ALL SUBJECTS
const getAllSubjects = async (req, res) => {
  try {
    const [subjects] = await db.query(
      'SELECT subjectCode, subjectName, category FROM subject ORDER BY subjectName ASC'
    );

    res.status(200).json(subjects);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Failed to retrieve subjects.' });
  }
};

// ADD SUBJECT
const addSubject = async (req, res) => {
  try {
    const { subjectCode, subjectName, category } = req.body;

    if (!subjectCode || !subjectName || !category) {
      return res.status(400).json({
        message: 'All fields are required.'
      });
    }

    await db.query(
      'INSERT INTO subject (subjectCode, subjectName, category) VALUES (?, ?, ?)',
      [subjectCode.trim(), subjectName.trim(), category]
    );

    res.status(201).json({
      message: 'Subject successfully added.'
    });
  } catch (error) {
    console.error(error);

    if (error.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({
        message: 'Subject code already exists.'
      });
    }

    res.status(500).json({ message: 'Failed to add subject.' });
  }
};

// UPDATE SUBJECT
const updateSubject = async (req, res) => {
  try {
    const { subjectCode } = req.params;
    const { subjectName, category } = req.body;

    if (!subjectName || !category) {
      return res.status(400).json({
        message: 'All fields are required.'
      });
    }

    const [result] = await db.query(
      'UPDATE subject SET subjectName = ?, category = ? WHERE subjectCode = ?',
      [subjectName.trim(), category, subjectCode]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        message: 'Subject not found.'
      });
    }

    res.status(200).json({
      message: 'Subject successfully updated.'
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Failed to update subject.' });
  }
};

// DELETE SUBJECT
const deleteSubject = async (req, res) => {
  try {
    const { subjectCode } = req.params;

    const [result] = await db.query(
      'DELETE FROM subject WHERE subjectCode = ?',
      [subjectCode]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        message: 'Subject not found.'
      });
    }

    res.status(200).json({
      message: 'Subject successfully deleted.'
    });
  } catch (error) {
    console.error(error);

    if (error.code === 'ER_ROW_IS_REFERENCED_2') {
      return res.status(409).json({
        message: 'This subject is currently being used and cannot be deleted.'
      });
    }

    res.status(500).json({ message: 'Failed to delete subject.' });
  }
};

// GET ALL STUDENTS
const getAllStudents = async (req, res) => {
  try {
    const [students] = await db.query(`
      SELECT 
        studentID,
        studentName,
        email,
        phoneNo,
        formLevel,
        schoolName
      FROM student
      ORDER BY studentID DESC
    `);

    res.status(200).json(students);
  } catch (error) {
    console.error('Get students error:', error);

    res.status(500).json({
      message: 'Failed to retrieve students.'
    });
  }
};

// DELETE STUDENT
const deleteStudent = async (req, res) => {
  try {
    const { studentID } = req.params;

    const [result] = await db.query(
      'DELETE FROM student WHERE studentID = ?',
      [studentID]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        message: 'Student not found.'
      });
    }

    res.status(200).json({
      message: 'Student successfully deleted.'
    });
  } catch (error) {
    console.error('Delete student error:', error);

    if (error.code === 'ER_ROW_IS_REFERENCED_2') {
      return res.status(409).json({
        message: 'This student has existing records and cannot be deleted.'
      });
    }

    res.status(500).json({
      message: 'Failed to delete student.'
    });
  }
};

// ADD STUDENT
const addStudent = async (req, res) => {
  try {
    const {
      studentName,
      email,
      phoneNo,
      password,
      formLevel,
      schoolName
    } = req.body;

    // Validate required fields
    if (!studentName || !email || !password) {
      return res.status(400).json({
        message: 'Name, email and password are required.'
      });
    }

    if (password.length < 8) {
      return res.status(400).json({
        message: 'Password must be at least 8 characters.'
      });
    }

    const cleanName = studentName.trim();
    const cleanEmail = email.trim().toLowerCase();

    // Check email in student and tutor tables
    const [existingEmail] = await db.execute(
      `SELECT email FROM student WHERE email = ?
       UNION
       SELECT email FROM tutor WHERE email = ?
       LIMIT 1`,
      [cleanEmail, cleanEmail]
    );

    if (existingEmail.length > 0) {
      return res.status(409).json({
        message: 'Email is already registered.'
      });
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Insert student
    const [result] = await db.execute(
      `INSERT INTO student
       (studentName, password, email, phoneNo, formLevel, schoolName)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [
        cleanName,
        hashedPassword,
        cleanEmail,
        phoneNo || null,
        formLevel || null,
        schoolName || null
      ]
    );

    res.status(201).json({
      message: 'Student successfully added.',
      studentID: result.insertId
    });

  } catch (error) {
    console.error('Add student error:', error);

    res.status(500).json({
      message: 'Failed to add student.'
    });
  }
};

// GET ALL TUTORS
const getAllTutors = async (req, res) => {
  try {
    const [tutors] = await db.query(`
      SELECT tutorID, tutorName, email, phoneNo, icTutor,
             education, experience, university, major
      FROM tutor
      ORDER BY tutorID DESC
    `);
    res.status(200).json(tutors);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Failed to retrieve tutors.' });
  }
};

// ADD TUTOR
const addTutor = async (req, res) => {
  try {
    const { tutorName, email, phoneNo, icTutor, password, education, experience, university, major } = req.body;

    if (!tutorName || !email || !icTutor || !password) {
      return res.status(400).json({ message: 'Name, email, IC and password are required.' });
    }

    if (password.length < 8) {
      return res.status(400).json({ message: 'Password must be at least 8 characters.' });
    }

    const cleanEmail = email.trim().toLowerCase();
    const cleanIC = icTutor.trim();

    const [existing] = await db.execute(
      `SELECT email FROM student WHERE email = ?
       UNION SELECT email FROM tutor WHERE email = ?
       LIMIT 1`,
      [cleanEmail, cleanEmail]
    );

    if (existing.length) {
      return res.status(409).json({ message: 'Email is already registered.' });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    const [result] = await db.execute(
      `INSERT INTO tutor
       (tutorName, email, phoneNo, icTutor, password, education, experience, university, major)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [tutorName.trim(), cleanEmail, phoneNo || null, cleanIC, hashedPassword,
       education || null, experience || null, university || null, major || null]
    );

    res.status(201).json({ message: 'Tutor successfully added.', tutorID: result.insertId });
  } catch (error) {
    console.error(error);
    if (error.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({ message: 'Email or IC number already exists.' });
    }
    res.status(500).json({ message: 'Failed to add tutor.' });
  }
};

// DELETE TUTOR
const deleteTutor = async (req, res) => {
  try {
    const [result] = await db.query(
      'DELETE FROM tutor WHERE tutorID = ?',
      [req.params.tutorID]
    );

    if (!result.affectedRows) {
      return res.status(404).json({ message: 'Tutor not found.' });
    }

    res.status(200).json({ message: 'Tutor successfully deleted.' });
  } catch (error) {
    console.error(error);
    if (error.code === 'ER_ROW_IS_REFERENCED_2') {
      return res.status(409).json({ message: 'Tutor has existing records and cannot be deleted.' });
    }
    res.status(500).json({ message: 'Failed to delete tutor.' });
  }
};

// GET ALL PAYMENT RECORDS
const getAllPayments = async (req, res) => {
  try {
    const [payments] = await db.query(`
      SELECT
        p.paymentID,
        p.studentID,
        s.studentName,
        p.tutorID,
        p.bookingDate,
        p.subjectCode,
        p.paymentDate,
        p.paymentStatus,
        p.amount
      FROM payment p
      LEFT JOIN student s
        ON p.studentID = s.studentID
      ORDER BY p.paymentID DESC
    `);

    res.status(200).json(payments);
  } catch (error) {
    console.error('Get payments error:', error);
    res.status(500).json({
      message: 'Failed to retrieve payment records.'
    });
  }
};

// UPDATE PAYMENT STATUS
const updatePaymentStatus = async (req, res) => {
  try {
    const { paymentID } = req.params;
    const { paymentStatus } = req.body;

    const allowedStatuses = ['Paid', 'Pending', 'Rejected'];

    if (!allowedStatuses.includes(paymentStatus)) {
      return res.status(400).json({
        message: 'Invalid payment status.'
      });
    }

    const [result] = await db.query(
      'UPDATE payment SET paymentStatus = ? WHERE paymentID = ?',
      [paymentStatus, paymentID]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        message: 'Payment record not found.'
      });
    }

    res.status(200).json({
      message: 'Payment status updated successfully.'
    });
  } catch (error) {
    console.error('Update payment status error:', error);
    res.status(500).json({
      message: 'Failed to update payment status.'
    });
  }
};

// GET ADMIN PROFILE
const getAdminProfile = async (req, res) => {
  try {
    const { adminID } = req.params;

    const [admin] = await db.query(
      `SELECT adminID, adminName, phoneNo
       FROM admin
       WHERE adminID = ?`,
      [adminID]
    );

    if (admin.length === 0) {
      return res.status(404).json({
        message: 'Admin not found.'
      });
    }

    res.status(200).json({
      admin: admin[0]
    });

  } catch (error) {
    console.error('Get admin profile error:', error);

    res.status(500).json({
      message: 'Failed to retrieve admin profile.'
    });
  }
};

// UPDATE ADMIN PROFILE
const updateAdminProfile = async (req, res) => {
  try {
    const { adminID } = req.params;
    const { adminName, phoneNo } = req.body;

    if (!adminName || !phoneNo) {
      return res.status(400).json({
        message: 'Name and phone number are required.'
      });
    }

    const [result] = await db.query(
      `UPDATE admin
       SET adminName = ?, phoneNo = ?
       WHERE adminID = ?`,
      [adminName.trim(), phoneNo.trim(), adminID]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        message: 'Admin not found.'
      });
    }

    const [admin] = await db.query(
      `SELECT adminID, adminName, phoneNo
       FROM admin
       WHERE adminID = ?`,
      [adminID]
    );

    res.status(200).json({
      message: 'Admin profile updated successfully.',
      admin: admin[0]
    });

  } catch (error) {
    console.error('Update admin profile error:', error);

    res.status(500).json({
      message: 'Failed to update admin profile.'
    });
  }
};

module.exports = {
  getAdminDashboard,
  getAllSubjects,
  addSubject,
  getAllPayments,
  updatePaymentStatus,
  addTutor,
  deleteTutor,
  getAllTutors,
  addStudent,
  updateSubject,
  deleteSubject,
  getAllStudents,
  deleteStudent,
  getAdminProfile,
  updateAdminProfile
};
