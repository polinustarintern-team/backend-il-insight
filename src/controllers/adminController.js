const db = require('../config/db');

// Get dashboard statistics
const getDashboardStats = async (req, res) => {
    try {
        // Get total users by role
        const [userStats] = await db.execute(`
            SELECT role, COUNT(*) as count 
            FROM users 
            WHERE status = 'active'
            GROUP BY role
        `);

        // Get feedback session counts
        const [feedbackStats] = await db.execute(`
            SELECT 
                f.type,
                COUNT(*) as total,
                SUM(CASE WHEN fs.status = 'submitted' THEN 1 ELSE 0 END) as completed
            FROM forms f
            LEFT JOIN feedback_sessions fs ON f.id = fs.form_id
            GROUP BY f.type
        `);

        // Calculate mentor and management percentages
        const mentorTotal = 100; // Placeholder - will be calculated from actual data
        const mentorCompleted = 50; // Placeholder
        const managementTotal = 100; // Placeholder
        const managementCompleted = 50; // Placeholder

        res.json({
            userStats: userStats.reduce((acc, stat) => {
                acc[stat.role] = stat.count;
                return acc;
            }, {}),
            mentorStats: {
                total: mentorTotal,
                completed: mentorCompleted,
                percentage: mentorTotal > 0 ? Math.round((mentorCompleted / mentorTotal) * 100) : 0
            },
            managementStats: {
                total: managementTotal,
                completed: managementCompleted,
                percentage: managementTotal > 0 ? Math.round((managementCompleted / managementTotal) * 100) : 0
            }
        });
    } catch (error) {
        console.error('Dashboard stats error:', error);
        res.status(500).json({ message: 'Terjadi kesalahan server.' });
    }
};

// Get summary cards data (feedback counts by type)
const getSummaryCards = async (req, res) => {
    try {
        const [results] = await db.execute(`
            SELECT 
                CASE 
                    WHEN f.type = 'mentor_to_mentor' THEN 'Mentor to Mentor'
                    WHEN f.type = 'mentor_to_management' THEN 'Mentor to Management'
                    WHEN f.type = 'management_to_mentor' THEN 'Management to Mentor'
                    WHEN f.type = 'management_to_management' THEN 'Management to Management'
                    ELSE f.type
                END as label,
                f.type,
                COUNT(fs.id) as count
            FROM forms f
            LEFT JOIN feedback_sessions fs ON f.id = fs.form_id AND fs.status = 'submitted'
            GROUP BY f.type
        `);

        // Default data if no results
        const defaultCards = [
            { from: 'mentor', to: 'management', label: 'Mentor to Management', count: 0 },
            { from: 'mentor', to: 'mentor', label: 'Mentor to Mentor', count: 0 },
            { from: 'management', to: 'management', label: 'Management to Management', count: 0 },
            { from: 'management', to: 'mentor', label: 'Management to Mentor', count: 0 },
        ];

        // Merge with actual data
        const cards = defaultCards.map(card => {
            const found = results.find(r => r.label === card.label);
            return {
                ...card,
                count: found ? found.count : card.count
            };
        });

        res.json({ cards });
    } catch (error) {
        console.error('Summary cards error:', error);
        res.status(500).json({ message: 'Terjadi kesalahan server.' });
    }
};

// Get summary table data (users with scores)
const getSummaryTable = async (req, res) => {
    try {
        const { filter = 'mentor' } = req.query;

        const [users] = await db.execute(`
            SELECT 
                u.id,
                u.name as username,
                u.division as role,
                u.status,
                COALESCE(AVG(us.score), 0) as score,
                COALESCE(MAX(us.followed_up), 0) as followedUp
            FROM users u
            LEFT JOIN user_scores us ON u.id = us.user_id
            WHERE u.role = ?
            GROUP BY u.id, u.name, u.division, u.status
            ORDER BY u.name
        `, [filter]);

        res.json({
            users: users.map(user => ({
                ...user,
                score: parseFloat(user.score).toFixed(1),
                followedUp: Boolean(user.followedUp)
            }))
        });
    } catch (error) {
        console.error('Summary table error:', error);
        res.status(500).json({ message: 'Terjadi kesalahan server.' });
    }
};

// Toggle follow up status
const toggleFollowUp = async (req, res) => {
    try {
        const { userId } = req.params;
        const { followedUp } = req.body;

        await db.execute(`
            INSERT INTO user_scores (user_id, category, score, followed_up)
            VALUES (?, 'general', 0, ?)
            ON DUPLICATE KEY UPDATE followed_up = ?
        `, [userId, followedUp, followedUp]);

        res.json({ message: 'Follow up status updated.' });
    } catch (error) {
        console.error('Toggle follow up error:', error);
        res.status(500).json({ message: 'Terjadi kesalahan server.' });
    }
};

// Get user detail analysis (for admin viewing specific user's feedback)
const getUserDetail = async (req, res) => {
    try {
        const { userId } = req.params;

        // Get user info
        const [users] = await db.execute(`
            SELECT id, name, role, division, position, status
            FROM users WHERE id = ?
        `, [userId]);

        if (users.length === 0) {
            return res.status(404).json({ message: 'User tidak ditemukan.' });
        }

        const user = users[0];

        // Get feedback responses with category scores
        const [responses] = await db.execute(`
            SELECT 
                q.category,
                fr.answer_text,
                q.type as question_type,
                fs.submitted_at
            FROM feedback_responses fr
            JOIN questions q ON fr.question_id = q.id
            JOIN feedback_sessions fs ON fr.session_id = fs.id
            WHERE fs.receiver_id = ? AND fs.status = 'submitted' AND q.type = 'rating'
            ORDER BY fs.submitted_at DESC
        `, [userId]);

        // Calculate scores by category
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

        const scores = Object.entries(categoryScores).map(([category, data]) => ({
            category,
            value: (data.total / data.count).toFixed(1)
        }));

        // Calculate overall average
        const allScores = scores.map(s => parseFloat(s.value));
        const averageScore = allScores.length > 0
            ? (allScores.reduce((a, b) => a + b, 0) / allScores.length).toFixed(1)
            : '0.0';

        // Get total feedback count
        const [feedbackCount] = await db.execute(`
            SELECT COUNT(*) as count FROM feedback_sessions 
            WHERE receiver_id = ? AND status = 'submitted'
        `, [userId]);

        res.json({
            user: {
                id: user.id,
                name: user.name,
                role: user.role,
                division: user.division,
                position: user.position
            },
            scores,
            averageScore,
            totalFeedback: feedbackCount[0].count
        });
    } catch (error) {
        console.error('Get user detail error:', error);
        res.status(500).json({ message: 'Terjadi kesalahan server.' });
    }
};

module.exports = { getDashboardStats, getSummaryCards, getSummaryTable, toggleFollowUp, getUserDetail };
