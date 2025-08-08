const seedCourses = require('./courses');

const runSeeders = async () => {
  try {
    await seedCourses();
    console.log('All seeders completed successfully');
  } catch (error) {
    console.error('Error running seeders:', error);
  }
};

module.exports = runSeeders; 