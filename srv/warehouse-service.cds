using warehouse.stock.lookup as db from '../db/data-model';

service WarehouseService {
    // Entity definitions with CRUD operations
    entity WarehouseMaster as projection on db.WarehouseMaster;
    entity ProductMaster as projection on db.ProductMaster;
    entity WarehousePhysicalStockProducts as projection on db.WarehousePhysicalStockProducts;

    // Read-only views
    entity AggregatedStockView as projection on db.AggregatedStockView;
    entity WarehouseStockSummary as projection on db.WarehouseStockSummary;

    // Custom actions
    action getStockByWarehouse(warehouseID: String) array of db.WarehousePhysicalStockProducts;
    action getStockByProduct(productID: String) array of db.WarehousePhysicalStockProducts;
    
    // Custom function
    function getTotalStock(warehouseID: String, productID: String) Decimal(15, 3);
    
    // Stock management actions
    action updateStockQuantity(
        warehouseID: String, 
        productID: String, 
        storageBin: String, 
        batch: String,
        quantity: Decimal(15, 3),
        movementType: String
    ) returns String;
    
    action transferStock(
        fromWarehouseID: String,
        toWarehouseID: String,
        productID: String,
        quantity: Decimal(15, 3),
        batch: String
    ) returns String;
    
    // Synchronization action
    action syncWithExternalSystem(warehouseID: String) returns String;
}

// Annotations for UI
annotate WarehouseService.WarehouseMaster with @(
    UI: {
        HeaderInfo: {
            TypeName: 'Warehouse',
            TypeNamePlural: 'Warehouses',
            Title: '{warehouseName}'
        },
        Identification: [
            { Value: warehouseID },
            { Value: warehouseName }
        ],
        LineItem: [
            { Value: warehouseID, Label: 'Warehouse ID' },
            { Value: warehouseName, Label: 'Warehouse Name' },
            { Value: warehouseLocation, Label: 'Location' },
            { Value: warehouseType, Label: 'Type' },
            { Value: isActive, Label: 'Active' },
            { Value: capacity, Label: 'Capacity' },
            { Value: currentUtilization, Label: 'Current Utilization' },
            { Value: manager, Label: 'Manager' }
        ],
        FieldGroup: [
            { Value: [warehouseID, warehouseName] },
            { Value: [warehouseLocation, warehouseType] },
            { Value: [capacity, currentUtilization] },
            { Value: [manager, contactEmail] }
        ]
    },
    Capabilities: {
        InsertRestrictions: { Insertable: true },
        UpdateRestrictions: { Updatable: true },
        DeleteRestrictions: { Deletable: false }
    }
);

annotate WarehouseService.ProductMaster with @(
    UI: {
        HeaderInfo: {
            TypeName: 'Product',
            TypeNamePlural: 'Products',
            Title: '{productName}'
        },
        Identification: [
            { Value: productID },
            { Value: productName }
        ],
        LineItem: [
            { Value: productID, Label: 'Product ID' },
            { Value: productName, Label: 'Product Name' },
            { Value: productCategory, Label: 'Category' },
            { Value: productType, Label: 'Type' },
            { Value: unitOfMeasure, Label: 'UoM' },
            { Value: price, Label: 'Price' },
            { Value: isActive, Label: 'Active' },
            { Value: minStockLevel, Label: 'Min Stock' }
        ],
        FieldGroup: [
            { Value: [productID, productName] },
            { Value: [productCategory, productType] },
            { Value: [price, currency] },
            { Value: [minStockLevel, maxStockLevel] }
        ]
    },
    Capabilities: {
        InsertRestrictions: { Insertable: true },
        UpdateRestrictions: { Updatable: true },
        DeleteRestrictions: { Deletable: false }
    }
);

annotate WarehouseService.WarehousePhysicalStockProducts with @(
    UI: {
        HeaderInfo: {
            TypeName: 'Stock Product',
            TypeNamePlural: 'Stock Products',
            Title: '{productID} - {warehouseID}'
        },
        Identification: [
            { Value: warehouseID },
            { Value: productID },
            { Value: storageBin },
            { Value: batch }
        ],
        LineItem: [
            { Value: warehouseID, Label: 'Warehouse' },
            { Value: productID, Label: 'Product' },
            { Value: storageBin, Label: 'Storage Bin' },
            { Value: batch, Label: 'Batch' },
            { Value: quantityUnrestricted, Label: 'Available' },
            { Value: quantityQualityInspection, Label: 'Quality Insp.' },
            { Value: quantityBlocked, Label: 'Blocked' },
            { Value: quantityReserved, Label: 'Reserved' },
            { Value: lastMovementDate, Label: 'Last Movement' },
            { Value: stockStatus, Label: 'Status' }
        ],
        FieldGroup: [
            { Value: [warehouseID, productID] },
            { Value: [storageBin, batch] },
            { Value: [quantityUnrestricted, quantityQualityInspection] },
            { Value: [quantityBlocked, quantityReserved] }
        ]
    },
    Capabilities: {
        InsertRestrictions: { Insertable: true },
        UpdateRestrictions: { Updatable: true },
        DeleteRestrictions: { Deletable: false }
    }
);
