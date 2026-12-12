
const express = require('express');
const router = express.Router();

const {
    getTutorBookings,
    updateBookingStatus,
    getAllSubjects,
    getTutorSubjects,
    addTutorSubject,
    updateTutorSubject,
    deleteTutorSubject,
    getTutorsBySubject,
    getTutorRating,
    getTutorRatings,
    getTutorRatingsBySubject,
    getTutorProfile,
    updateTutorProfile,
    getTutorAvailability,
    addTutorAvailability,
    updateTutorAvailability,
    deleteTutorAvailability,
} = require('../controllers/tutorController');

const tutorUpload = require('../middleware/tutorUpload');

// Tutor Booking
router.get('/bookings/:tutorID', getTutorBookings);
router.put('/booking-status', updateBookingStatus);

// Tutor Subjects
router.put('/:tutorID/subjects/:subjectCode', updateTutorSubject);
router.delete('/:tutorID/subjects/:subjectCode', deleteTutorSubject);
router.get('/all-subjects', getAllSubjects);
router.get('/:tutorID/subjects', getTutorSubjects);
router.post('/:tutorID/subjects', addTutorSubject);
router.get('/subject/:subjectCode/tutors', getTutorsBySubject);

// Tutor Ratings
router.get('/:tutorID/rating', getTutorRating);
router.get('/:tutorID/ratings', getTutorRatings);
router.get(
  '/ratings/:tutorID/:subjectCode',
  getTutorRatingsBySubject
);

// Tutor Profile
router.get('/profile/:tutorID', getTutorProfile);
router.put(
  '/profile/:tutorID',
  tutorUpload.fields([
    { name: 'profileImage', maxCount: 1 },
    { name: 'transcript', maxCount: 1 },
  ]),
  updateTutorProfile
);

// Tutor Availability
router.get('/availability/:tutorID', getTutorAvailability);
router.post('/availability/:tutorID', addTutorAvailability);
router.put('/availability/:availabilityID', updateTutorAvailability);
router.delete('/availability/:availabilityID', deleteTutorAvailability);

module.exports = router;
