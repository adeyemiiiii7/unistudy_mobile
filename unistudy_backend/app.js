// Import routes
const authRoutes = require('./routes/authRoutes');
const studyGroupLeaderRoutes = require('./routes/studyGroupLeaderRoutes');
const studyGroupStudentRoutes = require('./routes/studyGroupStudentRoutes');

// Use routes
app.use('/api/auth', authRoutes);
app.use('/api/study-group-leader', studyGroupLeaderRoutes);
app.use('/api/study-group-student', studyGroupStudentRoutes); 