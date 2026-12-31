const express = require('express');
const {
  getStations,
  getStationStats,
  getStationById,
  createStation,
  updateStation,
  deleteStation,
  getStationReviews,
  addStationReview,
} = require('../controllers/stationController');

const router = express.Router();

router.get('/stats', getStationStats);
router.get('/', getStations);
router.get('/:id/reviews', getStationReviews);
router.post('/:id/reviews', addStationReview);
router.get('/:id', getStationById);
router.post('/', createStation);
router.put('/:id', updateStation);
router.delete('/:id', deleteStation);

module.exports = router;
