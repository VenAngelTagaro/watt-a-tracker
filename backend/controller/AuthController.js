const { randomUUID } = require("node:crypto");
const authRepository = require("../repository/AuthRepository");

// helper
const bcrypt = require("../helper/bcrypt.js");
const token = require("../helper/jsonToken.js");

const authController = {
  tokenLogin: async (req, res) => {
    try {
      const userId = token.getUserId(req);
      if (!userId) {
        return res
          .status(401)
          .json({ message: "Unauthorized", success: false });
      }

      const user = await authRepository.getUserById(userId);

      if (!user) {
        return res
          .status(401)
          .json({ message: "Unauthorized", success: false });
      }

      return res.status(200).json({
        success: true,
        user: {
          id: user.id,
          email: user.email,
          firstName: user.first_name,
          lastName: user.last_name,
        },
      });
    } catch (error) {
      console.error("Error in tokenLogin:", error);
      return res
        .status(500)
        .json({ message: "Internal server error.", success: false });
    }
  },

  login: async (req, res) => {
    try {
      const { email, password } = req.body;
      if (!email || !password) {
        return res
          .status(400)
          .json({ message: "Please fill the required infos.", success: false });
      }

      const result = await authRepository.loginUser(email);

      if (!result) {
        return res
          .status(401)
          .json({ message: "Invalid email or password.", success: false });
      }

      const passwordMatch = await bcrypt.verifyPassword(
        password,
        result.password_hash,
      );

      if (!passwordMatch)
        return res
          .status(401)
          .json({ message: "Invalid email or password.", success: false });

      return res.status(200).json({
        message: "Login successful",
        success: true,
        token: token.create(result.id),
        user: {
          id: result.id,
          email: result.email,
          firstName: result.first_name,
          lastName: result.last_name,
        },
      });
    } catch (error) {
      console.error("Error creating user:", error);
      return res
        .status(500)
        .json({ message: "Internal server errror.", success: false });
    }
  },
  register: async (req, res) => {
    try {
      const { firstName, lastName, email, password } = req.body;

      if (!firstName || !lastName || !email || !password) {
        return res
          .status(400)
          .json({ message: "Please fill the required infos.", success: false });
      }

      const randomId = randomUUID();

      const result = await authRepository.addUser(
        randomId,
        firstName,
        lastName,
        email,
        await bcrypt.hashPassword(password),
      );

      return res.status(201).json({ message: result, success: true });
    } catch (error) {
      if (error.message === "DUPLICATE") {
        return res.status(409).json({
          message: "An account is already using this email.",
          success: false,
        });
      }

      console.error("Error creating user:", error);
      return res
        .status(500)
        .json({ message: "Internal server errror.", success: false });
    }
  },
};

module.exports = authController;
