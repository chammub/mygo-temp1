using warehouse.stock.lookup as service from './srv/warehouse-service';

annotate service.WarehousePhysicalStockProducts with @(
    UI: {
        HeaderInfo: {
            TypeName: 'Stock Product',
            TypeNamePlural: 'Stock Products',
            Title: '{productID} - {warehouseID}',
            Description: '{storageBin} - {batch}'
        },
        Identification: [
            { Value: warehouseID, Label: 'Warehouse' },
            { Value: productID, Label: 'Product' },
            { Value: storageBin, Label: 'Storage Bin' },
            { Value: batch, Label: 'Batch' }
        ],
        LineItem: [
            { Value: warehouseID, Label: 'Warehouse', Criticality: #Neutral },
            { Value: productID, Label: 'Product ID' },
            { Value: storageBin, Label: 'Storage Bin' },
            { Value: batch, Label: 'Batch' },
            { Value: quantityUnrestricted, Label: 'Available', Criticality: #Positive },
            { Value: quantityQualityInspection, Label: 'Quality Insp.', Criticality: #Critical },
            { Value: quantityBlocked, Label: 'Blocked', Criticality: #Negative },
            { Value: quantityReserved, Label: 'Reserved', Criticality: #Critical },
            { Value: lastMovementDate, Label: 'Last Movement' },
            { Value: stockStatus, Label: 'Status' }
        ],
        FieldGroup: [
            {
                Title: 'Stock Information',
                Data: [
                    { Value: quantityUnrestricted, Label: 'Available' },
                    { Value: quantityQualityInspection, Label: 'Quality Inspection' },
                    { Value: quantityBlocked, Label: 'Blocked' },
                    { Value: quantityReserved, Label: 'Reserved' },
                    { Value: quantityInTransfer, Label: 'In Transfer' }
                ]
            },
            {
                Title: 'Location Information',
                Data: [
                    { Value: warehouseID, Label: 'Warehouse' },
                    { Value: productID, Label: 'Product' },
                    { Value: storageBin, Label: 'Storage Bin' },
                    { Value: batch, Label: 'Batch' }
                ]
            },
            {
                Title: 'Movement Information',
                Data: [
                    { Value: lastMovementDate, Label: 'Last Movement' },
                    { Value: lastMovementType, Label: 'Movement Type' },
                    { Value: stockStatus, Label: 'Status' }
                ]
            }
        ],
        Facets: [
            {
                Type: #Collection,
                Label: 'Stock Details',
                Facets: [
                    {
                        Type: #Reference,
                        Label: 'Stock Information',
                        Target: '@UI.FieldGroup#StockInformation'
                    },
                    {
                        Type: #Reference,
                        Label: 'Location Information',
                        Target: '@UI.FieldGroup#LocationInformation'
                    }
                ]
            },
            {
                Type: #Collection,
                Label: 'Movement History',
                Facets: [
                    {
                        Type: #Reference,
                        Label: 'Movement Information',
                        Target: '@UI.FieldGroup#MovementInformation'
                    }
                ]
            }
        ],
        SelectionFields: [
            warehouseID,
            productID,
            storageBin,
            batch,
            stockStatus
        ],
        PresentationVariant: {
            SortOrder: [
                { Property: warehouseID, Direction: #asc },
                { Property: productID, Direction: #asc },
                { Property: storageBin, Direction: #asc }
            ],
            Visualizations: [
                { Type: #LineItem }
            ]
        }
    },
    Analytics: {
        Measures: [
            { Property: quantityUnrestricted, Label: 'Available Stock' },
            { Property: quantityQualityInspection, Label: 'Quality Inspection' },
            { Value: quantityBlocked, Label: 'Blocked Stock' },
            { Value: quantityReserved, Label: 'Reserved Stock' }
        ],
        Dimensions: [
            { Property: warehouseID, Label: 'Warehouse' },
            { Property: productID, Label: 'Product' },
            { Property: storageBin, Label: 'Storage Bin' },
            { Property: stockStatus, Label: 'Status' }
        ]
    }
);

annotate service.WarehouseMaster with @(
    UI: {
        HeaderInfo: {
            TypeName: 'Warehouse',
            TypeNamePlural: 'Warehouses',
            Title: '{warehouseName}',
            Description: '{warehouseLocation}'
        },
        Identification: [
            { Value: warehouseID, Label: 'Warehouse ID' },
            { Value: warehouseName, Label: 'Warehouse Name' }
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
            {
                Title: 'Basic Information',
                Data: [
                    { Value: warehouseID, Label: 'Warehouse ID' },
                    { Value: warehouseName, Label: 'Warehouse Name' },
                    { Value: warehouseLocation, Label: 'Location' },
                    { Value: warehouseType, Label: 'Type' }
                ]
            },
            {
                Title: 'Capacity Information',
                Data: [
                    { Value: capacity, Label: 'Total Capacity' },
                    { Value: currentUtilization, Label: 'Current Utilization' }
                ]
            },
            {
                Title: 'Contact Information',
                Data: [
                    { Value: manager, Label: 'Manager' },
                    { Value: contactEmail, Label: 'Email' },
                    { Value: contactPhone, Label: 'Phone' }
                ]
            }
        ]
    }
);

annotate service.ProductMaster with @(
    UI: {
        HeaderInfo: {
            TypeName: 'Product',
            TypeNamePlural: 'Products',
            Title: '{productName}',
            Description: '{productDescription}'
        },
        Identification: [
            { Value: productID, Label: 'Product ID' },
            { Value: productName, Label: 'Product Name' }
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
            {
                Title: 'Basic Information',
                Data: [
                    { Value: productID, Label: 'Product ID' },
                    { Value: productName, Label: 'Product Name' },
                    { Value: productDescription, Label: 'Description' },
                    { Value: productCategory, Label: 'Category' }
                ]
            },
            {
                Title: 'Stock Information',
                Data: [
                    { Value: minStockLevel, Label: 'Min Stock Level' },
                    { Value: maxStockLevel, Label: 'Max Stock Level' },
                    { Value: reorderPoint, Label: 'Reorder Point' },
                    { Value: leadTimeDays, Label: 'Lead Time (Days)' }
                ]
            },
            {
                Title: 'Pricing Information',
                Data: [
                    { Value: price, Label: 'Price' },
                    { Value: currency, Label: 'Currency' }
                ]
            }
        ]
    }
);

// Define value helps
annotate service.WarehousePhysicalStockProducts.warehouseID with @(
    Common: {
        ValueList: {
            CollectionPath: 'WarehouseMaster',
            Parameters: [
                { LocalDataProperty: warehouseID, ValueListProperty: 'warehouseID' }
            ],
            Label: 'Warehouses'
        }
    }
);

annotate service.WarehousePhysicalStockProducts.productID with @(
    Common: {
        ValueList: {
            CollectionPath: 'ProductMaster',
            Parameters: [
                { LocalDataProperty: productID, ValueListProperty: 'productID' }
            ],
            Label: 'Products'
        }
    }
);
