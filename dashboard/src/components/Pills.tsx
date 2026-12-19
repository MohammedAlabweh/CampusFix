import type { Priority, Status } from '../types'
import { PRIORITY_LABEL, STATUS_LABEL } from '../format'

export const PriorityPill = ({ priority }: { priority: Priority }) => (
  <span className={`pill pill-${priority}`}>{PRIORITY_LABEL[priority]}</span>
)

export const StatusPill = ({ status }: { status: Status }) => (
  <span className={`pill status-${status}`}>{STATUS_LABEL[status]}</span>
)
