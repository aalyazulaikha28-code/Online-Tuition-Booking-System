
const db = require('../config/db');

// =====================================
// GET TUTOR BOOKINGS
// =====================================
const getTutorBookings = async (req, res) => {
  try {
    const { tutorID } = req.params;

    const [bookings] = await db.query(
      `SELECT
        b.studentID,
        b.tutorID,
        DATE_FORMAT(b.bookingDate, '%Y-%m-%d') AS bookingDate,
        b.subjectCode,
        b.availabilityID,
        b.status,
        s.studentName,
        sub.subjectName,
        a.startTime,
        a.endTime
      FROM booking b
      LEFT JOIN student s
        ON b.studentID = s.studentID
      LEFT JOIN subject sub
        ON b.subjectCode = sub.subjectCode
      LEFT JOIN availability a
        ON b.availabilityID = a.availabilityID
      WHERE b.tutorID = ?
      ORDER BY b.bookingDate DESC, a.startTime DESC`,
      [tutorID]
    );

    res.status(200).json(bookings);

  } catch (error) {
    console.error('Get Tutor Bookings Error:', error);
    res.status(500).json({
      message: 'Failed to load tutor bookings'
    });
  }
};


// =====================================
// UPDATE BOOKING STATUS
// =====================================
const updateBookingStatus = async (req, res) => {
  try {
    const {
      studentID,
      tutorID,
      bookingDate,
      subjectCode,
      newStatus
    } = req.body;

    if (
      !studentID ||
      !tutorID ||
      !bookingDate ||
      !subjectCode ||
      !newStatus
    ) {
      return res.status(400).json({
        message: 'Missing required booking information'
      });
    }

    if (!['Confirmed', 'Rejected'].includes(newStatus)) {
      return res.status(400).json({
        message: 'Invalid booking status'
      });
    }

    const [result] = await db.query(
      `UPDATE booking
       SET status = ?
       WHERE studentID = ?
       AND tutorID = ?
       AND bookingDate = ?
       AND subjectCode = ?`,
      [
        newStatus,
        studentID,
        tutorID,
        bookingDate,
        subjectCode
      ]
    );

    if (result.affectedRows === 0) {
      const [existing] = await db.query(
        `SELECT status FROM booking
         WHERE studentID = ?
         AND tutorID = ?
         AND bookingDate = ?
         AND subjectCode = ?`,
        [studentID, tutorID, bookingDate, subjectCode]
      );

      if (existing.length === 0) {
        return res.status(404).json({
          message: 'Booking not found'
        });
      }
    }

    res.status(200).json({
      message: `Booking ${newStatus.toLowerCase()} successfully`
    });

  } catch (error) {
  console.error('Update Booking Status Error:', error);

  res.status(500).json({
    message: error.message,
    code: error.code,
  });
}
};


// =====================================
// GET ALL SUBJECTS
// =====================================
const getAllSubjects = async (req, res) => {
  try {
    const [subjects] = await db.query(
      `SELECT subjectCode, subjectName, category
       FROM subject
       ORDER BY subjectName ASC`
    );

    res.status(200).json(subjects);

  } catch (error) {
    console.error('Get All Subjects Error:', error);
    res.status(500).json({
      message: 'Failed to load subjects'
    });
  }
};



// =====================================
// GET TUTOR SUBJECTS
// =====================================
const getTutorSubjects = async (req, res) => {
  try {
    const { tutorID } = req.params;

    const [subjects] = await db.query(
      `SELECT
        ts.tutorID,
        ts.subjectCode,
        s.subjectName,
        s.category,
        ts.teachingRate,

        (
          SELECT COUNT(*)
          FROM availability a
          WHERE a.tutorID = ts.tutorID
          AND a.subjectCode = ts.subjectCode
          AND a.availableDate >= CURDATE()
        ) AS totalSlots,

        (
          SELECT COUNT(DISTINCT b.studentID)
          FROM booking b
          WHERE b.tutorID = ts.tutorID
          AND b.subjectCode = ts.subjectCode
          AND LOWER(b.status) NOT IN ('cancelled', 'rejected')
        ) AS totalStudents,

        (
          SELECT GROUP_CONCAT(
            DISTINCT DATE_FORMAT(a.availableDate, '%W, %e %b')
            ORDER BY a.availableDate ASC
            SEPARATOR ', '
          )
          FROM availability a
          WHERE a.tutorID = ts.tutorID
          AND a.subjectCode = ts.subjectCode
          AND a.availableDate >= CURDATE()
        ) AS slotDates

       FROM teaching_subject ts
       JOIN subject s
         ON ts.subjectCode = s.subjectCode

       WHERE ts.tutorID = ?
       ORDER BY s.subjectName ASC`,
      [tutorID]
    );

    res.status(200).json(subjects);

  } catch (error) {
    console.error('Get Tutor Subjects Error:', error);

    res.status(500).json({
      message: 'Failed to load tutor subjects'
    });
  }
};

