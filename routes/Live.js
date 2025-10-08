// server/models/Live.js
const mongoose = require('mongoose');
const LiveSchema = new mongoose.Schema({
  title: String,
  description: String,
  student: { type: mongoose.Schema.Types.ObjectId, ref: 'Student' },
  isActive: Boolean,
  videoUrl: String,
  createdAt: { type: Date, default: Date.now }
});
module.exports = mongoose.model('Live', LiveSchema);
