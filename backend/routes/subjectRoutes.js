const express = require('express');
const router = express.Router();
const subjectController = require('../controllers/subjectController');

// Endpoint CREATE
router.post('/', subjectController.createSubject);

// Endpoint READ (Senarai & Carian)
router.get('/', subjectController.getAllSubjects);

// Endpoint READ (Satu Subjek sahaja)
router.get('/:code', subjectController.getSubjectById);

// Endpoint UPDATE
router.put('/:code', subjectController.updateSubject);

// Endpoint DELETE
router.delete('/:code', subjectController.deleteSubject);

module.exports = router;