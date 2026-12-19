import type { Report } from '../types'
import { categoryLabel, clockTime, timeLeft } from '../format'
import { PriorityPill, StatusPill } from './Pills'

interface Props {
  reports: Report[]
  selectedId: number | null
  onSelect: (id: number) => void
}

export function ReportTable({ reports, selectedId, onSelect }: Props) {
  return (
    <div className="glass table-box">
      <table className="t">
        <thead>
          <tr>
            <th scope="col" style={{ width: '10%' }}>PRIORITY</th>
            <th scope="col" style={{ width: '31%' }}>REPORT</th>
            <th scope="col" style={{ width: '17%' }}>LOCATION</th>
            <th scope="col" style={{ width: '13%' }}>CATEGORY</th>
            <th scope="col" style={{ width: '11%' }}>AI CHECK</th>
            <th scope="col" style={{ width: '9%' }}>DUE</th>
            <th scope="col" style={{ width: '9%' }}>STATUS</th>
          </tr>
        </thead>
        <tbody>
          {reports.map((r) => {
            const due = timeLeft(r.dueBy)
            return (
              <tr key={r.id} className={r.id === selectedId ? 'selected' : undefined}>
                <td><PriorityPill priority={r.priority} /></td>
                <td>
                  <button className="link" onClick={() => onSelect(r.id)}>{r.description}</button>
                  <div className="muted small">{r.reference} · {clockTime(r.createdAt)} · {r.team}</div>
                </td>
                <td>{r.location}</td>
                <td>{categoryLabel(r.category)}</td>
                <td>
                  {r.rulesFired.length > 0 ? (
                    <span className="pill pill-rule">Rule: {r.rulesFired[0]}</span>
                  ) : r.needsReview ? (
                    <span className="pill pill-review">Check</span>
                  ) : (
                    <span className="muted">{Math.round(r.priorityConfidence * 100)}%</span>
                  )}
                </td>
                <td className={due.overdue && r.status !== 'fixed' ? 'overdue' : 'muted'}>
                  {r.status === 'fixed' ? 'Done' : due.text}
                </td>
                <td><StatusPill status={r.status} /></td>
              </tr>
            )
          })}
        </tbody>
      </table>
    </div>
  )
}
