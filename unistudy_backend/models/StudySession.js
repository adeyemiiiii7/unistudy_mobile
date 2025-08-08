/**
 * Study Session Model
 * Represents a scheduled study session for a study group
 */

const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const { v4: uuidv4 } = require('uuid');

const StudySession = sequelize.define('StudySession', {
    id: {
        type: DataTypes.UUID,
        defaultValue: DataTypes.UUIDV4,
        primaryKey: true
    }, 
    
    studyGroupId: {
        type: DataTypes.UUID,
        allowNull: false,
        references: {
            model: 'StudyGroups',
            key: 'id'
        }
    },
    title: {
        type: DataTypes.STRING,
        allowNull: false
    },
    description: {
        type: DataTypes.TEXT,
        allowNull: true
    },
    location: {
        type: DataTypes.STRING,
        allowNull: false
    },
    startTime: {
        type: DataTypes.DATE,
        allowNull: false
    },
    endTime: {
        type: DataTypes.DATE,
        allowNull: false
    },
    isRecurring: {
        type: DataTypes.BOOLEAN,
        defaultValue: false
    },
    recurrencePattern: {
        type: DataTypes.STRING,
        allowNull: true,
        validate: {
            isIn: [['daily', 'weekly', 'biweekly', 'monthly', null]]
        }
    },
    isCancelled: {
        type: DataTypes.BOOLEAN,
        defaultValue: false
    },
    // New fields for session history
    status: {
        type: DataTypes.ENUM('Upcoming', 'Held', 'Canceled', 'Missed'),
        defaultValue: 'Upcoming'
    },
    attendeeCount: {
        type: DataTypes.INTEGER,
        defaultValue: 0
    },
    notes: {
        type: DataTypes.TEXT,
        allowNull: true
    },
    isCompleted: {
        type: DataTypes.BOOLEAN,
        defaultValue: false
    }
}, {
    timestamps: true,
    hooks: {
        beforeCreate: (session) => {
            if (!session.id) {
                session.id = uuidv4();
            }
        }
    }
});

module.exports = StudySession; 