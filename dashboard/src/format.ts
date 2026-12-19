import type { Priority, Status } from './types'

export const PRIORITY_LABEL: Record<Priority, string> = {
  emergency: 'Emergency',
  urgent: 'Urgent',
  routine: 'Routine',
}

export const STATUS_LABEL: Record<Status, string> = {
  new: 'New',
  assigned: 'Assigned',
  in_progress: 'In progress',
  fixed: 'Fixed',
}

const CATEGORY_LABEL: Record<string, string> = {
  plumbing_water: 'Plumbing / water',
  heating_hot_water: 'Heating / hot water',
  electrical_lighting: 'Electrical / lighting',
  kitchen_appliances: 'Kitchen appliance',
  doors_windows_locks: 'Doors, windows, locks',
  furniture_fittings: 'Furniture / fittings',
  it_av: 'IT / AV',
  cleaning_pests: 'Cleaning / pests',
  safety: 'Safety',
  no_repair_needed: 'No repair needed',
  unclassified: 'Not classified yet',
}

/** "kitchen_appliances" -> "Kitchen appliance" */
export function categoryLabel(category: string): string {
  return CATEGORY_LABEL[category] ?? category.replace(/_/g, ' ')
}

/** Time left before UWE's response target, e.g. "3 h 20 min left" or "Overdue 1 h". */
export function timeLeft(dueBy: string, now: Date = new Date()): { text: string; overdue: boolean } {
  const minutes = Math.round((new Date(dueBy).getTime() - now.getTime()) / 60000)
  const overdue = minutes < 0
  const m = Math.abs(minutes)
  let text: string
  if (m >= 48 * 60) text = `${Math.floor(m / (24 * 60))} days`
  else if (m >= 60) text = `${Math.floor(m / 60)} h${m % 60 ? ` ${m % 60} min` : ''}`
  else text = `${m} min`
  return { text: overdue ? `Overdue ${text}` : `${text} left`, overdue }
}

export function clockTime(iso: string): string {
  return new Date(iso).toLocaleTimeString('en-GB', { hour: '2-digit', minute: '2-digit' })
}
