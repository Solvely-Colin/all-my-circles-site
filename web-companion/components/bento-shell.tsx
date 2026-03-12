import type { ReactNode } from 'react'

type BentoShellProps = {
  eyebrow?: string
  title: string
  description: string
  aside?: ReactNode
  children: ReactNode
}

type BentoAppFrameProps = {
  children: ReactNode
}

const primaryNav = [
  { href: '/people', label: 'People' },
  { href: '/circles', label: 'Circles' }
]

export function BentoAppFrame({ children }: BentoAppFrameProps) {
  return (
    <div className="amc-app-frame">
      <div className="amc-app-frame__halo amc-app-frame__halo--emerald" />
      <div className="amc-app-frame__halo amc-app-frame__halo--amber" />
      <div className="amc-shell amc-shell--app">
        <div className="amc-shell__inner amc-stack amc-stack--shell">
          <header className="amc-topbar amc-card">
            <div className="amc-topbar__body">
              <div className="amc-topbar__brand">
                <span className="amc-topbar__mark">AMC</span>
                <div className="amc-stack amc-stack--tight">
                  <span className="amc-eyebrow">All My Circles</span>
                  <strong className="amc-topbar__title">Relationship memory companion</strong>
                </div>
              </div>
              <nav className="amc-nav" aria-label="Primary">
                {primaryNav.map((item) => (
                  <a key={item.href} href={item.href} className="amc-nav__link">
                    {item.label}
                  </a>
                ))}
              </nav>
            </div>
          </header>
          {children}
        </div>
      </div>
    </div>
  )
}

export function BentoShell({ eyebrow = 'All My Circles', title, description, aside, children }: BentoShellProps) {
  return (
    <section className="amc-stack amc-stack--shell-section">
      <section className="amc-card amc-card--hero">
        <div className="amc-card__body amc-grid amc-grid--two amc-grid--hero">
          <div className="amc-stack amc-stack--hero-copy">
            <span className="amc-eyebrow">{eyebrow}</span>
            <h1 className="amc-title">{title}</h1>
            <p className="amc-muted amc-shell__lede">{description}</p>
          </div>
          {aside ? <div className="amc-shell__aside">{aside}</div> : null}
        </div>
      </section>
      {children}
    </section>
  )
}
