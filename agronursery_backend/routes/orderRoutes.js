const express = require("express");
const authMiddleware = require("../middleware/authMiddleware");
const Order = require("../models/Order");
const Plant = require("../models/Plant");

const router = express.Router();

// ✅ Place a new order
router.post("/", authMiddleware, async (req, res) => {
  try {
    const { plantId, quantity } = req.body;

    if (!plantId || !quantity) {
      return res.status(400).json({ message: "plantId and quantity are required" });
    }

    // Check if plant exists
    const plant = await Plant.findById(plantId);
    if (!plant) {
      return res.status(404).json({ message: "Plant not found" });
    }

    // Check stock availability
    if (plant.stock < quantity) {
      return res.status(400).json({ message: "Not enough stock available" });
    }

    // Create order
    const order = new Order({
      buyerId: req.user.userId,
      plantId,
      quantity,
      ownerId: plant.ownerId
    });

    const savedOrder = await order.save();

    // Reduce plant stock
    plant.stock -= quantity;
    await plant.save();

    res.status(201).json({
      message: "✅ Order placed successfully",
      order: savedOrder
    });
  } catch (err) {
    console.error("❌ Error placing order:", err);
    res.status(500).json({ message: "Error placing order", error: err.message });
  }
});

// ✅ Get orders by ownerId or buyerId
router.get("/", authMiddleware, async (req, res) => {
  try {
    const { ownerId, buyerId } = req.query;
    let filter = {};

    if (ownerId) {
      filter.ownerId = ownerId;
    } else if (buyerId) {
      filter.buyerId = buyerId;
    } else {
      return res.status(400).json({ message: "Please provide ownerId or buyerId" });
    }

    const orders = await Order.find(filter)
      .populate("buyerId", "name phone")
      .populate("plantId", "name price imageUrl");

    res.status(200).json(orders);
  } catch (err) {
    console.error("❌ Error fetching orders:", err);
    res.status(500).json({ message: "Error fetching orders", error: err.message });
  }
});

// ✅ Get orders for logged-in user (auto-detect role)
router.get("/my-orders", authMiddleware, async (req, res) => {
  try {
    let filter = {};

    if (req.user.role === "owner") {
      // Nursery owner → orders for their plants
      filter.ownerId = req.user.userId;
    } else {
      // Buyer → their purchase orders
      filter.buyerId = req.user.userId;
    }

    const orders = await Order.find(filter)
      .populate("buyerId", "name phone")
      .populate("plantId", "name price imageUrl");

    res.status(200).json(orders);
  } catch (err) {
    console.error("❌ Error fetching my orders:", err);
    res.status(500).json({ message: "Error fetching my orders", error: err.message });
  }
});

// ✅ Update order status (Nursery Owner only)
router.put("/:orderId/status", authMiddleware, async (req, res) => {
  try {
    const { status } = req.body;
    const { orderId } = req.params;

    const allowedStatuses = ["pending", "accepted", "rejected", "completed"];
    if (!allowedStatuses.includes(status)) {
      return res.status(400).json({ message: "Invalid status" });
    }

    const order = await Order.findById(orderId);
    if (!order) {
      return res.status(404).json({ message: "Order not found" });
    }

    // Ensure only the owner can update
    if (order.ownerId.toString() !== req.user.userId) {
      return res.status(403).json({ message: "Not authorized to update this order" });
    }

    order.status = status;
    await order.save();

    res.status(200).json({
      message: `✅ Order status updated to '${status}'`,
      order
    });
  } catch (err) {
    console.error("❌ Error updating order status:", err);
    res.status(500).json({ message: "Error updating order status", error: err.message });
  }
});

module.exports = router;
