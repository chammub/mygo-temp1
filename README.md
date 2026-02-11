# Warehouse Stock Lookup Application - 1

A comprehensive CAP (Cloud Application Programming) application for warehouse stock lookup and management, built with SAP BTP and following enterprise standards.

## 📋 Overview

The Warehouse Stock Lookup Application provides real-time stock quantity tracking across multiple warehouses with product-based stock inquiries, batch and storage bin details, and integration with external SAP warehouse management systems.

## 🏗️ Architecture

### Backend Services
- **CAP Server**: Node.js-based OData v4 services
- **Database**: SAP HANA with HDI containers
- **Authentication**: XSUAA-based security
- **External Integration**: SAP Cloud SDK for service consumption

### Frontend
- **Fiori Elements**: Responsive UI with List Report applications
- **Mobile Responsive**: Optimized for desktop and mobile devices
- **Role-based Access**: Different views for Viewer, Editor, and Administrator roles

### Deployment
- **MTA Architecture**: Multi-target application deployment
- **SAP BTP**: Cloud Foundry runtime
- **CI/CD Ready**: Automated build and deployment pipelines

## 🚀 Features

### Core Functionality
- ✅ Real-time stock quantity tracking
- ✅ Multi-warehouse support
- ✅ Product-based stock inquiries
- ✅ Batch and storage bin management
- ✅ Stock movement tracking
- ✅ External system synchronization

### User Roles
- **Viewer**: Read-only access to stock data
- **Editor**: Can update stock quantities and perform transfers
- **Administrator**: Full administrative access including system configuration

### Integration Points
- SAP S/4HANA Cloud integration
- External warehouse management systems
- Audit logging and compliance
- Real-time data synchronization

## 📦 Project Structure

```
warehouse-stock-lookup-application-1/
├── db/                          # Database layer
│   ├── data-model.cds           # Core data model
│   ├── schema.cds               # Service definitions
│   └── csv/                     # Sample data
├── srv/                         # Service layer
│   ├── warehouse-service.cds    # Main service definition
│   ├── warehouse-service.js     # Service implementation
│   ├── external-service.cds     # External service integration
│   ├── external-service.js      # External service implementation
│   ├── security.cds             # Security configuration
│   ├── auth.js                  # Authentication middleware
│   ├── audit-log.cds            # Audit logging model
│   ├── audit-service.js         # Audit logging service
│   ├── cat-service.cds          # Catalog service
│   └── server.js                # Server configuration
├── router/                      # App router
│   ├── package.json
│   └── xs-app.json
├── app/                         # Fiori frontend (generated)
├── mta.yaml                     # MTA deployment descriptor
├── xs-security.json             # XSUAA security configuration
├── package.json                 # Node.js dependencies
├── .cdsrc.json                  # CAP configuration
├── fiori-config.json            # Fiori configuration
├── app-annotations.cds          # UI annotations
├── i18n.properties              # Internationalization
└── README.md                    # This file
```

## 🛠️ Prerequisites

### Development Environment
- Node.js 18.x or higher
- SAP CAP Development Kit
- SQLite (for local development)
- Git

### SAP BTP Account
- SAP BTP Trial or Production account
- Cloud Foundry space
- Required services: HANA, XSUAA, Destination, Connectivity

### Tools
- SAP Business Application Studio or VS Code with SAP extensions
- CF CLI (Cloud Foundry Command Line Interface)
- MBT (Multi-target Build Tool)

## 🚀 Quick Start

### 1. Clone and Setup
```bash
git clone <repository-url>
cd warehouse-stock-lookup-application-1
npm install
```

### 2. Local Development
```bash
# Start with SQLite database
npm run watch

# Or start with specific profile
cds run --profile hybrid
```

### 3. Access Local Application
- **Backend**: http://localhost:4004
- **OData Service**: http://localhost:4004/odata/v4/warehouse-service
- **Health Check**: http://localhost:4004/health

### 4. Test Sample Data
The application includes sample data for:
- 3 warehouses (WH001, WH002, WH003)
- 3 products (PR001, PR002, PR003)
- Stock records with various quantities and batches

## 🏭 Data Model

### Core Entities

#### WarehouseMaster
Warehouse configuration and management information
- `warehouseID`: Unique warehouse identifier
- `warehouseName`: Human-readable warehouse name
- `warehouseLocation`: Physical location
- `capacity`: Maximum storage capacity
- `currentUtilization`: Current storage utilization

#### ProductMaster
Product information and specifications
- `productID`: Unique product identifier
- `productName`: Human-readable product name
- `productCategory`: Product category
- `price`: Product price with currency
- `minStockLevel`/`maxStockLevel`: Stock level thresholds

