const PropertyService = require('../services/property.service');

const { uploadToCloudinary } = require('../utils/cloudinaryUpload');

const getProperties = async (req, res, next) => {
  try {
    const { q, page, limit, ...filters } = req.query;
    const result = await PropertyService.searchProperties(
      q, 
      filters, 
      Number(page) || 1, 
      Number(limit) || 20
    );
    res.status(200).json({ success: true, ...result });
  } catch (error) { next(error); }
};

const getNearby = async (req, res, next) => {
  try {
    const { lat, lng, radius } = req.query;
    if (!lat || !lng) return res.status(400).json({ success: false, message: 'Lat/Lng coordinates bounded require absolute values.' });
    
    const result = await PropertyService.getNearby(Number(lat), Number(lng), Number(radius) || 10);
    res.status(200).json({ success: true, data: result });
  } catch (error) { next(error); }
};

const createProperty = async (req, res, next) => {
  try {
    const propertyData = {
       title: req.body.title,
       description: req.body.description,
       type: req.body.type,
       listingType: req.body.listingType,
       price: Number(req.body.price),
       bedrooms: Number(req.body.bedrooms),
       bathrooms: Number(req.body.bathrooms),
       areaSqft: Number(req.body.areaSqft),
       address: req.body.address,
       city: req.body.city,
       latitude: Number(req.body.latitude),
       longitude: Number(req.body.longitude),
    };

    const newProperty = await PropertyService.createProperty(propertyData, req.user.id);

    if (req.files && req.files.length > 0) {
       const uploadPromises = req.files.map(file => uploadToCloudinary(file.buffer, `nestiq/properties/${newProperty.id}`));
       const uploadedImages = await Promise.all(uploadPromises);
       await PropertyService.attachImages(newProperty.id, uploadedImages);
    }
    
    const finalProp = await PropertyService.getPropertyById(newProperty.id);
    res.status(201).json({ success: true, data: finalProp });
  } catch (error) { next(error); }
};

module.exports = { getProperties, getNearby, createProperty };
