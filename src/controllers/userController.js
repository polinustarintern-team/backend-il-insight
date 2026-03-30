const db = require('../config/db');
const bcrypt = require('bcryptjs');

// Get all users
const getAllUsers = async (req, res) => {
    try {
        const [users] = await db.execute(`
            SELECT id, username, email, name, role, division, position, status, avatar_url, created_at
            FROM users
            ORDER BY created_at DESC
        `);
        res.json({ users });
    } catch (error) {
        console.error('Get users error:', error);
        res.status(500).json({ message: 'Internal server error.' });
    }
};

// Get user by ID
const getUserById = async (req, res) => {
    try {
        const { id } = req.params;
        const [users] = await db.execute(`
            SELECT id, username, email, name, role, division, position, status, avatar_url, created_at
            FROM users WHERE id = ?
        `, [id]);

        if (users.length === 0) {
            return res.status(404).json({ message: 'User not found.' });
        }

        res.json({ user: users[0] });
    } catch (error) {
        console.error('Get user error:', error);
        res.status(500).json({ message: 'Internal server error.' });
    }
};

// Create new user
const createUser = async (req, res) => {
    try {
        const { username, email, password, name, role, division, position } = req.body;

        // Check if username or email exists
        const [existing] = await db.execute(
            'SELECT id FROM users WHERE username = ? OR email = ?',
            [username, email]
        );

        if (existing.length > 0) {
            return res.status(400).json({ message: 'Username or email already in use.' });
        }

        // Hash password
        const hashedPassword = await bcrypt.hash(password || 'password123', 10);

        const [result] = await db.execute(`
            INSERT INTO users (username, email, password, name, role, division, position, status)
            VALUES (?, ?, ?, ?, ?, ?, ?, 'active')
        `, [username, email, hashedPassword, name, role || 'mentor', division || '', position || '']);

        res.status(201).json({
            message: 'User created successfully.',
            userId: result.insertId
        });
    } catch (error) {
        console.error('Create user error:', error);
        res.status(500).json({ message: 'Internal server error.' });
    }
};

// Update user
const updateUser = async (req, res) => {
    try {
        const { id } = req.params;
        const { username, email, name, role, division, position, status, password } = req.body;

        let query = `
            UPDATE users SET username = ?, email = ?, name = ?, role = ?, division = ?, position = ?, status = ?
        `;
        let params = [username, email, name, role, division, position, status];

        // If password provided, update it too
        if (password && password.trim() !== '') {
            const hashedPassword = await bcrypt.hash(password, 10);
            query += `, password = ?`;
            params.push(hashedPassword);
        }

        query += ` WHERE id = ?`;
        params.push(id);

        await db.execute(query, params);

        res.json({ message: 'User updated successfully.' });
    } catch (error) {
        console.error('Update user error:', error);
        res.status(500).json({ message: 'Internal server error.' });
    }
};

// Delete user
const deleteUser = async (req, res) => {
    try {
        const { id } = req.params;

        // Prevent deleting self
        if (req.user.id === parseInt(id)) {
            return res.status(400).json({ message: 'Cannot delete your own account.' });
        }

        await db.execute('DELETE FROM users WHERE id = ?', [id]);
        res.json({ message: 'User deleted successfully.' });
    } catch (error) {
        console.error('Delete user error:', error);
        res.status(500).json({ message: 'Internal server error.' });
    }
};

// Search users
const searchUsers = async (req, res) => {
    try {
        const { q } = req.query;
        const searchTerm = `%${q}%`;

        const [users] = await db.execute(`
            SELECT id, username, email, name, role, division, position, status, avatar_url
            FROM users
            WHERE name LIKE ? OR username LIKE ? OR email LIKE ?
            ORDER BY name
        `, [searchTerm, searchTerm, searchTerm]);

        res.json({ users });
    } catch (error) {
        console.error('Search users error:', error);
        res.status(500).json({ message: 'Internal server error.' });
    }
};

module.exports = { getAllUsers, getUserById, createUser, updateUser, deleteUser, searchUsers };
