const User = require('./User');
const StudyGroup = require('./StudyGroup');
const StudySession = require('./StudySession');
const Announcement = require('./Announcement');
const Course = require('./Course');
const StudyGroupMember = require('./StudyGroupMember');
const CommunityPost = require('./CommunityPost');

// Set up associations
module.exports = function setupAssociations() {
  // We'll skip the User-StudyGroup many-to-many relationship since it's already defined in models/index.js
  // We'll only define associations that aren't already defined elsewhere
  
  // Study session associations
  StudySession.belongsTo(StudyGroup, { foreignKey: 'studyGroupId', as: 'associatedGroup' });
  StudyGroup.hasMany(StudySession, { foreignKey: 'studyGroupId', as: 'sessions' });
  
  // Announcement associations
  Announcement.belongsTo(StudyGroup, { foreignKey: 'studyGroupId', as: 'associatedGroup' });
  StudyGroup.hasMany(Announcement, { foreignKey: 'studyGroupId', as: 'announcements' });
  
  // Note: CommunityPost associations are already defined in the CommunityPost model
  
  console.log('All model associations have been set up.');
}; 