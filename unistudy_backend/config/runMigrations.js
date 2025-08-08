const path = require('path');
const fs = require('fs');
const sequelize = require('./database');
const { Sequelize } = require('sequelize');

const runMigrations = async () => {
  console.log('Running migrations...');
  
  const migrationsDir = path.join(__dirname, '..', 'migrations');
  
  // Create Sequelize instance for migrations
  const queryInterface = sequelize.getQueryInterface();
  
  // Get all migration files
  const migrationFiles = fs.readdirSync(migrationsDir)
    .filter(file => file.endsWith('.js'))
    .sort();
  
  for (const file of migrationFiles) {
    try {
      console.log(`Running migration: ${file}`);
      const migration = require(path.join(migrationsDir, file));
      
      await migration.up(queryInterface, Sequelize);
      
      console.log(`Migration ${file} completed successfully`);
    } catch (error) {
      console.error(`Error running migration ${file}:`, error);
      process.exit(1);
    }
  }
  
  console.log('All migrations completed successfully');
};

module.exports = runMigrations; 