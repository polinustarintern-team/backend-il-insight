const express = require('express');
const router = express.Router();
const adminController = require('../controllers/adminController');
const authMiddleware = require('../middleware/authMiddleware');

// Protect all admin routes
router.use(authMiddleware(['admin']));

// Dashboard
router.get('/dashboard/stats', adminController.getDashboardStats);

// Summary
router.get('/summary/cards', adminController.getSummaryCards);
router.get('/summary/table', adminController.getSummaryTable);
router.patch('/summary/follow-up/:userId', adminController.toggleFollowUp);

// User Detail Analysis
router.get('/user/:userId/detail', adminController.getUserDetail);

module.exports = router;
