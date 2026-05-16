const multer = require('multer');

const storage = multer.memoryStorage();
const upload = multer({ storage });

const uploadSingle = (fieldName) => upload.single(fieldName);
const uploadArray = (fieldName, maxCount) => upload.array(fieldName, maxCount);

module.exports = {
  upload,
  uploadSingle,
  uploadArray
};
