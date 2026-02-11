const cds = require('@sap/cds');
const { executeHttpRequest } = require('@sap-cloud-sdk/http-client');

module.exports = cds.service.impl(async function() {
    const { WarehousePhysicalStockProducts, WarehouseMaster, ProductMaster } = this.entities;

    // Custom action: getStockByWarehouse
    this.on('getStockByWarehouse', async (req) => {
        const { warehouseID } = req.data;
        
        if (!warehouseID) {
            return req.reject(400, 'Warehouse ID is required');
        }

        const stock = await SELECT.from(WarehousePhysicalStockProducts)
            .where({ warehouseID: warehouseID })
            .columns('warehouseID', 'productID', 'storageBin', 'batch', 
                    'quantityUnrestricted', 'quantityQualityInspection', 
                    'quantityBlocked', 'quantityReserved', 'quantityInTransfer',
                    'lastMovementDate', 'stockStatus');

        return stock;
    });

    // Custom action: getStockByProduct
    this.on('getStockByProduct', async (req) => {
        const { productID } = req.data;
        
        if (!productID) {
            return req.reject(400, 'Product ID is required');
        }

        const stock = await SELECT.from(WarehousePhysicalStockProducts)
            .where({ productID: productID })
            .columns('warehouseID', 'productID', 'storageBin', 'batch',
                    'quantityUnrestricted', 'quantityQualityInspection',
                    'quantityBlocked', 'quantityReserved', 'quantityInTransfer',
                    'lastMovementDate', 'stockStatus');

        return stock;
    });

    // Custom function: getTotalStock
    this.on('getTotalStock', async (req) => {
        const { warehouseID, productID } = req.data;
        
        if (!warehouseID || !productID) {
            return req.reject(400, 'Both Warehouse ID and Product ID are required');
        }

        const result = await SELECT.one
            .columns('quantityUnrestricted', 'quantityQualityInspection', 
                    'quantityBlocked', 'quantityReserved', 'quantityInTransfer')
            .from(WarehousePhysicalStockProducts)
            .where({ warehouseID: warehouseID, productID: productID });

        if (!result) {
            return 0;
        }

        const totalStock = (result.quantityUnrestricted || 0) + 
                          (result.quantityQualityInspection || 0) + 
                          (result.quantityBlocked || 0) + 
                          (result.quantityReserved || 0) + 
                          (result.quantityInTransfer || 0);

        return totalStock;
    });

    // Stock management action: updateStockQuantity
    this.on('updateStockQuantity', async (req) => {
        const { warehouseID, productID, storageBin, batch, quantity, movementType } = req.data;
        
        // Validate input
        if (!warehouseID || !productID || !storageBin || !batch || !quantity || !movementType) {
            return req.reject(400, 'All fields are required for stock update');
        }

        // Check if stock record exists
        const existingStock = await SELECT.one
            .from(WarehousePhysicalStockProducts)
            .where({ warehouseID, productID, storageBin, batch });

        if (!existingStock) {
            return req.reject(404, 'Stock record not found');
        }

        // Update quantities based on movement type
        let updateData = {
            lastMovementDate: new Date(),
            lastMovementType: movementType
        };

        switch (movementType.toUpperCase()) {
            case 'GR': // Goods Receipt
                updateData.quantityUnrestricted = existingStock.quantityUnrestricted + quantity;
                break;
            case 'GI': // Goods Issue
                if (existingStock.quantityUnrestricted < quantity) {
                    return req.reject(400, 'Insufficient stock available');
                }
                updateData.quantityUnrestricted = existingStock.quantityUnrestricted - quantity;
                break;
            case 'TR': // Transfer
                updateData.quantityInTransfer = existingStock.quantityInTransfer + quantity;
                break;
            default:
                return req.reject(400, 'Invalid movement type');
        }

        await UPDATE(WarehousePhysicalStockProducts)
            .where({ warehouseID, productID, storageBin, batch })
            .set(updateData);

        // Log the movement
        await this.emit('StockMovement', {
            warehouseID,
            productID,
            storageBin,
            batch,
            quantity,
            movementType,
            timestamp: new Date(),
            user: req.user.id
        });

        return `Stock updated successfully. Movement type: ${movementType}, Quantity: ${quantity}`;
    });

    // Stock transfer action
    this.on('transferStock', async (req) => {
        const { fromWarehouseID, toWarehouseID, productID, quantity, batch } = req.data;
        
        // Validate input
        if (!fromWarehouseID || !toWarehouseID || !productID || !quantity || !batch) {
            return req.reject(400, 'All fields are required for stock transfer');
        }

        if (fromWarehouseID === toWarehouseID) {
            return req.reject(400, 'Source and destination warehouses cannot be the same');
        }

        // Check source stock
        const sourceStock = await SELECT.one
            .from(WarehousePhysicalStockProducts)
            .where({ warehouseID: fromWarehouseID, productID, batch })
            .orderBy('quantityUnrestricted desc');

        if (!sourceStock || sourceStock.quantityUnrestricted < quantity) {
            return req.reject(400, 'Insufficient stock in source warehouse');
        }

        // Check or create destination stock
        let destStock = await SELECT.one
            .from(WarehousePhysicalStockProducts)
            .where({ warehouseID: toWarehouseID, productID, storageBin: sourceStock.storageBin, batch });

        if (!destStock) {
            // Create new stock record in destination
            await INSERT.into(WarehousePhysicalStockProducts).entries({
                warehouseID: toWarehouseID,
                productID: productID,
                storageBin: sourceStock.storageBin,
                batch: batch,
                quantityUnrestricted: quantity,
                quantityQualityInspection: 0,
                quantityBlocked: 0,
                quantityReserved: 0,
                quantityInTransfer: 0,
                lastMovementDate: new Date(),
                lastMovementType: 'TR_IN',
                stockStatus: 'Available'
            });
        } else {
            // Update existing destination stock
            await UPDATE(WarehousePhysicalStockProducts)
                .where({ warehouseID: toWarehouseID, productID, storageBin: sourceStock.storageBin, batch })
                .set({
                    quantityUnrestricted: destStock.quantityUnrestricted + quantity,
                    lastMovementDate: new Date(),
                    lastMovementType: 'TR_IN'
                });
        }

        // Update source stock
        await UPDATE(WarehousePhysicalStockProducts)
            .where({ warehouseID: fromWarehouseID, productID, storageBin: sourceStock.storageBin, batch })
            .set({
                quantityUnrestricted: sourceStock.quantityUnrestricted - quantity,
                lastMovementDate: new Date(),
                lastMovementType: 'TR_OUT'
            });

        return `Stock transfer completed: ${quantity} units of ${productID} from ${fromWarehouseID} to ${toWarehouseID}`;
    });

    // External system synchronization
    this.on('syncWithExternalSystem', async (req) => {
        const { warehouseID } = req.data;
        
        if (!warehouseID) {
            return req.reject(400, 'Warehouse ID is required');
        }

        try {
            // Get external service configuration
            const externalService = await cds.connect.to('WarehouseService');
            
            // Simulate external service call
            const externalStock = await SELECT.from(WarehousePhysicalStockProducts)
                .where({ warehouseID: warehouseID });

            // Update last sync date for all records
            await UPDATE(WarehousePhysicalStockProducts)
                .where({ warehouseID: warehouseID })
                .set({ lastSyncDate: new Date() });

            return `Synchronization completed for warehouse ${warehouseID}. Updated ${externalStock.length} records.`;
        } catch (error) {
            console.error('External sync error:', error);
            return req.reject(500, `Synchronization failed: ${error.message}`);
        }
    });

    // Event handlers for audit logging
    this.after(['CREATE', 'UPDATE', 'DELETE'], WarehousePhysicalStockProducts, async (req) => {
        const change = req.data || {};
        const operation = req.event.toLowerCase();
        
        await this.emit('StockAuditLog', {
            entity: 'WarehousePhysicalStockProducts',
            operation: operation,
            data: change,
            timestamp: new Date(),
            user: req.user?.id || 'system'
        });
    });

    // Validation handler
    this.before('CREATE', WarehousePhysicalStockProducts, async (req) => {
        const { warehouseID, productID } = req.data;
        
        // Validate warehouse exists
        const warehouse = await SELECT.one.from(WarehouseMaster).where({ warehouseID });
        if (!warehouse) {
            return req.reject(400, `Warehouse ${warehouseID} does not exist`);
        }

        // Validate product exists
        const product = await SELECT.one.from(ProductMaster).where({ productID });
        if (!product) {
            return req.reject(400, `Product ${productID} does not exist`);
        }

        // Validate quantities
        const quantities = ['quantityUnrestricted', 'quantityQualityInspection', 
                          'quantityBlocked', 'quantityReserved', 'quantityInTransfer'];
        
        for (const qty of quantities) {
            if (req.data[qty] < 0) {
                return req.reject(400, `${qty} cannot be negative`);
            }
        }
    });

    // Define custom events
    this.define('StockMovement', {
        warehouseID: 'String',
        productID: 'String',
        storageBin: 'String',
        batch: 'String',
        quantity: 'Decimal',
        movementType: 'String',
        timestamp: 'DateTime',
        user: 'String'
    });

    this.define('StockAuditLog', {
        entity: 'String',
        operation: 'String',
        data: 'Object',
        timestamp: 'DateTime',
        user: 'String'
    });
});
