const API_BASE = import.meta.env.VITE_API_URL || '/api/stations';

async function request(url, options = {}) {
  const res = await fetch(url, {
    headers: { 'Content-Type': 'application/json', ...options.headers },
    ...options,
  });

  const payload = await res.json().catch(() => ({}));
  if (!res.ok) {
    throw new Error(payload.message || 'Request failed');
  }
  return payload;
}

export async function fetchStations({ search = '', status = '' } = {}) {
  const params = new URLSearchParams();
  if (search) params.set('search', search);
  if (status) params.set('status', status);
  const query = params.toString() ? `?${params.toString()}` : '';
  const payload = await request(`${API_BASE}${query}`);
  return payload.data || [];
}

export async function fetchStats() {
  return request(`${API_BASE}/stats`);
}

export async function createStation(data) {
  const payload = await request(API_BASE, {
    method: 'POST',
    body: JSON.stringify(data),
  });
  return payload.data;
}

export async function updateStation(id, data) {
  const payload = await request(`${API_BASE}/${id}`, {
    method: 'PUT',
    body: JSON.stringify(data),
  });
  return payload.data;
}

export async function deleteStation(id) {
  return request(`${API_BASE}/${id}`, { method: 'DELETE' });
}
