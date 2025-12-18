const db = require('../config/db');

// Get user dashboard stats (for mentor/management viewing their own stats)
const getDashboardStats = async (req, res) => {
    try {
        const userId = req.user.id;
        const userRole = req.user.role;

        // Get feedback given count
        const [givenFeedback] = await db.execute(`
            SELECT COUNT(*) as count FROM feedback_sessions 
            WHERE giver_id = ? AND status = 'submitted'
        `, [userId]);

        // Get feedback received count
        const [receivedFeedback] = await db.execute(`
            SELECT COUNT(*) as count FROM feedback_sessions 
            WHERE receiver_id = ? AND status = 'submitted'
        `, [userId]);

        // Get average score received
        const [avgScore] = await db.execute(`
            SELECT COALESCE(AVG(us.score), 0) as average_score
            FROM user_scores us
            WHERE us.user_id = ?
        `, [userId]);

        // Get forms available for user to fill
        const formType = userRole === 'mentor' ? 'mentor_%' : 'management_%';
        const [availableForms] = await db.execute(`
            SELECT COUNT(*) as count FROM forms 
            WHERE type LIKE ? AND status = 'published'
        `, [formType]);

        // Get pending feedback (forms not yet filled)
        const [pendingFeedback] = await db.execute(`
            SELECT COUNT(DISTINCT f.id) as count 
            FROM forms f
            LEFT JOIN feedback_sessions fs ON f.id = fs.form_id AND fs.giver_id = ?
            WHERE f.type LIKE ? AND f.status = 'published' AND fs.id IS NULL
        `, [userId, formType]);

        res.json({
            givenCount: givenFeedback[0].count,
            receivedCount: receivedFeedback[0].count,
            averageScore: parseFloat(avgScore[0].average_score).toFixed(1),
            availableForms: availableForms[0].count,
            pendingFeedback: pendingFeedback[0].count,
            completionRate: availableForms[0].count > 0
                ? Math.round(((availableForms[0].count - pendingFeedback[0].count) / availableForms[0].count) * 100)
                : 0
        });
    } catch (error) {
        console.error('User dashboard stats error:', error);
        res.status(500).json({ message: 'Terjadi kesalahan server.' });
    }
};

// Get user summary data (feedback RECEIVED by user, anonymous)
const getSummaryData = async (req, res) => {
    try {
        const userId = req.user.id;

        // Get feedback sessions RECEIVED by this user (anonymous - no giver name)
        const [feedbackReceived] = await db.execute(`
            SELECT 
                fs.id,
                fs.submitted_at,
                f.title as form_title,
                f.type as form_type,
                aa.overall_score,
                aa.summary as ai_summary,
                aa.sentiment
            FROM feedback_sessions fs
            JOIN forms f ON fs.form_id = f.id
            LEFT JOIN ai_analysis aa ON fs.id = aa.session_id
            WHERE fs.receiver_id = ? AND fs.status = 'submitted'
            ORDER BY fs.submitted_at DESC
            LIMIT 10
        `, [userId]);

        // Get detailed responses for category scoring
        // NOTE: This query requires the 'category' column in questions table
        // If not exist, run: ALTER TABLE questions ADD COLUMN category VARCHAR(50) DEFAULT NULL;
        const [responses] = await db.execute(`
            SELECT 
                COALESCE(q.category, 'General') as category,
                fr.answer_text,
                q.type as question_type
            FROM feedback_responses fr
            JOIN questions q ON fr.question_id = q.id
            JOIN feedback_sessions fs ON fr.session_id = fs.id
            WHERE fs.receiver_id = ? AND fs.status = 'submitted'
        `, [userId]);

        // Calculate scores by category from actual responses
        const categoryScores = {};
        responses.forEach(r => {
            const cat = r.category || 'General';
            const score = parseFloat(r.answer_text);
            if (!isNaN(score)) {
                if (!categoryScores[cat]) {
                    categoryScores[cat] = { total: 0, count: 0 };
                }
                categoryScores[cat].total += score;
                categoryScores[cat].count += 1;
            }
        });

        const scoresByCategory = Object.entries(categoryScores).map(([category, data]) => ({
            category,
            avg_score: (data.total / data.count).toFixed(1),
            feedback_count: data.count
        }));

        // Get recent AI reflections (anonymous)
        const [aiReflections] = await db.execute(`
            SELECT 
                aa.summary,
                aa.sentiment,
                aa.overall_score,
                fs.submitted_at,
                f.title as form_title
            FROM ai_analysis aa
            JOIN feedback_sessions fs ON aa.session_id = fs.id
            JOIN forms f ON fs.form_id = f.id
            WHERE fs.receiver_id = ?
            ORDER BY fs.submitted_at DESC
            LIMIT 5
        `, [userId]);

        // Calculate overall average score
        const allScores = feedbackReceived.filter(f => f.overall_score).map(f => parseFloat(f.overall_score));
        const averageScore = allScores.length > 0
            ? (allScores.reduce((a, b) => a + b, 0) / allScores.length).toFixed(1)
            : '0.0';

        res.json({
            feedbackReceived: feedbackReceived.map(f => ({
                ...f,
                // Ensure no giver information is leaked
                giver_name: undefined
            })),
            scoresByCategory,
            aiReflections,
            totalFeedback: feedbackReceived.length,
            averageScore
        });
    } catch (error) {
        console.error('User summary error:', error);
        res.status(500).json({ message: 'Terjadi kesalahan server.' });
    }
};

