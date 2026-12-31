import StatsCards from '../components/StatsCards';

function badgeClass(status) {
  if (status === 'Available') return 'badge badge-available';
  if (status === 'Busy') return 'badge badge-busy';
  return 'badge badge-offline';
}

export default function DashboardPage({ stats, stations, loading, onViewStations }) {
  const recentStations = stations.slice(0, 5);

  return (
    <div className="page-content">
      <StatsCards stats={stats} />

      <section className="card">
        <div className="section-header">
          <h2>Recent Charging Stations</h2>
          <button type="button" className="btn-secondary" onClick={onViewStations}>
            Manage Stations
          </button>
        </div>

        {loading ? (
          <p className="empty">Loading overview...</p>
        ) : recentStations.length === 0 ? (
          <p className="empty">No EV charging stations found yet.</p>
        ) : (
          <div className="table-wrap">
            <table>
              <thead>
                <tr>
                  <th>Station</th>
                  <th>City</th>
                  <th>Power</th>
                  <th>Slots</th>
                  <th>Status</th>
                </tr>
              </thead>
              <tbody>
                {recentStations.map((station) => (
                  <tr key={station._id}>
                    <td>
                      <strong>{station.name}</strong>
                      <div className="subtext">{station.address}</div>
                    </td>
                    <td>{station.city}</td>
                    <td>{station.powerKw} kW</td>
                    <td>
                      {station.availableSlots} / {station.totalSlots}
                    </td>
                    <td>
                      <span className={badgeClass(station.status)}>{station.status}</span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </section>
    </div>
  );
}
