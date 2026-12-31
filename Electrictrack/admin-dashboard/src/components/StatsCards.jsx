export default function StatsCards({ stats }) {
  const items = [
    { label: 'Total Stations', value: stats.totalStations ?? 0 },
    { label: 'Available Stations', value: stats.availableStations ?? 0 },
    { label: 'Busy Stations', value: stats.busyStations ?? 0 },
    { label: 'Offline Stations', value: stats.offlineStations ?? 0 },
    {
      label: 'Open Slots',
      value: `${stats.availableSlots ?? 0} / ${stats.totalSlots ?? 0}`,
    },
  ];

  return (
    <section className="stats-grid">
      {items.map((item) => (
        <div className="card" key={item.label}>
          <div className="stat-label">{item.label}</div>
          <div className="stat-value">{item.value}</div>
        </div>
      ))}
    </section>
  );
}
