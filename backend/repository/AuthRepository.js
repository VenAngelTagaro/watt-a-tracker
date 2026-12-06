const pool = require("../config/db.js");

const authRepository = {
  getUserById: async (id) => {
    const queryText =
      "SELECT id, email, first_name, last_name FROM USERS WHERE id = $1";
    const values = [id];

    const result = await pool.query(queryText, values);

    return result.rows[0];
  },

  loginUser: async (email) => {
    const queryText =
      "SELECT id, email, password_hash, first_name, last_name FROM USERS WHERE email = $1";
    const values = [email];

    const result = await pool.query(queryText, values);

    return result.rows[0];
  },

  addUser: async (userId, firstName, lastName, email, password) => {
    try {
      const values = [userId, firstName, lastName, email, password];
      const queryText =
        "INSERT INTO USERS (id, first_name, last_name, email, password_hash) VALUES ($1, $2, $3, $4, $5) RETURNING id, first_name, last_name, email";

      const result = await pool.query(queryText, values);

      return result.rows[0];
    } catch (error) {
      if (error.code === "23505") {
        throw new Error("DUPLICATE");
      }

      throw error;
    }
  },
};

module.exports = authRepository;
