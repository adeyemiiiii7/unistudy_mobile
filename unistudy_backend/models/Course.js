const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const { v4: uuidv4 } = require('uuid');

const Course = sequelize.define('Course', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  name: {
    type: DataTypes.STRING,
    allowNull: false,
    unique: true
  },
  department: {
    type: DataTypes.STRING,
    allowNull: false,
    validate: {
      isIn: [[
        'School of Computing and Digital Technology',
        'School of Engineering',
        'School of Built Environment',
        'Birmingham City Business School',
        'School of Law',
        'School of Social Sciences',
        'School of Nursing and Midwifery',
        'School of Education and Social Work'
      ]]
    }
  },
  courseCode: {
    type: DataTypes.STRING,
    allowNull: false,
    unique: true,
    validate: {
      is: /^[A-Z]{3}\d{4}$/ // Format: CMP6213, ENG6210, etc.
    }
  },
  description: {
    type: DataTypes.TEXT
  },
  level: {
    type: DataTypes.INTEGER,
    allowNull: false,
    validate: {
      min: 1,
      max: 4
    }
  }
}, {
  timestamps: true,
  hooks: {
    beforeCreate: (course) => {
      if (!course.id) {
        course.id = uuidv4();
      }
    }
  }
});

module.exports = Course; 