import { useId, useRef, useState } from 'react'

export default function StudioScene({ step, steps, onStep }) {
  const sceneRef = useRef(null)
  const [replay, setReplay] = useState(0)
  const moveScene = event => {
    if (event.pointerType !== 'mouse' || window.matchMedia('(prefers-reduced-motion: reduce)').matches) return
    const box = event.currentTarget.getBoundingClientRect()
    sceneRef.current?.style.setProperty('--scene-x', ((event.clientX - box.left) / box.width - .5) * 16 + 'px')
    sceneRef.current?.style.setProperty('--scene-y', ((event.clientY - box.top) / box.height - .5) * 12 + 'px')
  }
  const resetScene = () => {
    sceneRef.current?.style.setProperty('--scene-x', '0px')
    sceneRef.current?.style.setProperty('--scene-y', '0px')
  }
  const id = useId().replace(/:/g, '')
  const paint = name => 'url(#' + id + name + ')'
  return (
    <div className="studio-scene" data-step={step} ref={sceneRef} onPointerMove={moveScene} onPointerLeave={resetScene}>
      <button type="button" className="studio-scene-label" onClick={() => setReplay(n => n + 1)} title="Replay studio animation"><span /> REPLAY MOTION ↻</button>
      <svg key={replay} className="studio-illustration" viewBox="0 0 560 480" role="img" aria-label="Animated film camera character on a luminous studio stage">
        <defs>
          <radialGradient id={id+'halo'}><stop stopColor="#46eab2" stopOpacity=".65"/><stop offset=".55" stopColor="#107d68" stopOpacity=".25"/><stop offset="1" stopColor="#072b26" stopOpacity="0"/></radialGradient>
          <linearGradient id={id+'body'} x1="0" y1="0" x2=".85" y2="1"><stop stopColor="#e0fff0"/><stop offset=".16" stopColor="#6de4bd"/><stop offset=".5" stopColor="#20a887"/><stop offset=".82" stopColor="#11705f"/><stop offset="1" stopColor="#084c43"/></linearGradient>
          <linearGradient id={id+'side'} x2=".9" y2="1"><stop stopColor="#37c9a1"/><stop offset="1" stopColor="#073b34"/></linearGradient>
          <radialGradient id={id+'lens'} cx=".32" cy=".25" r=".85"><stop stopColor="#d9f8ff"/><stop offset=".15" stopColor="#71c8fa"/><stop offset=".36" stopColor="#3565b6"/><stop offset=".6" stopColor="#17244e"/><stop offset=".84" stopColor="#10152e"/><stop offset="1" stopColor="#5662a1"/></radialGradient>
          <linearGradient id={id+'metal'} x1="0" y1="0" x2="1" y2="1"><stop stopColor="#e7fff4"/><stop offset=".25" stopColor="#72b6a5"/><stop offset=".52" stopColor="#1b504c"/><stop offset=".76" stopColor="#83c6b1"/><stop offset="1" stopColor="#173e3a"/></linearGradient>
          <linearGradient id={id+'stage'} x2="0" y2="1"><stop stopColor="#357c6c"/><stop offset="1" stopColor="#0a302b"/></linearGradient>
          <radialGradient id={id+'floor'}><stop stopColor="#66dfb0"/><stop offset=".65" stopColor="#237b62"/><stop offset="1" stopColor="#14463b"/></radialGradient>
          <filter id={id+'blur'} x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="8"/></filter>
          <linearGradient id={id+"beam"} x2="0" y2="1"><stop stopColor="#baffd2" stopOpacity=".3"/><stop offset="1" stopColor="#66ffad" stopOpacity="0"/></linearGradient>
        </defs>
        <path className="studio-light-beam" d="M270 0h20l112 340H158z" fill={paint("beam")}/>
        <g className="studio-dust" fill="#b7ffd1">
          <circle cx="125" cy="146" r="2.2"/><circle cx="412" cy="126" r="2"/><circle cx="151" cy="301" r="1.8"/>
          <circle cx="376" cy="71" r="2.4"/><circle cx="445" cy="198" r="1.8"/><circle cx="202" cy="61" r="1.6"/>
        </g>
        <ellipse cx="282" cy="225" rx="272" ry="222" fill={paint('halo')}/>
        <g className="studio-orbits" fill="none" stroke="#77efc1">
          <ellipse cx="280" cy="240" rx="235" ry="91" transform="rotate(-20 280 240)" opacity=".27"/>
          <ellipse cx="280" cy="240" rx="245" ry="114" transform="rotate(24 280 240)" opacity=".13"/>
        </g>
        <g fill="#a8ffdb" className="studio-stars">
          <circle cx="69" cy="115" r="2"/><circle cx="465" cy="89" r="2.5"/><circle cx="500" cy="227" r="2"/><circle cx="104" cy="274" r="2.5"/><circle cx="388" cy="57" r="1.7"/><path d="M89 180v12m-6-6h12M465 150v12m-6-6h12" stroke="#a8ffdb" strokeWidth="2"/>
        </g>
        <ellipse cx="280" cy="414" rx="170" ry="19" fill="#031914" opacity=".7" filter={paint('blur')}/>
        <path d="M105 365v22c0 27 78 48 175 48s175-21 175-48v-22z" fill={paint('stage')} stroke="#3b9d7a"/>
        <ellipse cx="280" cy="365" rx="175" ry="46" fill={paint('floor')} stroke="#72e9b8" strokeWidth="2"/>
        <ellipse cx="280" cy="365" rx="151" ry="36" fill="none" stroke="#a5ffd6" opacity=".46"/>
        <ellipse className="studio-stage-pulse" cx="280" cy="365" rx="150" ry="35" fill="none" stroke="#adffd1" strokeWidth="2"/>
        <ellipse cx="280" cy="363" rx="91" ry="19" fill="#082d25" opacity=".6" filter={paint('blur')}/>
        <g className="studio-character">
          <g stroke={paint('metal')} strokeWidth="16" strokeLinecap="round" fill="none">
            <path d="M217 274q-47 3-48-41"/><path d="M349 262q42 3 48-38"/>
            <path d="M243 311l-8 37m86-37 10 37"/>
          </g>
          <g fill={paint('side')} stroke="#62d3ae" strokeWidth="2">
            <ellipse cx="168" cy="227" rx="13" ry="17" transform="rotate(-18 168 227)"/>
            <ellipse cx="398" cy="217" rx="13" ry="17" transform="rotate(15 398 217)"/>
            <ellipse cx="229" cy="351" rx="24" ry="11"/><ellipse cx="335" cy="351" rx="24" ry="11"/>
          </g>
          <path d="M205 187l37-27 126 17 19 26-19 101-38 24-121-24z" fill={paint('side')} stroke="#56c3a1" strokeWidth="2"/>
          <path d="M205 187q-9 5-9 22l5 72q2 20 21 25l107 22q22 3 30-19l19-92q4-22-18-29l-120-27q-20-5-35 26z" fill={paint('body')} stroke="#79e6c0" strokeWidth="2"/>
          <path d="M213 193q8-22 29-18l105 23" fill="none" stroke="#e4fff1" opacity=".65" strokeWidth="4" strokeLinecap="round"/>
          <g transform="translate(283 244) rotate(11)">
            <ellipse rx="57" ry="59" fill="#06473c" stroke="#84eac4" strokeWidth="3"/>
            <ellipse rx="49" ry="52" fill={paint('metal')}/>
            <ellipse rx="40" ry="43" fill={paint('lens')} stroke="#173b4c" strokeWidth="4"/>
            <ellipse cx="-14" cy="-21" rx="14" ry="7" fill="#e7fbff" opacity=".8" transform="rotate(-28 -14 -21)"/>
            <circle cx="16" cy="16" r="5" fill="#8d92ff" opacity=".75"/>
          </g>
          <g transform="translate(223 120) rotate(-12)">
            <circle r="36" fill={paint('metal')} stroke="#b0f9d8" strokeWidth="2"/>
            <circle r="27" fill="#124c40"/>
            <g className="studio-reel" fill="#4bb68f"><circle cy="-15" r="8"/><circle cx="15" cy="5" r="8"/><circle cx="-15" cy="5" r="8"/></g>
            <circle r="4" fill="#b0e6ce"/>
          </g>
          <g transform="translate(305 114) rotate(12)">
            <circle r="43" fill={paint('metal')} stroke="#b0f9d8" strokeWidth="2"/>
            <circle r="33" fill="#124c40"/>
            <g className="studio-reel" fill="#4bb68f"><circle cy="-19" r="9"/><circle cx="19" cy="6" r="9"/><circle cx="-19" cy="6" r="9"/></g>
            <circle r="5" fill="#b0e6ce"/>
          </g>
        </g>
        <g transform="translate(449 283) rotate(16)"><g className="studio-satellite">
          <rect x="-26" y="-21" width="52" height="43" rx="8" fill={paint('side')} stroke="#79ddb3"/>
          <path d="M-26-14l52-9v-12l-52 9z" fill="#8ce8bc" stroke="#d3ffe3"/>
          <path d="M-19-25l7 7m7-12 7 8m8-11 7 8" stroke="#195c4b" strokeWidth="5"/>
          <path d="M-12 0h24m-24 8h17" stroke="#86dcb8" strokeWidth="2" opacity=".7"/>
        </g></g>
      </svg>
      <div className="studio-scene-footer">
        <div><small>PIPELINE PREVIEW</small><strong>{steps[step].title}</strong></div>
        <div className="studio-step-buttons" aria-label="Preview pipeline stages">
          {steps.map((item, index) => <button type="button" key={item.id} className={index === step ? 'selected' : ''} onClick={() => onStep(index)} aria-label={item.title} aria-pressed={index === step}>{item.step}</button>)}
        </div>
      </div>
    </div>
  )
}


