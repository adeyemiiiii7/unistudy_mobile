/**
 * Study Group Leader Controller
 * Handles all operations related to study group management for group leaders
 */

const { StudyGroup, Course, User, StudySession, Announcement } = require('../models');
const { upload, handleMulterErrors } = require('../middleware/upload');
const { v4: uuidv4 } = require('uuid');
const { Op } = require('sequelize');
const sequelize = require('../config/database');
const StudyGroupMember = require('../models/StudyGroupMember');

const studyGroupLeaderController = {
    /**
     * Get available courses for the leader's department
     * @route GET /api/study-group-leader/available-courses
     * @returns {Object} List of courses available/ in the leader's department
     */
    getAvailableCourses: async (req, res) => {
        try {
            const user = await User.findByPk(req.user.id);
            const department = user.getDepartment();

            const courses = await Course.findAll({
                where: { department },
                attributes: ['id', 'courseCode', 'name', 'department']
            });

            res.json({
                success: true,
                data: courses
            });
        } catch (error) {
            console.error('Error fetching available courses:', error);
            res.status(500).json({
                success: false,
                message: 'Error fetching available courses',
                error: error.message
            });
        }
    },

    /**
     * Create a new study group
     * @route POST /api/study-group-leader/create
     * @param {Object} req.body - Study group details
     * @returns {Object} Created study group with course details
     */
    createStudyGroup: async (req, res) => {
        try {
            const { name, courseId, description, maxMembers, semester, academicYear, location, requirements } = req.body;

            // Validate required fields
            if (!name || !courseId || !semester || !academicYear) {
                return res.status(400).json({
                    success: false,
                    message: 'Name, course ID, semester, and academic year are required'
                });
            }

            // Ensure academicYear is a string in the correct format
            const formattedAcademicYear = typeof academicYear === 'number' 
                ? `${academicYear}/${academicYear + 1}` 
                : academicYear;

            // Validate academic year format
            if (!/^\d{4}\/\d{4}$/.test(formattedAcademicYear)) {
                return res.status(400).json({
                    success: false,
                    message: 'Academic year must be in the format "2024/2025"'
                });
            }

            // Check if leader already has an active study group
            const existingGroup = await StudyGroup.findOne({
                where: {
                    leaderId: req.user.id,
                    isArchived: false,
                    semester,
                    academicYear: formattedAcademicYear
                }
            });

            if (existingGroup) {
                return res.status(400).json({
                    success: false,
                    message: 'You already have an active study group for this semester. Please archive your current group before creating a new one.'
                });
            }

            // Create study group
            const studyGroup = await StudyGroup.create({
                id: uuidv4(),
                name,
                courseId,
                description,
                maxMembers,
                semester,
                academicYear: formattedAcademicYear,
                location,
                requirements,
                leaderId: req.user.id,
                isArchived: false
            });

            res.status(201).json({
                success: true,
                message: 'Study group created successfully',
                data: studyGroup
            });
        } catch (error) {
            console.error('Error creating study group:', error);
            res.status(500).json({
                success: false,
                message: 'Error creating study group',
                error: error.message
            });
        }
    },

    /**
     * Get all study groups for the leader
     * @route GET /api/study-group-leader/my-groups
     * @param {Object} req.query - Optional filters for semester, academicYear, and isArchived
     * @returns {Object} List of study groups matching the filters
     */
    getMyStudyGroups: async (req, res) => {
        try {
            const studyGroups = await StudyGroup.findAll({
                where: { leaderId: req.user.id },
                include: [
                    {
                        model: Course,
                        as: 'course',
                        attributes: ['courseCode', 'name']
                    },
                    {
                        model: User,
                        as: 'members',
                        attributes: ['id'],
                        through: { attributes: [] }
                    }
                ],
                order: [['createdAt', 'DESC']]
            });

            // Format the response to include totalStudents
            const formattedGroups = studyGroups.map(group => {
                const plainGroup = group.get({ plain: true });
                return {
                    ...plainGroup,
                    totalStudents: plainGroup.members ? plainGroup.members.length : 0,
                    // Remove members array from response to keep it clean
                    members: undefined
                };
            });

            res.json({
                success: true,
                data: formattedGroups
            });
        } catch (error) {
            console.error('Error fetching study groups:', error);
            res.status(500).json({
                success: false,
                message: 'Error fetching study groups',
                error: error.message
            });
        }
    },

    /**
     * Get details of the leader's active study group
     * @route GET /api/study-group-leader/active-group
     * @returns {Object} Active study group details with course information
     */
    getActiveStudyGroup: async (req, res) => {
        try {
            const studyGroup = await StudyGroup.findOne({
                where: {
                    leaderId: req.user.id,
                    isArchived: false
                },
                include: [
                    {
                        model: Course,
                        as: 'course',
                        attributes: ['courseCode', 'name']
                    }
                ]
            });

            if (!studyGroup) {
                return res.status(404).json({
                    success: false,
                    message: 'No active study group found'
                });
            }

            res.json({
                success: true,
                data: studyGroup
            });
        } catch (error) {
            console.error('Error fetching active study group:', error);
            res.status(500).json({
                success: false,
                message: 'Error fetching active study group',
                error: error.message
            });
        }
    },

    /**
     * Archive a study group
     * @route PUT /api/study-group-leader/archive/:id
     * @param {string} req.params.id - Study group ID to archive
     * @returns {Object} Success message
     */
    archiveStudyGroup: async (req, res) => {
        try {
            const studyGroup = await StudyGroup.findOne({
                where: {
                    id: req.params.id,
                    leaderId: req.user.id
                }
            });

            if (!studyGroup) {
                return res.status(404).json({
                    success: false,
                    message: 'Study group not found'
                });
            }

            await studyGroup.update({ isArchived: true });

            res.json({
                success: true,
                message: 'Study group archived successfully',
                data: studyGroup
            });
        } catch (error) {
            console.error('Error archiving study group:', error);
            res.status(500).json({
                success: false,
                message: 'Error archiving study group',
                error: error.message
            });
        }
    },

    /**
     * Create a new study session
     * @route POST /api/study-group-leader/sessions
     * @param {Object} req.body - Session details
     * @returns {Object} Created session
     */
    createStudySession: async (req, res) => {
        try {
            const { title, description, location, startTime, endTime, isRecurring, recurrencePattern } = req.body;

            // Validate required fields
            if (!title || !startTime || !endTime) {
                return res.status(400).json({
                    success: false,
                    message: 'Title, start time, and end time are required'
                });
            }

            // Find the leader's active study group
            const activeGroup = await StudyGroup.findOne({
                where: {
                    leaderId: req.user.id,
                    isArchived: false
                }
            });

            if (!activeGroup) {
                return res.status(404).json({
                    success: false,
                    message: 'No active study group found. Please create a study group first.'
                });
            }

            // Create study session
            const studySession = await StudySession.create({
                id: uuidv4(),
                studyGroupId: activeGroup.id,
                title,
                description,
                location,
                startTime,
                endTime,
                isRecurring,
                recurrencePattern
            });

            res.status(201).json({
                success: true,
                message: 'Study session created successfully',
                data: studySession
            });
        } catch (error) {
            console.error('Error creating study session:', error);
            res.status(500).json({
                success: false,
                message: 'Error creating study session',
                error: error.message
            });
        }
    },

    /**
     * Get study sessions with flexible filtering
     * @route GET /api/study-group-leader/sessions
     * @param {Object} req.query - Optional filters: upcoming, includeCancelled, includeDetails
     * @returns {Object} List of study sessions based on filters
     */
    getStudySessions: async (req, res) => {
        try {
            const { upcoming, includeCancelled, includeDetails } = req.query;
            let whereClause = {};
            let activeGroup;

            // Find the leader's active study group
            activeGroup = await StudyGroup.findOne({
                where: {
                    leaderId: req.user.id,
                    isArchived: false
                },
                include: includeDetails === 'true' ? [
                    {
                        model: Course,
                        as: 'course',
                        attributes: ['courseCode', 'name']
                    }
                ] : []
            });

            if (!activeGroup) {
                return res.json({
                    success: true,
                    data: []
                });
            }

            whereClause.studyGroupId = activeGroup.id;

            // Filter for upcoming sessions if requested
            if (upcoming === 'true') {
                whereClause.startTime = {
                    [Op.gt]: new Date()
                };
            }

            // Filter out cancelled sessions unless explicitly requested
            if (includeCancelled !== 'true') {
                whereClause.isCancelled = false;
            }

            // Get sessions based on where clause
            const sessions = await StudySession.findAll({
                where: whereClause,
                attributes: [
                    'id',
                    'title',
                    'description',
                    'location',
                    'startTime',
                    'endTime',
                    'isRecurring',
                    'recurrencePattern',
                    'isCancelled',
                    'status',
                    'isCompleted'
                ],
                order: [['startTime', 'ASC']]
            });

            // Format sessions if details requested
            let formattedData = sessions;
            if (includeDetails === 'true' && activeGroup?.course) {
                formattedData = sessions.map(session => {
                    // Determine status intelligently based on multiple factors
                    let displayStatus;
                    if (session.isCancelled) {
                        displayStatus = 'Canceled'; // Use American spelling for consistency
                    } else if (session.isCompleted && session.status) {
                        displayStatus = session.status; // Use recorded status if available
                    } else if (new Date(session.startTime) < new Date()) {
                        displayStatus = session.isCompleted ? 'Held' : 'Missed'; // Assume missed if past but not marked as complete
                    } else {
                        displayStatus = 'Upcoming';
                    }
                    
                    return {
                        id: session.id,
                        title: session.title,
                        description: session.description,
                        courseCode: activeGroup.course.courseCode,
                        courseName: activeGroup.course.name,
                        startTime: session.startTime,
                        endTime: session.endTime,
                        location: session.location,
                        isRecurring: session.isRecurring,
                        recurrencePattern: session.recurrencePattern,
                        isCancelled: session.isCancelled,
                        status: displayStatus
                    };
                });
            }

            res.json({
                success: true,
                data: formattedData
            });
        } catch (error) {
            console.error('Error fetching study sessions:', error);
            res.status(500).json({
                success: false,
                message: 'Error fetching study sessions',
                error: error.message
            });
        }
    },

    /**
     * Get announcements for the leader's active study group
     * @route GET /api/study-group-leader/announcements
     * @returns {Object} List of announcements
     */
    getAnnouncements: async (req, res) => {
        try {
            // Find the leader's active study group
            const activeGroup = await StudyGroup.findOne({
                where: {
                    leaderId: req.user.id,
                    isArchived: false
                },
                include: [{
                    model: Course,
                    as: 'course',
                    attributes: ['id', 'courseCode', 'name', 'department']
                }, {
                    model: User,
                    as: 'leader',
                    attributes: ['id', 'firstName', 'lastName', 'email']
                }, {
                    model: User,
                    as: 'members',
                    attributes: ['id', 'firstName', 'lastName'],
                    through: { attributes: [] }
                }]
            });

            if (!activeGroup) {
                return res.status(404).json({
                    success: false,
                    message: 'No active study group found'
                });
            }

            const announcements = await Announcement.findAll({
                where: { studyGroupId: activeGroup.id },
                order: [
                    ['isPinned', 'DESC'],
                    ['createdAt', 'DESC']
                ]
            });

            // Format the response with detailed study group information
            const formattedAnnouncements = announcements.map(announcement => {
                return {
                    ...announcement.toJSON(),
                    studyGroup: {
                        id: activeGroup.id,
                        name: activeGroup.name,
                        description: activeGroup.description,
                        courseCode: activeGroup.course.courseCode,
                        courseName: activeGroup.course.name,
                        department: activeGroup.course.department,
                        memberCount: activeGroup.members.length,
                        maxMembers: activeGroup.maxMembers,
                        leader: {
                            id: activeGroup.leader.id,
                            name: `${activeGroup.leader.firstName} ${activeGroup.leader.lastName}`,
                            email: activeGroup.leader.email
                        },
                        semester: activeGroup.semester,
                        academicYear: activeGroup.academicYear,
                        location: activeGroup.location
                    }
                };
            });

            res.json({
                success: true,
                data: formattedAnnouncements
            });
        } catch (error) {
            console.error('Error fetching announcements:', error);
            res.status(500).json({
                success: false,
                message: 'Error fetching announcements',
                error: error.message
            });
        }
    },

    /**
     * Create a new announcement with optional file attachments for the active study group
     * @route POST /api/study-group-leader/announcements
     * @returns {Object} Created announcement
     */
    createAnnouncement: async (req, res) => {
        try {
            const { title, content, isPinned } = req.body;

            // Validate required fields
            if (!title || !content) {
                return res.status(400).json({
                    success: false,
                    message: 'Title and content are required'
                });
            }

            // Find the leader's active study group
            const activeGroup = await StudyGroup.findOne({
                where: {
                    leaderId: req.user.id,
                    isArchived: false
                }
            });

            if (!activeGroup) {
                return res.status(404).json({
                    success: false,
                    message: 'No active study group found'
                });
            }

            // Process file attachments if any (optional)
            const attachments = req.files && req.files.length > 0 
                ? req.files.map(file => ({
                    filename: file.originalname,
                    url: file.path,
                    mimetype: file.mimetype
                })) 
                : [];

            // Create announcement
            const announcement = await Announcement.create({
                id: uuidv4(),
                studyGroupId: activeGroup.id,
                title,
                content,
                isPinned: isPinned || false,
                attachments: attachments
            });

            res.status(201).json({
                success: true,
                message: 'Announcement created successfully',
                data: announcement
            });
        } catch (error) {
            console.error('Error creating announcement:', error);
            res.status(500).json({
                success: false,
                message: 'Error creating announcement',
                error: error.message
            });
        }
    },

    /**
     * Toggle pin status of an announcement
     * @route PUT /api/study-group-leader/announcements/:id/pin
     * @returns {Object} Updated announcement
     */
    toggleAnnouncementPin: async (req, res) => {
        try {
            // Find announcement that belongs to the leader's active group
            const announcement = await Announcement.findOne({
                where: {
                    id: req.params.id
                },
                include: [
                    {
                        model: StudyGroup,
                        where: {
                            leaderId: req.user.id
                        },
                        attributes: []
                    }
                ]
            });

            if (!announcement) {
                return res.status(404).json({
                    success: false,
                    message: 'Announcement not found or you do not have permission to modify it'
                });
            }

            await announcement.update({
                isPinned: !announcement.isPinned
            });

            res.json({
                success: true,
                message: 'Announcement pin status updated successfully',
                data: announcement
            });
        } catch (error) {
            console.error('Error toggling announcement pin:', error);
            res.status(500).json({
                success: false,
                message: 'Error toggling announcement pin',
                error: error.message
            });
        }
    },

    /**
     * Get leader statistics
     * @route GET /api/study-group-leader/statistics
     * @returns {Object} Leader statistics including total groups, students, and upcoming sessions
     */
    getLeaderStatistics: async (req, res) => {
        try {
            // Get active study group
            const activeGroup = await StudyGroup.findOne({
                where: {
                    leaderId: req.user.id,
                    isArchived: false
                },
                include: [
                    {
                        model: User,
                        as: 'members',
                        attributes: ['id'],
                        through: { attributes: [] }
                    }
                ]
            });

            // Get student count from the StudyGroupMember table directly if needed
            let totalStudents = 0;
            if (activeGroup) {
                const memberCount = await sequelize.models.StudyGroupMember.count({
                    where: {
                        studyGroupId: activeGroup.id
                    }
                });
                totalStudents = memberCount;
            }

            // Get upcoming sessions count
            let upcomingSessions = 0;
            if (activeGroup) {
                upcomingSessions = await StudySession.count({
                    where: {
                        studyGroupId: activeGroup.id,
                        startTime: {
                            [Op.gt]: new Date()
                        }
                    }
                });
            }

            const statistics = {
                totalGroups: activeGroup ? 1 : 0,
                totalStudents: totalStudents,
                upcomingSessions: upcomingSessions
            };

            res.json({
                success: true,
                data: statistics
            });
        } catch (error) {
            console.error('Error fetching leader statistics:', error);
            res.status(500).json({
                success: false,
                message: 'Error fetching leader statistics',
                error: error.message
            });
        }
    },

    /**
     * Record session attendance and status
     * @route PUT /api/study-group-leader/sessions/:id/record
     * @returns {Object} Updated session with attendance record
     */
    recordSessionAttendance: async (req, res) => {
        try {
            const { id } = req.params;
            const { status, attendeeCount, notes } = req.body;

            // Validate required fields
            if (!status || attendeeCount === undefined) {
                return res.status(400).json({
                    success: false,
                    message: 'Status and attendee count are required'
                });
            }

            // Validate status value
            if (!['Held', 'Canceled', 'Missed'].includes(status)) {
                return res.status(400).json({
                    success: false,
                    message: 'Status must be one of: Held, Canceled, Missed'
                });
            }

            // Find session directly and then check if it belongs to the leader
            const session = await StudySession.findByPk(id);
            
            if (!session) {
                return res.status(404).json({
                    success: false,
                    message: 'Session not found'
                });
            }
            
            // Check if session belongs to a study group led by the user
            const studyGroup = await StudyGroup.findOne({
                where: {
                    id: session.studyGroupId,
                    leaderId: req.user.id
                }
            });
            
            if (!studyGroup) {
                return res.status(403).json({
                    success: false,
                    message: 'You do not have permission to update this session'
                });
            }

            // Update session - also sync isCancelled with status
            await session.update({
                status,
                isCancelled: status === 'Canceled',
                attendeeCount: status === 'Canceled' || status === 'Missed' ? 0 : attendeeCount,
                notes,
                isCompleted: true
            });

            res.json({
                success: true,
                message: 'Session attendance recorded successfully',
                data: session
            });
        } catch (error) {
            console.error('Error recording session attendance:', error);
            res.status(500).json({
                success: false,
                message: 'Error recording session attendance',
                error: error.message
            });
        }
    },

    /**
     * Get session history (past and future sessions)
     * @route GET /api/study-group-leader/session-history
     * @param {Object} req.query - Optional filters: period (past, future, all)
     * @returns {Object} List of sessions based on specified time period
     */
    getSessionHistory: async (req, res) => {
        try {
            // Change default to 'all' to show all sessions regardless of date
            const { period = 'all' } = req.query;
            
            console.log(`Getting session history with period: ${period}`);
            
            // Find the leader's active study group
            const activeGroup = await StudyGroup.findOne({
                where: {
                    leaderId: req.user.id,
                    isArchived: false
                }
            });

            if (!activeGroup) {
                return res.json({
                    success: true,
                    data: []
                });
            }

            // Get course info
            const course = await Course.findByPk(activeGroup.courseId);
            
            // Build where clause based on time period filter
            const whereClause = {
                studyGroupId: activeGroup.id
            };
            
            const now = new Date();
            console.log(`Current time: ${now.toISOString()}`);
            
            if (period === 'past') {
                whereClause.startTime = { [Op.lt]: now };
            } else if (period === 'future') {
                whereClause.startTime = { [Op.gt]: now };
            }
            // If period is 'all', we don't add a time filter
            
            // Get sessions based on filters
            const sessions = await StudySession.findAll({
                where: whereClause,
                attributes: [
                    'id',
                    'title',
                    'location',
                    'startTime',
                    'endTime',
                    'status',
                    'attendeeCount',
                    'notes',
                    'isCompleted',
                    'isCancelled'
                ],
                order: [['startTime', 'DESC']]
            });

            console.log(`Found ${sessions.length} sessions for history.`);
            if (sessions.length > 0) {
                const sampleSession = sessions[0];
                console.log(`Sample session: ID ${sampleSession.id}, Start time ${sampleSession.startTime}`);
            }

            // Format the sessions
            const formattedSessions = sessions.map(session => {
                const startDate = new Date(session.startTime);
                const endDate = new Date(session.endTime);
                
                // Determine status based on session data
                let displayStatus;
                if (session.isCancelled) {
                    displayStatus = 'Canceled';
                } else if (session.isCompleted && session.status) {
                    displayStatus = session.status;
                } else if (startDate < now) {
                    displayStatus = 'Missed'; // Past sessions that aren't completed or canceled
                } else {
                    displayStatus = 'Upcoming'; // Future sessions
                }

                return {
                    id: session.id,
                    title: session.title,
                    courseCode: course ? (course.courseCode || 'Unknown') : 'Unknown',
                    courseName: course ? (course.name || 'Unknown Course') : 'Unknown Course',
                    date: startDate.toLocaleDateString('en-US', { year: 'numeric', month: 'short', day: 'numeric' }),
                    time: `${startDate.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' })} - ${endDate.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' })}`,
                    location: session.location,
                    status: displayStatus,
                    attendeeCount: session.attendeeCount || 0,
                    notes: session.notes || '',
                    completed: session.isCompleted,
                    isPast: startDate < now
                };
            });

            res.json({
                success: true,
                data: formattedSessions
            });
        } catch (error) {
            console.error('Error fetching session history:', error);
            res.status(500).json({
                success: false,
                message: 'Error fetching session history',
                error: error.message
            });
        }
    },

    // Debug utility to manually diagnose session issues - comment out in production
    debug: {
        getDatabaseInfo: async (req, res) => {
            try {
                // Find total session count
                const totalSessions = await StudySession.count();
                
                // Find all study groups
                const studyGroups = await StudyGroup.findAll({
                    include: [
                        {
                            model: Course,
                            as: 'course',
                            attributes: ['courseCode', 'name']
                        }
                    ]
                });
                
                // Find all sessions
                const allSessions = await StudySession.findAll({
                    attributes: ['id', 'studyGroupId', 'title', 'startTime', 'isCompleted', 'isCancelled']
                });
                
                const debugInfo = {
                    environment: process.env.NODE_ENV || 'development',
                    currentTime: new Date().toISOString(),
                    totalGroups: studyGroups.length,
                    totalSessions: totalSessions,
                    groups: studyGroups.map(g => ({
                        id: g.id,
                        name: g.name,
                        courseCode: g.course?.courseCode || 'Unknown',
                        isArchived: g.isArchived
                    })),
                    sessions: allSessions.map(s => ({
                        id: s.id,
                        groupId: s.studyGroupId,
                        title: s.title,
                        startTime: s.startTime,
                        isPastDue: new Date(s.startTime) < new Date(),
                        isCompleted: s.isCompleted,
                        isCancelled: s.isCancelled
                    }))
                };
                
                res.json({
                    success: true,
                    data: debugInfo
                });
            } catch (error) {
                console.error('Error in debug utility:', error);
                res.status(500).json({
                    success: false,
                    message: 'Error in debug utility',
                    error: error.message
                });
            }
        }
    },

    getLeaderProfile: async (req, res) => {
        try {
            const leaderId = req.user.id;

            // Get leader details
            const leader = await User.findByPk(leaderId, {
                attributes: ['id', 'firstName', 'lastName', 'email', 'major', 'currentYear', 'role']
            });

            if (!leader) {
                return res.status(404).json({ message: 'Leader not found' });
            }

            // Get active study group
            const activeGroup = await StudyGroup.findOne({
                where: {
                    leaderId: leaderId,
                    isArchived: false
                },
                include: [{
                    model: Course,
                    as: 'course',
                    attributes: ['courseCode', 'name', 'department']
                }, {
                    model: User,
                    as: 'members',
                    attributes: ['id'],
                    through: { attributes: [] }
                }]
            });

            // Get all study groups (including archived)
            const allGroups = await StudyGroup.findAll({
                where: { leaderId: leaderId },
                include: [{
                    model: Course,
                    as: 'course',
                    attributes: ['courseCode', 'name']
                }]
            });

            // Get groups where the leader is a member
            const joinedGroups = await StudyGroup.findAll({
                include: [{
                    model: User,
                    as: 'members',
                    where: { id: leaderId },
                    attributes: []
                }, {
                    model: Course,
                    as: 'course',
                    attributes: ['courseCode', 'name']
                }, {
                    model: User,
                    as: 'leader',
                    attributes: ['firstName', 'lastName']
                }]
            });

            // Get upcoming sessions count
            let upcomingSessions = 0;
            if (activeGroup) {
                upcomingSessions = await StudySession.count({
                    where: {
                        studyGroupId: activeGroup.id,
                        startTime: { [Op.gt]: new Date() }
                    }
                });
            }

            // Format response
            const profileData = {
                id: leader.id,
                name: `${leader.firstName} ${leader.lastName}`,
                firstName: leader.firstName,
                lastName: leader.lastName,
                email: leader.email,
                department: leader.getDepartment(),
                currentLevel: leader.currentYear,
                role: leader.role,
                activeGroup: activeGroup ? {
                    id: activeGroup.id,
                    name: activeGroup.name,
                    courseCode: activeGroup.course.courseCode,
                    courseName: activeGroup.course.name,
                    memberCount: activeGroup.members.length,
                    maxMembers: activeGroup.maxMembers,
                    upcomingSessions: upcomingSessions
                } : null,
                totalGroups: allGroups.length,
                archivedGroups: allGroups.filter(g => g.isArchived).length,
                groups: allGroups.map(group => ({
                    id: group.id,
                    name: group.name,
                    courseCode: group.course.courseCode,
                    courseName: group.course.name,
                    isArchived: group.isArchived,
                    role: 'leader'
                })),
                joinedGroups: joinedGroups.map(group => ({
                    id: group.id,
                    name: group.name,
                    courseCode: group.course.courseCode,
                    courseName: group.course.name,
                    leader: `${group.leader.firstName} ${group.leader.lastName}`,
                    role: 'member'
                }))
            };

            res.json(profileData);
        } catch (error) {
            console.error('Error fetching leader profile:', error);
            res.status(500).json({ message: 'Error fetching leader profile' });
        }
    },

    /**
     * Get all students in the leader's active study group
     * @route GET /api/study-group-leader/group-members
     * @returns {Object} List of students in the leader's active study group
     */
    getGroupMembers: async (req, res) => {
        try {
            // Find the leader's active study group
            const activeGroup = await StudyGroup.findOne({
                where: {
                    leaderId: req.user.id,
                    isArchived: false
                }
            });

            if (!activeGroup) {
                return res.status(404).json({
                    success: false,
                    message: 'No active study group found'
                });
            }

            // Get all members of the study group
            const members = await StudyGroupMember.findAll({
                where: { studyGroupId: activeGroup.id },
                include: [{
                    model: User,
                    as: 'user',
                    attributes: ['id', 'firstName', 'lastName', 'major', 'currentYear']
                }]
            });

            // Format the response
            const formattedMembers = members.map(member => ({
                id: member.user.id,
                firstName: member.user.firstName,
                lastName: member.user.lastName,
                major: member.user.major,
                year: member.user.currentYear
            }));

            res.json({
                success: true,
                data: formattedMembers
            });
        } catch (error) {
            console.error('Error fetching group members:', error);
            res.status(500).json({
                success: false,
                message: 'Error fetching group members',
                error: error.message
            });
        }
    }
};

module.exports = studyGroupLeaderController; 