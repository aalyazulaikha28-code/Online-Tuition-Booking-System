const db = require('../config/db');

// Process 10.1: View Payment Record (Student)
// Mengambil rekod pembayaran berdasarkan studentID (dan optional paymentStatus)
async function getStudentPayments(studentID, paymentStatus = null) {
  let sql = `
    SELECT 
      p.paymentID,
      p.studentID,
      p.tutorID,
      t.tutorName,
      p.bookingDate,
      p.subjectCode,
      s.subjectName,
      p.paymentDate,
      p.paymentStatus,
      p.amount,
      p.adminID,
      b.status AS bookingStatus
    FROM payment p
    LEFT JOIN booking b
      ON p.studentID = b.studentID
     AND p.tutorID = b.tutorID
     AND p.bookingDate = b.bookingDate
     AND p.subjectCode = b.subjectCode
    LEFT JOIN tutor t ON p.tutorID = t.tutorID
    LEFT JOIN subject s ON p.subjectCode = s.subjectCode
    WHERE p.studentID = ?
  `;

  const params = [studentID];

  if (paymentStatus && paymentStatus !== 'All') {
    sql += ' AND p.paymentStatus = ?';
    params.push(paymentStatus);
  }

  sql += ' ORDER BY p.paymentID DESC';

  const [rows] = await db.query(sql, params);
  return rows;
}

// Mengambil butiran terperinci satu rekod pembayaran milik pelajar tertentu
async function getPaymentDetailById(paymentID, studentID) {
  const sql = `
    SELECT 
      p.paymentID,
      p.studentID,
      st.studentName,
      p.tutorID,
      t.tutorName,
      p.bookingDate,
      p.subjectCode,
      s.subjectName,
      p.paymentDate,
      p.paymentStatus,
      p.amount,
      p.adminID,
      b.status AS bookingStatus
    FROM payment p
    LEFT JOIN student st ON p.studentID = st.studentID
    LEFT JOIN booking b
      ON p.studentID = b.studentID
     AND p.tutorID = b.tutorID
     AND p.bookingDate = b.bookingDate
     AND p.subjectCode = b.subjectCode
    LEFT JOIN tutor t ON p.tutorID = t.tutorID
    LEFT JOIN subject s ON p.subjectCode = s.subjectCode
    WHERE p.paymentID = ?
      AND p.studentID = ?
  `;

  const [rows] = await db.query(sql, [paymentID, studentID]);
  return rows[0] || null;
}

// Process 10.2: Make Payment (Student)
// Memproses pembayaran baharu bagi tempahan (booking) pelajar
async function makePayment(paymentData) {
  const {
    studentID,
    tutorID,
    bookingDate,
    subjectCode,
    amount,
    paymentStatus = 'Paid',
    adminID = null,
  } = paymentData;

  if (!studentID || !tutorID || !bookingDate || !subjectCode || amount === undefined || amount === null) {
    throw new Error('Maklumat pembayaran tidak lengkap (studentID, tutorID, bookingDate, subjectCode, amount diperlukan).');
  }

  const numericAmount = Number(amount);
  if (Number.isNaN(numericAmount) || numericAmount <= 0) {
    throw new Error('Jumlah bayaran (amount) mestilah lebih besar daripada 0.');
  }

  // 1. Semak sama ada tempahan (booking) wujud menggunakan composite key
  const [bookings] = await db.query(
    `SELECT studentID, tutorID, bookingDate, subjectCode, status
     FROM booking
     WHERE studentID = ?
       AND tutorID = ?
       AND bookingDate = ?
       AND subjectCode = ?`,
    [studentID, tutorID, bookingDate, subjectCode]
  );

  if (bookings.length === 0) {
    throw new Error('Rekod tempahan (booking) tidak ditemui untuk bayaran ini.');
  }

  // 2. Semak jika sudah ada bayaran berstatus 'Paid' bagi tempahan ini
  const [existingPaid] = await db.query(
    `SELECT paymentID, paymentStatus
     FROM payment
     WHERE studentID = ?
       AND tutorID = ?
       AND bookingDate = ?
       AND subjectCode = ?
       AND paymentStatus = 'Paid'`,
    [studentID, tutorID, bookingDate, subjectCode]
  );

  if (existingPaid.length > 0) {
    throw new Error('Tempahan ini sudah pun dibayar (Paid).');
  }

  // 3. Masukkan rekod pembayaran baharu ke dalam jadual payment
  const [result] = await db.query(
    `INSERT INTO payment (
      studentID,
      tutorID,
      bookingDate,
      subjectCode,
      paymentDate,
      paymentStatus,
      amount,
      adminID
    ) VALUES (?, ?, ?, ?, CURDATE(), ?, ?, ?)`,
    [
      studentID,
      tutorID,
      bookingDate,
      subjectCode,
      paymentStatus,
      numericAmount.toFixed(2),
      adminID,
    ]
  );

  // 4. Kembalikan rekod pembayaran yang baru dicipta
  return await getPaymentDetailById(result.insertId, studentID);
}

