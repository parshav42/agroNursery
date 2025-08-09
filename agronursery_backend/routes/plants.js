const express = require("express");
const multer = require("multer");
const path = require("path");
const Plant = require("../models/Plant");
const authMiddleware = require("../middleware/authMiddleware"); // ✅ Protect routes

const router = express.Router();

// ✅ Configure Multer storage for uploaded images
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, path.join(__dirname, "../uploads")); // store in /uploads
  },
  filename: (req, file, cb) => {
    cb(null, Date.now() + path.extname(file.originalname)); // unique file name
  }
});

const upload = multer({ storage });

// ✅ Add plant (with image upload & authentication)
router.post("/add", authMiddleware, upload.single("image"), async (req, res) => {
  try {
    const { name, price, description } = req.body;
    const ownerId = req.user.id; // ✅ Get ownerId from token

    if (!name || !price) {
      return res.status(400).json({ message: "Name and price are required" });
    }

    const imageUrl = req.file ? `/uploads/${req.file.filename}` : "";

    const plant = new Plant({
      name,
      price,
      description: description || "",
      imageUrl,
      ownerId
    });

    const savedPlant = await plant.save();
    res.status(201).json({ message: "✅ Plant added successfully", plant: savedPlant });
  } catch (err) {
    console.error("❌ Error adding plant:", err);
    res.status(500).json({ message: "Error adding plant", error: err.message });
  }
});

// ✅ Get all plants (Public)
router.get("/", async (req, res) => {
  try {
    const plants = await Plant.find();
    res.status(200).json(plants);
  } catch (err) {
    console.error("❌ Error fetching plants:", err);
    res.status(500).json({ message: "Error fetching plants", error: err.message });
  }
});

// ✅ Serve uploaded images
router.use("/uploads", express.static(path.join(__dirname, "../uploads")));

module.exports = router;
