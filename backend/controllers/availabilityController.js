const db = require('../config/db');

// ==========================================
// 1. CREATE AVAILABILITY (Tutor)
// ==========================================
exports.createAvailability = async (req, res) => {
    try {
        const { tutorID, availableDate, startTime, endTime, subjectCode } = req.body;

        // --- VALIDASI INPUT KOSONG ---
        if (!tutorID || !availableDate || !startTime || !endTime || !subjectCode) {
            return res.status(400).json({ 
                success: false, 
                message: "Sila lengkapkan semua maklumat (tutorID, availableDate, startTime, endTime, subjectCode)." 
            });
        }

        // --- VALIDASI MASA (endTime mesti lebih lewat dari startTime) ---
        // Format time dari MySQL biasanya 'HH:MM:SS'. Perbandingan string berfungsi untuk format 24-jam ini.
        if (startTime >= endTime) {
            return res.status(400).json({ 
                success: false, 
                message: "Masa tamat (endTime) mesti lebih lewat daripada masa mula (startTime)." 
            });
        }

        // --- SEMAK TUTOR WUJUD ---
        const [tutorCheck] = await db.query('SELECT tutorID FROM tutor WHERE tutorID = ?', [tutorID]);
        if (tutorCheck.length === 0) {
            return res.status(404).json({ 
                success: false, 
                message: `Tutor dengan ID ${tutorID} tidak ditemui.` 
            });
        }

        // --- SEMAK SUBJECT WUJUD ---
        const [subjectCheck] = await db.query('SELECT subjectCode FROM subject WHERE subjectCode = ?', [subjectCode]);
        if (subjectCheck.length === 0) {
            return res.status(404).json({ 
                success: false, 
                message: `Subjek dengan kod ${subjectCode} tidak ditemui.` 
            });
        }

        // --- MASUKKAN DATA (availabilityID AUTO_INCREMENT, jadi tak perlu masuk) ---
        const sql = 'INSERT INTO availability (tutorID, availableDate, startTime, endTime, subjectCode) VALUES (?, ?, ?, ?, ?)';
        const values = [tutorID, availableDate, startTime, endTime, subjectCode];

        const [result] = await db.query(sql, values);

        res.status(201).json({
            success: true,
            message: "Jadual (Availability) berjaya ditambah.",
            data: { 
                availabilityID: result.insertId, // Ambil ID yang baru dijana oleh MySQL
                tutorID, 
                availableDate, 
                startTime, 
                endTime, 
                subjectCode 
            }
        });

    } catch (error) {
        console.error("Error createAvailability:", error);
        
        // Ralat umum jika FK gagal walaupun dah disemak (contoh: tutor dipadam serentak)
        if (error.code === 'ER_NO_REFERENCED_ROW_2') {
            return res.status(400).json({ 
                success: false, 
                message: "tutorID atau subjectCode tidak sah." 
            });
        }

        res.status(500).json({ 
            success: false, 
            message: "Ralat pelayan semasa menambah jadual." 
        });
    }
};

// ==========================================
// 2. GET ALL AVAILABILITY (Senarai & Tapisan)
// ==========================================
exports.getAllAvailability = async (req, res) => {
    try {
        // Ambil parameter tapisan dari URL (cth: ?tutorID=1&availableDate=2026-11-08)
        const { tutorID, subjectCode, availableDate } = req.query;

        let sql = `
            SELECT a.*, s.subjectName, t.tutorName 
            FROM availability a
            JOIN subject s ON a.subjectCode = s.subjectCode
            JOIN tutor t ON a.tutorID = t.tutorID
        `;
        let queryParams = [];
        let conditions = [];

        if (tutorID) {
            conditions.push('a.tutorID = ?');
            queryParams.push(tutorID);
        }

        if (subjectCode) {
            conditions.push('a.subjectCode = ?');
            queryParams.push(subjectCode);
        }

        if (availableDate) {
            conditions.push('a.availableDate = ?');
            queryParams.push(availableDate);
        }

        if (conditions.length > 0) {
            sql += ' WHERE ' + conditions.join(' AND ');
        }

        // Susun ikut tarikh dan masa mula
        sql += ' ORDER BY a.availableDate ASC, a.startTime ASC';

        const [rows] = await db.query(sql, queryParams);

        res.status(200).json({
            success: true,
            count: rows.length,
            data: rows
        });

    } catch (error) {
        console.error("Error getAllAvailability:", error);
        res.status(500).json({ 
            success: false, 
            message: "Ralat pelayan semasa mengambil senarai jadual." 
        });
    }
};

