const express = require('express');
const router = express.Router();
const availabilityController = require('../controllers/availabilityController');

// Endpoint: POST /api/availability
router.post('/', availabilityController.createAvailability);

// Endpoint READ (Senarai & Tapisan)
router.get('/', availabilityController.getAllAvailability);

// Endpoint READ (Satu Jadual Sahaja)
router.get('/:id', availabilityController.getAvailabilityById);

// Endpoint UPDATE
router.put('/:id', availabilityController.updateAvailability);

// Endpoint DELETE
router.delete('/:id', availabilityController.deleteAvailability);

module.exports = router;