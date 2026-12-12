
const express = require('express');
const router = express.Router();

const {
  getStudentDashboard,
  updateStudentProfile,
  getStudentBookingSubjects,
  getStudentBookingStatus,
  cancelStudentBooking,
  getStudentPayments
} = require('../controllers/studentController');

router.get('/dashboard/:studentID', getStudentDashboard);
router.put('/profile/:studentID', (req, res, next) => {
  console.log('UPDATE PROFILE ROUTE HIT!');
  next();
}, updateStudentProfile);
router.get('/booking-subjects/:studentID', getStudentBookingSubjects);
router.get('/booking-status/:studentID', getStudentBookingStatus);
router.put('/booking-status/:studentID/cancel', cancelStudentBooking);
router.get('/payments/:studentID', getStudentPayments);
module.exports = router;
