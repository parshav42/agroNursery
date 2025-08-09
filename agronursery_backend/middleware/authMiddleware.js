const jwt = require("jsonwebtoken");

module.exports = function (req, res, next) {
  // ✅ Expect token in Authorization header as: "Bearer <token>"
  const token = req.header("Authorization")?.replace("Bearer ", "");

  if (!token) {
    return res.status(401).json({ message: "Access denied. No token provided." });
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = decoded; // ✅ contains userId, role, etc.
    next();
  } catch (err) {
    return res.status(401).json({ message: "Invalid or expired token." });
  }
};
