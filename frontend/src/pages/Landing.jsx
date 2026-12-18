import { useState, useEffect } from 'react'
import { Link } from 'react-router-dom'
import {
  ArrowRight,
  Calendar,
  CheckCircle2,
  Cpu,
  Film,
  Globe,
  Layers,
  Menu,
  Mic,
  Moon,
  Play,
  RefreshCw,
  ShieldCheck,
  Sparkles,
  Sun,
  Trash2,
  TrendingUp,
  X,
  Youtube,
  Zap,
} from 'lucide-react'
import { useAuth } from '../context/AuthContext'
import { useTheme } from '../context/ThemeContext'

const PIPELINE_STEPS = [
  {
    id: 'trends',
    step: '01',
    title: 'Discover Trends',
    subtitle: '7 live sources scanned automatically',
    desc: 'Aggregates Google Trends, YouTube Popular, GDELT, Reddit, Hacker News, NewsAPI, and 17+ curated RSS feeds, removing duplicate headlines.',
    caption: 'WHY DEEP SEA',
    captionSub: 'FISH GLOW AT NIGHT',
    badge: '247 Signals Scanned',
    icon: TrendingUp,
  },
  {
    id: 'script',
    step: '02',
    title: 'Gemini AI Scripting',
    subtitle: 'Scored, researched & deduplicated',
    desc: 'Scores original ideas against your channel niche, avoids repeated topics via SHA-256 history checks, researches facts, and writes a tight 25–35s hook.',
    caption: '90% OF OCEAN',
    captionSub: 'CREATURES USE LIGHT',
    badge: 'Topic Score: 92/100',
    icon: Sparkles,
  },
  {
    id: 'media',
    step: '03',
    title: 'Voice & Stock Clips',
    subtitle: 'Word-synced TTS + unique Pexels clips',
    desc: 'Edge-TTS synthesizes natural narration with per-word timestamps while Pexels & Pixabay supply portrait clips tracked in a no-repeat ledger.',
    caption: 'TO HUNT AND',
    captionSub: 'SURVIVE IN DARKNESS',
    badge: 'en-US-AriaNeural • 3 Clips',
    icon: Mic,
  },
  {
    id: 'publish',
    step: '04',
    title: 'Render & Auto-Upload',
    subtitle: 'Low-RAM FFmpeg + YouTube Data API',
    desc: 'Renders 9:16 video with bold 3-word captions, background music mix, and branded thumbnail — then uploads to YouTube on your UTC schedule.',
    caption: 'NO EDITING.',
    captionSub: 'UPLOADED AUTOMATICALLY',
    badge: 'Published to YouTube #Shorts',
    icon: Youtube,
  },
]

const FEATURES = [
  {
    icon: Globe,
    title: 'Multi-Source Trend Radar',
    desc: 'Pulls real-time signals from Google Trends, YouTube Most Popular across 10+ regions, GDELT, Reddit, Hacker News, and science/tech RSS feeds.',
    accent: 'rgba(6, 182, 212, 0.14)',
    color: 'var(--brand-3)',
  },
  {
    icon: Cpu,
    title: 'Gemini AI Topic & SEO Engine',
    desc: 'Researches facts automatically, enforces niche alignment, and outputs curiosity hooks, scripts, descriptions, hashtags, and thumbnail headlines.',
    accent: 'rgba(124, 58, 237, 0.15)',
    color: 'var(--link)',
  },
  {
    icon: Mic,
    title: 'Word-Synced Captions & Edge-TTS',
    desc: 'Captures Edge-TTS WordBoundary timestamps for crisp, frame-accurate captions across English, Urdu, Hindi, Spanish, French, and German voices.',
    accent: 'rgba(34, 197, 94, 0.14)',
    color: 'var(--green)',
  },
  {
    icon: Film,
    title: 'No-Repeat Stock Video Ledger',
    desc: 'Fetches portrait clips from Pexels with Pixabay fallback and reserves provider video IDs in your database so footage never repeats across uploads.',
    accent: 'rgba(245, 158, 11, 0.14)',
    color: 'var(--yellow)',
  },
  {
    icon: Calendar,
    title: '24/7 UTC Scheduler & Recovery',
    desc: 'Spreads 1–100 Shorts evenly between your UTC start and end window, auto-recovers interrupted jobs, and refreshes live YouTube views, likes, and comments.',
    accent: 'rgba(59, 130, 246, 0.14)',
    color: 'var(--blue)',
  },
  {
    icon: ShieldCheck,
    title: 'Encrypted OAuth & Smart Cleanup',
    desc: 'Stores YouTube OAuth tokens encrypted with Fernet, optionally archives renders to Cloudinary, and can auto-remove 0-view public Shorts after your chosen window.',
    accent: 'rgba(168, 85, 247, 0.14)',
    color: 'var(--purple)',
  },
]

