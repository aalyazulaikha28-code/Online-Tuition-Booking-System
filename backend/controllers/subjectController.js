const db = require('../config/db');

// ==========================================
// 1. CREATE SUBJECT (Admin)
// ==========================================
exports.createSubject = async (req, res) => {
    try {
        const { subjectCode, subjectName, category, adminID } = req.body;

        if (!subjectCode || !subjectName) {
            return res.status(400).json({ success: false, message: "Sila masukkan subjectCode dan subjectName." });
        }

        if (!Number.isInteger(subjectCode)) {
            return res.status(400).json({ success: false, message: "subjectCode mesti nombor bulat (integer)." });
        }

        if (subjectName.trim() === '') {
            return res.status(400).json({ success: false, message: "subjectName tidak boleh kosong." });
        }

        const [existing] = await db.query('SELECT subjectCode FROM subject WHERE subjectCode = ?', [subjectCode]);
        if (existing.length > 0) {
            return res.status(409).json({ success: false, message: `Subject dengan kod ${subjectCode} sudah wujud.` });
        }

        const sql = 'INSERT INTO subject (subjectCode, subjectName, category, adminID) VALUES (?, ?, ?, ?)';
        const values = [subjectCode, subjectName.trim(), category || null, adminID || null];

        await db.query(sql, values);

        res.status(201).json({
            success: true,
            message: "Subjek berjaya ditambah.",
            data: { subjectCode, subjectName, category, adminID }
        });

    } catch (error) {
        console.error("Error createSubject:", error);
        if (error.code === 'ER_NO_REFERENCED_ROW_2') {
            return res.status(400).json({ success: false, message: "adminID yang dimasukkan tidak wujud dalam sistem." });
        }
        res.status(500).json({ success: false, message: "Ralat pelayan semasa menambah subjek." });
    }
};

// ==========================================
// 2. GET ALL SUBJECTS (Senarai, Carian & Tapisan)
// ==========================================
exports.getAllSubjects = async (req, res) => {
    try {
        const { search, category } = req.query;
        let sql = 'SELECT * FROM subject';
        let queryParams = [];
        let conditions = [];

        if (search) {
            conditions.push('(subjectName LIKE ? OR subjectCode LIKE ?)');
            queryParams.push(`%${search}%`, `%${search}%`);
        }

        if (category) {
            conditions.push('category = ?');
            queryParams.push(category);
        }

        if (conditions.length > 0) {
            sql += ' WHERE ' + conditions.join(' AND ');
        }

        sql += ' ORDER BY subjectName ASC';

        const [rows] = await db.query(sql, queryParams);

        res.status(200).json({ success: true, count: rows.length, data: rows });

    } catch (error) {
        console.error("Error getAllSubjects:", error);
        res.status(500).json({ success: false, message: "Ralat pelayan semasa mengambil senarai subjek." });
    }
};

// ==========================================
// 3. GET SINGLE SUBJECT BY CODE
// ==========================================
exports.getSubjectById = async (req, res) => {
    try {
        const { code } = req.params;

        const [rows] = await db.query('SELECT * FROM subject WHERE subjectCode = ?', [code]);

        if (rows.length === 0) {
            return res.status(404).json({ success: false, message: `Subjek dengan kod ${code} tidak ditemui.` });
        }

        res.status(200).json({ success: true, data: rows[0] });

    } catch (error) {
        console.error("Error getSubjectById:", error);
        res.status(500).json({ success: false, message: "Ralat pelayan semasa mengambil subjek." });
    }
};

// ==========================================
// 4. UPDATE SUBJECT
// ==========================================
exports.updateSubject = async (req, res) => {
    try {
        const { code } = req.params;
        const { subjectName, category } = req.body;

        if (!subjectName || subjectName.trim() === '') {
            return res.status(400).json({ success: false, message: "subjectName tidak boleh kosong." });
        }

        const [existing] = await db.query('SELECT subjectCode FROM subject WHERE subjectCode = ?', [code]);
        if (existing.length === 0) {
            return res.status(404).json({ success: false, message: `Subjek dengan kod ${code} tidak ditemui.` });
        }

        const sql = 'UPDATE subject SET subjectName = ?, category = ? WHERE subjectCode = ?';
        const values = [subjectName.trim(), category || null, code];

        await db.query(sql, values);

        res.status(200).json({
            success: true,
            message: "Subjek berjaya dikemaskini.",
            data: { subjectCode: code, subjectName, category }
        });

    } catch (error) {
        console.error("Error updateSubject:", error);
        res.status(500).json({ success: false, message: "Ralat pelayan semasa mengemaskini subjek." });
    }
};

// ==========================================
// 5. DELETE SUBJECT
// ==========================================
exports.deleteSubject = async (req, res) => {
    try {
        const { code } = req.params;

        // --- SEMAK SAMA ADA SUBJEK WUJUD ---
        const [existing] = await db.query('SELECT subjectCode FROM subject WHERE subjectCode = ?', [code]);
        if (existing.length === 0) {
            return res.status(404).json({ 
                success: false, 
                message: `Subjek dengan kod ${code} tidak ditemui.` 
            });
        }

        // --- PADAM DATA ---
        await db.query('DELETE FROM subject WHERE subjectCode = ?', [code]);

        res.status(200).json({
            success: true,
            message: `Subjek dengan kod ${code} berjaya dipadam.`
        });

    } catch (error) {
        console.error("Error deleteSubject:", error);
        
        // Pengendalian ralat Foreign Key (Jika subjek ini sedang digunakan oleh jadual lain seperti 'availability' atau 'teaching_subject')
        if (error.code === 'ER_ROW_IS_REFERENCED_2') {
            return res.status(409).json({ 
                success: false, 
                message: "Subjek tidak boleh dipadam kerana ia sedang digunakan oleh Tutor atau Jadual (Availability)." 
            });
        }

        res.status(500).json({ 
            success: false, 
            message: "Ralat pelayan semasa memadam subjek." 
        });
    }
};