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

        // Get total mentors count
        const [mentorCount] = await db.execute(`
            SELECT COUNT(*) as count FROM users WHERE role = 'mentor' AND status = 'active'
        `);

        // Get total management count
        const [managementCount] = await db.execute(`
            SELECT COUNT(*) as count FROM users WHERE role = 'manajemen' AND status = 'active'
        `);

        // Get feedback sessions received BY mentors (from any giver)
        const [mentorFeedbackReceived] = await db.execute(`
            SELECT COUNT(DISTINCT fs.id) as count
            FROM feedback_sessions fs
            JOIN users u ON fs.receiver_id = u.id
            WHERE u.role = 'mentor' AND fs.status = 'submitted'
        `);

        // Get feedback sessions received BY management (from any giver)
        const [managementFeedbackReceived] = await db.execute(`
            SELECT COUNT(DISTINCT fs.id) as count
            FROM feedback_sessions fs
            JOIN users u ON fs.receiver_id = u.id
            WHERE u.role = 'manajemen' AND fs.status = 'submitted'
        `);

        // Get total feedback sessions submitted
        const [totalFeedback] = await db.execute(`
            SELECT COUNT(*) as count FROM feedback_sessions WHERE status = 'submitted'
        `);

        // Get average scores for mentors
        const [mentorAvgScore] = await db.execute(`
            SELECT COALESCE(AVG(CAST(fr.answer_text AS DECIMAL(3,2))), 0) as avg_score
            FROM feedback_responses fr
            JOIN feedback_sessions fs ON fr.session_id = fs.id
            JOIN users u ON fs.receiver_id = u.id
            JOIN questions q ON fr.question_id = q.id
            WHERE u.role = 'mentor' AND fs.status = 'submitted' AND q.type = 'rating'
        `);

        // Get average scores for management
        const [managementAvgScore] = await db.execute(`
            SELECT COALESCE(AVG(CAST(fr.answer_text AS DECIMAL(3,2))), 0) as avg_score
            FROM feedback_responses fr
            JOIN feedback_sessions fs ON fr.session_id = fs.id
            JOIN users u ON fs.receiver_id = u.id
            JOIN questions q ON fr.question_id = q.id
            WHERE u.role = 'manajemen' AND fs.status = 'submitted' AND q.type = 'rating'
        `);

        // Get forms count
        const [formsCount] = await db.execute(`
            SELECT COUNT(*) as count FROM forms WHERE status = 'published'
        `);

        const mentorTotal = mentorCount[0].count || 0;
        const managementTotal = managementCount[0].count || 0;
        const mentorReceived = mentorFeedbackReceived[0].count || 0;
        const managementReceived = managementFeedbackReceived[0].count || 0;

        res.json({
            userStats: userStats.reduce((acc, stat) => {
                acc[stat.role] = stat.count;
                return acc;
            }, {}),
            mentorStats: {
                total: mentorTotal,
                feedbackReceived: mentorReceived,
                avgScore: parseFloat(mentorAvgScore[0].avg_score).toFixed(1),
                percentage: mentorTotal > 0 ? Math.min(Math.round((mentorReceived / mentorTotal) * 100), 100) : 0
            },
            managementStats: {
                total: managementTotal,
                feedbackReceived: managementReceived,
                avgScore: parseFloat(managementAvgScore[0].avg_score).toFixed(1),
                percentage: managementTotal > 0 ? Math.min(Math.round((managementReceived / managementTotal) * 100), 100) : 0
            },
            totalFeedback: totalFeedback[0].count || 0,
            totalForms: formsCount[0].count || 0
        });
    } catch (error) {
        console.error('Dashboard stats error:', error);
        res.status(500).json({ message: 'Internal server error.' });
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
        res.status(500).json({ message: 'Internal server error.' });
    }
};

