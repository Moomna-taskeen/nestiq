const swaggerJSDoc = require('swagger-jsdoc');

const options = {
  definition: {
    openapi: '3.0.0',
    info: {
      title: 'NestIQ Production API',
      version: '1.0.0',
      description: 'Comprehensive backend REST endpoints scaling real estate structures',
    },
    servers: [
      { url: '/api', description: 'Base route' }
    ],
    components: {
      securitySchemes: {
        bearerAuth: {
          type: 'http',
          scheme: 'bearer',
          bearerFormat: 'JWT',
        }
      }
    },
    security: [{ bearerAuth: [] }]
  },
  apis: ['./src/routes/*.routes.js'],
};

const swaggerSpec = swaggerJSDoc(options);
module.exports = { swaggerSpec };
