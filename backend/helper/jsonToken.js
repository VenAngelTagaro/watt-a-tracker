const jwt = require("jsonwebtoken");

const token = {
  create: (userId) => {
    return jwt.sign({ id: userId }, process.env.JWT_SECRET, {
      expiresIn: "7d",
    });
  },

  getUserId: (req) => {
    const header = req.headers.authorization || "";
    const value = header.startsWith("Bearer ") ? header.slice(7) : null;
    if (!value) return null;

    try {
      return jwt.verify(value, process.env.JWT_SECRET).id;
    } catch {
      return null;
    }
  },
};

module.exports = token;
