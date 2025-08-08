const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const User = require('./User');
const StudyGroup = require('./StudyGroup');
const { v4: uuidv4 } = require('uuid');

const StudyGroupMember = sequelize.define('StudyGroupMember', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  userId: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: User,
      key: 'id'
    }
  },
  studyGroupId: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: StudyGroup,
      key: 'id'
    }
  },
  joinedAt: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW
  }
}, {
  timestamps: true,
  hooks: {
    beforeCreate: async (member) => {
      if (!member.id) {
        member.id = uuidv4();
      }

      // Get the study group and user
      const studyGroup = await StudyGroup.findByPk(member.studyGroupId);
      const user = await User.findByPk(member.userId);

      // Check if user can join more groups
      const canJoin = await user.canJoinMoreGroups(studyGroup.semester, studyGroup.academicYear);
      if (!canJoin) {
        throw new Error('User has reached the maximum number of study groups for this semester');
      }

      // Check if group is full
      const isFull = await studyGroup.isFull();
      if (isFull) {
        throw new Error('Study group is full');
      }

      // Check if group is archived
      if (studyGroup.isArchived) {
        throw new Error('Cannot join an archived study group');
      }
    }
  },
  indexes: [
    {
      unique: true,
      fields: ['userId', 'studyGroupId']
    }
  ]
});

// Define associations
StudyGroupMember.belongsTo(User, {
  foreignKey: 'userId',
  as: 'user'
});

StudyGroupMember.belongsTo(StudyGroup, {
  foreignKey: 'studyGroupId',
  as: 'studyGroup'
});

module.exports = StudyGroupMember; 