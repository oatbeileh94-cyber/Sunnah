// A small stand-in for the parts of Scriptable that the widget uses. It draws the widget with HTML,
// in Noto Naskh Arabic and Gelasio (same widths as Georgia), and reports anything that does not fit.
// It is not iOS: it checks logic, layout and text, not Apple's own fonts.
function makeScriptable({ date, family, screen, dark, query, files = {}, arFont = 'Naskh' }) {
  const log = { opened: [], page: null, widget: null, files, done: false, warnings: [] }
  class Color { constructor(l) { this.css = l } static dynamic(l, d) { return dark ? d : l } }
  class LinearGradient {}
  class Font {
    constructor(name, size) { this.css = `${/Bold/.test(name) ? 700 : 400} ${size}px ${/Geeza/.test(name) ? arFont : 'Gelasio'}`; this.size = size; this.ar = /Geeza/.test(name) }
    static semiboldSystemFont(s) { const f = new Font('x', s); f.css = `600 ${s}px Inter, sans-serif`; f.sys = true; return f }
    static mediumSystemFont(s) { const f = new Font('x', s); f.css = `500 ${s}px Inter, sans-serif`; f.sys = true; return f }
  }
  class Size { constructor(w, h) { this.width = w; this.height = h } }
  class Text {
    constructor(t) { if (typeof t !== 'string') throw Error('addText needs a string'); this.t = t }
    leftAlignText() { this.al = 'left' } rightAlignText() { this.al = 'right' } centerAlignText() { this.al = 'center' }
    dom() {
      const e = document.createElement('div'); e.className = 'text'; e.textContent = this.t; e.dir = 'auto'
      e.style.cssText = `font:${this.font.css};line-height:${this.font.ar ? 'normal' : 1.19};color:${this.textColor.css};text-align:${this.al || 'left'};` +
        (this.lineLimit === 1 ? 'white-space:nowrap;' : '')
      return e
    }
  }
  class Stack {
    constructor(v) { this.kids = []; this.v = v; this.spacing = 0 }
    addText(t) { const x = new Text(t); this.kids.push(x); return x }
    addStack() { const x = new Stack(false); this.kids.push(x); return x }
    addSpacer(n) { this.kids.push({ dom: () => { const e = document.createElement('div'); e.style.cssText = n == null ? 'flex:1 1 0' : `flex:0 0 ${n}px`; return e } }) }
    layoutVertically() { this.v = true } centerAlignContent() { this.c = true }
    setPadding(...p) { this.p = p }
    dom() {
      const e = document.createElement('div'); e.className = 'stack'
      e.style.cssText = `display:flex;flex:0 0 auto;flex-direction:${this.v ? 'column' : 'row'};gap:${this.spacing}px;align-items:${this.c ? 'center' : 'flex-start'};` +
        (this.size && this.size.width ? `width:${this.size.width}px;` : '') + (this.size && this.size.height ? `height:${this.size.height}px;` : '') +
        (this.backgroundColor ? `background:${this.backgroundColor.css};` : '')
      this.kids.forEach(k => e.append(k.dom())); return e
    }
  }
  class ListWidget extends Stack { constructor() { super(true) } }
  class WebView {
    async loadHTML(h) { this.html = h; this.box = document.createElement('div'); this.box.innerHTML = h.replace(/'Geeza Pro'/g, arFont) }
    async evaluateJavaScript(js) { document.body.append(this.box); try { return (0, eval)(js) } finally { this.box.remove() } }
    async present() { log.page = this.html; log.web = this }
  }
  const RealDate = Date
  class FakeDate extends RealDate { constructor(...a) { a.length ? super(...a) : super(date) } }
  const fm = { libraryDirectory: () => '/lib', joinPath: (a, b) => a + '/' + b, fileExists: p => p in files, readString: p => files[p], writeString: (p, s) => { files[p] = s } }
  return { log, env: {
    Color, LinearGradient, Font, Size, ListWidget, WebView, Date: FakeDate,
    FileManager: { local: () => fm }, Device: { screenSize: () => new Size(...screen) },
    URLScheme: { forRunningScript: () => 'scriptable:///run/Hadith%20of%20the%20Day' }, Safari: { open: u => log.opened.push(u) },
    Script: { setWidget: w => { log.widget = w }, complete: () => { log.done = true } },
    config: { runsInWidget: !!family, widgetFamily: family }, args: { queryParameters: query || {} },
    console: { warn: m => log.warnings.push(m), log() {} } } }
}
async function runScript(src, opts, tail = '') {
  const { log, env } = makeScriptable(opts)
  const F = Object.getPrototypeOf(async function () {}).constructor
  const extra = await new F(...Object.keys(env), src + tail)(...Object.values(env))
  return { log, extra }
}
// Draw a widget at its real size and list what sticks out.
function drawWidget(w, [width, height]) {
  const box = document.createElement('div'); box.className = 'widget'
  const g = w.backgroundGradient.colors.map(c => c.css)
  box.style.cssText = `width:${width}px;height:${height}px;padding:${w.p.map(n => n + 'px').join(' ')};background:linear-gradient(${g})`
  const inner = w.dom(); inner.style.height = '100%'; inner.style.width = '100%'; box.append(inner); document.body.append(box)
  const b = inner.getBoundingClientRect(), bad = []
  if (inner.scrollHeight > inner.clientHeight + 1) bad.push(`too tall by ${inner.scrollHeight - inner.clientHeight}`)
  for (const t of box.querySelectorAll('.text')) {
    const r = document.createRange(); r.selectNodeContents(t); const q = r.getBoundingClientRect(), p = t.parentElement.getBoundingClientRect()
    if (q.left < b.left - 1 || q.right > b.right + 1 || q.width > p.width + 1) bad.push('too wide: ' + t.textContent.slice(0, 30))
  }
  return { box, bad }
}
