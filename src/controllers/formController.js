const db = require('../config/db');

// Get all forms
const getAllForms = async (req, res) => {
    try {
        const [forms] = await db.execute(`
            SELECT f.*, u.name as creator_name,
                (SELECT COUNT(*) FROM questions q WHERE q.form_id = f.id) as question_count
            FROM forms f
            LEFT JOIN users u ON f.created_by = u.id
            ORDER BY f.created_at DESC
        `);
        res.json({ forms });
    } catch (error) {
        console.error('Get forms error:', error);
        res.status(500).json({ message: 'Internal server error.' });
    }
};

// Get form by ID with questions
const getFormById = async (req, res) => {
    try {
        const { id } = req.params;

        const [forms] = await db.execute('SELECT * FROM forms WHERE id = ?', [id]);
        if (forms.length === 0) {
            return res.status(404).json({ message: 'Form not found.' });
        }

        const [questions] = await db.execute(`
            SELECT * FROM questions WHERE form_id = ? ORDER BY \`order\`
        `, [id]);

        // Get options for each question
        for (let question of questions) {
            const [options] = await db.execute(`
                SELECT * FROM question_options WHERE question_id = ? ORDER BY \`order\`
            `, [question.id]);
            question.options = options.map(o => o.text);
        }

        res.json({
            form: forms[0],
            questions
        });
    } catch (error) {
        console.error('Get form error:', error);
        res.status(500).json({ message: 'Internal server error.' });
    }
};

// Create new form with questions
const createForm = async (req, res) => {
    const connection = await db.getConnection();
    try {
        await connection.beginTransaction();

        const { title, description, type, questions } = req.body;
        const userId = req.user.id;

        // Insert form
        const [formResult] = await connection.execute(`
            INSERT INTO forms (title, description, type, status, created_by)
            VALUES (?, ?, ?, 'published', ?)
        `, [title, description || '', type || 'mentor_to_mentor', userId]);

        const formId = formResult.insertId;

        // Insert questions
        for (let i = 0; i < questions.length; i++) {
            const q = questions[i];
            const [questionResult] = await connection.execute(`
                INSERT INTO questions (form_id, text, type, is_required, category, \`order\`)
                VALUES (?, ?, ?, ?, ?, ?)
            `, [formId, q.text, q.type || 'multiple_choice', q.required ? 1 : 0, q.category || null, i]);

            const questionId = questionResult.insertId;

            // Insert options if any
            if (q.options && q.options.length > 0) {
                for (let j = 0; j < q.options.length; j++) {
                    await connection.execute(`
                        INSERT INTO question_options (question_id, text, \`order\`)
                        VALUES (?, ?, ?)
                    `, [questionId, q.options[j], j]);
                }
            }
        }

        await connection.commit();
        res.status(201).json({ message: 'Form created successfully.', formId });
    } catch (error) {
        await connection.rollback();
        console.error('Create form error:', error);
        res.status(500).json({ message: 'Internal server error.' });
    } finally {
        connection.release();
    }
};

// Update form
const updateForm = async (req, res) => {
    try {
        const { id } = req.params;
        const { title, description, status } = req.body;

        await db.execute(`
            UPDATE forms SET title = ?, description = ?, status = ?
            WHERE id = ?
        `, [title, description, status, id]);

        res.json({ message: 'Form updated successfully.' });
    } catch (error) {
        console.error('Update form error:', error);
        res.status(500).json({ message: 'Internal server error.' });
    }
};

// Delete form
const deleteForm = async (req, res) => {
    try {
        const { id } = req.params;
        await db.execute('DELETE FROM forms WHERE id = ?', [id]);
        res.json({ message: 'Form deleted successfully.' });
    } catch (error) {
        console.error('Delete form error:', error);
        res.status(500).json({ message: 'Internal server error.' });
    }
};

// Get forms by type (for mentor/management feedback pages)
const getFormsByType = async (req, res) => {
    try {
        const { type } = req.params;

        const [forms] = await db.execute(`
            SELECT f.* FROM forms f
            WHERE f.type = ? AND f.status = 'published'
            ORDER BY f.created_at DESC
        `, [type]);

        // Get questions for each form
        for (let form of forms) {
            const [questions] = await db.execute(`
                SELECT * FROM questions WHERE form_id = ? ORDER BY \`order\`
            `, [form.id]);

            for (let question of questions) {
                const [options] = await db.execute(`
                    SELECT * FROM question_options WHERE question_id = ? ORDER BY \`order\`
                `, [question.id]);
                question.options = options.map(o => o.text);
            }

            form.questions = questions;
        }

        res.json({ forms });
    } catch (error) {
        console.error('Get forms by type error:', error);
        res.status(500).json({ message: 'Internal server error.' });
    }
};

module.exports = { getAllForms, getFormById, createForm, updateForm, deleteForm, getFormsByType };
