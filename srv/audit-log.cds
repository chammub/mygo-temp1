namespace warehouse.stock.lookup.audit;

entity AuditLog {
    key ID: UUID;
    entityName: String(100);
    operation: String(20);
    recordKey: String(255);
    oldData: LargeString;
    newData: LargeString;
    changedFields: LargeString;
    userID: String(100);
    userName: String(255);
    timestamp: DateTime;
    ipAddress: String(45);
    userAgent: String(500);
    warehouseID: String(20);
    productID: String(50);
}

entity StockMovementLog {
    key ID: UUID;
    warehouseID: String(20);
    productID: String(50);
    storageBin: String(30);
    batch: String(50);
    movementType: String(10);
    quantity: Decimal(15, 3);
    fromWarehouseID: String(20);
    toWarehouseID: String(20);
    userID: String(100);
    userName: String(255);
    timestamp: DateTime;
    reason: String(500);
    externalSystemID: String(50);
}

entity UserSessionLog {
    key ID: UUID;
    userID: String(100);
    userName: String(255);
    loginTime: DateTime;
    logoutTime: DateTime;
    sessionDuration: Integer;
    ipAddress: String(45);
    userAgent: String(500);
    warehouseAccess: String(255);
    actionsPerformed: Integer;
}
