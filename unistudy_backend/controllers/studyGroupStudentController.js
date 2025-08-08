/**
 * Study Group Student Controller
 * Handles all operations related to study groups for students
 */

const { StudyGroup, Course, User, StudySession, StudyGroupMember, Announcement } = require('../models');
const { Op } = require('sequelize');
const sequelize = require('../config/database');

const studyGroupStudentController = {
    /**
     * Get available study groups
     * @route GET /api/study-group-student/available
     * @returns {Object} List of available study groups
     */
    getAvailableStudyGroups: async (req, res) => {
        try {
            const userId = req.user.id;
            const userRole = req.user.role;
            
            // Get the IDs of groups the user is already a member of
            const userGroupIds = await StudyGroupMember.findAll({
                where: { userId },
                attributes: ['studyGroupId']
            }).then(members => members.map(m => m.studyGroupId));
            
            // Get all non-archived study groups that the user hasn't joined
            const availableGroups = await StudyGroup.findAll({
                where: {
                    isArchived: false,
                    id: { [Op.notIn]: userGroupIds },
                    ...(userRole === 'leader' ? { leaderId: { [Op.ne]: userId } } : {})
                },
                attributes: [
                    'id', 
                    'name', 
                    'description', 
                    'maxMembers',
                    'location',
                    'semester',
                    'academicYear',
                    'createdAt'
                ],
                include: [{
                    model: Course,
                    as: 'course',
                    attributes: ['id', 'courseCode', 'name', 'department', 'level']
                }, {
                    model: User,
                    as: 'leader',
                    attributes: ['id', 'firstName', 'lastName']
                }, {
                    model: User,
                    as: 'members',
                    attributes: ['id'],
                    through: { attributes: [] }
                }]
            });
            
            // Format response
            const formattedGroups = availableGroups.map(group => ({
                id: group.id,
                name: group.name,
                description: group.description,
                courseCode: group.course.courseCode,
                courseName: group.course.name,
                department: group.course.department,
                level: group.course.level,
                maxMembers: group.maxMembers,
                currentMembers: group.members.length,
                location: group.location,
                semester: group.semester,
                academicYear: group.academicYear,
                leader: {
                    id: group.leader.id,
                    name: `${group.leader.firstName} ${group.leader.lastName}`
                },
                isFull: group.members.length >= group.maxMembers,
                createdAt: group.createdAt
            }));
            
            res.json({
                success: true,
                data: formattedGroups
            });
        } catch (error) {
            console.error('Error fetching available study groups:', error);
            res.status(500).json({
                success: false,
                message: 'Error fetching available study groups',
                error: error.message
            });
        }
    },
    
    /**
     * Get study groups the student has joined
     * @route GET /api/study-group-student/my-groups
     * @returns {Object} List of study groups the student has joined
     */
    getMyStudyGroups: async (req, res) => {
        try {
            const studentId = req.user.id;
            
            // Get only study groups where the student is a member
            const studyGroups = await StudyGroup.findAll({
                include: [{
                    model: User,
                    as: 'members',
                    where: { id: studentId },  // Only include groups where the user is a member
                    attributes: ['id', 'firstName', 'lastName'],
                    through: { attributes: [] }
                }, {
                    model: Course,
                    as: 'course',
                    attributes: ['courseCode', 'name', 'department']
                }, {
                    model: User,
                    as: 'leader',
                    attributes: ['id', 'firstName', 'lastName']
                }],
                order: [['createdAt', 'DESC']]
            });
            
            // Format response
            const formattedGroups = studyGroups.map(group => ({
                id: group.id,
                name: group.name,
                description: group.description,
                courseCode: group.course.courseCode,
                courseName: group.course.name,
                department: group.course.department,
                location: group.location,
                memberCount: group.members.length,
                leader: {
                    id: group.leader.id,
                    name: `${group.leader.firstName} ${group.leader.lastName}`
                },
                createdAt: group.createdAt
            }));
            
            res.json(formattedGroups);
        } catch (error) {
            console.error('Error fetching student study groups:', error);
            res.status(500).json({ message: 'Error fetching study groups' });
        }
    },
    
    /**
     * Join a study group
     * @route POST /api/study-group-student/join
     * @returns {Object} Success message and joined study group details
     */
    joinStudyGroup: async (req, res) => {
        try {
            const { studyGroupId } = req.body;
            const studentId = req.user.id;

            if (!studyGroupId) {
                return res.status(400).json({ error: 'Study group ID is required' });
            }

            // Check if student is already in maximum number of groups
            const currentGroups = await StudyGroup.count({
                include: [{
                    model: User,
                    as: 'members',
                    where: { id: studentId },
                    attributes: []
                }]
            });
            
            if (currentGroups >= 9) {
                return res.status(400).json({ 
                    message: 'You have reached the maximum limit of 9 study groups' 
                });
            }
            
            // Get study group
            const studyGroup = await StudyGroup.findOne({
                where: {
                    id: studyGroupId,
                    isArchived: false
                },
                include: [{
                    model: User,
                    as: 'members',
                    attributes: ['id'],
                    through: { attributes: [] }
                }]
            });
            
            if (!studyGroup) {
                return res.status(404).json({ message: 'Study group not found' });
            }
            
            if (studyGroup.isArchived) {
                return res.status(400).json({ message: 'Cannot join an archived study group' });
            }
            
            // Check if group is full using the isFull method
            const isFull = await studyGroup.isFull();
            if (isFull) {
                return res.status(400).json({ message: 'Study group is full' });
            }
            
            // Check if student is already a member
            if (studyGroup.members.some(member => member.id === studentId)) {
                return res.status(400).json({ message: 'You are already a member of this study group' });
            }
            
            // Add student to group
            await studyGroup.addMember(studentId);
            
            res.json({ 
                message: 'Successfully joined study group',
                group: {
                    id: studyGroup.id,
                    name: studyGroup.name
                }
            });
        } catch (error) {
            console.error('Error joining study group:', error);
            res.status(500).json({ message: 'Error joining study group' });
        }
    },
    
    /**
     * Leave a study group
     * @route DELETE /api/study-group-student/leave
     * @returns {Object} Success message
     */
    leaveStudyGroup: async (req, res) => {
        try {
            const { studyGroupId } = req.body;
            const studentId = req.user.id;

            if (!studyGroupId) {
                return res.status(400).json({ error: 'Study group ID is required' });
            }

            // Get study group
            const studyGroup = await StudyGroup.findOne({
                where: {
                    id: studyGroupId,
                    isArchived: false
                },
                include: [{
                    model: User,
                    as: 'members',
                    where: { id: studentId },
                    attributes: ['id'],
                    through: { attributes: [] }
                }]
            });
            
            if (!studyGroup) {
                return res.status(404).json({ message: 'Study group not found' });
            }
            
            if (studyGroup.members.length === 0) {
                return res.status(400).json({ message: 'You are not a member of this study group' });
            }
            
            // Remove student from group
            await studyGroup.removeMember(studentId);
            
            res.json({ 
                message: 'Successfully left study group',
                group: {
                    id: studyGroup.id,
                    name: studyGroup.name
                }
            });
        } catch (error) {
            console.error('Error leaving study group:', error);
            res.status(500).json({ message: 'Error leaving study group' });
        }
    },
    
    /**
     * Get study group details
     * @route GET /api/study-group-student/groups/:groupId
     * @returns {Object} Study group details
     */
    getStudyGroupDetails: async (req, res) => {
        try {
            const studentId = req.user.id;
            const { groupId } = req.params;
            
            const studyGroup = await StudyGroup.findOne({
                where: { id: groupId },
                include: [{
                    model: Course,
                    as: 'course',
                    attributes: ['courseCode', 'name', 'department']
                }, {
                    model: User,
                    as: 'members',
                    attributes: ['id', 'firstName', 'lastName'],
                    through: { attributes: [] }
                }, {
                    model: User,
                    as: 'leader',
                    attributes: ['id', 'firstName', 'lastName']
                }],
                order: [['createdAt', 'DESC']]
            });
            
            if (!studyGroup) {
                return res.status(404).json({ message: 'Study group not found' });
            }
            
            // Check if student is a member
            const isMember = studyGroup.members.some(member => member.id === studentId);
            if (!isMember) {
                return res.status(403).json({ message: 'You must be a member to view study group details' });
            }
            
            const formattedGroup = {
                id: studyGroup.id,
                name: studyGroup.name,
                description: studyGroup.description,
                courseCode: studyGroup.course.courseCode,
                courseName: studyGroup.course.name,
                department: studyGroup.course.department,
                leader: {
                    id: studyGroup.leader.id,
                    name: `${studyGroup.leader.firstName} ${studyGroup.leader.lastName}`
                },
                members: studyGroup.members.map(member => ({
                    id: member.id,
                    name: `${member.firstName} ${member.lastName}`
                })),
                currentMembers: studyGroup.currentMembers,
                maxMembers: studyGroup.maxMembers,
                meetingFrequency: studyGroup.meetingFrequency,
                meetingTime: studyGroup.meetingTime,
                meetingLocation: studyGroup.meetingLocation,
                createdAt: studyGroup.createdAt
            };
            
            res.json(formattedGroup);
        } catch (error) {
            console.error('Error fetching study group details:', error);
            res.status(500).json({ message: 'Error fetching study group details' });
        }
    },
    
    /**
     * Get upcoming study sessions for a study group
     * @route GET /api/study-group-student/groups/:groupId/sessions
     * @returns {Object} List of upcoming study sessions
     */
    getStudyGroupSessions: async (req, res) => {
        try {
            const userId = req.user.id;
            const { groupId } = req.params;
            
            // Check if the student is a member of this study group
            const membership = await StudyGroupMember.findOne({
                where: {
                    userId,
                    studyGroupId: groupId
                }
            });
            
            if (!membership) {
                return res.status(403).json({
                    success: false,
                    message: 'You are not a member of this study group'
                });
            }
            
            // Get the study group
            const studyGroup = await StudyGroup.findByPk(groupId, {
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
                    message: 'Study group not found'
                });
            }
            
            // Get upcoming study sessions
            const now = new Date();
            const sessions = await StudySession.findAll({
                where: {
                    studyGroupId: groupId,
                    startTime: { [Op.gte]: now },
                    isCancelled: false
                },
                order: [['startTime', 'ASC']]
            });
            
            // Format the sessions
            const formattedSessions = sessions.map(session => {
                const startDate = new Date(session.startTime);
                const endDate = new Date(session.endTime);
                
                return {
                    id: session.id,
                    title: session.title,
                    description: session.description,
                    courseCode: studyGroup.course.courseCode,
                    courseName: studyGroup.course.name,
                    date: startDate.toLocaleDateString('en-US', { year: 'numeric', month: 'short', day: 'numeric' }),
                    time: `${startDate.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' })} - ${endDate.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' })}`,
                    location: session.location,
                    isRecurring: session.isRecurring,
                    recurrencePattern: session.recurrencePattern,
                    status: 'Upcoming'
                };
            });
            
            res.json({
                success: true,
                data: formattedSessions
            });
        } catch (error) {
            console.error('Error fetching study group sessions:', error);
            res.status(500).json({
                success: false,
                message: 'Error fetching study group sessions',
                error: error.message
            });
        }
    },
    
    /**
     * Get announcements for a study group
     * @route GET /api/study-group-student/groups/:groupId/announcements
     * @returns {Object} List of announcements
     */
    getStudyGroupAnnouncements: async (req, res) => {
        try {
            const userId = req.user.id;
            const { groupId } = req.params;
            
            // Check if the student is a member of this study group
            const membership = await StudyGroupMember.findOne({
                where: {
                    userId,
                    studyGroupId: groupId
                }
            });
            
            if (!membership) {
                return res.status(403).json({
                    success: false,
                    message: 'You are not a member of this study group'
                });
            }
            
            // Get announcements for the study group
            const announcements = await Announcement.findAll({
                where: { studyGroupId: groupId },
                order: [
                    ['isPinned', 'DESC'],
                    ['createdAt', 'DESC']
                ]
            });
            
            res.json({
                success: true,
                data: announcements
            });
        } catch (error) {
            console.error('Error fetching study group announcements:', error);
            res.status(500).json({
                success: false,
                message: 'Error fetching study group announcements',
                error: error.message
            });
        }
    },
    
    /**
     * Get student statistics
     * @route GET /api/study-group-student/statistics
     * @returns {Object} Student statistics
     */
    getStudentStatistics: async (req, res) => {
        try {
            const studentId = req.user.id;
            
            // Get total number of study groups
            const totalGroups = await StudyGroup.count({
                include: [{
                    model: User,
                    as: 'members',
                    where: { id: studentId },
                    attributes: []
                }]
            });
            
            // Get upcoming sessions count
            const upcomingSessions = await StudySession.count({
                include: [{
                    model: StudyGroup,
                    as: 'studyGroup',
                    include: [{
                        model: User,
                        as: 'members',
                        where: { id: studentId },
                        attributes: []
                    }]
                }],
                where: {
                    startTime: {
                        [Op.gt]: new Date()
                    },
                    status: 'scheduled'
                }
            });
            
            res.json({
                totalGroups,
                upcomingSessions
            });
        } catch (error) {
            console.error('Error fetching student statistics:', error);
            res.status(500).json({ message: 'Error fetching student statistics' });
        }
    },
    
    getAllUpcomingSessions: async (req, res) => {
        try {
            const studentId = req.user.id;
            
            // Get all study groups the student is a member of
            const studyGroups = await StudyGroup.findAll({
                include: [{
                    model: User,
                    as: 'members',
                    where: { id: studentId },
                    attributes: ['id']
                }]
            });
            
            const groupIds = studyGroups.map(group => group.id);
            
            if (groupIds.length === 0) {
                return res.json([]);
            }
            
            // Get upcoming sessions for all groups
            const now = new Date();
            const sessions = await StudySession.findAll({
                where: {
                    studyGroupId: groupIds,
                    startTime: { [Op.gt]: now },
                    isCancelled: false,
                    status: { [Op.ne]: 'Canceled' }
                },
                include: [{
                    model: StudyGroup,
                    as: 'associatedGroup',
                    include: [{
                        model: Course,
                        as: 'course',
                        attributes: ['courseCode', 'name']
                    }]
                }]
            });
            
            // Format the sessions
            const formattedSessions = sessions.map(session => {
                const startDate = new Date(session.startTime);
                const endDate = new Date(session.endTime);
                
                // Format time as "Today, HH:MM AM/PM" or "Tomorrow, HH:MM AM/PM"
                let timeStr;
                const today = new Date();
                const tomorrow = new Date(today);
                tomorrow.setDate(tomorrow.getDate() + 1);
                
                if (startDate.toDateString() === today.toDateString()) {
                    timeStr = `Today, ${startDate.toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' })}`;
                } else if (startDate.toDateString() === tomorrow.toDateString()) {
                    timeStr = `Tomorrow, ${startDate.toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' })}`;
                } else {
                    timeStr = startDate.toLocaleDateString('en-US', { 
                        weekday: 'short',
                        month: 'short',
                        day: 'numeric',
                        hour: 'numeric',
                        minute: '2-digit'
                    });
                }
                
                return {
                    id: session.id,
                    title: session.title,
                    description: session.description,
                    courseCode: session.associatedGroup.course.courseCode,
                    courseName: session.associatedGroup.course.name,
                    time: timeStr,
                    location: session.location,
                    startTime: session.startTime,
                    endTime: session.endTime,
                    isRecurring: session.isRecurring,
                    recurrencePattern: session.recurrencePattern,
                    status: session.status || 'Upcoming'
                };
            });
            
            res.json(formattedSessions);
        } catch (error) {
            console.error('Error fetching upcoming sessions:', error);
            res.status(500).json({ message: 'Error fetching upcoming sessions' });
        }
    },
    
    getAllStudyGroupAnnouncements: async (req, res) => {
        try {
            const studentId = req.user.id;
            
            // Get all study groups the student is a member of
            const studyGroups = await StudyGroup.findAll({
                include: [{
                    model: User,
                    as: 'members',
                    where: { id: studentId },
                    attributes: ['id']
                }]
            });
            
            const groupIds = studyGroups.map(group => group.id);
            
            // Get announcements for all study groups
            const announcements = await Announcement.findAll({
                where: { 
                    studyGroupId: groupIds 
                },
                include: [{
                    model: StudyGroup,
                    as: 'studyGroup',
                    include: [{
                        model: Course,
                        as: 'course',
                        attributes: ['courseCode', 'name']
                    }]
                }],
                order: [
                    ['isPinned', 'DESC'],
                    ['createdAt', 'DESC']
                ]
            });
            
            // Format the announcements
            const formattedAnnouncements = announcements.map(announcement => ({
                id: announcement.id,
                title: announcement.title,
                content: announcement.content,
                courseCode: announcement.studyGroup.course.courseCode,
                courseName: announcement.studyGroup.course.name,
                isPinned: announcement.isPinned,
                createdAt: announcement.createdAt
            }));
            
            res.json(formattedAnnouncements);
        } catch (error) {
            console.error('Error fetching study group announcements:', error);
            res.status(500).json({ message: 'Error fetching announcements' });
        }
    },

    getAllStudyGroupDetails: async (req, res) => {
        try {
            const studentId = req.user.id;
            
            // Get all study groups with details
            const studyGroups = await StudyGroup.findAll({
                include: [{
                    model: User,
                    as: 'members',
                    where: { id: studentId },
                    attributes: ['id', 'firstName', 'lastName']
                }, {
                    model: Course,
                    as: 'course',
                    attributes: ['courseCode', 'name', 'department']
                }, {
                    model: User,
                    as: 'leader',
                    attributes: ['id', 'firstName', 'lastName']
                }]
            });
            
            // Format the response
            const formattedGroups = await Promise.all(studyGroups.map(async group => {
                const memberCount = await group.countMembers();
                
                return {
                    id: group.id,
                    name: group.name,
                    description: group.description,
                    courseCode: group.course.courseCode,
                    courseName: group.course.name,
                    department: group.course.department,
                    location: group.location,
                    semester: group.semester,
                    academicYear: group.academicYear,
                    memberCount: `${memberCount}/${group.maxMembers}`,
                    maxMembers: group.maxMembers,
                    leader: {
                        id: group.leader.id,
                        name: `${group.leader.firstName} ${group.leader.lastName}`
                    },
                    members: group.members.map(member => ({
                        id: member.id,
                        name: `${member.firstName} ${member.lastName}`
                    })),
                    createdAt: group.createdAt
                };
            }));
            
            res.json(formattedGroups);
        } catch (error) {
            console.error('Error fetching study group details:', error);
            res.status(500).json({ message: 'Error fetching study group details' });
        }
    },

    getStudentProfile: async (req, res) => {
        try {
            const studentId = req.user.id;

            // Get student details
            const student = await User.findByPk(studentId, {
                attributes: ['id', 'firstName', 'lastName', 'email', 'major', 'currentYear', 'role']
            });

            if (!student) {
                return res.status(404).json({ message: 'Student not found' });
            }

            // Get all study groups the student is a member of
            const studyGroups = await StudyGroup.findAll({
                where: {
                    isArchived: false
                },
                include: [{
                    model: User,
                    as: 'members',
                    where: { id: studentId },
                    attributes: ['id']
                }, {
                    model: Course,
                    as: 'course',
                    attributes: ['courseCode', 'name', 'department']
                }]
            });

            // Format enrolled groups
            const enrolledGroups = studyGroups.map(group => ({
                code: group.course.courseCode,
                name: group.course.name
            }));

            // Get total number of groups student is in
            const joinedGroups = studyGroups.length;
            const maxGroups = 9; // Maximum number of groups a student can join

            // Format response
            const profileData = {
                id: student.id,
                name: `${student.firstName} ${student.lastName}`,
                firstName: student.firstName,
                lastName: student.lastName,
                email: student.email,
                department: student.getDepartment(),
                currentLevel: student.currentYear,
                role: student.role,
                enrolledGroups: enrolledGroups,
                joinedGroups: joinedGroups,
                maxGroups: maxGroups
            };

            res.json(profileData);
        } catch (error) {
            console.error('Error fetching student profile:', error);
            res.status(500).json({ message: 'Error fetching student profile' });
        }
    }
};

module.exports = studyGroupStudentController; 