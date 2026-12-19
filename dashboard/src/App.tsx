import { useCallback, useEffect, useState } from 'react'
import { api } from './api'
import type { Report, ReportUpdate } from './types'
import { Sidebar } from './components/Sidebar'
import { SummaryTiles } from './components/SummaryTiles'
import { ReportTable } from './components/ReportTable'
import { ReportPanel } from './components/ReportPanel'

const TEAMS = ['All teams', 'Accommodation Services', 'Estates'] as const
const REFRESH_MS = 5000 // new reports appear without reloading the page

export default function App() {
  const [team, setTeam] = useState<(typeof TEAMS)[number]>('All teams')
  const [reports, setReports] = useState<Report[]>([])
  const [selectedId, setSelectedId] = useState<number | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [loading, setLoading] = useState(true)

  const load = useCallback(async () => {
    try {
      setReports(await api.listReports(team === 'All teams' ? undefined : team))
      setError(null)
    } catch {
      setError("Can't reach the CampusFix API. Is it running on port 5080?")
    } finally {
      setLoading(false)
    }
  }, [team])

  useEffect(() => {
    load()
    const timer = setInterval(load, REFRESH_MS)
    return () => clearInterval(timer)
  }, [load])

  async function save(id: number, update: ReportUpdate) {
    const updated = await api.updateReport(id, update)
    setReports((all) => all.map((r) => (r.id === id ? updated : r)))
  }

  const selected = reports.find((r) => r.id === selectedId) ?? null
  const open = reports.filter((r) => r.status !== 'fixed')

  return (
    <div className="page">
      <div className="blob blob-a" aria-hidden="true" />
      <div className="blob blob-b" aria-hidden="true" />
      <div className="blob blob-c" aria-hidden="true" />
      <div className="layout">
        <Sidebar openCount={open.length} reviewCount={open.filter((r) => r.needsReview).length} />
        <main className="main">
          <header className="header">
            <div>
              <p className="muted">Live · sorted by priority</p>
              <h1>Open reports</h1>
            </div>
            <div className="glass segmented" role="group" aria-label="Team">
              {TEAMS.map((t) => (
                <button key={t} aria-pressed={team === t} onClick={() => setTeam(t)}>
                  {t === 'Accommodation Services' ? 'Accommodation' : t}
                </button>
              ))}
            </div>
          </header>

          {error && <div className="glass notice" role="alert">{error}</div>}

          <SummaryTiles reports={open} />

          {loading ? (
            <div className="glass empty">Loading reports…</div>
          ) : reports.length === 0 ? (
            <div className="glass empty">No reports yet. New ones appear here automatically.</div>
          ) : (
            <ReportTable reports={reports} selectedId={selectedId} onSelect={setSelectedId} />
          )}
        </main>
        {selected && (
          <ReportPanel key={selected.id} report={selected} onSave={save} onClose={() => setSelectedId(null)} />
        )}
      </div>
    </div>
  )
}
