import { useCallback, useEffect, useState } from 'react';
import {
  createStation,
  deleteStation,
  fetchStations,
  fetchStats,
  updateStation,
} from './api/stations';
import Sidebar from './components/Sidebar';
import StationForm from './components/StationForm';
import StationTable from './components/StationTable';
import DashboardPage from './pages/DashboardPage';

const pageMeta = {
  dashboard: {
    title: 'Dashboard',
    subtitle: 'Overview of EV charging stations, slots, and live status.',
  },
  stations: {
    title: 'Charging Stations',
    subtitle: 'Add, edit, filter, and remove ElectricTrack stations.',
  },
};

export default function App() {
  const [activePage, setActivePage] = useState('dashboard');
  const [stations, setStations] = useState([]);
  const [stats, setStats] = useState({});
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [editingStation, setEditingStation] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const loadData = useCallback(async () => {
    try {
      setError('');
      setLoading(true);
      const [stationList, stationStats] = await Promise.all([
        fetchStations({ search, status: statusFilter }),
        fetchStats(),
      ]);
      setStations(stationList);
      setStats(stationStats);
    } catch (err) {
      setError(err.message || 'Could not load stations from backend.');
    } finally {
      setLoading(false);
    }
  }, [search, statusFilter]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  async function handleSave(payload) {
    try {
      setError('');
      if (editingStation) {
        await updateStation(editingStation._id, payload);
        setEditingStation(null);
      } else {
        await createStation(payload);
      }
      await loadData();
    } catch (err) {
      setError(err.message || 'Failed to save station.');
    }
  }

  async function handleDelete(id) {
    try {
      setError('');
      await deleteStation(id);
      if (editingStation?._id === id) {
        setEditingStation(null);
      }
      await loadData();
    } catch (err) {
      setError(err.message || 'Failed to delete station.');
    }
  }

  const currentMeta = pageMeta[activePage];

  return (
    <div className="app-shell">
      <Sidebar activePage={activePage} onNavigate={setActivePage} />

      <main className="main-content">
        <header className="header">
          <div>
            <h1>{currentMeta.title}</h1>
            <p>{currentMeta.subtitle}</p>
          </div>
          <button type="button" className="btn-secondary" onClick={loadData}>
            Refresh
          </button>
        </header>

        {error && <div className="error-banner">{error}</div>}

        {activePage === 'dashboard' ? (
          <DashboardPage
            stats={stats}
            stations={stations}
            loading={loading}
            onViewStations={() => setActivePage('stations')}
          />
        ) : (
          <div className="layout-grid">
            <StationForm
              editingStation={editingStation}
              onSubmit={handleSave}
              onCancel={() => setEditingStation(null)}
            />
            <StationTable
              stations={stations}
              loading={loading}
              search={search}
              statusFilter={statusFilter}
              onSearchChange={setSearch}
              onStatusFilterChange={setStatusFilter}
              onEdit={setEditingStation}
              onDelete={handleDelete}
            />
          </div>
        )}
      </main>
    </div>
  );
}
