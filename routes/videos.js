const express = require('express');
const router = express.Router();
const multer = require('multer');
const Video = require('./Video');

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, 'uploads/'),
  filename: (req, file, cb) => cb(null, Date.now() + '-' + file.originalname)
});
const upload = multer({ storage });

// Upload vidéo
router.post('/', upload.fields([{ name: 'video' }, { name: 'image' }]), async (req, res) => {
  const { title, description, studentId } = req.body;
  const videoFile = req.files['video']?.[0];
  const imageFile = req.files['image']?.[0];
  const video = new Video({
    title,
    description,
    image: imageFile ? '/uploads/' + imageFile.filename : '',
    videoUrl: videoFile ? '/uploads/' + videoFile.filename : '',
    student: studentId
  });
  await video.save();
  res.json(video);
});

// Liste des vidéos
router.get('/', async (req, res) => {
  const videos = await Video.find().populate('student');
  res.json(videos);
});


// Modifier une vidéo
router.put('/:id', async (req, res) => {
  const { title, description } = req.body;
  const video = await Video.findByIdAndUpdate(
    req.params.id,
    { title, description },
    { new: true }
  );
  if (!video) return res.status(404).json({ message: 'Vidéo non trouvée.' });
  res.json(video);
});

// Supprimer une vidéo
router.delete('/:id', async (req, res) => {
  const video = await Video.findByIdAndDelete(req.params.id);
  if (!video) return res.status(404).json({ message: 'Vidéo non trouvée.' });
  res.json({ message: 'Vidéo supprimée.' });
});

module.exports = router;
