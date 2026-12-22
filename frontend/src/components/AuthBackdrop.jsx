const sparks = Array.from({ length: 24 }, (_, i) => ({
  left: `${(i * 37 + 7) % 100}%`,
  top: `${(i * 53 + 11) % 100}%`,
  '--delay': `${-(i % 9)}s`,
  '--size': `${2 + (i % 3)}px`,
}))

export default function AuthBackdrop() {
  return (
    <div className="auth-backdrop" aria-hidden="true">
      <div className="auth-orb auth-orb-violet" />
      <div className="auth-orb auth-orb-cyan" />
      <div className="auth-orb auth-orb-pink" />
      <div className="auth-grid" />
      {sparks.map((style, i) => <span key={i} className="auth-spark" style={style} />)}
    </div>
  )
}
