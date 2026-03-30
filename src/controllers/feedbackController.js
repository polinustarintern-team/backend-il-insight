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
        res.status(500).json({ message: 'Internal server error.' });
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

        // Get detailed responses for category scoring with question order
        const [responses] = await db.execute(`
            SELECT 
                COALESCE(q.category, '') as category,
                q.\`order\` as question_order,
                fr.answer_text,
                q.type as question_type
            FROM feedback_responses fr
            JOIN questions q ON fr.question_id = q.id
            JOIN feedback_sessions fs ON fr.session_id = fs.id
            WHERE fs.receiver_id = ? AND fs.status = 'submitted'
            ORDER BY q.\`order\`
        `, [userId]);

        // Standard 4 categories - assign based on question order if category is empty
        // Questions 0-2 = Communication, 3-5 = Teamwork, 6-8 = Responsibility, 9-11 = Initiative
        const standardCategories = ['Communication', 'Teamwork', 'Responsibility', 'Initiative'];

        const categoryScores = {
            'Communication': { total: 0, count: 0 },
            'Teamwork': { total: 0, count: 0 },
            'Responsibility': { total: 0, count: 0 },
            'Initiative': { total: 0, count: 0 }
        };

        responses.forEach(r => {
            const score = parseFloat(r.answer_text);
            if (!isNaN(score) && score >= 1 && score <= 5) {
                // Determine category from question category or order
                let category = r.category;
                if (!category || category === '' || !standardCategories.includes(category)) {
                    // Assign based on question order (0-2, 3-5, 6-8, 9-11)
                    const categoryIndex = Math.floor(r.question_order / 3) % 4;
                    category = standardCategories[categoryIndex];
                }

                if (categoryScores[category]) {
                    categoryScores[category].total += score;
                    categoryScores[category].count += 1;
                }
            }
        });

        // Build scoresByCategory array with all 4 categories
        const scoresByCategory = standardCategories.map(category => ({
            category,
            avg_score: categoryScores[category].count > 0
                ? (categoryScores[category].total / categoryScores[category].count).toFixed(1)
                : '0.0',
            feedback_count: categoryScores[category].count
        }));

        // Calculate total feedback count and average
        const totalFeedback = feedbackReceived.length;
        const totalScoreSum = Object.values(categoryScores).reduce((sum, cat) => sum + cat.total, 0);
        const totalScoreCount = Object.values(categoryScores).reduce((sum, cat) => sum + cat.count, 0);
        const averageScore = totalScoreCount > 0 ? (totalScoreSum / totalScoreCount).toFixed(1) : '0.0';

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
        res.status(500).json({ message: 'Internal server error.' });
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
        res.status(201).json({ message: 'Feedback sent successfully.', sessionId });
    } catch (error) {
        await connection.rollback();
        console.error('Submit feedback error:', error);
        res.status(500).json({ message: 'Internal server error.' });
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
        res.status(500).json({ message: 'Internal server error.' });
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

        // Get ONLY the LATEST form of this type (most recently updated/created)
        const [latestForms] = await db.execute(`
            SELECT id, title, created_at, updated_at FROM forms 
            WHERE type = ? AND status = 'published'
            ORDER BY updated_at DESC, created_at DESC
            LIMIT 1
        `, [formType]);

        const latestForm = latestForms.length > 0 ? latestForms[0] : null;

        // Check which users have already received feedback from this giver for the LATEST form only
        const usersWithStatus = await Promise.all(users.map(async (user) => {
            if (!latestForm) {
                return {
                    ...user,
                    feedbackGiven: false,
                    feedbackCount: 0,
                    lastFeedbackDate: null,
                    availableForms: 0,
                    completedForms: 0
                };
            }

            // Check feedback ONLY for the latest form
            const [feedbackGiven] = await db.execute(`
                SELECT fs.id, fs.submitted_at
                FROM feedback_sessions fs
                WHERE fs.giver_id = ? AND fs.receiver_id = ? AND fs.form_id = ? AND fs.status = 'submitted'
            `, [giverId, user.id, latestForm.id]);

            return {
                ...user,
                feedbackGiven: feedbackGiven.length > 0,
                feedbackCount: feedbackGiven.length,
                lastFeedbackDate: feedbackGiven.length > 0 ? feedbackGiven[0].submitted_at : null,
                availableForms: 1,
                completedForms: feedbackGiven.length > 0 ? 1 : 0
            };
        }));

        // Sort: users without feedback first
        usersWithStatus.sort((a, b) => {
            if (a.feedbackGiven === b.feedbackGiven) return a.name.localeCompare(b.name);
            return a.feedbackGiven ? 1 : -1;
        });

        res.json({
            receivers: usersWithStatus,
            totalForms: latestForm ? 1 : 0,
            latestFormId: latestForm?.id || null,
            latestFormTitle: latestForm?.title || null,
            targetRole
        });
    } catch (error) {
        console.error('Get potential receivers error:', error);
        res.status(500).json({ message: 'Internal server error.' });
    }
};

// Get feedback status summary for a form type
const getFeedbackStatus = async (req, res) => {
    try {
        const { formType } = req.query;
        const userId = req.user.id;

        // Determine target role
        let targetRole;
        if (formType.includes('to_mentor')) {
            targetRole = 'mentor';
        } else {
            targetRole = 'manajemen';
        }

        // Get total potential receivers
        const [receivers] = await db.execute(`
            SELECT COUNT(*) as count FROM users 
            WHERE role = ? AND id != ? AND status = 'active'
        `, [targetRole, userId]);

        // Get ONLY the LATEST form of this type
        const [latestForms] = await db.execute(`
            SELECT id FROM forms 
            WHERE type = ? AND status = 'published'
            ORDER BY updated_at DESC, created_at DESC
            LIMIT 1
        `, [formType]);

        const latestFormId = latestForms.length > 0 ? latestForms[0].id : null;

        // Get completed feedback count for the LATEST form only
        let completedCount = 0;
        if (latestFormId) {
            const [completed] = await db.execute(`
                SELECT COUNT(DISTINCT fs.receiver_id) as count
                FROM feedback_sessions fs
                WHERE fs.giver_id = ? AND fs.form_id = ? AND fs.status = 'submitted'
            `, [userId, latestFormId]);
            completedCount = completed[0].count;
        }

        res.json({
            totalReceivers: receivers[0].count,
            completedReceivers: completedCount,
            pendingReceivers: receivers[0].count - completedCount,
            completionPercentage: receivers[0].count > 0
                ? Math.round((completedCount / receivers[0].count) * 100)
                : 0
        });
    } catch (error) {
        console.error('Get feedback status error:', error);
        res.status(500).json({ message: 'Internal server error.' });
    }
};

module.exports = { getDashboardStats, getSummaryData, submitFeedback, getFeedbackHistory, getPotentialReceivers, getFeedbackStatus };
