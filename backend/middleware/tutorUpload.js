
const multer = require('multer');
const path = require('path');
const fs = require('fs');

const uploadDir = path.join(__dirname, '../uploads/tutor');

if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadDir);
  },

  filename: (req, file, cb) => {
    const uniqueName =
      `${file.fieldname}-${Date.now()}${path.extname(file.originalname)}`;

    cb(null, uniqueName);
  },
});

const fileFilter = (req, file, cb) => {
  if (file.fieldname === 'profileImage') {
    const allowedImages = [
      'image/jpeg',
      'image/png',
      'image/webp',
    ];

    return cb(null, allowedImages.includes(file.mimetype));
  }

  if (file.fieldname === 'transcript') {
    const allowedFiles = [
      'application/pdf',
      'image/jpeg',
      'image/png',
    ];

    return cb(null, allowedFiles.includes(file.mimetype));
  }

  cb(null, false);
};

const tutorUpload = multer({
  storage,
  fileFilter,
  limits: {
    fileSize: 5 * 1024 * 1024,
  },
});

module.exports = tutorUpload;
