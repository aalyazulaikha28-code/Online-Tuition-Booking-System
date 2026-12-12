const db = require('../config/db');
const bcrypt = require('bcrypt');

// SIGN UP
const register = async (req, res) => {
  try {
    const { fullName, email, phoneNumber, password, role, icNumber } = req.body;

    // 1. Check required fields
    if (!fullName || !email || !password || !role) {
      return res.status(400).json({ message: 'Please fill in all required fields.' });
    }

    // 2. Validate role
    if (!['Student', 'Tutor'].includes(role)) {
      return res.status(400).json({ message: 'Invalid role.' });
    }

    // 3. Validate password length
    if (password.length < 8) {
      return res.status(400).json({ message: 'Password must be at least 8 characters.' });
    }

    // 4. Tutor must provide IC number
    if (role === 'Tutor' && !icNumber) {
      return res.status(400).json({ message: 'IC number is required for tutor registration.' });
    }

    const cleanEmail = email.trim().toLowerCase();
    const cleanName = fullName.trim();

    // 5. Check if email already exists
    const [existingEmail] = await db.execute(
      `SELECT email FROM student WHERE email = ?
       UNION
       SELECT email FROM tutor WHERE email = ?
       LIMIT 1`,
      [cleanEmail, cleanEmail]
    );

    if (existingEmail.length > 0) {
      return res.status(409).json({ message: 'Email is already registered.' });
    }

    // 6. Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // 7. Insert based on role
    if (role === 'Student') {
      await db.execute(
        `INSERT INTO student (studentName, password, email, phoneNo)
         VALUES (?, ?, ?, ?)`,
        [cleanName, hashedPassword, cleanEmail, phoneNumber || null]
      );
    } else {
      await db.execute(
        `INSERT INTO tutor (icTutor, phoneNo, password, email, tutorName)
         VALUES (?, ?, ?, ?, ?)`,
        [icNumber.trim(), phoneNumber || null, hashedPassword, cleanEmail, cleanName]
      );
    }

    return res.status(201).json({
      message: `${role} registered successfully!`
    });

  } catch (error) {
    console.error('Registration error:', error.message);

    if (error.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({ message: 'This IC number is already registered.' });
    }

    return res.status(500).json({ message: 'Registration failed. Please try again.' });
  }
};

// LOGIN

const login = async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        message: 'Email and password are required.'
      });
    }

    const cleanEmail = email.trim().toLowerCase();

    // Find account in Student, Tutor or Admin table
    const [users] = await db.execute(
      `SELECT
        studentID AS userID,
        studentName AS fullName,
        email,
        password,
        phoneNo,
        formLevel,
        schoolName,
        NULL AS icNumber,
        NULL AS education,
        NULL AS experience,
        NULL AS university,
        NULL AS major,
        'Student' AS role
       FROM student
       WHERE email = ?

       UNION ALL

       SELECT
        tutorID AS userID,
        tutorName AS fullName,
        email,
        password,
        phoneNo,
        NULL AS formLevel,
        NULL AS schoolName,
        icTutor AS icNumber,
        education,
        experience,
        university,
        major,
        'Tutor' AS role
       FROM tutor
       WHERE email = ?

       UNION ALL

       SELECT
        adminID AS userID,
        adminName AS fullName,
        email,
        password,
        phoneNo,
        NULL AS formLevel,
        NULL AS schoolName,
        NULL AS icNumber,
        NULL AS education,
        NULL AS experience,
        NULL AS university,
        NULL AS major,
        'Admin' AS role
       FROM admin
       WHERE email = ?

       LIMIT 1`,
      [cleanEmail, cleanEmail, cleanEmail]
    );

    if (users.length === 0) {
      return res.status(401).json({
        message: 'Invalid email or password.'
      });
    }

    const user = users[0];

    // Compare password
    const isPasswordValid = await bcrypt.compare(
      password,
      user.password
    );

    if (!isPasswordValid) {
      return res.status(401).json({
        message: 'Invalid email or password.'
      });
    }

    // Check verification status
    const verificationCompleted =
      user.role === 'Student'
        ? Boolean(user.formLevel && user.schoolName)
        : user.role === 'Tutor'
          ? Boolean(
              user.education &&
              user.university &&
              user.major &&
              user.experience !== null &&
              user.experience !== ''
            )
          : true;

    return res.status(200).json({
      message: 'Logged in successfully!',
      user: {
        userID: user.userID,
        fullName: user.fullName,
        name: user.fullName,
        email: user.email,
        phoneNumber: user.phoneNo,
        role: user.role,
        icNumber: user.icNumber,
        formLevel: user.formLevel,
        schoolName: user.schoolName,
        education: user.education,
        experience: user.experience,
        university: user.university,
        major: user.major,
        verificationCompleted: verificationCompleted
      }
    });

  } catch (error) {
    console.error('Login error:', error.message);

    return res.status(500).json({
      message: 'Login failed. Please try again.'
    });
  }
};