// =====================================
// ADD TUTOR SUBJECT
// =====================================
const addTutorSubject = async (req, res) => {
  try {
    const { tutorID } = req.params;
    const { subjectCode, rate } = req.body;

    if (!subjectCode || rate === undefined || rate === null) {
      return res.status(400).json({
        message: 'Subject code and teaching rate are required'
      });
    }

    const [result] = await db.query(
      `INSERT INTO teaching_subject
       (tutorID, subjectCode, teachingRate)
       VALUES (?, ?, ?)`,
      [tutorID, subjectCode, rate]
    );

    res.status(201).json({
      message: 'Subject added successfully',
      insertId: result.insertId
    });

  } catch (error) {
    console.error('Add Tutor Subject Error:', error);

    if (error.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({
        message: 'This subject has already been added'
      });
    }

    res.status(500).json({
      message: 'Failed to add tutor subject'
    });
  }
};

// =====================================
// UPDATE TUTOR SUBJECT RATE
// =====================================
const updateTutorSubject = async (req, res) => {
  try {
    const { tutorID, subjectCode } = req.params;
    const { rate } = req.body;

    if (rate === undefined || rate === null || rate === '') {
      return res.status(400).json({
        message: 'Teaching rate is required'
      });
    }

    const teachingRate = Number(rate);

    if (!Number.isFinite(teachingRate) || teachingRate <= 0) {
      return res.status(400).json({
        message: 'Please enter a valid teaching rate'
      });
    }

    const [existing] = await db.query(
      `SELECT tutorID
       FROM teaching_subject
       WHERE tutorID = ? AND subjectCode = ?`,
      [tutorID, subjectCode]
    );

    if (existing.length === 0) {
      return res.status(404).json({
        message: 'Tutor subject not found'
      });
    }

    await db.query(
      `UPDATE teaching_subject
       SET teachingRate = ?
       WHERE tutorID = ? AND subjectCode = ?`,
      [teachingRate, tutorID, subjectCode]
    );

    res.status(200).json({
      message: 'Teaching rate updated successfully'
    });

  } catch (error) {
    console.error('Update Tutor Subject Error:', error);

    res.status(500).json({
      message: 'Failed to update teaching rate'
    });
  }
};


// =====================================
// DELETE TUTOR SUBJECT
// =====================================
const deleteTutorSubject = async (req, res) => {
  try {
    const { tutorID, subjectCode } = req.params;

    const [result] = await db.query(
      `DELETE FROM teaching_subject
       WHERE tutorID = ? AND subjectCode = ?`,
      [tutorID, subjectCode]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        message: 'Tutor subject not found'
      });
    }

    res.status(200).json({
      message: 'Subject deleted successfully'
    });

  } catch (error) {
    console.error('Delete Tutor Subject Error:', error);

    res.status(500).json({
      message: 'Failed to delete subject. It may be linked to existing records.'
    });
  }
};


// =====================================
// GET TUTORS BY SUBJECT
// =====================================
const getTutorsBySubject = async (req, res) => {
  try {
    const { subjectCode } = req.params;

    const [tutors] = await db.query(
      `SELECT
        t.tutorID,
        t.tutorName,
        t.education,
        t.experience,
        t.university,
        t.major,
        ts.subjectCode,
        ts.teachingRate
       FROM teaching_subject ts
       JOIN tutor t
         ON ts.tutorID = t.tutorID
       WHERE ts.subjectCode = ?
       ORDER BY t.tutorName ASC`,
      [subjectCode]
    );

    res.status(200).json(tutors);

  } catch (error) {
    console.error('Get Tutors By Subject Error:', error);
    res.status(500).json({
      message: 'Failed to load tutors'
    });
  }
};

// Get Tutor Rating
const getTutorRating = async (req, res) => {
  try {
    const { tutorID } = req.params;

    const [result] = await db.query(
      `SELECT 
        COALESCE(AVG(score), 0) AS averageRating,
        COUNT(score) AS totalRatings
       FROM rating
       WHERE tutorID = ?`,
      [tutorID]
    );

    res.status(200).json(result[0]);

  } catch (error) {
    console.error('Get Tutor Rating Error:', error);
    res.status(500).json({
      message: 'Failed to fetch tutor rating'
    });
  }
};

