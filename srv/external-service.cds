using { WarehouseService as external } from '@sap/cds-common';

service ExternalWarehouseService {
    entity ExternalStockData as projection on external.WarehouseStockData;
    
    action syncExternalStock(warehouseID: String) returns String;
    action getExternalStockMovements(warehouseID: String, fromDate: DateTime) array of external.StockMovement;
}
