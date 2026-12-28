const express = require('express');
const router = express.Router();
const { query } = require('../services/db');
const { requireAuth } = require('../middleware/auth');

// GET /api/savings
router.get('/', requireAuth, async (req, res) => {
  try {
    const userId = req.user.sub;
    const result = await query(
      `SELECT id, user_id, amount::numeric as amount, created_at 
       FROM savings_logs 
       WHERE user_id = $1 
       ORDER BY created_at DESC`,
      [userId]
    );
    return res.json(result.rows);
  } catch (error) {
    return res.status(500).json({ detail: error.message });
  }
});

// POST /api/savings
router.post('/', requireAuth, async (req, res) => {
  try {
    const userId = req.user.sub;
    const amount = Number(req.body.amount);

    if (!Number.isFinite(amount) || amount <= 0 || amount > 10000) {
      return res.status(400).json({ detail: 'Valid amount between 1 and 10000 is required' });
    }

    // Secure parameterized query with enforced authenticated user_id
    const result = await query(
      'INSERT INTO savings_logs (user_id, amount) VALUES ($1, $2) RETURNING *',
      [userId, amount]
    );
    return res.json(result.rows);
  } catch (error) {
    return res.status(500).json({ detail: error.message });
  }
});

module.exports = router;
