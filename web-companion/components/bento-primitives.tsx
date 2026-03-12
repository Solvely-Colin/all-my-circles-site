import type { ReactNode } from 'react'

type Tone = 'neutral' | 'success' | 'warning' | 'danger' | 'support'

const toneClassName: Record<Tone, string> = {
  neutral: 'amc-pill--neutral',
  success: 'amc-pill--success',
  warning: 'amc-pill--warning',
  danger: 'amc-pill--danger',
  support: 'amc-pill--support'
}

export function BentoSectionHeader({ eyebrow, title, meta }: { eyebrow?: string; title: string; meta?: ReactNode }) {
  return (
    <div className="amc-section-header">
      <div className="amc-stack amc-stack--tight">
        {eyebrow ? <span className="amc-eyebrow">{eyebrow}</span> : null}
        <h2 className="amc-section-title">{title}</h2>
      </div>
      {meta ? <div>{meta}</div> : null}
    </div>
  )
}

export function BentoStatusCard({
  eyebrow,
  title,
  body,
  tone = 'neutral',
  meta,
  footer
}: {
  eyebrow?: string
  title: string
  body: string
  tone?: Tone
  meta?: ReactNode
  footer?: ReactNode
}) {
  return (
    <article className="amc-card amc-card--soft">
      <div className="amc-card__body amc-stack amc-stack--tight">
        <div className="amc-card__header">
          <div className="amc-stack amc-stack--tight">
            {eyebrow ? <span className="amc-eyebrow">{eyebrow}</span> : null}
            <h3 className="amc-card__title">{title}</h3>
          </div>
          {meta}
        </div>
        <p className="amc-muted amc-copy-reset">{body}</p>
        {footer ? <div>{footer}</div> : null}
      </div>
    </article>
  )
}

export function BentoMetricCard({ label, value, hint, tone = 'neutral' }: { label: string; value: string; hint?: string; tone?: Tone }) {
  return (
    <article className="amc-card amc-card--soft">
      <div className="amc-card__body amc-stack amc-stack--tight">
        <span className="amc-eyebrow">{label}</span>
        <strong className="amc-metric-value">{value}</strong>
        {hint ? <BentoPill tone={tone}>{hint}</BentoPill> : null}
      </div>
    </article>
  )
}

export function BentoListCard({ title, items, footer }: { title: string; items: ReactNode[]; footer?: ReactNode }) {
  return (
    <section className="amc-card amc-card--soft">
      <div className="amc-card__body amc-stack">
        <h3 className="amc-card__title">{title}</h3>
        <ul className="amc-list">
          {items.map((item, index) => (
            <li key={index} className="amc-list-item">
              {item}
            </li>
          ))}
        </ul>
        {footer ? <div>{footer}</div> : null}
      </div>
    </section>
  )
}

export function BentoPill({ children, tone = 'neutral' }: { children: ReactNode; tone?: Tone }) {
  return <span className={`amc-pill ${toneClassName[tone]}`}>{children}</span>
}

export function BentoPanel({ children, tone = 'neutral' }: { children: ReactNode; tone?: Tone }) {
  return <section className={`amc-panel amc-panel--${tone}`}>{children}</section>
}

export function BentoTimeline({ items }: { items: ReactNode[] }) {
  return (
    <ol className="amc-timeline">
      {items.map((item, index) => (
        <li key={index} className="amc-timeline__item">
          {item}
        </li>
      ))}
    </ol>
  )
}
