'use strict';

module.exports = {
  up: async (queryInterface, Sequelize) => {
    // Check if columns exist before adding them
    const tableInfo = await queryInterface.describeTable('StudySessions');
    
    // Add status column if it doesn't exist
    if (!tableInfo.status) {
      await queryInterface.addColumn('StudySessions', 'status', {
        type: Sequelize.ENUM('Upcoming', 'Held', 'Canceled', 'Missed'),
        defaultValue: 'Upcoming',
        allowNull: false
      });
    }

    // Add attendeeCount column if it doesn't exist
    if (!tableInfo.attendeeCount) {
      await queryInterface.addColumn('StudySessions', 'attendeeCount', {
        type: Sequelize.INTEGER,
        defaultValue: 0,
        allowNull: false
      });
    }

    // Add notes column if it doesn't exist
    if (!tableInfo.notes) {
      await queryInterface.addColumn('StudySessions', 'notes', {
        type: Sequelize.TEXT,
        allowNull: true
      });
    }

    // Add isCompleted column if it doesn't exist
    if (!tableInfo.isCompleted) {
      await queryInterface.addColumn('StudySessions', 'isCompleted', {
        type: Sequelize.BOOLEAN,
        defaultValue: false,
        allowNull: false
      });
    }
  },

  down: async (queryInterface, Sequelize) => {
    // Try to remove columns, ignoring errors if they don't exist
    try {
      await queryInterface.removeColumn('StudySessions', 'status');
    } catch (error) {
      console.log('Error removing status column: Column may not exist');
    }
    
    try {
      await queryInterface.removeColumn('StudySessions', 'attendeeCount');
    } catch (error) {
      console.log('Error removing attendeeCount column: Column may not exist');
    }
    
    try {
      await queryInterface.removeColumn('StudySessions', 'notes');
    } catch (error) {
      console.log('Error removing notes column: Column may not exist');
    }
    
    try {
      await queryInterface.removeColumn('StudySessions', 'isCompleted');
    } catch (error) {
      console.log('Error removing isCompleted column: Column may not exist');
    }
  }
}; 