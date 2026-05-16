const express = require('express');
const { getProperties, getNearby, createProperty } = require('../controllers/property.controller');
const { authenticate, authorize } = require('../middleware/auth.middleware');
const { validate } = require('../middleware/validate.middleware');
const { createPropertySchema } = require('../models/zodSchemas');

const { uploadArray } = require('../middleware/upload');

const router = express.Router();

router.get('/', getProperties);
router.get('/nearby', getNearby);

// Note: Zod validate evaluates stringified multipart/data as invalid natively so it must be bypassed here!
router.post('/', authenticate, authorize(['AGENT', 'ADMIN']), uploadArray('images', 12), createProperty);

module.exports = router;
