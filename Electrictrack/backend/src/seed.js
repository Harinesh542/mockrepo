const { resetSeedData } = require('./config/db');

const count = resetSeedData();
console.log(`Seeded ${count} EV charging stations into local JSON store.`);
