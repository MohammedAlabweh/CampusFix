import type { Report, ReportUpdate } from './types'

async function call<T>(path: string, init?: RequestInit): Promise<T> {
  const res = await fetch(path, {
    ...init,
    headers: { 'Content-Type': 'application/json', ...init?.headers },
  })
  if (!res.ok) throw new Error(`${res.status} ${res.statusText}`)
  return res.json() as Promise<T>
}

export const api = {
  listReports: (team?: string) =>
    call<Report[]>(`/api/reports${team ? `?team=${encodeURIComponent(team)}` : ''}`),
  updateReport: (id: number, update: ReportUpdate) =>
    call<Report>(`/api/reports/${id}`, { method: 'PATCH', body: JSON.stringify(update) }),
}
