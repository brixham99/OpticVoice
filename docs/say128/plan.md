# OpticVoice remodel — two engines, productisation, UK spelling (RC-3)

Design only. No engine, tape or manual work in this phase. British English.

This is the **OpticVoice** plan, matching the OpticOS document in [OpticOS v1.2](https://github.com/brixham99/OpticOS/releases/tag/v1.2) (`docs/say128/plan.md` in [brixham99/OpticOS](https://github.com/brixham99/OpticOS)). Nathan, 2 December 2026: SAY leaves the OpticOS extension ROM and becomes tape-only, with a higher-quality AY voice; all SAY material lives in this repository; OpticVoice is productised in the same spirit as OpticOS, and gains utilities, starting with a UK-spelling program for children.

Ask before opening any new repository or publishing a release. This repo, [brixham99/OpticVoice](https://github.com/brixham99/OpticVoice), is the one.

## 1. What this repo owns

After the split, OpticVoice maintains **two SAY versions** and everything needed to build and ship them:

- Engine source, letter-to-sound rules, allophone data and the formant synthesiser.
- Build tools, Fuse tests and listening evaluations.
- Tapes: 48K `opticvoice` (OpticOS and the standard-ROM build), 128K `say128`, and later utility tapes.
- Docs, the user manual, and README screen grabs.

OpticOS keeps only a minimal ROM stub (`SAY` parsing, `Speech not loaded`, `SAY LOAD`) and a documented interface. It will **link** to OpticVoice releases rather than attach these tapes. The stub-to-engine contract (headers, entry points, settings, 48K vs 128K detection) is in the OpticOS plan §5; both sides honour it, and the header is versioned.

The OpticOS extension must stop including this tree's `src/ext128.asm` in the ROM image. Engine code ships on tape only.

## 2. Two engines

### 128K (flagship)

Tape-only, as in the OpticOS plan. The ROM stub calls `SAY LOAD`, which pages **bank 4** at `$C000` and loads the engine (converter, players, directories, `aytab`, settings at `$FFF0`), then banks **6, 1 and 3** for AY allophones. No `CLEAR`, nothing resident in BASIC's memory. Default voice is the AY. There is **no 128K beeper** on the default tape; `SAY VOICE BUZZER` is not offered on 128K.

**Quality recommendation (Q1):** keep the present 13.5 kHz, three-channel volume DAC (128 samples per period, 259 T-states). Rebuild `aytab` and re-synthesise the allophones from the existing clean-room formant synthesiser; turn the AY **noise** generator on for fricatives; use bank 3's 5,142 spare bytes and the ~9K left in bank 4 after the engine for better transitions. Do not double the sample rate or period length — the banks will not hold it.

Tape and RAM cost (from the OpticOS measurements): today's `say128.tap` is 57,822 bytes and took about 267 seconds (4 minutes 27 seconds) to load in Fuse 128 at real tape speed. Q1, with the engine in bank 4 and no full beeper bank, is about **62–70K** and **4 minutes 45 seconds to 5 minutes 30 seconds**. Bank 7 stays free for OpticOS `SCREEN FLIP`.

### 48K (beeper)

A plain 48K has **no paged banks and no AY**, so this engine cannot use Q1. It stays a single CODE block above RAMTOP, 1-bit beeper output (port 254, bit 4), same period structure as today (37 bytes / 296 bits per period).

Measured on OpticOS v1.0.4: `CLEAR 45055`, 18,231 bytes of code and data (45056–63286), 1,032 bytes of buffers, **13,541** bytes `FREE` at `Say?`. The standard-ROM build is the same code at 46080 after `CLEAR 46079`. That RAM budget is tight: a heavier beeper set comes straight out of `FREE` and must leave room for utilities (the spelling program will want several kilobytes of word lists). A modest re-synthesis of the 1-bit allophones is allowed; a second, much larger 48K voice is not. Fricatives and quiet consonants will remain weaker than on the AY — that is a machine limit, not a lazy port.

**Detection.** The 48K image carries the `"SP"` signature and version at the documented base. The 128K image carries `SPKD` (or the agreed engine header) in bank 4. A 48K tape must be rejected by 128K `SAY LOAD`, and a 128K tape must not be loaded as 48K CODE. On 48K, OpticOS has no slot-1 stub. **48K SAY is called with `USR`** (and a PROC wrapper if the demo wants one). There is no 48K keyword hook.

### Licence and sources

Unchanged: NRL / Elovitz 1976 rules are public domain; SP0256-AL2 numbers are for familiarity only; all sounds are newly synthesised. No GI, Sinclair or Amstrad dumps. Code MIT; documents and demo audio CC BY 4.0.

## 3. Productisation

Treat OpticVoice as a product in the same way as OpticOS, not only as a developer tape.

**User manual (PDF).** A5, British English, built like the OpticOS manual (Markdown source, HTML template, Optica logo on the title page and in the header, Nathan's cover artwork if he supplies a new one). Short: what it is, how to load the 48K and 128K tapes, `SAY` / `SAY LOAD` / `USR`, pitch and tune, the spelling program, and a one-page troubleshooting note (`Speech not loaded`, wrong machine, BREAK/SPACE to stop). Fuse screenshots, not mocked-up screens. Edition and date on the title page.

**Branding.** Throughout (title screens, manual cover, README footer, colophon):

- `Optica Technology Design · © 2026 - Made in England`

Not Anderson Family - Gaming Creations. 64-column OpticOS banners already use `(c)` rather than © because that font has no copyright glyph.

**Box and inlay.** No cassette inlay and no box sleeve, unless a later plan really needs one.

**README screen grabs.** Keep the README lean: one 48K grab (loaded, spoken line) and one 128K grab (`SAY LOAD` done, then a spoken `SAY`), plus a spelling-program title or play screen once that exists. Captured in Fuse, not cropped of their border. Retake them when the higher-quality AY lands.

## 4. Utilities — UK spelling for children

The first utility that *uses* OpticVoice, rather than demonstrating it.

A short OpticBASIC program (no line numbers) for children learning **British** spellings. It speaks a word with OpticVoice; the child types the spelling; the program marks it and keeps a score. Word lists are grouped by level.

**Sketch of features**

- Title screen with the branding lines in §3; a simple menu: level, start, quit.
- The program speaks the word once (AY on 128K if the engine is loaded, beeper on 48K). A key repeats the word; it does not print the spelling until the attempts are used up.
- The child types the word at a prompt and presses ENTER. Capitalisation is ignored; spaces are not part of the answer.
- British spellings only (`colour`, `favourite`, `recognise`, `centre`, `aluminium`, `programme`, `travelling`, and so on). American forms are not accepted; after a miss, the spoken correction is the British word.
- Two or three tries, then the correct spelling is shown and spoken letter by letter if that helps.
- A round of ten words, then a score (`8 out of 10`) and a short spoken remark. Optional best score in a session; no need for tape-saved scores in the first cut.
- Levels, for example: 1 — short everyday words; 2 — longer familiar words; 3 — British endings and doubled letters (`-our`, `-ise`, `-re`, `-lling`). A few dozen words per level (about 150–300 in total) is enough to start.
- If speech is not loaded, a clear message tells the user to load OpticVoice / `SAY LOAD` first, rather than hanging or printing every word.

**Size (first cut, rough):** the program itself about 2–4K; word lists about 2–4K; comfortably inside 48K `FREE` once OpticVoice is resident, and trivial on 128K. It ships as a **second program on the same tape** as the speech (`LOAD "spell"` after the engine is in). Unnumbered OpticBASIC. A Sinclair-BASIC (numbered) edition, to match `opticvoice48rom`, is a later option.

Later utilities can follow the same pattern (a spoken times-table, a dictation line); they are not in this cut.

## 5. Release packaging

OpticVoice GitHub releases carry:

- `opticvoice.tap` / `.tzx` (48K, OpticOS)
- `opticvoice48rom.tap` / `.tzx` if that build is still offered
- `say128.tap` / `.tzx` (128K engine + AY data)
- the spelling program tape, or the same files if it shares a tape
- the user-manual PDF, once it exists

Never attach a ROM (not OpticOS, not Sinclair, not an IF1 image).

OpticOS release notes and the README 128K section **link** to the matching OpticVoice release. The `say128` files already on OpticOS v1.1 stay as a historical snapshot; new tapes are published here.

## 6. Phases

1. Agree the interface with OpticOS (headers, entry points, detection). Freeze a version number.
2. Move the current 128K engine onto tape as-is (bank 4 = engine; existing AY banks) and prove it against the OpticOS stub. Keep 48K as it is.
3. Q1 (done on this branch): rebuilt `aytab`, re-synthesised the AY allophones, AY noise on fricatives, spare space in banks 3 and 4 used for tighter hops and longer transitions. Rate and period length unchanged (13.5 kHz, 128 samples, 259 T). `say128.tap` is 65,436 bytes (about 5 minutes 2 seconds at 217 bytes/s; about 7.4 seconds with Fuse `--traps --fastload` to the title). Next: `SOUND` / `NOISE` / `ENVELOPE` plus streams.
4. Manual, branding, README cleanup.
5. UK spelling program (48K and 128K), with Fuse tests and a manual chapter.
6. An OpticVoice release, **when Nathan asks**, and a link from the next OpticOS notes.

Fuse tests for the engines follow the OpticOS plan §7, plus: 48K load, speak, `FREE` still enough for the spelling program; spelling rounds at each level, repeat-word key, British-only marking; title-screen branding visible on both machines.

## 7. Agreed (2 December 2026)

- Branding: `Optica Technology Design · © 2026 - Made in England` throughout. No Anderson Family line. No cassette inlay or sleeve.
- Drop 128K beeper speech. **Q1** as planned (done on this branch; see §6).
- 48K SAY is **`USR`**. The spelling program is on the **same tape** as the speech.
- No new repositories; no release until Nathan asks.
- OpticOS will put `SOUND` / `NOISE` / `ENVELOPE` and streams in the same release as the stub; `PLAY` later. Wording: `Speech not loaded`.

Build step 1 put the then-current (v1.1) engine on the `say128` tape, with the OpticOS extension as a stub. A Q1 rebuild was tried (`71b7adb` and follow-ups): a denser-mid `aytab`, tighter hops, stronger pre-emphasis, and AY noise on fricatives. The first cut also left the table unordered and used an unstable 2nd-order quantiser, which produced a 6.75 kHz squeal. Those two bugs were fixed, but live Fuse captures of the Q1 voice were still harsher than v1.1 (raised energy from about 3 kHz up; the TV speaker cannot hide the 3–5 kHz band). Nathan's floor is the released v1.1 voice as heard live in Fuse — not worse. The tape-only build therefore keeps the v1.1 allophone data, `aytab`, hops and player behaviour (the same synthesis as tag v1.1). The engine still lives in bank 4; OpticOS is still the stub. `say128.tap` is 61,300 bytes (banks 6: 16,171; 1: 16,287; 3: 11,242). Live Fuse 44.1 kHz TV-speaker captures of this tape match the v1.1 ROM-engine reference. A later quality pass is optional and must beat that reference, not only the beeper.

The 48K beeper path is unchanged. Next on this branch: `SOUND` / `NOISE` / `ENVELOPE` plus streams, in the same release as the stub; `PLAY` later.

## 10. Status: 48K engine on the combined tape (2 December 2026)

`say128.tap` now carries both machines (README, "One tape for 48K and 128K"): the loader program, then `ovcode` (the v1.1 48K beeper engine, byte for byte; `USR 45056` after `CLEAR 45055`, PROC `say48`), then banks 4, 6, 1, 3. The loader picks the machine by catching error 14 from `SAY PITCH 37`, and a 128K steps over `ovcode` with `VERIFY`, so no ROM change was needed (the released v1.1 ROMs still load the tape, and OpticOS has no 48K SAY dependency to remove). Same-sentence live Fuse 48K recordings, v1.1 tape against this one, are in `audio/say48/` with Whisper and vosk scores. Build fix: `tape_ext()` now `CLEAR`s before it writes each image into the rig, because the BASIC stack used to sit inside the bank images (about 137 stray bytes in banks 4, 6 and 1 of the earlier `say128.tap`).

## 11. Status: productisation started (2 December 2026)

- **Manual:** `docs/manual/OpticVoice_User_Manual.pdf`, A5, 20 pages, built like the OpticOS manual (`manual.md` + `template.html` + headless Chrome, `build.py`). Nathan's cover is the front page (`docs/manual/cover.jpg`, 1500 px from the 1920 × 2773 original, fitted to the page height on black so nothing is cropped); web copy `docs/cover/opticvoice_cover_web.jpg` (800 px) heads the README. Black, red and orange style; title page with the Optica logo on black (`img/optica_logo_dark.png`). No inlay.
- **Spelling Bee:** PROCs `spell`, `talk`, `sb...` and DATA PROCs `sbw1`–`sbw3` in `say128.bas` (no separate tape block: one before the banks would break `SAY LOAD`, one after would make 48K users wait through the banks). SCREEN 1 on a 128K; the same layout centred on the 48K's 64-column screen. 3 × 8 words, checked with Whisper and Vosk (`spell/`).
- **Found:** two `TRY` blocks in a row in one PROC around 128K commands (`SAY VOICE AY`, then `SCREEN 1`) left PRINT colours white and gave `Bad argument` at a later READ, on Fuse 128 with the current ROMs. Not reproduced on the 48K rig with plain statements. The game uses one TRY. Worth a look on the OpticOS side.
