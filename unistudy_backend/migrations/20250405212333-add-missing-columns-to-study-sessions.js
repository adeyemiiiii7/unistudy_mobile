'use strict';

/** @type {import('sequelize-cli').Migration} */
module.exports = {
  async up(queryInterface, Sequelize) {
    // Check if columns exist before adding them
    const tableInfo = await queryInterface.describeTable('StudySessions');
    
    const columnsToAdd = [];
    
    if (!tableInfo.title) {
      columnsToAdd.push(
        queryInterface.addColumn('StudySessions', 'title', {
          type: Sequelize.STRING,
          allowNull: false,
          defaultValue: 'Study Session'
        })
      );
    }
    
    if (!tableInfo.isRecurring) {
      columnsToAdd.push(
        queryInterface.addColumn('StudySessions', 'isRecurring', {
          type: Sequelize.BOOLEAN,
          allowNull: false,
          defaultValue: false
        })
      );
    }
    
    if (!tableInfo.recurrencePattern) {
      columnsToAdd.push(
        queryInterface.addColumn('StudySessions', 'recurrencePattern', {
          type: Sequelize.STRING,
          allowNull: true,
          validate: {
            isIn: [['daily', 'weekly', 'biweekly', 'monthly', null]]
          }
        })
      );
    }
    
    if (!tableInfo.isCancelled) {
      columnsToAdd.push(
        queryInterface.addColumn('StudySessions', 'isCancelled', {
          type: Sequelize.BOOLEAN,
          allowNull: false,
          defaultValue: false
        })
      );
    }

    // Execute all column additions
    await Promise.all(columnsToAdd);
  },

  async down(queryInterface, Sequelize) {
    const tableInfo = await queryInterface.describeTable('StudySessions');
    
    const columnsToRemove = [];
    
    if (tableInfo.title) {
      columnsToRemove.push(queryInterface.removeColumn('StudySessions', 'title'));
    }
    
    if (tableInfo.isRecurring) {
      columnsToRemove.push(queryInterface.removeColumn('StudySessions', 'isRecurring'));
    }
    
    if (tableInfo.recurrencePattern) {
      columnsToRemove.push(queryInterface.removeColumn('StudySessions', 'recurrencePattern'));
    }
    
    if (tableInfo.isCancelled) {
      columnsToRemove.push(queryInterface.removeColumn('StudySessions', 'isCancelled'));
    }

    // Execute all column removals
    await Promise.all(columnsToRemove);
  }
};
