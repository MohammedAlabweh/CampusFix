import { useState } from 'react'
import type { Priority, Report, ReportUpdate, Status } from '../types'
import { PRIORITY_LABEL, STATUS_LABEL, categoryLabel, clockTime } from '../format'
import { PriorityPill } from './Pills'

interface Props {
  report: Report
  onSave: (id: number, update: ReportUpdate) => Promise<void>
  onClose: () => void
}

export function ReportPanel({ report, onSave, onClose }: Props) {
  const [priority, setPriority] = useState<Priority>(report.priority)
  const [status, setStatus] = useState<Status>(report.status)
  const [note, setNote] = useState(report.staffNote ?? '')
  const [state, setState] = useState<'idle' | 'saving' | 'saved' | 'error'>('idle')

  async function submit(e: React.FormEvent) {
    e.preventDefault()
    setState('saving')
    try {
      await onSave(report.id, { priority, status, staffNote: note })
      setState('saved')
    } catch {
      setState('error')
    }
  }

  return (
    <aside className="glass panel" aria-label={`Report ${report.reference}`}>
      <div className="panel-head">
        <span className="muted small">{report.reference} · {clockTime(report.createdAt)}</span>
        <button className="close" onClick={onClose} aria-label="Close">×</button>
      </div>
      <p className="quote">“{report.description}”</p>
      <p className="muted small">{report.location}</p>

      <h2 className="label">AI DECISION</h2>
      <dl className="facts">
        <div><dt>Category</dt><dd>{categoryLabel(report.category)}</dd></div>
        <div><dt>Priority</dt><dd><PriorityPill priority={report.aiPriority} /></dd></div>
        <div><dt>Confidence</dt><dd>{Math.round(report.priorityConfidence * 100)}%</dd></div>
        <div><dt>Safety rules</dt><dd>{report.rulesFired.length ? report.rulesFired.join(', ') : 'None fired'}</dd></div>
        <div><dt>Routed to</dt><dd>{report.team}</dd></div>
      </dl>

      <form onSubmit={submit} className="form">
        <label htmlFor="priority">Priority</label>
        <select id="priority" value={priority} onChange={(e) => setPriority(e.target.value as Priority)}>
          {(Object.keys(PRIORITY_LABEL) as Priority[]).map((p) => <option key={p} value={p}>{PRIORITY_LABEL[p]}</option>)}
        </select>
        {priority !== report.aiPriority && <p className="muted small">Changed from the AI's decision. This is logged.</p>}

        <label htmlFor="status">Status</label>
        <select id="status" value={status} onChange={(e) => setStatus(e.target.value as Status)}>
          {(Object.keys(STATUS_LABEL) as Status[]).map((s) => <option key={s} value={s}>{STATUS_LABEL[s]}</option>)}
        </select>

        <label htmlFor="note">Note to student</label>
        <textarea id="note" rows={3} value={note} onChange={(e) => setNote(e.target.value)} placeholder="e.g. A technician will visit this afternoon." />

        <button className="primary" type="submit" disabled={state === 'saving'}>
          {state === 'saving' ? 'Saving…' : 'Save and notify student'}
        </button>
        {state === 'saved' && <p className="ok small" role="status">Saved. The student's app will show the update.</p>}
        {state === 'error' && <p className="overdue small" role="alert">Couldn't save. Try again.</p>}
      </form>
    </aside>
  )
}
