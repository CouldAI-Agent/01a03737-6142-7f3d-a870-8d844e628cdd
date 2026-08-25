const { Sequelize, DataTypes } = require('sequelize');

const sequelize = new Sequelize(
    process.env.DB_NAME,
    process.env.DB_USER,
    process.env.DB_PASS,
    {
        host: process.env.DB_HOST,
        dialect: 'postgres',
        logging: false,
    }
);

// Models
const User = sequelize.define('User', {
    id: { type: DataTypes.UUID, defaultValue: DataTypes.UUIDV4, primaryKey: true },
    email: { type: DataTypes.STRING, allowNull: false, unique: true },
    role: { type: DataTypes.ENUM('Admin', 'Employer', 'JobSeeker'), defaultValue: 'JobSeeker' },
    firebaseUid: { type: DataTypes.STRING, allowNull: false, unique: true },
});

const CareerProfile = sequelize.define('CareerProfile', {
    id: { type: DataTypes.UUID, defaultValue: DataTypes.UUIDV4, primaryKey: true },
    resumeUrl: { type: DataTypes.STRING },
    skills: { type: DataTypes.JSONB, defaultValue: [] },
});

const Job = sequelize.define('Job', {
    id: { type: DataTypes.UUID, defaultValue: DataTypes.UUIDV4, primaryKey: true },
    title: { type: DataTypes.STRING, allowNull: false },
    company: { type: DataTypes.STRING, allowNull: false },
    latitude: { type: DataTypes.DOUBLE, allowNull: false },
    longitude: { type: DataTypes.DOUBLE, allowNull: false },
    source: { type: DataTypes.STRING },
});

// Relationships
User.hasOne(CareerProfile, { foreignKey: 'userId', onDelete: 'CASCADE' });
CareerProfile.belongsTo(User, { foreignKey: 'userId' });

User.hasMany(Job, { foreignKey: 'employerId', as: 'PostedJobs' });
Job.belongsTo(User, { foreignKey: 'employerId', as: 'Employer' });

module.exports = { sequelize, User, CareerProfile, Job };
