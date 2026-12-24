// Variables used by Scriptable.
// These must be at the very top of the file. Do not edit.
// icon-color: deep-green; icon-glyph: book-open;

// Hadith of the Day: one hadith from Sahih al-Bukhari for each day of the year.
// Numbers follow the sunnah.com reference numbering. Every text is stored below, so it works offline.
// Built by tools/build.py. The texts are copied from published datasets: do not edit them by hand.

const HADITHS = /*HADITHS*/[]

// ---------- Which hadith ----------

// Day of the year (1 to 366) in the phone's own calendar day. UTC is only used to subtract
// two dates, so a change to summer time cannot shift the result.
function dayOfYear(d) {
  return Math.round((Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) - Date.UTC(d.getFullYear(), 0, 1)) / 864e5) + 1
}
function nextMidnight(d) { return new Date(d.getFullYear(), d.getMonth(), d.getDate() + 1, 0, 0, 0) }
const hadithFor = d => HADITHS[dayOfYear(d) - 1]
// The hadith without its chain of narrators: a slice of the full text, never a separate copy.
const shownArabic = h => h.arabicFull.slice(h.show[0], h.show[1])
const reference = h => `Sahih al-Bukhari ${h.number}`
const narrated = h => 'Narrated by ' + h.narrator
const nice = s => s.replace(/`/g, '‘')   // the source types the letter ‘ayn as a back-tick

// ---------- Look ----------

const color = (light, dark) => Color.dynamic(new Color(light), new Color(dark))
const INK = color('#12392E', '#F6EFDC')
const SOFT = color('#2F5548', '#D5DBCB')
const GOLD = color('#7F5E17', '#DDBF72')
const LINE = color('#D2B76C', '#7D6A37')
function background() {
  const g = new LinearGradient()
  g.colors = [color('#FCF8EC', '#12382D'), color('#F3EAD2', '#0A211A')]
  g.locations = [0, 1]
  return g
}
const arFont = size => new Font('GeezaPro', size)       // Naskh style, built into iOS
const enFont = size => new Font('Georgia', size)

// ---------- Will it fit? Scriptable cannot measure text, so widths are worked out here ----------
// Widths in em. Arabic: [initial, isolated, middle, final] form of each letter.

const AR_W = {"ا":[0.24,0.24,0.29,0.29],"ل":[0.21,0.59,0.28,0.63],"ع":[0.5,0.6,0.45,0.52],"م":[0.46,0.49,0.45,0.57],"ب":[0.27,0.77,0.33,0.86],"ن":[0.27,0.59,0.33,0.62],"ي":[0.34,0.62,0.4,0.73],"ة":[0.41,0.41,0.49,0.49],"و":[0.47,0.47,0.51,0.51],"ك":[0.41,0.56,0.5,0.78],"ر":[0.39,0.39,0.44,0.44],"ى":[0.27,0.62,0.33,0.73],"ف":[0.42,0.85,0.43,0.86],"ت":[0.34,0.77,0.4,0.86],"ه":[0.51,0.63,0.42,0.49],"ج":[0.64,0.64,0.71,0.71],"س":[0.66,1.01,0.7,1.06],"د":[0.41,0.41,0.51,0.51],"ص":[0.79,1.1,0.82,1.14],"ز":[0.39,0.39,0.44,0.44],"ث":[0.34,0.77,0.4,0.86],"خ":[0.64,0.64,0.71,0.71],"ق":[0.42,0.65,0.43,0.68],"ح":[0.64,0.64,0.71,0.71],"ذ":[0.41,0.41,0.51,0.51],"ط":[0.66,0.77,0.67,0.81],"غ":[0.5,0.6,0.45,0.52],"ش":[0.66,1.01,0.7,1.06],"ء":[0.44,0.44,0.44,0.44],"ض":[0.79,1.1,0.82,1.14],"ظ":[0.66,0.77,0.67,0.81],"لا":[0,0.52,0,0.65]}
const EN_W = {"0":0.614,"1":0.43,"2":0.559,"3":0.552,"4":0.565,"5":0.528,"7":0.502,"A":0.671,"l":0.286,"a":0.504,"h":0.582,"'":0.215,"s":0.432," ":0.241,"M":0.927,"e":0.483,"n":0.591,"g":0.509,"r":0.41,"(":0.375,"ﷺ":2,")":0.375,"i":0.293,"d":0.574,",":0.27,"\"":0.412,"T":0.619,"w":0.737,"o":0.539,"f":0.325,"p":0.571,"u":0.575,"t":0.345,"v":0.497,"y":0.492,"c":0.454,".":0.27,"S":0.561,"m":0.881,"H":0.815,"b":0.56,"N":0.767,"U":0.756,"-":0.374,"K":0.694,":":0.313,"B":0.654,"O":0.744,"P":0.61,"`":0.5,"I":0.39,"k":0.536,"q":0.56,"C":0.642,"x":0.505,"Z":0.602,"D":0.749,"R":0.702,"W":0.976,"?":0.479,"G":0.725,"z":0.444,"F":0.599,"J":0.518,";":0.313,"j":0.292,"!":0.331,"E":0.653,"Q":0.744,"V":0.667,"Y":0.615,"L":0.604,"ã":0.504,"6":0.57,"8":0.57,"9":0.57,"X":0.7,"‘":0.25,"’":0.25,"·":0.27}

// Measured once on this iPhone when the script is opened (see calibrate). Until then: careful guesses.
let cal = { width: 1.06, line: 1.5 }
const calFile = () => { const f = FileManager.local(); return [f, f.joinPath(f.libraryDirectory(), 'hadith-of-the-day-font.json')] }
try {
  const [f, p] = calFile()
  if (f.fileExists(p)) {
    const c = JSON.parse(f.readString(p))
    if (c.width > 0.6 && c.width < 1.6 && c.line >= 1 && c.line < 2.2) cal = c
  }
} catch (e) {}

function arWidth(word) {
  const s = word.normalize('NFD').replace(/\p{M}/gu, '')
  let w = 0, joined = 0
  for (let i = 0; i < s.length; i++) {
    let c = s[i]
    if (c < '\u0621' || c > '\u064a') { w += /[.،؛:,]/.test(c) ? 0.25 : 0.45; joined = 0; continue }
    if (c === 'ل' && s[i + 1] === 'ا') { c = 'لا'; i++ }
    const next = s[i + 1]
    const joins = next >= '\u0627' && next <= '\u064a' && !/[اءدذرزوةى]|لا/.test(c) ? 1 : 0
    const forms = AR_W[c] || [0.7, 0.9, 0.7, 0.9]
    w += forms[joined * 2 + 1 - joins]
    joined = joins
  }
  return w
}
function enWidth(word) { let w = 0; for (const c of word) w += EN_W[c] || 0.62; return w * 1.04 }

function wrap(text, em, measure, space) {
  const lines = []
  let line = '', used = 0
  for (const word of text.split(' ')) {
    const w = measure(word)
    if (line && used + space + w > em) { lines.push(line); line = word; used = w }
    else { used += (line ? space : 0) + w; line += (line ? ' ' : '') + word }
    if (used > em) return null            // a single word wider than the line
  }
  return lines.concat(line)
}
// Extra space between Arabic lines, in em. The tight gap is used only where it lets the whole text fit.
const GAP = 0.28, TIGHT = 0.06
function arabicBlock(text, size, width, gap = GAP) {
  const lines = wrap(text, width / size, w => arWidth(w) * cal.width, 0.23 * cal.width)
  return lines && { lines, size, gap: gap * size, height: (lines.length * (cal.line + gap) - gap) * size }
}
function englishBlock(text, size, width) {
  const lines = wrap(nice(text), width / size, enWidth, 0.25)
  return lines && { text: nice(text), size, height: lines.length * size * 1.2 }
}

// ---------- Widget sizes in points, by screen (the smaller value where iOS has two) ----------

const SIZES = [ // screen width, height, small, wide, tall
  [440, 956, 176, 378, 390], [430, 932, 170, 364, 382], [428, 926, 170, 364, 382], [420, 912, 170, 364, 376],
  [414, 896, 165, 356, 366], [414, 736, 157, 348, 351], [402, 874, 162, 348, 358], [393, 852, 158, 338, 354],
  [390, 844, 158, 338, 352], [375, 812, 155, 329, 343], [375, 667, 146, 319, 318], [360, 780, 151, 325, 340]]
function widgetSize(family) {
  const s = Device.screenSize(), w = Math.min(s.width, s.height), h = Math.max(s.width, s.height)
  const [, , small, wide, tall] = SIZES.find(r => w >= r[0] && h >= r[1]) || [0, 0, 137, 286, 290]
  return family === 'small' ? [small, small] : family === 'medium' ? [wide, small] : [wide, tall]
}

// ---------- Drawing ----------

function put(stack, text, font, ink, lines = 1) {
  const t = stack.addText(text)
  t.font = font; t.textColor = ink; t.lineLimit = lines; t.minimumScaleFactor = 0.6
  return t
}
// One row per line: Scriptable has no line spacing of its own.
function drawArabic(parent, block, width, centered) {
  const col = parent.addStack()
  col.layoutVertically(); col.spacing = block.gap
  for (const line of block.lines) {
    const row = col.addStack()
    row.size = new Size(width, 0)
    row.addSpacer()
    const t = put(row, line, arFont(block.size), INK)
    if (centered) { row.addSpacer(); t.centerAlignText() } else t.rightAlignText()
  }
}
function drawEnglish(parent, block, width) {
  const row = parent.addStack()
  row.size = new Size(width, 0)
  put(row, block.text, enFont(block.size), SOFT, 0).leftAlignText()
  row.addSpacer()
}
function rule(parent, w, h) {
  const s = parent.addStack()
  s.size = new Size(w, h); s.backgroundColor = LINE
  s.addSpacer()
}
function line(parent, width, parts) {      // one row of small text, [text, colour] at the left and right end
  const row = parent.addStack()
  row.size = new Size(width, 0); row.centerAlignContent()
  parts.forEach(([text, ink, font], i) => { if (i) row.addSpacer(); put(row, text, font || Font.semiboldSystemFont(11), ink) })
  if (parts.length === 1) row.addSpacer()
}
const MORE = 'Tap to read more'
const FOOT = 14                            // height of a line of 11 pt text

const range = (from, to) => Array.from({ length: from - to + 1 }, (_, i) => from - i)
const firstFit = (list, make) => { for (const x of list) { const r = make(x); if (r) return r } return null }

// What each size can show in full. 'none' means: no part of the text, only the reference and "Tap to read more".
function plan(h, family, W, H) {
  const ar = shownArabic(h)
  const arabicOnly = (sizes, room) => firstFit([GAP, TIGHT], gap => firstFit(sizes, s => { const a = arabicBlock(ar, s, W, gap); return a && a.height <= room && { kind: 'arabic', a } }))
  const none = { kind: 'none' }
  if (family === 'small') return arabicOnly(range(22, 13), H - FOOT - 8) || none
  if (family === 'medium') {
    const col = (W - 21) / 2, room = H - FOOT - 8
    const both = firstFit([GAP, TIGHT], gap => firstFit(range(20, 14), s => {
      const a = arabicBlock(ar, s, col, gap)
      if (!a || a.height > room) return null
      const e = firstFit(range(15, 11), t => { const b = englishBlock(h.english, t, col); return b && b.height <= room && b })
      return e && { kind: 'both', a, e, col }
    }))
    return both || arabicOnly(range(20, 14), room) || none
  }
  const foot = englishBlock(narrated(h), 11, W).height + englishBlock(h.bookEn, 11, W).height + FOOT + 4
  const room = H - FOOT - 8 - foot - 10
  return firstFit([GAP, TIGHT], gap => firstFit(range(26, 15), s => {
    const a = arabicBlock(ar, s, W, gap), e = englishBlock(h.english, Math.max(12, Math.min(16, s - 5)), W)
    return a && e && a.height + 21 + e.height <= room && { kind: 'both', a, e }
  })) || arabicOnly(range(24, 15), room) || none
}

function openLink(h) {
  const base = URLScheme.forRunningScript()
  return base + (base.includes('?') ? '&' : '?') + 'id=' + h.id
}

function makeWidget(now, family) {
  const h = hadithFor(now), small = family === 'small', medium = family === 'medium'
  const [w, tall] = widgetSize(family)
  const px = small ? 11 : 16, py = small ? 11 : 14
  const W = w - 2 * px, H = tall - 2 * py
  const p = plan(h, family, W, H)
  const out = new ListWidget()
  out.backgroundGradient = background()
  out.setPadding(py, px, py, px)
  out.url = openLink(h)                    // the same hadith, even if opened after midnight
  out.refreshAfterDate = nextMidnight(now)

  if (!small && !medium) line(out, W, [['Hadith of the Day', GOLD], ['حديث اليوم', GOLD, new Font('GeezaPro-Bold', 12)]])
  out.addSpacer()
  if (p.kind === 'none') {
    const mid = out.addStack()
    mid.layoutVertically(); mid.spacing = 6
    const block = firstFit(range(small ? 17 : 21, 11), s => { const b = arabicBlock(h.bookAr, s, W); return b && b.height <= H - FOOT - 38 && b })
    if (block) drawArabic(mid, block, W, true)
    const row = mid.addStack()
    row.size = new Size(W, 0); row.addSpacer()
    put(row, MORE, Font.semiboldSystemFont(13), INK); row.addSpacer()
  } else if (medium && p.kind === 'both') {
    const row = out.addStack()
    row.centerAlignContent(); row.spacing = 10
    drawEnglish(row, p.e, p.col)
    rule(row, 1, Math.max(p.a.height, p.e.height) * 0.9)
    drawArabic(row, p.a, p.col)
  } else {
    drawArabic(out, p.a, W, small)
    if (p.e) {
      out.addSpacer(10); rule(out, W, 1); out.addSpacer(10)
      drawEnglish(out, p.e, W)
    }
  }
  out.addSpacer()

  if (small) {
    const row = out.addStack()
    row.size = new Size(W, 0); row.addSpacer()
    put(row, reference(h), Font.semiboldSystemFont(W < 120 ? 10 : 11), GOLD); row.addSpacer()
  } else if (medium) {
    line(out, W, [[reference(h), GOLD], [p.kind === 'arabic' ? MORE : 'Hadith of the Day', p.kind === 'arabic' ? INK : GOLD]])
  } else {
    drawEnglish(out, englishBlock(narrated(h), 11, W), W)
    out.addSpacer(2)
    line(out, W, p.kind === 'arabic' ? [[reference(h), GOLD], [MORE, INK]] : [[reference(h), GOLD]])
    out.addSpacer(2)
    drawEnglish(out, englishBlock(h.bookEn, 11, W), W)
  }
  return out
}

// ---------- The full hadith, shown in the app ----------

const esc = s => s.replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]))
function page(h) {
  const row = (k, v) => `<dt>${k}</dt><dd>${v}</dd>`
  return `<!DOCTYPE html><html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><title>Hadith of the Day</title><style>
:root{color-scheme:light dark;--bg:#FBF6E8;--ink:#12392E;--soft:#2F5548;--gold:#7F5E17;--line:#D9C58B;--btn:#12392E;--on:#FBF6E8}
@media(prefers-color-scheme:dark){:root{--bg:#0D2A21;--ink:#F6EFDC;--soft:#D5DBCB;--gold:#DDBF72;--line:#5B5330;--btn:#DDBF72;--on:#0D2A21}}
*{box-sizing:border-box}body{margin:0 auto;max-width:40rem;padding:28px 22px calc(32px + env(safe-area-inset-bottom));background:var(--bg);color:var(--ink);font:18px/1.6 Georgia,serif;overflow-wrap:anywhere}
h1{font:600 15px -apple-system,sans-serif;color:var(--gold);margin:0 0 20px}
.ar{direction:rtl;text-align:right;font-family:"Geeza Pro",Naskh,serif}
.main{font-size:27px;line-height:2;margin:0}.en{margin:22px 0;padding-top:22px;border-top:1px solid var(--line);color:var(--soft)}
dl{display:grid;grid-template-columns:auto 1fr;gap:6px 16px;font:15px/1.45 -apple-system,sans-serif;border-top:1px solid var(--line);padding-top:18px;margin:0}
dt{color:var(--gold)}dd{margin:0}
a{display:block;text-align:center;background:var(--btn);color:var(--on);text-decoration:none;font:600 17px -apple-system,sans-serif;padding:14px;border-radius:12px;margin:24px 0}
h2{font:600 15px -apple-system,sans-serif;color:var(--gold);margin:28px 0 8px}.full{font-size:21px;line-height:2;margin:0}
</style></head><body><h1>Hadith of the Day</h1>
<p class="ar main" lang="ar">${esc(shownArabic(h))}</p><p class="en">${esc(nice(h.english))}</p>
<dl>${row('Narrator', esc(nice(h.narrator)))}${row('Translator', esc(h.translator))}${row('Book', esc(h.bookEn) + `<br><span class="ar" lang="ar">${esc(h.bookAr)}</span>`)}${row('Reference', reference(h) + ' (sunnah.com numbering)')}${row('Entry', `${h.id} of ${HADITHS.length}`)}</dl>
<a href="${h.link}">Open on sunnah.com</a>
<h2>Complete Arabic text with its chain of narrators</h2><p class="ar full" lang="ar">${esc(h.arabicFull)}</p>
</body></html>`
}

