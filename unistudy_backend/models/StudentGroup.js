const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const { v4: uuidv4 } = require('uuid');

const StudentGroup = sequelize.define('StudentGroup', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  userId: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: 'Users',
      key: 'id'
    }
  },
  studyGroupId: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: 'StudyGroups',
      key: 'id'
    }
  },
  joinedAt: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW
  },
  status: {
    type: DataTypes.ENUM('active', 'left', 'removed'),
    defaultValue: 'active'
  }
}, {
  timestamps: true,
  hooks: {
    beforeCreate: (studentGroup) => {
      if (!studentGroup.id) {
        studentGroup.id = uuidv4();
      }
    }
  }
});

module.exports = StudentGroup; 