#### WarehousePhysicalStockProducts
Main entity for stock tracking
- Composite key: `warehouseID`, `productID`, `storageBin`, `batch`
- Multiple quantity fields for different stock types
- Movement tracking and audit information

### Views
- **AggregatedStockView**: Aggregated stock quantities by warehouse and product
- **WarehouseStockSummary**: High-level warehouse summary information

## 🔐 Security

### Authentication
- XSUAA-based authentication
- JWT token validation
- Role-based access control

### Authorization
- **Viewer**: Read access to all entities
- **Editor**: Read/write access to stock data
- **Administrator**: Full system access

### Audit Logging
- Comprehensive audit trail for all data changes
- Stock movement logging
- User session tracking
- IP address and user agent logging

## 📡 API Endpoints

### OData Services
- **Warehouse Service**: `/odata/v4/warehouse-service`
- **Catalog Service**: `/odata/v4/catalog-service`

### Custom Actions
- `getStockByWarehouse`: Get all stock for a specific warehouse
- `getStockByProduct`: Get all stock for a specific product
- `getTotalStock`: Get total stock quantity
- `updateStockQuantity`: Update stock quantities
- `transferStock`: Transfer stock between warehouses
- `syncWithExternalSystem`: Synchronize with external systems

### Example API Calls

#### Get Stock by Warehouse
```bash
curl -X POST http://localhost:4004/odata/v4/warehouse-service/getStockByWarehouse \
  -H "Content-Type: application/json" \
  -d '{"warehouseID": "WH001"}'
```

#### Get Total Stock
```bash
curl -X POST http://localhost:4004/odata/v4/warehouse-service/getTotalStock \
  -H "Content-Type: application/json" \
  -d '{"warehouseID": "WH001", "productID": "PR001"}'
```

## 🚀 Deployment

### 1. Build Application
```bash
# Build all modules
npm run build

# Build MTA archive
npm run build:mta
```

### 2. Deploy to SAP BTP
```bash
# Login to Cloud Foundry
cf login -a https://api.cf.eu10.hana.ondemand.com

# Deploy MTA
npm run deploy
```

### 3. Configure Destinations
Set up destinations in SAP BTP for:
- External warehouse services
- SAP S/4HANA Cloud APIs
- Integration endpoints

## 🧪 Testing

### Unit Tests
```bash
npm test
```

### Integration Tests
```bash
# Start services
npm run start

# Run integration tests
npm run test:integration
```

### Manual Testing
1. Access the application at the deployed URL
2. Test different user roles and permissions
3. Verify stock movements and transfers
4. Test external system synchronization

## 🔧 Configuration

### Environment Variables
- `NODE_ENV`: Environment (development/production)
- `CDS_REQUIRES_DB_KIND`: Database type (sqlite/hana)
- `CDS_REQUIRES_AUTH_KIND`: Authentication type (fake/xsuaa)
- `CDS_LOG_LEVEL`: Logging level

### Database Configuration
- **Local**: SQLite in-memory database
- **Production**: SAP HANA with HDI containers

### External Services
Configure external service connections in:
- `.cdsrc.json` for local development
- SAP BTP destinations for production

## 📊 Monitoring

### Application Logs
- CAP server logs
- Database operation logs
- Security audit logs
- External service call logs

### Health Checks
- `/health` endpoint for application status
- Database connectivity checks
- External service availability

### Performance Metrics
- API response times
- Database query performance
- Memory and CPU usage

## 🤝 Contributing

### Development Guidelines
1. Follow SAP CAP best practices
2. Implement proper error handling
3. Include comprehensive logging
4. Write unit tests for new features
5. Update documentation

### Code Style
- Use ESLint for code formatting
- Follow JavaScript Standard Style
- Include JSDoc comments for functions
- Use semantic versioning

## 📄 License

This project is licensed under the Apache License 2.0 - see the LICENSE file for details.

## 🆘 Support

### Documentation
- [SAP CAP Documentation](https://cap.cloud.sap/docs/)
- [SAP Fiori Elements](https://ui5.sap.com/test-resources/sap/fe/core/)
- [SAP BTP Documentation](https://help.sap.com/viewer/product/SAP_BTP/Cloud)

### Issues
For bug reports and feature requests, please create an issue in the project repository.

### Contact
- Development Team: dev-team@company.com
- Support Team: support@company.com

## 📈 Roadmap

### Version 1.1 (Planned)
- Advanced analytics and reporting
- Mobile app development
- Enhanced external system integrations
- Performance optimizations

### Version 1.2 (Future)
- AI-powered stock forecasting
- Blockchain integration for traceability
- Advanced workflow automation
- Multi-tenant support

---

**Last Updated**: January 2024
**Version**: 1.0.0
**Maintainer**: Warehouse Stock Development Team
