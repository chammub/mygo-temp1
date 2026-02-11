# API Documentation: Warehouse Stock Lookup Application

This document provides comprehensive API documentation for the Warehouse Stock Lookup Application, including all OData services, custom actions, and authentication requirements.

## 📋 Base URLs

### Local Development
- **OData Service**: `http://localhost:4004/odata/v4/warehouse-service`
- **Catalog Service**: `http://localhost:4004/odata/v4/catalog-service`
- **Health Check**: `http://localhost:4004/health`

### Production (SAP BTP)
- **OData Service**: `https://<your-app-url>/odata/v4/warehouse-service`
- **Catalog Service**: `https://<your-app-url>/odata/v4/catalog-service`
- **Health Check**: `https://<your-app-url>/health`

## 🔐 Authentication

### Authorization Header
All API requests (except health check) require authentication:
```
Authorization: Bearer <JWT_TOKEN>
```

### Required Scopes
- **Viewer**: `$XSAPPNAME.Viewer` - Read access
- **Editor**: `$XSAPPNAME.Editor` - Read/Write access
- **Administrator**: `$XSAPPNAME.Administrator` - Full access

### Example Authentication Flow
```bash
# 1. Get token from XSUAA
curl -X POST https://<auth-server>/oauth/token \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=client_credentials&client_id=<client-id>&client_secret=<client-secret>"

# 2. Use token in API calls
curl -H "Authorization: Bearer <token>" \
  https://<app-url>/odata/v4/warehouse-service/WarehouseMaster
```

## 📊 OData Entities

### WarehouseMaster
Warehouse configuration and management information.

**Endpoint**: `/WarehouseMaster`

**Fields**:
| Field | Type | Description | Required |
|-------|------|-------------|----------|
| warehouseID | String(20) | Unique warehouse identifier | Yes |
| warehouseName | String(100) | Human-readable warehouse name | Yes |
| warehouseLocation | String(200) | Physical location | No |
| warehouseType | String(50) | Type of warehouse | No |
| isActive | Boolean | Active status | No |
| capacity | Decimal(15,2) | Maximum storage capacity | No |
| currentUtilization | Decimal(15,2) | Current utilization | No |
| manager | String(100) | Warehouse manager | No |
| contactEmail | String(100) | Contact email | No |
| contactPhone | String(30) | Contact phone | No |
| timeZone | String(50) | Time zone | No |
| operatingHours | String(100) | Operating hours | No |
| description | String(500) | Description | No |

**Example Request**:
```bash
# Get all warehouses
curl -H "Authorization: Bearer <token>" \
  "https://<app-url>/odata/v4/warehouse-service/WarehouseMaster"

# Get specific warehouse
curl -H "Authorization: Bearer <token>" \
  "https://<app-url>/odata/v4/warehouse-service/WarehouseMaster(warehouseID='WH001')"
```

### ProductMaster
Product information and specifications.

**Endpoint**: `/ProductMaster`

**Fields**:
| Field | Type | Description | Required |
|-------|------|-------------|----------|
| productID | String(50) | Unique product identifier | Yes |
| productName | String(200) | Human-readable product name | Yes |
| productDescription | String(1000) | Product description | No |
| productCategory | String(100) | Product category | No |
| productType | String(50) | Product type | No |
| unitOfMeasure | String(10) | Unit of measure | No |
| weight | Decimal(10,3) | Product weight | No |
| volume | Decimal(10,3) | Product volume | No |
| price | Decimal | Product price | No |
| currency | String(3) | Currency code | No |
| isActive | Boolean | Active status | No |
| minStockLevel | Decimal(15,3) | Minimum stock level | No |
| maxStockLevel | Decimal(15,3) | Maximum stock level | No |
| reorderPoint | Decimal(15,3) | Reorder point | No |
| leadTimeDays | Integer | Lead time in days | No |
| supplier | String(200) | Supplier | No |
| manufacturer | String(200) | Manufacturer | No |
| productGroup | String(50) | Product group | No |
| storageRequirements | String(500) | Storage requirements | No |

**Example Request**:
```bash
# Get all products
curl -H "Authorization: Bearer <token>" \
  "https://<app-url>/odata/v4/warehouse-service/ProductMaster"

# Filter by category
curl -H "Authorization: Bearer <token>" \
  "https://<app-url>/odata/v4/warehouse-service/ProductMaster?$filter=productCategory eq 'Electronics'"
```

