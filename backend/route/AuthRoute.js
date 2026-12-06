const router = require("express").Router();

const authController = require("../controller/AuthController");

router.post("/api/auth/login", authController.login);
router.post("/api/auth/register", authController.register);
router.post("/api/auth/token-login", authController.tokenLogin);

module.exports = router;
