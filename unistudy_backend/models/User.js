const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const bcrypt = require('bcryptjs');
const { v4: uuidv4 } = require('uuid');

// Define the mapping of majors to departments
const MAJOR_TO_DEPARTMENT = {
  // School of Computing and Digital Technology
  'Computer Science': 'School of Computing and Digital Technology',
  'Software Engineering': 'School of Computing and Digital Technology',
  'Cybersecurity': 'School of Computing and Digital Technology',
  'Artificial Intelligence & Data Science': 'School of Computing and Digital Technology',
  
  // School of Engineering
  'Electrical & Electronics Engineering': 'School of Engineering',
  'Mechanical Engineering': 'School of Engineering',
  'Civil Engineering': 'School of Engineering',
  'Energy & Environmental Engineering': 'School of Engineering',
  
  // School of Built Environment
  'Urban & Regional Planning': 'School of Built Environment',
  'Architecture': 'School of Built Environment',
  'Construction Management': 'School of Built Environment',
  
  // Birmingham City Business School
  'Business Administration': 'Birmingham City Business School',
  'Finance & Accounting': 'Birmingham City Business School',
  'Marketing': 'Birmingham City Business School',
  'Entrepreneurship': 'Birmingham City Business School',
  
  // School of Law
  'Law': 'School of Law',
  
  // School of Social Sciences
  'Sociology': 'School of Social Sciences',
  'Criminology': 'School of Social Sciences',
  'Media & Communications': 'School of Social Sciences',
  'Research & Data Analysis': 'School of Social Sciences',
  
  // School of Nursing and Midwifery
  'Nursing': 'School of Nursing and Midwifery',
  
  // School of Education and Social Work
  'Education': 'School of Education and Social Work'
};

const User = sequelize.define('User', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  firstName: {
    type: DataTypes.STRING,
    allowNull: false,
    validate: {
      notEmpty: true
    }
  },
  lastName: {
    type: DataTypes.STRING,
    allowNull: false,
    validate: {
      notEmpty: true
    }
  },
  email: {
    type: DataTypes.STRING,
    allowNull: false,
    unique: true,
    validate: {
      isEmail: true
    }
  },
  password: {
    type: DataTypes.STRING,
    allowNull: false
  },
  major: {
    type: DataTypes.STRING,
    allowNull: false,
    validate: {
      isIn: [Object.keys(MAJOR_TO_DEPARTMENT)]
    }
  },
  currentYear: {
    type: DataTypes.INTEGER,
    allowNull: false,
    validate: {
      min: 1,
      max: 4
    }
  },
  role: {
    type: DataTypes.ENUM('student', 'leader'),
    allowNull: false,
    defaultValue: 'student'
  },
  isActive: {
    type: DataTypes.BOOLEAN,
    defaultValue: true
  }
}, {
  timestamps: true,
  hooks: {
    beforeCreate: async (user) => {
      if (!user.id) {
        user.id = uuidv4();
      }
      if (user.password) {
        const salt = await bcrypt.genSalt(10);
        user.password = await bcrypt.hash(user.password, salt);
      }
    },
    beforeUpdate: async (user) => {
      if (user.changed('password')) {
        const salt = await bcrypt.genSalt(10);
        user.password = await bcrypt.hash(user.password, salt);
      }
    }
  }
});

// Instance method to compare password
User.prototype.comparePassword = async function(candidatePassword) {
  return await bcrypt.compare(candidatePassword, this.password);
};

// Instance method to check if user can join more study groups
User.prototype.canJoinMoreGroups = async function(semester, academicYear) {
  if (this.role === 'leader') return true; 
  
  const currentMemberships = await this.countStudyGroups({
    where: {
      semester,
      academicYear,
      isArchived: false
    }
  });
  
  return currentMemberships < 9;
};

// Instance method to get user's department
User.prototype.getDepartment = function() {
  return MAJOR_TO_DEPARTMENT[this.major];
};

// Virtual field for full name
User.prototype.getFullName = function() {
  return `${this.firstName} ${this.lastName}`;
};

module.exports = User; 