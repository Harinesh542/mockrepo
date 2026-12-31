const fs = require('fs');
const path = require('path');

const DATA_DIR = path.join(__dirname, '../../data');
const DB_FILE = path.join(DATA_DIR, 'db.json');

const DEFAULT_STATIONS = [
  {
    _id: 'st-cbe-1',
    name: 'Electrictrack Hub - Race Course',
    address: '42 Race Course Road',
    city: 'Coimbatore',
    location: { latitude: 11.0018, longitude: 76.9629 },
    connectorTypes: ['CCS2', 'Type 2'],
    chargingType: 'DC Fast',
    powerKw: 60,
    pricePerKwh: 16,
    availableTimings: '24/7',
    userNotes: 'Covered parking with waiting lounge and restroom access.',
    totalSlots: 6,
    availableSlots: 4,
    status: 'Available',
    createdAt: '2026-01-01T00:00:00.000Z',
    updatedAt: '2026-01-01T00:00:00.000Z',
  },
  {
    _id: 'st-cbe-2',
    name: 'GreenVolt Plaza - RS Puram',
    address: '18 DB Road, RS Puram',
    city: 'Coimbatore',
    location: { latitude: 11.0079, longitude: 76.9498 },
    connectorTypes: ['Type 2', 'CHAdeMO'],
    chargingType: 'AC Standard',
    powerKw: 30,
    pricePerKwh: 14,
    availableTimings: '6:00 AM - 11:00 PM',
    userNotes: 'Located behind the main plaza entrance. Peak hours 6–9 PM.',
    totalSlots: 4,
    availableSlots: 1,
    status: 'Busy',
    createdAt: '2026-01-01T00:00:00.000Z',
    updatedAt: '2026-01-01T00:00:00.000Z',
  },
  {
    _id: 'st-cbe-3',
    name: 'Highway ChargePoint - Avinashi',
    address: 'NH 544 Bypass, Peelamedu',
    city: 'Coimbatore',
    location: { latitude: 11.0283, longitude: 77.0247 },
    connectorTypes: ['CCS2'],
    chargingType: 'Ultra Fast',
    powerKw: 120,
    pricePerKwh: 18,
    availableTimings: '24/7',
    userNotes: 'Ideal for highway trips. Coffee shop available next door.',
    totalSlots: 8,
    availableSlots: 6,
    status: 'Available',
    createdAt: '2026-01-01T00:00:00.000Z',
    updatedAt: '2026-01-01T00:00:00.000Z',
  },
  {
    _id: 'st-cbe-4',
    name: 'CityCharge Station - Gandhipuram',
    address: '100 Feet Road, Gandhipuram',
    city: 'Coimbatore',
    location: { latitude: 11.0168, longitude: 76.9558 },
    connectorTypes: ['Type 2'],
    chargingType: 'AC Standard',
    powerKw: 22,
    pricePerKwh: 12,
    availableTimings: '7:00 AM - 10:00 PM',
    userNotes: 'Currently undergoing scheduled maintenance.',
    totalSlots: 4,
    availableSlots: 0,
    status: 'Offline',
    createdAt: '2026-01-01T00:00:00.000Z',
    updatedAt: '2026-01-01T00:00:00.000Z',
  },
  {
    _id: 'st-chn-1',
    name: 'Marina EV Hub - Mylapore',
    address: '12 Kamarajar Salai, Mylapore',
    city: 'Chennai',
    location: { latitude: 13.0339, longitude: 80.2619 },
    connectorTypes: ['CCS2', 'Type 2'],
    chargingType: 'DC Fast',
    powerKw: 60,
    pricePerKwh: 17,
    availableTimings: '24/7',
    userNotes: 'Near Marina Beach parking bay with shaded canopy.',
    totalSlots: 6,
    availableSlots: 5,
    status: 'Available',
    createdAt: '2026-01-01T00:00:00.000Z',
    updatedAt: '2026-01-01T00:00:00.000Z',
  },
  {
    _id: 'st-chn-2',
    name: 'TechPark FastCharge - Guindy',
    address: 'Olympia Tech Park, Guindy',
    city: 'Chennai',
    location: { latitude: 13.0102, longitude: 80.2157 },
    connectorTypes: ['CCS2'],
    chargingType: 'Ultra Fast',
    powerKw: 120,
    pricePerKwh: 19,
    availableTimings: '6:00 AM - 11:30 PM',
    userNotes: 'Basement level B1, entry via Gate 2.',
    totalSlots: 8,
    availableSlots: 3,
    status: 'Busy',
    createdAt: '2026-01-01T00:00:00.000Z',
    updatedAt: '2026-01-01T00:00:00.000Z',
  },
  {
    _id: 'st-blr-1',
    name: 'GardenCity Charge - Indiranagar',
    address: '100 Feet Road, Indiranagar',
    city: 'Bengaluru',
    location: { latitude: 12.9784, longitude: 77.6408 },
    connectorTypes: ['CCS2', 'Type 2'],
    chargingType: 'DC Fast',
    powerKw: 60,
    pricePerKwh: 16,
    availableTimings: '24/7',
    userNotes: 'Cafes and shopping within 2 minutes walk.',
    totalSlots: 6,
    availableSlots: 4,
    status: 'Available',
    createdAt: '2026-01-01T00:00:00.000Z',
    updatedAt: '2026-01-01T00:00:00.000Z',
  },
  {
    _id: 'st-blr-2',
    name: 'SilkBoard EV Plaza - Koramangala',
    address: '80 Feet Road, Koramangala',
    city: 'Bengaluru',
    location: { latitude: 12.9352, longitude: 77.6245 },
    connectorTypes: ['Type 2', 'CHAdeMO'],
    chargingType: 'AC Standard',
    powerKw: 22,
    pricePerKwh: 13,
    availableTimings: '7:00 AM - 11:00 PM',
    userNotes: 'Best for overnight and shopping-time AC charging.',
    totalSlots: 4,
    availableSlots: 2,
    status: 'Available',
    createdAt: '2026-01-01T00:00:00.000Z',
    updatedAt: '2026-01-01T00:00:00.000Z',
  },
];

function ensureStore() {
  if (!fs.existsSync(DATA_DIR)) {
    fs.mkdirSync(DATA_DIR, { recursive: true });
  }
  if (!fs.existsSync(DB_FILE)) {
    const initial = { stations: DEFAULT_STATIONS, reviews: [] };
    fs.writeFileSync(DB_FILE, JSON.stringify(initial, null, 2), 'utf8');
  }
}

function readDb() {
  ensureStore();
  const raw = fs.readFileSync(DB_FILE, 'utf8');
  const parsed = JSON.parse(raw);
  return {
    stations: Array.isArray(parsed.stations) ? parsed.stations : [],
    reviews: Array.isArray(parsed.reviews) ? parsed.reviews : [],
  };
}

function writeDb(data) {
  ensureStore();
  fs.writeFileSync(DB_FILE, JSON.stringify(data, null, 2), 'utf8');
}

async function connectDB() {
  ensureStore();
  console.log(`Local JSON store ready: ${DB_FILE}`);
}

function resetSeedData() {
  const seeded = {
    stations: DEFAULT_STATIONS.map((s) => ({ ...s })),
    reviews: [],
  };
  writeDb(seeded);
  return seeded.stations.length;
}

module.exports = {
  connectDB,
  readDb,
  writeDb,
  resetSeedData,
};
