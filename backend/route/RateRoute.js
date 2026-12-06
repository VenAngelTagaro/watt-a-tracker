const express = require("express");
const router = express.Router();

const rateController = require("../controller/RateController");

router.get("/api/rates", rateController.getRates);

module.exports = router;