// =====================================
// GET TUTOR RATING DETAILS
// =====================================
const getTutorRatings = async (req, res) => {
  try {
    const { tutorID } = req.params;

    const [ratings] = await db.query(
      `SELECT
        r.studentID,
        r.tutorID,
        r.subjectCode,
        s.studentName,
        sub.subjectName,
        r.score,
        r.comment,
        r.ratingDate
      FROM rating r
      LEFT JOIN student s
        ON r.studentID = s.studentID
      LEFT JOIN subject sub
        ON r.subjectCode = sub.subjectCode
      WHERE r.tutorID = ?
      ORDER BY r.ratingDate DESC`,
      [tutorID]
    );

    res.status(200).json(ratings);
  } catch (error) {
    console.error('Get tutor ratings error:', error);
    res.status(500).json({
      message: 'Failed to retrieve tutor ratings.',
      error: error.message,
    });
  }
};

// =====================================
// GET TUTOR RATINGS BY SUBJECT
// (STUDENT BOOKING)
// =====================================
const getTutorRatingsBySubject = async (req, res) => {
  try {
    const { tutorID, subjectCode } = req.params;

    const [ratings] = await db.query(
      `SELECT
        r.studentID,
        r.tutorID,
        r.subjectCode,
        s.studentName,
        r.score,
        r.comment,
        r.ratingDate
      FROM rating r
      LEFT JOIN student s
        ON r.studentID = s.studentID
      WHERE r.tutorID = ?
      AND r.subjectCode = ?
      ORDER BY r.ratingDate DESC`,
      [tutorID, subjectCode]
    );

    res.status(200).json(ratings);

  } catch (error) {
    console.error('Get Tutor Ratings By Subject Error:', error);

    res.status(500).json({
      message: 'Failed to load tutor feedback.'
    });
  }
};

// =====================================
// GET TUTOR PROFILE
// =====================================
const getTutorProfile = async (req, res) => {
  try {
    const { tutorID } = req.params;

    const [tutors] = await db.query(
      `SELECT
        tutorID,
        tutorName,
        email,
        phoneNo,
        education,
        university,
        major,
        experience
       FROM tutor
       WHERE tutorID = ?`,
      [tutorID]
    );

    if (tutors.length === 0) {
      return res.status(404).json({
        message: 'Tutor profile not found'
      });
    }

    res.status(200).json({
      tutor: tutors[0]
    });

  } catch (error) {
    console.error('Get Tutor Profile Error:', error);

    res.status(500).json({
      message: 'Failed to load tutor profile'
    });
  }
};



// =====================================
// UPDATE TUTOR PROFILE
// =====================================

const updateTutorProfile = async (req, res) => {
  try {
    const { tutorID } = req.params;

    const {
      tutorName,
      email,
      phoneNo,
      education,
      university,
      major,
      experience
    } = req.body;

    // Check required fields
    if (
      !tutorName?.trim() ||
      !email?.trim() ||
      !phoneNo?.trim() ||
      !education?.trim() ||
      !university?.trim() ||
      !major?.trim()
    ) {
      return res.status(400).json({
        message: 'Please fill in all required profile fields'
      });
    }

    // Check whether tutor exists
    const [existingTutor] = await db.query(
      `SELECT tutorID, profileImage, transcriptPath
       FROM tutor
       WHERE tutorID = ?`,
      [tutorID]
    );

    if (existingTutor.length === 0) {
      return res.status(404).json({
        message: 'Tutor not found'
      });
    }

    // Keep existing files if no new file is uploaded
    const profileImage = req.files?.profileImage?.[0]
      ? `/uploads/tutor/${req.files.profileImage[0].filename}`
      : existingTutor[0].profileImage;

    const transcriptPath = req.files?.transcript?.[0]
      ? `/uploads/tutor/${req.files.transcript[0].filename}`
      : existingTutor[0].transcriptPath;

    // Update tutor profile
    await db.query(
      `UPDATE tutor
       SET
        tutorName = ?,
        email = ?,
        phoneNo = ?,
        education = ?,
        university = ?,
        major = ?,
        experience = ?,
        profileImage = ?,
        transcriptPath = ?
       WHERE tutorID = ?`,
      [
        tutorName.trim(),
        email.trim(),
        phoneNo.trim(),
        education.trim(),
        university.trim(),
        major.trim(),
        experience?.trim() || '',
        profileImage,
        transcriptPath,
        tutorID
      ]
    );

    // Get updated profile
    const [updatedTutor] = await db.query(
      `SELECT
        tutorID,
        tutorName,
        email,
        phoneNo,
        education,
        university,
        major,
        experience,
        profileImage,
        transcriptPath
       FROM tutor
       WHERE tutorID = ?`,
      [tutorID]
    );

    res.status(200).json({
      message: 'Tutor profile updated successfully',
      tutor: updatedTutor[0]
    });

  } catch (error) {
    console.error('Update Tutor Profile Error:', error);

    if (error.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({
        message: 'This email is already registered'
      });
    }

    res.status(500).json({
      message: 'Failed to update tutor profile'
    });
  }
};

