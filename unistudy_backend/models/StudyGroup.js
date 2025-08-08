const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const Course = require('./Course');
const User = require('./User');
const { v4: uuidv4 } = require('uuid');

const StudyGroup = sequelize.define('StudyGroup', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  name: {
    type: DataTypes.STRING,
    allowNull: false
  },
  courseId: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: Course,
      key: 'id'
    }
  },
  leaderId: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: User,
      key: 'id'
    }
  },
  semester: {
    type: DataTypes.ENUM('Fall', 'Spring', 'Summer'),
    allowNull: false
  },
  academicYear: {
    type: DataTypes.STRING,
    allowNull: false,
    validate: {
      is: /^\d{4}\/\d{4}$/ // Format: 2024/2025
    }
  },
  isArchived: {
    type: DataTypes.BOOLEAN,
    defaultValue: false
  },
  maxMembers: {
    type: DataTypes.INTEGER,
    defaultValue: 100
  },
  description: {
    type: DataTypes.TEXT
  },
  location: {
    type: DataTypes.STRING
  },
  requirements: {
    type: DataTypes.TEXT
  }
}, {
  timestamps: true,
  hooks: {
    beforeCreate: (studyGroup) => {
      if (!studyGroup.id) {
        studyGroup.id = uuidv4();
      }
    }
  }
});

// Class method to archive expired study groups
StudyGroup.archiveExpiredGroups = async function() {
  const now = new Date();
  const currentYear = now.getFullYear();
  const currentMonth = now.getMonth();

  // Determine current semester
  let currentSemester;
  if (currentMonth >= 0 && currentMonth <= 2) currentSemester = 'Spring';
  else if (currentMonth >= 3 && currentMonth <= 5) currentSemester = 'Summer';
  else currentSemester = 'Fall';

  // Archive groups from previous semesters
  await this.update(
    { isArchived: true },
    {
      where: {
        isArchived: false,
        [sequelize.Op.or]: [
          {
            academicYear: {
              [sequelize.Op.lt]: `${currentYear}/${currentYear + 1}`
            }
          },
          {
            academicYear: `${currentYear}/${currentYear + 1}`,
            semester: {
              [sequelize.Op.ne]: currentSemester
            }
          }
        ]
      }
    }
  );
};

// Instance method to check if group is full
StudyGroup.prototype.isFull = async function() {
  const memberCount = await this.countMembers();
  return memberCount >= this.maxMembers;
};

// Define associations
StudyGroup.belongsTo(Course, {
  foreignKey: 'courseId',
  as: 'course'
});

StudyGroup.belongsTo(User, {
  foreignKey: 'leaderId',
  as: 'leader'
});

module.exports = StudyGroup; 