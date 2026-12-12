
const express = require('express');
const router = express.Router();

const {
  getAdminDashboard,
  getAllSubjects,
  addSubject,
  updateSubject,
  deleteSubject,
  getAllStudents,
  addStudent,
  deleteStudent,
  getAllTutors,
  addTutor,
  deleteTutor,
  getAllPayments,
  updatePaymentStatus,
  getAdminProfile,
  updateAdminProfile
} = require('../controllers/adminController');

router.get('/dashboard', getAdminDashboard);

router.get('/subjects', getAllSubjects);
router.post('/subjects', addSubject);
router.put('/subjects/:subjectCode', updateSubject);
router.delete('/subjects/:subjectCode', deleteSubject);

router.get('/students', getAllStudents);
router.post('/students', addStudent);
router.delete('/students/:studentID', deleteStudent);

router.get('/tutors', getAllTutors);
router.post('/tutors', addTutor);
router.delete('/tutors/:tutorID', deleteTutor);

router.get('/payments', getAllPayments);
router.put('/payments/:paymentID/status', updatePaymentStatus);

router.get('/profile/:adminID', getAdminProfile);
router.put('/profile/:adminID', updateAdminProfile);

module.exports = router;