// =====================================
// TUTOR AVAILABILITY
// =====================================

const getTutorAvailability = async (req, res) => {
  try {
    const { tutorID } = req.params;

    const [availability] = await db.query(
      `SELECT 
          a.availabilityID,
          a.tutorID,
          a.availableDate,
          a.startTime,
          a.endTime,
          a.subjectCode,
          s.subjectName
      FROM availability a
      JOIN subject s ON a.subjectCode = s.subjectCode
      WHERE a.tutorID = ?
      AND NOT EXISTS (
          SELECT 1
          FROM booking b
          WHERE b.availabilityID = a.availabilityID
          AND b.tutorID = a.tutorID
      )
      ORDER BY a.availableDate ASC, a.startTime ASC`,
      [tutorID]
    );

    res.status(200).json(availability);

  } catch (error) {
    console.error('Get Tutor Availability Error:', error);

    res.status(500).json({
      message: 'Failed to retrieve availability'
    });
  }
};

// ADD TUTOR AVAILABILITY
const addTutorAvailability = async (req, res) => {
  try {
    const { tutorID } = req.params;
    const {
      availableDate,
      startTime,
      endTime,
      subjectCode
    } = req.body;

    if (!availableDate || !startTime || !endTime || !subjectCode) {
      return res.status(400).json({
        message: 'Please fill in all fields'
      });
    }

    if (startTime >= endTime) {
      return res.status(400).json({
        message: 'End time must be later than start time'
      });
    }

    const [result] = await db.query(
      `INSERT INTO availability
       (tutorID, availableDate, startTime, endTime, subjectCode)
       VALUES (?, ?, ?, ?, ?)`,
      [tutorID, availableDate, startTime, endTime, subjectCode]
    );

    res.status(201).json({
      message: 'Availability added successfully',
      availabilityID: result.insertId
    });
  } catch (error) {
    console.error('Add Tutor Availability Error:', error);
    res.status(500).json({
      message: 'Failed to add availability'
    });
  }
};


// UPDATE TUTOR AVAILABILITY
const updateTutorAvailability = async (req, res) => {
  try {
    const { availabilityID } = req.params;
    const {
      availableDate,
      startTime,
      endTime,
      subjectCode
    } = req.body;

    if (!availableDate || !startTime || !endTime || !subjectCode) {
      return res.status(400).json({
        message: 'Please fill in all fields'
      });
    }

    if (startTime >= endTime) {
      return res.status(400).json({
        message: 'End time must be later than start time'
      });
    }

    const [result] = await db.query(
      `UPDATE availability
       SET availableDate = ?,
           startTime = ?,
           endTime = ?,
           subjectCode = ?
       WHERE availabilityID = ?`,
      [
        availableDate,
        startTime,
        endTime,
        subjectCode,
        availabilityID
      ]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        message: 'Availability not found'
      });
    }

    res.status(200).json({
      message: 'Availability updated successfully'
    });
  } catch (error) {
    console.error('Update Tutor Availability Error:', error);
    res.status(500).json({
      message: 'Failed to update availability'
    });
  }
};


// DELETE TUTOR AVAILABILITY
const deleteTutorAvailability = async (req, res) => {
  try {
    const { availabilityID } = req.params;

    const [result] = await db.query(
      `DELETE FROM availability
       WHERE availabilityID = ?`,
      [availabilityID]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        message: 'Availability not found'
      });
    }

    res.status(200).json({
      message: 'Availability deleted successfully'
    });
  } catch (error) {
    console.error('Delete Tutor Availability Error:', error);
    res.status(500).json({
      message: 'Cannot delete availability. It may be linked to a booking.'
    });
  }
};


// =====================================
// EXPORT FUNCTIONS
// =====================================
module.exports = {
  getTutorBookings,
  updateBookingStatus,
  getAllSubjects,
  getTutorSubjects,
  addTutorSubject,
  getTutorsBySubject,
  updateTutorSubject,
  deleteTutorSubject,
  getTutorRating,
  getTutorRatings,
  getTutorRatingsBySubject,
  getTutorProfile,
  updateTutorProfile,
  getTutorAvailability,
  addTutorAvailability,
  updateTutorAvailability,
  deleteTutorAvailability
};
