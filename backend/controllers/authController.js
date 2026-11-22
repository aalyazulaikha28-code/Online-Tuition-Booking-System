const db = require('../config/db');
const bcrypt = require('bcrypt');

const register = async (req, res) => {
  try {
    const {
      fullName,
      email,
      phoneNumber,
      password,
      role,
      icNumber
    } = req.body;

    // 1. Check required fields
    if (!fullName || !email || !password || !role) {
      return res.status(400).json({
        message: 'Please fill in all required fields.'
      });
    }

    // 2. Validate role
    if (!['Student', 'Tutor'].includes(role)) {
      return res.status(400).json({
        message: 'Invalid role.'
      });
    }

    // 3. Validate password length
    if (password.length < 8) {
      return res.status(400).json({
        message: 'Password must be at least 8 characters.'
      });
    }

    // 4. Tutor must provide IC number
    if (role === 'Tutor' && !icNumber) {
      return res.status(400).json({
        message: 'IC number is required for tutor registration.'
      });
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
      return res.status(409).json({
        message: 'Email is already registered.'
      });
    }

    // 6. Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // 7. Insert based on role
    if (role === 'Student') {
      await db.execute(
        `INSERT INTO student
        (studentName, password, email, phoneNo)
        VALUES (?, ?, ?, ?)`,
        [
          cleanName,
          hashedPassword,
          cleanEmail,
          phoneNumber || null
        ]
      );
    } else {
      await db.execute(
        `INSERT INTO tutor
        (icTutor, phoneNo, password, email, tutorName)
        VALUES (?, ?, ?, ?, ?)`,
        [
          icNumber.trim(),
          phoneNumber || null,
          hashedPassword,
          cleanEmail,
          cleanName
        ]
      );
    }

    // 8. Success response
    return res.status(201).json({
      message: `${role} registered successfully!`
    });

  } catch (error) {
    console.error('Registration error:', error.message);

    // Duplicate tutor IC
    if (error.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({
        message: 'This IC number is already registered.'
      });
    }

    return res.status(500).json({
      message: 'Registration failed. Please try again.'
    });
  }
};

module.exports = { register };