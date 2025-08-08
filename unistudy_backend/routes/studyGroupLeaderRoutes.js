/**
 * Study Group Leader Routes
 * Routes for managing study groups, sessions, and announcements
 */

const express = require('express');
const router = express.Router();
const studyGroupLeaderController = require('../controllers/studyGroupLeaderController');
const { authenticateToken, requireLeader } = require('../middleware/auth');
const { upload, handleMulterErrors } = require('../middleware/upload');

// Apply authentication middleware to all routes
router.use(authenticateToken);
router.use(requireLeader);

/**
 * @route GET /api/study-group-leader/available-courses
 * @description Get list of courses available in the leader's department
 * @access Private (Leader only)
 */
router.get('/available-courses', studyGroupLeaderController.getAvailableCourses);

/**
 * @route POST /api/study-group-leader/create
 * @description Create a new study group
 * @access Private (Leader only)
 */
router.post('/create', studyGroupLeaderController.createStudyGroup);

/**
 * @route GET /api/study-group-leader/my-groups
 * @description Get all study groups created by the leader
 * @access Private (Leader only)
 */
router.get('/my-groups', studyGroupLeaderController.getMyStudyGroups);

/**
 * @route GET /api/study-group-leader/active-group
 * @description Get details of the leader's active study group
 * @access Private (Leader only)
 */
router.get('/active-group', studyGroupLeaderController.getActiveStudyGroup);

/**
 * @route PUT /api/study-group-leader/archive/:id
 * @description Archive a specific study group
 * @access Private (Leader only)
 */
router.put('/archive/:id', studyGroupLeaderController.archiveStudyGroup);

// Study Session Routes
router.post('/sessions', studyGroupLeaderController.createStudySession);
router.get('/sessions', studyGroupLeaderController.getStudySessions);

/**
 * @route PUT /api/study-group-leader/sessions/:id/record
 * @description Record attendance and status for a session
 * @access Private (Leader only)
 */
router.put('/sessions/:id/record', studyGroupLeaderController.recordSessionAttendance);

/**
 * @route GET /api/study-group-leader/session-history
 * @description Get session history with optional period filter
 * @query period - Filter sessions by period: 'past' (default), 'future', or 'all'
 * @access Private (Leader only)
 */
router.get('/session-history', studyGroupLeaderController.getSessionHistory);

// Leader Statistics
router.get('/statistics', studyGroupLeaderController.getLeaderStatistics);

// Leader profile
router.get('/profile', studyGroupLeaderController.getLeaderProfile);

// Announcement Routes
router.post('/announcements', upload.array('attachments', 5), handleMulterErrors, studyGroupLeaderController.createAnnouncement);
router.get('/announcements', studyGroupLeaderController.getAnnouncements);
router.put('/announcements/:id/pin', studyGroupLeaderController.toggleAnnouncementPin);

// Debug route - remove in production
router.get('/debug/info', studyGroupLeaderController.debug.getDatabaseInfo);

/**
 * @route GET /api/study-group-leader/group-members
 * @description Get all students in the leader's active study group
 * @access Private (Leader only)
 */
router.get('/group-members', studyGroupLeaderController.getGroupMembers);

module.exports = router; 