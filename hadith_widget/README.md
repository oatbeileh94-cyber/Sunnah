# Hadith of the Day

An iPhone Home Screen widget that shows one hadith from Sahih al-Bukhari each day, in Arabic and English. It holds 366 hadiths and works offline.

![Light](preview/light.png)
![Dark](preview/dark.png)

The pictures come from a test page with stand-in fonts, not from an iPhone.

## Install

1. Install **Scriptable** (free) from the App Store.
2. Open **`Hadith of the Day.scriptable`** on the iPhone, tap Share, choose **Scriptable**, then add it.
   Or save **`Hadith of the Day.js`** in the Files app under iCloud Drive › Scriptable. Use one way, not both.
3. In Scriptable, tap **Hadith of the Day** once. It opens today's hadith and measures the Arabic font on your phone.
4. On the Home Screen, hold an empty spot, then Edit › Add Widget › Scriptable. Choose small, medium or large.
5. Hold the new widget, choose **Edit Widget**, and set Script to **Hadith of the Day**.

Tapping the widget opens the full hadith. If it only opens Scriptable, choose Edit Widget › When Interacting › **Run Script**.

The script is long, so its editor in Scriptable may open slowly. You never need to open it.

## Source and numbering

- **Text:** the sunnah.com text of Sahih al-Bukhari, copied from the open npm package `hadith` 1.3.0.
- **Cross-checks:** `AhmedBaset/hadith-json` (commit `70b83d6`) and `fawazahmed0/hadith-api` (commit `df57907`). A hadith is included only if its number, Arabic letters and diacritics, and English words agree in all three.
- **Limit of that check:** all three seem to come largely from sunnah.com. Agreement shows faithful copying. It is not a review by a scholar.
- **Numbering:** the sunnah.com reference number, "Sahih al-Bukhari N", everywhere. The link is `https://sunnah.com/bukhari:N`.
- **Translator:** M. Muhsin Khan.

## What the widget shows

- The Arabic on the widget starts after the chain of narrators. The tap view also has the complete Arabic with its chain.
- No text is ever shown in part. If a hadith does not fit at a readable size, the widget shows only what fits whole and adds "Tap to read more".
- The day of the year picks the entry. Entry 60 is on 29 February in a leap year and on 1 March in other years. Entry 366 appears only in leap years.
- The English is as published, including the translator's notes in brackets. Only spacing, stray markup tags and the position of a note about the narrator were changed. On screen, a back-tick is drawn as ‘.

## Limits of iOS and Scriptable

- iOS decides when a widget redraws. The new hadith can appear some minutes after midnight, not before.
- A widget cannot measure its text. Step 3 measures the Arabic font once; before that, the widget uses careful estimates.

## Files

| File | Purpose |
| --- | --- |
| `Hadith of the Day.scriptable`, `Hadith of the Day.js` | The widget, for either way of installing |
| `hadiths.json` | The 366 entries |
| `tools/selection.json`, `tools/ranges.json` | Which hadiths, and where the shown Arabic starts and ends |
| `tools/extract.py`, `tools/build.py`, `tools/widget.src.js` | Copy the texts and build the widget |
| `tools/check_data.py`, `tools/test/` | The checks |

In `hadiths.json`, `show` marks the part of `arabicFull` that the widget displays.