// STUDENT VERIFICATION
const verifyStudent = async (req, res) => {
  try {
    const { studentID, formLevel, schoolName } = req.body;

    // 1. Check required fields
    if (!studentID || !formLevel || !schoolName || !schoolName.trim()) {
      return res.status(400).json({ message: 'Please complete all verification fields.' });
    }

    // 2. Validate current form
    const validForms = ['Form 1', 'Form 2', 'Form 3', 'Form 4', 'Form 5'];

    if (!validForms.includes(formLevel)) {
      return res.status(400).json({ message: 'Invalid current form.' });
    }

    // 3. Check whether student exists
    const [students] = await db.execute(
      `SELECT studentID, formLevel, schoolName
       FROM student
       WHERE studentID = ?`,
      [studentID]
    );

    if (students.length === 0) {
      return res.status(404).json({ message: 'Student account not found.' });
    }

    const student = students[0];

    // 4. Prevent repeated verification
    if (student.formLevel && student.schoolName) {
      return res.status(409).json({ message: 'Student verification has already been completed.' });
    }

    // 5. Save verification details
    const [result] = await db.execute(
      `UPDATE student
       SET formLevel = ?, schoolName = ?
       WHERE studentID = ?
       AND (
         formLevel IS NULL OR formLevel = ''
         OR schoolName IS NULL OR schoolName = ''
       )`,
      [formLevel, schoolName.trim(), studentID]
    );

    if (result.affectedRows === 0) {
      return res.status(409).json({ message: 'Student verification has already been completed.' });
    }

    return res.status(200).json({
      message: 'Student verification completed successfully!',
      verificationCompleted: true
    });

  } catch (error) {
    console.error('Student verification error:', error.message);
    return res.status(500).json({ message: 'Verification failed. Please try again.' });
  }
};


// TUTOR VERIFICATION
const verifyTutor = async (req, res) => {
  try {
    const {
      tutorID,
      education,
      university,
      major,
      experience
    } = req.body;

    // 1. Check required fields
    if (
      !tutorID ||
      !education?.trim() ||
      !university?.trim() ||
      !major?.trim() ||
      experience === null ||
      experience === undefined ||
      String(experience).trim() === ''
    ) {
      return res.status(400).json({
        message: 'Please complete all tutor information.'
      });
    }

    // 2. Check tutor account
    const [tutors] = await db.execute(
      `SELECT tutorID, education, university, major, experience
       FROM tutor
       WHERE tutorID = ?`,
      [tutorID]
    );

    if (tutors.length === 0) {
      return res.status(404).json({
        message: 'Tutor account not found.'
      });
    }

    // 3. Save tutor information
    const [result] = await db.execute(
      `UPDATE tutor
       SET education = ?, university = ?, major = ?, experience = ?
       WHERE tutorID = ?`,
      [
        education.trim(),
        university.trim(),
        major.trim(),
        String(experience).trim(),
        tutorID
      ]
    );

    return res.status(200).json({
      message: 'Tutor registration completed successfully!',
      verificationCompleted: true
    });

  } catch (error) {
    console.error('Tutor verification error:', error.message);

    return res.status(500).json({
      message: 'Tutor registration failed. Please try again.'
    });
  }
};


// VERIFY CURRENT PASSWORD
const verifyCurrentPassword = async (req, res) => {
  try {
    const { userID, userRole, currentPassword } = req.body;

    if (!userID || !userRole || !currentPassword) {
      return res.status(400).json({
        message: 'Please provide all required fields.'
      });
    }

    const roleConfig = {
      student: { table: 'student', idColumn: 'studentID' },
      tutor: { table: 'tutor', idColumn: 'tutorID' },
      admin: { table: 'admin', idColumn: 'adminID' }
    };

    const config = roleConfig[userRole.toLowerCase()];

    if (!config) {
      return res.status(400).json({
        message: 'Invalid user role.'
      });
    }

    const [users] = await db.execute(
      `SELECT password FROM ${config.table}
       WHERE ${config.idColumn} = ?`,
      [userID]
    );

    if (users.length === 0) {
      return res.status(404).json({
        message: 'User account not found.'
      });
    }

    const isValid = await bcrypt.compare(
      currentPassword,
      users[0].password
    );

    if (!isValid) {
      return res.status(401).json({
        message: 'Incorrect current password.'
      });
    }

    return res.status(200).json({
      message: 'Current password verified successfully.'
    });

  } catch (error) {
    console.error('Verify password error:', error);

    return res.status(500).json({
      message: 'Failed to verify current password.'
    });
  }
};


// CHANGE PASSWORD
const changePassword = async (req, res) => {
  try {
    const {
      userID,
      userRole,
      currentPassword,
      newPassword
    } = req.body;

    if (!userID || !userRole || !currentPassword || !newPassword) {
      return res.status(400).json({
        message: 'Please provide all required fields.'
      });
    }

    if (newPassword.length < 8) {
      return res.status(400).json({
        message: 'New password must be at least 8 characters.'
      });
    }

    const roleConfig = {
      student: { table: 'student', idColumn: 'studentID' },
      tutor: { table: 'tutor', idColumn: 'tutorID' },
      admin: { table: 'admin', idColumn: 'adminID' }
    };

    const config = roleConfig[userRole.toLowerCase()];

    if (!config) {
      return res.status(400).json({
        message: 'Invalid user role.'
      });
    }

    const [users] = await db.execute(
      `SELECT password FROM ${config.table}
       WHERE ${config.idColumn} = ?`,
      [userID]
    );

    if (users.length === 0) {
      return res.status(404).json({
        message: 'User account not found.'
      });
    }

    const isValid = await bcrypt.compare(
      currentPassword,
      users[0].password
    );

    if (!isValid) {
      return res.status(401).json({
        message: 'Incorrect current password.'
      });
    }

    if (await bcrypt.compare(newPassword, users[0].password)) {
      return res.status(400).json({
        message: 'New password must be different from current password.'
      });
    }

    const hashedPassword = await bcrypt.hash(newPassword, 10);

    await db.execute(
      `UPDATE ${config.table}
       SET password = ?
       WHERE ${config.idColumn} = ?`,
      [hashedPassword, userID]
    );

    return res.status(200).json({
      message: 'Password changed successfully.'
    });

  } catch (error) {
    console.error('Change password error:', error);

    return res.status(500).json({
      message: 'Failed to change password.'
    });
  }
};


module.exports = { register, login, verifyStudent, verifyTutor, verifyCurrentPassword, changePassword };