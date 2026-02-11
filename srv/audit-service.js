const cds = require('@sap/cds');

module.exports = cds.service.impl(async function() {
    const { AuditLog, StockMovementLog, UserSessionLog } = this.entities;

    // Log all data changes
    this.after(['CREATE', 'UPDATE', 'DELETE'], '*', async (req) => {
        const operation = req.event.toLowerCase();
        const entityName = req.target.name;
        const userID = req.user?.id || 'system';
        const userName = req.user?.name || 'System';
        const ipAddress = req.headers['x-forwarded-for'] || req.connection.remoteAddress;
        const userAgent = req.headers['user-agent'];

        let recordKey = '';
        let warehouseID = '';
        let productID = '';
        let oldData = null;
        let newData = null;
        let changedFields = '';

        if (req.data) {
            // Extract key fields
            if (req.data.warehouseID) warehouseID = req.data.warehouseID;
            if (req.data.productID) productID = req.data.productID;
            
            // Create record key
            const keyFields = ['warehouseID', 'productID', 'storageBin', 'batch', 'ID'];
            recordKey = keyFields
                .filter(field => req.data[field])
                .map(field => `${field}=${req.data[field]}`)
                .join(',');

            if (operation === 'create') {
                newData = JSON.stringify(req.data);
            } else if (operation === 'update') {
                newData = JSON.stringify(req.data);
                // Get old data for comparison
                try {
                    const oldRecord = await SELECT.one.from(req.target).where(req.data);
                    oldData = JSON.stringify(oldRecord);
                    
                    // Calculate changed fields
                    const changes = [];
                    for (const [key, value] of Object.entries(req.data)) {
                        if (oldRecord[key] !== value) {
                            changes.push(`${key}: ${oldRecord[key]} → ${value}`);
                        }
                    }
                    changedFields = changes.join(', ');
                } catch (error) {
                    console.error('Error getting old record for audit:', error);
                }
            }
        }

        // Create audit log entry
        await INSERT.into(AuditLog).entries({
            entityName: entityName,
            operation: operation,
            recordKey: recordKey,
            oldData: oldData,
            newData: newData,
            changedFields: changedFields,
            userID: userID,
            userName: userName,
            timestamp: new Date(),
            ipAddress: ipAddress,
            userAgent: userAgent,
            warehouseID: warehouseID,
            productID: productID
        });
    });

    // Log stock movements
    this.on('StockMovement', async (req) => {
        const { warehouseID, productID, storageBin, batch, quantity, movementType, user } = req.data;
        
        await INSERT.into(StockMovementLog).entries({
            warehouseID: warehouseID,
            productID: productID,
            storageBin: storageBin,
            batch: batch,
            movementType: movementType,
            quantity: quantity,
            userID: user || req.user?.id || 'system',
            userName: req.user?.name || 'System',
            timestamp: new Date(),
            reason: `Stock movement: ${movementType}`,
            externalSystemID: 'CAP_INTERNAL'
        });
    });

    // Log stock transfers
    this.on('transferStock', async (req) => {
        const { fromWarehouseID, toWarehouseID, productID, quantity, batch } = req.data;
        
        await INSERT.into(StockMovementLog).entries({
            warehouseID: fromWarehouseID,
            productID: productID,
            storageBin: 'TRANSFER',
            batch: batch,
            movementType: 'TR_OUT',
            quantity: quantity,
            fromWarehouseID: fromWarehouseID,
            toWarehouseID: toWarehouseID,
            userID: req.user?.id || 'system',
            userName: req.user?.name || 'System',
            timestamp: new Date(),
            reason: `Stock transfer from ${fromWarehouseID} to ${toWarehouseID}`,
            externalSystemID: 'CAP_INTERNAL'
        });

        await INSERT.into(StockMovementLog).entries({
            warehouseID: toWarehouseID,
            productID: productID,
            storageBin: 'TRANSFER',
            batch: batch,
            movementType: 'TR_IN',
            quantity: quantity,
            fromWarehouseID: fromWarehouseID,
            toWarehouseID: toWarehouseID,
            userID: req.user?.id || 'system',
            userName: req.user?.name || 'System',
            timestamp: new Date(),
            reason: `Stock transfer from ${fromWarehouseID} to ${toWarehouseID}`,
            externalSystemID: 'CAP_INTERNAL'
        });
    });

    // User session logging
    this.on('userLogin', async (req) => {
        const { userID, userName, warehouseAccess } = req.data;
        const ipAddress = req.headers['x-forwarded-for'] || req.connection.remoteAddress;
        const userAgent = req.headers['user-agent'];

        await INSERT.into(UserSessionLog).entries({
            userID: userID,
            userName: userName,
            loginTime: new Date(),
            ipAddress: ipAddress,
            userAgent: userAgent,
            warehouseAccess: warehouseAccess || '',
            actionsPerformed: 0
        });
    });

    this.on('userLogout', async (req) => {
        const { userID } = req.data;
        
        // Find the active session
        const session = await SELECT.one.from(UserSessionLog)
            .where({ userID: userID, logoutTime: null })
            .orderBy('loginTime desc');

        if (session) {
            const logoutTime = new Date();
            const sessionDuration = Math.floor((logoutTime - session.loginTime) / 1000); // in seconds

            await UPDATE(UserSessionLog)
                .where({ ID: session.ID })
                .set({
                    logoutTime: logoutTime,
                    sessionDuration: sessionDuration
                });
        }
    });

    // Get audit logs (admin only)
    this.on('getAuditLogs', async (req) => {
        const { entityName, fromDate, toDate, userID } = req.data;
        
        let query = SELECT.from(AuditLog);
        
        if (entityName) {
            query = query.where({ entityName: entityName });
        }
        
        if (fromDate) {
            query = query.where('timestamp >=', fromDate);
        }
        
        if (toDate) {
            query = query.where('timestamp <=', toDate);
        }
        
        if (userID) {
            query = query.where({ userID: userID });
        }
        
        query = query.orderBy('timestamp desc').limit(1000);
        
        return await query;
    });

    // Get stock movement logs
    this.on('getStockMovementLogs', async (req) => {
        const { warehouseID, productID, fromDate, toDate, movementType } = req.data;
        
        let query = SELECT.from(StockMovementLog);
        
        if (warehouseID) {
            query = query.where({ warehouseID: warehouseID });
        }
        
        if (productID) {
            query = query.where({ productID: productID });
        }
        
        if (fromDate) {
            query = query.where('timestamp >=', fromDate);
        }
        
        if (toDate) {
            query = query.where('timestamp <=', toDate);
        }
        
        if (movementType) {
            query = query.where({ movementType: movementType });
        }
        
        query = query.orderBy('timestamp desc').limit(1000);
        
        return await query;
    });
});
