using warehouse.stock.lookup as db from '../db/data-model';

service WarehouseService {
    // Apply security annotations to entities
    @restrict: [{ grant: ['Viewer'], to: 'WarehousePhysicalStockProducts' }]
    @restrict: [{ grant: ['Editor'], to: ['WarehousePhysicalStockProducts'], where: '$user.warehouse = warehouseID' }]
    @restrict: [{ grant: ['Administrator'], to: ['WarehousePhysicalStockProducts', 'WarehouseMaster', 'ProductMaster'] }]
    entity WarehousePhysicalStockProducts as projection on db.WarehousePhysicalStockProducts;

    @restrict: [{ grant: ['Viewer'], to: 'WarehouseMaster' }]
    @restrict: [{ grant: ['Editor'], to: 'WarehouseMaster', where: '$user.warehouse = warehouseID' }]
    @restrict: [{ grant: ['Administrator'], to: 'WarehouseMaster' }]
    entity WarehouseMaster as projection on db.WarehouseMaster;

    @restrict: [{ grant: ['Viewer'], to: 'ProductMaster' }]
    @restrict: [{ grant: ['Editor'], to: 'ProductMaster' }]
    @restrict: [{ grant: ['Administrator'], to: 'ProductMaster' }]
    entity ProductMaster as projection on db.ProductMaster;

    // Read-only views for all authenticated users
    @restrict: [{ grant: ['Viewer'] }]
    entity AggregatedStockView as projection on db.AggregatedStockView;

    @restrict: [{ grant: ['Viewer'] }]
    entity WarehouseStockSummary as projection on db.WarehouseStockSummary;

    // Actions with specific permissions
    @restrict: [{ grant: ['Viewer'] }]
    action getStockByWarehouse(warehouseID: String) array of db.WarehousePhysicalStockProducts;

    @restrict: [{ grant: ['Viewer'] }]
    action getStockByProduct(productID: String) array of db.WarehousePhysicalStockProducts;
    
    @restrict: [{ grant: ['Viewer'] }]
    function getTotalStock(warehouseID: String, productID: String) Decimal(15, 3);
    
    @restrict: [{ grant: ['Editor'] }]
    action updateStockQuantity(
        warehouseID: String, 
        productID: String, 
        storageBin: String, 
        batch: String,
        quantity: Decimal(15, 3),
        movementType: String
    ) returns String;
    
    @restrict: [{ grant: ['Editor'] }]
    action transferStock(
        fromWarehouseID: String,
        toWarehouseID: String,
        productID: String,
        quantity: Decimal(15, 3),
        batch: String
    ) returns String;
    
    @restrict: [{ grant: ['Administrator'] }]
    action syncWithExternalSystem(warehouseID: String) returns String;
}

// Define custom attributes for authorization
annotate WarehouseService.WarehousePhysicalStockProducts with @(restrict: [
    { grant: ['Viewer'], where: '$user.warehouse = warehouseID' },
    { grant: ['Editor'], where: '$user.warehouse = warehouseID' },
    { grant: ['Administrator'] }
]);

annotate WarehouseService.WarehouseMaster with @(restrict: [
    { grant: ['Viewer'] },
    { grant: ['Editor'], where: '$user.warehouse = warehouseID' },
    { grant: ['Administrator'] }
]);

annotate WarehouseService.ProductMaster with @(restrict: [
    { grant: ['Viewer'] },
    { grant: ['Editor'] },
    { grant: ['Administrator'] }
]);
