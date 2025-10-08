// server/models/Student.js
const mongoose = require('mongoose');
const StudentSchema = new mongoose.Schema({
  email: String,
  password: String,
  name: String
});
module.exports = mongoose.model('Student', StudentSchema);
