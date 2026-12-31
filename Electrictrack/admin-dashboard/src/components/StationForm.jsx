import { useEffect, useState } from 'react';

const initialForm = {
  name: '',
  address: '',
  city: '',
  latitude: '11.0168',
  longitude: '76.9558',
  connectorTypes: 'CCS2, Type 2',
  chargingType: 'DC Fast',
  powerKw: '50',
  pricePerKwh: '15',
  availableTimings: '24/7',
  userNotes: '',
  totalSlots: '4',
  availableSlots: '4',
  status: 'Available',
};

export default function StationForm({ editingStation, onSubmit, onCancel }) {
  const [form, setForm] = useState(initialForm);

  useEffect(() => {
    if (editingStation) {
      setForm({
        name: editingStation.name || '',
        address: editingStation.address || '',
        city: editingStation.city || '',
        latitude: String(editingStation.location?.latitude ?? ''),
        longitude: String(editingStation.location?.longitude ?? ''),
        connectorTypes: (editingStation.connectorTypes || []).join(', '),
        chargingType: editingStation.chargingType || 'DC Fast',
        powerKw: String(editingStation.powerKw ?? 50),
        pricePerKwh: String(editingStation.pricePerKwh ?? 15),
        availableTimings: editingStation.availableTimings || '24/7',
        userNotes: editingStation.userNotes || '',
        totalSlots: String(editingStation.totalSlots ?? 4),
        availableSlots: String(editingStation.availableSlots ?? 4),
        status: editingStation.status || 'Available',
      });
    } else {
      setForm(initialForm);
    }
  }, [editingStation]);

  function handleChange(e) {
    setForm((prev) => ({ ...prev, [e.target.name]: e.target.value }));
  }

  function handleSubmit(e) {
    e.preventDefault();
    const payload = {
      name: form.name.trim(),
      address: form.address.trim(),
      city: form.city.trim(),
      location: {
        latitude: Number(form.latitude),
        longitude: Number(form.longitude),
      },
      connectorTypes: form.connectorTypes
        .split(',')
        .map((c) => c.trim())
        .filter(Boolean),
      chargingType: form.chargingType,
      powerKw: Number(form.powerKw),
      pricePerKwh: Number(form.pricePerKwh),
      availableTimings: form.availableTimings.trim() || '24/7',
      userNotes: form.userNotes.trim(),
      totalSlots: Number(form.totalSlots),
      availableSlots: Number(form.availableSlots),
      status: form.status,
    };
    onSubmit(payload);
  }

  return (
    <form className="card" onSubmit={handleSubmit}>
      <h2>{editingStation ? 'Edit Station' : 'Add Charging Station'}</h2>

      <div className="form-group">
        <label htmlFor="name">Station Name</label>
        <input id="name" name="name" value={form.name} onChange={handleChange} required />
      </div>

      <div className="form-group">
        <label htmlFor="address">Address</label>
        <input id="address" name="address" value={form.address} onChange={handleChange} required />
      </div>

      <div className="form-group">
        <label htmlFor="city">City</label>
        <input id="city" name="city" value={form.city} onChange={handleChange} required />
      </div>

      <div className="form-row">
        <div className="form-group">
          <label htmlFor="latitude">Latitude</label>
          <input
            id="latitude"
            name="latitude"
            type="number"
            step="any"
            value={form.latitude}
            onChange={handleChange}
            required
          />
        </div>
        <div className="form-group">
          <label htmlFor="longitude">Longitude</label>
          <input
            id="longitude"
            name="longitude"
            type="number"
            step="any"
            value={form.longitude}
            onChange={handleChange}
            required
          />
        </div>
      </div>

      <div className="form-group">
        <label htmlFor="connectorTypes">Connectors (comma-separated)</label>
        <input
          id="connectorTypes"
          name="connectorTypes"
          value={form.connectorTypes}
          onChange={handleChange}
        />
      </div>

      <div className="form-group">
        <label htmlFor="chargingType">Charging Type</label>
        <select
          id="chargingType"
          name="chargingType"
          value={form.chargingType}
          onChange={handleChange}
        >
          <option value="AC Standard">AC Standard</option>
          <option value="DC Fast">DC Fast</option>
          <option value="Ultra Fast">Ultra Fast</option>
        </select>
      </div>

      <div className="form-group">
        <label htmlFor="availableTimings">Opening Hours</label>
        <input
          id="availableTimings"
          name="availableTimings"
          value={form.availableTimings}
          onChange={handleChange}
          placeholder="e.g., 24/7 or 6:00 AM - 11:00 PM"
        />
      </div>

      <div className="form-group">
        <label htmlFor="userNotes">User Notes</label>
        <input
          id="userNotes"
          name="userNotes"
          value={form.userNotes}
          onChange={handleChange}
          placeholder="Parking info, landmarks, or tips"
        />
      </div>

      <div className="form-row">
        <div className="form-group">
          <label htmlFor="powerKw">Power (kW)</label>
          <input
            id="powerKw"
            name="powerKw"
            type="number"
            min="1"
            value={form.powerKw}
            onChange={handleChange}
          />
        </div>
        <div className="form-group">
          <label htmlFor="pricePerKwh">Price / kWh</label>
          <input
            id="pricePerKwh"
            name="pricePerKwh"
            type="number"
            min="0"
            step="0.5"
            value={form.pricePerKwh}
            onChange={handleChange}
          />
        </div>
      </div>

      <div className="form-row">
        <div className="form-group">
          <label htmlFor="totalSlots">Total Slots</label>
          <input
            id="totalSlots"
            name="totalSlots"
            type="number"
            min="1"
            value={form.totalSlots}
            onChange={handleChange}
          />
        </div>
        <div className="form-group">
          <label htmlFor="availableSlots">Available Slots</label>
          <input
            id="availableSlots"
            name="availableSlots"
            type="number"
            min="0"
            value={form.availableSlots}
            onChange={handleChange}
          />
        </div>
      </div>

      <div className="form-group">
        <label htmlFor="status">Status</label>
        <select id="status" name="status" value={form.status} onChange={handleChange}>
          <option value="Available">Available</option>
          <option value="Busy">Busy</option>
          <option value="Offline">Offline</option>
        </select>
      </div>

      <div className="btn-actions">
        <button type="submit" className="btn-primary">
          {editingStation ? 'Update Station' : 'Add Station'}
        </button>
        {editingStation && (
          <button type="button" className="btn-secondary" onClick={onCancel}>
            Cancel
          </button>
        )}
      </div>
    </form>
  );
}
