const express = require('express');
const router = express.Router();
const { query } = require('../services/db');
const { requireAuth } = require('../middleware/auth');

// GET /api/goals
router.get('/', requireAuth, async (req, res) => {
  try {
    const userId = req.user.sub;
    const result = await query(
      `SELECT id, user_id, title, 
              ROUND(target_amount::numeric)::int as target_amount, 
              ROUND(current_amount::numeric)::int as current_amount, 
              is_completed, icon_name, created_at 
       FROM money_saver_goals 
       WHERE user_id = $1 
       ORDER BY created_at DESC`,
      [userId]
    );
    return res.json(result.rows);
  } catch (error) {
    return res.status(500).json({ detail: error.message });
  }
});

// POST /api/goals (Create or Update goal current_amount)
router.post('/', requireAuth, async (req, res) => {
  try {
    const userId = req.user.sub;
    const { title, target_amount, current_amount, is_completed, icon_name } = req.body;

    if (!title || typeof title !== 'string' || !title.trim() || target_amount === undefined || target_amount === null) {
      return res.status(400).json({ detail: 'Title and target_amount are required' });
    }

    const parsedTarget = Number(target_amount);
    if (!Number.isFinite(parsedTarget) || parsedTarget < 5 || parsedTarget > 10000) {
      return res.status(400).json({ detail: 'target_amount must be between 5 and 10000' });
    }

    const parsedCurrent = current_amount === undefined || current_amount === null ? 0 : Number(current_amount);
    if (!Number.isFinite(parsedCurrent) || parsedCurrent < 0) {
      return res.status(400).json({ detail: 'current_amount must be a non-negative number' });
    }

    const trimmedTitle = title.trim();

    const existing = await query(
      'SELECT id FROM money_saver_goals WHERE user_id = $1 AND title = $2',
      [userId, trimmedTitle]
    );

    let result;
    if (existing.rowCount > 0) {
      result = await query(
        `UPDATE money_saver_goals
         SET current_amount = $1, is_completed = $2, target_amount = $3
         WHERE id = $4 RETURNING *`,
        [parsedCurrent, Boolean(is_completed), parsedTarget, existing.rows[0].id]
      );
    } else {
      result = await query(
        `INSERT INTO money_saver_goals (user_id, title, target_amount, current_amount, is_completed, icon_name)
         VALUES ($1, $2, $3, $4, $5, $6) RETURNING *`,
        [userId, trimmedTitle, parsedTarget, parsedCurrent, Boolean(is_completed), icon_name || 'star']
      );
    }
    return res.json(result.rows[0]);
  } catch (error) {
    return res.status(500).json({ detail: error.message });
  }
});

// DELETE /api/goals
router.delete('/', requireAuth, async (req, res) => {
  try {
    const userId = req.user.sub;
    const { title, id } = req.body;
    if (id) {
      await query('DELETE FROM money_saver_goals WHERE user_id = $1 AND id = $2', [userId, id]);
    } else if (title) {
      await query('DELETE FROM money_saver_goals WHERE user_id = $1 AND title = $2', [userId, title]);
    } else {
      return res.status(400).json({ detail: 'id or title required' });
    }
    return res.json({ status: 'ok', message: 'Goal deleted' });
  } catch (error) {
    return res.status(500).json({ detail: error.message });
  }
});

module.exports = router;
