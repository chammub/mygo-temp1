namespace warehouse.stock.lookup;

using { Currency, managed } from '@sap/cds/common';

entity WarehouseMaster : managed {
    key warehouseID : String(20);
    warehouseName : String(100);
    warehouseLocation : String(200);
    warehouseType : String(50);
    isActive : Boolean default true;
    capacity : Decimal(15, 2);
    currentUtilization : Decimal(15, 2);
    manager : String(100);
    contactEmail : String(100);
    contactPhone : String(30);
    timeZone : String(50);
    operatingHours : String(100);
    description : String(500);
    
    // Associations
    stockProducts : Composition of many WarehousePhysicalStockProducts 
        on stockProducts.warehouseID = warehouseID;
}

entity ProductMaster : managed {
    key productID : String(50);
    productName : String(200);
    productDescription : String(1000);
    productCategory : String(100);
    productType : String(50);
    unitOfMeasure : String(10);
    weight : Decimal(10, 3);
    volume : Decimal(10, 3);
    price : Currency;
    currency : String(3);
    isActive : Boolean default true;
    minStockLevel : Decimal(15, 3);
    maxStockLevel : Decimal(15, 3);
    reorderPoint : Decimal(15, 3);
    leadTimeDays : Integer;
    supplier : String(200);
    manufacturer : String(200);
    productGroup : String(50);
    storageRequirements : String(500);
    
    // Associations
    stockProducts : Composition of many WarehousePhysicalStockProducts 
        on stockProducts.productID = productID;
}

entity WarehousePhysicalStockProducts : managed {
    key warehouseID : String(20);
    key productID : String(50);
    key storageBin : String(30);
    key batch : String(50);
    
    // Stock quantities
    quantityUnrestricted : Decimal(15, 3);
    quantityQualityInspection : Decimal(15, 3);
    quantityBlocked : Decimal(15, 3);
    quantityReserved : Decimal(15, 3);
    quantityInTransfer : Decimal(15, 3);
    
    // Additional information
    lastMovementDate : DateTime;
    lastMovementType : String(10);
    expirationDate : Date;
    manufacturingDate : Date;
    storageCondition : String(100);
    stockStatus : String(20);
    lastCountDate : Date;
    countDifference : Decimal(15, 3);
    
    // Metadata
    externalSystemID : String(50);
    lastSyncDate : DateTime;
    
    // Associations
    warehouse : Association to WarehouseMaster 
        on warehouse.warehouseID = warehouseID;
    product : Association to ProductMaster 
        on product.productID = productID;
}

// Define view for aggregated stock information
view AggregatedStockView as 
select from WarehousePhysicalStockProducts {
    warehouseID,
    productID,
    sum(quantityUnrestricted) as totalUnrestricted,
    sum(quantityQualityInspection) as totalQualityInspection,
    sum(quantityBlocked) as totalBlocked,
    sum(quantityReserved) as totalReserved,
    sum(quantityInTransfer) as totalInTransfer,
    max(lastMovementDate) as lastMovementDate
} group by warehouseID, productID;

// Define view for warehouse stock summary
view WarehouseStockSummary as 
select from AggregatedStockView inner join WarehouseMaster on AggregatedStockView.warehouseID = WarehouseMaster.warehouseID {
    WarehouseMaster.warehouseID,
    WarehouseMaster.warehouseName,
    WarehouseMaster.warehouseLocation,
    count(productID) as distinctProducts,
    sum(totalUnrestricted) as totalStockValue,
    max(lastMovementDate) as latestMovement
} group by WarehouseMaster.warehouseID, WarehouseMaster.warehouseName, WarehouseMaster.warehouseLocation;
