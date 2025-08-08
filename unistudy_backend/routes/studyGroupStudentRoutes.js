/**
 * Study Group Student Routes
 * Routes for students to discover and join study groups
 */

const express = require('express');
const router = express.Router();
const studyGroupStudentController = require('../controllers/studyGroupStudentController');
const { authenticateToken, requireStudent, requireStudentOrLeader } = require('../middleware/auth');

// Apply authentication middleware to all routes
router.use(authenticateToken);

// Routes that both students and leaders can access
router.get('/available-groups', requireStudentOrLeader, studyGroupStudentController.getAvailableStudyGroups);
router.get('/groups', requireStudentOrLeader, studyGroupStudentController.getAllStudyGroupDetails);
router.get('/announcements', requireStudentOrLeader, studyGroupStudentController.getAllStudyGroupAnnouncements);
router.get('/groups/:groupId/announcements', requireStudentOrLeader, studyGroupStudentController.getStudyGroupAnnouncements);
router.get('/groups/:groupId/sessions', requireStudentOrLeader, studyGroupStudentController.getStudyGroupSessions);
router.get('/upcoming-sessions', requireStudentOrLeader, studyGroupStudentController.getAllUpcomingSessions);
router.get('/statistics', requireStudentOrLeader, studyGroupStudentController.getStudentStatistics);
router.get('/profile', requireStudentOrLeader, studyGroupStudentController.getStudentProfile);

// Student-only routes
router.get('/my-groups', requireStudent, studyGroupStudentController.getMyStudyGroups);
router.post('/join', requireStudent, studyGroupStudentController.joinStudyGroup);
router.delete('/leave', requireStudent, studyGroupStudentController.leaveStudyGroup);

module.exports = router; 