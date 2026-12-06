const express = require("express");
const router = express.Router();

const itemController = require("../controller/ItemController");

router.get("/api/items/categories", itemController.getCategories);
router.get("/api/items", itemController.getItems);
router.post("/api/items", itemController.addItem);
router.put("/api/items/:id", itemController.updateItem);
router.delete("/api/items/:id", itemController.deleteItem);

module.exports = router;