// Get summary table data (users with scores)
const getSummaryTable = async (req, res) => {
    try {
        const { filter = 'mentor', formId } = req.query;

        let query;
        let params;

        if (formId && formId !== 'all') {
            // Get scores based on specific form (batch)
            query = `
                SELECT 
                    u.id,
                    u.name as username,
                    u.division as role,
                    u.status,
                    COALESCE(
                        (SELECT AVG(
                            CASE 
                                WHEN fr.rating_value IS NOT NULL THEN fr.rating_value
                                WHEN fr.answer_text REGEXP '^[0-9]+\\.?[0-9]*$' THEN CAST(fr.answer_text AS DECIMAL(5,2))
                                ELSE NULL
                            END
                        )
                         FROM feedback_sessions fs
                         JOIN feedback_responses fr ON fs.id = fr.session_id
                         JOIN questions q ON fr.question_id = q.id
                         WHERE fs.receiver_id = u.id 
                         AND fs.form_id = ?
                         AND fs.status = 'submitted'
                         AND (q.type = 'rating' OR fr.rating_value IS NOT NULL)
                        ), 0
                    ) as score,
                    COALESCE(MAX(us.followed_up), 0) as followedUp,
                    (SELECT COUNT(*) FROM feedback_sessions WHERE receiver_id = u.id AND form_id = ? AND status = 'submitted') as feedbackCount
                FROM users u
                LEFT JOIN user_scores us ON u.id = us.user_id
                WHERE u.role = ?
                GROUP BY u.id, u.name, u.division, u.status
                ORDER BY u.name
            `;
            params = [formId, formId, filter];
        } else {
            // Get all-time scores (original behavior)
            query = `
                SELECT 
                    u.id,
                    u.name as username,
                    u.division as role,
                    u.status,
                    COALESCE(
                        (SELECT AVG(
                            CASE 
                                WHEN fr.rating_value IS NOT NULL THEN fr.rating_value
                                WHEN fr.answer_text REGEXP '^[0-9]+\\.?[0-9]*$' THEN CAST(fr.answer_text AS DECIMAL(5,2))
                                ELSE NULL
                            END
                        )
                         FROM feedback_sessions fs
                         JOIN feedback_responses fr ON fs.id = fr.session_id
                         JOIN questions q ON fr.question_id = q.id
                         WHERE fs.receiver_id = u.id 
                         AND fs.status = 'submitted'
                         AND (q.type = 'rating' OR fr.rating_value IS NOT NULL)
                        ), 0
                    ) as score,
                    COALESCE(MAX(us.followed_up), 0) as followedUp,
                    (SELECT COUNT(*) FROM feedback_sessions WHERE receiver_id = u.id AND status = 'submitted') as feedbackCount
                FROM users u
                LEFT JOIN user_scores us ON u.id = us.user_id
                WHERE u.role = ?
                GROUP BY u.id, u.name, u.division, u.status
                ORDER BY u.name
            `;
            params = [filter];
        }

        const [users] = await db.execute(query, params);

        res.json({
            users: users.map(user => ({
                ...user,
                score: parseFloat(user.score).toFixed(1),
                followedUp: Boolean(user.followedUp),
                feedbackCount: user.feedbackCount || 0
            }))
        });
    } catch (error) {
        console.error('Summary table error:', error);
        res.status(500).json({ message: 'Internal server error.' });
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
        res.status(500).json({ message: 'Internal server error.' });
    }
};

// Get user detail analysis (for admin viewing specific user's feedback)
const getUserDetail = async (req, res) => {
    try {
        const { userId } = req.params;
        const { formId } = req.query;

        // Get user info
        const [users] = await db.execute(`
            SELECT id, name, role, division, position, status
            FROM users WHERE id = ?
        `, [userId]);

        if (users.length === 0) {
            return res.status(404).json({ message: 'User not found.' });
        }

        const user = users[0];

        // Get feedback responses - filter by formId if provided
        let query;
        let params;

        if (formId && formId !== 'all') {
            query = `
                SELECT 
                    COALESCE(q.category, '') as category,
                    q.\`order\` as question_order,
                    fr.answer_text,
                    fr.rating_value,
                    q.type as question_type,
                    fs.submitted_at
                FROM feedback_responses fr
                JOIN questions q ON fr.question_id = q.id
                JOIN feedback_sessions fs ON fr.session_id = fs.id
                WHERE fs.receiver_id = ? AND fs.status = 'submitted' AND fs.form_id = ?
                ORDER BY q.\`order\`
            `;
            params = [userId, formId];
        } else {
            query = `
                SELECT 
                    COALESCE(q.category, '') as category,
                    q.\`order\` as question_order,
                    fr.answer_text,
                    fr.rating_value,
                    q.type as question_type,
                    fs.submitted_at
                FROM feedback_responses fr
                JOIN questions q ON fr.question_id = q.id
                JOIN feedback_sessions fs ON fr.session_id = fs.id
                WHERE fs.receiver_id = ? AND fs.status = 'submitted'
                ORDER BY q.\`order\`
            `;
            params = [userId];
        }

        const [responses] = await db.execute(query, params);

        // Standard 4 categories
        const standardCategories = ['Communication', 'Teamwork', 'Responsibility', 'Initiative'];

        const categoryScores = {
            'Communication': { total: 0, count: 0 },
            'Teamwork': { total: 0, count: 0 },
            'Responsibility': { total: 0, count: 0 },
            'Initiative': { total: 0, count: 0 }
        };

        responses.forEach(r => {
            // Get score from rating_value or answer_text
            let score = null;
            if (r.rating_value !== null && r.rating_value !== undefined) {
                score = parseFloat(r.rating_value);
            } else if (r.answer_text && !isNaN(parseFloat(r.answer_text))) {
                score = parseFloat(r.answer_text);
            }

            if (score !== null && !isNaN(score) && score >= 1 && score <= 5) {
                // Determine category
                let category = r.category;
                if (!category || category === '' || !standardCategories.includes(category)) {
                    const categoryIndex = Math.floor(r.question_order / 3) % 4;
                    category = standardCategories[categoryIndex];
                }

                if (categoryScores[category]) {
                    categoryScores[category].total += score;
                    categoryScores[category].count += 1;
                }
            }
        });

        // Build scores array with all 4 categories
        const scores = standardCategories.map(category => ({
            category,
            value: categoryScores[category].count > 0
                ? (categoryScores[category].total / categoryScores[category].count).toFixed(1)
                : '0.0'
        })).filter(s => parseFloat(s.value) > 0); // Only include categories with scores

        // Calculate overall average
        const totalScore = Object.values(categoryScores).reduce((sum, cat) => sum + cat.total, 0);
        const totalCount = Object.values(categoryScores).reduce((sum, cat) => sum + cat.count, 0);
        const averageScore = totalCount > 0 ? (totalScore / totalCount).toFixed(1) : '0.0';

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
        res.status(500).json({ message: 'Internal server error.' });
    }
};

module.exports = { getDashboardStats, getSummaryCards, getSummaryTable, toggleFollowUp, getUserDetail };
