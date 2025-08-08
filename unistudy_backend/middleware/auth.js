const jwt = require('jsonwebtoken');
const User = require('../models/User');

exports.authenticateToken = async (req, res, next) => {
    try {
        const authHeader = req.headers['authorization'];
        const token = authHeader && authHeader.split(' ')[1];

        if (!token) {
            return res.status(401).json({
                success: false,
                message: 'Access token is required'
            });
        }

        // Verify token
        const decoded = jwt.verify(token, process.env.JWT_SECRET);

        // Get user
        const user = await User.findByPk(decoded.id);
        if (!user) {
            return res.status(401).json({
                success: false,
                message: 'User not found'
            });
        }

        // Check if user is active
        if (!user.isActive) {
            return res.status(401).json({
                success: false,
                message: 'Account is deactivated'
            });
        }

        // Add user to request object
        req.user = user;
        next();
    } catch (error) {
        if (error.name === 'JsonWebTokenError') {
            return res.status(401).json({
                success: false,
                message: 'Invalid token'
            });
        }
        if (error.name === 'TokenExpiredError') {
            return res.status(401).json({
                success: false,
                message: 'Token has expired'
            });
        }
        console.error('Authentication error:', error);
        res.status(500).json({
            success: false,
            message: 'Error authenticating user',
            error: error.message
        });
    }
};

// Middleware to check if user is a study group leader
exports.requireLeader = (req, res, next) => {
    if (req.user.role !== 'leader') {
        return res.status(403).json({
            success: false,
            message: 'Access denied. Only study group leaders can perform this action.'
        });
    }
    next();
};

// Middleware to check if user is a student
exports.requireStudent = (req, res, next) => {
    if (req.user.role !== 'student' && req.user.role !== 'leader') {
        return res.status(403).json({
            success: false,
            message: 'Access denied. Only students or study group leaders can perform this action.'
        });
    }
    next();
};

// Middleware to allow both students and leaders to access routes
exports.requireStudentOrLeader = (req, res, next) => {
    if (req.user.role !== 'student' && req.user.role !== 'leader') {
        return res.status(403).json({
            success: false,
            message: 'Access denied. Only students or study group leaders can perform this action.'
        });
    }
    next();
}; 