
const express = require('express');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const Student = require('./Student');
const router = express.Router();
const JWT_SECRET = 'supersecret';

// Inscription
router.post('/register', async (req, res) => {
  const { email, password, name } = req.body;
  const existingUser = await Student.findOne({ email });
  if (existingUser) return res.status(400).json({ message: 'Utilisateur déjà existant.' });
  const hash = await bcrypt.hash(password, 10);
  const student = new Student({ email, password: hash, name });
  await student.save();
  res.json({ success: true });
});

// Connexion
router.post('/login', async (req, res) => {
  const { email, password } = req.body;
  const student = await Student.findOne({ email });
  if (!student || !(await bcrypt.compare(password, student.password))) {
    return res.status(401).json({ error: 'Identifiants invalides' });
  }
  const token = jwt.sign({ id: student._id, email: student.email }, JWT_SECRET);
  res.json({ token, student: { id: student._id, name: student.name, email: student.email } });
});

module.exports = router;
