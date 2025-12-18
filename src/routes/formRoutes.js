const express = require('express');
const router = express.Router();
const formController = require('../controllers/formController');
const authMiddleware = require('../middleware/authMiddleware');

// Admin only routes
router.get('/', authMiddleware(['admin']), formController.getAllForms);
router.post('/', authMiddleware(['admin']), formController.createForm);
router.put('/:id', authMiddleware(['admin']), formController.updateForm);
router.delete('/:id', authMiddleware(['admin']), formController.deleteForm);

// Routes accessible by all authenticated users
router.get('/type/:type', authMiddleware(), formController.getFormsByType);
router.get('/:id', authMiddleware(), formController.getFormById);

module.exports = router;