### WarehousePhysicalStockProducts
Main entity for stock tracking with composite key.

**Endpoint**: `/WarehousePhysicalStockProducts`

**Composite Key**: `warehouseID`, `productID`, `storageBin`, `batch`

**Fields**:
| Field | Type | Description | Required |
|-------|------|-------------|----------|
| warehouseID | String(20) | Warehouse identifier | Yes |
| productID | String(50) | Product identifier | Yes |
| storageBin | String(30) | Storage bin location | Yes |
| batch | String(50) | Batch number | Yes |
| quantityUnrestricted | Decimal(15,3) | Available quantity | No |
| quantityQualityInspection | Decimal(15,3) | Quality inspection quantity | No |
| quantityBlocked | Decimal(15,3) | Blocked quantity | No |
| quantityReserved | Decimal(15,3) | Reserved quantity | No |
| quantityInTransfer | Decimal(15,3) | In transfer quantity | No |
| lastMovementDate | DateTime | Last movement date | No |
| lastMovementType | String(10) | Last movement type | No |
| expirationDate | Date | Expiration date | No |
| manufacturingDate | Date | Manufacturing date | No |
| storageCondition | String(100) | Storage condition | No |
| stockStatus | String(20) | Stock status | No |
| lastCountDate | Date | Last count date | No |
| countDifference | Decimal(15,3) | Count difference | No |
| externalSystemID | String(50) | External system ID | No |
| lastSyncDate | DateTime | Last sync date | No |

**Example Request**:
```bash
# Get all stock records
curl -H "Authorization: Bearer <token>" \
  "https://<app-url>/odata/v4/warehouse-service/WarehousePhysicalStockProducts"

# Get stock for specific warehouse and product
curl -H "Authorization: Bearer <token>" \
  "https://<app-url>/odata/v4/warehouse-service/WarehousePhysicalStockProducts(warehouseID='WH001',productID='PR001',storageBin='A-01-001',batch='BATCH001')"

# Filter by warehouse
curl -H "Authorization: Bearer <token>" \
  "https://<app-url>/odata/v4/warehouse-service/WarehousePhysicalStockProducts?$filter=warehouseID eq 'WH001'"
```

### AggregatedStockView
Read-only view with aggregated stock quantities.

**Endpoint**: `/AggregatedStockView`

**Fields**:
| Field | Type | Description |
|-------|------|-------------|
| warehouseID | String(20) | Warehouse identifier |
| productID | String(50) | Product identifier |
| totalUnrestricted | Decimal(15,3) | Total available quantity |
| totalQualityInspection | Decimal(15,3) | Total quality inspection quantity |
| totalBlocked | Decimal(15,3) | Total blocked quantity |
| totalReserved | Decimal(15,3) | Total reserved quantity |
| totalInTransfer | Decimal(15,3) | Total in transfer quantity |
| lastMovementDate | DateTime | Last movement date |

### WarehouseStockSummary
Read-only view with warehouse summary information.

**Endpoint**: `/WarehouseStockSummary`

**Fields**:
| Field | Type | Description |
|-------|------|-------------|
| warehouseID | String(20) | Warehouse identifier |
| warehouseName | String(100) | Warehouse name |
| warehouseLocation | String(200) | Warehouse location |
| distinctProducts | Integer | Number of distinct products |
| totalStockValue | Decimal(15,3) | Total stock value |
| latestMovement | DateTime | Latest movement date |

## 🎯 Custom Actions

### getStockByWarehouse
Get all stock records for a specific warehouse.

**Endpoint**: `/getStockByWarehouse`

**Method**: `POST`

**Required Scope**: `Viewer`

**Request Body**:
```json
{
  "warehouseID": "WH001"
}
```

**Response**: Array of `WarehousePhysicalStockProducts`

**Example**:
```bash
curl -X POST \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{"warehouseID": "WH001"}' \
  "https://<app-url>/odata/v4/warehouse-service/getStockByWarehouse"
```

### getStockByProduct
Get all stock records for a specific product.

**Endpoint**: `/getStockByProduct`

**Method**: `POST`

**Required Scope**: `Viewer`

**Request Body**:
```json
{
  "productID": "PR001"
}
```

