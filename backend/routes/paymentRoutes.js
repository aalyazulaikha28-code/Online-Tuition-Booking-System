const express = require('express');
const router = express.Router();
const {
  getStudentPayments,
  getPaymentDetailById,
  makePayment,
  checkPaymentStatus,
} = require('../controllers/paymentController');

// Process 10.1: View Payment Record (List by studentID, optional ?status=)
// Contoh: GET /api/payments/student/1?status=Paid
router.get('/student/:studentID', async (req, res) => {
  try {
    const { studentID } = req.params;
    const { status } = req.query;
    const payments = await getStudentPayments(studentID, status || null);
    res.json({ success: true, data: payments });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// Process 10.1: View Payment Detail by paymentID
// Contoh: GET /api/payments/5?studentID=1
router.get('/:paymentID', async (req, res) => {
  try {
    const { paymentID } = req.params;
    const { studentID } = req.query;

    if (!studentID) {
      return res.status(400).json({ success: false, message: 'studentID diperlukan.' });
    }

    const detail = await getPaymentDetailById(paymentID, studentID);
    if (!detail) {
      return res.status(404).json({ success: false, message: 'Rekod pembayaran tidak ditemui.' });
    }

    res.json({ success: true, data: detail });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// Process 10.2: Make Payment
// Contoh: POST /api/payments
router.post('/', async (req, res) => {
  try {
    const created = await makePayment(req.body);
    res.status(201).json({ success: true, message: 'Pembayaran berjaya direkodkan.', data: created });
  } catch (err) {
    res.status(400).json({ success: false, message: err.message });
  }
});

// Process 10.3: Check Payment Status
// Contoh: GET /api/payments/status/check?paymentID=5&studentID=1
// atau: GET /api/payments/status/check?studentID=1&tutorID=2&bookingDate=2026-11-25&subjectCode=101
router.get('/status/check', async (req, res) => {
  try {
    const statusResult = await checkPaymentStatus(req.query);
    if (!statusResult) {
      return res.status(404).json({ success: false, message: 'Rekod pembayaran atau tempahan tidak ditemui.' });
    }
    res.json({ success: true, data: statusResult });
  } catch (err) {
    res.status(400).json({ success: false, message: err.message });
  }
});

module.exports = router;