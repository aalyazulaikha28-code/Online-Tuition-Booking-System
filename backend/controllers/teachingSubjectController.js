const db = require('../config/db');

// ==========================================
// 1. ASSIGN SUBJECT TO TUTOR (Create)
// ==========================================
exports.createTeachingSubject = async (req, res) => {
    try {
        const { tutorID, subjectCode, teachingRate } = req.body;

        // --- VALIDASI INPUT ---
        if (!tutorID || !subjectCode || teachingRate === undefined) {
            return res.status(400).json({ 
                success: false, 
                message: "Sila lengkapkan tutorID, subjectCode, dan teachingRate." 
            });
        }

        // Pastikan teachingRate adalah nombor positif
        if (isNaN(teachingRate) || teachingRate < 0) {
            return res.status(400).json({ 
                success: false, 
                message: "Kadar bayaran (teachingRate) mesti nombor positif." 
            });
        }

        // --- SEMAK TUTOR WUJUD ---
        const [tutorCheck] = await db.query('SELECT tutorID FROM tutor WHERE tutorID = ?', [tutorID]);
        if (tutorCheck.length === 0) {
            return res.status(404).json({ success: false, message: `Tutor ID ${tutorID} tidak ditemui.` });
        }

        // --- SEMAK SUBJECT WUJUD ---
        const [subjectCheck] = await db.query('SELECT subjectCode FROM subject WHERE subjectCode = ?', [subjectCode]);
        if (subjectCheck.length === 0) {
            return res.status(404).json({ success: false, message: `Subjek kod ${subjectCode} tidak ditemui.` });
        }

        // --- SEMAK SAMA ADA TUTOR SUDAH ASSIGN SUBJEK INI ---
        const [existing] = await db.query('SELECT * FROM teaching_subject WHERE tutorID = ? AND subjectCode = ?', [tutorID, subjectCode]);
        if (existing.length > 0) {
            return res.status(409).json({ 
                success: false, 
                message: "Tutor ini sudah mengajar subjek tersebut. Sila gunakan fungsi Update untuk tukar kadar bayaran." 
            });
        }

        // --- MASUKKAN DATA ---
        const sql = 'INSERT INTO teaching_subject (tutorID, subjectCode, teachingRate) VALUES (?, ?, ?)';
        await db.query(sql, [tutorID, subjectCode, teachingRate]);

        res.status(201).json({
            success: true,
            message: "Subjek berjaya ditambah ke profil tutor.",
            data: { tutorID, subjectCode, teachingRate }
        });

    } catch (error) {
        console.error("Error createTeachingSubject:", error);
        res.status(500).json({ success: false, message: "Ralat pelayan semasa menambah subjek tutor." });
    }
};

// ==========================================
// 2. GET SUBJECTS BY TUTOR (Read)
// ==========================================
exports.getTeachingSubjectsByTutor = async (req, res) => {
    try {
        const { tutorID } = req.params;

        // Ambil semua subjek yang diajar oleh tutor ini, join dengan table subject untuk dapatkan nama subjek
        const sql = `
            SELECT ts.tutorID, ts.subjectCode, ts.teachingRate, s.subjectName, s.category 
            FROM teaching_subject ts
            JOIN subject s ON ts.subjectCode = s.subjectCode
            WHERE ts.tutorID = ?
        `;
        const [rows] = await db.query(sql, [tutorID]);

        res.status(200).json({
            success: true,
            count: rows.length,
            data: rows
        });

    } catch (error) {
        console.error("Error getTeachingSubjectsByTutor:", error);
        res.status(500).json({ 
            success: false, 
            message: "Ralat pelayan semasa mengambil senarai subjek tutor." 
        });
    }
};

// ==========================================
// 3. UPDATE TEACHING RATE (Update)
// ==========================================
exports.updateTeachingRate = async (req, res) => {
    try {
        const { tutorID, subjectCode } = req.params;
        const { teachingRate } = req.body;

        // --- VALIDASI INPUT ---
        if (teachingRate === undefined || isNaN(teachingRate) || teachingRate < 0) {
            return res.status(400).json({ 
                success: false, 
                message: "Kadar bayaran (teachingRate) mesti nombor positif." 
            });
        }

        // --- SEMAK SAMA ADA REKOD WUJUD ---
        const [existing] = await db.query('SELECT * FROM teaching_subject WHERE tutorID = ? AND subjectCode = ?', [tutorID, subjectCode]);
        if (existing.length === 0) {
            return res.status(404).json({ 
                success: false, 
                message: "Tutor ini tidak mengajar subjek tersebut." 
            });
        }

        // --- KEMASKINI DATA ---
        const sql = 'UPDATE teaching_subject SET teachingRate = ? WHERE tutorID = ? AND subjectCode = ?';
        await db.query(sql, [teachingRate, tutorID, subjectCode]);

        res.status(200).json({
            success: true,
            message: "Kadar bayaran berjaya dikemaskini.",
            data: { tutorID, subjectCode, teachingRate }
        });

    } catch (error) {
        console.error("Error updateTeachingRate:", error);
        res.status(500).json({ 
            success: false, 
            message: "Ralat pelayan semasa mengemaskini kadar bayaran." 
        });
    }
};

// ==========================================
// 4. REMOVE TEACHING SUBJECT (Delete)
// ==========================================
exports.deleteTeachingSubject = async (req, res) => {
    try {
        const { tutorID, subjectCode } = req.params;

        // --- SEMAK SAMA ADA REKOD WUJUD ---
        const [existing] = await db.query('SELECT * FROM teaching_subject WHERE tutorID = ? AND subjectCode = ?', [tutorID, subjectCode]);
        if (existing.length === 0) {
            return res.status(404).json({ 
                success: false, 
                message: "Rekod tidak ditemui. Tutor ini mungkin tidak mengajar subjek tersebut." 
            });
        }

        // --- PADAM DATA ---
        await db.query('DELETE FROM teaching_subject WHERE tutorID = ? AND subjectCode = ?', [tutorID, subjectCode]);

        res.status(200).json({
            success: true,
            message: "Subjek berjaya dibuang dari profil tutor."
        });

    } catch (error) {
        console.error("Error deleteTeachingSubject:", error);
        
        // Jika subjek ini sedang digunakan oleh jadual lain (contoh: availability atau booking)
        if (error.code === 'ER_ROW_IS_REFERENCED_2') {
            return res.status(409).json({ 
                success: false, 
                message: "Subjek ini tidak boleh dibuang kerana terdapat jadual (Availability) atau tempahan (Booking) yang sedang menggunakannya." 
            });
        }

        res.status(500).json({ 
            success: false, 
            message: "Ralat pelayan semasa membuang subjek tutor." 
        });
    }
};