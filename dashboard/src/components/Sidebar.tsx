interface Props {
  openCount: number
  reviewCount: number
}

export function Sidebar({ openCount, reviewCount }: Props) {
  return (
    <nav className="glass sidebar" aria-label="Main">
      <div className="brand">
        <svg width="34" height="34" viewBox="0 0 48 48" aria-hidden="true">
          <rect x="2" y="2" width="44" height="44" rx="14" fill="#0C7C72" />
          <path d="M15 25l6 6 12-13" stroke="#fff" strokeWidth="4" fill="none" strokeLinecap="round" strokeLinejoin="round" />
        </svg>
        <div>
          <strong>CampusFix</strong>
          <span className="muted small">Staff</span>
        </div>
      </div>
      <a className="nav-item active" href="#" aria-current="page">
        Reports <span className="count">{openCount}</span>
      </a>
      <a className="nav-item" href="#">
        Needs review <span className="count">{reviewCount}</span>
      </a>
      <a className="nav-item" href="#">Fixed</a>
    </nav>
  )
}
