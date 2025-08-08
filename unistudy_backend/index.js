require('dotenv').config();
const express = require('express');
const morgan = require('morgan');
const cors = require('cors');
const app = express();
app.use(express.json());
const sequelize = require('./config/database');
const models = require('./models');
const setupAssociations = require('./models/associations');
const studyGroupLeaderRoutes = require('./routes/studyGroupLeaderRoutes');
const studyGroupStudentRoutes = require('./routes/studyGroupStudentRoutes');
const authRoutes = require('./routes/authRoutes');
const runSeeders = require('./seeders');
const runMigrations = require('./config/runMigrations');

app.use(cors());
app.use(morgan('dev'));

// Routes
app.use('/api/auth', authRoutes);
app.use('/api/study-group-leader', studyGroupLeaderRoutes);
app.use('/api/study-group-student', studyGroupStudentRoutes);

// Sync database and start server
sequelize
  .sync({ 
    alter: false,
    force: false,
    hooks: true,
    indexes: false
  }) 
  .then(async () => {
    console.log('Database connected!');
    
    // Set up model associations
    setupAssociations();
    
    // Run migrations
    await runMigrations();
    
    // Run seeders
    await runSeeders();
    
    // Start server after database sync and seeding
    const PORT = process.env.PORT || 6000;
    app.listen(PORT, () => {
      console.log(`Server is running on port ${PORT}`);
    });
  })
  .catch(err => {
    console.log('Error syncing database:', err);
    // Exit the process if there's a critical error
    if (err.name === 'SequelizeAssociationError') {
      console.error('Critical association error. Please check your model associations.');
      process.exit(1);
    }
  });