**Response**: Array of `WarehousePhysicalStockProducts`

**Example**:
```bash
curl -X POST \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{"productID": "PR001"}' \
  "https://<app-url>/odata/v4/warehouse-service/getStockByProduct"
```

### getTotalStock
Get total stock quantity for a specific warehouse and product.

**Endpoint**: `/getTotalStock`

**Method**: `POST`

**Required Scope**: `Viewer`

**Request Body**:
```json
{
  "warehouseID": "WH001",
  "productID": "PR001"
}
```

**Response**: Decimal (total quantity)

**Example**:
```bash
curl -X POST \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{"warehouseID": "WH001", "productID": "PR001"}' \
  "https://<app-url>/odata/v4/warehouse-service/getTotalStock"
```

### updateStockQuantity
Update stock quantities for a specific stock record.

**Endpoint**: `/updateStockQuantity`

**Method**: `POST`

**Required Scope**: `Editor`

**Request Body**:
```json
{
  "warehouseID": "WH001",
  "productID": "PR001",
  "storageBin": "A-01-001",
  "batch": "BATCH001",
  "quantity": 50.000,
  "movementType": "GR"
}
```

**Movement Types**:
- `GR`: Goods Receipt (adds to unrestricted quantity)
- `GI`: Goods Issue (subtracts from unrestricted quantity)
- `TR`: Transfer (adds to in-transfer quantity)

**Response**: String (success message)

**Example**:
```bash
curl -X POST \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "warehouseID": "WH001",
    "productID": "PR001",
    "storageBin": "A-01-001",
    "batch": "BATCH001",
    "quantity": 50.000,
    "movementType": "GR"
  }' \
  "https://<app-url>/odata/v4/warehouse-service/updateStockQuantity"
```

### transferStock
Transfer stock between warehouses.

**Endpoint**: `/transferStock`

**Method**: `POST`

**Required Scope**: `Editor`

**Request Body**:
```json
{
  "fromWarehouseID": "WH001",
  "toWarehouseID": "WH002",
  "productID": "PR001",
  "quantity": 25.000,
  "batch": "BATCH001"
}
```

**Response**: String (success message)

**Example**:
```bash
curl -X POST \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "fromWarehouseID": "WH001",
    "toWarehouseID": "WH002",
    "productID": "PR001",
    "quantity": 25.000,
    "batch": "BATCH001"
  }' \
  "https://<app-url>/odata/v4/warehouse-service/transferStock"
```

### syncWithExternalSystem
Synchronize stock data with external systems.

**Endpoint**: `/syncWithExternalSystem`

**Method**: `POST`

**Required Scope**: `Administrator`

**Request Body**:
```json
{
  "warehouseID": "WH001"
}
```

**Response**: String (sync status message)

**Example**:
```bash
curl -X POST \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{"warehouseID": "WH001"}' \
  "https://<app-url>/odata/v4/warehouse-service/syncWithExternalSystem"
```

## 🔍 Query Examples

### Filtering
```bash
# Filter by warehouse and stock status
curl -H "Authorization: Bearer <token>" \
  "https://<app-url>/odata/v4/warehouse-service/WarehousePhysicalStockProducts?$filter=warehouseID eq 'WH001' and stockStatus eq 'Available'"

# Filter by quantity range
curl -H "Authorization: Bearer <token>" \
  "https://<app-url>/odata/v4/warehouse-service/WarehousePhysicalStockProducts?$filter=quantityUnrestricted gt 100"

# Date filtering
curl -H "Authorization: Bearer <token>" \
  "https://<app-url>/odata/v4/warehouse-service/WarehousePhysicalStockProducts?$filter=lastMovementDate ge 2024-01-01T00:00:00Z"
```

### Ordering
```bash
# Order by quantity descending
curl -H "Authorization: Bearer <token>" \
  "https://<app-url>/odata/v4/warehouse-service/WarehousePhysicalStockProducts?$orderby=quantityUnrestricted desc"

# Multiple ordering
curl -H "Authorization: Bearer <token>" \
  "https://<app-url>/odata/v4/warehouse-service/WarehousePhysicalStockProducts?$orderby=warehouseID asc,productID asc"
```

### Pagination
```bash
# Skip first 10 records, take next 20
curl -H "Authorization: Bearer <token>" \
  "https://<app-url>/odata/v4/warehouse-service/WarehousePhysicalStockProducts?$skip=10&$top=20"
```

