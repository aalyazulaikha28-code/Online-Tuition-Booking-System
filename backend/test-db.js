
require('dotenv').config();

const db = require('./config/db');

async function testConnection() {
  try {
    const [rows] = await db.query('SELECT DATABASE() AS database_name');

    console.log('✅ MySQL connected successfully!');
    console.log('Database:', rows[0].database_name);
  } catch (error) {
    console.error('❌ Database connection failed:', error.message);
  } finally {
    await db.end();
  }
}

testConnection();

