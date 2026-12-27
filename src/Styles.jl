const PORTFOLIO_CSS = raw"""
@font-face {
  font-family: 'IBM Plex Mono';
  src: url('/fonts/IBMPlexMono-Regular.woff2') format('woff2');
  font-display: swap;
}
:root {
  color-scheme: dark;
  --background: #101010;
  --ink: #f1f0eb;
  --muted: #a7a7a1;
  --rule: #383834;
  --mono: 'IBM Plex Mono', monospace;
  --sans: 'Helvetica Neue', Helvetica, Arial, sans-serif;
  --edge: clamp(1.1rem, 3.5vw, 4rem);
}
* { box-sizing: border-box; }
[hidden] { display: none !important; }
body { margin: 0; color: var(--ink); background: var(--background); font: 1rem/1.6 var(--sans); }
h1, h2, h3, p, figure { margin: 0; }
h1, h2, h3 { font: 600 1.5rem/1.06 var(--sans); letter-spacing: -.045em; overflow-wrap: anywhere; }
h1, .reading h2 { font-size: clamp(2.8rem, 5.5vw, 5.6rem); letter-spacing: -.055em; }
a, button, summary { color: inherit; cursor: pointer; text-underline-offset: .25em; }
a:hover, summary:hover, button:hover { color: #fff; }
:focus-visible { outline: 2px solid var(--ink); outline-offset: 4px; }
img, svg { display: block; max-width: 100%; height: auto; }
button, input, select { font: inherit; }
button { border: 0; background: transparent; padding: 0; }
.document-main, .reading { width: min(52rem, 100% - 2 * var(--edge)); margin: auto; }
.document-main { padding-block: var(--edge); }
.portfolio-return, .meta, .entry-date, .panel-kicker, .project-technologies, .entry-when, time {
  font: .79rem/1.5 var(--mono); color: var(--muted);
}
.portfolio-return { display: inline-block; margin-bottom: 2rem; }
.document-main h1, .reading h2 { margin-bottom: .5em; }
.page-intro, .section-heading { padding-bottom: 1rem; border-bottom: 1px solid var(--rule); }
.page-intro { margin-bottom: 1.6rem; }
.hero-links, .document-links, .section-heading, .note-dates, .note-neighbors, .project-actions {
  display: flex; align-items: baseline; flex-wrap: wrap; gap: .5rem 1rem;
}
.section-heading, .note-neighbors { justify-content: space-between; }
.project-list, .note-list, .experience-ledger, .notes-ledger, .contact-ledger, .project-index {
  list-style: none; padding: 0; margin: 0;
}
.project-row, .note-list li, .experience-entry, .experience-ledger li, .notes-ledger li, .contact-ledger li, .panel-project {
  border-top: 1px solid var(--rule); padding-block: 1rem;
}
.experience-entry, .experience-ledger li, .note-list li, .notes-ledger li, .project-detail {
  display: grid; grid-template-columns: minmax(8rem, 25%) minmax(0, 1fr); gap: .5rem 1.25rem;
}
.entry-date span { display: block; }
.experience-role, .role { color: var(--muted); margin: .4rem 0; }
.cv-section + .cv-section, .note-neighbors, .related-projects, .panel-foot { margin-top: 2rem; }
.prose { max-width: 72ch; overflow-wrap: anywhere; }
.prose h2, .prose h3 { margin-block: 1.4em .45em; font-size: 1.5rem; }
.prose p + p, .inline-content, .panel-project details { margin-top: 1rem; }
.prose ul, .prose ol { padding-left: 1.35rem; }
.prose pre, .prose table { max-width: 100%; overflow: auto; display: block; }
.prose code { font-family: var(--mono); }
.prose table { border-collapse: collapse; }
.prose :is(td,th) { padding: .4rem .6rem; border: 1px solid var(--rule); }
.note-neighbors a { display: grid; }
.project-plate, .backbone-plate { margin-block: 1rem; max-width: 21rem; }
.project-plate svg { width: 100%; font: 13px var(--mono); fill: var(--ink); }
.diagram-grid { fill: none; stroke: #2a2a28; stroke-width: .6; }
.diagram-node { fill: #101010; stroke: #8a8a84; }
.diagram-arrow { stroke: #8a8a84; fill: none; }
@media (max-width: 560px) {
  .project-detail, .experience-entry, .experience-ledger li, .note-list li, .notes-ledger li {
    grid-template-columns: 1fr;
  }
}
"""

