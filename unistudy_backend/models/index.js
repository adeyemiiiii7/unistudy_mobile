const Course = require('./Course');
const User = require('./User');
const StudyGroup = require('./StudyGroup');
const StudyGroupMember = require('./StudyGroupMember');
const StudySession = require('./StudySession');
const CommunityPost = require('./CommunityPost');
const Announcement = require('./Announcement');

// Course associations
Course.hasMany(StudyGroup, {
  foreignKey: 'courseId',
  as: 'studyGroups'
});

// User associations
User.hasMany(StudyGroup, {
  foreignKey: 'leaderId',
  as: 'ledStudyGroups'
});

User.belongsToMany(StudyGroup, {
  through: StudyGroupMember,
  foreignKey: 'userId',
  as: 'studyGroups'
});

// Add the missing association for enrolled courses
User.belongsToMany(Course, {
  through: 'UserCourses',
  foreignKey: 'userId',
  as: 'enrolledCourses'
});

Course.belongsToMany(User, {
  through: 'UserCourses',
  foreignKey: 'courseId',
  as: 'enrolledStudents'
});

// StudyGroup associations
StudyGroup.belongsToMany(User, {
  through: StudyGroupMember,
  foreignKey: 'studyGroupId',
  as: 'members'
});

StudyGroup.hasMany(StudySession, {
  foreignKey: 'studyGroupId',
  as: 'studySessions'
});

StudyGroup.hasMany(CommunityPost, {
  foreignKey: 'studyGroupId',
  as: 'communityPosts'
});

// Note: Announcement associations are defined in associations.js

module.exports = {
  Course,
  User,
  StudyGroup,
  StudyGroupMember,
  StudySession,
  CommunityPost,
  Announcement
}; 