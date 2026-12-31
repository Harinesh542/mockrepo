function badgeClass(status) {
  if (status === 'Available') return 'badge badge-available';
  if (status === 'Busy') return 'badge badge-busy';
  return 'badge badge-offline';
}

export default function StationTable({
  stations,
  loading,
  search,
  statusFilter,
  onSearchChange,
  onStatusFilterChange,
  onEdit,
  onDelete,
}) {
  return (
    <section className="card">
      <h2>Charging Stations</h2>

      <div className="toolbar">
        <input
          type="search"
          placeholder="Search name, address, or city..."
          value={search}
          onChange={(e) => onSearchChange(e.target.value)}
        />
        <select
          value={statusFilter}
          onChange={(e) => onStatusFilterChange(e.target.value)}
        >
          <option value="">All Statuses</option>
          <option value="Available">Available</option>
          <option value="Busy">Busy</option>
          <option value="Offline">Offline</option>
        </select>
      </div>

      {loading ? (
        <p className="empty">Loading stations...</p>
      ) : stations.length === 0 ? (
        <p className="empty">No EV charging stations found.</p>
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
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              {stations.map((station) => (
                <tr key={station._id}>
                  <td>
                    <strong>{station.name}</strong>
                    <div style={{ color: '#5b6d63', fontSize: '0.8rem' }}>
                      {station.address}
                    </div>
                  </td>
                  <td>{station.city}</td>
                  <td>{station.powerKw} kW</td>
                  <td>
                    {station.availableSlots} / {station.totalSlots}
                  </td>
                  <td>
                    <span className={badgeClass(station.status)}>{station.status}</span>
                  </td>
                  <td>
                    <div className="row-actions">
                      <button
                        type="button"
                        className="btn-secondary"
                        onClick={() => onEdit(station)}
                      >
                        Edit
                      </button>
                      <button
                        type="button"
                        className="btn-danger"
                        onClick={() => onDelete(station._id)}
                      >
                        Delete
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </section>
  );
}
