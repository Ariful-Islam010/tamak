/**
 * Savings & Goals Route Validation Tests (Mocked DB, zero external dependency)
 * Run: npm test
 */

const mockQuery = jest.fn();
jest.mock('../services/db', () => ({
  query: (...args) => mockQuery(...args),
}));

jest.mock('../middleware/auth', () => ({
  requireAuth: (req, res, next) => {
    req.user = { sub: 'test-user-uuid' };
    next();
  },
}));

const savingsRouter = require('../routes/savings');
const goalsRouter = require('../routes/goals');

function findHandler(router, method, path) {
  const layer = router.stack.find(
    (l) => l.route && l.route.path === path && l.route.methods[method]
  );
  // Last function in stack is the route handler after requireAuth
  return layer.route.stack[layer.route.stack.length - 1].handle;
}

function createMockRes() {
  const res = {
    statusCode: 200,
    body: null,
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(data) {
      this.body = data;
      return this;
    },
  };
  return res;
}

describe('Savings Routes Validation', () => {
  beforeEach(() => {
    mockQuery.mockReset();
  });

  const postSavings = findHandler(savingsRouter, 'post', '/');

  test('rejects 0, negative, NaN, and >10000 amounts with 400', async () => {
    for (const amount of [0, -100, 'abc', 10001, null]) {
      const res = createMockRes();
      await postSavings({ user: { sub: 'u1' }, body: { amount } }, res);
      expect(res.statusCode).toBe(400);
    }
    expect(mockQuery).not.toHaveBeenCalled();
  });

  test('accepts 3 valid sequential savings additions totaling 550', async () => {
    const amounts = [100, 200, 250];
    let total = 0;

    for (const amount of amounts) {
      mockQuery.mockResolvedValueOnce({
        rows: [{ id: `id-${amount}`, user_id: 'u1', amount }],
      });
      const res = createMockRes();
      await postSavings({ user: { sub: 'u1' }, body: { amount } }, res);
      expect(res.statusCode).toBe(200);
      total += res.body[0].amount;
    }

    expect(total).toBe(550);
    expect(mockQuery).toHaveBeenCalledTimes(3);
  });
});

describe('Goals Routes Validation', () => {
  beforeEach(() => {
    mockQuery.mockReset();
  });

  const postGoals = findHandler(goalsRouter, 'post', '/');

  test('rejects missing title or out-of-range target_amount with 400', async () => {
    const invalidBodies = [
      { title: '', target_amount: 100 },
      { title: 'Book', target_amount: 4 },
      { title: 'Book', target_amount: 10001 },
      { title: 'Book', target_amount: 100, current_amount: -5 },
    ];
    for (const body of invalidBodies) {
      const res = createMockRes();
      await postGoals({ user: { sub: 'u1' }, body }, res);
      expect(res.statusCode).toBe(400);
    }
    expect(mockQuery).not.toHaveBeenCalled();
  });

  test('creates new goal and updates existing goal progress', async () => {
    mockQuery.mockResolvedValueOnce({ rowCount: 0, rows: [] });
    mockQuery.mockResolvedValueOnce({
      rows: [{ id: 'g1', title: 'Cycle Light', target_amount: 300, current_amount: 0, is_completed: false }],
    });
    const res1 = createMockRes();
    await postGoals({ user: { sub: 'u1' }, body: { title: 'Cycle Light', target_amount: 300 } }, res1);
    expect(res1.statusCode).toBe(200);
    expect(res1.body.target_amount).toBe(300);

    mockQuery.mockResolvedValueOnce({ rowCount: 1, rows: [{ id: 'g1' }] });
    mockQuery.mockResolvedValueOnce({
      rows: [{ id: 'g1', title: 'Cycle Light', target_amount: 300, current_amount: 300, is_completed: true }],
    });
    const res2 = createMockRes();
    await postGoals(
      { user: { sub: 'u1' }, body: { title: 'Cycle Light', target_amount: 300, current_amount: 300, is_completed: true } },
      res2
    );
    expect(res2.statusCode).toBe(200);
    expect(res2.body.is_completed).toBe(true);
  });
});
