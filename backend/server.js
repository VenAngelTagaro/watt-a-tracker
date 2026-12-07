require("dotenv").config();
const express = require("express");
const app = express();
const cors = require("cors");

const authRouter = require("./route/AuthRoute");
const itemRouter = require("./route/ItemRoute");
const rateRouter = require("./route/RateRoute");
require("./config/db.js");

app.use(cors({ origin: process.env.FRONTEND_URL || "http://localhost:8000" }));
app.use(express.json());

app.use(rateRouter);
app.use(authRouter);
app.use(itemRouter);

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`Server is listening to port ${PORT}`);
});
