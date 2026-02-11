# Setup Guide: Warehouse Stock Lookup Application

This guide provides detailed step-by-step instructions for setting up and deploying the Warehouse Stock Lookup Application.

## 📋 Prerequisites Checklist

Before starting, ensure you have:

### Development Tools
- [ ] Node.js 18.x or higher installed
- [ ] npm or yarn package manager
- [ ] Git for version control
- [ ] VS Code with SAP extensions (recommended)

### SAP BTP Account
- [ ] SAP BTP Trial or Production account
- [ ] Cloud Foundry org and space created
- [ ] Required service entitlements:
  - SAP HANA Cloud
  - XSUAA
  - Destination Service
  - Connectivity Service

### CLI Tools
- [ ] CF CLI installed and configured
- [ ] MBT (Multi-target Build Tool)
- [ ] SAP CAP Development Kit

## 🚀 Local Development Setup

### 1. Clone the Repository
```bash
git clone <repository-url>
cd warehouse-stock-lookup-application-1
```

### 2. Install Dependencies
```bash
npm install
```

### 3. Environment Configuration
Copy the environment template:
```bash
cp env-template .env
```

Edit `.env` file with your local configuration:
```env
NODE_ENV=development
CDS_REQUIRES_DB_KIND=sqlite
CDS_REQUIRES_DB_CREDENTIALS_URL=:memory:
CDS_REQUIRES_AUTH_KIND=fake
CDS_SERVER_PORT=4004
```

### 4. Start Local Development Server
```bash
# Start with watch mode for hot reloading
npm run watch

# Or start normally
npm start
```

### 5. Verify Local Setup
Open your browser and navigate to:
- **Application**: http://localhost:4004
- **OData Service**: http://localhost:4004/odata/v4/warehouse-service
- **Health Check**: http://localhost:4004/health

## 🏭 SAP BTP Deployment Setup

### 1. Prepare SAP BTP Account

#### Create Required Services
```bash
# Login to Cloud Foundry
cf login -a https://api.cf.eu10.hana.ondemand.com

# Create HANA service instance
cf create-service hana hdi-shared warehouse-stock-hdi

# Create XSUAA service instance
cf create-service xsuaa application warehouse-stock-uaa -c xs-security.json

# Create Destination service instance
cf create-service destination lite warehouse-stock-dest

# Create Connectivity service instance
cf create-service connectivity lite warehouse-stock-connectivity
```

#### Create Service Keys
```bash
# Create service keys for debugging
cf create-service-key warehouse-stock-hdi hdi-key
cf create-service-key warehouse-stock-uaa uaa-key
```

### 2. Configure XSUAA

The `xs-security.json` file is already configured with:
- Three role templates: Viewer, Editor, Administrator
- Appropriate scopes for each role
- OAuth2 configuration

### 3. Build the Application

#### Install Build Tools
```bash
# Install MBT globally
npm install -g mbt

# Or use local installation
npx mbt --help
```

#### Build MTA Archive
```bash
# Clean previous builds
rm -rf mta_archives/

# Build the MTA
npm run build:mta

# Or manually
mbt build -t mta_archives
```

### 4. Deploy to SAP BTP

#### Deploy MTA
```bash
# Deploy the MTA archive
npm run deploy

# Or manually
cf deploy mta_archives/warehouse-stock-lookup-application-1_1.0.0.mtar
```

#### Verify Deployment
```bash
# Check application status
cf apps

# Check service instances
cf services

# Check application logs
cf logs warehouse-stock-srv --recent
```

## 🔧 Configuration

### 1. Database Configuration

#### Local Development (SQLite)
The application uses SQLite for local development automatically.

#### Production (SAP HANA)
The MTA configuration automatically creates and configures HANA HDI containers.

### 2. External Service Configuration

#### Destination Setup
1. Navigate to your SAP BTP subaccount
2. Go to "Instances and Subscriptions"
3. Click on "Destination Service"
4. Create new destinations:

**Warehouse Service Destination:**
- Name: `warehouse-service`
- URL: `https://your-warehouse-service.com`
- Authentication: OAuth2ClientCredentials
- Additional Properties:
  - `forwardAuthToken`: true

### 3. Security Configuration

#### Role Assignment
1. Go to your SAP BTP subaccount
2. Navigate to "Security" → "Role Collections"
3. Create role collections:
   - `Warehouse_Stock_Viewers`
   - `Warehouse_Stock_Editors`
   - `Warehouse_Stock_Administrators`
4. Assign appropriate roles to each collection
5. Assign role collections to users

#### User Access
1. Navigate to "Trust Configuration"
2. Add identity providers if needed
3. Assign users to role collections

## 🧪 Testing the Application

### 1. Local Testing

#### Test OData Services
```bash
# Test service metadata
curl http://localhost:4004/odata/v4/warehouse-service/$metadata

# Test sample data
curl http://localhost:4004/odata/v4/warehouse-service/WarehouseMaster

# Test custom action
curl -X POST http://localhost:4004/odata/v4/warehouse-service/getStockByWarehouse \
  -H "Content-Type: application/json" \
  -d '{"warehouseID": "WH001"}'
```

