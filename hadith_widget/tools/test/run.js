// node run.js <folder with node_modules/@fontsource/{noto-naskh-arabic,gelasio}> <folder for pictures>
const { chromium } = require('playwright'), fs = require('fs'), path = require('path')
const [fonts, out] = process.argv.slice(2), root = path.join(__dirname, '../..')
const src = fs.readFileSync(path.join(root, 'Hadith of the Day.js'), 'utf8')
const H = JSON.parse(fs.readFileSync(path.join(root, 'hadiths.json'), 'utf8'))
let failed = 0
const check = (name, ok, more = '') => { if (!ok) failed++; console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${more ? '  ' + more : ''}`) }
const face = (n, f, x = '') => `@font-face{font-family:${n};${x}src:url(data:font/woff2;base64,${fs.readFileSync(path.join(fonts, 'node_modules/@fontsource', f)).toString('base64')})}`
const naskh = 'noto-naskh-arabic/files/noto-naskh-arabic-arabic-400-normal.woff2'
const css = face('Naskh', naskh) + face('Tight', naskh, 'ascent-override:105%;descent-override:45%;line-gap-override:0%;') + face('Gelasio', 'gelasio/files/gelasio-latin-400-normal.woff2') +
  'body{margin:20px;background:#8a9a94;display:flex;flex-wrap:wrap;gap:18px;align-items:flex-start}.widget{box-sizing:border-box;border-radius:24px;overflow:hidden}.text{flex:0 1 auto;min-width:0}'
const SCREENS = [[440, 956], [430, 932], [420, 912], [414, 896], [414, 736], [402, 874], [393, 852], [390, 844], [375, 812], [375, 667], [360, 780], [320, 568]]
const day = (y, n, h = 12) => new Date(y, 0, n, h).getTime()

;(async () => {
  const browser = await chromium.launch()
  const open = async (opt = {}) => { const p = await browser.newPage(opt); await p.setContent(`<style>${css}</style><i style="font-family:Naskh">ب</i><i style="font-family:Tight">ب</i><i style="font-family:Gelasio">a</i>`); await p.evaluate(() => document.fonts.ready); await p.evaluate(() => document.querySelectorAll('i').forEach(e => e.remove())); await p.addScriptTag({ path: path.join(__dirname, 'scriptable_mock.js') }); return p }
  const page = await open()

  // ---- days and midnight, in several time zones
  for (const [y, n, want] of [[2028, 1, 1], [2028, 60, 60], [2028, 365, 365], [2028, 366, 366], [2027, 60, 60], [2027, 365, 365]]) {
    const r = await page.evaluate(async ([src, date]) => { const { log } = await runScript(src, { date, family: 'small', screen: [393, 852] }); return { url: log.widget.url, next: +log.widget.refreshAfterDate } }, [src, day(y, n)])
    const d = new Date(day(y, n)).toDateString()
    check(`day ${n} (${d}) shows entry ${want}: Bukhari ${H[want - 1].number}`, r.url.endsWith('?id=' + want))
  }
  for (const tz of ['Asia/Riyadh', 'America/Los_Angeles', 'Pacific/Kiritimati', 'Pacific/Pago_Pago', 'Europe/London', 'America/Sao_Paulo', 'Africa/Cairo', 'Asia/Kathmandu']) {
    const p = await open({ timezoneId: tz })
    const bad = await p.evaluate(async src => {
      const { extra: x } = await runScript(src, { date: 0, family: 'small', screen: [393, 852] }, '\nreturn {hadithFor,nextMidnight}')
      const bad = []
      for (const y of [2027, 2028]) {
        const seen = new Set(), days = y === 2028 ? 366 : 365
        for (let n = 1; n <= days; n++) {
          const a = new Date(y, 0, n, 0, 0, 0), b = new Date(y, 0, n, 23, 59, 59)
          const i = x.hadithFor(a).id; seen.add(i)
          if (i !== n || x.hadithFor(b).id !== n) bad.push([y, n, i])
          const m = x.nextMidnight(b); if (m <= b || m.getDate() === b.getDate() || m - b > 36e5 + 1000) bad.push(['midnight', y, n])
        }
        if (seen.size !== days) bad.push(['repeat', y])
      }
      return bad
    }, src)
    check(`${tz}: 00:00:00 and 23:59:59 of every day of 2027 and 2028, no repeats`, !bad.length, bad.slice(0, 3).join(' | ')); await p.close()
  }

  // ---- everything fits: every entry, every size, every iPhone screen
  const jobs = [['before the font check, compact Naskh', 'Tight', false], ['after the font check, tall Naskh', 'Naskh', true]].flatMap(j => [0, 1, 2, 3].map(k => [...j, SCREENS.filter((_, i) => i % 4 === k)]))
  await Promise.all(jobs.map(async ([label, arFont, calibrated, screens]) => {
    const ctx = await chromium.launch(), page = await (async () => { const p = await ctx.newPage(); await p.setContent(`<style>${css}</style><i style="font-family:Naskh">ب</i><i style="font-family:Tight">ب</i><i style="font-family:Gelasio">a</i>`); await p.evaluate(() => document.fonts.ready); await p.addScriptTag({ path: path.join(__dirname, 'scriptable_mock.js') }); return p })()
    const r = await page.evaluate(async ([src, SCREENS, arFont, calibrated]) => {
      const files = {}, bad = [], kinds = {}, day = n => new Date(2028, 0, n, 12)
      if (calibrated) await runScript(src, { date: +day(1), screen: [393, 852], files, arFont })
      let drawn = 0
      for (const screen of SCREENS) {
        const { extra: x } = await runScript(src, { date: +day(1), family: 'small', screen, files, arFont }, '\nreturn {makeWidget,widgetSize,plan,HADITHS,shownArabic}')
        for (const f of ['small', 'medium', 'large']) for (let n = 1; n <= 366; n++) {
          const w = x.makeWidget(day(n), f), size = x.widgetSize(f), d = drawWidget(w, size); drawn++
          if (d.bad.length) bad.push([screen[0], f, n, d.bad[0]])
          const text = [...d.box.querySelectorAll('.text')].map(e => e.textContent).join(' ')
          const h = x.HADITHS[n - 1], hasAr = text.replace(/\s+/g, ' ').includes(x.shownArabic(h)), hasEn = text.includes(h.english.replace(/`/g, '‘')), more = text.includes('Tap to read more')
          const ok = f === 'small' ? hasAr !== more : (hasAr && hasEn) !== more
          if (!ok || !text.includes('Sahih al-Bukhari ' + h.number)) bad.push([screen[0], f, n, 'missing text without a note'])
          const k = `${f}: ${hasAr && (hasEn || f === 'small') ? 'full' : hasAr ? 'Arabic + note' : 'note only'}`
          if (screen[0] === 393) kinds[k] = (kinds[k] || 0) + 1
          d.box.remove()
        }
      }
      return { bad, kinds, drawn, cal: Object.values(files)[0] }
    }, [src, screens, arFont, calibrated])
    await ctx.close()
    check(`${label}, screens ${screens.map(s => s.join('x')).join(' ')}: ${r.drawn} widgets drawn, nothing cut or missing without "Tap to read more"`, !r.bad.length, r.bad.length + ' ' + r.bad.slice(0, 4).join(' | '))
    if (Object.keys(r.kinds).length) console.log('      on a 393 x 852 iPhone', JSON.stringify(r.kinds), r.cal || '')
  }))

  // ---- tap: opens the hadith that was shown, with its source link
  const tap = await page.evaluate(async ([src, a, b]) => {
    const w = (await runScript(src, { date: a, family: 'medium', screen: [393, 852] })).log.widget
    const id = new URL(w.url).searchParams.get('id')
    const { log } = await runScript(src, { date: b, screen: [393, 852], query: { id } })
    const allow = [log.web.shouldAllowRequest({ url: 'about:blank' }), log.web.shouldAllowRequest({ url: 'https://sunnah.com/bukhari:1' })]
    return { page: log.page, allow, opened: log.opened, done: log.done, warnings: log.warnings }
  }, [src, new Date(2028, 1, 29, 23, 59).getTime(), new Date(2028, 2, 1, 0, 5).getTime()])
  const h = H[59], esc = s => s.replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/`/g, '‘')
  check('tap after midnight still opens the hadith that was on the widget', tap.page.includes(`href="${h.link}"`) && tap.page.includes(esc(h.english)) && tap.page.includes(h.arabicFull) && tap.page.includes('Sahih al-Bukhari ' + h.number))
  check('the source link opens in Safari, the page itself loads', tap.allow[0] && !tap.allow[1] && tap.opened.length === 1 && tap.done, tap.warnings.join())

  // ---- pictures
  const len = x => x.show[1] - x.show[0] + x.english.length, longest = H.reduce((a, b) => len(b) > len(a) ? b : a)
  console.log(`      longest entry: day ${longest.id}, Bukhari ${longest.number}, ${longest.show[1] - longest.show[0]} Arabic + ${longest.english.length} English characters`)
  const pic = await open({ deviceScaleFactor: 2, viewport: { width: 1010, height: 390 } })
  for (const [name, days, dark] of [['days-light', [1, 60], 0], ['days-dark', [365, 366], 1], ['longest', [longest.id], 0], ['preview-light', [6], 0], ['preview-dark', [57], 1]]) {
    await pic.evaluate(async ([src, days, dark]) => {
      document.querySelectorAll('.widget').forEach(e => e.remove())
      for (const n of days) for (const family of ['small', 'medium', 'large']) {
        const { log, extra } = await runScript(src, { date: +new Date(2028, 0, n, 12), family, screen: [393, 852], dark, arFont: 'Tight' }, '\nreturn widgetSize(config.widgetFamily)')
        const { bad } = drawWidget(log.widget, extra); if (bad.length) throw Error(bad.join())
      }
    }, [src, days, dark])
    await pic.screenshot({ path: path.join(out, name + '.png'), fullPage: true })
  }
  const phone = await browser.newPage({ viewport: { width: 393, height: 852 }, deviceScaleFactor: 2 })
  await phone.setContent(tap.page.replace('<style>', '<style>' + css.split('body{')[0].replace('font-family:Naskh', 'font-family:"Geeza Pro"')))
  await phone.evaluate(() => document.fonts.ready); await phone.screenshot({ path: path.join(out, 'full-view.png') })
  await browser.close(); console.log(failed ? failed + ' FAILED' : 'ALL PASSED'); process.exit(failed ? 1 : 0)
})()