// Process 10.3: Check Payment Status (Student)
// Menyemak status bayaran melalui paymentID ATAU composite key booking
async function checkPaymentStatus(criteria) {
  const { paymentID, studentID, tutorID, bookingDate, subjectCode } = criteria;

  // Kes A: Semak berdasarkan paymentID
  if (paymentID) {
    let sql = `
      SELECT 
        p.paymentID,
        p.studentID,
        p.tutorID,
        p.bookingDate,
        p.subjectCode,
        p.paymentDate,
        p.paymentStatus,
        p.amount,
        p.adminID
      FROM payment p
      WHERE p.paymentID = ?
    `;
    const params = [paymentID];

    if (studentID) {
      sql += ' AND p.studentID = ?';
      params.push(studentID);
    }

    const [rows] = await db.query(sql, params);
    if (rows.length === 0) {
      return null;
    }

    return {
      hasPaymentRecord: true,
      paymentStatus: rows[0].paymentStatus || 'Pending',
      record: rows[0],
    };
  }

  // Kes B: Semak berdasarkan gabungan kunci tempahan (booking)
  if (!studentID || !tutorID || !bookingDate || !subjectCode) {
    throw new Error('Sila berikan paymentID atau maklumat lengkap tempahan (studentID, tutorID, bookingDate, subjectCode).');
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
      p.adminID
     FROM payment p
     WHERE p.studentID = ?
       AND p.tutorID = ?
       AND p.bookingDate = ?
       AND p.subjectCode = ?
     ORDER BY p.paymentID DESC
     LIMIT 1`,
    [studentID, tutorID, bookingDate, subjectCode]
  );

  if (paymentRows.length > 0) {
    return {
      hasPaymentRecord: true,
      paymentStatus: paymentRows[0].paymentStatus || 'Pending',
      record: paymentRows[0],
    };
  }

  // Semak jika tempahan wujud tetapi tiada rekod bayaran lagi
  const [bookingRows] = await db.query(
    `SELECT studentID, tutorID, bookingDate, subjectCode, status
     FROM booking
     WHERE studentID = ?
       AND tutorID = ?
       AND bookingDate = ?
       AND subjectCode = ?`,
    [studentID, tutorID, bookingDate, subjectCode]
  );

  if (bookingRows.length === 0) {
    return null;
  }

  return {
    hasPaymentRecord: false,
    paymentStatus: 'Unpaid',
    record: {
      studentID: Number(studentID),
      tutorID: Number(tutorID),
      bookingDate,
      subjectCode: Number(subjectCode),
      paymentDate: null,
      paymentStatus: 'Unpaid',
      amount: null,
      adminID: null,
      bookingStatus: bookingRows[0].status,
    },
  };
}

module.exports = {
  getStudentPayments,
  getPaymentDetailById,
  makePayment,
  checkPaymentStatus,
};