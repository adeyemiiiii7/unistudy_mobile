/**
 * Announcement Model
 * Represents announcements made by study group leaders
 */

const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const { v4: uuidv4 } = require('uuid');

const Announcement = sequelize.define('Announcement', {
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
    content: {
        type: DataTypes.TEXT,
        allowNull: false
    },
    attachments: {
        type: DataTypes.JSONB,
        allowNull: true,
        defaultValue: [],
        validate: {
            isValidAttachments(value) {
                if (!Array.isArray(value)) {
                    throw new Error('Attachments must be an array');
                }
                value.forEach(attachment => {
                    if (!attachment.url || !attachment.filename) {
                        throw new Error('Each attachment must have url and filename');
                    }
                });
            }
        }
    },
    isPinned: {
        type: DataTypes.BOOLEAN,
        defaultValue: false
    }
}, {
    timestamps: true,
    hooks: {
        beforeCreate: (announcement) => {
            if (!announcement.id) {
                announcement.id = uuidv4();
            }
        }
    }
});

module.exports = Announcement; 