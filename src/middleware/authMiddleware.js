const jwt = require('jsonwebtoken');

const authMiddleware = (roles = []) => {
    return (req, res, next) => {
        const token = req.headers.authorization?.split(' ')[1];

        if (!token) {
            return res.status(401).json({ message: 'Access denied. Token not found.' });
        }

        try {
            const decoded = jwt.verify(token, process.env.JWT_SECRET || 'secret_key_il_insight');
            req.user = decoded;

            if (roles.length && !roles.includes(decoded.role)) {
                return res.status(403).json({ message: 'Forbidden. Role not authorized.' });
            }

            next();
        } catch (error) {
            res.status(401).json({ message: 'Invalid token.' });
        }
    };
};

module.exports = authMiddleware;
