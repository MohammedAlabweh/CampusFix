import type { Report } from '../types'

export function SummaryTiles({ reports }: { reports: Report[] }) {
  const count = (p: Report['priority']) => reports.filter((r) => r.priority === p).length
  return (
    <div className="tiles">
      <div className="glass tile tile-emergency"><b>{count('emergency')}</b><span>Emergency</span><small>attend within 4 h</small></div>
      <div className="glass tile tile-urgent"><b>{count('urgent')}</b><span>Urgent</span><small>attend within 8 h</small></div>
      <div className="glass tile tile-routine"><b>{count('routine')}</b><span>Routine</span><small>within 7 days</small></div>
      <div className="glass tile"><b>{reports.filter((r) => r.needsReview).length}</b><span>AI unsure</span><small>a person should check</small></div>
    </div>
  )
}
