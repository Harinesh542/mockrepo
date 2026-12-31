const { readDb, writeDb } = require('../config/db');

function haversineDistanceKm(lat1, lon1, lat2, lon2) {
  const toRad = (deg) => (deg * Math.PI) / 180;
  const R = 6371;
  const dLat = toRad(lat2 - lat1);
  const dLon = toRad(lon2 - lon1);
  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(toRad(lat1)) *
      Math.cos(toRad(lat2)) *
      Math.sin(dLon / 2) *
      Math.sin(dLon / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return Number((R * c).toFixed(2));
}

function validateStationPayload(body, isUpdate = false) {
  const errors = [];
  if (!isUpdate || body.name !== undefined) {
    if (!body.name || !String(body.name).trim()) errors.push('name is required');
  }
  if (!isUpdate || body.address !== undefined) {
    if (!body.address || !String(body.address).trim()) errors.push('address is required');
  }
  if (!isUpdate || body.city !== undefined) {
    if (!body.city || !String(body.city).trim()) errors.push('city is required');
  }
  if (!isUpdate || body.location !== undefined) {
    const lat = Number(body.location?.latitude);
    const lng = Number(body.location?.longitude);
    if (Number.isNaN(lat) || Number.isNaN(lng)) {
      errors.push('location.latitude and location.longitude must be valid numbers');
    }
  }
  return errors;
}

// GET /api/stations?search=&city=&status=&connector=&speed=&lat=&lng=
exports.getStations = async (req, res) => {
  try {
    const { search, city, status, connector, speed, lat, lng } = req.query;
    const { stations } = readDb();

    let filtered = stations.filter((station) => {
      if (city && !String(station.city || '').toLowerCase().includes(String(city).toLowerCase())) {
        return false;
      }
      if (status && station.status !== status) {
        return false;
      }
      if (connector) {
        const needle = String(connector).toLowerCase();
        const connectors = Array.isArray(station.connectorTypes) ? station.connectorTypes : [];
        if (!connectors.some((c) => String(c).toLowerCase().includes(needle))) {
          return false;
        }
      }
      if (speed) {
        const normalizedSpeed = String(speed).trim().toLowerCase();
        const power = Number(station.powerKw || 0);
        if (normalizedSpeed === 'slow' && power > 22) return false;
        if (normalizedSpeed === 'fast' && (power <= 22 || power > 60)) return false;
        if (normalizedSpeed === 'rapid' && power <= 60) return false;
      }
      if (search) {
        const q = String(search).toLowerCase();
        const name = String(station.name || '').toLowerCase();
        const address = String(station.address || '').toLowerCase();
        const itemCity = String(station.city || '').toLowerCase();
        if (!name.includes(q) && !address.includes(q) && !itemCity.includes(q)) {
          return false;
        }
      }
      return true;
    });

    filtered.sort((a, b) => String(b.createdAt || '').localeCompare(String(a.createdAt || '')));

    const hasCoords = lat !== undefined && lng !== undefined;
    const userLat = parseFloat(lat);
    const userLng = parseFloat(lng);

    const results = filtered.map((station) => {
      if (hasCoords && !Number.isNaN(userLat) && !Number.isNaN(userLng)) {
        const distanceKm = haversineDistanceKm(
          userLat,
          userLng,
          station.location.latitude,
          station.location.longitude
        );
        return { ...station, distanceKm };
      }
      return station;
    });

    if (hasCoords && !Number.isNaN(userLat) && !Number.isNaN(userLng)) {
      results.sort((a, b) => (a.distanceKm ?? Infinity) - (b.distanceKm ?? Infinity));
    }

    res.json({ count: results.length, data: results });
  } catch (error) {
    res.status(500).json({ message: 'Failed to fetch stations', error: error.message });
  }
};

// GET /api/stations/stats
exports.getStationStats = async (_req, res) => {
  try {
    const { stations } = readDb();
    const totalStations = stations.length;
    const availableStations = stations.filter((s) => s.status === 'Available').length;
    const busyStations = stations.filter((s) => s.status === 'Busy').length;
    const offlineStations = stations.filter((s) => s.status === 'Offline').length;
    const totalSlots = stations.reduce((sum, s) => sum + Number(s.totalSlots || 0), 0);
    const availableSlots = stations.reduce((sum, s) => sum + Number(s.availableSlots || 0), 0);

    res.json({
      totalStations,
      availableStations,
      busyStations,
      offlineStations,
      totalSlots,
      availableSlots,
    });
  } catch (error) {
    res.status(500).json({ message: 'Failed to fetch stats', error: error.message });
  }
};

// GET /api/stations/:id
exports.getStationById = async (req, res) => {
  try {
    const { stations } = readDb();
    const station = stations.find((s) => s._id === req.params.id);
    if (!station) {
      return res.status(404).json({ message: 'Station not found' });
    }
    res.json({ data: station });
  } catch (error) {
    res.status(400).json({ message: 'Invalid station ID', error: error.message });
  }
};

// POST /api/stations
exports.createStation = async (req, res) => {
  try {
    const errors = validateStationPayload(req.body, false);
    if (errors.length > 0) {
      return res.status(400).json({ message: errors.join(', ') });
    }

    const db = readDb();
    const now = new Date().toISOString();
    const station = {
      _id: `st-${Date.now()}`,
      name: String(req.body.name).trim(),
      address: String(req.body.address).trim(),
      city: String(req.body.city).trim(),
      location: {
        latitude: Number(req.body.location.latitude),
        longitude: Number(req.body.location.longitude),
      },
      connectorTypes: Array.isArray(req.body.connectorTypes) && req.body.connectorTypes.length > 0
        ? req.body.connectorTypes
        : ['Type 2'],
      chargingType: req.body.chargingType || 'DC Fast',
      powerKw: Number(req.body.powerKw ?? 60),
      pricePerKwh: Number(req.body.pricePerKwh ?? 15),
      availableTimings: req.body.availableTimings || '24/7',
      userNotes: req.body.userNotes || '',
      totalSlots: Number(req.body.totalSlots ?? 4),
      availableSlots: Number(req.body.availableSlots ?? 2),
      status: req.body.status || 'Available',
      createdAt: now,
      updatedAt: now,
    };

    db.stations.push(station);
    writeDb(db);
    res.status(201).json({ message: 'Station created', data: station });
  } catch (error) {
    res.status(400).json({ message: 'Failed to create station', error: error.message });
  }
};

// PUT /api/stations/:id
exports.updateStation = async (req, res) => {
  try {
    const errors = validateStationPayload(req.body, true);
    if (errors.length > 0) {
      return res.status(400).json({ message: errors.join(', ') });
    }

    const db = readDb();
    const idx = db.stations.findIndex((s) => s._id === req.params.id);
    if (idx === -1) {
      return res.status(404).json({ message: 'Station not found' });
    }

    const existing = db.stations[idx];
    const updated = {
      ...existing,
      ...req.body,
      _id: existing._id,
      location: req.body.location
        ? {
            latitude: Number(req.body.location.latitude),
            longitude: Number(req.body.location.longitude),
          }
        : existing.location,
      updatedAt: new Date().toISOString(),
    };

    db.stations[idx] = updated;
    writeDb(db);
    res.json({ message: 'Station updated', data: updated });
  } catch (error) {
    res.status(400).json({ message: 'Failed to update station', error: error.message });
  }
};

// DELETE /api/stations/:id
exports.deleteStation = async (req, res) => {
  try {
    const db = readDb();
    const idx = db.stations.findIndex((s) => s._id === req.params.id);
    if (idx === -1) {
      return res.status(404).json({ message: 'Station not found' });
    }

    db.stations.splice(idx, 1);
    db.reviews = db.reviews.filter((r) => r.stationId !== req.params.id);
    writeDb(db);
    res.json({ message: 'Station deleted' });
  } catch (error) {
    res.status(400).json({ message: 'Failed to delete station', error: error.message });
  }
};

// GET /api/stations/:id/reviews
exports.getStationReviews = async (req, res) => {
  try {
    const { reviews } = readDb();
    const list = reviews
      .filter((r) => r.stationId === req.params.id)
      .sort((a, b) => String(b.createdAt || '').localeCompare(String(a.createdAt || '')));
    res.json({ count: list.length, data: list });
  } catch (error) {
    res.status(400).json({ message: 'Failed to fetch reviews', error: error.message });
  }
};

// POST /api/stations/:id/reviews
exports.addStationReview = async (req, res) => {
  try {
    const db = readDb();
    const station = db.stations.find((s) => s._id === req.params.id);
    if (!station) {
      return res.status(404).json({ message: 'Station not found' });
    }

    const { userName, rating, comment, note } = req.body;
    if (!comment || !String(comment).trim()) {
      return res.status(400).json({ message: 'Review comment is required.' });
    }

    const numericRating = Number(rating);
    if (Number.isNaN(numericRating) || numericRating < 1 || numericRating > 5) {
      return res.status(400).json({ message: 'Rating must be between 1 and 5.' });
    }

    const review = {
      _id: `rev-${Date.now()}`,
      stationId: req.params.id,
      userName: userName && String(userName).trim() ? String(userName).trim() : 'EV Driver',
      rating: numericRating,
      comment: String(comment).trim(),
      note: note ? String(note).trim() : '',
      createdAt: new Date().toISOString(),
    };

    db.reviews.unshift(review);
    writeDb(db);
    res.status(201).json({ message: 'Review added', data: review });
  } catch (error) {
    res.status(400).json({ message: 'Failed to add review', error: error.message });
  }
};
