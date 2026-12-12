
const express = require('express');
const router = express.Router();

const {
    register,
    login,
    verifyStudent,
    verifyTutor,
    verifyCurrentPassword,
    changePassword
} = require('../controllers/authController');

router.post('/register', register);
router.post('/login', login);
router.post('/verify-student', verifyStudent);
router.post('/verify-tutor', verifyTutor);
router.post('/verify-current-password', verifyCurrentPassword);
router.put('/change-password', changePassword);

module.exports = router;