const INTEGRATIONS = [
  'Google Gemini AI',
  'YouTube Data API v3',
  'Microsoft Edge TTS',
  'Pexels & Pixabay',
  'FFmpeg Renderer',
  'Google Trends & RSS',
  'Cloudinary Storage',
]

export default function Landing() {
  const { user } = useAuth()
  const { theme, toggleTheme } = useTheme()
  const [activeStep, setActiveStep] = useState(0)
  const [mobileOpen, setMobileOpen] = useState(false)

  useEffect(() => {
    const id = setInterval(() => {
      setActiveStep(prev => (prev + 1) % PIPELINE_STEPS.length)
    }, 3500)
    return () => clearInterval(id)
  }, [])

  const dashboardTarget = user ? '/dashboard' : '/login'
  const currentPreview = PIPELINE_STEPS[activeStep]

  const scrollToSection = id => {
    setMobileOpen(false)
    const el = document.getElementById(id)
    if (el) el.scrollIntoView({ behavior: 'smooth', block: 'start' })
  }

  return (
    <div className="landing-page">
      {/* ── Top Navbar ── */}
      <header className="landing-nav-wrap">
        <nav className="landing-nav" aria-label="Primary navigation">
          {/* Left: Brand + Theme toggle */}
          <div className="landing-nav-left">
            <Link to="/" className="landing-brand">
              <div className="landing-brand-icon">🎬</div>
              <span className="landing-brand-text gradient-text">AutoShorts</span>
            </Link>

            <button
              type="button"
              className="landing-theme-btn"
              onClick={toggleTheme}
              title={theme === 'light' ? 'Switch to dark theme' : 'Switch to light theme'}
              aria-label="Toggle color theme"
            >
              {theme === 'light' ? <Moon size={16} /> : <Sun size={16} />}
            </button>
            <div className="landing-desktop-links">
              <a href="#features" className="landing-nav-link" onClick={e => { e.preventDefault(); scrollToSection('features') }}>Features</a>
              <a href="#how-it-works" className="landing-nav-link" onClick={e => { e.preventDefault(); scrollToSection('how-it-works') }}>How It Works</a>
            </div>
          </div>

          {/* Right: [How It Works / Pipeline] -> [Features] -> [Login to Dashboard] */}
          <div className="landing-nav-right">
            <Link to={dashboardTarget} className="btn btn-primary btn-sm landing-login-cta">
              {user ? 'Dashboard' : 'Login to Dashboard'}
              <ArrowRight size={15} />
            </Link>
          </div>

          {/* Mobile Hamburger */}
          <div className="landing-mobile-actions">
            <Link to={dashboardTarget} className="btn btn-primary btn-sm">
              Login to Dashboard
            </Link>
            <button
              type="button"
              className="landing-menu-btn"
              onClick={() => setMobileOpen(o => !o)}
              aria-label="Toggle menu"
              aria-expanded={mobileOpen}
            >
              {mobileOpen ? <X size={20} /> : <Menu size={20} />}
            </button>
          </div>
        </nav>

        {mobileOpen && (
          <div className="landing-mobile-drawer">
            <a
              href="#how-it-works"
              className="landing-mobile-link"
              onClick={e => { e.preventDefault(); scrollToSection('how-it-works') }}
            >
              How It Works
            </a>
            <a
              href="#features"
              className="landing-mobile-link"
              onClick={e => { e.preventDefault(); scrollToSection('features') }}
            >
              Features
            </a>
            <Link to="/register" className="landing-mobile-link" onClick={() => setMobileOpen(false)}>
              Create Free Account
            </Link>
          </div>
        )}
      </header>

      <main>
        {/* ── Hero Section ── */}
        <section className="landing-hero">
          <div className="landing-container landing-hero-grid">
            <div className="landing-hero-copy">
              <div className="landing-eyebrow">
                <Zap size={14} />
                <span>Automated AI YouTube Shorts Studio</span>
              </div>

              <h1 className="landing-hero-title">
                Turn Live Trends into{' '}
                <span className="gradient-text">Published Shorts</span>{' '}
                on Autopilot
              </h1>

              <p className="landing-hero-subtitle">
                AutoShorts Engine discovers worldwide trends, writes original Gemini AI scripts,
                generates synced Edge-TTS voiceovers, pairs unique stock clips, renders 9:16 videos
                with FFmpeg, and publishes directly to your YouTube channel.
              </p>

              <div className="landing-hero-actions">
                <Link to={user ? '/dashboard' : '/register'} className="btn btn-primary btn-lg">
                  {user ? 'Open Your Dashboard' : 'Get Started Free'}
                  <ArrowRight size={18} />
                </Link>
                <a
                  href="#how-it-works"
                  className="btn btn-secondary btn-lg"
                  onClick={e => { e.preventDefault(); scrollToSection('how-it-works') }}
                >
                  <Play size={16} />
                  See How It Works
                </a>
              </div>

              <div className="landing-hero-highlights">
                <span><CheckCircle2 size={15} /> 7+ live trend sources</span>
                <span><CheckCircle2 size={15} /> 6 narration languages</span>
                <span><CheckCircle2 size={15} /> Zero duplicate topics or clips</span>
              </div>
            </div>

            {/* Interactive Pipeline + 9:16 Short Preview */}
            <div className="landing-hero-visual">
              <div className="landing-preview-shell">
                <div className="landing-preview-topbar">
                  <div className="landing-dots">
                    <span /><span /><span />
                  </div>
                  <span className="landing-preview-label">AutoShorts Pipeline Studio</span>
                  <span className="badge badge-success">Automated</span>
                </div>

                <div className="landing-preview-body">
                  {/* Left: 9:16 Short Frame Mockup */}
                  <div className="landing-phone-frame">
                    <div className="landing-phone-top">
                      <span className="landing-short-pill">#SHORTS</span>
                      <span className="landing-fps-pill">9:16 • 30fps</span>
                    </div>

                    <div className="landing-phone-captions">
                      <div className="landing-caption-box">
                        <span>{currentPreview.caption}</span>
                        <span className="landing-caption-accent">{currentPreview.captionSub}</span>
                      </div>
                    </div>

                    <div className="landing-phone-bottom">
                      <div className="landing-wave" aria-hidden="true">
                        <span /><span /><span /><span /><span /><span />
                      </div>
                      <div className="landing-phone-meta">{currentPreview.badge}</div>
                    </div>
                  </div>

                  {/* Right: Step Selector */}
                  <div className="landing-step-list">
                    {PIPELINE_STEPS.map((item, idx) => {
                      const Icon = item.icon
                      const isActive = idx === activeStep
                      return (
                        <button
                          key={item.id}
                          type="button"
                          className={`landing-step-btn${isActive ? ' active' : ''}`}
                          onClick={() => setActiveStep(idx)}
                        >
                          <div className="landing-step-icon">
                            <Icon size={16} />
                          </div>
                          <div className="landing-step-text">
                            <div className="landing-step-title">
                              <span>{item.step}. {item.title}</span>
                            </div>
                            <div className="landing-step-sub">{item.subtitle}</div>
                          </div>
                        </button>
                      )
                    })}
                  </div>
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* ── Powered-By Strip ── */}
        <section className="landing-strip" aria-label="Integrated technologies">
          <div className="landing-container landing-strip-inner">
            <span className="landing-strip-title">POWERED BY</span>
            <div className="landing-strip-items">
              {INTEGRATIONS.map(name => (
                <span key={name} className="landing-chip">{name}</span>
              ))}
            </div>
          </div>
        </section>

        {/* ── How It Works Section ── */}
        <section id="how-it-works" className="landing-section">
          <div className="landing-container">
            <div className="landing-section-head">
              <span className="badge badge-purple">How It Works</span>
              <h2>From trending signal to YouTube upload in four automated stages</h2>
              <p>
                Configure your channel niche, voice, and UTC schedule once — the engine handles
                research, media assembly, rendering, and publishing automatically.
              </p>
            </div>

            <div className="landing-workflow-grid">
              {PIPELINE_STEPS.map(step => {
                const Icon = step.icon
                return (
                  <article key={step.id} className="card landing-workflow-card">
                    <div className="landing-workflow-top">
                      <span className="landing-workflow-num">{step.step}</span>
                      <div className="landing-workflow-icon">
                        <Icon size={20} />
                      </div>
                    </div>
                    <h3>{step.title}</h3>
                    <p>{step.desc}</p>
                  </article>
                )
              })}
            </div>
          </div>
        </section>

        {/* ── Features Section ── */}
        <section id="features" className="landing-section landing-section-alt">
          <div className="landing-container">
            <div className="landing-section-head">
              <span className="badge badge-info">Features</span>
              <h2>Everything you need to run faceless Shorts channels at scale</h2>
              <p>
                Built for reliability on lean cloud servers with per-user isolation, persistent
                clip tracking, and live YouTube analytics.
              </p>
            </div>

            <div className="landing-features-grid">
              {FEATURES.map(feat => {
                const Icon = feat.icon
                return (
                  <article key={feat.title} className="card landing-feature-card">
                    <div
                      className="landing-feature-icon"
                      style={{ background: feat.accent, color: feat.color }}
                    >
                      <Icon size={22} />
                    </div>
                    <h3>{feat.title}</h3>
                    <p>{feat.desc}</p>
                  </article>
                )
              })}
            </div>
          </div>
        </section>

        {/* ── Operational Highlights ── */}
        <section className="landing-section">
          <div className="landing-container">
            <div className="landing-cta-banner">
              <div className="landing-cta-copy">
                <div className="landing-cta-tags">
                  <span><Layers size={14} /> Low-Memory FFmpeg (~80 MB RAM)</span>
                  <span><RefreshCw size={14} /> Auto Crash Recovery</span>
                  <span><Trash2 size={14} /> Optional 0-View Cleanup</span>
                </div>
                <h2>Ready to put your YouTube Shorts channel on autopilot?</h2>
                <p>
                  Connect your YouTube channel via OAuth, pick your niche and schedule, and let
                  AutoShorts Engine handle daily creation and uploads.
                </p>
              </div>
              <div className="landing-cta-actions">
                <Link to={user ? '/dashboard' : '/register'} className="btn btn-primary btn-lg">
                  {user ? 'Go to Dashboard' : 'Create Free Account'}
                  <ArrowRight size={18} />
                </Link>
                <Link to={dashboardTarget} className="btn btn-secondary btn-lg">
                  Login to Dashboard
                </Link>
              </div>
            </div>
          </div>
        </section>
      </main>

      {/* ── Footer ── */}
      <footer className="landing-footer">
        <div className="landing-container landing-footer-inner">
          <div className="landing-brand">
            <div className="landing-brand-icon">🎬</div>
            <span className="landing-brand-text gradient-text">AutoShorts Engine</span>
          </div>

          <div className="landing-footer-links">
            <a
              href="#how-it-works"
              onClick={e => { e.preventDefault(); scrollToSection('how-it-works') }}
            >
              How It Works
            </a>
            <a
              href="#features"
              onClick={e => { e.preventDefault(); scrollToSection('features') }}
            >
              Features
            </a>
            <Link to={dashboardTarget}>Login to Dashboard</Link>
            <Link to="/register">Register</Link>
          </div>
        </div>
      </footer>
    </div>
  )
}
