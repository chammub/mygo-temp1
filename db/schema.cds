using warehouse.stock.lookup as db from './data-model';

service CatalogService {
    @readonly
    entity WarehouseStockSummary as projection on db.WarehouseStockSummary;
    
    @readonly
    entity AggregatedStockView as projection on db.AggregatedStockView;
}

annotate CatalogService.WarehouseStockSummary with @(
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
            { Value: distinctProducts, Label: 'Products' },
            { Value: totalStockValue, Label: 'Total Stock' },
            { Value: latestMovement, Label: 'Last Movement' }
        ]
    }
);

annotate CatalogService.AggregatedStockView with @(
    UI: {
        HeaderInfo: {
            TypeName: 'Product Stock',
            TypeNamePlural: 'Product Stocks',
            Title: '{productID}'
        },
        Identification: [
            { Value: warehouseID },
            { Value: productID }
        ],
        LineItem: [
            { Value: warehouseID, Label: 'Warehouse ID' },
            { Value: productID, Label: 'Product ID' },
            { Value: totalUnrestricted, Label: 'Available' },
            { Value: totalQualityInspection, Label: 'Quality Inspection' },
            { Value: totalBlocked, Label: 'Blocked' },
            { Value: totalReserved, Label: 'Reserved' },
            { Value: totalInTransfer, Label: 'In Transfer' },
            { Value: lastMovementDate, Label: 'Last Movement' }
        ]
    }
);
