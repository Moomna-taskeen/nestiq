const { z } = require('zod');

const registerSchema = z.object({
  body: z.object({
    email: z.string().email(),
    password: z.string().min(6),
    name: z.string().min(2),
    role: z.enum(['BUYER', 'AGENT', 'ADMIN']).optional()
  })
});

const loginSchema = z.object({
  body: z.object({
    email: z.string().email(),
    password: z.string()
  })
});

const createPropertySchema = z.object({
  body: z.object({
    title: z.string().min(4),
    description: z.string().min(10),
    type: z.string(),
    listingType: z.enum(['BUY', 'RENT']),
    price: z.number().positive(),
    bedrooms: z.number().int().nonnegative(),
    bathrooms: z.number().int().nonnegative(),
    areaSqft: z.number().positive(),
    address: z.string(),
    city: z.string(),
    latitude: z.number(),
    longitude: z.number()
  })
});

module.exports = { registerSchema, loginSchema, createPropertySchema };