// iOS does have exact text widths, but only inside a web view. Compare them once with the table above and keep the ratio.
async function calibrate() {
  try {
    const text = HADITHS.slice(0, 40).map(shownArabic).join(' ').split(' ').slice(0, 400)
    const web = new WebView()
    await web.loadHTML('<body><span id="s" style="font:100px \'Geeza Pro\';white-space:nowrap;line-height:normal">ب</span></body>')
    const r = await web.evaluateJavaScript(`(()=>{const s=document.getElementById('s'),words=${JSON.stringify(text)};let w=0;
      for(const x of words){s.textContent=x;w+=s.getBoundingClientRect().width}return JSON.stringify([w/100,s.getBoundingClientRect().height/100])})()`)
    const [real, height] = JSON.parse(r)
    const [f, p] = calFile()
    f.writeString(p, JSON.stringify({ width: +(real / text.reduce((a, x) => a + arWidth(x), 0) * 1.05).toFixed(3), line: +height.toFixed(3) }))
  } catch (e) { console.warn('Font check skipped: ' + e) }
}

// ---------- Start ----------

const now = new Date()
if (config.runsInWidget) {
  Script.setWidget(makeWidget(now, config.widgetFamily || 'medium'))
} else {
  const id = Number((args.queryParameters || {}).id)
  const h = HADITHS[id - 1] || hadithFor(now)
  await calibrate()
  const web = new WebView()
  web.shouldAllowRequest = r => {
    if (!/^https?:/i.test(r.url)) return true
    Safari.open(r.url)
    return false
  }
  await web.loadHTML(page(h))
  await web.present(false)
}
Script.complete()
