const jwt = require('jsonwebtoken');
const User = require('../models/User');
const { Op } = require('sequelize');

const authController = {
    // Register a new user
    register: async (req, res) => {
        try {
            const { firstName, lastName, email, password, major, currentYear, role } = req.body;

            // Validate required fields
            if (!firstName || !lastName || !email || !password || !major || !currentYear) {
                return res.status(400).json({
                    success: false,
                    message: 'All fields are required'
                });
            }

            // Validate currentYear
            if (currentYear < 1 || currentYear > 4) {
                return res.status(400).json({
                    success: false,
                    message: 'Current year must be between 1 and 4'
                });
            }

            // Check if user already exists (only by email)
            const existingUser = await User.findOne({
                where: { email }
            });

            if (existingUser) {
                return res.status(400).json({
                    success: false,
                    message: 'Email already registered'
                });
            }

            // Create new user
            const user = await User.create({
                firstName,
                lastName,
                email,
                password,
                major,
                currentYear,
                role: role || 'student'
            });

            // Debug: Log the JWT secret (first few characters only)
            const secret = process.env.JWT_SECRET;
            console.log('JWT Secret available:', !!secret);
            console.log('JWT Secret length:', secret ? secret.length : 0);

            // Generate JWT token
            const token = jwt.sign(
                { id: user.id, email: user.email, role: user.role },
                secret,
                { expiresIn: '24h' }
            );

            // Remove password from response
            const userResponse = user.toJSON();
            delete userResponse.password;

            res.status(201).json({
                success: true,
                message: 'User registered successfully',
                data: {
                    user: userResponse,
                    token
                }
            });
        } catch (error) {
            console.error('Registration error:', error);
            res.status(500).json({
                success: false,
                message: 'Error registering user',
                error: error.message
            });
        }
    },

    // Login user
    login: async (req, res) => {
        try {
            const { email, password } = req.body;

            // Validate required fields
            if (!email || !password) {
                return res.status(400).json({
                    success: false,
                    message: 'Email and password are required'
                });
            }

            // Find user
            const user = await User.findOne({ where: { email } });
            if (!user) {
                return res.status(401).json({
                    success: false,
                    message: 'Invalid credentials'
                });
            }

            // Check if user is active
            if (!user.isActive) {
                return res.status(401).json({
                    success: false,
                    message: 'Account is deactivated'
                });
            }

            // Verify password
            const isValidPassword = await user.comparePassword(password);
            if (!isValidPassword) {
                return res.status(401).json({
                    success: false,
                    message: 'Invalid credentials'
                });
            }

            // Debug: Log the JWT secret (first few characters only)
            const secret = process.env.JWT_SECRET;
            console.log('JWT Secret available:', !!secret);
            console.log('JWT Secret length:', secret ? secret.length : 0);

            // Generate JWT token
            const token = jwt.sign(
                { id: user.id, email: user.email, role: user.role },
                secret,
                { expiresIn: '24h' }
            );

            // Remove password from response
            const userResponse = user.toJSON();
            delete userResponse.password;

            res.json({
                success: true,
                message: 'Login successful',
                data: {
                    user: userResponse,
                    token
                }
            });
        } catch (error) {
            console.error('Login error:', error);
            res.status(500).json({
                success: false,
                message: 'Error logging in',
                error: error.message
            });
        }
    },

    // Get current user profile
    getCurrentUser: async (req, res) => {
        try {
            const user = await User.findByPk(req.user.id, {
                attributes: { exclude: ['password'] }
            });

            if (!user) {
                return res.status(404).json({
                    success: false,
                    message: 'User not found'
                });
            }

            res.json({
                success: true,
                data: user
            });
        } catch (error) {
            console.error('Get profile error:', error);
            res.status(500).json({
                success: false,
                message: 'Error fetching profile',
                error: error.message
            });
        }
    },

    // Update user profile
    updateProfile: async (req, res) => {
        try {
            const { firstName, lastName, major, currentYear } = req.body;
            const user = await User.findByPk(req.user.id);

            if (!user) {
                return res.status(404).json({
                    success: false,
                    message: 'User not found'
                });
            }

            // Update user fields
            await user.update({
                firstName: firstName || user.firstName,
                lastName: lastName || user.lastName,
                major: major || user.major,
                currentYear: currentYear || user.currentYear
            });

            res.json({
                success: true,
                message: 'Profile updated successfully',
                data: {
                    id: user.id,
                    firstName: user.firstName,
                    lastName: user.lastName,
                    email: user.email,
                    major: user.major,
                    currentYear: user.currentYear,
                    role: user.role
                }
            });
        } catch (error) {
            console.error('Update profile error:', error);
            res.status(500).json({
                success: false,
                message: 'Error updating profile',
                error: error.message
            });
        }
    },

    // Update password
    updatePassword: async (req, res) => {
        try {
            const { currentPassword, newPassword } = req.body;
            const user = await User.findByPk(req.user.id);

            if (!user) {
                return res.status(404).json({
                    success: false,
                    message: 'User not found'
                });
            }

            // Verify current password
            const isValidPassword = await user.comparePassword(currentPassword);
            if (!isValidPassword) {
                return res.status(401).json({
                    success: false,
                    message: 'Current password is incorrect'
                });
            }

            // Update password
            await user.update({ password: newPassword });

            res.json({
                success: true,
                message: 'Password updated successfully'
            });
        } catch (error) {
            console.error('Update password error:', error);
            res.status(500).json({
                success: false,
                message: 'Error updating password',
                error: error.message
            });
        }
    },

    // Logout user
    logout: async (req, res) => {
        try {
            // In a stateless JWT setup, we don't need to do anything server-side
            // The client should remove the token from storage
            res.json({
                success: true,
                message: 'Logged out successfully'
            });
        } catch (error) {
            console.error('Logout error:', error);
            res.status(500).json({
                success: false,
                message: 'Error logging out',
                error: error.message
            });
        }
    }
};

module.exports = authController; 