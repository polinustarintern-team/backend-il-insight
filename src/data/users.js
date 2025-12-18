const bcrypt = require('bcryptjs');

// Password dasar untuk semua user dummy: "password123"
const hashedPassword = bcrypt.hashSync('password123', 10);

const users = [
    {
        id: 1,
        username: 'admin',
        password: hashedPassword,
        role: 'admin',
        name: 'Super Admin'
    },
    {
        id: 2,
        username: 'mentor',
        password: hashedPassword,
        role: 'mentor',
        name: 'Walid (Mentor)'
    },
    {
        id: 3,
        username: 'manajemen',
        password: hashedPassword,
        role: 'manajemen',
        name: 'Dewi (Manajemen)'
    }
];

module.exports = users;
