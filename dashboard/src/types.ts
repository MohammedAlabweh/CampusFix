// Mirrors docs/api-contract.md. Keep the two in step.

export type Priority = 'emergency' | 'urgent' | 'routine'
export type Status = 'new' | 'assigned' | 'in_progress' | 'fixed'

export interface Report {
  id: number
  reference: string
  description: string
  area: 'halls' | 'campus'
  location: string
  category: string
  categoryConfidence: number
  aiPriority: Priority
  priority: Priority
  priorityConfidence: number
  rulesFired: string[]
  needsReview: boolean
  team: string
  status: Status
  staffNote: string | null
  createdAt: string
  updatedAt: string
  dueBy: string
}

export interface ReportUpdate {
  status?: Status
  priority?: Priority
  staffNote?: string
}
