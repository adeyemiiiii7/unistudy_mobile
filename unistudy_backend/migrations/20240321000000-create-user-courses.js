'use strict';

module.exports = {
  async up(queryInterface, Sequelize) {
    try {
      // Check if table exists
      const tables = await queryInterface.showAllTables();
      if (!tables.includes('UserCourses')) {
        await queryInterface.createTable('UserCourses', {
          id: {
            allowNull: false,
            autoIncrement: true,
            primaryKey: true,
            type: Sequelize.INTEGER
          },
          userId: {
            type: Sequelize.UUID,
            allowNull: false,
            references: {
              model: 'Users',
              key: 'id'
            },
            onUpdate: 'CASCADE',
            onDelete: 'CASCADE'
          },
          courseId: {
            type: Sequelize.UUID,
            allowNull: false,
            references: {
              model: 'Courses',
              key: 'id'
            },
            onUpdate: 'CASCADE',
            onDelete: 'CASCADE'
          },
          createdAt: {
            allowNull: false,
            type: Sequelize.DATE
          },
          updatedAt: {
            allowNull: false,
            type: Sequelize.DATE
          }
        });
      }

      // Check if constraint exists using direct SQL query
      try {
        // Use a direct SQL query to check for the constraint
        const [results] = await queryInterface.sequelize.query(
          `SELECT constraint_name 
           FROM information_schema.table_constraints 
           WHERE table_name = 'UserCourses' 
           AND constraint_name = 'unique_user_course'`
        );
        
        // If no results, the constraint doesn't exist
        if (results.length === 0) {
          await queryInterface.addConstraint('UserCourses', {
            fields: ['userId', 'courseId'],
            type: 'unique',
            name: 'unique_user_course'
          });
        } else {
          console.log('Constraint unique_user_course already exists, skipping...');
        }
      } catch (constraintError) {
        console.error('Error checking for constraint:', constraintError);
        // Don't throw the error, just log it and continue
      }
    } catch (error) {
      console.error('Migration error:', error);
      throw error;
    }
  },

  async down(queryInterface, Sequelize) {
    try {
      // Check if table exists before dropping
      const tables = await queryInterface.showAllTables();
      if (tables.includes('UserCourses')) {
        await queryInterface.dropTable('UserCourses');
      }
    } catch (error) {
      console.error('Migration rollback error:', error);
      throw error;
    }
  }
}; 