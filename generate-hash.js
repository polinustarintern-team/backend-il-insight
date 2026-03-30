const bcrypt = require('bcryptjs');
const fs = require('fs');

const password = 'admin';
const saltRounds = 10;

bcrypt.hash(password, saltRounds, (err, hash) => {
    if (err) {
        console.error('Error hashing password:', err);
        return;
    }
    fs.writeFileSync('hash.txt', hash);
    console.log('Hash written to hash.txt');
});

