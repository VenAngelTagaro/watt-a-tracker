const pool = require("../config/db.js");

const itemRepository = {
  getCategories: async (userId) => {
    const queryText =
      "SELECT id, name FROM categories WHERE user_id = $1 ORDER BY name";
    const values = [userId];

    const result = await pool.query(queryText, values);

    return result.rows;
  },

  getItems: async (userId) => {
    const queryText = `
      SELECT i.id, i.name, c.name AS category,
             i.watt_amount::float8 AS watt_amount,
             i.quantity,
             i.hours_usage::float8 AS hours_usage,
             (i.watt_amount * i.quantity * i.hours_usage / 1000)::float8 AS daily_kwh
      FROM items i
      JOIN categories c ON c.id = i.category_id
      WHERE i.user_id = $1
      ORDER BY i.created_at DESC`;
    const values = [userId];

    const result = await pool.query(queryText, values);

    return result.rows;
  },

  addItem: async (
    userId,
    categoryName,
    name,
    wattAmount,
    quantity,
    hoursUsage,
  ) => {
    const client = await pool.connect();

    try {
      await client.query("BEGIN");

      const category = await client.query(
        `INSERT INTO categories (user_id, name) VALUES ($1, $2)
         ON CONFLICT (user_id, name) DO UPDATE SET name = EXCLUDED.name
         RETURNING id, name`,
        [userId, categoryName],
      );

      const item = await client.query(
        `INSERT INTO items (user_id, category_id, name, watt_amount, quantity, hours_usage)
         VALUES ($1, $2, $3, $4, $5, $6)
         RETURNING id, name, watt_amount::float8 AS watt_amount, quantity, hours_usage::float8 AS hours_usage`,
        [userId, category.rows[0].id, name, wattAmount, quantity, hoursUsage],
      );

      await client.query("COMMIT");

      return { ...item.rows[0], category: category.rows[0].name };
    } catch (error) {
      await client.query("ROLLBACK");
      throw error;
    } finally {
      client.release();
    }
  },

  updateItem: async (
    userId,
    itemId,
    categoryName,
    name,
    wattAmount,
    quantity,
    hoursUsage,
  ) => {
    const client = await pool.connect();

    try {
      await client.query("BEGIN");

      const category = await client.query(
        `INSERT INTO categories (user_id, name) VALUES ($1, $2)
         ON CONFLICT (user_id, name) DO UPDATE SET name = EXCLUDED.name
         RETURNING id`,
        [userId, categoryName],
      );

      const item = await client.query(
        `UPDATE items
         SET category_id = $1, name = $2, watt_amount = $3, quantity = $4, hours_usage = $5
         WHERE id = $6 AND user_id = $7
         RETURNING id`,
        [
          category.rows[0].id,
          name,
          wattAmount,
          quantity,
          hoursUsage,
          itemId,
          userId,
        ],
      );

      await client.query("COMMIT");

      return item.rows[0];
    } catch (error) {
      await client.query("ROLLBACK");
      throw error;
    } finally {
      client.release();
    }
  },

  deleteItem: async (userId, itemId) => {
    const queryText =
      "DELETE FROM items WHERE id = $1 AND user_id = $2 RETURNING id";
    const values = [itemId, userId];

    const result = await pool.query(queryText, values);

    return result.rows[0];
  },
};

module.exports = itemRepository;
