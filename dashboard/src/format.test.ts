import { describe, expect, it } from 'vitest'
import { categoryLabel, timeLeft } from './format'

describe('timeLeft', () => {
  const now = new Date('2026-12-20T10:00:00Z')
  it('shows hours and minutes left', () => {
    expect(timeLeft('2026-12-20T13:20:00Z', now)).toEqual({ text: '3 h 20 min left', overdue: false })
  })
  it('shows overdue reports', () => {
    expect(timeLeft('2026-12-20T09:00:00Z', now)).toEqual({ text: 'Overdue 1 h', overdue: true })
  })
  it('shows days for routine targets', () => {
    expect(timeLeft('2026-12-27T10:00:00Z', now).text).toBe('7 days left')
  })
})

describe('categoryLabel', () => {
  it('turns ids into readable labels', () => {
    expect(categoryLabel('kitchen_appliances')).toBe('Kitchen appliance')
    expect(categoryLabel('it_av')).toBe('IT / AV')
    expect(categoryLabel('something_new')).toBe('something new')
  })
})
