export function requireSession(session) {
  if (!session?.userId || !session?.email) {
    const error = new Error('Authentication required')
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

export function protectAppRoute(session) {
  const user = requireSession(session)
  return { user, outcome: 'allowed' }
}