#### Test Sample Data
The application includes sample data:
- **Warehouses**: WH001, WH002, WH003
- **Products**: PR001, PR002, PR003
- **Stock Records**: Multiple records with various quantities

### 2. Production Testing

#### Access the Deployed Application
1. Get the application URL from CF CLI:
   ```bash
   cf app warehouse-stock-router
   ```
2. Open the URL in your browser
3. Login with your SAP BTP credentials

#### Test User Roles
1. Test with different user accounts
2. Verify role-based access control
3. Test CRUD operations based on permissions

## 🔍 Troubleshooting

### Common Issues

#### 1. Build Failures
```bash
# Clear node modules and reinstall
rm -rf node_modules package-lock.json
npm install

# Clear build artifacts
rm -rf gen/ .srv/ mta_archives/
```

#### 2. Database Connection Issues
```bash
# Check database service status
cf service warehouse-stock-hdi

# Recreate database service
cf delete-service warehouse-stock-hdi
cf create-service hana hdi-shared warehouse-stock-hdi
```

#### 3. Authentication Issues
```bash
# Check XSUAA configuration
cf service warehouse-stock-uaa

# Recreate XSUAA service
cf delete-service warehouse-stock-uaa
cf create-service xsuaa application warehouse-stock-uaa -c xs-security.json
```

#### 4. Deployment Failures
```bash
# Check deployment logs
cf logs warehouse-stock-srv --recent

# Redeploy application
cf delete warehouse-stock-srv
cf deploy mta_archives/warehouse-stock-lookup-application-1_1.0.0.mtar
```

### Debug Mode

#### Enable Debug Logging
Add to your environment:
```env
CDS_LOG_LEVEL=debug
DEBUG=*
```

#### Database Debugging
```bash
# Connect to HANA database
cf ssh warehouse-stock-db

# Check database schema
hdbsql -i <instance> -u <user> -p <password> -d <database>
```

## 📊 Monitoring and Maintenance

### 1. Application Monitoring

#### Health Checks
- **Local**: http://localhost:4004/health
- **Production**: `https://<app-url>/health`

#### Log Monitoring
```bash
# Real-time logs
cf logs warehouse-stock-srv

# Recent logs
cf logs warehouse-stock-srv --recent

# Application logs
cf logs warehouse-stock-router --recent
```

### 2. Database Maintenance

#### Backup Strategy
- Regular HANA database backups
- Export critical data periodically
- Document backup procedures

#### Performance Monitoring
- Monitor database query performance
- Check HANA system utilization
- Optimize slow queries

### 3. Security Monitoring

#### Audit Logs
- Regular review of audit logs
- Monitor for unauthorized access
- Track data modifications

#### User Management
- Regular review of user access
- Remove inactive accounts
- Update role assignments

## 🚀 CI/CD Integration

### 1. GitHub Actions Example

Create `.github/workflows/deploy.yml`:
```yaml
name: Deploy to SAP BTP

on:
  push:
    branches: [ main ]

jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v2
    
    - name: Setup Node.js
      uses: actions/setup-node@v2
      with:
        node-version: '18'
        
    - name: Install dependencies
      run: npm install
      
    - name: Build application
      run: npm run build
      
    - name: Build MTA
      run: npm run build:mta
      
    - name: Deploy to SAP BTP
      run: |
        cf login -a ${{ secrets.CF_API }} -u ${{ secrets.CF_USER }} -p ${{ secrets.CF_PASSWORD }} -o ${{ secrets.CF_ORG }} -s ${{ secrets.CF_SPACE }}
        cf deploy mta_archives/warehouse-stock-lookup-application-1_1.0.0.mtar
```

### 2. SAP Continuous Integration and Delivery

Configure CI/CD pipeline in SAP BTP:
1. Set up GitHub integration
2. Configure build steps
3. Set up deployment stages
4. Configure approval processes

## 📚 Additional Resources

### Documentation
- [SAP CAP Documentation](https://cap.cloud.sap/docs/)
- [SAP BTP Documentation](https://help.sap.com/viewer/product/SAP_BTP/Cloud)
- [SAP Fiori Elements](https://ui5.sap.com/test-resources/sap/fe/core/)

### Tutorials
- [CAP Getting Started](https://developers.sap.com/tutorials/cp-cpapp.html)
- [Deploy CAP to SAP BTP](https://developers.sap.com/tutorials/cp-cpapp-deploy.html)

### Community
- [SAP Community](https://community.sap.com/)
- [Stack Overflow](https://stackoverflow.com/questions/tagged/sap-cap)
- [GitHub Discussions](https://github.com/SAP-samples/cloud-cap-samples/discussions)

---

For additional support, please contact the development team or create an issue in the project repository.
