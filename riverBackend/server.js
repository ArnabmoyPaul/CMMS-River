const path = require('path');
const express = require('express');

const app = express();
app.use(express.json());
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));
app.use('/api', require('./routes/tasks'));
app.use('/api', require('./routes/reports'));
app.use('/api', require('./routes/feed'));
app.use('/api', require('./routes/hq_comments'));
app.use('/api', require('./routes/shelters'));

app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ error: 'internal server error' });
});

const port = process.env.PORT || 3000;
app.listen(port, () => console.log(`river-backend listening on :${port}`));
