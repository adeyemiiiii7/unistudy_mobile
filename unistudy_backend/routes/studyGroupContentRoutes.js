/**
 * Study Group Content Routes
 * Routes for managing study sessions and announcements
 */

const express = require('express');
const router = express.Router();
const studyGroupContentController = require('../controllers/studyGroupContentController');
const { auth, authorizeRole } = require('../middleware');
const { upload, handleMulterErrors } = require('../middleware/upload');

// Apply auth middleware to all routes
router.use(auth);
router.use(authorizeRole(['leader']));

// Study Session Routes
router.post('/sessions', studyGroupContentController.createStudySession);
router.get('/sessions/:studyGroupId', studyGroupContentController.getStudySessions);

// Announcement Routes
router.post('/announcements', 
    upload.array('attachments', 5), 
    handleMulterErrors,
    studyGroupContentController.createAnnouncement
);
router.get('/announcements/:studyGroupId', studyGroupContentController.getAnnouncements);
router.put('/announcements/:id/pin', studyGroupContentController.toggleAnnouncementPin);

module.exports = router; 