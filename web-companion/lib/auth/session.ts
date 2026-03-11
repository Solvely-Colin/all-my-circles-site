import type { WebSession } from '../data/people'

export type SessionLike = {
  userId?: string
  email?: string
  continuityUserId?: string
  continuityBearerToken?: string
}

export function requireSession(session: SessionLike | null | undefined): WebSession {
  if (!session?.userId || !session?.email) {
    const error = new Error('Authentication required') as Error & { code?: string; status?: number }
    error.code = 'auth.session.missing'
    error.status = 401
    throw error
  }

  return {
    userId: session.userId,
    email: session.email,
    continuityUserId: session.continuityUserId ?? session.userId,
    continuityBearerToken: session.continuityBearerToken
  }
}

export function protectAppRoute(session: SessionLike | null | undefined) {
  const user = requireSession(session)
  return {
    user,
    outcome: 'allowed' as const
  }
}
