const mongoose = require("mongoose");

const orderSchema = new mongoose.Schema({
  plantId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: "Plant",
    required: true
  },
  buyerId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: "User",
    required: true
  },
  ownerId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: "User", // nursery owner
    required: true
  },
  quantity: {
    type: Number,
    required: true,
    min: 1 // ✅ Prevent zero or negative quantities
  },
  totalPrice: {
    type: Number,
    required: true
  },
  status: {
    type: String,
    enum: ["pending", "accepted", "rejected", "completed"], // ✅ More order states
    default: "pending"
  },
  orderDate: {
    type: Date,
    default: Date.now
  }
});

// ✅ Auto-calculate total price before saving
orderSchema.pre("validate", async function (next) {
  if (!this.plantId || !this.quantity) return next();

  try {
    const Plant = mongoose.model("Plant");
    const plant = await Plant.findById(this.plantId);

    if (!plant) {
      return next(new Error("Plant not found for price calculation"));
    }

    this.totalPrice = plant.price * this.quantity;
    next();
  } catch (err) {
    next(err);
  }
});

module.exports = mongoose.model("Order", orderSchema);
