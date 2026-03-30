const bcrypt = require('bcryptjs');
const mysql = require('mysql2/promise');
require('dotenv').config();

async function resetAdminPassword() {
    const newPassword = 'admin';
    const hashedPassword = await bcrypt.hash(newPassword, 10);

    const connection = await mysql.createConnection({
        host: process.env.DB_HOST || 'localhost',
        port: process.env.DB_PORT || 3306,
        user: process.env.DB_USER || 'root',
        password: process.env.DB_PASSWORD || '',
        database: process.env.DB_NAME || 'il_insight_db',
    });

    // Cek semua user dengan role admin
    const [admins] = await connection.execute(
        "SELECT id, username, email, name, role FROM users WHERE role = 'admin'"
    );

    if (admins.length === 0) {
        console.log('Tidak ada user dengan role admin ditemukan!');
        await connection.end();
        return;
    }

    console.log('Admin user ditemukan:');
    admins.forEach(a => console.log(` - ID: ${a.id}, username: ${a.username}, email: ${a.email}, name: ${a.name}`));

    // Update semua admin password menjadi 'admin'
    const [result] = await connection.execute(
        "UPDATE users SET password = ? WHERE role = 'admin'",
        [hashedPassword]
    );

    console.log(`\nPassword berhasil direset untuk ${result.affectedRows} admin!`);
    console.log(`\nCredential baru:`);
    admins.forEach(a => {
        console.log(` - Username: ${a.username} | Password: ${newPassword}`);
    });

    await connection.end();
}

resetAdminPassword().catch(err => {
    console.error('Error:', err.message);
    process.exit(1);
});