// ==========================================
// 3. GET SINGLE AVAILABILITY BY ID
// ==========================================
exports.getAvailabilityById = async (req, res) => {
    try {
        const { id } = req.params;

        const sql = `
            SELECT a.*, s.subjectName, t.tutorName 
            FROM availability a
            JOIN subject s ON a.subjectCode = s.subjectCode
            JOIN tutor t ON a.tutorID = t.tutorID
            WHERE a.availabilityID = ?
        `;
        const [rows] = await db.query(sql, [id]);

        if (rows.length === 0) {
            return res.status(404).json({ 
                success: false, 
                message: `Jadual dengan ID ${id} tidak ditemui.` 
            });
        }

        res.status(200).json({
            success: true,
            data: rows[0]
        });

    } catch (error) {
        console.error("Error getAvailabilityById:", error);
        res.status(500).json({ 
            success: false, 
            message: "Ralat pelayan semasa mengambil jadual." 
        });
    }
};

// ==========================================
// 4. UPDATE AVAILABILITY
// ==========================================
exports.updateAvailability = async (req, res) => {
    try {
        const { id } = req.params;
        const { availableDate, startTime, endTime, subjectCode } = req.body;

        // --- VALIDASI INPUT KOSONG ---
        if (!availableDate || !startTime || !endTime || !subjectCode) {
            return res.status(400).json({ 
                success: false, 
                message: "Sila lengkapkan semua maklumat (availableDate, startTime, endTime, subjectCode)." 
            });
        }

        // --- VALIDASI MASA ---
        if (startTime >= endTime) {
            return res.status(400).json({ 
                success: false, 
                message: "Masa tamat (endTime) mesti lebih lewat daripada masa mula (startTime)." 
            });
        }

        // --- SEMAK SAMA ADA JADUAL WUJUD ---
        const [existing] = await db.query('SELECT availabilityID FROM availability WHERE availabilityID = ?', [id]);
        if (existing.length === 0) {
            return res.status(404).json({ 
                success: false, 
                message: `Jadual dengan ID ${id} tidak ditemui.` 
            });
        }

        // --- SEMAK SUBJECT WUJUD ---
        const [subjectCheck] = await db.query('SELECT subjectCode FROM subject WHERE subjectCode = ?', [subjectCode]);
        if (subjectCheck.length === 0) {
            return res.status(404).json({ 
                success: false, 
                message: `Subjek dengan kod ${subjectCode} tidak ditemui.` 
            });
        }

        // --- KEMASKINI DATA (Parameterized Query) ---
        const sql = 'UPDATE availability SET availableDate = ?, startTime = ?, endTime = ?, subjectCode = ? WHERE availabilityID = ?';
        const values = [availableDate, startTime, endTime, subjectCode, id];

        await db.query(sql, values);

        res.status(200).json({
            success: true,
            message: "Jadual (Availability) berjaya dikemaskini.",
            data: { availabilityID: id, availableDate, startTime, endTime, subjectCode }
        });

    } catch (error) {
        console.error("Error updateAvailability:", error);
        res.status(500).json({ 
            success: false, 
            message: "Ralat pelayan semasa mengemaskini jadual." 
        });
    }
};

// ==========================================
// 5. DELETE AVAILABILITY
// ==========================================
exports.deleteAvailability = async (req, res) => {
    try {
        const { id } = req.params;

        // --- SEMAK SAMA ADA JADUAL WUJUD ---
        const [existing] = await db.query('SELECT availabilityID FROM availability WHERE availabilityID = ?', [id]);
        if (existing.length === 0) {
            return res.status(404).json({ 
                success: false, 
                message: `Jadual dengan ID ${id} tidak ditemui.` 
            });
        }

        // --- PADAM DATA ---
        await db.query('DELETE FROM availability WHERE availabilityID = ?', [id]);

        res.status(200).json({
            success: true,
            message: `Jadual dengan ID ${id} berjaya dipadam.`
        });

    } catch (error) {
        console.error("Error deleteAvailability:", error);
        
        // Jika ada ralat foreign key (contoh: jadual ini sudah ditempah oleh pelajar dalam modul Booking)
        if (error.code === 'ER_ROW_IS_REFERENCED_2') {
            return res.status(409).json({ 
                success: false, 
                message: "Jadual ini tidak boleh dipadam kerana ia sedang digunakan untuk tempahan (Booking)." 
            });
        }

        res.status(500).json({ 
            success: false, 
            message: "Ralat pelayan semasa memadam jadual." 
        });
    }
};