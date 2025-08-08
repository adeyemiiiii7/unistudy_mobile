const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const StudyGroup = require('./StudyGroup');
const User = require('./User');
const { v4: uuidv4 } = require('uuid');

const CommunityPost = sequelize.define('CommunityPost', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  studyGroupId: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: StudyGroup,
      key: 'id'
    }
  },
  userId: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: User,
      key: 'id'
    }
  },
  message: {
    type: DataTypes.TEXT,
    allowNull: false
  }
}, {
  timestamps: true,
  hooks: {
    beforeCreate: (post) => {
      if (!post.id) {
        post.id = uuidv4();
      }
    }
  }
});

// Define associations
CommunityPost.belongsTo(StudyGroup, {
  foreignKey: 'studyGroupId',
  as: 'studyGroup'
});

CommunityPost.belongsTo(User, {
  foreignKey: 'userId',
  as: 'user'
});

module.exports = CommunityPost; 