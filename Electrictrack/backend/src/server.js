const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');
const { connectDB } = require('./config/db');
const stationRoutes = require('./routes/stationRoutes');

dotenv.config();

const app = express();
const PORT = process.env.PORT || 5000;

app.use(cors());
app.use(express.json());

app.get('/', (_req, res) => {
  res.json({
    message: 'Welcome to Electrictrack API',
    health: '/api/health',
    stations: '/api/stations',
  });
});

app.get('/api/health', (_req, res) => {
  res.json({ status: 'ok', service: 'Electrictrack API', storage: 'local-json' });
});

app.use('/api/stations', stationRoutes);

app.use((_req, res) => {
  res.status(404).json({ message: 'Route not found' });
});

connectDB().then(() => {
  app.listen(PORT, () => {
    console.log(`Electrictrack API running on http://localhost:${PORT}`);
  });
});
