require('dotenv').config();
const jsforce = require('jsforce');

async function testConnection() {
  console.log('Testing Salesforce connection...');
  
  const conn = new jsforce.Connection({
    loginUrl: process.env.SF_LOGIN_URL || 'https://login.salesforce.com',
  });

  try {
    await conn.login(
      process.env.SF_USERNAME,
      process.env.SF_PASSWORD + process.env.SF_SECURITY_TOKEN
    );
    
    console.log('✅ Connection successful!');
    console.log('User ID:', conn.userInfo.id);
    console.log('Organization ID:', conn.userInfo.organizationId);
    
    // Test a simple query
    const result = await conn.query('SELECT Id, Name FROM Account LIMIT 5');
    console.log(`Found ${result.totalSize} accounts`);
    
  } catch (error) {
    console.error('❌ Connection failed:', error.message);
  }
}

testConnection();
