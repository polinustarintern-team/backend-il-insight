const express = require('express');
const router = express.Router();
const feedbackController = require('../controllers/feedbackController');
const authMiddleware = require('../middleware/authMiddleware');

// All routes require authentication
router.use(authMiddleware());

// Dashboard and summary
router.get('/dashboard', feedbackController.getDashboardStats);
router.get('/summary', feedbackController.getSummaryData);

// Receiver selection
router.get('/receivers', feedbackController.getPotentialReceivers);
router.get('/status', feedbackController.getFeedbackStatus);

// Feedback submission and history
router.post('/submit', feedbackController.submitFeedback);
router.get('/history', feedbackController.getFeedbackHistory);

module.exports = router;