// Submit feedback response
const submitFeedback = async (req, res) => {
    const connection = await db.getConnection();
    try {
        await connection.beginTransaction();

        const { formId, receiverId, answers } = req.body;
        const giverId = req.user.id;

        // Create feedback session
        const [sessionResult] = await connection.execute(`
            INSERT INTO feedback_sessions (form_id, giver_id, receiver_id, status, submitted_at)
            VALUES (?, ?, ?, 'submitted', NOW())
        `, [formId, giverId, receiverId || giverId]);

        const sessionId = sessionResult.insertId;

        // Insert answers
        for (const [questionId, answer] of Object.entries(answers)) {
            await connection.execute(`
                INSERT INTO feedback_responses (session_id, question_id, answer_text)
                VALUES (?, ?, ?)
            `, [sessionId, questionId, answer]);
        }

        await connection.commit();
        res.status(201).json({ message: 'Feedback berhasil dikirim.', sessionId });
    } catch (error) {
        await connection.rollback();
        console.error('Submit feedback error:', error);
        res.status(500).json({ message: 'Terjadi kesalahan server.' });
    } finally {
        connection.release();
    }
};

// Get feedback history (given by user)
const getFeedbackHistory = async (req, res) => {
    try {
        const userId = req.user.id;

        const [history] = await db.execute(`
            SELECT 
                fs.id,
                fs.submitted_at,
                f.title as form_title,
                f.type as form_type,
                u.name as receiver_name
            FROM feedback_sessions fs
            JOIN forms f ON fs.form_id = f.id
            LEFT JOIN users u ON fs.receiver_id = u.id
            WHERE fs.giver_id = ? AND fs.status = 'submitted'
            ORDER BY fs.submitted_at DESC
        `, [userId]);

        res.json({ history });
    } catch (error) {
        console.error('Feedback history error:', error);
        res.status(500).json({ message: 'Terjadi kesalahan server.' });
    }
};

// Get potential receivers for feedback (peers in same role)
const getPotentialReceivers = async (req, res) => {
    try {
        const { formType } = req.query;
        const giverId = req.user.id;
        const giverRole = req.user.role;

        // Determine target role based on form type
        let targetRole;
        if (formType === 'mentor_to_mentor') {
            targetRole = 'mentor';
        } else if (formType === 'mentor_to_management') {
            targetRole = 'manajemen';
        } else if (formType === 'management_to_mentor') {
            targetRole = 'mentor';
        } else if (formType === 'management_to_management') {
            targetRole = 'manajemen';
        } else {
            targetRole = giverRole; // Default to same role
        }

        // Get all users with target role (excluding self)
        const [users] = await db.execute(`
            SELECT 
                u.id,
                u.name,
                u.username,
                u.division,
                u.position,
                u.avatar_url,
                u.status
            FROM users u
            WHERE u.role = ? AND u.id != ? AND u.status = 'active'
            ORDER BY u.name
        `, [targetRole, giverId]);

        // Get forms of this type
        const [forms] = await db.execute(`
            SELECT id FROM forms WHERE type = ? AND status = 'published'
        `, [formType]);

        // Check which users have already received feedback from this giver for each form
        const usersWithStatus = await Promise.all(users.map(async (user) => {
            const [feedbackGiven] = await db.execute(`
                SELECT fs.id, fs.submitted_at, f.title as form_title
                FROM feedback_sessions fs
                JOIN forms f ON fs.form_id = f.id
                WHERE fs.giver_id = ? AND fs.receiver_id = ? AND f.type = ? AND fs.status = 'submitted'
            `, [giverId, user.id, formType]);

            return {
                ...user,
                feedbackGiven: feedbackGiven.length > 0,
                feedbackCount: feedbackGiven.length,
                lastFeedbackDate: feedbackGiven.length > 0 ? feedbackGiven[0].submitted_at : null,
                availableForms: forms.length,
                completedForms: feedbackGiven.length
            };
        }));

        // Sort: users without feedback first
        usersWithStatus.sort((a, b) => {
            if (a.feedbackGiven === b.feedbackGiven) return a.name.localeCompare(b.name);
            return a.feedbackGiven ? 1 : -1;
        });

        res.json({
            receivers: usersWithStatus,
            totalForms: forms.length,
            targetRole
        });
    } catch (error) {
        console.error('Get potential receivers error:', error);
        res.status(500).json({ message: 'Terjadi kesalahan server.' });
    }
};

// Get feedback status summary for a form type
const getFeedbackStatus = async (req, res) => {
    try {
        const { formType } = req.query;
        const userId = req.user.id;

        // Get total potential receivers
        const [receivers] = await db.execute(`
            SELECT COUNT(*) as count FROM users 
            WHERE role = ? AND id != ? AND status = 'active'
        `, [formType.includes('to_mentor') ? 'mentor' : 'manajemen', userId]);

        // Get completed feedback count
        const [completed] = await db.execute(`
            SELECT COUNT(DISTINCT fs.receiver_id) as count
            FROM feedback_sessions fs
            JOIN forms f ON fs.form_id = f.id
            WHERE fs.giver_id = ? AND f.type = ? AND fs.status = 'submitted'
        `, [userId, formType]);

        res.json({
            totalReceivers: receivers[0].count,
            completedReceivers: completed[0].count,
            pendingReceivers: receivers[0].count - completed[0].count,
            completionPercentage: receivers[0].count > 0
                ? Math.round((completed[0].count / receivers[0].count) * 100)
                : 0
        });
    } catch (error) {
        console.error('Get feedback status error:', error);
        res.status(500).json({ message: 'Terjadi kesalahan server.' });
    }
};

module.exports = { getDashboardStats, getSummaryData, submitFeedback, getFeedbackHistory, getPotentialReceivers, getFeedbackStatus };
