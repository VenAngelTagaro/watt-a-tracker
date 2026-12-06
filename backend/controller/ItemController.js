const itemRepository = require("../repository/ItemRepository");

// helper
const token = require("../helper/jsonToken.js");

const itemController = {
  getCategories: async (req, res) => {
    try {
      const userId = token.getUserId(req);
      if (!userId) {
        return res
          .status(401)
          .json({ message: "Unauthorized", success: false });
      }

      const categories = await itemRepository.getCategories(userId);

      return res.status(200).json({
        success: true,
        categories: categories.map((c) => ({ id: c.id, name: c.name })),
      });
    } catch (error) {
      console.error("Error getting categories:", error);
      return res
        .status(500)
        .json({ message: "Internal server error.", success: false });
    }
  },

  getItems: async (req, res) => {
    try {
      const userId = token.getUserId(req);
      if (!userId) {
        return res
          .status(401)
          .json({ message: "Unauthorized", success: false });
      }

      const items = await itemRepository.getItems(userId);

      return res.status(200).json({
        success: true,
        items: items.map((i) => ({
          id: i.id,
          name: i.name,
          category: i.category,
          wattAmount: i.watt_amount,
          quantity: i.quantity,
          hoursUsage: i.hours_usage,
          dailyKwh: i.daily_kwh,
        })),
      });
    } catch (error) {
      console.error("Error getting items:", error);
      return res
        .status(500)
        .json({ message: "Internal server error.", success: false });
    }
  },

  addItem: async (req, res) => {
    try {
      const userId = token.getUserId(req);
      if (!userId) {
        return res
          .status(401)
          .json({ message: "Unauthorized", success: false });
      }

      const { name, category, wattAmount, quantity, hoursUsage } = req.body;

      if (!name?.trim() || !category?.trim() || !wattAmount || !hoursUsage) {
        return res
          .status(400)
          .json({ message: "Please fill the required infos.", success: false });
      }

      const qty = quantity || 1;

      if (wattAmount <= 0 || hoursUsage <= 0 || hoursUsage > 24 || qty < 1) {
        return res
          .status(400)
          .json({ message: "Please enter valid numbers.", success: false });
      }

      const result = await itemRepository.addItem(
        userId,
        category.trim(),
        name.trim(),
        wattAmount,
        qty,
        hoursUsage,
      );

      return res.status(201).json({ message: result, success: true });
    } catch (error) {
      console.error("Error adding item:", error);
      return res
        .status(500)
        .json({ message: "Internal server error.", success: false });
    }
  },

  updateItem: async (req, res) => {
    try {
      const userId = token.getUserId(req);
      if (!userId) {
        return res
          .status(401)
          .json({ message: "Unauthorized", success: false });
      }

      const itemId = parseInt(req.params.id, 10);
      const { name, category, wattAmount, quantity, hoursUsage } = req.body;

      if (
        Number.isNaN(itemId) ||
        !name?.trim() ||
        !category?.trim() ||
        !wattAmount ||
        !hoursUsage
      ) {
        return res
          .status(400)
          .json({ message: "Please fill the required infos.", success: false });
      }

      const qty = quantity || 1;

      if (wattAmount <= 0 || hoursUsage <= 0 || hoursUsage > 24 || qty < 1) {
        return res
          .status(400)
          .json({ message: "Please enter valid numbers.", success: false });
      }

      const result = await itemRepository.updateItem(
        userId,
        itemId,
        category.trim(),
        name.trim(),
        wattAmount,
        qty,
        hoursUsage,
      );

      if (!result) {
        return res
          .status(404)
          .json({ message: "Item not found.", success: false });
      }

      return res.status(200).json({ message: "Item updated.", success: true });
    } catch (error) {
      console.error("Error updating item:", error);
      return res
        .status(500)
        .json({ message: "Internal server error.", success: false });
    }
  },

  deleteItem: async (req, res) => {
    try {
      const userId = token.getUserId(req);
      if (!userId) {
        return res
          .status(401)
          .json({ message: "Unauthorized", success: false });
      }

      const itemId = parseInt(req.params.id, 10);
      if (Number.isNaN(itemId)) {
        return res
          .status(400)
          .json({ message: "Invalid item.", success: false });
      }

      const result = await itemRepository.deleteItem(userId, itemId);

      if (!result) {
        return res
          .status(404)
          .json({ message: "Item not found.", success: false });
      }

      return res.status(200).json({ message: "Item removed.", success: true });
    } catch (error) {
      console.error("Error deleting item:", error);
      return res
        .status(500)
        .json({ message: "Internal server error.", success: false });
    }
  },
};

module.exports = itemController;