### Selecting Fields
```bash
# Select specific fields only
curl -H "Authorization: Bearer <token>" \
  "https://<app-url>/odata/v4/warehouse-service/WarehousePhysicalStockProducts?$select=warehouseID,productID,quantityUnrestricted"
```

### Expanding Associations
```bash
# Expand related entities
curl -H "Authorization: Bearer <token>" \
  "https://<app-url>/odata/v4/warehouse-service/WarehousePhysicalStockProducts?$expand=warehouse,product"
```

## 🚨 Error Handling

### HTTP Status Codes
- `200 OK`: Successful request
- `201 Created`: Resource created successfully
- `400 Bad Request`: Invalid request parameters
- `401 Unauthorized`: Authentication required
- `403 Forbidden`: Insufficient permissions
- `404 Not Found`: Resource not found
- `500 Internal Server Error`: Server error

### Error Response Format
```json
{
  "error": {
    "code": "400",
    "message": "Warehouse ID is required",
    "details": "The warehouseID parameter cannot be empty"
  }
}
```

### Common Error Scenarios
```bash
# Insufficient stock for goods issue
{
  "error": {
    "code": "400",
    "message": "Insufficient stock available",
    "details": "Requested quantity exceeds available stock"
  }
}

# Warehouse not found
{
  "error": {
    "code": "404",
    "message": "Warehouse not found",
    "details": "Warehouse ID 'WH999' does not exist"
  }
}

# Invalid movement type
{
  "error": {
    "code": "400",
    "message": "Invalid movement type",
    "details": "Movement type must be one of: GR, GI, TR"
  }
}
```

## 📝 Batch Operations

### Batch Request Format
```bash
curl -X POST \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: multipart/mixed;boundary=batch_123" \
  -d '
--batch_123
Content-Type: application/http
Content-Transfer-Encoding: binary

GET /odata/v4/warehouse-service/WarehouseMaster HTTP/1.1

--batch_123
Content-Type: application/http
Content-Transfer-Encoding: binary

GET /odata/v4/warehouse-service/ProductMaster HTTP/1.1

--batch_123--
' \
  "https://<app-url>/odata/v4/warehouse-service/$batch"
```

## 🔄 Webhooks and Events

### Stock Movement Event
The application emits events for stock movements that can be consumed by external systems.

**Event Name**: `StockMovement`

**Event Payload**:
```json
{
  "warehouseID": "WH001",
  "productID": "PR001",
  "storageBin": "A-01-001",
  "batch": "BATCH001",
  "quantity": 50.000,
  "movementType": "GR",
  "timestamp": "2024-01-15T10:30:00Z",
  "user": "john.doe@company.com"
}
```

### Audit Log Event
**Event Name**: `StockAuditLog`

**Event Payload**:
```json
{
  "entity": "WarehousePhysicalStockProducts",
  "operation": "update",
  "data": {
    "warehouseID": "WH001",
    "productID": "PR001",
    "quantityUnrestricted": 150.000
  },
  "timestamp": "2024-01-15T10:30:00Z",
  "user": "john.doe@company.com"
}
```

## 🧪 Testing the API

### Postman Collection
Import the following collection into Postman for easy testing:

```json
{
  "info": {
    "name": "Warehouse Stock API",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "variable": [
    {
      "key": "baseUrl",
      "value": "http://localhost:4004/odata/v4/warehouse-service"
    },
    {
      "key": "token",
      "value": ""
    }
  ],
  "item": [
    {
      "name": "Health Check",
      "request": {
        "method": "GET",
        "header": [],
        "url": {
          "raw": "{{baseUrl}}/../health",
          "host": ["{{baseUrl}}"],
          "path": ["..", "health"]
        }
      }
    },
    {
      "name": "Get Warehouses",
      "request": {
        "method": "GET",
        "header": [
          {
            "key": "Authorization",
            "value": "Bearer {{token}}"
          }
        ],
        "url": {
          "raw": "{{baseUrl}}/WarehouseMaster",
          "host": ["{{baseUrl}}"],
          "path": ["WarehouseMaster"]
        }
      }
    }
  ]
}
```

---

For additional API support or questions, please refer to the main documentation or contact the development team.
