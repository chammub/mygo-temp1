const cds = require('@sap/cds');
const express = require('express');

// Enable CORS for development
if (process.env.NODE_ENV !== 'production') {
    cds.on('bootstrap', (app) => {
        app.use((req, res, next) => {
            res.header('Access-Control-Allow-Origin', '*');
            res.header('Access-Control-Allow-Methods', 'GET,PUT,POST,DELETE,OPTIONS');
            res.header('Access-Control-Allow-Headers', 'Content-Type, Authorization, Content-Length, X-Requested-With');
            next();
        });
    });
}

// Bootstrap the CAP server
module.exports = cds.server;

// Add custom middleware for logging
cds.on('bootstrap', (app) => {
    app.use(express.json());
    
    // Request logging middleware
    app.use((req, res, next) => {
        const start = Date.now();
        
        res.on('finish', () => {
            const duration = Date.now() - start;
            console.log(`${req.method} ${req.path} - ${res.statusCode} (${duration}ms)`);
        });
        
        next();
    });
    
    // Health check endpoint
    app.get('/health', (req, res) => {
        res.json({
            status: 'healthy',
            timestamp: new Date().toISOString(),
            service: 'Warehouse Stock Lookup Service',
            version: '1.0.0'
        });
    });
});

// Add custom error handling
cds.on('error', (err) => {
    console.error('CAP Server Error:', err);
});

// Log successful startup
cds.on('serving', () => {
    console.log('Warehouse Stock Lookup Service is running...');
    console.log('Available endpoints:');
    console.log('  - OData Service: /odata/v4/warehouse-service');
    console.log('  - Catalog Service: /odata/v4/catalog-service');
    console.log('  - Health Check: /health');
});
