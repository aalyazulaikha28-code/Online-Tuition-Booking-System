const express = require('express');
const router = express.Router();
const teachingSubjectController = require('../controllers/teachingSubjectController');

// Endpoint: POST /api/teaching-subjects
router.post('/', teachingSubjectController.createTeachingSubject);

// Endpoint READ (Senarai subjek tutor)
router.get('/tutor/:tutorID', teachingSubjectController.getTeachingSubjectsByTutor);

// Endpoint UPDATE (Tukar kadar bayaran)
router.put('/tutor/:tutorID/subject/:subjectCode', teachingSubjectController.updateTeachingRate);

// Endpoint DELETE
router.delete('/tutor/:tutorID/subject/:subjectCode', teachingSubjectController.deleteTeachingSubject);

module.exports = router;