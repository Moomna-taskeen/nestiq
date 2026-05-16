const { prisma } = require('../lib/prisma');

class PropertyService {
  static async searchProperties(query, filters, page = 1, limit = 20) {
    const skip = (page - 1) * limit;
    let whereClause = { status: 'ACTIVE' };

    if (query) {
      whereClause.OR = [
        { title: { contains: query, mode: 'insensitive' } },
        { description: { contains: query, mode: 'insensitive' } },
        { city: { contains: query, mode: 'insensitive' } }
      ];
    }
    
    if (filters.type) whereClause.type = filters.type;
    if (filters.listingType) whereClause.listingType = filters.listingType;
    if (filters.minPrice || filters.maxPrice) {
      whereClause.price = {};
      if (filters.minPrice) whereClause.price.gte = Number(filters.minPrice);
      if (filters.maxPrice) whereClause.price.lte = Number(filters.maxPrice);
    }
    if (filters.bedrooms && Number(filters.bedrooms) > 0) whereClause.bedrooms = { gte: Number(filters.bedrooms) };

    const data = await prisma.property.findMany({
      where: whereClause,
      include: { images: true, amenities: true, agent: { select: { name: true, avatarUrl: true }} },
      skip,
      take: limit,
      orderBy: { createdAt: 'desc' }
    });

    const total = await prisma.property.count({ where: whereClause });
    return { data, total, page, totalPages: Math.ceil(total / limit) };
  }

  static async getNearby(lat, lng, radiusKm) {
    const nearby = await prisma.$queryRaw`
      SELECT *, 
        (6371 * acos(cos(radians(${lat})) * cos(radians(latitude)) * cos(radians(longitude) - radians(${lng})) + sin(radians(${lat})) * sin(radians(latitude)))) AS distance
      FROM "Property"
      WHERE status = 'ACTIVE' 
        AND (6371 * acos(cos(radians(${lat})) * cos(radians(latitude)) * cos(radians(longitude) - radians(${lng})) + sin(radians(${lat})) * sin(radians(latitude)))) < ${radiusKm}
      ORDER BY distance
      LIMIT 50;
    `;
    return nearby;
  }

  static async createProperty(data, agentId) {
    return await prisma.property.create({
      data: {
        title: data.title,
        description: data.description,
        type: data.type,
        listingType: data.listingType,
        price: data.price,
        bedrooms: data.bedrooms,
        bathrooms: data.bathrooms,
        areaSqft: data.areaSqft,
        address: data.address,
        city: data.city,
        latitude: data.latitude,
        longitude: data.longitude,
        agentId: agentId
      }
    });
  }
  static async attachImages(propertyId, imagesData) {
    const images = imagesData.map(img => ({
      url: img.url,
      publicId: img.publicId,
      propertyId
    }));
    await prisma.propertyImage.createMany({ data: images });
  }

  static async getPropertyById(id) {
    return await prisma.property.findUnique({
      where: { id },
      include: { images: true, amenities: true }
    });
  }
}

module.exports = PropertyService;