const PROTEIN_CSS = raw"""
#intro { min-height: 100svh; }
#intro > h1 { text-align: center; padding-top: 4rem; font-size: clamp(2.6rem, 5.25vw, 6rem); }
#protein { display: none; }
.sections, .overview, .explore, .hud { font: .78rem/1.4 var(--mono); }
.sections { position: absolute; z-index: 5; right: var(--edge); top: 1.2rem; }
.sections summary { text-align: right; list-style: none; }
.sections summary::-webkit-details-marker { display: none; }
.sections nav { background: #101010; padding: .5rem 0; }
.sections a { display: block; border-left: 3px solid var(--color); padding: .55rem 1.5rem .55rem .9rem; }
.sections a, .overview, .explore { text-decoration: none; }
.sections a:hover, .sections a[aria-current=location], .overview:hover, .explore:hover { text-decoration: underline; }
.hud { font-size: .7rem; color: #a7a7a1; text-align: right; padding: 1rem var(--edge); }
.hud button { color: var(--ink); margin-right: 1rem; }
.fallback { font: min(1.4vw, 1.34vh)/1.2 var(--mono); text-align: center; margin: 1.5rem auto; }
.explore { margin-left: var(--edge); }
/* Keep the linear fallback out of the first paint until the viewer selects a panel. */
@media (scripting: enabled) {
  #intro:not(.interactive) .reading { display: none; }
}
.reading { padding: 2rem 0; }
.reading [data-node-page] { margin-block: 3rem; }
.panel-lede { font-size: clamp(1.22rem, 2.1vw, 1.65rem); letter-spacing: -.025em; line-height: 1.35; }
.panel-lede + p, .research-entry { margin-top: 1.4rem; }
.research-entry h3, .panel-project h3 { margin-block: .5rem; }
.panel-link { display: inline-block; margin: .8rem .8rem 0 0; }
.project-index { display: flex; flex-wrap: wrap; gap: .45rem 1.1rem; margin-bottom: 1.6rem; }
.project-technologies { margin-block: .6rem; }
.panel-project h3 { font-size: 1.9rem; }
.reading summary { font-weight: 600; }
.reading .prose h2 { font-size: 1.4rem; }
.reading .backbone-plate { width: min(16rem, 75%); margin-inline: auto; }
.contact-ledger { margin-top: 1.5rem; }
.contact-ledger a { display: block; }
.activity { margin-block: 1.5rem 2rem; }
.calendar { display: grid; grid-template-columns: repeat(var(--weeks),1fr); gap: clamp(1px,.16vw,3px); }
.calendar span { background: #2a2a28; aspect-ratio: 1; }
.calendar [data-level="1"] { background: #17424b; }
.calendar [data-level="2"] { background: #206b78; }
.calendar [data-level="3"] { background: #319bab; }
.calendar [data-level="4"] { background: #43c6d8; }
.activity figcaption { margin-top: .6rem; }
.pulls { list-style: none; padding: 0; margin-bottom: 0; }
.pulls li { padding-block: .85rem; border-top: 1px solid var(--rule); }
.pulls a { display: block; margin-top: .25rem; overflow-wrap: anywhere; }
.interactive { height: calc(var(--sections) * 100vh); }
.interactive :is(.overview,.explore,.hud,.sections,h1,#protein,.reading) { position: fixed; }
#intro.interactive > h1 { left: 0; right: 0; top: 6dvh; padding: 0; }
.interactive .overview { left: var(--edge); top: 1.2rem; z-index: 2; }
.interactive .explore { bottom: 1.45rem; left: var(--edge); margin: 0; }
.interactive .hud { bottom: 1.45rem; right: var(--edge); padding: 0; }
.interactive #protein {
  display: block; inset: 0; width: 100%; height: 100dvh;
  cursor: grab; touch-action: none; user-select: none;
}
.interactive #protein:active { cursor: grabbing; }
.interactive .reading {
  inset: 12dvh auto 10dvh var(--edge); width: min(52rem, 48vw); padding: 0;
  pointer-events: none;
}
.interactive .reading [data-node-page] {
  position: absolute; inset: 0; overflow: auto; scrollbar-width: thin; scrollbar-color: #383834 transparent;
  margin: 0; padding: .5rem .85rem .5rem .25rem; pointer-events: auto;
}
.interactive .reading [data-node-page]:focus { outline: none; }
#intro.interactive > h1 { z-index: 1; pointer-events: none; }
#intro.interactive > h1[inert] { visibility: hidden; }
@media (prefers-reduced-motion: no-preference) {
  .interactive .reading [data-node-page], #intro.interactive > h1 {
    transition: opacity .32s ease, transform .48s cubic-bezier(.22,.7,.2,1), visibility .32s;
  }
  .interactive .reading [data-node-page][hidden] {
    display: block !important; opacity: 0; visibility: hidden; pointer-events: none;
    transform: translateY(1rem);
  }
  #intro.interactive > h1[inert] { opacity: 0; visibility: hidden; transform: translateY(-.65rem); }
  .interactive .reading [data-node-page]:not([hidden]) { transition-delay: .16s; }
  .interactive[data-active="1"] .reading [data-node-page]:not([hidden]) { transition-delay: .28s; }
  .interactive .overview, .interactive .explore { animation: reveal .35s ease; }
  @keyframes reveal { from { opacity: 0; } }
}
@media (max-width: 760px) {
  #intro.interactive > h1 { top: 10dvh; font-size: clamp(2.5rem, 11.5vw, 4.7rem); }
  .interactive .reading { inset: 38dvh var(--edge) 10dvh; width: auto; }
  .interactive .hud { bottom: 1rem; font-size: .66rem; max-width: calc(100% - 2 * var(--edge)); }
  .interactive .explore { bottom: 3.3rem; }
  .interactive .hud button { margin-right: .35rem; }
  .reading .backbone-plate { width: 10rem; }
}
@media (max-width: 390px) {
  .interactive .hud { font-size: .6rem; }
  .interactive .hud button { margin-right: .2rem; }
}
@media (max-height: 520px) and (orientation: landscape) {
  #intro.interactive > h1 { top: 6dvh; font-size: 2.15rem; }
  .interactive .reading { inset: 15dvh auto 12dvh var(--edge); width: 48vw; }
  .interactive .hud, .interactive .explore { bottom: .55rem; }
}
"""
