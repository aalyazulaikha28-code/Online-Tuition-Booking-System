
const express = require('express');
const router = express.Router();
const db = require('../config/db');

// GET AVAILABLE SLOTS FOR A TUTOR AND SUBJECT
router.get('/availability/:tutorID/:subjectCode', async (req, res) => {
  const { tutorID, subjectCode } = req.params;

  try {
    const [rows] = await db.query(`
      SELECT
        a.availabilityID,
        a.availableDate,
        a.startTime,
        a.endTime
      FROM availability a
      WHERE a.tutorID = ?
        AND a.subjectCode = ?
        AND NOT EXISTS (
          SELECT 1
          FROM booking b
          WHERE b.availabilityID = a.availabilityID
            AND b.status IN ('Pending', 'Confirmed')
        )
      ORDER BY a.availableDate, a.startTime
    `, [tutorID, subjectCode]);

    res.status(200).json(rows);
  } catch (error) {
    console.error('Error fetching availability:', error.message);
    res.status(500).json({
      message: 'Failed to load available slots.',
      error: error.message
    });
  }
});

// GET TUTOR RATINGS FOR A SUBJECT
router.get('/ratings/:tutorID/:subjectCode', async (req, res) => {
  const { tutorID, subjectCode } = req.params;

  try {
    const [rows] = await db.query(`
      SELECT
        r.studentID,
        s.studentName,
        r.score,
        r.comment,
        r.ratingDate
      FROM rating r
      LEFT JOIN student s ON r.studentID = s.studentID
      WHERE r.tutorID = ?
        AND r.subjectCode = ?
      ORDER BY r.ratingDate DESC
    `, [tutorID, subjectCode]);

    res.status(200).json(rows);
  } catch (error) {
    console.error('Error fetching tutor ratings:', error.message);
    res.status(500).json({
      message: 'Failed to load tutor ratings.',
      error: error.message
    });
  }
});

// CREATE NEW BOOKING
router.post('/', async (req, res) => {
  const {
    studentID,
    tutorID,
    subjectCode,
    availabilityID
  } = req.body;

  if (!studentID || !tutorID || !subjectCode || !availabilityID) {
    return res.status(400).json({
      message: 'Please provide all required booking details.'
    });
  }

  try {
    // Check whether the selected slot belongs to this tutor and subject
    const [slots] = await db.query(`
      SELECT availabilityID, availableDate
      FROM availability
      WHERE availabilityID = ?
        AND tutorID = ?
        AND subjectCode = ?
    `, [availabilityID, tutorID, subjectCode]);

    if (slots.length === 0) {
      return res.status(404).json({
        message: 'Selected availability slot was not found.'
      });
    }

    const bookingDate = slots[0].availableDate;

    // Check whether the slot has already been booked
    const [existingBookings] = await db.query(`
      SELECT availabilityID
      FROM booking
      WHERE availabilityID = ?
        AND status IN ('Pending', 'Confirmed')
    `, [availabilityID]);

    if (existingBookings.length > 0) {
      return res.status(409).json({
        message: 'This time slot is no longer available.'
      });
    }

    // Create booking
    await db.query(`
      INSERT INTO booking
        (studentID, tutorID, bookingDate, subjectCode, availabilityID, status)
      VALUES (?, ?, ?, ?, ?, 'Pending')
    `, [
      studentID,
      tutorID,
      bookingDate,
      subjectCode,
      availabilityID
    ]);

    res.status(201).json({
      message: 'Booking created successfully.',
      status: 'Pending'
    });

  } catch (error) {
    console.error('Error creating booking:', error.message);

    res.status(500).json({
      message: 'Failed to create booking.',
      error: error.message
    });
  }
});

module.exports = router;
