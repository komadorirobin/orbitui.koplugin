# Verification and device acceptance

## January 2, 2027 — Beta 15 BookOrbit shortcut

On a physical reader, upgrade with the default BookOrbit shortcut already
in the dock. Check Home, the reader and the catalog. The galaxy should
have no filled tile. Check black in grayscale and purple with color
enabled, plus contrast in night mode. A custom icon should stay selected.
Check taps, native Back, and return to the original screen.

Open About OrbitUI in English and Swedish without the BookOrbit plugin.
Check the project link and its clipboard fallback, scroll the additional
terms and license offline, then inspect both SVGs. Check close and D-pad
focus on a small display. The host tests exercise callbacks and archive
contents. Physical e-ink rendering and browser handoff need a reader.

## January 1, 2027 — Beta 14 device checks

Use a backed-up profile on a Bigme B7 Pro. Start with Home and Bento,
try long presses on adjacent dock buttons and arrows, then reopen settings
and check Edit dock, wallpaper text, Material icons, launcher order and
the home folder lock. Confirm no second action fires on release.

- With the optional QuickPanel plugin enabled and standalone Bookshelf
  disabled, check module selection, resize, tap and removal in both the
  file manager and reader. Repeat after a restart.
- Compare BookOrbit lists and grids with the dock on and off, including
  rotation and pagination. Check that the header, index and last row
  stay clear of the footer and Back returns to the previous screen.
- Select BookOrbit for Reading today, This week and Reading streak.
  Compare online data against the service. Cross midnight and a Monday
  offline, check the saved date and reconnect. Switch accounts and sign
  out to check that figures never cross accounts.
- Open a large library, move or remove a book and return to Home. Check
  folder pictures, series boxes, ornaments, reading status, MAL markers,
  third-party patches, D-pad focus and e-ink repaint behavior.

Host tests use controlled catalog, widget, clock and account responses.
They do not measure hardware speed or validate a live BookOrbit account.

## January 1, 2027 — Bookshelf QuickPanel compatibility

Tested the [public QuickPanel 0.1.0 example](https://www.reddit.com/r/koreader/comments/1v32eox/)
for [issue #11](https://github.com/komadorirobin/orbitui.koplugin/issues/11).
The ZIP's SHA-256 was
`13ab5e78adfd6db0bfb6cbaf8d29feb29ffb2aafe9ae4bbd72649ff1f342974f`.
The reporter's exact build is unknown. OrbitUI does not ship the plugin.

Ran its unmodified `main.lua` in an isolated Lua and LuaJIT harness with
the OrbitUI resolver, Bookshelf cells, menu hooks, a test module and
stand-ins for the native widgets, module picker and storage. Tested both
hook orders, repeated initialization, file manager and reader tabs, add,
tap, resize, remove, empty state and late refresh after close. The layout
tests also cover reordering, rotation and independent hero settings.

On a device, keep standalone Bookshelf and SimpleUI disabled. Enable
OrbitUI and QuickPanel, restart KOReader, open the star tab and add a
module. Long-press to edit it. Check the same panel in the reader, return
to the file manager and restart. Confirm panel changes persist, the
shelf's own modules are unchanged and the other menu tabs still work.

## December 26 — Bookshelf 7.0.2 and SimpleUI

Local code candidate `2402515c119f1f7889d75cb0b493ed521c69de01`,
ZIP SHA-256 `13b29bb545d15c531ab02b1fc2c76f8c86d29e3717f5853238e3f45dcc17c653`.
The documentation commit changes the packaged documents and manifest.
The version remains 1.6.0-beta.12.

- Both full host runs passed with 735 Bookshelf suites per interpreter.
  After the last SimpleUI fix, reran the 149 OrbitUI test files on
  source and packaged modules with Lua and LuaJIT, plus the SimpleUI
  suites and affected Bookshelf tests. Verified external focus dismissal,
  stale callbacks, ring invalidation and the order of both menu closes.
- Ran all nine additional Bookshelf suites under LuaJIT on macOS with
  KOReader SQLite bindings, LuaFileSystem, system libarchive and the
  native C blitter. Also ran the OrbitUI SQLite supplements for local
  tags, series and finish forecasts. Used koreader-base `fe41d7698`
  and the statistics view from KOReader `3a5dc4124`.
- Checked 1,575 Lua files, 549 module paths and all 45 catalogs.
  Python ran 135 tests with four optional original-image comparisons
  skipped because their source caches were unavailable. No artwork changed.
- Verified the same 2,000 installed paths as the previous main, including
  the manifest. The local OTA test covered native extraction, hashes,
  incomplete packages, restart, rollback, truncated downloads and
  interrupted cleanup with user data retained.

No emulator, physical reader or live service was used for this merge.
On the Bigme B7 Pro, check dock re-entry, the next key after Quick
Settings, Home and Bento, and returning from a nested series on a later
page. Check Library and Manga independently after restart, including
spine colors, cover sizes, author ornaments, badges and existing poses.
Compare large-shelf opening time on the same library before claiming a
speedup. Check BookOrbit, MAL and optional patches on a test profile.

## December 21 — SimpleUI integration

Private code package from `e7f7f3d32ad2366a09b4ec514e568daadadf6828`,
SHA-256 `f965d374119aa62f7ca57dd6fea84198b00534fdc4ce50370d05410ef8484070`.
It retains the 1.6.0-beta.12 version for local tests. The final package
also contains the updated documentation and corresponding manifest.

- The Lua and LuaJIT host runs include 701 Bookshelf suites each. Nine
  native Bookshelf suites and ten OrbitUI integration suites passed with
  KOReader libraries and LuaJIT. All 45 translation catalogs passed.
  Python ran 135 tests with four optional original-image comparisons
  skipped. Three passed separately with the sculpture originals. The
  Ukiyo-e museum originals were unavailable. No artwork changed.
- Ran the new regression tests on both interpreters against source and
  packaged modules. Covered event registration and removal, a shared
  refresh event, painted focus targets, restoration by id, last-owner
  teardown, overlapping book actions and switching into a preview.
- Used KOReader 2026.07.2-362-g98d22cc on an isolated Android API 36
  emulator. A test patch added a status item, refreshed it on a
  broadcast and restored its saved position after removal. The normal
  event handler ran once. Moving to the second sort option invoked
  only that option. Simulated D-pad support and dispatched moves to the
  native file chooser. Turned pages in both directions, moved down to
  the dock and back to the same row, then activated Home from the dock.
- With only the dock reachable in the original dashboard test, added
  dashboard focus stops in `e7f7f3d32`. Verified ten dashboard actions
  plus two dock tabs in that fixture. A hold on Reading today opened
  the module menu in Swedish and English. Tested Undo on the English
  BookOrbit achievements preview and Keep by touch in Swedish without
  a BookOrbit account. No physical Bigme or hardware D-pad was available.
  Check key mapping, refresh artifacts and contrast on a real panel.
- Tested local upgrades from 1.5.0 and 1.6.0-beta.11, native archive
  and digest checks, restart, rollback and interrupted cleanup.

## December 18 — SimpleUI integration

Private package from `aa674a72ecb5169aa0bbc415f2f68d9269be4bad`, SHA-256
`1eb3423d27c5ff8ebdeb60f4cf2c7c071a7a085d13b53b6e3cd57cab0d73f434`.
This development build keeps the 1.6.0-beta.12 version. The archive has
the same 2,000 files as the released beta, including the manifest. The
root entry point, bootstrap and metadata match the release.

- The full host script passed with Lua and LuaJIT, including 701 Bookshelf
  suites per interpreter. The Python run reported 135 tests with four
  optional source comparisons skipped. Three passed separately with the
  sculpture photo cache. The Ukiyo-e museum originals were unavailable.
  The artwork is unchanged.
- The native KOReader LuaJIT run passed all nine Bookshelf suites that
  need native libraries and ten OrbitUI integration suites. All 45
  translation catalogs passed. The host regression cases cover delayed
  reader exits, disabled history, preview ownership, chart choices,
  height changes and failed rebuilds.
- On an isolated Android API 36 emulator running KOReader
  2026.07.2-362-g98d22cc, tested Swedish at `e68367dd3` and English at
  `aa674a72e`. Opened fixture folders from File Manager and returned
  from the reader. Verified the recent list after restart with an
  Android home alias, separate previews for two screen prefixes,
  and selective removal of one preview. Tested badge reuse and eviction on gray
  and color buffers. Rendered all three statistics layouts with empty
  and 3,340-book status counts at widths 610 and 1,180.
- Reproduced a missing page count on progress refresh before
  `aa674a72e`. On the corrected emulator build a 281-page fixture
  retained the same cover and page label from 22% to 66%. Marking it
  complete correctly replaced the page count with the finished state.
- Local upgrade tests from stable 1.5.0 and 1.6.0-beta.11 covered
  native verification, restart, rollback and interrupted cleanup.
  A physical Bigme was unavailable. Check e-ink contrast, page turns
  and real-library refresh behavior before device acceptance.

## December 15 — Reading Goals and Silverfish 2.0.2

Private package from `6401cd50757fae8ccb079f2da2042254f38c7b48`, SHA-256
`be36c9e42d4a687dac0748e14cb7eddd14f6b90910349b463760276b6561593c`.
It retains the 1.6.0-beta.11 version for local tests only.

- Both host interpreters passed the full test script at `e750e128c`.
  Bookshelf ran 701 suites per interpreter with zero failures. The nine
  skipped native suites passed separately with KOReader libraries and
  LuaJIT. Four optional source-image comparisons lacked original caches.
  The canonical download URL passed the catalog, adapter and watcher
  checks. All 45 translation catalogs passed after the final label edits.
- The official Silverfish 2.0.2 ZIP matched the release digest in
  [ADDONS.md](ADDONS.md) and all 157 files matched the tag. The native
  installer checked both new loader files, companion adapters, preserved
  notices and a separate save fixture, rejected overwrite and detected
  a changed installation. Native drawing and placement checks passed with
  both 2.0.1 and 2.0.2.
- KOReader Android 2026.07.2-362 on an isolated emulator loaded the real
  2.0.2 plugin and opened the companion. Two restarts retained the dock
  action and second goal instance. Synthetic cat states rendered at three
  ages on gray and color buffers. Adult sprites had visible pixels in the
  fan and focus rows at widths 1,228 and 740. A compact annual goal and
  rings for pages and reading days rendered independently. Checked the
  Swedish labels and three Reading Stats layouts at widths 1,180 and 610.
  An in-memory SQLite fixture verified the year-ago window, most-read
  title, invalidation and cached empty result.
- Local update and recovery simulations used 1.5.0 and 1.6.0-beta.10 as
  starting points. No public update was sent. Physical Bigme page turns,
  actual user saves and battery use were not measured.

## December 14 — SimpleUI and Silverfish

Private package from `9b9227152`, SHA-256
`60bb468a514b896b72af03a5dc2b1364e55ac8c4359c1e67802ad755c3a5f609`.
The version remains 1.6.0-beta.10. This build has no public release.

- Both Lua and LuaJIT passed the test script. Bookshelf reported 701
  suites and zero failures per interpreter. Four optional comparisons
  lacked the original image caches. All 45 translation catalogs passed.
- The nine Bookshelf suites skipped by the host runner passed separately
  under LuaJIT on macOS with KOReader modules, native SQLite, LuaFileSystem,
  libarchive and Blitbuffer. The tilted-cover check compared 2,160 cases
  with a worst composite difference of 2.012 out of 255.
- The new footer test reproduced the missing paint on the prior adapter.
  Checked the sealed code with the real Silverfish 2.0.1 renderer, both
  species, three cat stages, unchanged pet state and bounded pixels.
- An isolated Android 16 emulator ran KOReader with the unpacked ZIP,
  Silverfish 2.0.1 and Swedish labels. A temporary test companion rendered
  at 30, 56, 60 and 64 pixels in RGB32 and grayscale. All 24 cases painted
  inside their slots. Checked the adult in full fan and focus dashboards
  at widths 1,228 and 740. The actual row sizes were 52 and 31 pixels.
  Reading Stats rendered the four new cards with sample data in detailed,
  cards and list modes at widths 1,180 and 610.
- Offline update tests passed from 1.5.0 and 1.6.0-beta.9, including
  inventory checks, activation, restart, rollback and interrupted cleanup.
  The updater correctly declined another build of 1.6.0-beta.10.

Physical Bigme rendering, touch, rotation, sleep/wake, radio state and
live account data remain unverified. No user library or pet save was used.

## January 1 — BookOrbit lists above the dock (#12)

Used the list controller, page geometry and display metrics from
[BookOrbit `d4463fbc`](https://github.com/bookorbit/bookorbit/tree/d4463fbcbf0117da7fc669faf0642a3b81da0cde/koreader-plugin/bookorbit.koplugin)
with stubbed KOReader services. At 600 × 800, UI scale 1 and a 70 px
dock, 305 books sorted by title previously produced ten rows occupying
630 px in a 560 px body. The adjusted catalog requests nine books per
page (34 pages) and the rows use 558 px. Fullscreen keeps ten rows and
31 pages. Tested list and grid with the dock on and off in five screen
and scale configurations, including landscape.

On a reader, check the first and last rows, A–Z index, list/grid switch
and pager in All books. Turn the page, rotate and return to Home through
the dock. Physical display, touch and live server paging remain untested.

## Unreleased BookOrbit dock and return navigation

The private runtime ZIP from `edee83866` has SHA-256
`d713cb45ea68dfd228017805852a94c77ae1442aabfc8832d5dd4f461120a24d`.
The published beta.9 archive remains unchanged.

- In KOReader v2026.07.1 with BookOrbit 2.6.0 on an emulated Tolino Vision
  Color, beta.9 opened the catalog without a dock. Closing the catalog
  directly kept Home. Opening BookOrbit’s menu sheet first removed Home,
  so the sheet’s exit action exposed the file manager.
- With the candidate, tapping the shortcut selected BookOrbit, reserved
  dock space and kept the native catalog footer above it. Tapping the
  selected shortcut left the catalog open. Tested a nested on-device list,
  Back, direct close, the menu’s exit action, and navigation from Manga
  through the catalog to Home. Exit preserved the original Home or Manga
  instance and the shelf position. A hidden dock retained the full height
  and the return path. Also checked the default without a BookOrbit shortcut
  and the global dock switch with the shortcut installed.
- The test used the native offline catalog with login and networking
  bypassed. A physical reader and live BookOrbit account remain untested.
  Lua and LuaJIT checked the dock editor, both language searches and the
  window hooks. All 45 translation catalogs and the archive checks passed.
  The host suite passed with four source-art checks skipped. The three
  native SQLite supplements passed separately on macOS. Bookshelf reported
  701 suites with zero failures. All nine suites skipped on the host passed
  in the emulator (286 assertions).

## Unreleased series activity

The private runtime ZIP from `c3b9427eb` has SHA-256
`5cd374c11d43f93aa47a1aa8795e271fed2008a99a41e54f4b832cfdbe17ac6a`.
The 1.6.0-beta.8 release and distribution files are unchanged.

- An isolated Swedish KOReader profile on an emulated Tolino Vision Color
  showed no false arrivals on the first dashboard visit. After adding two
  local editions of volume 3 and restarting, the card showed one new cover
  and a count of one. Tapping the heading opened the list. The cover opened
  the box with all four files. The smart shelf showed one matching series
  for **Next volume available**. A third launch showed no repeat arrival.
  A simulated tap on **Series filter** in the long-press menu opened
  all six modes in Swedish. Switching to **Not started**, **Paused series** and **Next
  volume available** returned one, zero and one series respectively.
- Lua and LuaJIT exercised six series activity cases including 3,200
  volumes, moving a file, decimal volumes, alternative editions, an empty
  baseline, interrupted walks, preview, hidden results, invalidation before
  save, restoring the initial list, paging 63 arrivals and leaving a loading
  spine shelf. The library editor tests covered creating a shelf, keeping
  its custom name after a filter change and removing it.
- The full host script passed. The root tests ran again after the last
  changes. Bookshelf passed 701 host suites and nine additional native
  suites in the emulator. Three SQLite supplements and all 45 translation
  catalogs passed. Four source-image comparisons lacked their originals.
- The emulator used sample files. Check real library timing, page turns,
  sleep and wake, and e-ink repaint on physical hardware before release.

## Unreleased series check

The private ZIP from `03c56a801` has SHA-256
`97de179f930116f66a2d2dc07b986dea160e0c0d68e8eb304e9073be15bb0056`.
The published beta and its version remain unchanged.

- Lua and LuaJIT exercised internal gaps, repeated numbers, zero and
  fractional volumes, title variations, overlapping folders, interrupted
  scans, unavailable metadata, account changes and English and Swedish labels.
- An isolated Swedish KOReader profile on an emulated Tolino Vision Color
  used six sample EPUBs. Opened the library check, inspected the volumes
  around a gap and opened the duplicate in Book information. Changing the
  second volume 3 to 2 through KOReader's metadata setter cleared the gap
  and duplicate on recheck. The unrelated invalid index and spelling
  variant remained. The quick action opened the library picker and the
  selected check could be cancelled.
- A separate in-memory fixture on the emulator exercised 3,200 volumes
  across 160 series. The index reported the expected 160 gaps, 160 repeated
  numbers and 1,600 missing local links. This exercises the review logic
  only. Physical scan time, memory use on a large library and real
  BookOrbit matches still need a device check.
- The full host script passed. After the singular label changes the
  root tests ran again. Bookshelf passed 701 host suites and nine
  KOReader-only suites in the emulator. The three local SQLite supplements
  and all 45 translation catalogs passed. Four unrelated source-image
  comparisons were skipped because the original images were unavailable.

## December 12 — Bookshelf 6.9.0 and SimpleUI

The private runtime ZIP from `ad927fda4` has SHA-256
`3038436acc78703534a0e10c13cbdd4e522ba81d1e04faa819689424ed45a1c1`.
Version 1.6.0-beta.7 is unchanged. The subsequent native fixture change
in `68d127186` only adds test coverage for OrbitUI's binding tint.

- Lua and LuaJIT passed the full test script. Bookshelf ran 701 suites
  with zero failures on each interpreter. Nine KOReader-only suites ran
  separately on an emulated Tolino Vision Color. Six covered databases
  and three covered scaling, tilted covers and row duplication. The
  tilted renderer matched the reference geometry and alpha in 2,160
  cases. The largest composite difference was 2.012 out of 255.
- The packaged plugin in an isolated KOReader profile reopened Home on
  direct rotation and after rotation handled by FileManager alone.
  Checked the BookOrbit invitation, catalog, dock, History, Home, Back
  to the same shelf, page arrows and resizing with fixture data.
  The test checks the visible window after paint because KOReader's
  background task trap sets its invisible flag during paint.
- The three native SQLite supplements passed on macOS, as did all 45
  translation catalogs. Four optional source-image comparisons were
  skipped because their original image caches were unavailable.
- Local upgrades from 1.5.0 and 1.6.0-beta.6 passed extraction, inventory
  validation, activation, restart, recovery and rollback. The beta.7
  installer declined the same version as expected.

Physical Bigme rendering, panel sweeps, the auxiliary battery, live
MangaDex downloads and account sync were not retested. The earlier
HiBreak timings below predate these two imports.

## December 12 — First Manga tap on Home

The HiBreak used its existing 2,621-volume Manga folder and on-disk
caches. The control was `79c2118ff` from the previous test below.
The final local build was `6cdb5b56f`, version 1.6.0-beta.7, ZIP
SHA-256 `79c2b1911ecc6dfc37472a9214adc3b14fc6586f7f8104df716313d88db672e8`.
ADB verified the manifest and all 1,999 files in each temporary slot.

Each run started a fresh KOReader process. The test hook armed after
four seconds and the script tapped Manga immediately after its readiness
signal and a foreground check. There was no ten-second idle wait.
The times in milliseconds start at the dock action. Paint includes a
visible cover. Ready measures the next UI tick with a tappable book.
Application startup, Android input dispatch and physical panel refresh
are outside these measurements. Runs are listed in order within each
build. We repeated control runs between candidate builds and after the
first final run. This was a small, unblinded test on one reader.

| Run | Prior paint | Prior ready | New paint | New ready |
| ---: | ---: | ---: | ---: | ---: |
| 1 | 1,939 | 1,965 | 580 | 625 |
| 2 | 1,242 | 1,387 | 406 | 424 |
| 3 | 1,240 | 1,387 | 341 | 350 |
| 4 | 1,723 | 1,761 | 432 | 441 |
| 5 | 785 | 919 | 343 | 352 |
| 6 | 1,261 | 1,411 | 357 | 366 |

Median time to input fell from 1,399 to 395 ms (71.8%). Five of six
candidate runs took less than 500 ms. The slowest recorded no warmed
records or covers. The other five had prepared at least 2,621 records.
Every run reused the saved row breaks. Fresh installations without
snapshots, real battery pressure and simultaneous library scans remain
untested on the physical reader.

### Diagnostic checks

The control spent 714 ms ordering a folder in one trace. Sampling caught
directory enumeration during lookups for custom metadata before walk
validation completed. Another trace hit a 130 ms garbage collection
between paint and input. A line probe on the intermediate build
`7194cd875` measured 82 ms resolving custom metadata for the current
book. This led to using KOReader's direct lookup for a single cold book.
Instrumented traces and intermediate builds are excluded from the table.

A separate probe waited for Home to be topmost and then armed after
180 ms. The candidate took 493 ms to accept input. The early pass had
already prepared 652 records by the time the tap was processed.
Suppressing just the first idle callback in a separate four-second
trial gave 645 ms. A tap scheduled before Home was ready opened the
dock menu and produced no sample. It was excluded. No settings were
selected in that menu.

On the Library → Manga → Library → Manga route the two Manga switches
took 195 and 171 ms to accept input. Screenshots confirmed 1–8, 9–15
and 1–8 of 235, with the same covers, hero, shelf decorations and
box widths on return. The shelf reused the stored breaks four times.
The early and regular jobs shared 16 cover hits. The second pass skipped
the completed 2,621- and 43-record walks. A simulated one-volume edit
resolved one record and kept all 2,619 rows outside its two-volume
section. The test did not edit the actual book.

The complete test script passed, including syntax checks on 1,477 Lua
files, 142 root scripts, 684 Bookshelf suites and 13 SimpleUI scripts.
The six additional native database suites passed separately in the
Tolino Vision Color emulator (213 checks). Native SQLite supplements
for the EPUB tag index, series and finish forecast passed under LuaJIT.
The 142 root scripts, 684 standalone Bookshelf suites and 13 SimpleUI
scripts also passed under LuaJIT.
Of 135 Python tests, 131 passed and four optional comparisons lacked
the original image caches.

After testing, the original active and fallback selector matched the
saved bytes. All four temporary versions, the QA hook and its working
directory were removed. KOReader restarted on the original Swedish
Home screen with the same book and 37% progress. No OTA was published.

## December 12 — Follow-up on opening Manga

The local build at `79c2118ff` retained version 1.6.0-beta.7. Its ZIP
SHA-256 was `15d7ac26d80e3464ce7bcd4a03bd4b61eedd94062ede06250d2e7bf27ac220c7`.
The comparison used `981e74b4a` with the earlier shelf optimizations.
Each build ran from a separate temporary slot on the same HiBreak.
ADB verified the manifest and all 1,999 files before activation.

Each direct trial started a new KOReader process. After the test hook
became ready, the script waited ten seconds on Home and tapped Manga.
The times below run from the dock action to the first paint with a
cover and the following UI tick with tappable content. They exclude
Home preparation, Android input dispatch and physical panel refresh.
Both builds kept the real library and on-disk caches. The control ran
first. Each trial let the Bookshelf startup guard clear before exiting.
Earlier exploratory runs that exited too soon could trigger cache
recovery on the next launch and were excluded.

| From Home after idle | First paint with cover | Ready for input |
| --- | ---: | ---: |
| Previous 1 | 1,258 ms | 1,274 ms |
| Previous 2 | 1,087 ms | 1,103 ms |
| Candidate 1 | 840 ms | 860 ms |
| Candidate 2 | 676 ms | 691 ms |

Mean time to input fell from 1,188.5 to 775.5 ms in this small sample.
All four trials prepared 2,664 light records and reused the saved row
breaks. Both candidate runs also recorded 15 scaled cover hits. An
intermediate build misclassified first-use work as sustained low
throughput and stopped at 512 records in both direct trials.

Opening shortly after startup without the ten-second idle period gave
a worse result. In one trial per build, the candidate took 1,238 ms to
paint and 1,394 ms to accept input. The control took 753 and 895 ms.
This pair ran in reverse order, with the candidate first. Both reused
row breaks. Neither reported any prepared light records. The test hook
arms about four seconds into startup, so these numbers measure the shelf
action before idle preparation, excluding the application launch. Repeat
this case in alternating order and profile the first hero and folder
fetch before drawing conclusions about startup performance.

For the separate Library → Manga → Library → Manga route the previous
build took 309 and 181 ms to make Manga interactive. The candidate took
321 and 180 ms. No clear speedup was observed for those transitions.
Forward and back showed 1–8, 9–15 and 1–8 of 235 with the same widths,
artwork and ornament positions. The candidate hit the saved row breaks
four times without rebuilding them. The 2,621-record folder lookup on
the way back took 126 ms compared with 350 ms in the control. That
measurement covers only the folder lookup. A simulated
edit to a copy of one volume resolved one record and kept 2,619 rows
outside its two-volume section. The real metadata was left in place.

In a separate restart test, Manga resumed at 9–15 of 235 with the same
seven boxes and ornaments. Back returned to 1–8. After testing, the
original active version and fallback were verified byte for byte against
the saved selector. The test hook, four temporary versions and staging
directory were removed. KOReader restarted on the original Swedish Home
screen. No release or OTA change was made.

The full test script passed. It ran 142 root Lua scripts, 684 Bookshelf
suites and 13 SimpleUI scripts, and verified syntax for 1,477 Lua files.
Four of 135 Python tests lacked the original image caches. Six additional
Bookshelf suites and two SQLite supplements required native KOReader
dependencies and were skipped. The targeted folder restart, library
performance, walk snapshot, series box, cover label and Home prewarm
suites also passed under LuaJIT. Low memory, low battery, simulated
reading progress changes and concurrent folder invalidation were tested
with fixtures. No real volume was marked read for these tests.

## December 12 — Physical Manga shelf checks

The HiBreak used its existing KOReader installation, reading data and
2,621-volume Manga folder. The previous local audit build was
`982a4965f`. The candidate was `c3467d0b3`, tested as a local build
of 1.6.0-beta.7 with SHA-256
`1e958e81fc7cc81504498322df053de6bb4b4ae5f6e7e38e79723f30bb141f9c`.
ADB verified the candidate's 1,999 manifest entries and manifest file.
No public OTA was made.

### Direct opening

Each trial started a new KOReader process, waited for Home to settle
and tapped Manga in the dock without opening Library first. The reader
kept its existing disk caches. OrbitUI timed the first shelf paint, first
cover and the following tick with tappable content. The panel's physical
refresh and time spent waiting on Home are outside these measurements.

| Direct run in execution order | First paint and cover | Ready for input |
| --- | ---: | ---: |
| Candidate A | 1,083 ms | 1,100 ms |
| Previous A | 2,225 ms | 2,389 ms |
| Previous B | 1,690 ms | 1,820 ms |
| Candidate B | 1,412 ms | 1,541 ms |

The two-run first-paint average fell from 1,957.5 ms to 1,247.5 ms
(36%). Both candidate runs hit the row cache. Only A logged completed
idle preparation, so preparation is opportunistic. A separate candidate
run via Library recorded 415 ms for opening Manga and 170 ms for a
revisit. Those measurements have a different starting state. One folder
fetch on the return to page one still took 345 ms even though balancing
hit its cache. Directory and metadata validation can still affect latency.

The four direct trials all completed. An earlier diagnostic run on an
intermediate build missed its last scripted shelf switch while staging
another build. That sequence was excluded from the direct timing trials.

### Behaviour

- On the first two pages, screenshots showed 1–8 and 9–15 of 235.
  Back returned to 1–8 with the same widths and ornament placements.
  The visible planner visited 16 entries instead of 84 on this reader.
- An empty row cache produced a write. Following a restart the first
  request reused the saved breaks. The final forward, back and reopen
  sequence recorded four hits and zero row builds. Only the balancing
  pass is reused. Each page still measures current books, consults the
  ornament dealer and renders live data.
- After Home was idle, the cooperative job prepared 2,621 Manga records
  in about one second of elapsed time including yields, followed by 43
  other comics records. Low battery, unavailable readings, memory pressure
  and generation cancellation were exercised with test doubles.
- A temporary test hook simulated an edited volume number on a copy
  of one record in the actual 2,621-volume result. One record was
  resolved, its two-volume section rebuilt and 2,619 rows retained.
  In this probe the initial implementation spent 84–85 ms resorting the
  blocks. Binary insertion took 14 ms in the final run. The real metadata
  store was left untouched. Automated tests exercised actual repository
  invalidation and checked incremental ordering against a full rebuild.

The full test script passed on the candidate. It checked syntax for
1,477 Lua files, 142 root Lua test scripts, 684 Bookshelf suites and 13
SimpleUI scripts. Of 135 Python tests, four optional image comparisons
were skipped. Six additional Bookshelf suites require KOReader's native
LuaJIT environment. Two native SQLite supplements also reported skips.
The runtime ZIP and checksums were verified separately.

These are short checks on one reader. A new library without snapshots,
heavy extraction, full pagination, other display sizes and real low-battery
operation can behave differently.

## December 12 — Manga and reading statistics audit

The local build at `cd90263d5` includes the shelf and statistics changes
in `5a7699a09` and two subsequent file browser fixes. We compared the
shelf changes with `e8f9477f8` (same runtime as `c42777e1f`) and repeated
navigation after the browser fixes. Tests used KOReader v2026.07.1
under Tolino Vision Color emulation. No physical reader was connected to
ADB. The results describe these fixtures and omit e-ink refresh latency.

### Measurements

| Measurement (median) | Previous | Revised |
| --- | ---: | ---: |
| First data request for 2,556 numbered EPUB paths after restart | 13,146 ms | 3,624 ms |
| EPUB cache reads in that request | 2,556 | 16 |
| Immediate repeat of that data request | 9.1 ms | 10.9 ms |
| Same shelf with an in-series filter | 318 ms | 331 ms |
| Parse 50 EPUBs with no metadata cache | 3,306 ms | 483 ms |

For the large stress case, create 213 folders named `Manga NNN` with
12 numbered paths apiece. Seed the existing per-book store with a series
name and volume number matched to each file's size and modification time.
Leave the corresponding book-info rows absent so every record needs the OPF
fallback. Allow one scan to populate the new snapshot. Restart KOReader
for each sample, alternating four revised and three previous runs. Time
`getFolderSections` for the first 18 light records sorted by title, repeat,
then request only series members. Verify the total and the first series.
The timings include the filesystem walk and ordering. They exclude cover
decoding, painting and the deferred write. This deliberately repetitive
workload stresses path handling. The host was also running regression tests.
Neither the warm nor the filtered case showed a reliable speedup. The
short-lived harness exited before the start guard settled. This cleared the
startup walk and light-metadata caches equally in all seven launches. The
per-file EPUB store and scan snapshot survived.

To test restarts with all startup caches retained, prime once and call
`bookshelf_start_guard.settle()` in the test harness before quitting.
Confirm no cache-clearing warning on any timed launch. Two runs per build,
in previous/revised/revised/previous order, gave 12.15 and 11.78 s before,
2.56 and 2.85 s after (medians 11.96 and 2.70 s). Cache reads were again
2,556 and 16. The numbered file paths simulate missing series data and
do not represent an already indexed library or a shelf of CBZ files.

The independent parser check used 50 generated EPUB archives with 180
additional entries each. The container and OPF came first. Use each path once,
stub out the disk cache and check every returned series name and volume
number. Repeat the run three times per implementation. The native reader
used zero external processes where the compatibility path started 100.

### Navigation

The UI fixture used 288 generated EPUBs in 72 series, four volumes each,
with series boxes on a two-row spine shelf. Open Manga from the plugin
action, wait for the painted rows, page from cursor 1 to 21, page back to 1,
close and reopen. Check both the painted content and the input milestone.
The books had no cover art, so this measures time to an interactive shelf
(`ready_ms`), excluding any real cover decoding or physical screen refresh.

The initial six launches all passed, but background extraction continued
between runs. The first opening ranged from 3.73 to 11.81 s across builds.
Once extraction jobs from the earlier launches exited, the navigation
passed in four short launches with startup caches cleared. First-open
medians were 4.28 s before and 4.14 s after, with repeat medians of
1.68 and 1.70 s.

With startup caches retained, prime the UI once, then run in
revised/previous/previous/revised order. The first opening took 4.34 s
before and 4.03 s after. Reopening took 1.58 and 1.96 s respectively
(medians of two runs per build). Treat these small samples as navigation
checks. The large improvement in the data-only stress case cannot be
extrapolated to the time taken to display the shelf on a reader.

### Unnecessary parent folder scans

Both versions in the initial comparison logged a changed book-info database
during background refresh. The worker correctly discarded the stale results.
Tracing the extraction call in the isolated guest revealed that SimpleUI
was requesting a cover for the parent navigation row. Even the growing
test logs in the parent directory entered the book-info database.

Commit `4dfd767a6` fixes a separate two-byte folder name collision with
`..`. Commit `cd90263d5` skips cover work for the parent navigation row in
list and mosaic modes. The first run with this change still refreshed one
stale entry from the prior test. The next two launches (five returns each)
showed no parent extraction. Adding a real `01` folder confirmed that the
list still requested the EPUB inside it. Automated tests cover list and
mosaic and both physical and virtual parent rows.

For the final timing comparison, restore stock CoverBrowser, move the log
files outside the library, keep the real `01` folder, and run in
revised/previous/previous/revised order with startup caches retained.
The revised package used `cd90263d5` (SHA-256
`5736352f9d48c8f669693157d8b3de42a29eb2df588155e4625fc00b0f0bf197`).
Each launch opened Manga, paged forward and back, and closed and reopened
the shelf five times.

| Time to input (median) | Previous | Revised |
| --- | ---: | ---: |
| First opening after launch, two per build | 4.28 s | 3.84 s |
| First return after paging, two per build | 1.55 s | 1.87 s |
| All returns including the first, ten per build | 1.02 s | 1.03 s |

The first return was slower in both revised runs. Only the two previous
runs logged a concurrent book-info database change. That aborts the refresh
before its normal cache invalidation. On hardware, time the first return
alongside the completion of the metadata refresh and check which series
actually changed before narrowing any invalidation. Keep the correctness
check on database changes. The sample size and host load limit timing
conclusions, especially for the small difference over all ten returns.

### Other checks

On the host, `luajit scripts/benchmark-ui.lua 7` exercised exact and
typo-tolerant search on 200, 2,000 and 5,000 synthetic books. The 5,000-book
typo-tolerant median stayed around 7 ms of CPU time. This excludes real
storage and rendering. `luajit scripts/benchmark-dashboard-demand.lua`
reported identical requests for the seven dashboard layouts. In a separate
213-folder fixture, filters compiled once for the query, down from 213 times.

### Coverage and limits

Both Lua and LuaJIT runs of `scripts/test.sh` passed. Each ran 142 OrbitUI
Lua test files, 684 standalone Bookshelf suites and the SimpleUI tests.
The six KOReader-dependent Bookshelf suites passed separately in the guest
(213 checks). Native SQLite supplements for the EPUB tag index, tag series
and finish forecast passed on the host. The menu-glyph and tab-font checks
passed with the guest's font and font module. Of 135 Python tests, 131
passed and four optional source-image comparisons lacked original art.
The package check verified 1,999 payload files and the OTA checksum.

The review combined syntax and static analysis of all 1,477 tracked Lua
files, 36 Python files, seven shell scripts, 51 JSON files and 10 YAML
files with profiling and manual review of active data paths. Generated
code, fixtures and tests count towards the Lua total. Static analysis still
reports warnings.
For example, the standalone SimpleUI branch updater references an undeclared
`ConfirmBox`. OrbitUI substitutes its own updater before loading that module.
The native Bookshelf publication-date worker remains disabled in OrbitUI.
Its queue fixes were exercised separately with a simulated worker.

Regression checks cover one filter compilation across folders, filtering
without an explicit scope, metadata eviction in multiple scopes, malformed
and expired EPUB entries, a 4,200-book scan, invalidation with a pending
write, and opening a book before that write. Reading checks cover an
overnight sleep, a failed database read, New Year and a weekday daylight
saving transition with `TZ=Asia/Jerusalem`.

For the [physical test](#beta-navigation-round-on-a-real-reader), alternate
builds on the same HiBreak library after priming the caches. Compare Home →
Library → Manga, the first tappable cover and the return to each shelf.
Include one newly added series and a replaced volume. A file replaced
with the exact same size and timestamp cannot be identified from the
EPUB cache's file stamp alone.

## December 11 — BookOrbit dock invitation

Tested runtime `c42777e1f` with BookOrbit 2.6.0 and KOReader v2026.07.1
on an emulated Tolino Vision Color. Started without BookOrbit, installed it
in the test profile, restarted and accepted the invitation. After another
restart the dock retained the shortcut and the invitation stayed closed.
The dock rendered the color and grayscale SVGs. Opening and closing the
native catalog from Home and Bookshelf preserved the originating view.
This run used fixture account data. Physical reader testing remains open.

The Lua and LuaJIT regression checks also cover declining, manually adding
the shortcut later, a full dock, an equivalent custom shortcut, interrupted
setup and disabling either the dock or the integration.

## December 11 — SimpleUI 3.2.0

Tested the runtime at `1fb33b003` in an isolated KOReader v2026.07.1
profile on an emulated Tolino Vision Color. The private test ZIP had SHA-256
`fcb9ea814ce60ea92ff6fb1ccf46becc1e1876d06c41cf6c2262d9f80fb422d1`.

- Rendered a registered Cover Stack row with three sources, including a
  local book and a missing collection. A second instance kept its own
  defaults. Painted numeric and filled batteries across normal, low and
  charging states. Verified the saved Calibre search falls back to native
  File Search when Calibre is unavailable.
- Enabled the tabs title bar, turned a page in the native file chooser,
  and checked that a single-page folder hides the counter. Exercised the
  BookOrbit catalog with the dock on and off, a search modal, navigation
  to Home, History and Bookshelf, Back, navpager and resize.
- Both Lua and LuaJIT passed `sh scripts/test.sh`. All 45 translation
  catalogs validated. The host Bookshelf run reported 684 suites with
  zero failures and six skips. Those six database suites passed in the
  emulator (213 assertions). The native SQLite tag index, series and
  finish-forecast supplemental tests passed on macOS.
- The API-1 ZIP contains 2,000 files including the manifest. Local upgrade
  simulations from stable 1.5.0 and 1.6.0-beta.6 passed activation, restart,
  damaged-download recovery and rollback. The published beta.7 installer
  correctly saw the same version and declined an update.

The BookOrbit checks used fixture data. Physical Bigme touch, e-ink
refresh, battery readings and an end-to-end run on the minimum KOReader
release remain unverified in this merge.

## December 10 — BookOrbit import for unopened volumes

In an isolated KOReader profile on an emulated Tolino Vision Color, the import
used a saved BookOrbit link and a fixture server response to mark an unopened
EPUB as finished. KOReader’s book list reported the new status, and the saved
finish date survived a reader restart. A linked unread CBZ stayed new. A second
import made zero updates. Both book files retained their original bytes.
This test used synthetic account data. Hardware and a live account were
outside this run.

## December 9 — SimpleUI integration

Tested the private runtime built from `7fded7025`, SHA-256
`0d0fd95cdc8874a07832039bdb0bd795d6aef1b5739bc438efa8d5df1cb21bc7`.
The build retained the beta.6 version label. No release or update channel
changed.

- Lua and LuaJIT passed `scripts/test.sh`. Reran the host and SimpleUI
  tests under both after the final preset and appearance fixes. Python ran
  135 tests with four optional original-art comparisons skipped. All 45
  translation checks passed. The module map verified 510 paths.
- Bookshelf ran 684 suites with zero failures and six native database suites
  skipped on the host. All six passed under KOReader LuaJIT on an emulated
  Tolino Vision Color (213 checks). The additional SQLite tag index, series
  and finish forecast tests passed with KOReader's SQLite bindings on macOS.
- In an isolated KOReader profile, before and after restart, opened both
  deck settings, built decks with placeholder covers and advanced one
  without moving the other. Applying a saved Home preset kept the custom
  screen deck and its BookOrbit source. Checked recursive history hiding,
  the script filter setting, warmth availability and the Statistics hook
  and database guard. The OrbitShelf picker and offline BookOrbit fixture
  also passed, including sign-out fallback.
- The private archive contains 2,000 files including the manifest. The local
  beta.5 upgrade simulation covered activation, restart, rollback, damaged
  downloads, missing modules and recovery after interrupted cleanup.

The physical Bigme was unavailable over ADB. Check real covers and gestures,
wake with an overlay open, frontlight and Wi-Fi/SSH state on hardware, and
a live two-device Statistics sync before release. The emulator used fixture
data and exercised the sync guard without contacting a cloud account.

## December 6 — upstream integration

The physical Bigme HiBreak ran the package from `fb54707bd`, SHA-256
`139dd6fd5133ba10dbfa8226df8ddfa65faed83a54c227a8ece334a5053b26b0`.
A Home quick action showed the file manager and parked Home. The dispatcher
returned to that same Home instance. The shelf opened a series from the
device library and returned to the original level. A KOReader text viewer
opened over the shelf and closed back to it. Both configured library
profiles opened. Starting in a disposable text book, the reader dock opened
the requested Bookshelf profile and returned to Home on a separate pass.

A second device run at `6a3560480` (package SHA-256
`97a25b0cea6ef8371d248fb9bcc12d66105ca569ebb38b43c45d54913af8e662`)
checked gallery markers in the settings, cache and asset directories and
in all three image caches used by this reader's older storage layout.
The runner queried Wi-Fi status over wireless ADB without toggling the radio.
Local test records exercised
series grouping at a paged source root, loose volumes inside a source,
individual spine poses and completed, partial and unknown box counts.
KOReader on this Android device did not advertise an e-ink update mode.
The full-refresh branch was exercised with a simulated panel. Its physical
waveform and the MangaDex and Calibre services were not tested.

The complete Lua and LuaJIT runs passed. Each ran 684 Bookshelf suites
and skipped six native database suites. Those six then passed all 213
checks under the Tolino emulator's KOReader runtime. All 44 translation
catalogs passed validation. The runtime ZIP passed the API-1 installer
checks. The device was returned to its original beta.2 slot after testing.

## December 6 — BookOrbit file download on the Bigme

The physical HiBreak ran the development package with SHA-256
`71d1879cdd2813205895afbef89af74d77b8c265fa0ba5bc8543d4aeb252e1fd`.
With the reader signed in to its existing BookOrbit account, the Swedish file
menu offered **Hämta** for a PDF missing from the device. Tapping the row
opened BookOrbit's download sheet with the correct file selected. After
confirmation, BookOrbit downloaded and linked the file. Its 13,558,307 bytes
and KOReader partial MD5 matched the server's metadata. The row displayed
**Finns på enheten** both immediately and after a cold restart. The two
dashboard cards, **Sync activity** and **A year ago**, also rendered at two
sizes on the reader. The download used an unused destination. A separate
emulator test checked how the menu identifies a local file that differs from
the server version.

## December 6 — BookOrbit annual reading goal (issue #9)

The BookOrbit KOReader catalog API returned a current-year goal from an
existing account. Only the year, target and completed count were copied into
an isolated Tolino Vision Color emulator profile. With networking disabled,
the packaged dashboard showed the same counts after selecting BookOrbit, on
a statistics-only redraw and after restarting KOReader. Tapping the card
opened the reading log with the same counts and the source label “BookOrbit”.
With a simulated previous-year goal or a signed-out plugin, the card and log
showed the local counts and the log identified “KOReader”.

## January 1 — BookOrbit statistics on Home (#13)

The Lua and LuaJIT tests use an isolated store, clock, account and
subprocess responses. They exercise a missing dashboard, zero minutes,
a calendar day change, Monday, daylight saving time, restart, sign-out,
a newer native dashboard, failed reads, connection changes, suspend and
the backup filter. Visible cards share a request. Covered or retired
widgets cannot start a refresh or commit its result. Classic, staircase
and straight-row layouts keep the date separate from the value at four
screen sizes.

On a device, leave Home open through midnight with Wi-Fi off, confirm
the previous date on the three BookOrbit cards, reconnect and check
that they update without opening the catalog. Check the local page count
and Reading log, then sign out. A physical reader and live BookOrbit
server remain untested.

## December 5 — dashboard statistics and registered shelf sources (issues #7 and #8)

The Tolino Vision Color emulator loaded the OrbitUI package with BookOrbit
2.5.0 and OrbitShelf 2.2.16. An isolated profile used a fixture in BookOrbit’s
dashboard cache. With networking turned off, KOReader displayed the saved
streak and reading time, kept the device’s page count, and fell back to the local
streak on sign-out. The saved source choices and values survived a restart.

OrbitShelf’s own picker opened from **Add shelf**. Cancelling preserved the
shelf count. Two named shelves selected Series and Queue independently. Changing
the first to Authors from its settings preserved both names and the second
shelf’s list, including after restarting KOReader.

## December 5 — Hardcover language selection (issue #6)

The Tolino Vision Color emulator loaded the packaged `1d767afdc` in two fresh
KOReader profiles, one English and one Swedish. Both rendered the Hardcover
settings menu, opened the API key and refresh interval dialogs, and switched
between the card and row layouts. The same cached goal showed “1 of 2 books”
in English and “1 av 2 böcker” in Swedish. The dashboard used the localized
annual goal title, and a custom title kept its original spelling in both
profiles. Host regression tests also cover page counts, pace, and completion.
Physical Kindle Paperwhite verification remains open.

## December 5 — issue #5 on Android

On an Android 16 arm64 emulator running the reporter's KOReader nightly
(`v2026.07.2-362-g98d22cc`), the public OrbitUI beta.2 raised the reported
`aspect` error at line 75 when the shelf planner sized a face-out Kanzenban
book. A plain text book without cover dimensions was sufficient to reproduce it.

With `ceeb2798e`, that book fit a 128-pixel slot. In a shelf of 50 coverless
books, the Home quick action opened Bookshelf, turning the page advanced from
book 1 to 13, and selecting a book on the new page showed its preview. The full
host suite passed, including a regression for both narrow and wide slots.
The Bigme HiBreak Dual and the Android unresponsive notices during updates
remain unverified. [Reporter’s log](https://github.com/komadorirobin/orbitui.koplugin/issues/5#issuecomment-7432002962)

## December 4 upstream merge

The full host suite passed under Lua and LuaJIT. Each run covered 672
Bookshelf suites, with six requiring native KOReader libraries. All six
then passed on the Tolino Vision Color emulator (213 database checks).
The translation check passed for all 44 catalogs.

The Tolino emulator ran the packaged changes through `f8d4ad472` on
KOReader 2026.07.1. All three library actions left Home below the library
and returned to the same Home instance. Insights, Streaks and Finished Books
opened. On Android 16 with the official arm64 KOReader 2026.07.1 APK, two
runs of six Home-to-Bookshelf opens completed with wallpaper and reading
goals active. Issue #5 did not reproduce. Physical reader behavior and
authenticated MangaDex sync remain unverified.

## 1.6.0-beta.2 library navigation and cover fan

On the Swedish Tolino Vision Color emulator, the **Go to Library** and
**Toggle Homescreen / Library** dispatcher actions left the live FileManager
above the parked Home screen. A custom quick action bound to **Go to Library**
did the same through the dock's in-place action handler. Returning Home raised
the original instance. A regression test also checks that a custom screen
returns to its position beneath a popup and after a dispatch error.

The cover fan rendered *Underjordisk* on one line and *Så mycket längtan på
så liten yta* on two, with the italic author, reading progress and **Read on**
button above the Silverfish footer. Physical Bigme verification is pending.

## 1.6.0-beta.1 integration

The merged Home passed the mixed-wallpaper label test in the English Tolino
Vision Color emulator, including the manual choices, softening and night mode.
Four Bookshelf suites ran against SQLite in native KOReader. The reading-time
suite checked KOReader's rescaled page counts and the query plan, and exercised
both its Reading stats and Reading goals cards. Physical reader verification
of this preview is pending.

## Local text contrast on mixed wallpaper, 2026-12-02

The English Tolino Vision Color emulator ran `982498ca8` with a wallpaper split
vertically into black and white halves. With **Automatic**, the Quick Actions
row painted **History** in white on the left and **Collections** in black on
the right. Both manual choices applied to both labels. At 85% lightening,
Automatic chose black on both sides. After switching KOReader to night mode
with softening off, both labels used the logical ink for white on the darkened
screen. The host tests also cover saturated red and blue, middle gray,
partially offscreen labels, and cache invalidation when the raster changes.

## Home wallpaper text, 2026-12-02

The English Tolino Vision Color emulator reproduced issue #3 on the published
1.5.0 build. On a black wallpaper, the Reading goals rings module had exactly
23,008 bright pixels with each of the three text settings.

With runtime `33d61996b`, switching from Dark text to Light text increased that
count to 24,814. The Cover Deck caption, a fixed quote with attribution, and the
Quick Actions labels also changed. For all four modules, Automatic matched
Light text on black wallpaper and Dark text on white wallpaper. Each choice
took effect in the running Home session. The comparison used the same book,
quote and actions and counted the mounted widgets' pixels on a black buffer.

## Stable 1.5.0 gallery, 2026-11-30

An English KOReader session on a Bigme Android reader loaded the 1.5.0
runtime using an isolated library. The Home fan and Book in focus showed
*Record of a Night Too Brief*. The same session displayed the Fiction and
Manga shelves, the book overview and actions, library search, the reader
panel, the card picker, dock settings and the shelf Start menu. Its library
and reading activity were independent of the owner's live configuration.

An English Tolino Vision Color emulator opened the Reading log from the
dashboard and its calendar from the log. Selecting a day showed the expected
books from the local sample statistics database.

## Temporary Bookshelf dock, 2026-11-30

On the Swedish Tolino Vision Color emulator, touch opened the first Start menu
entry in Library and revealed the configured dock. An outside tap dismissed it
on the same shelf page. Choosing Manga opened its shelf with the dock hidden.
Choosing Home restored its ordinary dock. Restarting KOReader retained the
shelf preference. The menu model had no saved copy of the one-use shortcut.

## Optional Bookshelf dock, 2026-11-30

The local runtime from `a5490f5df` was tested on the Bigme and on the
Tolino Vision Color emulator. On the Bigme, switching off **Show dock in
Bookshelf** grew the book details panel from 491 to 658 pixels while keeping
two cover rows. USB touch input opened the configured Start menu, paged from
items 1–9 to 10–18 and back, and returned to Home with its dock visible.
The original beta 9 and the default preference were restored after the run.

On the emulator the details panel grew from 791 to 1,025 pixels. The native
pagination controls moved down 234 pixels. Manga reopened with the dock hidden
after restarting KOReader, and enabling the switch restored the dock. The host
suite passed, with three native SQLite suites skipped in the Bookshelf runner.
Local logs and device screenshots are in `test-results/bookshelf-dock-20261130/`.

## FingerTips menu choice on 2026-11-29

The Swedish Tolino Vision Color emulator ran the local archive from
`b8f5802cb` (SHA-256
`1ea3d41ef99f93286c66d2d780022f94b145300d2d701143e04c9e25581bd80f`).
The switch was on at first launch. After turning it off from Home, dragging
across a passage in an EPUB showed the lifted text. Release opened KOReader's
full menu with both its own Translate action and KOAssistant's Translate.
Enabling the switch in the open book restored six shortcuts and More.
Turning it off with the bar open dismissed it. The choice survived a full
restart with either the bundled component or standalone FingerTips 0.2.0.
Local logs are in `test-results/fingertips-020-20261129/`.

## Local reading tools checked on 2026-11-29

The Swedish Tolino Vision Color emulator ran the archive built at
`2b4b87960` (SHA-256
`3f81aff035235ad503c0295e1ad442f70d6f51b05d4965edc2d8958e35077a7b`).
Choosing BookOrbit achievements for the week slot left the saved layout
intact until Keep. Undo restored the original. The fan recap showed the
chapter of a local EPUB and Continue reading reopened its saved position.
With volumes 1–4 finished, the box opened volume 5 when present. Removing
5 from the box exposed the missing-volume message and the separate
volume-6 detail action.

The two-pass recorder produced all eight rows with separate content, cover
and input-wait measurements on an emulator fixture library. The repeated
Home visit painted content at 397 ms and reached the input wait at 1,744 ms.
This single emulator run verifies the recorder. Physical library timings
remain pending. The standard test command passed, including 622 Bookshelf
suites run with 0 failures and 3 native SQLite suites skipped. All 44
translation catalogs passed. Local evidence is in
`test-results/reading-tools-20261129/`.

## Beta navigation round on a real reader

Use the same library, Home page, Manga shelf, series box, cover settings and
orientation on both builds. Note the device, KOReader version, OrbitUI commit
or package checksum and library size alongside the result. Open the Manga
shelf at its root once to pick a box, then restart KOReader on Home. Leave its
normal caches intact. “First” means the first measured visit after restart.

1. Copy `scripts/2-orbitui-beta-route.lua` to KOReader's `patches/` directory
   and start KOReader with user patches enabled. Move any previous
   `cache/orbitui-beta-route.csv` to your results folder first.
2. Tap **Library → Manga → a local series box → Home**. Wait four seconds
   in each destination for late covers. If Manga remembers the open box,
   return to the Manga root and then Home before starting the second round.
3. Repeat the same four taps in the same process. After eight rows the
   recorder detaches. Copy the CSV out of KOReader's cache and remove the
   QA patch. The test only observes taps and rendered widgets.
4. Compare each leg first-to-first and repeat-to-repeat. All times start
   when KOReader receives the tap. The CSV records the first destination
   paint, identifiable book content, recognizable cover art, and the next
   native input wait after a tappable item has painted. A blank is an
   unobserved milestone. These are software timings. Optical e-ink settling
   requires a camera. The CSV contains no book titles, paths or account data.

## 2026-11-28 — Silverfish 2.0.1

The official 2.0.1 ZIP (SHA-256 `1f1baa1ca8c9131373e80d0142e3aef873b301cf7356b88b4ae43cc188812920`)
matched all 155 files in tag `056e8321`. The native catalog installer verified
and installed the archive in an empty test directory and preserved a fixture
pet save. The SimpleUI and Bookshelf adapter tests and the combined reading
card ran against 2.0.0 and 2.0.1. The native buffer checks drew both species
in color and grayscale at three card sizes.

In the Swedish Tolino Vision Color emulator (KOReader 2026.07.1), each public
Silverfish version supplied a live companion and tapping it opened Silverfish.
Before the startup fix, OrbitUI removed the 2.0.1 dock action on the second
launch. With the fix, both versions retained the saved tab in the settings
and in the live dock configuration after restarting KOReader. A tab already
lost on a previous build must be added again. Physical reader testing was
unavailable. Evidence is in `test-results/silverfish-201-20261128/`.

## 2026-11-28 — Home gestures and library cover badges

The Swedish Tolino Vision Color emulator loaded the runtime at `756e0500d`
(package SHA-256 beginning `ee0ae60a`). A live Home status cell gave a
registered plugin's tap priority. When the plugin declined, quick controls
opened. Registering a rotation gesture after opening Home took effect
immediately. A declined rotation reached its handler once, and removing the
zone stopped subsequent calls. An open dialog blocked the underlying zones.
The same declined gesture had run twice before the correction.

The native cover painter drew 43%, the reading icon, the completed and
abandoned states, and 13% after switching back. The quick-control fixture
also checks that children can consume a declined gesture. Logs and the test
patch are in `test-results/upstream-20261128/`. Physical HiBreak verification
was unavailable for this merge.

## 2026-11-28 — Home after finishing a volume

The Swedish Tolino Vision Color emulator ran private package `4fc80e33`
from `3bc2293f0` across two KOReader launches, using isolated EPUBs for
volumes 4, 5 and 7. Turning past the last page of volume 4 twice and
returning to Home left the ongoing fan empty. The local annual goal rose
from zero to one. The Next in series card rendered the cover of volume 5
and “Läs del 5”. Previewing it left its reading status and history untouched.
After a full KOReader restart both Home pages still showed the expected
results. Tapping the cover opened volume 5 and the annual goal stayed at one.

The full test suite passed. Regression cases cover promoting the next
ongoing book, an empty fan, the classic last-opened card, duplicate editions
and fractional volume numbers. Emulator logs and the private package are in
`test-results/series-home-20261128/`. The HiBreak was unavailable for this build.

## 2026-11-28 — Automatic completion at the end of a book

The Swedish Tolino Vision Color emulator ran package `d309c554` from
`485cc5133` with three local test EPUBs and a previously disabled auto-mark
setting. Opening a book left it in progress. Turning forward from its final
page marked it complete before displaying the end dialog. Both the rendered
button table and the action definitions omitted the manual status toggle.
Book status and File browser remained available.

Dismissing and reopening the dialog retained completion and its date. The
next-volume action opened volume 5, then volume 7 with the gap notice. The
previous volume stayed complete on disk. The last volume also completed when
the selected end action was “Do nothing”. Unit coverage includes an explicit
opt-out via KOReader's checkbox after the initial default has been applied.
The HiBreak restarted on OrbitUI Home with the same package. Its installed
KOReader end-dialog implementation matched the emulator's byte for byte.
All book completion tests used the isolated emulator library.

## 2026-11-28 — Opening folder shelves after a restart

On the HiBreak, three alternating pairs compared the previous package
`87de8a54` with build `75a1bf0e4` (package `b5c002b4`). Each run restarted
KOReader on Home, opened Library (623 files) and Manga (2,556 files), then
opened each again. The new build visited both shelves once before timing to
populate its on-disk caches. Times are medians from the tap until the shelf
has painted a cover and accepts input, with diagnostic tracing off.

| Shelf | Previous first visit | New first visit | Previous repeat | New repeat |
| --- | ---: | ---: | ---: | ---: |
| Library | 1,561 ms | 1,324 ms | 113 ms | 117 ms |
| Manga | 2,056 ms | 846 ms | 157 ms | 143 ms |

The first Manga visit took 1,943–2,158 ms before the change and 810–877 ms
afterward. The Library ranges overlapped at 1,309–1,587 ms and 1,318–1,781 ms.
In a separate diagnostic run, probing for an absent custom metadata file in
2,148 existing book directories took 1,143 ms. Checking those directories'
timestamps and identities took 19 ms.

An isolated 80-book fixture on the same device reused its saved order after
a second KOReader launch. Adding a native custom metadata file changed the
first book's displayed title and series immediately. Reversing the sort,
changing another series, renaming a book and removing a row from the shelf
each produced the same rows and alphabet jump labels as a fresh sort.

## 2026-11-28 — Search return, next local volume and shelf opening times

On a physical HiBreak, packaged build `027043f3c` returned 51 Manga results
for “Aria”. After entering the seven-volume *Aria: The Masterpiece* series,
putting the reader to sleep and waking it, Back restored the same query and
51 results. A read-only preview called the installed native end-of-book dialog
for volume 4 and displayed the local volume 5 cover, title and Swedish action
“Läs del 5”. The preview suppressed reading-status updates on personal books.

In a separate Swedish Tolino Vision Color emulator, three local EPUBs covered
the complete reading path. Both an ordinary book close and the reader menu's
return to Bookshelf restored the visible series with volume 4 selected, then
Back reopened the original results. The native end dialog opened volume 5,
offered volume 7 with an explicit warning about missing volume 6, and showed
only the standard KOReader actions at the end of volume 7.

The HiBreak shelf benchmark tapped Library (623 indexed files), Manga (2,556),
then each destination again in the same KOReader process. Timings end when a
real cover is painted and the visible shelf is ready for input. The table gives
medians across six fresh starts of the prior build (archive `4f0bf9e0`) and
four of the tested build (archive `87de8a54`), including two alternating
rounds. Only complete four-tap runs with tracing off are included.

| Shelf | Prior first visit | Tested first visit | Prior repeat | Tested repeat |
| --- | ---: | ---: | ---: | ---: |
| Library | 1.28 s | 1.34 s | 0.11 s | 0.12 s |
| Manga | 2.16 s | 2.23 s | 0.17 s | 0.16 s |

The first Manga visit ranged from 2.14 to 2.37 seconds on the prior build
and from 1.93 to 2.59 seconds on the tested build. A separate trace placed
1.64 seconds in building the ordered Manga folder sections. Skipping redundant
author metadata work did not yield a consistent end-to-end improvement.

## 2026-11-28 — Background Hardcover activity

The Swedish Tolino Vision Color emulator ran packaged build `f3afb8c39` with
an isolated library and a simulated Hardcover service. The settings action
updated 225 linked books in three batches. A tap during each in-flight request
reached the underlying screen. Outside Bookshelf, the activity screen advanced
through 100/225 and 200/225. Stopping a second refresh during a request kept
the previously saved ratings in SQLite. Rechecking 25 EPUBs by edition ID
produced a completion notice. Opening the last report from the activity screen
showed all 25 links were already correct. Live-account and physical-reader
verification is pending.

## 2026-11-28 — Series box captions

The Swedish Tolino Vision Color emulator rendered all four title placements in
the packaged build of `d43944ca0`, using cover, plain and spine-out boxes. A
fixture paired the folder `Aria_ The Masterpiece` with the series metadata
`Aria: The Masterpiece`. The default showed a single caption on the shelf edge
with the colon visible. The plain box also rendered after switching placements.
The fixture checked the original folder name and path after each draw.
Physical-reader verification is pending.

## 2026-11-27 — Notice after an OrbitUI update

On the Swedish Tolino Vision Color emulator, the published beta.7 ZIP showed
the SimpleUI restart recommendation on the first boot of a pending update
with a saved SimpleUI version of 3.1.0. Under the same conditions the local
build of `da57d19fe` showed “OrbitUI 1.5.0-beta.7 är nu aktivt.” once. Both
recorded SimpleUI 3.1.1 and confirmed the running OrbitUI version. A second
boot with the fixed build showed neither notice. The control and fixed runs
used separate profiles with beta.6 as the previous installation. The packaged
build was tested in the emulator only.

## 2026-11-27 — Bulk Hardcover edition linking

The Tolino Vision Color emulator ran KOReader with a fresh profile, synthetic
EPUBs with distinct embedded edition IDs and immediate simulated Hardcover
responses. Each run used the Swedish full-library rescan menu, real EPUB
parsing, link storage, SQLite enrichment cache and ordinary plugin pacing.
The fixture checked each local link, description, page count, rating and
publication year before rescanning the same files.

| Build and library | First pass | Edition and metadata requests | Repeat scan | Repeat requests |
| --- | ---: | ---: | ---: | ---: |
| Published beta.6, 25 EPUBs | 66.05 s | 50 | 1.11 s | 0 |
| Local build `786d1aee4`, 25 EPUBs | 6.74 s | 1 | 1.15 s | 0 |
| Initial batch implementation `733ddb484`, 1,000 EPUBs | 1,076.98 s | 40 | 37.29 s | 0 |

The later build also resumes batching after a temporary lookup failure.
Host tests cover partial results, duplicate editions, ISBN fallback, Stop
and request limits. The physical reader and live Hardcover service were
outside the measurements. Local fixtures and logs are under
`test-results/hardcover-batch-20261127/`.

## 2026-11-27 — Hardcover edition rescan

On the Tolino Vision Color emulator, the Swedish settings dialog in the
local build of `ff4cbebd0` offered all four test EPUBs. With simulated
Hardcover responses, it corrected one link, created another, retained
the correct link and skipped the book without an edition ID. Only two
editions needed lookups. A separate 1,000-book scheduler test recorded
2,500 seconds of plugin pacing for new links and zero for correct links.
These checks used test data. Physical-reader and live server times were
outside this run.

## 2026-11-27 — Bookshelf 6.6.1 and SimpleUI 3.1.1

The Swedish Tolino Vision Color emulator ran KOReader v2026.07.1 with the
sealed build of `56258fbbe` (SHA-256
`b94617de8c96e903783b8a3cfaffc236b012c3c360f831f90092694301bdb93e`).
KOReader's native menu search found a Bookshelf list preview whose byte
limit fell inside an `ä`. The finished-books screen displayed the author's
name before the date. Its book-actions button opened the action sheet.

A two-book scan used a test-only three-second render deadline and a delay
when opening the first EPUB. The actual render subprocess expired after
3.3 seconds. The scan counted the next EPUB and skipped the first file on
a repeat scan. The shipped deadline is 300 seconds. The physical HiBreak
was disconnected. These checks establish scan behavior, not a Bigme speedup.

The three native SQLite suites passed on the emulator (129 checks). The host
also ran the tag index, tag-series and forecast suites against SQLite under
LuaJIT. All 44 translation catalogues compiled. Local evidence is under
`test-results/upstream-20261127/`.

## 2026-11-25 — Dashboard preview in the upgrade invitation

The Tolino Vision Color emulator ran source `bcc6cd67c` from ZIP
`b2a6ce8291c37b6ed22d5f5d06830d0e998cd70788faebef77c9e6bd7435dc98`.
The Swedish invitation at 1264 × 1680 and the English invitation at 600 × 800
each displayed the matching dashboard screenshot and both buttons. The
screenshots use five example books with public-domain cover art.
Accepting enabled the dashboard with Cover fan. Declining kept it off.
Both decisions persisted after restarting KOReader. Clean profiles and
profiles with the dashboard already enabled followed their usual startup.

The full test command passed with its optional skips. All 21 setup UI checks
also passed under LuaJIT. Screenshots and logs are in
`test-results/fan-invitation-preview-20261125/`. The physical HiBreak was
disconnected during these checks.

## 2026-11-25 — Cover fan default and dashboard invitation

A Swedish Tolino Vision Color emulator ran source `d5fee893f` from ZIP
`dca552f94d6324b72fd7eca6c0891a9a109ba1ef6abe238eee8299f75b7b1ac2`.
A clean profile opened the guide with Cover fan preselected. An upgraded
profile with its dashboard disabled displayed the invitation over Home.
Accepting enabled the fan and preserved the old Home page and the five-book
setting. Dismissing kept the dashboard off. Both decisions survived a full
restart. An already-enabled dashboard kept Book in focus without a prompt.

The full test command passed with its optional environment-dependent skips.
The 31 setup checks also passed under LuaJIT, including reader-first startup,
skipping the guide, returning to the straight row and stale dialog callbacks.
Local logs and the Swedish invitation screenshot are in
`test-results/fan-onboarding-20261125/`. The physical HiBreak was disconnected.

## 2026-11-25 — Silverfish footer on the HiBreak

The Swedish USB HiBreak ran source `7bdd05ff7` from archive
`9692f2945141d18e2255f196a983d7680f1d06bfd3a32fcda05b3a00d5ace742`.
Straight row, Book in focus and Cover fan all showed 17 days, 2 books and
generation 1 for Franz. The numbers fit on the existing footer line in both
alternate views. Tapping the numbers in the fan opened Franz's Silverfish
screen. The final Home view was the fan with Underjordisk selected. Device
screenshots are in `test-results/ongoing-silverfish-footer-20261125/`.
Dashboard regression coverage includes a long pet name requiring two lines,
zero finished books and opening the pet from either layout. The full test
command passed with its optional fixture and runtime skips.

## 2026-11-25 — Fan depth and all four cover edges on the HiBreak

The USB HiBreak ran source `fdc89ba3f` from archive
`71a569935a9bb926d9c0076e04059b90603f07662b6e27bd56c43fe611d47fc2`.
With four books, the front cover measured 239 pixels wide compared with 203
before the depth change. Adjacent jackets use 86% of the front cover's size
and the rear layer uses 72%. Tapping the rearmost cover brought its book
forward. Swiping returned to Underjordisk at 44%.

Screenshots of the same four books confirmed that an undersized image inset
had clipped the bottom and right edges of the tilted covers. Before the fix,
none of 96 sampled right-edge rows or 45 bottom-edge columns had the black
border. The final build showed two black edge pixels at all those points, as
well as at all matching left and top samples. Screenshots are in the local
`test-results/ongoing-fan-depth-20261125/` folder. Regression checks cover
one-, two- and three-pixel frames, depth ordering and exposed touch targets.
The full suite passed with four optional original-artwork checks skipped.

## 2026-11-25 — Shallow cover fan on the HiBreak

On the USB HiBreak, source `c00d1bef9` ran from archive
`03141f657a2d54ee7f58a792bc63c20e8ec9e32ca8e3bb58e729dcedce6a462f`.
With four books, each of the three exposed side jackets could be tapped to
select its book. Swiping returned to Underjordisk at 44%. The before and after
screenshots in `test-results/ongoing-shallow-fan-20261125/` show the same books
and card dimensions. A geometry test checks the tilt and exposed touch areas
for two through five books and catches the steeper previous layout. The full
test command passed with four optional original-artwork comparisons skipped.

## 2026-11-25 — Focus and fan layout on the HiBreak

The USB HiBreak (1264 × 1680, Swedish) ran source `f896339cb` from archive
`301a09308eae069fd6303ba9482f2d31178691612159288b76fbb7111b3cf8fc`.
With four books and the pet footer, the focus card showed the selected jacket
at left, reading details in the middle and three individually selectable
jackets at right. Selecting the first companion changed the title, jacket and
progress together. The fan's two outer bottom corners cleared the footer.
Tapping an exposed outer jacket selected its book and swiping returned to
Underjordisk. The device finished in its original fan style. Before and after
screenshots are in `test-results/ongoing-card-balance-20261125/`.

The dashboard regression checks the right edge of the focus gallery and the
visible fan outline with three, four and five books and different selections.
The full suite passed. Four optional comparisons with original artwork were
skipped because the source photos were unavailable.

## 2026-11-25 — Ongoing book displays on the HiBreak

The USB HiBreak ran local source `5b0390764` from verified runtime archive
`efb5eb149af055d9cf5154ce849da1f2edca4a0dbbba8b56f51dfefccdbdad3e`.
The four-book Home card was tested in Swedish. Holding the card header kept
the existing settings and exposed the display picker as its first item.
Holding a cover opened the native book page with the same picker in its
header. The picker appeared above that page with native-dialog styling
enabled and selecting the fan returned directly to Home. Tapping an exposed
jacket and swiping the fan selected another book. The focus layout's Read on
button reopened Underjordisk at its existing 44% position. The original
straight row was reselected at the end. Device screenshots are in the local
`test-results/home-reading-layouts-20261125/` folder.

The complete test command passed. Four optional artwork source checks were
skipped without their original-photo caches. Dashboard tests cover empty,
single, three- and five-book cases, portrait and landscape geometry, picker
persistence and opening the selected secondary book.

## 2026-11-25 — BookOrbit achievement card colours on the HiBreak

The USB HiBreak ran local runtime `9e2fd8881` from archive SHA-256
`73e5a9999587cf2f2ff6d1b78fc09da10b283dd2588dea61533e421dd22d8a63`.
Android screenshots of the compact three-medal card showed the same fill
under the heading, between medals and at the corners of the medal images.
The sampled fill was RGB (230, 235, 247) in day mode and (8, 24, 33) in
night mode. The card matched its day screenshot pixel for pixel after
switching back. Regression tests also cover the list layout's text boxes,
card buffers and the uncoloured and accent-only settings.

## 2026-11-25 — Duplicate Home dashboard below the dock

On the USB HiBreak, the first ordinary swap from This week to BookOrbit
achievements produced a clean screen on the previous build (`ec9b43183`).
For a repeatable comparison, a temporary device probe asked Home to refresh
once from inside the dashboard's build callback. The previous build appended
two dashboards to the same page. Their combined height was 2,658 px, and
the second greeting and cover row appeared behind the page dots and dock.
This reproduces the reported appearance. The original callback sequence
at the time of the user's photo was not recorded.

The tested runtime is `98552d26e`, archive SHA-256
`8e13e37f753704583d073301aeeacb1fb27f130c23681d675ce4a3cc43a2b6a6`.
The same probe produced one 1,329 px dashboard. A refresh triggered during
the actual long-press swap and two further unmodified swap cycles also left
one dashboard on Home. The bottom 255 px matched the clean reference
pixel for pixel after these swaps, after paging away and back, and after an
ordinary restart with the probe removed and the original dashboard settings
restored. Targeted Lua and LuaJIT tests exercise nested and repeated updates,
cache invalidation priority, and recovery from a build error.

## 2026-11-25 — Repeated Library to Manga switches on the USB HiBreak

The previous local build (`372ece9d7`) sometimes discarded the derived
metadata for the entire Manga shelf between two dock taps. In one trace,
ordering the folders took 5.66 s of a 6.46 s switch. Sorting a second
window of the same folder also missed its cache because the caller received
a new copy of the file list on every request.

The tested runtime is `ec9b43183`. Its archive SHA-256 is
`2a39d86e23365fe7379d65136124f2ac29d71c4c6396051c96218663f2061110`.
Both diagnostic runs saw a background index refresh between the return to
Library and the next tap on Manga. They retained all 6,584 previously
derived records across overlapping scopes. The tested Manga folder held
2,564 files. Regression tests cover edited, added and removed rows, cover-only
changes, previously unindexed books, scoped lookups and invalidating an
existing folder order.

Elapsed time is from the device tap to the first recorded Android frame
showing the destination tabs and populated shelves. Panel refresh is extra.
The three restarts on the installed fix gave the following times.

| Dock gesture | Run 1 | Run 2 | Run 3 (ordinary startup) |
| --- | ---: | ---: | ---: |
| Library to Manga, first visit | 2.39 s | 2.24 s | 2.16 s |
| Manga back to Library | 0.17 s | 0.15 s | 0.23 s |
| Library to Manga, second direct switch | 0.36 s | 0.37 s | 0.36 s |
| Home to Manga, subsequent visit | 0.29 s | 0.29 s | 0.29 s |

On the previous local build the second direct switch measured 6.46, 7.37
and 0.36 s. Its shortest run completed the background refresh *after* the
measured switch. The 7.37 s run included stack sampling. Two unrelated
early transitions in the third control recording could not be classified.
The third candidate run had no KOReader instrumentation. After 36 seconds
in Library, returning to Manga took 0.28 s. Two more Library to Manga
switches took 0.27 and 0.36 s. KOReader was left on the Swedish Home screen
with the candidate active and the previous local build in the rollback slot.
The full suites passed on Lua and LuaJIT. Each Bookshelf run reported 621
suites with three platform skips. Python ran 135 tests with four skips.
Local recordings and frame times are in `test-results/manga-switch-20261125/`.

## 2026-11-25 — Folder shelves, Home, dock startup and timing on a HiBreak

The local runtime at `372ece9d7` was installed over USB. The tested archive
SHA-256 is `80e11dd0803363f683f2d55f8a11985d126ab93e1f6585c54078433afcaa28c0`.
The comparison build was the published 1.5.0-beta.4. Both used the same Swedish
configuration, existing library, open tabs and display settings.

| Dock gesture | Published beta, median | Candidate, median |
| --- | ---: | ---: |
| Home to Library, first visit after launch | 1.79 s | 1.22 s |
| Library to Manga, first visit | 3.57 s | 2.30 s |
| Manga back to Library | 0.18 s | 0.20 s |
| Library to Manga, second direct switch | 6.12 s | 6.53 s |
| Home to Manga, subsequent visit | 0.35 s | 0.31 s |

Each column uses three launches. The candidate rounds cover the initial
implementation and the final series-art correction. Device-side tap timestamps
were matched to Android screen-record frames showing the destination tabs and
populated shelves. The physical e-ink refresh adds its own delay. Device and
metadata caches stayed in place. The second direct Manga switch varied from
0.36 to 6.86 seconds on the published beta. These trials establish the remaining
delay but do not establish a general percentage speedup. Two unrelated control
transitions without an unambiguous source and destination were excluded.

On the final build the six sampled shelf entries all recorded visible content,
a real cover and a usable touch target. On first entry the internal view-open
to cover/input timings were 1.25/1.27 s for Library and 2.26/2.29 s for Manga.
Input readiness is the next event-loop turn with the painted target still in
the foreground. Holding a Manga box separately opened its menu. These checks
also caught a missing cover measurement for series boxes and inconsistent
ownership records when the two styles evicted each other's cached images.

In a separate LuaJIT benchmark, three consecutive 20-book windows of a
2,000-book library in 20 folders took a median of 85 ms before and 31 ms after
(nine runs per build). The grouping ran three times before and once after.
The same 60 books appeared in the same order. The font test made two native
height measurements for 200 requests across two faces. The Japanese title
suite covered Latin runs, invisible characters and vertical punctuation.

Physical gesture checks confirmed that the existing Manga shortcut offered
**Använd som startvy** alongside its edit and library-menu actions. Restarting
opened Manga. A second tap on Home page one kept the same Home instance.
Swiping to page two and tapping Home returned to page one. The original Home
startup selection was restored. The Lua and LuaJIT suites passed, including
621 Bookshelf suites with three runtime-specific skips. The Python checks
reported 135 tests with four optional skips. Local evidence is under
`test-results/cyberui-kobold-zen-20261125/`.

## 2026-11-25 — Bookshelf and SimpleUI upstream merge

The packaged plugin ran in Swedish KOReader on an emulated Tolino Vision Color.
A scoped Bookshelf search for `ångström дюна` found `ÅNGSTRÖM ДЮНА.epub`.
A real night-mode toggle changed the action to **Dagläge**, kept the settings
name stable, used a separate day icon when configured, and switched back.
Two fixture books with the same partial checksum remained distinct. Moving
the second file and switching it back to Reading removed only its completion.
The Home gesture run exercised the weekly and streak menus, selecting and
moving BookOrbit achievements, and the book actions on a held Recent cover.

Both interpreter suites passed. Each ran the 134 root Lua suites, 621 Bookshelf
suites and 13 SimpleUI suites. The three SQLite suites omitted by the host
runner passed in the guest (129 checks). Python reported 134 tests with four
optional skips. All 44 translation catalogs passed. The final adjustment for
legacy records with no source path was also checked in Lua and LuaJIT.
The 2,000-path package passed native verification, upgrade from stable 1.4.0,
restart and rollback. Evidence is under `test-results/upstream-20261125/`.
Physical HiBreak display and gesture checks remain open.

## 2026-11-24 — Dashboard long-press menus and BookOrbit achievements

A Swedish KOReader session on the emulated Tolino Vision Color verified that
holding **Denna vecka** opens its usual settings. **Byt modul…** leads to
**BookOrbit-prestationer** on the first screen. Back returned to the same
settings without changing the card. Selecting the achievements replaced the
weekly card. Holding its replacement preserved **Visa kort** and **Vid tryck**,
and the original weekly card could be restored. Holding **Lässvit** opened its
native settings with the new action.

A fixture book cover opened the normal book overview. Its **•••** action grid
offered the picker, returned to the grid on cancellation, and returned to Home
after a successful replacement. Moving the achievements to **Vill läsa**
required confirmation, restored the source slot, and left one placement.
Host regression tests also exercise the English menus, a hosted Home book
module, disabled hold-to-edit, and a confirmation delivered after dismissal.
The physical HiBreak was unavailable for this check.

## 2026-11-24 — Adaptive Reading dashboard cards

KOReader on the emulated Tolino Vision Color exercised 21 Home modules, 16
Bookshelf modules and 29 action shortcuts in three card bodies. The recent-book
grid displayed three, four and seven of the same seven fixture books. Native
taps reached the expected book at each size. Empty TBR and BookOrbit shelves
were exercised without a connected account. The Android launcher showed its
platform requirement. Regression tests cover scaled tap regions, taps in the
margin, dashboard holds, nested clipped widgets and independent shelf paging.
Physical HiBreak rendering and Android app launching still need a device check.

## 2026-11-24 — BookOrbit medals in replacement cards

With seven fixture achievements in the Swedish Tolino Vision Color emulator,
the cover-row dashboard displayed three medals across in the **Denna vecka**
slot (399 × 173 pixels) and six in two rows in the **Vill läsa** slot
(606 × 335 pixels). Both retained their outer bounds. Tapping the larger card opened
the seven-item catalogue. Unit tests also cover the narrow vertical
list, a nine-medal card and the plugin-only two-item summary.

## 2026-11-24 — BookOrbit achievement medals

KOReader on the emulated Tolino Vision Color rendered the Home card and
catalogue with an isolated Swedish profile and five fixture achievements.
The KOReader image decoder displayed the orbit, timer, bookmark, moon and
hourglass glyphs. The Home card showed the gold Full Orbit medal and a grey
Slow Burn medal with a blue progress arc at 8/10. The catalogue displayed
all four earned rarity styles and the unfinished medal. Captures use the
native KOReader widgets before display dithering. Physical e-ink appearance
on the HiBreak remains unverified.

## 2026-11-24 — Replacing a dashboard card by long press

The local runtime at `215976598` ran in KOReader on the emulated Tolino
Vision Color with a fresh Swedish profile. From the straight cover row layout,
a long press on **Denna vecka** opened the picker. Selecting the Home clock
returned to the dashboard and rendered it at the original card coordinates
and dimensions. A second long press and **Återställ Denna vecka** restored
the original card. The probe sent gesture events through KOReader’s UI manager.
Physical touch and e-ink refresh on the HiBreak remain untested for this change.

## 2026-11-23 — Android cover misses and the BookOrbit milestone

The HiBreak ran the ZIP from main `9f7238c4b` and the local candidate
`c48983d33` against the same user library. Each build started in four fresh
KOReader processes with the existing disk caches. Manga opened first in two
processes and Library opened first in the other two. Each route returned to
Home between visits and repeated both destinations. Times run from Android's
dock tap to the first recorded frame showing the destination’s shelf tabs.
They exclude subsequent cover work and physical e-ink refresh.

| Home destination | Control median in ms (range) | Candidate median in ms (range) |
| --- | ---: | ---: |
| Library, first visit | 1,184 (575–1,369) | 876 (577–1,230) |
| Library, repeat | 235 (212–666) | 506 (220–807) |
| Manga, first visit | 2,758 (2,346–4,912) | 2,829 (2,391–3,953) |
| Manga, repeat | 313 (300–330) | 305 (285–319) |

All 64 requested transitions presented the intended view. A second route
repeated Library seven times per build after the initial visit. Its median
was 216 ms on main (199–257 ms) and 208 ms on the candidate (184–709 ms).
All 32 transitions in that check succeeded. The Android
screen recorder reports the first application frame. The tap clock also
includes Android input delivery. Safe mode was off in the reader’s saved
configuration for all navigation runs, so these timings describe the current
profile and cannot establish a navigation gain from the cover change.

A LuaJIT fixture drove eight local books through an initial shelf, another
pass on that shelf and a newly created shelf. Document opens were 8/0/8 on
main and 8/0/0 on the candidate. Regression cases cover legacy rows, file
size or timestamp changes, custom covers, cooldown for unreadable images
and manual refresh. The native SQLite supplement exercised the transactional
write and rollback paths. The milestone tests exercise both BookOrbit routes,
hidden badges, stable ties and compact rendering. The standard host suites
passed under Lua and LuaJIT.

The physical cover test used a temporary EPUB on the reader. Safe mode was
enabled in memory only while the test widget was in front. The initial visit
opened the book once, a fresh shelf skipped it, and adding a sidecar cover
opened it once and produced a cached image. The test removed its own database
row. The native Home card rendered the latest award, named the next milestone
and showed the remaining pages using the signed-in plugin's dashboard response.

The exact candidate archive, ADB tap timestamps, first-frame measurements and
device probe results are in `test-results/milestones-20261123/` in the local
checkout.

## 2026-11-22 — Bookshelf 6.6.0 and SimpleUI maintenance on main

The series-box regression covers two series and a loose book under one author,
separate author groups, boxes divided across folders and shelves, and the
hosted switch for section labels. Metadata fixtures check sibling/mirror/hash
precedence, a newly created mirror, unreadable directories and the number of
filesystem probes. Startup recovery tests cover interrupted and clean starts,
symlinked cache entries and the host's exclusive module loader.

In the Tolino Vision Color emulator, KOReader 2026.07.1 loaded the packaged
plugin in Swedish, including the embedded startup guard and distinct labels
for one series and the series list. The clock, statistics card, library and
parked reader opened. Four emulated panel taps queued during reopening left
the page in place. A subsequent tap after input resumed turned the page.
The three Bookshelf SQLite suites passed in the guest (20, 100 and 9 checks).
No physical-device latency measurement was taken for this import.

## 2026-11-21 — OrbitUI 1.5.0-beta.1

KOReader 2026.07.1 on an emulated Tolino Vision Color loaded the sealed build
with Swedish menus. The optional Bookshelf vocabulary card showed a saved
word containing an accent and an apostrophe from an isolated Vocabulary
Builder database. The picker preview left the cache untouched. The active
card fetched the matching definition from a local StarDict dictionary.
Marking the word as known emptied the review deck. The same build exercised
bundled FingerTips, dragging a handle, the six saved actions, translation
dispatch, cached KOAssistant X-Ray and closing and reopening the book.

Both host interpreter runs and all 44 translation catalogues passed. The
three Bookshelf suites requiring KOReader SQLite passed separately in the
guest (20, 100 and 9 checks). The outgoing history and archived files cleared
the held-artwork and secret scans. Physical Bigme and Kobo testing and PDF
selection remain open. See [OTA](OTA.md) for the public-byte checks.
Local evidence is under `test-results/preview15-beta1-20261121/`.

## 2026-11-21 — Bundled FingerTips on touchscreens

KOReader 2026.07.1 ran the sealed OrbitUI ZIP in three isolated installations on
an emulated Tolino Vision Color. With only the bundled FingerTips available,
long-press and drag on an EPUB showed the line preview. After release, dragging
the end handle changed the selected words. The action bar showed the six saved
OrbitUI shortcuts and the Swedish **Fler…** button. Translate received the
edited selection and the X-Ray shortcut opened a matching cached KOAssistant
entry. A single-word hold still opened Dictionary.

The same checks passed with standalone FingerTips 0.1.0 active. Only the
standalone instance owned the view and the gestures in that installation. In
a third installation, the bundled version respected a saved off switch and
kept the hidden-action preference. The Swedish OrbitUI settings could enable
and disable the feature in the open book and open the action-visibility editor.

Host regressions also cover key-only devices and both plugin load orders.
Physical touchscreen tracking and PDF selection have not been tested.
Local logs and screenshots are in `test-results/fingertips-bundle-20261121.adJldt/`.

## 2026-11-21 — Optional FingerTips selection bar

An emulated Tolino Vision Color ran KOReader 2026.07.1 in Swedish with
FingerTips 0.1.0, KOAssistant and a disposable EPUB. Before the change the
favorites spanned two pages, with both “Fler…” and “More” on the second.
The new bar fits six OrbitUI favorites on the first page, keeps FingerTips'
handles and placement, and uses one paging button. FingerTips still decides
which buttons apply to the current selection. Its hidden actions stay hidden
and its order is used for the remaining actions.

KOReader's hold and pan handlers selected words on a rendered EPUB line.
Dragging the end handle changed the selection. The bar stayed clear of the
selected words. Translation received the edited text at the translation
handler (offline test). The X-Ray shortcut kept its position after KOAssistant
reordered its action slots and opened a cached entry for the selected phrase.
The overflow opened OrbitUI's shortcut editor with the X-Ray slot selected
in the saved order. A single-word hold still dispatched to Dictionary.
Turning off FingerTips restored the OrbitUI popup. The host regression also
exercises both hook orders and detaching the reader. Both full interpreter
runs and all 44 translation catalogues passed. The three native SQLite
suites passed separately in the guest. Physical touchscreen tracking and
PDF selection remain unverified for this build.

FingerTips is independently distributed by its author. The tests used commit
`61617b649`. Local logs and screenshots are under
`test-results/fingertips-20261121.pcVPf9/`.

## 2026-11-20 — Goal pace, Home contrast and shelf opening diagnostics

A local development build ran in KOReader 2026.07.1 on an emulated Tolino
Vision Color with Swedish menus, an isolated statistics database and a
wallpaper with a dark upper half and a light lower half. Automatic ink
selected white at the top and black at the bottom. An opaque card kept
its configured ink. Tapping the goal opened the Goal tab. The fixture showed
42 books to go and the monthly series of completed books and pages read.
The Calendar tab and returning to Home also worked. The pace tests include
leap day and a custom Hardcover period crossing a daylight-saving change.

The performance report records up to eight shelf openings in memory. Its
elapsed time ends when the foreground shelf finishes painting into KOReader's
screen buffer. The physical panel refresh happens later. Memory readings and
observed background work provide context for comparisons on the same device.
On runtime `e2208867d` one synthetic run recorded 2650 ms for a cold Library
open, 1617 ms to switch to Manga, and 137 ms to return from Home to that
Manga shelf. Selecting Manga again while it was already visible added no
sample, even when the test then requested a repaint. Physical Bigme latency
remains unmeasured for this build. The native KOReader SQLite suites also
passed in the guest (20, 100 and 9 checks). Local logs and screenshots are
under `test-results/aleph13-20261120.aS6zZd/`.

A separate feasibility probe loaded the KOAssistant 0.24.1 index and parser
from an archived installation. Three synthetic names exercised first, last
and shared pages up to a specified page. Moving the limit backwards hid later
occurrences. A name beyond the limit had zero hits and an unindexed name
returned an unavailable result. A future OrbitUI view can use those results
without another book scan or AI request when the index is available. It must
cap results at the current reading position as KOAssistant's own browser can
reveal up to the installed X-Ray coverage. The packaged build adds no X-Ray
screen or dependency.

## 2026-11-20 — Bookshelf 6.5.3 and SimpleUI maintenance merge

KOReader 2026.07.1 ran the merged runtime on an emulated Tolino Vision
Color. During a fresh EPUB open, four emulated panel taps on the page-turn
zone stayed in the input queue until the guard drained them. The book
remained on its opening page. One tap at the same location after the guard
lifted advanced the page. Repeating this on a parked book gave the same
result. The immediate reopen attempt was ignored, and a later reopen from
the native shelf restored the same ReaderUI instance. Each transition
drained 52 raw absolute-axis events. Physical Bigme input and display timing
were outside this run.

In Swedish, the clock offered five date formats and saved the ISO selection.
The statistics card dispatched its streak detail action on tap and returned a
single “Redigera kort” action on hold. An OPDS fixture with a MIME-only
content field showed the book description from its summary, and the read
action resolved to “Läs nu”. The checks used disposable books and settings.

The full Lua and LuaJIT runs passed. Each Bookshelf run reported 617 suites,
zero failures and three skips. The three skipped suites passed with native
SQLite bindings (20, 100 and 9 checks). All 44 translation catalogues passed.
An isolated beta.7 installation exercised the merged ZIP's inventory,
activation, restart, rollback and interrupted-update recovery. The two
follow-up changes to test expectations leave the packaged runtime unchanged.
Local logs are under `test-results/upstream-20261120.NPefxl/`.

## 2026-11-19 — Stable 1.4.0

The published ZIP contains the same executable code and artwork as
1.4.0-beta.7. Both local interpreter runs and all 44 translation checks
passed. The three Bookshelf SQLite suites skipped by the standard runner
passed separately with native bindings (20, 100 and 9 checks).

KOReader 2026.07.1 on the emulated Tolino Vision Color ran the stable ZIP.
The streak card opened the Reading log, individual dates opened their book
lists and all three tabs worked. The BookOrbit plugin opened the summary,
the full catalogue after adding a read-only key, and the summary again
after removing it. Tests used a local BookOrbit server fixture. Home,
history exclusion and restore, nested file browsing and statistics refresh
also passed. The history fixture uses distinct timestamps and verifies the
resulting entries so a duplicate insertion during setup cannot mask success.
Physical e-ink and live BookOrbit account checks were outside this run.

Isolated copies of the published 1.3.0 and 1.4.0-beta.7 installers discovered
and installed 1.4.0 on their respective channels. The checks covered archive
validation, activation, restart, rollback and interrupted-update recovery,
both offline and over public HTTPS. Package and CI details are in the
[release log](OTA.md#orbitui-140). Local evidence is under
`test-results/stable14-20261119/`.

## 2026-11-18 — OrbitUI 1.4.0-beta.7

KOReader 2026.07.1 on an emulated Tolino Vision Color ran the packaged
release. Tapping the Home streak card opened the Reading log. Daily book
lists and reading totals matched a SQLite fixture, and closing the log
returned to Home. The BookOrbit plugin used a local test server. Its Home
card showed the badge summary, accepted a read-only key to open the full
catalogue and returned to the summary when the key was removed. The same
build passed the Home, history and file-browser checks described below.
Testing of the tagged package on physical readers and against a live
BookOrbit account remains open.

Both host interpreter runs and all 44 translation checks passed. Three
Bookshelf suites skipped by the host runner passed separately with native
SQLite bindings (20, 100 and 9 checks). The published 1.3.0 and beta.6
installers each exercised preview discovery, activation, restart, rollback
and interrupted-update recovery in isolated installations. Public asset
checks and CI run IDs are recorded in [the release log](OTA.md).

## 2026-11-18 — SimpleUI maintenance merge

KOReader 2026.07.1 on the emulated Tolino Vision Color ran the package
from **126a905e4** (SHA-256 starting with `6b0bef54`). The first candidate
failed when Home probed a newly populated book module backed by a KOReader
HorizontalSpan. The corrected runtime accepted that widget and removed
only the probe's queued cover. Host regression coverage also checks that a
disposable widget is freed and existing cover requests survive.

The file-browser menu toggled list shadows independently of mosaic and Home.
The rolling odometer painted at the edges of an 80 × 45 buffer and fully
outside it. Calling the book-close handler for a fixture file refreshed
statistics with Home closed and already marked stale. Other emulator checks
covered history exclusion and restore, nested files in flat view, spine mark
invalidation and hide/show of Home pages. Physical HiBreak display and timing
checks remain outstanding. The 44 translation catalogues passed validation.

## 2026-11-18 — Library routing, Manga folders and word suggestions

Host LuaJIT CPU times use a synthetic 3,341-book library. The comparison
used the working sources immediately before and after the changes, warmed
both versions, alternated their order and took the median of ten batches.
Fixture construction and vocabulary indexing were outside the timed region.

| Operation | Before | After |
| --- | ---: | ---: |
| Assign all file paths to two library sections with five roots | 59.3 ms | 7.4 ms |
| Group a Manga shelf containing 668 books under Oneshots | 14.4 ms | 6.1 ms |
| Choose the three word suggestions for one broad prefix | 0.069 ms | 0.004 ms |

The comparisons covered the library assignment of each file, the displayed
shelf order and box members, and the suggestions for 3,351 prefix queries.
In a separate replay, 2,905 ebook paths from the HiBreak backup took
60.9 ms to route before and 8.4 ms after. Grouping its 2,220 Manga paths
(28 Oneshots) fell from 46.4 ms to 5.4 ms. This replay used filenames as
titles, KOReader's natural sort and the same ten-batch procedure. All 2,193
display entries and their member order matched the control.

The measurements cover in-memory operations on the Mac. End-to-end view
opening times on the HiBreak have not been measured for this change.
The full host suites passed under Lua and LuaJIT. Both Bookshelf runs
reported 616 suites with zero failures. The three SQLite suites that the
runner skips were also run against macOS SQLite through KOReader's Lua
bindings (20, 100 and 9 checks passed, respectively).
The local baseline, comparison scripts and measurements are in
`test-results/efficiency-20261118-sthwy6m4/`.

## 2026-11-17 — Local runtime audit

The audit covered the host and both embedded components on top of
`fda80ade6`, including the development Reading log and BookOrbit
achievements. Static analysis covered 530 runtime and recovery Lua
files. The existing interpreter suites, package checks and native OTA
smoke from stable 1.3.0 were also exercised. The private candidate commit,
package digest and test logs are recorded under `test-results/audit-20261117/`.

On the physical HiBreak, the same four synthetic metadata queries ran ten
times per library size, in three runs of each build using KOReader's
installed ARM64 LuaJIT. With 5,000 books and typo matching enabled, the
median of the three run medians fell from 33.4 to 13.5 ms. These figures
measure matcher CPU time. A separate 30,000-case differential check covered
prefixes, transpositions and multibyte text. Weekly reading totals matched
an independent SQL aggregation on a device-local copy of the HiBreak's
statistics. The list of recent books matched the prior build.

The Tolino emulator reproduced a missing BookOrbit feedback dialog and a
rating tap that reapplied the current star on the previous development
build. The corrected file-menu callback handles an offline completion.
Tapping the current star clears the fixture sidecar rating, and tapping a
different star persists it. The streak card, Reading log tabs and day
details also ran against the packaged candidate. BookOrbit replies in
the UI regression are fixtures. The Bigme tests ran outside the installed
KOReader UI, and physical Kindle and Kobo UI acceptance remains open.

### Physical HiBreak library navigation, installed 1.4.0-beta.5

Four fresh KOReader processes used the reader's existing library, profiles and
disk caches. Runs alternated which dock shortcut opened first. Each timing
starts immediately before Android's injected tap and ends at the first recorded
Android frame displaying the destination's active tab and shelf. Frame times
come from the recording's clock metadata. Covers can continue filling in, and
the e-ink panel can take longer to settle. These measurements apply to the
installed build (`f6297ffe`).

| From Home to | First visit per process, median (range, count) | Repeat visit, median (range, count) |
| --- | --- | --- |
| Library, Fiction tab | 1,733 ms (683–2,605, n=4) | 287 ms (217–836, n=6) |
| Manga, Manga tab | 4,864 ms (4,832–6,486, n=3) | 617 ms (383–7,585, n=4) |
| Manga, Series tab | 244 ms (n=1) | 175 ms (159–191, n=2) |

Within a shelf, opening Nonfiction took 402 ms, returning to Fiction 227 ms,
and switching from Manga to Series 565 ms (one observation each). Twenty
successful returns to Home had a median of 463 ms. Two further input attempts
timed out: Home after the first Manga shelf appeared, and Manga after switching
to Series. In each case Android logged a five-second input timeout and the
recording confirmed that the requested tab or screen never appeared before the
next action. The 7,585 ms repeat Manga visit did complete and is included in
the table. Cause remains unconfirmed. Raw observations, including failed taps,
are in `test-results/audit-20261117/view-times/timings.csv`.

### Physical HiBreak library navigation with the local changes

Four fresh KOReader processes per build used the existing library and disk
caches. In two processes Manga opened first, and in the other two Library
opened first. An extended route supplied extra repeat measurements. The
development ZIPs differed in two runtime files, the bookshelf repository and
widget. Timings run from the Home dock tap to the first Android frame showing
the shelf. Panel refresh and later cover decoding can take longer.

| Destination from Home | Control median (range, count) | Optimized median (range, count) |
| --- | --- | --- |
| Manga, first visit | 4.00 s (3.56–4.91, n=4) | 3.17 s (2.06–4.56, n=4) |
| Manga, repeat | 0.43 s (0.37–0.48, n=4) | 0.39 s (0.38–0.40, n=4) |
| Library, first visit | 1.28 s (0.56–1.95, n=4) | 0.90 s (0.54–1.36, n=4) |
| Library, repeat | 0.23 s (0.21–0.24, n=6) | 0.23 s (0.21–0.81, n=6) |

Repeat Library taps had effectively the same median. Two of six candidate
visits took 794 and 809 ms, while the slowest control visit took 238 ms.

A separate instrumented launch per build counted 5,156 filesystem attribute
calls while preparing the Manga labels on the control and 3,150 on the
candidate. That pass took 3.10 s and 2.14 s respectively. Both produced the
same ordered fingerprint of the 233 display items and their 2,564 member
records. A host fixture also verified a sibling metadata edit and a central
edit after the library metadata was refreshed.

The control prepared covers for the Next shelf in one 1,374 ms callback.
The final candidate split the work across 148 callbacks, the longest
measuring 10.9 ms. The first and last callbacks were 2.2 s apart.
An earlier trial spaced these steps 50 ms apart. Its repeat Library visits
took a median of 424 ms across six attempts. The final build allows input
between slices with a 5 ms delay.

Including a faster sequence of Manga, Series and Home taps, the requested
destination appeared on 44 of 44 taps with the final candidate and
48 of 48 with the control. Android logged no KOReader input timeouts
during those routes. The intermittent timeouts observed on the installed
beta.5 remain unconfirmed on both development builds.

Both full host runs (Lua and LuaJIT) passed, including the 299 repository
checks. The Bookshelf runner reported 616 suites, zero failures and three
environment-dependent SQLite skips on each interpreter.

The development control ZIP starts with SHA-256 `61757f48`. The final ZIP is
`57f49ff55b0ac6ef1f17569474fc2324d2bd18597664e29e0b1bd78f45bf5f8a`.
Recordings, tap timestamps and profiling logs are in the local
`test-results/navigation-20261117/` directory. The original beta.5 was
restored after the tests.

## 2026-11-16 — OrbitUI 1.4.0-beta.6

The tagged build **fc32062f3** repeated the November 16 Tolino checks with
the exact release ZIP. File browser appearance opened through OrbitUI.
The flat view listed a nested EPUB and returned to its real directory.
History and Home respected a hidden book and restored its entry. Home
skipped and restored a configured page, and the native spine render key
changed with the favorite mark. Bigme and Kindle hardware checks are pending.

## 2026-11-16 — Bookshelf 6.5.2 and SimpleUI 3.1.0 merge

The sealed private runtime **814b9f7fc** booted in KOReader 2026.07.1 on
the Tolino emulator. The File browser appearance route opened through
OrbitUI's settings. The flat view listed a nested EPUB and returned to the
real directory. The History view and Home prefetch omitted a hidden book,
and the restore control recovered its entry. Home skipped a hidden page
and showed it again with the same configured module. Changing the favorite
mark invalidated the native spine render key.

Both complete interpreter runs passed, each with the usual three
SQLite-only Bookshelf skips. All 44 translation catalogs passed. The sealed
private ZIP **38306b86** retained the 2,000 installed API-1 paths. The
actual 1.4.0-beta.4 and 1.3.0 installers passed validation, activation,
restart and rollback in isolated tests of that ZIP. Hardware testing for
Bigme and Kindle remains open. Evidence is under
`test-results/upstream-20261116/`.

## 2026-11-15 — OrbitUI 1.4.0-beta.5

The sealed **e38b7f2ff** runtime booted on KOReader 2026.07.1 in the Tolino
emulator. The Swedish editor offered
View HTML, a Hardcover-style dynamic label and a quick action from
KOAssistant at `cc1edd61`. Both plugin shortcuts appeared on the first
page after assignment. Explain stayed bound after reordering KOAssistant
actions and restarting KOReader. More still included replaced and unpinned
actions. The Hardcover-style button used a local test callback. Physical
Bigme coverage remains open.

## 2026-11-15 — OrbitUI 1.4.0-beta.4

The sealed **00e5184ab** runtime booted in the KOReader 2026.07.1 Tolino and
Android emulators. The Tolino verified the four-book default, five title
captions, opening the sixth book from See all, and the original Literary
Clock install, minute update and resume. It drew 280 blue pixels on the
bookmark’s first visible paint. It also exercised Turkish, native Favorites
ordering, half-star values and live goal alignment in both SimpleUI layouts.

The official Android app booted the exact package, resolved Literary Clock’s
catalog entry and installable path, opened a fixture EPUB and created a blue
page bookmark. Earlier physical Bigme checks of the individual changes are
recorded below. Bigme testing of the combined archive is pending.

Both full host suites and all 44 translation catalogs passed. GitHub
checks passed for main (**43760853191**) and the frozen tag (**43760853011**).
The actual beta.3 and 1.3.0 installers passed discovery, installation, restart
and rollback over anonymous GitHub HTTPS and offline. The public assets
matched the verified draft. Local evidence is in
`test-results/preview14-beta4-20261115/`.

## 2026-11-15 — Bookshelf 6.5.1 and SimpleUI maintenance

The sealed **fe537f314** runtime booted in Turkish on the KOReader 2026.07.1
Tolino emulator. The hosted Favorites tab offered Collection order, displayed
the stored order, and moved a book through the shelf's native Arrange action.
The same boot exercised the Hardcover half-star boundaries, SimpleUI's
localized formatter and the retained older duration helper. All 44 component
PO files passed `msgfmt --check`.

The candidate has the exact 2,000 installed paths of public 1.4.0-beta.3,
including the manifest. The 1.3.0 updater verified the complete archive with
native libarchive and SHA-256, activated it, and passed restart, rollback and
truncated-download recovery. The emulator covered the new rendering and
ordering paths. The older Android APIs and physical Bigme remain untested in
this merge. Local evidence is in `test-results/upstream-20261115/`.

## 2026-11-15 — Literary Clock

The sealed OrbitUI runtime **12916ae5a** ran on the KOReader 2026.07.1 Tolino
emulator. The Swedish catalog exposed Literary Clock 0.1.1 and its language
disclosure. The host downloaded the exact release ZIP from GitHub. The guest
used those bytes as the HTTP response because its test network was offline.
Native libarchive, SHA-256 and the regular installer verified all 39 files.
The plugin loaded after restart and appeared in the dashboard’s Shelf modules.

The test advanced the clock across a minute boundary while the real UI timer
was scheduled. The quote changed and only the clock’s content rectangle was
marked dirty. A simulated resume refreshed the quote immediately. Both
checks kept the neighboring dashboard card instance. The Swedish and English
catalog navigation tests check the credits link and status. Bigme testing and
public release remain pending. Local evidence is in
`test-results/literary-clock-20261115/`.

## 2026-11-15 — Dashboard cover row options

The sealed **bfbffcc98** runtime booted on an isolated KOReader 2026.07.1
Tolino emulator. The default Home showed four covers with percentages. The
Swedish settings menu changed it to five books with title captions, and the
native TextWidget truncated long titles to a line. See all listed six ongoing
books, excluded the completed and unread fixtures, and opened the sixth
book. The saved KOReader History filter was preserved. KOReader restarted
with the selected settings and resolved the English labels. The dashboard
tests also cover a history item beyond Home’s most recent 30, a missing book,
hidden entries and closing the list during loading. Device evidence is in
`test-results/dashboard-cover-row-20261115/`. Bigme was not updated for this
check.

## 2026-11-15 — Aleph 1.2 refinements

Bigme ADB tested private runtime **917547e1a** in disposable EPUB and CBZ
fixtures. The Swedish reader panel opened the bookmark color picker and
the filtered list. Bookmark color survived a close and was present in the
fixture’s annotation sidecar. The book details resolved a locale-tagged
language and displayed the supplied page total. The dashboard picker saved
History and the goal card routed its tap through the Home action callback.
The panel showed 78 percent coverage for a fixture KOAssistant cache and
opened KOAssistant’s native Mentions view with its reveal control.

On Bigme, 15 updates in the same dashboard context made 30 list lookups
via the full update and zero via the statistics-only update. The data portion
took about 14 ms and 1 ms respectively. It excludes drawing and e-ink
refresh. Android queue tests reduced four successful cover saves to two
shelf redraws. Direct extraction at a cold fixture path ranged from roughly
160 to 275 ms across runs. Book opening and return varied across both builds.
Serializing a synthetic 3,406-row snapshot took 36 ms on Bigme. This
measures the write being deferred and gives no end-to-end opening estimate.

The final sealed runtime **0c3dd8a9c** has 2,000 files and SHA-256
`364a9e75db9b7e295dfbf1030548b0a889a319807382e1047c94f437e23afa42`.
The full LuaJIT suite passed for this runtime. An offline OTA rehearsal
from 1.3.0 verified native extraction and hashes, activation, restart and
rollback. The KOReader 2026.07.1 Tolino emulator captured 280 blue pixels
in the first visible paint of the new bookmark. Bigme ran the earlier reader-test
runtime before the final color-rendering correction. Its original OrbitUI
slot, settings, history, collections and statistics were restored. The QA
patch and temporary device fixtures were removed. Local evidence is in
`test-results/aleph12-20261115/`.

## 2026-11-15 — OrbitUI 1.4.0-beta.3

The exact released ZIP from **ad34d9b89** booted in isolated KOReader 2026.07.1
profiles on the Tolino Vision Color emulator. The native top menus in the
reader and file browser kept their page controls usable. A deliberately wide
status button reproduced the conditions for an overlap. The adapted footer
first shifted the paginator, then hid status when the row ran out of room.
The Swedish toggle hid status in Quick Settings and persisted after restart.

The text-selection editor replaced and swapped shortcuts, ran a fixture
plugin callback, and restored the saved order after restart. More retained
the full action list and native visibility rules. Physical Bigme coverage
for these two changes remains open.

Both host Lua test runs and all 43 translations passed. The 1.4.0-beta.2 and
1.3.0 installers passed package validation, activation, restart and rollback
both offline and over anonymous GitHub HTTPS. The public assets match the
verified draft and OrbitUI's selector picks 1.4.0-beta.3 for preview and
1.3.0 for stable.

## 2026-11-14 — Bookshelf 6.5.0

The sealed source candidate **cb2f60c01** has the same installed path set
as the published 1.4.0-beta.1. A native archive and SHA-256 check exercised
upgrade from stable 1.3.0, rejection of a missing runtime module, activation,
restart, rollback and interrupted-download recovery. The full Lua and LuaJIT
runs each completed 615 Bookshelf suites with zero failures and three skips
that require KOReader’s SQLite bindings. The OrbitUI and SimpleUI suites
also passed. All 43 translation catalogs validated. The public version and channel still refer to their
published builds.

KOReader 2026.07.1 on the Tolino Vision Color emulator loaded both existing
Bookshelf user patches, rendered disconnected Hardcover settings, created a
KOReader collection shelf, added and reordered two fixture EPUBs, and opened
OrbitUI’s book details and reader panel. The Time left sort put fixture
estimates in ascending order and books without estimates last. The fixture
supplied estimates directly. The device’s actual reading pace was not measured.

Simulated Hardcover requests exercised existing Hardcover and ShelfSync
connections, the opt-in Bookshelf client and edition repair. The personal
BookOrbit progress guard was tested with the external Hardcover plugin at
**fa352e7**. Native automatic status and progress calls were suppressed
while metadata reads, local edition linking and explicit manual status
actions remained available. No live account was used.

The same runtime code later booted on the Bigme with all 2,000 files verified.
The prior slot was retained for rollback. The live Hardcover and BookOrbit
connections returned existing records for the same linked book, and the local
BookOrbit progress guard was active. A newly written position through BookOrbit
to Hardcover was outside this read-only check. An earlier Android emulator
attempt stalled while copying the package to shared storage.
Local evidence is under `test-results/bookshelf65-20261114/`.

## 2026-11-14 — OrbitUI settings and Bookshelf patches

On the Tolino Vision Color emulator with KOReader 2026.07.1, the Custom
quick actions page displayed its empty message and create button. An existing
action appeared after repaint and opened the edit dialog. Back returned to
Dock & interface. The native OrbitUI tab icon rendered different pixels
immediately after selecting another SVG and restored its original pixels
after reset. The restart confirmation returned exit code 85, and OrbitUI
loaded again on the next launch.

Bookshelf Bar Styles 1.0.0-beta.2 added its styles to the Bookshelf line editor
and painted Cat & yarn at 58%. Progress Bookmarks 1.1.1 opened its settings
through Advanced library settings and its overlay rendered in Cover View and
face-out Spine View. The emulator used a separate KOReader data directory.
The Android close-and-reopen flow was covered by the settings test.

## 2026-11-14 — Aleph 1.1-inspired refinements

ComicInfo supplies archive metadata before the usual KOReader custom
and Calibre overrides. Fixture archives exercised deflated CBZ, stored RAR
(CBR), stored 7-Zip (CB7) and TAR (CBT) on the emulated Kobo's KOReader runtime.
Its archive library cannot decode the tested LZMA-compressed CB7. Missing or
unreadable metadata falls back to existing fields. Opening a CB7 also requires
a registered document provider. The ZIP parser additionally passed stored and
deflated CBZ checks using host LuaJIT.

The 3,341-book matcher fixture transforms every book once, then makes zero
book-text lowercase calls for the next two exact queries with the same input.
Tests cover changed tags and titles, disabled integrations and stale shortcuts,
selection menu navigation, dictionary save and footer settings. The reader
panel and pin suites also passed with native modules from the emulator's
KOReader build. The footer controls use KOReader's bottom status bar.
On Bigme B7 Pro, private ZIP **6dad26f0** from **7ba3d3ab5** passed
file-by-file hash verification and healthy startup, retaining **7a7ee33d**
for rollback. The Android archive reader parsed all six ComicInfo fixtures,
including the LZMA-compressed CB7. That device had no registered CB7
document provider. The native reader opened a test CBZ. Its title, series,
volume, tags and synopsis appeared in Book information, and custom fields
took precedence in the library and search. The fixture remained in the
series after saving its finished status.

The exact matcher loop over 3,341 fixtures took about 44 ms cold and 3 ms
on each of two subsequent queries. This measures the matcher only.
Touches verified More, Back and Pin reference after opening the selection
menu with a fixture word, a single dictionary highlight with immediate close,
footer colour, weight and bottom padding, and brightness steps at the upper
end of the slider. The native reader-config method opened the panel; the
follow-up ADB trace also verified real taps and north swipes reaching the
native reader-config zones and opening the OrbitUI panel. Direct taps in
the footer area were consumed by KOReader's native footer in both panel modes.
A swipe from the extreme Android screen edge switched to the Android
launcher without sending a gesture to KOReader.
Syncery and HID shortcuts and the conflict checks ran with simulated plugin
instances/discovery because those plugins were absent. Reading settings,
history, collection and statistics files were restored byte for byte before
restart. The temporary harness was removed from autoload, the final restart
reached Home, and the crash log was unchanged.

## 2026-11-13 — OrbitUI 1.3.0 promotion

The executable files and runtime assets match the published beta.1 and
the USB-tested Bigme package below. The stable ZIP also opened the second
top-menu tab and the dock editor on the emulated Kobo. No fresh physical
installation was exercised for the promotion. See OTA for exact versions,
hashes and installer coverage.

## 2026-11-13 — Unified settings and dock on Bigme

The USB test finished on local candidate `2dd2ab286`, ZIP SHA-256
`aa1a078abb3fc349e989ea35d972c32c551c55f0cd9d9c71bc33ac730780c023`.
The original Bigme runtime `41c6466b` remains the previous version.

- Verified the Swedish OrbitUI top tab on Home and in a test EPUB. Opened
  Home wallpaper settings and returned to the Home category. Opened the
  Library category and reached it from the Manga start menu.
- Verified long-press from Home, History and Library. Replaced Manga with
  History, opened History, removed and added it, and reordered the dock.
  Restored the saved Home, Library, Manga and Power shortcuts. The final
  candidate also restored the start-menu route for saved dispatcher shortcuts.
- Returned from the test EPUB to the file manager, then Home. Restored test
  history, last-document fields and statistics after verifying that only the
  fixture's statistics had changed. The final boot reached Home, and the
  crash log was unchanged.
- `sh scripts/test.sh` and ZIP validation passed. Fresh default dock order
  was checked in the Kobo emulator. A fresh install on the Bigme and a
  physical Kobo remain untested.

Follow-up `62086fa9d` moved OrbitUI directly after Quick Actions. On the Bigme,
both tabs opened from Home in their new positions. The tested ZIP was
`7a7ee33da214a80a5b6e80d0696fb33ed8ab70c2a0f5001b0ee8809692c415cc`.

## 2026-11-12 — OrbitUI 1.2.0 screenshot and release verification

On the Bigme B7 Pro, the private slot **41c6466b** exercised the Straight
cover row, Library, Manga, alphabet jump, book overview, search, module
picker and classic book actions in English. The release runtime code
matches this device slot. Hiromi Kawakami's *Record of a Night Too Brief*
supplied the cover and English synopsis. The reader-panel screenshots
used a separate copy with synchronization and statistics disabled. Both
reader tabs and the handoff to KOReader's reading settings worked.

The native captures are 1264×1680. The README uses eight views, captured
with a temporary cream book-pattern wallpaper. The original Swedish
language, custom headings, wallpaper and history were restored and
verified on the device. The history and original EPUB hashes matched and
the crash log stayed at 14,785 bytes. The published ZIP was tested in
isolated installer fixtures. The Bigme remained on the matching private
runtime.

## 2026-11-11 — post-beta.3 SimpleUI maintenance

Candidate source **b2f68f22c3e7e949372f0cf60ab8db1656d76610**, private ZIP
**cf92f6453baf06b19b32be6c81544bcdb2b7f56d87b3c1c6712fefef57f45cbf**,
manifest **4a6635054af1ece352fd74e306b5578f27d7489f58384640944853b91a7eba77**.
The 9,874,612-byte archive has 2,000 installed paths including the manifest.
Its file inventory, bootstrap, assets, exact-source projection and 40 embedded
modules passed inspection. Both complete Lua and LuaJIT gates passed with
134 Python tests (four optional source-pixel checks skipped), 1,257 syntax
checks, 129 root suites, 588 Bookshelf suites (three standard SQLite
exclusions) and 13 SimpleUI suites. All 129 root suites passed again against
the sealed runtime under both interpreters. All 43 catalogs passed. The actual
stable 1.1.0 and 1.2 beta.1/beta.2 installers passed offline upgrade, restart,
rollback and interrupted-transfer recovery. The published beta.3 archive
and local dist retain SHA-256 **f21e96f1**.

The menu tests cover shared-ID visibility, reader-only entries and protected
settings, plus the old file-browser cover action. The Critter tests cover
embedded and custom sprites, raw-alpha stride, the fallback without raw
alpha and shadow bounds. Physical Bigme menu confirmation, folder fallback
and Critter rendering remain open. Evidence is in
`test-results/upstream-20261111-post-beta3/`.

## 2026-11-11 — dashboard header alignment and Inter

In the supplied 1264×1680 screenshot, the visible centre of the plus glyph
was 6.5 pixels below Search. The new dashboard header centres Search in
its tap area and draws the plus on the same row. Straight cover row now
uses the bundled Inter 18pt family unless a custom UI font is active.

Native KOReader desktop widgets rendered both languages at 1232×1360,
480×540 and 800×480. Visible centres of the two actions differed by at
most one pixel. The bundled regular and bold faces were resolved through
SimpleUI's style resolver with an isolated font registry. Two-line
titles and overflow ellipses were checked at each size.

Both complete Lua and LuaJIT suites passed with the optional SQLite skips.
The dashboard and module suites passed again against the sealed runtime in
both interpreters. Source **6be7cf45dcd3345e6bddfea68080db82f8aa1341**,
private ZIP **0d2d004721e89784ea457233f6c3c03a0396688c9465eafea2277cc442e48055**.
Package validation passed. The Bigme was disconnected during this change.
Native before-and-after captures are in
`test-results/dashboard-header-type-20261111/`.

## 2026-11-11 — USB release review and screenshot set

The Bigme booted the verified private ZIP
**bf8946df5c9cd832c89e42b2a22399c3390bcacb57a58f3afad74222494d050c**
from source **70e9be85ed05dee0b44a994ce643ba687cbb4f2e** after all
2,000 installed hashes matched. The straight cover row, library, manga
series, alphabet jump, Next in series, ordinary search results, airy book
overview, classic Book details and local EPUB tag read were exercised on
the device. One early Manga dock tap needed a repeat during initial
library loading. Settled Library-to-Manga and Home-to-Manga after waking
both worked. The airy overview displays the active profile name “Books”
in the back control on this Swedish configuration.

The reader checks used separate EPUBs with syncing and statistics
temporarily disabled. A bottom tap opened the reader panel. Also reading
listed three fixture books, and Reading settings opened the native config
panel. Android sleep retired the reader sheet. The physical reader page
remained open and a new bottom tap reopened the sheet after wake.

All twelve original settings, history and recovery files were restored and
hash-verified with KOReader stopped. The final device is on Home with the
healthy candidate and **7a665991** as rollback. The crash log stayed at
14,785 bytes. The isolated installer check from published 1.1.0 passed
archive verification, activation, rollback and recovery. The new setup
default was covered by the isolated settings fixtures below.

Seven native screenshots at 1264×1680 are in
`test-results/release-adb-20261111/orbitui-skarmbilder.zip`. The reader
panel screenshot uses a synthetic book. Network integration and a fresh
physical installation were outside this review.

## 2026-11-11 — fresh setup defaults to Straight cover row

The first-run setup guide preselects Reading dashboard with Straight cover
row. Applying the draft enables the dashboard, makes it the first Home
page and saves the layout. The setup tests cover the first FileManager
prompt, the review, confirmation, cancellation, reopening pending setup
from settings, a saved Classic choice, selecting File browser, and the
upgrade and skipped states.

Source **70e9be85ed05dee0b44a994ce643ba687cbb4f2e**, private ZIP
**bf8946df5c9cd832c89e42b2a22399c3390bcacb57a58f3afad74222494d050c**.
The full Lua and LuaJIT suites passed with the optional SQLite skips.
Both setup suites also passed against the sealed runtime in each interpreter.
The runtime ZIP passed package validation. Fresh setup was tested with
isolated settings fixtures. Evidence is in
`test-results/dashboard-default-20261111/`.

## 2026-11-11 — lighter remaining-time label on Bigme

Straight cover row uses KOReader's synthesized bold on the regular face for
the estimate. On the Bigme the new label had about 12% less total ink in the
same screenshot region. The title and the rest of the dashboard matched the
previous rendering. The precise weight depends on KOReader's font renderer,
especially at small sizes with XText disabled.

The full Lua and LuaJIT gates passed with the optional SQLite skips. Both
dashboard test runs passed in the sealed runtime. The archive and all
2,000 installed files were verified. User settings, history and collections
matched across the restart apart from the permitted BookOrbit cache timestamp
refresh. The crash log stayed at 14,785 bytes.

Source **c73e1122db32989fbad56ede52e89b8965e54b37**, private ZIP
**7a665991f4da1503e96b92a1344bc1c46f8b16df66fd04e27a3b6de435a6d5fd**.
The slot is active with **8e3f4685** as rollback. Evidence is in
`test-results/dashboard-cover-time-weight-20261111/`.

## 2026-11-11 — straight cover row and shared book stacks on Bigme

The approved straight-row layout shows only percentages beneath the four
covers. The last-opened title uses up to two lines beneath the reading
estimate, opposite Silverfish. Want to read and Recently added sit in a
shared white card above Reading today and the goal. Each stack keeps its
source, book actions, arrow controls and swipe pagination.

The Bigme displayed four 225-pixel covers with three 96-pixel gaps. The
native layout menu switched to Straight cover row. The Recently added
arrows turned and restored its page while Want to read stayed unchanged.
Holding the first cover opened its book details. The dashboard matched after
restart. History and collections were byte-identical, and SimpleUI settings
differed only in the layout selection and BookOrbit's Want to Read cache
timestamp. The crash log stayed at 14,785 bytes.

Desktop KOReader widgets painted one-, two- and three-line title fixtures at
1232×1360, 480×540 and 800×480. The overlong fixture used an ellipsis. Full
Lua and LuaJIT gates passed with the optional SQLite skips. Both focused
dashboard suites passed against the sealed runtime in each interpreter.
Archive integrity, the unchanged API 1 inventory and all 2,000 Android file
hashes passed.

Source **d9754b1be90ec99f9b904074209ade1cb124fd00**, private ZIP
**8e3f4685468d2140ffe1bf53de2863ddfa7bb53a109a147b7384f5f188d41f60**.
The selected build is active with **17391840** as rollback. Public dist was
unchanged. Evidence is in `test-results/dashboard-cover-row-20261111/`.

## 2026-11-11 — staircase title wrapping and readable author

The current book can use two title lines. Longer titles end with an
ellipsis, and the larger primary-ink author line follows the measured
title. The layout reserves both lines and the author, including native
glyph overhang. The percentages share their previous vertical position.

Native desktop KOReader widgets rendered one-line, two-line and overlong
titles at 1232×1360, 480×540 and 800×480. All nine renders retained the
author and aligned percentages. Only the overlong fixture used an ellipsis.
The physical Bigme check used the actual current book and verified its
darker author, the slightly smaller covers and 110–111 pixel cover gaps.
Wallpaper, saved headings, layout, history, collections and the crash-log
size matched the pre-test state.

Final source **1786ba7f6ac4da57a7c36c08298cbcb86054491a**, private ZIP
**173918409355cb9a6e0394cfea3f56223ebeccfd22dad3501c02c7904fdd9fcd**.
The full Lua gate passed with the optional SQLite skips. The focused
dashboard suite passed against the sealed runtime in Lua and LuaJIT.
Archive integrity, 2,000 identical Android paths and all their hashes were
verified. The build is active with **b59355db** as rollback.
Evidence is in `test-results/dashboard-cover-author-20261111/`.

## 2026-11-11 — heading-free cover staircase on Bigme

The cover staircase skips the current and ongoing headings and uses their
space for taller covers. The dashboard editor hides the corresponding
heading controls in this layout. Checks cover the saved classic layout,
cover alignment, book gestures and missing heading text at four sizes.
Desktop KOReader widgets painted at 1232×1360, 480×540 and 800×480.

On the Bigme at 1264×1680, the four covers each gained 30 visible pixels in
width and the gaps measured 82, 83 and 83 pixels. Home and the dashboard
editor were checked over USB. Wallpaper, saved heading settings, layout,
history, collections and crash-log size matched the pre-test state.

Source **e44bf3fe0694eda1448950035b52e391abee5625**, private ZIP
**b59355dbebea33debfe801c57a02ab128631d91484dc61955a504657199ed340**.
The full Lua gate passed with the optional SQLite skips. Both focused
dashboard suites passed against the sealed runtime in Lua and LuaJIT.
Archive integrity, 2,000 identical Android paths and all their hashes were
verified. The build is active with **36c59799** as rollback.
Evidence is in `test-results/dashboard-cover-heading-20261111/`.

## 2026-11-11 — even cover staircase spacing on Bigme

The staircase distributes the gaps between cover edges, preserves the cover
sizes and reserves the last title column. Titles and book gestures follow
the new positions. Dashboard checks verify spacing, common bottom alignment,
and separate tap and hold actions at four sizes. Desktop KOReader widgets
painted at 1232×1360, 480×540 and 800×480.

On the Bigme at 1264×1680, the visible gaps changed from 142, 88 and 108
pixels to 112, 113 and 113 pixels. A long-press on the moved second cover
opened the correct book details and returned to Home. The dashboard and
wallpaper preferences, history, collections and crash-log size matched.

Source **5371c55ffce2df6026d8aee39aa28859c7d887e0**, private ZIP
**36c59799863e993874c5b5f69fad38dcadf7501e9e5305ba5a0cd4e8c320dabc**.
The full Lua gate passed with the optional SQLite skips. The focused
dashboard suite passed against the sealed runtime in Lua and LuaJIT.
Archive integrity and the same 2,000 Android paths and their hashes
were verified. The build is active with **7cb0b352** as rollback.
Evidence is in `test-results/dashboard-cover-spacing-20261111/`.

## 2026-11-11 — reading-goal source readability on Bigme

Reading-goal captions use larger type and primary ink in both dashboard
layouts. Dashboard checks verify the caption size, colour and card bounds.
Desktop KOReader widgets painted at 1232×1360, 480×540 and 800×480.

On the Bigme's cover staircase, the Hardcover caption is larger and darker
and the progress bar matches the before screenshot. The dashboard and
wallpaper preferences, history, collections and crash-log size matched.

Source **8ad5a4f7dd82f28025501fb44a31c8726dd0b29c**, private ZIP
**7cb0b352ead657a0066580fec6eecbbc49136b1c9a9bd46cd97e45f3bedb3f02**.
The full Lua gate passed with the optional SQLite skips, and the focused
dashboard suite passed against the sealed runtime in Lua and LuaJIT.
Archive integrity and the same 2,000 Android paths and their hashes
were verified. The build is active with **c69de3ef** as rollback.
Evidence is in `test-results/dashboard-hardcover-contrast-20261111/`.

## 2026-11-11 — dashboard date and footer readability on Bigme

The date and remaining time use larger bold text, and the Silverfish
statistics use larger regular text. All three use primary ink. The staircase
footer has extra height and retains right-aligned companion details. The
focused dashboard suite checks the label ink and placement at four sizes.
Desktop KOReader widgets painted at 1232×1360, 480×540 and 800×480.

On the Bigme at 1264×1680, before and after screenshots confirm stronger ink
for all three labels against the same wallpaper and the same staircase
layout. History, collections, wallpaper preferences and the crash-log size
matched the pre-test state.

Source **49905f570597354ca7c795c1f52930cb48f52af0**, private ZIP
**c69de3ef770117af7a96b636103101384bf0817435b626f0f09403c38909c10e**.
The full Lua gate passed with the optional SQLite skips. The focused suite
passed against the sealed runtime in Lua and LuaJIT.
Archive integrity, 2,000 identical installed paths and all Android file
hashes verified. The device remains on the healthy private slot with
**a2840fcf** as rollback. Evidence is in
`test-results/dashboard-contrast-20261111/`.

## 2026-11-11 — cover staircase with Reading today on Bigme

The separate dashboard layout preference retains the classic card
configuration. The new first page uses the current book and three distinct
ongoing books, their native cover and action handlers, optional Silverfish,
Reading today, the reading goal and the two existing book rows. Additional
cards retain dashboard pagination. Geometry and actions were exercised in
four sizes and the desktop KOReader widgets painted representative data at
1232×1360 and 480×540.

USB testing at 1264×1680 verified the cover staircase, time remaining, goal
and both book rows on one screen, opening Silverfish, opening the correct
book details by hold, paging New books and returning to the classic layout.
The first test showed 0 minutes after switching from a classic page with
the reading-time card disabled. The selector now rebuilds the data context,
and the final build showed the live 5 minutes immediately after switching
and again after a normal exit and restart. The classic configuration,
history and collections matched the pre-test copies.

Final source **f151c9b42d51de3a0fbea471b66cf662be47103b**, private ZIP
**a2840fcf966c7ff3460a9ca85ccf8f110d222aadd6923bf1cd901ebd602b7f60**.
Full Lua and LuaJIT gates passed with the optional SQLite skips. Four
focused suites passed against the sealed runtime in each interpreter.
Archive integrity, 2,000 identical installed paths and all Android file
hashes verified. The layout remains selected on the healthy private slot
with **49cc5423** as rollback. The crash log stayed at 14,785 bytes.
Device receipts are in `test-results/dashboard-cover-stairs-20261111/`.

## 2026-11-11 — unchecked sheet boxes on Bigme

Reproduced the report in the Silverfish card settings on **43a0b927**.
The empty white-text widget painted its own black background, even with no
checkmark. The shared sheet row now draws only the outline and light interior
when unchecked. KOReader widget raster tests verify both fills and the mark
at 1264×1680 and 480×640. Actual widget taps verify off/on/off with identical
geometry. The focused sealed settings, catalog and collection suites pass in
both interpreters. The full Lua and LuaJIT gates pass with the usual optional
SQLite skips.

Fixed source **3c1e3e19b15318f7f624ba6595fadb4f684bc108**, private ZIP
**49cc5423d97d4c21b0bf7e16f0c00aed17692fa5f79cc99396b56f40e8644f49**.
Verified the runtime projection and all 2,000 Android files. Opened the same
Silverfish settings on Bigme after cold start and compared the actual screen
pixels: the checked box kept its dark fill and light mark, the unchecked box
had a light interior and dark border. The heading and visibility choices were
left as found. History and collections remained byte-identical. The ordinary
startup refresh advanced the BookOrbit list's saved refresh timestamp.
The device remains on the healthy private slot, with **43a0b927** as rollback.
Evidence is in `test-results/checkbox-20261111/`.

## 2026-11-11 — unresponsive Also reading tab on Bigme

Observed the reported dead taps on **5f5fd74c**. Both the tab and close button
gave native feedback without acting. Android Back followed by a reopen loaded
seven books. The triggering event on that first real-book sheet was not
instrumented. Two isolated reproductions on the same hardware and old code
used a stale navigation generation and a passive native toast. Both reproduced
the ignored tab through a real ADB touch event.

Fixed source **1913ac4d412b90614c3ebc2fb0cd19a1e0877308**, private ZIP
**43a0b92790a080a201e977524dcfb29477cc0537031ca6ff2b0cb6ffae33b5a5**.
Actual Bigme touches verified recovery from the stale snapshot, all five
fixture results, paging, switching back, refreshing under a toast and closing
under both conditions. Tests retain the foreign-modal and stale-book guards.
Full Lua/LuaJIT gates, focused sealed reader suites with both saved native
sources, package projection and 2,000 Android hashes pass. Startup cleared
pending; rollback is **5f5fd74c**. The ten backed-up files, including original
preferences, history and rolling recovery copies, match byte for byte. The QA
bridge was removed from autoload, the fixture folder moved under cache, and
the crash-log size stayed unchanged. Local evidence is under
`test-results/ongoing-tab-20261111/`.

## 2026-11-11 — USB Bigme editing and navigation acceptance

The user requested physical testing. At 1264×1680 on the Bigme, the initial
**29a5c71a / af5fdc1b** slot passed staged collection add/remove and Save,
all four shelf editor sections and a persisted List selection on a test shelf.
The native index completed 90 isolated EPUBs, paused by touch at 20, and
paused again at 27 when the device slept. After waking, the primary action
resumed the same reread job to 90/90 with zero failures. Tag search opened
from a book overview and selected its result in the shelf. Ordinary search,
the reader bottom sheet, and its native Reading settings handoff worked on
fixture books. The Similar results showed three books and two grouped rows
on the tagged fixtures. Settings Navigation opened the native Bars page.

The physical Back key initially exposed Advanced SimpleUI settings from a
module category. **3be519f797b360b5dab43a4c95df185be237ec4a** makes the first
nested screen the native window's root when launched from an OrbitUI sheet.
The Android Back key and the on-screen chevron now return to the originating
sheet. Retested Home and BookOrbit category routes, the module catalog, card
size Back, and adding and removing a temporary Clock card with confirmation.
BookOrbit network refresh, plugin installation and AI execution were outside
these local checks. The existing shelf display subpicker still shows mixed
English and Swedish labels and a tight Automatic counter label on the Bigme.

The final private archive **5f5fd74c8fd6dd4bb481a042d7172cd5e46ed8c9ce01bdfe1e087ea1f7a82a52**
passed package/source projection and 2,000 Android path hashes before
activation. Both full Lua/LuaJIT gates passed, with the usual optional skips.
The slot started healthy and the original **56904a9a** remains rollback.
Six original preference, collection and history files were restored and
hash-verified with KOReader stopped. Four rolling `.old` files containing
fixture data were set to copies of those restored originals. The QA patch
was taken out of autoload, the test files and isolated tag cache were moved
out of the library, and the crash-log size stayed at 14,785 bytes. Local
evidence and receipts are under `test-results/device-editing-views-20261111/`.

## 2026-11-11 — collection, module picker, tag index and shelf editor

Local source **29a5c71a7ca0fc40a0378550455f0f5a0f21de05**, private archive
**af5fdc1b8b28e24b2b9883b517576ccbb8c035b076310d5ebd6817f92581c56f**.
The full gate passes under Lua and LuaJIT, with the three existing optional
KOReader/SQLite skips. Seven focused suites also pass under both interpreters
against the sealed runtime.
ZIP integrity, exact source projection, the 2000 installed files, the asset
set and unchanged public archive were verified.

KOReader desktop widgets rendered fixture data in Swedish at 1264×1680 and
320×240, and in English at 800×600. Interactions covered adding and removing
books as a draft and saving once, opening the catalog and category, resuming
the index with the D-pad and pausing it by touch, and visiting the four shelf
sections without writing preferences. On the short screen, the shelf actions
dialog also fits and remains reachable. The contact sheet, logs and private
archive are in local `test-results/editing-views-20261111/`. Physical Bigme
verification is pending.

## 2026-11-11 — ordinary book search

Local source **560735b6a6a64d5ef17299f660f064ce8842c001**, private archive
**51ac5d675d2b0e698a2448154b51eb1e9d3ead556d53c75594e09ed32dc716b8**.
The complete test gate and five focused search/tag suites with the sealed
runtime path pass under Lua and LuaJIT. ZIP integrity, exact source projection,
updater file count, asset set and public archive verified.

The desktop KOReader widget harness uses fixture results and rasterized
bundled icons. At 1264×1680 it verifies both entry and results layouts, with
additional narrow and landscape cases in Swedish and English. Native gestures
cover sort and scope selection, submitting edited text, opening Search
options and submitting back to the same sheet, long-press book details and
scoped series drilldown. Physical Bigme verification is pending. The render,
test logs and private archive are in local `test-results/book-search-20261111/`.

## 2026-11-11 — similar results, card settings and settings categories

Local source **b7a20cac70b1edb5b93cd1497d9984d8e4c98f0c**, private archive
**32e12a0df83550a2d0a2c4358dc135caa63e06b01559930759381c4a5218f10a**.
The complete test gate passes under Lua and LuaJIT, with the existing optional
skips. ZIP integrity, source projection, updater file count, unchanged asset
set and public archive verified. The seven focused settings/dashboard/tag
suites pass under both interpreters with the sealed runtime path supplied.

Rendered the approved layouts with KOReader widgets and fixture data at
1264×1680, with additional narrow, short and landscape cases in Swedish and
English. Desktop widget tests cover native tab taps, filter submission,
the search-details and tag-index entry point, result reveal, card toggling and
routing into the existing Bars settings.
The fixture rasterizes bundled SVGs separately on macOS. Physical Bigme
verification is pending. See local `test-results/modern-views-20261111/` for
the preview, render harness, archive and receipts.

## 2026-11-11 — current-book time and per-module headings on Bigme

User requests time left on both Currently Reading cards and explicitly
authorizes a private USB install. Standard Currently Reading already had the
native time item; its Home visibility preference was off. With KOReader exited
normally, back up settings/history and set only that flag to true. Silverfish
uses a shared file-matched native statistics snapshot, with no DB read in its
build/paint. Its optional bounded estimate keeps the progress and pet metrics.
The same native per-module heading preference now controls the dashboard
wrapper; the card editor exposes it directly and frees the heading inset.

Intermediate **cb6a0e1d / d0865e22** showed the time on the physical Silverfish
card; toggling its heading off/on worked. A temporary standard dashboard card
exposed a missing current-book context when the standalone module was disabled.
The final host supplies the first recent book in the child context and requests
native stats only when its visible items need them, without enabling or moving
the standalone module. Both complete gates and all 129 root suites per
interpreter against the sealed final archive passed. The 20 Silverfish and 24
dashboard-module cases include narrow layout, no/unmatched stats, independent
heading toggles and hosted-current fallback. Existing optional art/SQLite skips
are unchanged.

Final source **264c6ca3ab905136ac6c0c254d6f80841e7ad7c8**, private ZIP
**56904a9a424ea8be8d9d1172ddafee4d19e6f043e7883c36028af671437d32df**,
manifest **cd8f5f0dd32793523e01c32ceab594b13ff4ab8055717cdbcab4a4759c76f3d0**.
Package, exact projection, unchanged API1 inventory and all 2,000 staged
Android file hashes verified before selecting the slot. Final cold startup
reached pending=0 with public beta.2 **d7abac63** as previous. Both cards visibly
reported the same 2h 38m estimate. Remove the exact temporary dashboard card;
readback confirms original layout, heading preferences, statistics order and
style, with the requested time flag still enabled. History is byte-identical;
no book was opened. Device screenshots and final logs are in the private
current-cards evidence folder. No broader device acceptance, public package,
version, upstream pin, push or release change.

## 2026-11-11 — reader-panel visual correction and live time left

Eleven focused reader-sheet tests pass under Lua and LuaJIT. They cover the
outlined visual hierarchy; portrait/landscape/narrow/high-DPI EN/SV bounds;
retained native scrollbar width; current-book and native page-flow time-left
snapshot with no repeated work on rebuild; absent/disabled/unobserved/foreign/
nonfinite/broken statistics; explicit information disclosure and in-place
pause under a foreign modal; stale paging/buttons; and borrowed RAM covers.

The retained private native harness now uses actual KOReader IconWidget and
ImageWidget instead of blank icon stubs. Only its unavailable macOS SVG decoder
is replaced by offline Chrome rasterizations of the real repository SVGs.
Frame/Button/TextBox/FreeType/scroll/gesture/bitmap behavior is native. The time
formatter executes the actual extracted native Statistics:getTimeForPages
function and native datetime module, with fixture observations and no plugin
database initialization. Actual label bounds, bottom anchoring, gesture/page
dispatch and borrowed-cover lifetime pass at 1264x1680@2, 1680x1264@2,
1264x951@1.58, 320x480@1, 320x240@1 and 600x800@2.5, including missing-statistics
copy. Images use placeholder gray covers and fixture data, not a Bigme session.
Private evidence remains under test-results/reader-bottom-panel-20261110.
Both complete interpreter gates pass: 134 Python tests/four unchanged optional
art skips, 1,252 syntax files, 129 root suites, 588 Bookshelf suites/zero failures/
three usual SQLite exclusions and 13 SimpleUI files. A final one-pixel dense-DPI
tile-padding correction is followed by the stricter eleven-case focused repeat
and native geometry/gesture checks. All 129 root suites then pass against the
final sealed runtime under both interpreters. Package validation and exact
source projection pass: source **bba871746a14eeb9723e784aecccea5cb146191a**,
private ZIP **315ad8350436bc0ba0cb45b28bf3837e397eb5f6e0f08e32f69d69c5fff25176**,
manifest **fdc30fd7add06d284b7e784795021f70265896f1e1cdcc15298b370120ea12eb**.
Same 2,000 installed paths/1,999 payload entries, 35 embedded modules/414
identities; assets, bootstrap, version and source pins are unchanged. All 38
new blobs since the branch base pass the held-art check. Public dist is restored
byte-for-byte to **d7abac63**. Later receipt-only documentation is not a runtime
change. Final logs/audit/candidate are retained in the private evidence folder.
No physical acceptance, installation, public version/push/release or server
change is implied. Previous book-overview heading removal is preserved.

## 2026-11-11 — preview without description/tag headings

Working-tree visual experiment removes only the overview's two section titles.
The same four native viewport/gesture/scroll checks pass, as do the existing
seven overview tests under Lua and LuaJIT. Visually inspected `no-headings.png`
retains the source label and spacing. No new full gate, package, device change
or release is claimed for this cosmetic preview; the last sealed build follows.

## 2026-11-11 — revise the overview against the accepted sketch

User approves correcting the first native rendering's visual mismatch before
any beta. The same actual-widget harness renders the revised title/cover/read/
stars/facts/description/tag hierarchy at 1264x1680@2 SV, 1680x1264@2 EN,
320x240@1 SV and 600x800@2.5 SV. Normal and long-title fixtures pass actual label
bounds, full-screen/body geometry, native blank-area gestures and Read dispatch.
Scrolling to the bottom leaves the real Read button in the same visible place
in both header-fixed and short-screen layouts. Borrowed image lifetime passes.
The 1264x1680 PNG was visually checked against the original sketch; the image
is a local native-widget rendering with placeholder cover and fixture metadata.

Existing overview/controller tests pass after updating their native LineWidget
fixture. The actual native factory routes the personal stars to the personal
review source even when Hardcover reviews are present. Both complete Lua/LuaJIT
gates pass: 134 Python tests/four unchanged optional art skips, 1,252 syntax
files, 129 root suites, 588 Bookshelf suites/zero failures/three usual SQLite
exclusions and 13 SimpleUI files. The overview, shared native factory and
online/local tag suites also pass against the sealed archive in both interpreters.

Runtime source **f816d804**, private ZIP **cdf88a61**, manifest **4e61a0d3**.
Package validation and exact source projection pass with the unchanged 2,000
API1 installed paths, 1,999 manifest entries, 35 embedded modules and 414 module
identities. Assets/fonts/entrypoints/bootstrap/VERSION/source pins are unchanged,
and all 27 new implementation blobs since the branch base pass the held-art
check. Public dist remains **d7abac63**. Evidence uses the `revised-*` logs,
archive and rendering in the existing private book-overview evidence folder.
Later documentation receipts do not change the runtime. The device and public
beta.2 remain unchanged; the original physical acceptance gaps below still apply.

## 2026-11-11 — airy book overview, local development

Targeted `test_book_overview` covers twelve EN/SV viewport combinations, body
font size up to 40, retained scrollbar width, one cache-only tag lookup/metadata
build, borrowed/owned cover cleanup, tag tap/hold, stale revisions, native-tab
handoff, close/read ordering, sleep/rotation, preference opt-out and blank-area
gesture containment. Native blank-area tap/hold/swipe/multiswipe dispatch also
passes; button feedback explicitly points to the overview's cropping owner.
`test_shared_book_panel` exercises the actual native factory with/without the
host seam, explicit Information-tab selection and nonrecursive handoff.
Existing tag/search/controller suites remain regression gates.

Private `test-results/book-overview-20261111/render-native.lua` uses retained
actual KOReader native widgets, fonts, clipping and GestureRange, with fixture
book/tag data only. 1264x1680@2, 1680x1264@2, 320x240@1 and 600x800@2.5 render
and geometry/borrowed-cover/native-Read-event checks pass. The normal portrait
PNG was visually inspected and spacing adjusted to expose the two tag rows.
This is not a screenshot from the Bigme and the cover is a fixture placeholder.

Both complete `scripts/test.sh` runs pass with Lua and LuaJIT: 134 Python tests
(four unchanged optional source-art skips), 1,252 syntax files, 129 root suites,
588 Bookshelf suites/zero failures/three usual SQLite exclusions and 13 SimpleUI
files. The final targeted overview, native factory and 69 online/local-tag tests
also pass after the cache-prefill adjustment. The final gesture-guard runtime
is committed separately as **e54d132c**. Both 129-root suites pass again against
the final sealed archive (including all seven overview regressions).

Private same-version development ZIP **6e15d9f7**, manifest **a6ef107e**, contains
exactly the unchanged 2,000 API1 installed paths/1,999 manifest records,
35 exact-source embedded modules and 414 module identities. Archive syntax,
hash/size, exact source projection, held-art scan of all 15 new implementation
blobs and Gitleaks pass. Assets, fonts, entrypoints, bootstrap, VERSION and source
pins are unchanged. Public dist has been restored byte-for-byte to **d7abac63**;
no public asset is replaced. This is package validation, not a new-version OTA
upgrade or device acceptance claim. Later documentation-only receipts do not
change the candidate runtime.

No device has been changed. Physical touch/hold scrolling, real cover sources, large
metadata and tag sets, Home/shelf/reader return context, font/night/colour and
suspend/rotation still need acceptance before a public beta unless the user
explicitly accepts disclosed limitations. Existing beta.2 wake-test limitations
remain. No performance claim is made from desktop timing.

## 2026-11-10 — post-beta.2 upstream merge, no release

Source **105974ed** integrates Bookshelf f99a5bc4 (6.4.2) and SimpleUI a2b677bc
(3.0.3) with the separate adaptations documented in MERGE_LOG. Both complete
`scripts/test.sh` gates pass: 134 Python tests/four unchanged optional source-art
skips, 1,251 syntax files, 128 root suites, 588 Bookshelf suites/zero failures/
three usual SQLite exclusions, and 13 SimpleUI files. All 43 catalogs pass.
Both 128-root sealed repeats pass. New rapid colour-buffer, stale timer,
drop/requeue, owned/borrowed queue and incomplete connected-collection query
tests pass; extracted-source fixtures use the actual newly shared helpers.

Private same-version development ZIP **c9421fe1**, manifest **06a139c9**,
9,836,220 bytes / 29,224,187 expanded, has exactly the existing 2,000 API1
installed paths, 1,999 manifest records, 35 exact-source embedded helpers and
414 module identities. Every file matches the exact source projection and
manifest hash/size. Artwork/fonts/bootstrap/entrypoints/VERSION remain byte-
identical. All 157 outgoing implementation blobs, including unsquashed upstream
ancestry, pass held-art and secret-pattern checks; Gitleaks finds no leaks.
Final documentation-only commits require re-audit before the standing main push.

Actual public stable 1.1 and beta.1 installers pass native libarchive/SHA
validation, missing-module rejection, activation/restart/code rollback,
truncated recovery, external snapshot/restart/persistent rollback and safe
interrupted obsolete-file cleanup in isolated temporary installations.
Attempting the same-version private candidate through the public beta.2
installer correctly stops at "No newer version to install"; this is not a
beta.2 upgrade claim and no version check was bypassed. A future released
version needs its own beta.2 upgrade test. Public dist is restored byte-for-byte
to **d7abac63**, and no release asset is replaced.

No device/ADB, production server or real reading/sync data is accessed. Bigme
visual colour/night/wake behavior and latency gains remain unmeasured; retain
the earlier physical post-wake touch gap. Native full-page/build-ahead stays
deferred in the host. Aleph-inspired book-info sketches are discussion only,
not executable plugin changes. Evidence: ignored
`test-results/upstream-20261110-post-beta2/`.

## 2026-11-10 — beta.2 publication with disclosed physical wake gap

User requests publication after the completed recovery report explicitly states
that touch after sleep/wake is still unverified. Final frozen source **9caa3511**,
tag **v1.2.0-beta.2**, ZIP **d7abac63**, manifest **ef715f75**, published release
**440990827** at **22:26:05 UTC**. Public assets equal the reviewed draft bytes.
The only differences from physically exercised 64c61bac are README and four
documentation files; all executable/assets bytes are identical. The unresolved
physical test stays disclosed in both README and release notes. No device was
accessed or changed during publication; the earlier restored state remains the
last observed state, not a claim about subsequent user activity or startup.

Fresh complete suites pass in Lua and LuaJIT: 134 Python/four usual source-art
skips, 1,243 syntax files, 127 roots, 583 Bookshelf suites/zero failures/three
usual SQLite exclusions, 13 SimpleUI files. Both 127-root sealed-package repeats
and 43 catalogs pass. Eighteen real older installers pass offline, including
stable 1.1 and public beta.1. Exact source projection, unchanged 2,000 API1 paths,
art/bootstrap/pins and all 192 outgoing blobs/secret checks pass. All four exact
main/tag CI jobs (runs **42913635771 / 42913630361**) pass and their complete
payload bytes match the frozen ZIP. Native selector with anonymous public API
metadata selects preview beta.2 and stable 1.1.0. All 99 prior releases/173 remote
tag refs and both maintenance branches remain unchanged. Seventeen actual older
installers pass anonymous public-HTTPS discovery/download, native archive/hash
validation, restart, code rollback and recovery in isolated temporary installs;
this includes stable 1.1 and public beta.1. No production reader/server is used
for these upgrade tests. Evidence: test-results/preview12-beta2-20261110,
including installers-live.json and the individual live logs.

## 2026-11-10 — fresh physical ADB verification / beta.2 preparation

**Later publication authority:** after receiving the recovery report and the
explicit outstanding physical post-wake-input limitation, the user says
"Pusha betan". A new beta.2 prerelease is authorized with that known gap,
subject to all software/package/history/art/secret, exact CI, draft/public and
older-installer gates. Do not turn incomplete physical observations into a
passing result. No further device changes or wireless sleep tests are needed
for publication. Final frozen/public receipts follow separately.

**Recovery completed after reconnect, publication still withheld:** KOReader
was confirmed fully closed. The fresh before.tgz SHA was revalidated and a new
small after.tgz captured preferences/statistics before any restoration. SQLite
quick_check passes; all 193 non-fixture book rows and 25,875 page-stat rows match
the fresh pre-session database exactly. No statistics DB was restored. All five
original files (settings.reader.lua, history.lua, settings/simpleui/sui_settings.lua,
settings/bookshelf.lua and settings/koassistant_settings.lua) were restored and
verified byte-for-byte. This restores the user's original plugin/sync preferences.
The exact owned QA guard was moved outside patches autoload to the isolated test
directory; no queued command.lua/command.next remains. Isolated test EPUBs,
sidecars and test-only statistics remain; no real books or version slots deleted.

All 2,000 retained accepted b0dffacc runtime/manifest-file hashes and the original
root entrypoints/bootstrap were verified before code selection. While closed,
the unchanged bootstrap's own state serializer prepared current=b0dffacc,
previous=64c61bac, pending=1; Android staging/readback/atomic rename selected it.
No boot marker remains. Pending is deliberately for the next normal native
startup to confirm, not a claim of a new observed boot after restoration.
KOReader remains closed, physical resolution is 1264x1680 with no override, and
both accepted/candidate slots plus every other existing slot are preserved.
Private restore-receipt.json, accepted-recovery-inventory.log and
recovery-complete.json record the completed checks. The helper tolerates SQLite's
normal removal of optional WAL/SHM on clean shutdown. A local serializer CLI
argument mistake stopped before any device activation write; the file-based
invocation then passed. No more wireless sleep tests. Remaining physical wake/
input acceptance needs a stable connection, ideally USB. No push/tag/release.

**Earlier checkpoint (before recovery):** frozen beta.2 source **0e2ed636**,
ZIP **64c61bac5d34ea762c7bc749be1c8ceebeca061664be4084f01f0f228669c09b**,
manifest **38176bbc**, 29,079,526 expanded bytes, same exact 2,000 API1 paths.
Both complete Lua/LuaJIT gates pass: 134 Python/four existing source-art skips,
1,243 syntax files, 127 root suites, 583 Bookshelf suites/zero failures/three
usual SQLite exclusions, 13 SimpleUI files and 43 catalogs. Both 127-root sealed
repeats and fourteen whole-native-config cases per interpreter pass. Real native
widget/font/BB checks now include the retained scrollbar width and fractional
scaling, with no horizontal bar. Eighteen actual older installers, including
public stable 1.1 and beta.1, pass offline in temporary local installs. Exact
source/path/art/bootstrap/pin audit and 179 outgoing blobs/secret scan pass.

All 1,999 beta.2 manifest files were SHA-verified on Bigme. Its activation record
was read back healthy, current **64c61bac**, previous **b0dffacc**, pending=0.
All six physical tool routes pass again. Actual controlled 1264x951 Android
viewport checks verify vertical-only scroll, zero horizontal offset, scrolling
to Reading settings and a physical tap opening native ConfigDialog. System
resolution reset is verified byte-for-byte, then an explicit native portrait
request restores the 1264x1680 app surface. Android's delayed landscape Activity
request had initially retained a letterboxed surface after resolution reset;
that was a test-driver restoration issue, not a claimed passing first attempt.
The independent updater UI fixture passes physical notes/primary/progress/
Cancel/Later actions; it performs no real download or activation. These are UI
fixtures, not a certificate for real network downloads or AI generation.

**Do not publish yet.** Wireless ADB has twice stopped accepting its old port
during the suspend/resume work. Suspend retires the sheet and native resume is
observed after bringing the Activity forward. A direct diagnostic callback
opens the sheet, but physical post-wake input is not reliably verified before
the connection disappears. Do not infer a UI regression or a passing wake test
from that. Some exploratory diagnostic commands overlapped a polling reader;
those ambiguous observations are excluded from acceptance. The controlled
physical tool/compact/updater scripts and complete gates above ran serially.
Retest wake/input with a stable connection, ideally USB, before declaring the
conditional publication gate green. No push, tag, draft or public release.

**Recovery still required at this checkpoint:** user has been asked for the
current ADB port and a closed KOReader. Temporary sync/Silverfish disables,
fixture history/preferences and the fixture-only opening guard remain active;
do not claim restoration. Fresh before.tgz remains the sole authority, never
the earlier morning/wireless backups. Private restore.py first backs up current
state and compares non-fixture statistics without rolling the DB back, then
can restore the five fresh preference/history files and move the owned QA patch
out of autoload. Reread active state/slots before any code selection. If stopping
without final acceptance, return to the retained previously accepted b0dffacc
code, preserve both snapshots and current reading data, and record restoration
receipts before handing back the device. Neither X-Ray nor AI requests occurred.

User authorizes testing through ADB and publication only after passing checks.
Fresh closed-app backup validated (2,433 safe regular-file/directory entries;
SHA256 7a5f36be324b505d1f340332c47b1bbb75d4e4f9836894dd57778d35fb6c07f1).
Private evidence/backups: test-results/device-reader-bottom-20261110/session.LZ5U1q.
Only seven new uniquely named test EPUBs may be opened by the temporary safety
guard. Automatic sync/update plugins and Silverfish are temporarily disabled;
KOAssistant stays active with fixture auto-X-Ray off. No X-Ray installation,
credential setup, AI generation or production sync operation.

Initial frozen 15a4c642 slot passes all 1,999 on-device manifest SHA checks and
starts healthy. Actual ADB touch/swipe reaches the native sheet, not fallback;
default-on does not write a preference. Native Reading settings opens without
recursion. Physical settings checkbox immediately switches to native and back;
Auto selects actual KOAssistant, whose native scope/cache chooser opens without
execution. Forced missing X-Ray is disabled and Hide removes its row. All six
native tool destinations open, six other fixture books appear over two pages,
and native ask-before-open cancellation/commit preserve the expected reader.
Library follows the native close/FileManager route. Screenshots and private
command receipts distinguish actual events from diagnostics.

The Bigme asynchronously letterboxes a landscape Activity to 1264x951 while
reporting display rotation zero. The actual shorter surface exposes horizontal
overflow because a fresh scale(18) is not the native class's retained
3*scale(6). Fix a762aa87 reserves getScrollbarWidth() in both panels and adds
rounded/stale-scale regression cases. This is a reproduced finding, not a
passing final candidate: corrected sealed package, physical scroll/touch,
wake, updater UI, restoration and final publication gates are still pending.

## 2026-11-10 — default bottom entry and native Reading settings

User explicitly approves default-on bottom entry, a disable switch and a
Reading settings… escape to KOReader's original config dialog. This supersedes
the prior optional/default-off suggestion. Local implementation only; no
device install/test, push/publication, native/component import, pin/watch,
version, public dist or server change. No X-Ray installation.

New routing suite has twelve cases: default on/no write, unchanged native
config/keyboard entry, tap/swipe/north activation rules, exact native callable
arguments/return arity when off, immediate re-enable, nonrecursive config
escape, idempotent ReaderReady, rotation/sleep/resume, foreign modal/parked/
replaced reader/document/settings/config/file, raw/inherited method cleanup,
later wrapper preservation, renderer-failure fallback, one-shot guarded
hinting restoration and the explicit single-key switch. Entrypoint verifies
lazy attachment and real host teardown. Existing 23-case reader suite now
includes config as an allowed native action; native geometry/settings tests
include the new row and immediately refreshed opt-out/AI radio controls.

Optional whole-ReaderConfig supplement uses the actual retained v2026.07.1 APK
source (full method bodies, not copied implementations): all six unchanged
native touch-zone closures route tap and north pan to OrbitUI, disabling goes
back to native ConfigDialog, direct onShowConfigMenu is nonrecursive, and
DisableHinting/HandledAsSwipe/RestoreHinting plus last-panel persistence are
retained. UI/ConfigDialog/Device/Event are stubbed at the native boundary;
this is not end-to-end physical gesture delivery. Two supplements yield
fourteen cases total per interpreter. The actual native sheet/font/BB/Button/
GestureRange software harness from the prior receipt adds the new row, and
checks five size/density layouts, fixed Close and visible config/tool dispatch,
plus borrowed bitmap cleanup with the native legacy scaler. Icon SVG rasters,
XText/MuPDF, e-ink/night/RGB, actual sleep/rotation/input/plugin interaction and
external progress sync still require physical acceptance on Bigme.

**Frozen gates:** source **e96e6abf4b050c34a42c5b8dd89cc62204b648ef** passes
both sequential complete `scripts/test.sh` runs, Lua and LuaJIT: 134 Python
tests/four existing source-art skips, 1,243 syntax files, all 127 root suites,
583 Bookshelf suites/zero failures/three usual SQLite exclusions and 13 SimpleUI
files. All 43 catalogs and 349 static settings phrases pass. All 127 roots
repeat against the extracted sealed runtime under both interpreters; the
whole native-config supplement passes fourteen cases per interpreter. No new
exclusion. Actual routing/renderer behavior still requires physical acceptance.

**Private package:** `test-results/reader-bottom-default-20261110/candidate.zip`,
SHA-256 **15a4c642308a8bbeacd5eae565a960b326f20848aa370937fb6f69e6001ce52a**,
9,784,560 bytes, expanded 29,069,744; manifest **b2c0040c**. ZIP, native archive
checker, exact source projection and complete manifest/size/SHA checks pass.
Same 2,000 API1 files, 33 embedded helpers/412 identities; original bootstrap,
public paths, VERSION, pins/artwork and public dist **25f988ce** unchanged.
All 163 outgoing blobs through frozen source pass the held-art SHA audit.
This is a private same-labelled beta.1 build, not permission to replace the
public asset or an end-to-end OTA transaction test. The earlier **94143f86**
package remains a distinct predecessor and is not silently rebuilt. A later
documentation-only receipt commit does not rebuild these frozen bytes.

Private evidence: `test-results/reader-bottom-default-20261110/`, including
`final-lua.log`, `final-luajit.log`, `sealed-*.log`, `native-routing-*.log`,
`render-native.lua`, native PGM/PNG fixture output, `audit.json` and ZIP test.

## 2026-11-10 — local reader bottom panel and optional X-Ray integrations

User approves the bottom-panel prototype, both optional providers and a setting
with Automatic/X-Ray/KOAssistant/Hide. Automatic prefers active standalone
X-Ray, then KOAssistant; neither hides the row. **Do not install X-Ray on the
Bigme.** No device install/test, publication, version, pin/watch/upstream or
server operation is part of this local implementation. The earlier accepted
device candidate and public dist remain unchanged.

New root coverage: eight reader-AI policy cases and six sheet cases, plus one
settings discovery/radio-refresh case and two controller handoff/native-Library
cases (23 reader-controller cases total). Tests cover automatic/forced/missing/
disabled/foreign-reader providers, callable HandlerSandbox methods, no eager
plugin load/preference write/model call, protected KOAssistant cache action,
stale reader/file/provider callbacks, live native handoff, modal retirement,
four-book paging without rescans, borrowed-cache ownership/no upscale, fixed
pause label and SV/EN layouts. Selected tabs are enabled black/white, not gray
disabled controls. Existing native opener/ask-before-open/profile/return/sync
owners are retained rather than simulated as new business logic.

**Native supplement:** original standalone X-Ray showFullXRayMenu from commit
0d8865a8185aaa74d649951f8f80090d01431529 and KOAssistant 0.24.1/c014efe9
showCacheActionPopup execute locally at their native navigation boundaries.
X-Ray chooses its reader/standalone menu; KOAssistant takes the native X-Ray
scope branch with or without a cache entry, without invoking execution.
This does not load either complete plugin or test an AI account/request.

The retained v2026.07.1 APK widget tree, FreeType/Noto, RenderText, BlitBuffer,
native Button/GestureRange/Event dispatch render the actual sheet at
1264×1680@2, 1680×1264@2, 320×480@1, 320×240@1 and 600×800@2.5.
Geometry checks caught native plain-button wrapping and rich-label height
differences; final labels stay in their buttons, sheets stay on-screen and
short bodies reserve a vertical scrollbar, with fixed tabs/close/footer.
Native rich-row taps, optional-AI handoff tap and stale pagination callbacks
are replayed where fully visible; fixed Close dispatch is tested at every
size. Native ImageWidget additionally paints/scales/frees a borrowed large or
too-small fixture bitmap without freeing the cache's memory. This uses the
native legacy scaler, not untested MuPDF scaling. Basic platform/font-cache/
Unicode service boundaries remain stubbed, legacy text shaping is used, and
SVG icon rasters are not part of this local harness. Native illustrations use
fixture text/bitmaps, not private books or a real device screenshot.

**Frozen gates:** source **4457d52a76dfea76f3e30fee7cd7d7cb102dc1de** passes
both complete `scripts/test.sh` runs, sequentially, Lua and LuaJIT: 134 Python
tests/four existing source-art skips, 1,242 syntax files, all 126 root suites,
583 Bookshelf suites/zero failures/three usual SQLite exclusions and 13 SimpleUI
files. All 43 catalogs and 349 static settings phrases pass. All 126 roots
repeat under both interpreters against the extracted sealed runtime. The
minimum/current native controller supplements pass 27 cases per version and
interpreter. No new test exclusion or bypass is introduced.

**Private package:** `test-results/reader-bottom-panel-20261110/candidate.zip`,
SHA-256 **94143f86b72ad36d9d77ad7b0515f5eba8c4d7d27f3c0b946618bad787927f2c**,
9,779,636 bytes, expanded 29,052,673; manifest **8df3a26b**. The native runtime
archive checker, complete ZIP/manifest hashes and source-exact projection
(existing PO location-comment transform only) pass. Same 2,000 API1 files,
33 embedded helpers and 412 identities; public path set, bootstrap, VERSION,
source pins/artwork and public dist **25f988ce** are unchanged. All 146 outgoing
blobs through the frozen source pass the held-art SHA audit. No new native OTA
transaction is tested for this sheet-only change; the prior updater receipt
is separate. This same-labelled private beta.1 package must not replace the
public release. A later documentation-only receipt commit does not rebuild or
change these frozen package bytes.

Private evidence: `test-results/reader-bottom-panel-20261110/`, particularly
`final-lua.log`, `final-luajit.log`, `sealed-lua.log`, `sealed-luajit.log`,
`native-controller-*.log`, `render-native.lua`, `test-provider-contracts.lua`
and `audit.json`.
No claim of physical Bigme touch/e-ink/RGB/night/sleep/rotation/memory-pressure,
default MuPDF cover scaling, complete provider startup/authentication, actual
generation/spoiler behavior or BookOrbit/Hardcover sync acceptance is made.

## 2026-11-10 — local BookOrbit-inspired updater panel

User approved the visual prototype and local implementation after emphasizing
the panel's appearance, not only combining dialogs. No publication, version
bump, upstream merge or device installation is authorized/performed here.
Independent host implementation, idea reference BookOrbit main **022f9d10**;
no source/assets/dependency import. Existing settings/rollback menu and initial
checking message remain; the available-to-restart transaction uses the new panel.

Frozen source **4a7b8d08b1c2371d38a6c850031b1ac8c7b45f1e** includes 36fad29e
and the native modal gesture-registration correction 4a7b8d08. Two new suites
cover 14 panel/controller and six progress/release-note cases, under Lua and
LuaJIT. The HTTP suite has nine cases, including actual written-byte callbacks
and callback/size-limit failure isolation. Native Trapper/TrapWidget supplement
has seven cases under both interpreters: quiet tap/hold/swipe/pan-release resend,
visible cancellation, and reuse of an already-shown panel with explicit cancel,
child termination/FD reaping, one callback and no replay to a book underneath.
Process/FD primitives are simulated in that supplement; native coroutine/input
ownership is not replaced by a test implementation.
Controller tests reject stale buttons/polls, double install, pre-launch cancel,
late success after cancel/suspend/close, and changed active-selection ownership.
Failure can retry; activation and restart remain separately deferred/explicit.

**Frozen desktop gates:** both final `scripts/test.sh` runs pass, Lua and
LuaJIT: 134 Python tests/four existing source-art skips, 1,240 syntax files,
all 124 root suites, 583 Bookshelf suites/zero failures/three usual SQLite
exclusions and 13 SimpleUI files. The final sealed package repeats all 124
roots under both interpreters with its root configured. All 43 catalogs pass.
No new exclusion is introduced. Earlier exploratory runs are not the frozen
receipt; final logs are `frozen-lua.log` and `frozen-luajit.log` in the private
evidence directory below.

**Native raster/input boundary:** the unmodified v2026.07.1 APK widget tree,
FreeType/Noto metrics, RenderText, BlitBuffer and GestureRange/Event dispatcher
run locally with device/process/UI scheduling, font enumeration/cache and basic
Unicode-service stubs. Legacy text shaping is used, not XText. Software renders
were inspected at 1264×1680 for available/downloading/verifying/installed/failed,
plus landscape/narrow/high-density layouts. Synthetic native button dispatch
passes at 1264×1680@2, 1680×1264@2, 320×480@1, 320×240@1 and 600×800@2.5.
It caught and corrected the extra nesting in the modal tap-range registration;
the root regression now asserts the native direct-entry shape. Raster review
also corrected TextBox background patches and rectangular preselect inversion:
the primary button is genuinely rounded black with white text. Short bodies
reserve the native vertical scrollbar, expose the cropping owner and retain
fixed visible actions without an unnecessary horizontal scrollbar. Unit
geometry/expanded-notes cases cover SV/EN and the same size matrix. Backdrop
copy is limited to one, at most 16 MiB conservatively, and freed on close/rotate.
This is **not** physical Bigme touch/e-ink/RGB/night/sleep/rotation acceptance or
an end-to-end network OTA on a real device. Existing b0dffacc device state stays
unchanged, and prior feature acceptance does not certify this new UI.

**Private package:** `test-results/update-panel-20261110/final-candidate.zip`,
SHA-256 **1ce9831711eb800ca17f636ff4a6882bfd84182451b28eaee8a47002bda50aaa**,
9,767,127 bytes, expanded 29,012,788; manifest **34223f77**. Same 2,000 API1
files, 33 embedded helpers/412 identities, source-exact projection with only
the approved PO location-comment transform. Public path set, bootstrap,
VERSION, sources/pins/artwork and public dist **25f988ce** are unchanged.
Native SHA/archive/real-filesystem smoke passes with real starting packages
1.1.0 and Beta 12: upgrade/activation/restart/rollback, truncated download,
external snapshot verification and interrupted obsolete-runtime cleanup retain
their guards. The 131 outgoing blobs through frozen source pass the held-art
SHA audit; redacted Gitleaks finds no leak in 23 outgoing commits. The private
same-labelled beta.1 ZIP must never replace the public release. This receipt
is documentation-only and does not alter/rebuild the frozen package bytes.

## 2026-11-10 — Bigme Aleph-feature verification and two local corrections

User-authorized USB/wireless device testing, isolated EPUBs and temporary sync
pause; retain the candidate only if checks pass. After the safe USB pause,
KOReader was explicitly exited and a new wireless-session backup became the
restore authority. The user separately approved locally fixing/retesting the
overlapping similarity heading and Next-in-series pause; no push/publication.

Frozen runtime **28115129a7f01ee65392d8aab57d94ccc2ec15f3** contains commits
73c7fc03, db18494e and 28115129. The actual native modal TextWidget is bounded
after tabs/optional Close width is known; a LeftContainer alone does not clip it.
Next preparation starts from mounted visible paint, not build behind a menu.
The native post-open correction frees a loading card immediately before its
same-turn replacement build: ownership may transfer only with the same owner,
navigation/page/dashboard identity. Disposed leases fail liveness immediately;
without replacement, deferred retirement stops work. Private previews cannot
replace/stop the live lease. Four new title-bound cases and three additional
Next cases cover these findings (19 Next cases total). No upstream pins change.

**Desktop gates:** both full `scripts/test.sh` runs (Lua and LuaJIT) pass: 134
Python tests/four existing source-art skips, 1,238 syntax files, all 122 root
suites, 583 Bookshelf suites/zero failures/three usual SQLite exclusions and
13 SimpleUI files. All 43 catalogs pass. Both interpreters repeat all 122 roots
with the sealed final package root configured. Retained minimum/current native
panel/pins supplements pass 25/29; forecast passes 22 ordinary cases across
UTC/Stockholm and both interpreters, 24 with real SQLite/native schemas under
LuaJIT. Real index/series/EPUB-input supplements pass 10/29/55. No new skip.

**Bigme HiBreak, Android 14 / KOReader v2026.07.1, 1264×1680:**

- Similarity result heading visibly ellipsizes before native tabs. Actual tab
  taps return three ranked fixture volumes or one two-volume series plus a
  standalone; origin book/series is excluded. Missing cached tags are explained
  rather than triggering extraction or pretending completeness.
- Next reaches ready on initial paint and after reader return. Actual native
  long-press > Items > Refresh leaves work idle while covered, then completes
  when closed; the card no longer sticks paused on native post-open rebuild.
- Page/text/image references created through the original device session
  persist over full restart/candidate changes. Native page preview keeps page
  6 unchanged; explicit jump moves 6→1. Native TOC/bookmarks/search/book-info/
  goto dialogs open. The settled Also reading button really switches Garden
  to Lantern at saved page 6, rather than merely displaying the list.
- Forecast reads two real books without opening them in ReaderUI; mounted
  Nattsäsong card reports ~2h43 remaining / approximate November 21 after
  explicit retry of the changed-data guard. The fixture reports insufficient
  data. Guard/retry feedback is intentional, not a promised immediate estimate.
- Short Android sleep/wake recovers native Home; ready snapshots remain and
  reopening the test Home/refreshing Next works. Long sleep, rotation, memory
  pressure, all theme/font combinations and optional external-sync paths are
  not certified by this session. No real book was opened in ReaderUI.

**Measured performance boundary:** on the real 237-series dataset, five warm
native-query calls in each arm have identical returned names. Optimized median
is **0.987 ms**, zero table.sort calls; control **9.897 ms**, 238 sorts/2,829 rows.
The ~6.7-second cold metadata preparation is not an improvement claim. Whole
Manga request/tap-to-first-*software*-paint A/B/A medians after cold reads are
400 / 282 / 304 ms; respective cold values 7,451 / 1,441 / 1,588 ms. Warmup and
device variability prevent claiming faster whole Library/Manga opening. This
does not measure physical e-ink settling, battery use or long-run RSS.

**Private package:** SHA-256
**b0dffacc210a40c718c457851063745bc8d034516d41eb517dfa942d49eaa4f8**,
9,754,829 bytes, expanded 28,972,973; manifest **15f54a8c**, same 2,000 API1
files/33 helpers/412 identities and original bootstrap. All manifest entries
match the frozen source projection; only the home-shelves adapter and native
modal change at runtime from 064053a4 (plus three previously committed docs).
All 1,999 payload hashes were checked in an inactive device slot before
activation. Held-art check over 115 outgoing blobs and redacted Gitleaks over
20 commits pass. Public dist remains **25f988ce**; VERSION, stable/preview,
artwork, upstream/watch pins and server stay unchanged. Never substitute this
same-labelled private beta.1 package for the public asset.

**Final cleanup:** final b0dffacc slot is healthy/pending=0, public 25f988ce is
previous. Root settings, history, Bookshelf and SimpleUI settings match the
fresh wireless backup byte-for-byte, including original sync/start settings;
test profiles/layouts are no longer configured. All **193** non-fixture book
rows and **25,874** non-fixture page-stat rows are exactly unchanged in the
closed databases; no reading DB rollback was used. Isolated fixture EPUBs,
sidecars/pin images and test-only statistics remain for reproduction. KOReader
is closed; unique diagnostic patch moved outside autoload, no boot marker.
Before/after archives remain private and include credentials: do not publish.

Evidence: ignored `test-results/bigme-aleph-20261110/`, especially
`wireless-resume/{final-full-lua,final-full-luajit,final-sealed}.log`,
`source-audit-final.json`, `gitleaks-final.log`, `statistics-comparison.json`,
`device-events-final.log`, screenshots and fresh before/after archives. Earlier
064053a4/0a1f14cf trials are diagnostic failures, not the accepted final bytes.
Receipt-only documentation follows the frozen runtime; no release authorized.

## 2026-11-10 — local series order and browse sort maintenance

Approved first performance stage, branch `performance/series-order-20261110`,
base **3dce4cc54**; all five local feature stages and previous review notes are
retained. Only host sort/query integration and one optional native group-token
argument change at runtime. No new installed paths/helpers/identities, source
pin/version/public asset, persistent cache/settings, device/server/watch change.

`test_shelf_sort` has 24 cases: existing Moberg/decimal/reverse/block/author/
natural/article/letter/scope/flag/real-readout contracts, zero warm sort work,
separate caller keys, source/filter/input-order/generation/settings/collation
identity (not blanket cursor-write generations), dynamic/missing-identity
fallbacks, four-entry and aggregate 8,192-member bounds, oversize refusal,
TTL/backwards clock, weak source retention,
error retry, 235-series/3,341-volume cold/warm work counts, real Query with a
stubbed producer and registered/group/date/metadata-replacement fallbacks.
Both interpreters pass. The large fixture counts 236 sort calls cold, zero on
each of two warm reads; it is not a Bigme timing or whole-application benchmark.

`test_library_performance` now has 10 cases, retaining shared text derivation
and label safeguards. Two additions load the entire native repository with its
real source/cache/filter/sort/light-map/readout/hydration code and primitive
filesystem, persistence, sidecar and BIM fixtures. Native flat browse counts
one cold Engine sort and zero warm; bookcase defers the flat pass, source scope
does not widen, local status filters reflect a subsequent native invalidation.
Native series page flips do no new sorts; progress generation, new group
identity and metadata refresh retire prepared keys, and another scope stays
empty. The actual native `_persistNavState` method executes its four deferred
setting saves per page; they do not expire the order, while native collation
signature changes still do. No cover buffer is retained. The changed shelf-sort
test honors the
sealed-root environment for both host modules and native readout source.

Before marking locally ready: both full scripts/43 catalogs, frozen private
API1 package with unchanged exact 2,000 paths and 33/412 helpers/identities,
root matrix with sealed root configured, retained minimum/current reader-panel/
pin/forecast/real-SQLite/index/series/native EPUB-input supplements, exact source
projection, held-art/history and redacted-secret audit. Receipt follows under
ignored series-order-20261110. Private beta.1-labelled verification bytes must
never replace the public beta.1 ZIP; public dist must remain **25f988ce**.

Physical Bigme gates: compare cold/warm Library/Manga opening and page changes
at 3,000+ EPUBs; mixed series/standalone/filter/hide-single behavior, letter
jumps, author/title/reverse/date sorting, profile switching and metadata/status
edits, sleep/rotation/reader return and memory pressure. Existing custom covers,
ornaments/dock and BookOrbit/Hardcover owners must remain intact. No device
speedup, physical acceptance or publication is inferred from desktop counts.

**Frozen local receipt:** source **771119c5d608c8ca927e1591ff15553ba4b3ff81**
(initial 831e81e1 plus native cursor-save correction) passes both full scripts:
134 Python tests/four pre-existing source-art skips, 1,237 syntax files,
all 121 root suites, 583 Bookshelf suites/zero failures/three usual native
SQLite exclusions and 13 SimpleUI files. All 43 catalogs pass; no new exclusion.
All 121 roots repeat with the sealed root configured in Lua/LuaJIT, including
24 shelf-sort/10 library-performance cases against the sealed host and actual
native repository/readout/nav-persistence code. Retained panel/pin supplements
pass 25/29 in both interpreters and minimum/current baselines; forecast passes
22 ordinary cases in both interpreters and UTC/Stockholm, 24 with real SQLite
and each native schema; index/series/native EPUB-input supplements pass 10/29/55.

Private verification ZIP SHA-256
**064053a48563e292b13c4718fb23bcfd93cdf7886120b3f7bda0f26aa4e5ebee**,
9,753,270 bytes, expanded 28,967,347; manifest **d86239ae**, API1/exact same
2,000 paths, unchanged 33 embedded helpers/412 canonical module identities.
Every manifest byte matches frozen source projection; exactly eight intended
installed paths change from 3dce4cc54 and two excluded tests. Source audit checks
103 outgoing frozen blobs with no held artwork; redacted Gitleaks finds no
secrets. Public dist remains **25f988ce**; VERSION/pins/bootstrap/art/stable/
preview/device/server/watch state stay fixed. Following receipt changes docs
only, not frozen ZIP bytes. Full/native limits and physical gates above remain.

Evidence: final-full-{lua,luajit}.log, sealed.log, translations.log,
source-audit-final.json and gitleaks-final.log under series-order-20261110.
One concurrent full-suite attempt hit the existing Python artwork builder's
shared-file race (empty-file digest during the other builder's write). It is
retained as parallel-collision-full-luajit.log; rerunning after the other
Python phase completed passes all 134 cases. No suppression/baseline/test or
artwork change was made for this collision; the final worktree is clean.

## 2026-11-10 — local finish forecast

Approved Aleph-list point 5, branch `feature/finish-forecast-20261110`, base
**979f19009**, retaining the four unpublished local features. Existing adapter/
model paths only; no component/pin/version/public asset/device/server/watch
change or new installed identity/path. The API1 inventory remains at 2,000.

`test_finish_forecast` has 22 ordinary cases: book-specific fourteen-calendar-
day pace including inactive days, no partial today/future/old samples, DST and
year rollover, pagination separation with retained daily time, sample and
active-day thresholds, repeat/idle caps, malformed/nonfinite values, no date
for missing/unread/paused/finished/large-horizon/over-limit data; lazy/default-
OFF registration and no-write placements, zero forecast reads in build/height/
preview, one deferred RO handle/close and warm reuse, sync/unsafe/large/missing/
changed-file/injected-checksum/pagination errors, explicit retry, no remote
worker, old-job/window/free and preview isolation, modal/parked/hidden/target/
page/navigation retirement, sleep/rotation/teardown without waking autoretry,
native close/metadata and DB/sidecar/expiry/day invalidation, real dashboard
proxy ownership, tiny/high-DPI bounded SV/EN text with no double font scale,
eight-state eviction, completed snapshot reuse after sleep/rotation, and
unexpected provider failure settling out of Loading. Explicit refresh behind
native SUI settings waits for uncovered paint and only enqueues once; native
paint arguments/returns survive, and paused work does not silently retry.
Host coverage separately checks failure isolation from Next/component/aliases.

Two optional real SQLite cases use actual native createDB/schema statements
from minimum v2025.08 peeled **c00df15aeee73b4fdb0475d26fd3fa3c315f3f8f** and
reviewed current **01ccbd790d6269301ad523e75c45f62d022a6d7b** statistics sources.
They check checksum/other-book/today exclusion, exact expected estimate, unchanged
DB bytes and real RO write refusal; query plan must use the native time index,
and pagination/stale checksum/4,097-event sentinel cannot return partial dates.
That is 24 forecast cases per baseline under LuaJIT. Run ordinary tests in both
interpreters and Stockholm/UTC; native tests use Stockholm to exercise DST.
Filesystem/sidecar payloads, font metrics, widgets and event loop remain stubs,
not a device or fully emulated KOReader. Source contract review caught native
page_stat's pagination expansion and Font:getFace's built-in scaling; neither
is duplicated or bypassed. The SQLite lock timeout is not a CPU time limit.

Before marking locally ready: both complete scripts/43 catalogs, all 121 roots
in Lua/LuaJIT from a frozen sealed private ZIP, native forecast/panel/reference
and retained SQLite/metadata/EPUB-input supplements, exact source/path/hash/
manifest/API1 and held-art/history/redacted-secret checks. Receipt follows;
evidence is ignored finish-forecast-20261110. Private beta.1-labelled verification
bytes must never replace the existing public beta.1 asset.

Physical Bigme checks remain: add/remove/reorder on Home and dashboard, normal/
half-width/narrow/landscape SV/EN/day/night legibility and no dock overflow;
real statistics permissions/WAL/busy/sync handling, book switching and return,
font/margin changes, status changes, sparse/new books and midnight refresh;
sleep/rotation/covering settings during preparation and explicit retry. Confirm
native profiles and BookOrbit/Hardcover still own save/status/progress sync.
Measure actual cold/warm latency; no desktop pass is a measured Bigme speedup.

**Frozen local receipt:** **84100440fd2b1d8f20a1434fe1cca0ee40eb6542** (initial
490e2f66 plus explicit-refresh/visible-paint correction) passes both complete
scripts: 134 Python tests/four pre-existing source-art skips, 1,237 syntax
files, all 121 roots, 583 Bookshelf suites/zero failures/three usual SQLite
exclusions and all 13 SimpleUI files. No new exclusion. All 121 roots repeat
against the sealed runtime in both interpreters. Forecast passes 22 ordinary
cases in Lua/LuaJIT and UTC/Stockholm, and 24 with real SQLite plus each native
minimum/current schema under LuaJIT/Stockholm. Retained minimum/current panel
and reference supplements pass 25/29 in both interpreters; real SQLite index/
series and native libarchive/input supplements pass 10/29/55. All 43 catalogs
pass. The native SUI menu was reviewed: its refresh keeps the modal open, so
an explicit forecast refresh waits for visible paint, enqueues once, reads
nothing in paint and never closes a foreign modal or retries paused work.

Private ZIP **ef9e73dbfea0e5d5788b851fddb4c6c4ee3c5222d30557c189f5d8e19405f728**,
9,745,585 bytes, expanded 28,944,726; manifest **d58f1ca0**, API1/exact 2,000
paths, unchanged 33 embedded helpers/412 canonical identities. Every installed
byte matches the frozen source projection; exactly nine adapter/core/doc paths
change from 979f19009, plus two excluded tests. Components, pins, VERSION,
art/fonts/bootstrap and public dist remain unchanged (**25f988ce**). All 81
frozen outgoing blobs pass held-art checks; redacted Gitleaks finds no secrets.
Evidence: final-full-{lua,luajit}.log, final-sealed.log, translations-final.log,
source-audit-final.json, gitleaks-final.log under finish-forecast-20261110.
Following receipt changes docs only, not the frozen artifact. No publication,
installation/server/watch operation or physical acceptance occurred.

## 2026-11-10 — local compact reader panel

Approved Aleph-list point 4; branch `feature/reader-panel-20261110`, base
**7c6a6fc0**. The previous three unpublished features are retained. No source
pin, upstream, version/public asset, device/server or watch change. Existing
adapter path only; API1 stays at its 2,000-path cap and 33/412 module counts.

`test_reader_panel` has 21 ordinary cases covering lazy/no-write/no-hook tools,
correct native module/arguments/callable sandbox/error fallback, explicit
deferred Also reading, four-entry/8 ms cooperative work, slow reads, 3,341
history entries capped at 200, twelve-result cap, Unicode/custom titles,
current/duplicate/remote/hidden/dim/deleted/completed exclusion, corrupt/large/
missing/symlink sidecar refusal, native one-argument reader switch without Home
override or manual reader close, fresh file/status/history/hidden guards,
newer unfinished progress, native ask/cancel/confirm-close-once, stale/double
confirmation, old window/job identity, foreign-modal in-place pause/retry,
sleep/rotation/reflow/navigation/close without reopen, settings/document/
generation/replaced-reader guards, history errors/retry and SV/EN. Entrypoint
checks reader-only menu/action and no tools/history factory on ReaderReady;
host checks panel retirement errors cannot swallow reference/component events
or alias cleanup. Prior reader-reference tests remain included.

Optional native supplements use minimum v2025.08 peeled **c00df15aeee73b4fdb0475d26fd3fa3c315f3f8f**
and reviewed current **01ccbd790d6269301ad523e75c45f62d022a6d7b** sources.
All allowlisted handler names are checked; actual Search/BookInfo/GoTo entry
handlers execute with their inner UI/document boundaries explicit. Whole
DocSettings discovery/light reader covers doc/central/legacy/custom titles,
never repairing open/close. Whole ButtonDialog and ConfirmBox constructors
exercise real OK-before-close ordering. That makes 25 focused cases in both
interpreters/baselines. Font metrics, filesystem payloads, native renderer/
document engines and event loop remain stubbed; this is not Android emulation.

Before marking locally ready, require both complete scripts, 43 catalogs, all
120 sealed root files in Lua/LuaJIT, native panel/reference and retained real
SQLite/metadata/EPUB-input supplements, exact source/path/manifest/API1 audit,
held-art/history and redacted secret checks. Frozen receipt follows. Evidence
is ignored `test-results/reader-panel-20261110/`; private old-version-labelled
verification ZIP must never replace the public beta.1 asset.

Physical Bigme follow-up: SV/EN portrait/landscape/long-title layout and native
scrolling, touch/Back/outside/keyboard focus, each native tool and reference
drawer, real sidecar sizes/permissions/central metadata, cancel/rotate/sleep
while preparing and explicit refresh. Switch among EPUB/PDF/CBZ from different
reading profiles; verify native margins/font/position, correct original Home/
shelf return, ask-before-open and normal BookOrbit/Hardcover save/sync. Measure
real UI/preparation/switch times. No headless pass establishes those results.

**Frozen local receipt:** **a5172c481c5f424c200e73e8559c82108f67610e** passes
both complete scripts: 134 Python tests/four pre-existing source-art skips,
1,236 syntax files, all 120 roots, 583 Bookshelf suites/zero failures/three
usual SQLite exclusions and all 13 SimpleUI files. No new exclusion. Both
interpreters repeat all 120 roots from the sealed runtime; panel cases pass
21 ordinary/25 with minimum/current native supplements. Retained reference
supplements pass 29 at both baselines/interpreters; actual SQLite index/series
and libarchive/native-input supplements pass 10/29/55. All 43 catalogs pass.

Private ZIP **c59d6995a0bec3a143a291627a5e112a253e551876f728be7af7da84a7178a4f**,
9,733,861 bytes, expanded 28,904,794; manifest **402393c3**, API1/exact 2,000
paths and unchanged 33 embeds/412 identities. Every installed byte matches
the frozen source projection; only nine intended adapter/core/doc paths
change from 7c6a6fc0, plus three excluded test files. Unrelated components,
VERSION, pins, art/fonts and bootstrap remain unchanged. All 63 outgoing
blobs pass the held-art audit, and redacted Gitleaks reports no leaks. Public
dist remains **25f988ce**. Evidence: full-{lua,luajit}.log, sealed.log,
native-{minimum,current}-{lua,luajit}.log, translations.log,
source-audit.json and gitleaks.log under reader-panel-20261110. Following
receipt changes docs only; the private beta.1-labelled artifact is never a
public replacement. No publication/install or physical acceptance occurred.

## 2026-11-10 — local reader reference drawer

Approved Aleph-list point 3, branch `feature/reader-pin-drawer-20261110`, base
**3b4fcf22**. The earlier two local stages remain included and unpublished.
No upstream merge, pin/version/public asset change, device/server installation
or watch activation. No new installed path; API1 remains at its 2,000-path cap.

`test_reader_pins` has 26 normal cases: lazy/idempotent non-writing
registration, unique native selection button, UTF-8 excerpts, EPUB/PDF/CBZ
location ownership, duplicate/cap/read-only/corrupt/future-store preservation,
native back-stack jump only on explicit action, fresh reflow resolution,
engine/digest/current-reader/navigation/parked guards, asynchronous stale
thumbnail batches, cache-pixel copy/free and cancellation, native list/Back/
outside controls, immediate confirmed removal, image arm timeout and ordinary
native nil argument/result retention, later external wrapper/button ownership,
static/oversized/absent/failed images, unused snapshot slots, symlink refusal,
rollback, missing/redirected snapshot directories, viewer copy/free, short
screens, rotation/reflow/close/sleep without autoreopen. Entrypoint coverage
adds reader-only menus/Dispatcher actions with no pin reads or previews on
ReaderReady. Native pin/bookmark/header and normal reader hooks are untouched.

Optional whole-module supplements use KOReader minimum v2025.08 peeled source
**c00df15aeee73b4fdb0475d26fd3fa3c315f3f8f** and reviewed current master
**01ccbd790d6269301ad523e75c45f62d022a6d7b**, not moving runtime dependencies.
They exercise actual highlight extension and cached/queued/canceled thumbnail
protocols plus real container sizing/RTL right alignment, making 29 focused
cases. Container checks retain explicit stub font/button metrics.
IPC/render/document engines remain explicit
stub boundaries, not a full emulator or Android acceptance. Review of native
RenderImage caught its default free-original behavior; capture passes false
explicitly, and tests enforce it. Evidence is ignored reader-pins-20261110.
Capture timers/hold wrappers and closed drawer/list controls have identity
tokens: an already-dequeued old callback cannot retire or reopen a replacement.

Required before calling locally ready: both complete scripts, 43 catalogs,
all 119 root files from the frozen private ZIP in Lua/LuaJIT, both native
reader supplements and retained SQLite/metadata/EPUB-input supplements, exact
source/inventory/path/art/history/secret audits. Freeze receipt follows.

Physical Bigme checks remain required: SV/EN portrait/landscape legibility,
drawer/native button focus/tap/outside/Back, day/night image/page contrast,
actual native subprocess completion/cancellation, repeated image pin/zoom/
remove/restart, read-only/full storage, EPUB font/margin reflow, PDF/CBZ page
previews, sleep/rotation while loading, native back navigation, manga/header
patch coexistence and unchanged BookOrbit/Hardcover progress. Verify actual
settings+sidecar backup/restore for image references. Normal close flushes;
force-kills are not a persistence guarantee. Unreferenced snapshot slots left
by an interrupted pre-flush session are protected, not silently purged. No
physical acceptance or public release is implied by headless results.

**Frozen local receipt:** source **7b16e5d9** (initial 89758b2a plus capture/
retired-window isolation d073581e and replacement-confirmation ownership)
passes both final complete scripts: 134 Python tests/four pre-existing
source-art skips, 1,235 syntax files, all 119 root files, 583 Bookshelf
suites/zero failures/three usual SQLite exclusions and all 13 SimpleUI files.
No new exclusion. Focused references pass 26 ordinary/29 native-supplement
cases, minimum/current in both Lua and LuaJIT. Both interpreters repeat all
119 roots against the sealed runtime; retained real SQLite/index/series and
native libarchive/input supplements pass 10/29/55. All 43 catalogs pass.

Private ZIP **b8b5c2450172382a57b42ebe9c298e34ce51c7fed753c13c565eef146b049ac6**,
9,725,063 bytes, expanded 28,872,056; manifest **a62883ca**, API1/exact
2,000 installed paths, unchanged 33 embeds/412 canonical identities. Exact
source bytes/path set/manifest sizes/hashes and all outgoing blobs pass the
held-art audit; redacted Gitleaks finds no secrets. Exactly nine installed
adapter/core/doc paths change from 3b4fcf22, and three excluded tests are added/
updated; unrelated components, pins, art/fonts, bootstrap and VERSION remain.
Public dist is still **25f988ce**. Evidence: final-full-{lua,luajit}.log,
final-sealed.log, translations-final.log, source-audit-final.json and
gitleaks-final.log under ignored reader-pins-20261110. The old-version-labelled
ZIP is private verification only, never a beta.1 public replacement. This
following receipt changes docs only, not the frozen artifact. All three stages
remain unpublished; no device or server was touched and physical gaps remain.

## 2026-11-10 — local Next in series module

Approved Aleph-list point 2 after the recommendation work; branch
`feature/next-series-home-20261110`, based on **9f2cc4af**. No publication,
upstream merge or actual device/server install. The earlier recommendation
feature remains included and unpublished.

`test_next_series` runs the actual native next-volume method with prepared
metadata, not a separate selection algorithm. Sixteen cases cover lazy/off
registration, untouched layouts/settings, preview with no owner/no work,
zero synchronous scan/status reads from build, first in-progress then next
unread, author/profile homonyms, per-screen library choices/deleted profiles,
source/data/page/owner/file guards, warm/metadata/progress retirement, sleep
without autoresume, canceled-but-already-dequeued callback isolation, 3,341
volumes with injected slow progress reads, genuine empty/missing metadata/
transient errors with explicit retry, actual dashboard-proxy ownership,
free-once/screen-reference release, CBZ/PDF candidates and 503 series capped
only after native ranking, finite snapshot eviction, decimals and SV/EN.
Existing whole repository tests retain the default non-prepared shelf path.

Required verification: both complete scripts, all 43 catalogs, native SQLite/
metadata/EPUB-input supplements and a sealed committed private ZIP with exact
source/path/hash checks, followed by all 118 root suites in both interpreters.
Evidence: ignored `test-results/next-series-home-20261110/`; frozen receipt
follows. No new installed path/module identity or API1 budget increase.

Physical Bigme follow-up remains pending: add/remove/reorder on Home and the
dashboard, stock/half/full-width/landscape cover geometry, chapter/reader return
after finishing a volume, changing local status, CBZ series, library selection,
module paging, rapid page switches, covered settings, sleep/resume and explicit
refresh. Measure real preparation/input/reader-return times rather than claiming
desktop timings are device improvements. No public build is certified by these
headless/native desktop checks alone.

**Frozen local receipt:** **246275a9** passes both complete Lua/LuaJIT scripts:
134 Python tests/four pre-existing source-art skips, 1,234 syntax files, all
118 roots, 583 Bookshelf suites/zero failures/three usual SQLite exclusions,
and all 13 SimpleUI files. No new exclusion. The 16 Next-specific cases pass
in both interpreters, and all 118 roots repeat from the sealed payload. Real
SQLite scoring/index/series and actual libarchive/native-input supplements
pass 10/29/55. The native unprepared repository tests still pass all 280 cases;
the placeholder also uses the existing fixed-size native clip and a bounded
TextBox, never an unconstrained message over another row/dock. All 43 catalogs
pass. Physical presentation/input timings remain unmeasured.

Private ZIP **ad515ecb6d1a1167bcd7d57cdbc91bf3110d8d117b951e898971e40b8b49ac78**,
9,712,384 bytes; manifest **a71cfe66**, API1/exact 2,000 installed paths,
same 33 embedded helpers/412 canonical module identities. Inventory, sizes,
hashes and every byte match the exact source projection after approved PO
reference reduction. Exactly nine installed source/doc paths change from the
prior local feature; unrelated components, pins, VERSION, art/fonts/languages,
bootstrap and public dist stay unchanged. Held-art/history checks and redacted
Gitleaks pass. This old-version-labelled ZIP is **private verification only**,
not a replacement public beta.1 asset. Following receipt changes docs only;
no push/release/device/server operation.

## 2026-11-10 — local similar books and series

Approved point 1 from the Aleph review; branch
`feature/local-similar-books-20261110`, based on 2bfe9bee. No publication,
device/server install, upstream merge, version bump or watch activation.

Focused coverage exercises exact/deduplicated case-sensitive Unicode tags,
malformed arrays and the 200-tag source bound; source-only archive reads,
cache misses/stale stamps and SQL fallback; 3,341 matching volumes with a
better late match beyond the ordinary 400-hit cap; cancellation/source-revision/
root/navigation retirement; real SQLite score queries with injection strings,
128-path batches, all 200 tags, epoch loss and database failure. UI/ranking
cases cover MAX-not-sum series scoring, cross-profile own-series exclusion,
different-author homonyms, first untagged local volume, standalone ties,
unknown source/candidate metadata, post-ranking caps, native modal callbacks,
separate preferences, filtering, passive Tags entry, safe reveal, stale actions,
pruned per-file JSON caches, Stop/Close/sleep without auto-resume, explicit
index management, tagless help and SV/EN. Existing tag/BookOrbit semantics stay
under their retained regression suites.

Run both complete scripts, 43 catalogs, native SQLite/tag-series and actual
libarchive/native input supplements; freeze a committed local candidate and
verify its sealed runtime/inventory plus all root suites in both interpreters.
Evidence: ignored `test-results/local-similar-20261110/`; final receipt follows.
Headless/native desktop tests are not measured Bigme timings or visual/device
acceptance. Physical follow-up: use real manga tags, compare Books/Series,
tap and long-press results, rotate, stop/sleep midway, refresh after reindexing,
and confirm native descriptions/covers/selection. Do not claim public readiness
or update stable/preview OTA based on these local checks alone.

**Local verification receipt:** frozen source **ee3d5cf5** passes both complete
`scripts/test.sh` runs: 134 Python tests/four pre-existing source-art skips,
1,233 syntax files, all 117 root suites, 583 Bookshelf suites/zero failures/
three usual native SQLite exclusions, and all 13 SimpleUI files. All 43
translation catalogs pass. Repeat all 117 roots from the sealed payload in Lua
and LuaJIT; real SQLite scoring/index passes 10, series passes 29 including the
native RO query, and actual libarchive/native-input EPUB tests pass 55. No new
test exclusion. The source/frozen tests include the recommendations' empty-set
no-metadata-walk and repeated-paint no-rerank checks.

Private development ZIP **88192babd00817032942f7314e547f9222d2fe20dc955d85b4ee08415b48d8af**,
9,703,716 bytes, manifest **6e755bc2**, API1/exact 2,000 installed paths, same
33 embedded helpers/412 canonical module identities. Inventory/hash/size and
every byte match the committed source after approved PO-location reduction.
Exactly ten installed source/document paths change; bootstrap, components,
source pins, VERSION, art/fonts/languages and public dist stay byte-identical.
Held-art checks and redacted Gitleaks pass. This ZIP intentionally retains the
old version label for **private verification only**, not a replacement for the
public beta.1 asset. Following receipt changes documentation only and does not
rebuild it. No push/publication/device/server operation; physical checks above
remain pending.

## 2026-11-09 — 1.2.0-beta.1 release freeze

**Published:** 93d879bf / v1.2.0-beta.1, release 438785778 at 06:01:52 UTC;
public ZIP **25f988ce**, manifest **4ff774d9**, 9,695,479 bytes, exact 2,000
API1 paths. Both frozen scripts pass (134 Python/four usual skips, 1,233 syntax,
117 roots, 583 Bookshelf/zero failures/three usual SQLite exclusions, 13 SimpleUI).
Separate real SQLite suites pass 9/20/100 cases; 43 catalogs and all sealed/
native matrices pass. Exact main/tag CI **42570125844 / 42570125824** and all
four payloads match. Seventeen older installers pass offline; sixteen pass
anonymous public-HTTPS upgrade/restart/rollback/recovery, including stable 1.1.
Initial external 504s resolve on retry, without changing clients/assets. Source/
history/held-art/secrets and exact draft/public bytes/channels pass. All 98 old
releases/171 tag refs, stable/latest 1.1 and maintenance/1.0/1.1 stay unchanged.
Detailed frozen/public receipt: OTA.md. No actual device/server install; new
physical and measured Bigme performance checks remain pending.

Freeze the reviewed ace1e222 runtime, with only VERSION/README/release docs and
draft/preview channel regression plus the package checker's explicit 28 → 33
embedded-helper expectation. This is a development-only assertion, not another
runtime change. Repeat both complete suites on this exact
candidate; then validate all 117 sealed root files in Lua and LuaJIT, retained
native minimum/current input/Font/sandbox/raster/Silverfish/SQLite/EPUB/search/
thumbnail matrices, 17 actual older installers offline and 16 through anonymous
public HTTPS after publication. No actual device/server installation.
All earlier releases/tags, latest stable 1.1 and maintenance branches must stay
unchanged. API1/exact 2,000 paths, source/history/art/secrets, exact CI and
draft/public asset/channel checks precede activation. Evidence and receipts:
test-results/upstream-20261109. Newly merged physical checks remain pending.

## 2026-11-09 — reviewed 6.4.1 integration for the 1.2 preview

After stable 1.1, import Bookshelf 3fe9702d in unsquashed 68f2fcf3, keep SimpleUI
4426601f. Separate adaptations retain the host's profile/dock/navigation/series/
binding/ornament/external owners and conservative migration/background gates.
New whole-page pixels/build-ahead, bytecode-searcher and position-file split are
deferred in the host; stock source tests still exercise their native behavior.
Five new exact-source helpers keep 33 embedded / 412 identities and API1's
unchanged 2,000 installed paths. No artwork, settings, sidecar/cache reset or
device/server operation. Stable tags/assets/maintenance branches are unchanged.

New checks cover canonical/embedded source identity, no competing bytecode
searcher/cache writes, deferred page cache, late closed/suspended callbacks,
section/root-sensitive list keys, new profile styles/SV labels, old navigation
keys and flushPending reader persistence, scoped Decades/restore and Lua/C
disk-full/close failures preserving the previous cover. Retained native partial
fixtures are updated for actual new dependencies/control values, not skipped.
No new test exclusions. Both complete scripts/43 catalogs, frozen sealed roots,
minimum/current native sandbox/Font/input/raster/Silverfish/SQLite/EPUB/search,
actual old installers, source/history/art/secrets and exact CI/draft/public
gates must pass before publication; evidence upstream-20261109.

Physical Bigme font/layout/touch/rotation/wake/night, new style/Decades controls,
large-library extraction/cropping and resource/timing checks remain outstanding.
General beta.12 acceptance covers stable 1.1, not these newly merged paths.
Expected cache/metadata benefits are not measured Bigme speedups. Frozen and
publication receipts follow only after the corresponding checks complete.

## 2026-11-09 — stable 1.1 promotion; upstream reserved for 1.2

Published **2026-11-09 05:07:44 UTC**, release **438759601**, source/tag
**16cae997 / v1.1.0**. Public ZIP SHA-256
`b625a25f8e66bd658d9d171921086ee429dc935449201e3222eb0e0175c41cbb`,
9,637,693 bytes / 28,560,718 expanded, manifest **d7e754e2**, API1/exact 2,000
paths. Implementation/runtime bytes equal accepted beta.12; version/README/docs
only differ. Both complete scripts/43 catalogs, all 116 sealed roots in Lua/
LuaJIT and retained native sandbox/Font/input/raster/Silverfish/menu/SQLite/EPUB/
search/thumbnail checks pass. All four main/tag CI jobs
**42564959769 / 42565018766** pass; every CI payload file matches the frozen
package. Source/held-art/history/redacted-secret and exact draft/public assets
pass. Sixteen actual older installers pass offline; fifteen pass anonymous
public-HTTPS upgrade/restart/rollback/recovery in isolated temporary installs,
including beta.12. All 97 old releases/169 remote tag refs and maintenance/1.0
stay unchanged; stable/preview/latest select 1.1.0. No actual device/server
install; user general acceptance is the physical basis, not invented per-test
certification. The old local-only Bookshelf v1.1.0 tag (347334cb) is preserved
at upstream/bookshelf/v1.1.0; no public OrbitUI tag was replaced. This receipt
changes docs only and never rebuilds/replaces frozen assets.

User reports everything working well and explicitly requests stable 1.1 first,
then an upstream merge and new beta. Promote beta.12's unchanged runtime from
ed2f42e3 on release/1.1.0-20261109: VERSION, README, release docs and channel
regression only. Preserve components/pins/art/bootstrap/API1, all 2,000 paths,
settings, sidecars, caches, plugin placements and external sync owners.
General user acceptance is not a fabricated per-test/device acceptance matrix.
No actual device/server install is authorized or performed by this workflow.

Both complete scripts/43 catalogs, sealed/native regressions, exact beta.12
runtime/source projection, older real installers including beta.12, history/
held-art/secrets, exact main/tag CI and draft/public bytes/channels must pass.
Publish only a new stable v1.1.0, make it latest; keep all old tags/assets and
maintenance/1.0 immutable. Preserve maintenance/1.1 at the stable source before
merging upstream in a separate 1.2 preview cycle. No Bookshelf 6.4 enters 1.1.
Evidence: test-results/stable11-20261109; frozen/public receipts follow.

## 2026-11-08 — 1.1.0-beta.12 release candidate

Published **2026-11-08 22:13:26 UTC**, release **438555721**, frozen source/tag
**4d2f3507 / v1.1.0-beta.12**. Public ZIP SHA-256
`7fc47a3958e4ed0f25c90444339bdfdf7725f7e3155288d8560f03a9a8877525`
(9,634,943 bytes / 28,551,046 expanded), manifest **0cff5d08**, API1/exact
2,000 paths. Both full scripts/43 catalogs and all 116 sealed roots in Lua/
LuaJIT pass: 134 Python/four usual art-source skips, 1,195 syntax files,
551 Bookshelf suites/zero failures/three usual SQLite skips and all 13 SimpleUI
files. Minimum/current native sandbox/Font fixtures pass 19 cases in both
interpreters; native input/FFI/frozen Silverfish matrices and retained menu/
SQLite/EPUB/thumbnail/search checks pass. All four main/tag CI jobs
**42528779452 / 42528781196** pass; all four payloads match every frozen file.
Source/history/held-art/redacted-secret and draft/public exact-byte checks pass.
Fifteen actual older installers pass offline; fourteen pass anonymous public-
HTTPS upgrade/restart/code rollback/recovery, including beta.11, in temporary
installations only. All 96 earlier releases/167 tag refs and stable/latest/
maintenance1.0 unchanged. Preview/public dist is beta.12. No real device/plugin
install, server or independent catalog operation. Physical Bigme font/touch/
colour/night/rotation/wake and full-plugin lifecycle acceptance remain pending.
Following publication receipt changes docs only; frozen tag/assets unchanged.

User requests a new beta after seeing the schematic composition preview;
physical Bigme acceptance remains explicitly pending. Branch
release/1.1.0-beta.12-20261108 starts at fa670875, preserving ed456402 runtime.
Only VERSION/README/release docs and preview/draft regression are added. No
new upstream/component/pin/art/bootstrap/API1/device/server/catalog change.
Stable/latest/maintenance1.0 and prior tags/assets remain immutable; same
28/407 helpers/identities and exact 2,000 paths.

Required: both complete scripts/43 catalogs, all frozen sealed roots, native
minimum/current sandbox/Font/Silverfish, retained input/menu/SQLite/EPUB/search
checks, actual old installers including beta.11, history/art/secrets, exact four
main/tag CI payloads and verified draft/public bytes/channels. Only isolated
temporary installations, not the user's device/server. Physical font/touch/
colour/night/rotation/wake and complete third-party lifecycle remain pending.
Evidence: test-results/preview11-beta12-20261108; frozen/public receipt above.

## 2026-11-08 — local reading companion composition

Base fdaf02e1; branch fix/silverfish-card-composition-20261108. User's beta.11
photo requests the cover on the right and a coherent layout. Creature left,
centered text stack, cover right; normal-contrast secondary text and native
measured title height instead of unused title slots. Compact heights omit
secondary rows, not essential title/progress or readable font sizes. Existing
Continue reading/layout/settings/plugin-state contracts remain. No upstream,
component/pin/art/bootstrap/API1/VERSION/public dist, push/release/ADB/server
operation. Evidence test-results/silverfish-composition-20261108; frozen/full/
package receipts follow. Public beta.11 stays e204872e.

Nineteen ordinary cases cover existing boundaries plus full-height left/right
anchors, centered stack and cover, pairwise text-slot nonintersection, compact
row priorities, measured-title resource reuse/recentering, invalid measurement
fallback/free-once and distinct creature/name/title/cover native gestures.
The optional frozen Silverfish 2.0.0 native-input/FFI supplement adds a twentieth
case across 1236x300, 600x300 and 1680x430 RGB32/BB8 frames for both species:
real sprites, unchanged pet state, every outside-card pixel stays white; the
cat has at least 180 painted pixels of height in the shallow full-width case.
Minimum/current KOReader sandbox and Font code are service-boundary fixtures.
The native TextBox height-adjust/getSize contract was inspected at 87262332;
shaping/line-count/FreeType services are not certified by deterministic fixtures.
Schematic Chrome previews use real sprites but synthetic covers/approximate
fonts, not actual Bigme screenshots. Physical text/taps/colour/night/rotation/
wake and complete Silverfish lifecycle remain pending.

Verification receipt: frozen **ed456402166dc949fa5ec2c551fe87d26cca0bbe**,
private ZIP SHA-256
`c34ba77c32da0e727f6e2412ed12549a9c8f488d26d69060f667247d0c629b72`,
9,633,509 bytes / 28,543,532 expanded, manifest **fbaaa2ad**, API1/exact 2,000
paths. Both complete scripts pass: 134 Python/four usual optional art-source
skips, 1,195 syntax files, 116 root files, 551 Bookshelf suites/zero failures/
three usual native SQLite skips and all 13 SimpleUI files. All 43 catalogs pass.
All 116 root files repeat from the frozen sealed payload in Lua/LuaJIT.
Minimum/current native sandbox/Font fixtures pass 19 cases in both interpreters;
native input/FFI/frozen Silverfish matrices pass 24 dashboard / 20 companion /
18 placement cases each. Schematic full/half/landscape previews were inspected
after measured-title compaction. Covers retain SH's existing fixed portrait
shape: this changes placement, not the component's original-image stretch/crop
policy. Frozen beta.11 fails the new left-to-right geometry regression.

Exact source projection/inventory and six-file scope pass; all other runtime
bytes (including components/pins/art/bootstrap) match public beta.11. New-blob
held-art and redacted gitleaks gates pass. Public dist remains **e204872e**.
No public push/release, device install, server or catalog operation. Physical
Bigme/font/lifecycle gates above remain open. Following receipt is docs only.

## 2026-11-08 — 1.1.0-beta.11 release candidate

User requests the next beta after the local fix report discloses pending
physical Bigme acceptance. Branch release/1.1.0-beta.11-20261108 starts at
6c53fa2e; runtime a094bbe9 is retained. VERSION/README/release docs and explicit
preview/draft regression only; no new upstream/component/pin/art/bootstrap/API1/
data/device/server/catalog change. 28 lazy helpers/407 identities, exact 2,000
paths. Stable/latest/maintenance1.0 and all prior tags/assets stay immutable.

Required: both full scripts/43 catalogs, all frozen sealed roots, minimum/
current native sandbox/Font/Silverfish plus retained native/menu/SQLite/EPUB/
thumbnail/search checks, actual old installers including beta.10, source/
history/held-art/secrets, exact main/tag CI payloads, draft/public bytes and
channel/immutability checks. Only isolated temporary installations, not the
user's device/server. Full physical Bigme font/layout/tap/colour/night/wake/
rotation and complete external-plugin lifecycle remain pending. Evidence
test-results/preview11-beta11-20261108; frozen/public receipts follow.

Published **2026-11-08 21:32:02 UTC**, release **438533738**, frozen source/tag
**d9b0f54ec9124c9e3cc183ed66c4e6a699f5e039 / v1.1.0-beta.11**, annotated tag
object **bef7123b**. Public ZIP SHA-256
`e204872ef6798fde7d999f17e20dfd2abd9d1b8860830451d4be65359de4bee1`,
9,630,353 bytes / 28,531,773 expanded, manifest **742cf005**, API1/exact 2,000
installed paths. Both full scripts pass: 134 Python/four usual optional art-source
skips, 1,195 syntax files, 116 root files, 551 Bookshelf suites/zero failures/
three usual native SQLite skips and all 13 SimpleUI files. All 43 catalogs pass.
All 116 root files repeat from the frozen sealed package in Lua/LuaJIT.
Native minimum/current sandbox/Font fixtures pass 16 each in both interpreters;
native input/FFI/frozen Silverfish matrices pass 24 dashboard / 17 companion
cases, and frozen public Home methods pass 18 in both interpreters. Retained
20-case native menu, text/input/Trapper/SQLite/EPUB/search/thumbnail/night
supplements pass. These are service-boundary checks, not physical acceptance.

All four main/tag CI jobs **42525307604 / 42525329181** pass on the frozen
candidate; every installed payload file from all four artifacts matches.
Downloaded draft/public assets match the frozen bytes/API digests. Draft lookup
uses the authenticated release list/id and asset endpoints; publication and
asset/channel checks use anonymous HTTPS afterward. Fourteen actual older
installers pass offline native extraction/hash/activation/restart/rollback/
recovery; thirteen also pass anonymous public-HTTPS upgrades against published
bytes, including beta.10. The oldest Beta 5 remains the offline-only case.
Only isolated temporary installations are used, never the user's installation.

All 95 older release records/assets and 165 old tag refs remain unchanged;
stable/latest1.0 and maintenance1.0 unchanged. Exact source/inventory/held-art/
redacted-secret gates pass; public dist/preview is beta.11. No actual device/
plugin install, server operation or independent catalog publication. Physical
Bigme font/layout/touch/colour/night/wake/rotation and complete external-plugin
acceptance remain pending. This following receipt changes docs only.

## 2026-11-08 — local beta.10 Silverfish card correction

Base 2a2108ac; branch fix/silverfish-card-layout. User's photo shows no cat and
miniature labels. The new sandbox regression fails against frozen beta.10 at
snapshot with the exact unsupported-version message: onMostrarTraca is a
callable HandlerSandbox table after KOReader loads the plugin. The fix retains
that wrapper and all other version/state/species safety checks. Density-aware
fonts and full-height cover/book columns replace height-driven miniature
geometry. Existing placements/Continue reading/plugin saves remain unchanged.
No publication, version bump, component/pin/art/bootstrap/API1/ADB/server work.
Evidence test-results/silverfish-card-layout-20261108; full/package receipts
follow. Public beta.10 ZIP remains 83157ee1.

Sixteen ordinary cases include sandboxed snapshot/tap and stale non-callable
handlers, correct point-to-pixel conversion, shallow 1236x300 at 2x density,
long titles/authors, half-width/tall geometry and bounded unavailable/tiny
states. Supplement uses the unmodified HandlerSandbox definitions from native
PluginLoader v2025.10 (87262332) and current master a3ebf281, and native Font
code with FreeType/font-list service fixtures. Native InputContainer/FFI and
the frozen official Silverfish 2.0.0 renderer add a seventeenth case: cat and
silverfish really paint in RGB32/BB8, through sandboxed events, with unchanged
pet state at 1236x300 and no out-of-card painting. Schematic Chrome render
uses synthetic cover/approximate font services, not a native device screenshot.
Physical Bigme full/half card fonts/clipping/taps, night/colour, rotation/wake
and complete external-plugin lifecycle remain unverified.

Verification receipt: frozen **a094bbe92f0511d51bc2044ce91144faa96a5b92**,
private ZIP SHA-256
`6cec9a44d5e4c69b9bc009279f9db8b7cdb562ea94520a160a43f173e6e03398`,
9,628,809 bytes / 28,524,861 expanded, manifest **0b130f45**, API1/exact
2,000 installed paths. Both full scripts pass: 134 Python/four usual optional
art-source skips, 1,195 syntax files, 116 root files, 551 Bookshelf suites/
zero failures/three usual native SQLite skips, all 13 SimpleUI files. All 43
catalogs pass. All 116 root files repeat against the final sealed payload in
Lua and LuaJIT. Minimum/current native PluginLoader + Font service fixtures
pass 16 cases in both interpreters; native InputContainer/FFI/real frozen
Silverfish matrices pass 24 dashboard, 17 companion and 18 placement cases each.
The source-only six-file delta/inventory is exact; all other runtime files,
including components/pins/art/bootstrap, match public beta.10 byte for byte.
New history contains no held artwork or redacted secret matches; gitleaks
passes. Public dist stays **83157ee1**. No push/release/ADB/server action or
physical acceptance is implied. This following verification receipt is docs only.

## 2026-11-08 — 1.1.0-beta.10 release candidate

User requests preview publication from 8b40cb29 after local reports disclose
physical Bigme gaps. Preserve runtime d971b338; VERSION beta.10, README/docs
and explicit preview/draft selection coverage only. No extra upstream merge,
component/pin/art/bootstrap/API1/data/server/device or catalog operation.
Same 28 helpers/407 identities/2,000-path cap, with the reviewed one-path
adapter/helper exchange from beta.9. Stable/latest/maintenance1.0 and all
prior releases/tags/assets remain immutable. Do not remove existing duplicates.

Required gates: both complete scripts/43 catalogs, exact frozen-source sealed
roots and native supplements, 20-case SV/EN native menu regression, real frozen
Silverfish drawing/Home APIs, actual old installers including beta.9, source/
history/held-art/secrets, exact main/tag CI and every payload byte, downloaded
draft/public assets, preview beta.10 vs stable/latest1.0 and prior release/tag
immutability. Only isolated temporary installations are used, not the user's
device or a BookOrbit server. Physical layout/checkmark/toast/tap/night/colour/
wake/rotation and complete Silverfish lifecycle remain pending. Evidence
test-results/preview11-beta10-20261108; frozen/public receipts follow.

Published **2026-11-08 19:28:20 UTC**, release **438466180**, frozen source/tag
**65bad370e95a3382544ccdddf215025e9be0395e / v1.1.0-beta.10**, annotated tag
object **332b5420**. Public ZIP SHA-256
`83157ee1f0801e0d5173053b0e2e3c6812b2582c6716583f46ef09294893f679`,
9,625,340 bytes / 28,513,546 expanded, manifest **d09ba311**, exact 2,000 paths.
Both complete scripts pass: 134 Python tests/four unchanged optional source-art
skips, 116 root files, 551 Bookshelf suites/zero failures/three usual native
SQLite skips, all 13 SimpleUI files and 1,195 syntax files. All 43 catalogs
pass. Sealed roots repeat in Lua/LuaJIT with actual frozen BookOrbit methods;
20-case SV/EN menu/navigation, frozen public Silverfish Home methods and both
native input/FFI matrices (24 dashboard / 15 companion cases), existing native
menu/text/buffer/thumbnail/search/SQLite/EPUB/Trapper supplements all pass.
Boundary fixtures are not full-plugin or physical Bigme/server certification.

All four main/tag CI jobs **42514809970 / 42514810638** pass on the exact
candidate; every installed payload byte from all four CI artifacts matches.
Downloaded draft/public ZIP and checksum match the frozen bytes and API
digests. Draft lookup by the public tag endpoint returned 404 as expected for
an unpublished draft; authenticated release-list/id lookup and download were
used before verified publication. Thirteen actual old installers pass offline
native extraction/hash/activation/restart/rollback/recovery, including beta.9,
using isolated temporary installations. The reviewed adapter/helper path
exchange preserves the 2,000-file API1 cap and 28/407 helpers/identities.
Twelve of those actual older installers also pass anonymous real public-HTTPS
discovery/download/validation/activation/restart/rollback/recovery against the
published bytes, including beta.9. The oldest Beta 5 is the offline-only case.
These tests use temporary installations and never touch the user's device.

All 94 previous release records/assets and 163 tag refs remain unchanged;
stable/latest1.0 and maintenance1.0 unchanged. Exact source/inventory/new-blob
held-art/redacted-secret checks pass. Public dist is beta.10. No actual device/
plugin install, BookOrbit-server operation, independent catalog publication or
duplicate cleanup. Physical Bigme/full-plugin gates above remain outstanding.
This following receipt changes docs only.

## 2026-11-08 — local dashboard card feedback/removal

Base cd8c862b, branch fix/dashboard-card-feedback-20261108; preserve the
previous local Silverfish work. Local fix/testing only, not push, release,
ADB/server changes or automatic duplicate cleanup. Evidence under
test-results/dashboard-card-feedback-20261108. Components/pins/assets/
bootstrap/VERSION/public dist and 28 helpers/407 identities/2,000 paths stay
fixed. Runtime/package/full-suite verification receipts follow below.

test_dashboard_catalog_menus now has 20 SV/EN cases using the exact pinned
SimpleUI MenuTable, settings-screen builders, navigation, row taps and repaint
code; widget/text/frame/provider/store boundaries are fixtures, not a real
device display. New cases cover persisted add feedback/checkmarks, repeated
retained callbacks, account/type/id/prefix identity and renamed sources,
existing independent duplicates, one-action removal/parent return/direct
editor replacement, no writes from radio inference or back, recycled row ids,
failed saves without false success or navigation, full/future-layout safety,
actual unavailable errors versus healthy/usable offline-cache labels. The
existing source-refresh/reopen/store/plugin details and child Display menu
cases remain required. An initial general stop guard blocked Display edits
in its child menu; the final guard is Remove-only and all cases pass. No raw
provider/store exception is shown to users.

Required before handoff: both complete interpreters, all 43 catalogs, private
sealed ZIP inventory/exact source projection and sealed root matrices, actual
native input/FFI Silverfish supplements, redacted secret/new-blob held-art
checks. No public OTA/real user files are changed. Pending physical Bigme
gates: checked source and toast visibility, fast repeat taps, removal/back/
pagination, failure messages, native touch/fonts/night and ordinary/Custom
Screen entry points. Headless native-navigation code is not device acceptance.

Verification receipt: frozen
**d971b3380f3d1121275f171348dc8b051f021262**. Both complete scripts pass:
134 Python tests/four unchanged optional source-art skips, 116 root Lua files,
551 Bookshelf suites/zero failures/three usual native SQLite skips, all 13
SimpleUI files, 1,195 syntax files and all 43 translation catalogs. All 116
sealed roots repeat in Lua/LuaJIT, including the final 20-case native menu/
navigation suite. Both minimum/current native input plus FFI matrices pass
15 reading-card, 24 dashboard and 18 placement cases each. These are code/
boundary regressions, not physical touch/font or full-plugin acceptance.

Private ZIP SHA-256
`8de318f30b465efdae6596532cb059d4e6eb598fe4f63e885ce7ab2f863b4bf4`,
9,622,807 bytes / 28,503,866 expanded, manifest **90068e27**, exact 2,000 API1
installed paths / 28 embedded helpers / 407 canonical identities. Every
sealed file matches the exact committed-source projection and manifest.
New-history held-art/redacted gitleaks checks pass. Components/pins/assets/
bootstrap/VERSION/public beta.9 dist remain unchanged; public ZIP still
**d171ea5f**. No push/release, real layout cleanup, device or server call.
This following receipt changes docs only; physical gates above remain open.

## 2026-11-08 — local Currently reading + Silverfish card

User approves local implementation of an additional optional card, not a
Continue reading replacement, push/release or actual device install. Base
eb35fbad, branch feature/silverfish-reading-card-20261108. Evidence under
test-results/silverfish-reading-20261108. Components/pins/assets/bootstrap/
VERSION/public beta.9 ZIP stay fixed. Exact source embedding of the pure
drill-rekey helper preserves 407 identities/2,000 API1 paths with 28 embeds.

Fourteen focused cases cover opt-in/no initial writes, active cat/silverfish
state, missing/future/mismatched APIs, retired references, bounded half/full/
landscape/tiny geometry, native metadata/cover/progress and independent book/
pet taps, late/absent covers and native poll completion, service/paint errors,
disabled/sleep/park/disposal and translated/high-DPI text. Optional actual
minimum/current InputContainer + FFI Blitbuffer uses the frozen official
Silverfish 2.0.0 d3da0797 source (archive SHA 959d6179) without main init or
save I/O: both species paint in RGB32/BB8, actual colour pixels are present
only on RGB, outside pixels stay white and pet state is unchanged. This is
the fifteenth case, not a full-plugin integration or physical-device test.
The 22-case dashboard suite adds visibility/generation/private-context cover
polling, pending/done/change flags and failed provider retirement. Its actual
frozen SimpleUI/Bookshelf adapter supplement has 24 cases. Existing placement
tests retain the public Home-toggle/default-placement regression.

Private schematic previews were inspected for cat and silverfish: real sprite
data, synthetic cover and approximate fonts; NOT screenshots or native-font
acceptance. Full scripts, 43 catalogs, frozen private sealed inventory/source
projection, both sealed root matrices, native supplements and artwork/secret
checks are required before handoff; verification receipt follows.

Physical gates: add/remove/full/half placement, real-font long title/name and
touch boundaries, book/pet open/return, asynchronous cover, colour toggle/night,
sleep/wake/rotation, plugin disable/re-enable/restart and all pre-existing
hero/native/currently layouts. No ADB/server operation or public distribution
is performed in this task; headless tests cannot certify these device gates.

Verification receipt: frozen
**043b41ec985b59c7146207de8dfd9be6c1314fa3**. Both complete scripts pass:
134 Python tests/four unchanged optional source-art skips, 116 root Lua files,
551 Bookshelf suites/zero failures/three usual native SQLite skips, all 13
SimpleUI files, 1,195 syntax files and all 43 translation catalogs. All 116
sealed root files repeat successfully in Lua/LuaJIT. Both minimum/current
native input plus FFI matrices pass 15 reading-card, 24 dashboard and 18
placement cases each. The card's real sprite-renderer supplement covers both
species in RGB32/BB8; service/font/pet-state boundaries remain fixtures.

Private sealed ZIP SHA-256
`a0bd23a9cd3980d87d75253ad64d1fc060d0864d7366950218e05969591e51d3`,
9,618,765 bytes / 28,490,313 expanded, manifest **12201352**, 1,999 projected
source files plus manifest = exact 2,000 API1 paths. Every sealed byte matches
the frozen committed source projection; 28 embedded helpers/407 identities
verify. New-history held-art and redacted gitleaks checks pass. Component/
pin/artwork/bootstrap/VERSION/public dist remain unchanged; public beta.9 ZIP
is still **d171ea5f**. No push/tag/release, ADB/plugin install or server call.
This following receipt changes docs only and does not waive physical gates.

## 2026-11-08 — 1.1.0-beta.9 release candidate

User requests a new beta after the local report explicitly discloses pending
Bigme testing. Start cfebd307, preserving f60bcf98's Silverfish default-placement
fix. VERSION/release docs/preview draft-selection coverage only; no additional
upstream/component/pin/art/bootstrap/API1/data/sync/server/device operation.
Freeze stable/latest/maintenance1.0 and old tags/assets, exact 2,000 paths and
27/407 lazy helpers/module identities.

Before activation: both full scripts/43 catalogs, frozen sealed Lua/LuaJIT
roots and native supplements, exact frozen Silverfish public Home-method tests,
actual older installers including beta.8, source/inventory/history/artwork/
secrets, exact main/tag CI payload identity, downloaded draft/public assets,
preview beta.9 versus stable/latest1.0 and previous release/tag immutability.
No full-plugin/actual Bigme install or live server call; retained existing
placements and new-add/off/restart/ordinary-full Home visual checks remain
physical acceptance gates. Evidence test-results/preview11-beta9-20261108;
frozen verification receipts follow.

Published **2026-11-08 16:54:56 UTC**, release **438380489**, frozen source/tag
**3632d18dc27b9d4e6a641bd014d3f73254467ca9 / v1.1.0-beta.9** (annotated tag
object **7161dd8b**). Public ZIP SHA-256
`d171ea5f26640fde4076537d82f85fe8895251cef72984ae9012ce65a102d105`,
9,609,810 bytes / 28,460,434 expanded, manifest **75df6d3d**, exact 2,000 paths.
Both complete scripts pass: 134 Python tests/four unchanged optional source-art
skips, 115 root files, 551 Bookshelf suites/zero failures/three usual native
SQLite skips, all 13 SimpleUI files and 1,193 Lua syntax checks. All 43 catalogs
pass. Sealed roots repeat in Lua/LuaJIT, including 18-case frozen Silverfish
public Home-method coverage and both 23-case actual native input/FFI dashboard
adapter supplements; the existing native menu, BookOrbit API, text/buffer/
thumbnail/search/SQLite/EPUB supplements also pass. Boundary fixtures remain
distinct from physical Bigme or full-plugin/server acceptance.

All four main/tag CI jobs **42501824036 / 42501823791** pass on the exact
candidate. Every installed file from all four CI payloads matches; downloaded
draft/public assets match checksums and exact bytes. Twelve actual older
installers pass offline native extraction/hash/activation/restart/rollback/
recovery; eleven also pass anonymous real public-HTTPS discovery/download/
recovery, including beta.8. Only isolated temporary installations are used.
All 93 previous releases/assets and 161 previous tag refs are unchanged;
stable/latest1.0 and maintenance1.0 remain unchanged. Source/history/held-art/
secrets gates pass; public dist is beta.9. No actual device/plugin install,
BookOrbit-server operation or independent catalog publication. New Silverfish
add/off/restart/ordinary-full Home drawing/touch/wake/rotation remains a Bigme
gate, not waived by this publication. This following receipt changes docs only.

## 2026-11-08 — local Silverfish default placement

Base bbbc85d9, branch fix/silverfish-default-placement-20261108. User approves
local implementation, not push/publication or an actual device install.
Seventeen focused Lua/LuaJIT cases cover new dashboard routing, stable native
and edited placements, hidden/title/size preservation, disabled/future/full
fallbacks, measured roomy/full ordinary Home, unknown/rotation geometry,
Custom Screens, idempotence, failed saves/removal and unchanged other data.
Complete native registry/Layout source is used for legacy defaults, copy/
membership/enable/order/removal/refresh/restart checks; builders/services are
fixtures. The eighteenth optional case extracts the exact public Home methods
from frozen official Silverfish v2.0.0 main.lua (d3da0797), without initializing
the plugin or loading its saves: the unwrapped control reproduces the sibling
after the full-page dashboard; the adapted add/get/remove route passes.
Routed-card plans are bounded in portrait, landscape and small body viewports.

Full scripts, catalogs, private sealed package/source inventory and native
input/FFI clipped Silverfish adapter checks are required before handoff; their
receipts follow here. Evidence test-results/silverfish-placement-20261108.
Do not certify the full plugin, hardware drawing/touch, actual wake/rotation or
the user's saved layout from headless geometry/input tests. Bigme retesting
of new installation/add/off/restart and ordinary/full Home remains outstanding.
Existing manual placements are deliberately not migrated, including an old
overflowing placement. Silverfish files, saves and screensaver options remain
untouched; VERSION and public beta.8/dist are unchanged.

Verification receipt: frozen **f60bcf9872994a7e8a353bb7b68290e9b222fb49**.
Both complete scripts pass: 134 Python tests/four unchanged optional source-art
skips, 115 root files, 551 Bookshelf suites/zero failures/three usual native
SQLite skips, all 13 SimpleUI files and 1,193 Lua syntax checks. All 43 catalogs
pass. Private sealed package repeats all 115 roots in Lua and LuaJIT; the frozen
public Silverfish Home-method case makes 18 focused tests in each interpreter.
Both minimum/current native input plus real FFI Blitbuffer dashboard supplements
pass all 23 cases, including the actual unmodified Silverfish SimpleUI and
Bookshelf adapter draw/input paths with service/font/pet-state fixtures.
The real Silverfish painter needs native Blitbuffer: an initial overly broad
optional-source environment used the schematic mock lacking paintRect, which
failed as expected of that mock. The intended native-buffer matrix passes;
diagnostic evidence is retained, not treated as physical or full-plugin proof.

Private ZIP SHA-256
`dfec7d8a598e05774c6644a5edc14f9b5003ce639308e935fd8c07b20fb20996`,
9,607,453 bytes / 28,451,771 expanded, manifest **b7bfc82a**, API1/exact
2,000 paths. All hashes and every projected source byte match the frozen
commit. Only the two executable adapters differ from public beta.8, plus
documentation (the OTA receipt was already in base bbbc85d9). Component/pin/
asset/bootstrap/VERSION bytes unchanged. Held-art new-blob and redacted secret
checks pass; public dist stays **fd4d58e1**. This following receipt is docs-only.
No public operation, actual Bigme install/test or server call was performed.

## 2026-11-08 — 1.1.0-beta.8 release candidate

User explicitly requests push/new beta after the local report discloses pending
physical retesting. Start at d76326f7, preserving runtime eab9256f and tests;
VERSION/release notes/OTA selection coverage only. No upstream/component/pin/
artwork/bootstrap/API1/data/cache/sync-owner or device/server change. Freeze
stable/latest/maintenance1.0 and all old tags/assets, 27/407 helpers/identities
and exactly 2,000 installed paths.

Required before activation: both full scripts/43 catalogs; frozen sealed roots,
real native menu regressions and existing native supplements; actual older
public installers including beta.7 in isolated temporary directories; exact
source/manifest/hash, outgoing history/artwork/secrets, main/tag CI payload
identity and downloaded draft/public assets; preview beta.8 vs stable/latest1.0
selection and old-release/tag immutability. Crash(9).log independently confirms
the exact beta.7 module-store numeric-translator error, not a separate fatal
shelf stack. Native fixture tests reproduce the cached-source tap crash.
No real device/server install/test. Bigme source/module/display retests and
live source membership/link coverage remain open. Evidence
test-results/preview11-beta8-20261108; frozen receipts follow.

Published **2026-11-08 15:06:47 UTC**, release **438317954**, frozen source/tag
**564243a0aac0099e0163222583b69dd285cb5680 / v1.1.0-beta.8**. ZIP SHA-256
`fd4d58e180ef2e3420d6c55da4a95f89871225dca1f321b9887bad83841016d2`,
9,601,664 bytes / 28,431,029 expanded, manifest **0eff173b**, API1/2,000 paths.
Both complete scripts pass: 134 Python tests/four unchanged optional source-art
skips, 114 root files, 551 Bookshelf suites/zero failures/three usual native
SQLite skips, all 13 SimpleUI files and 1,192 Lua syntax checks. All 43 catalogs
pass. Frozen sealed roots repeat under Lua and LuaJIT with real menu regressions
in SV/EN and the existing frozen native BookOrbit API/input/TextWidget/buffer/
thumbnail/SQLite/EPUB/search supplements. Headless service/display fixtures
remain distinct from physical Bigme/live-server acceptance.

All four main/tag CI jobs **42492684427 / 42492684728** pass on the exact
candidate; all 2,000 file payloads from each job match the frozen package.
Draft/public downloads and checksums are exact. Eleven actual older public
installers pass native extraction/hash/activation/restart/rollback/recovery;
ten also pass anonymous real public-HTTPS discovery/download/recovery,
including beta.7. These operate only in temporary test folders. All 92 previous
release records/assets and 159 previous tag refs are unchanged. Stable/latest
1.0.0 and maintenance1.0 remain unchanged; public dist is beta.8. Outgoing
held-artwork/new-blob and redacted gitleaks scans pass. No real device/plugin
install or server operation. The following receipt is docs-only; physical
source-picker/module-library/display-choice retests remain outstanding.

## 2026-11-08 — local beta.7 catalog-menu regression fix

Runtime **eab9256f**, branch fix/dashboard-catalog-menus-20261108, base c820a54b.
No upstream/component/pin/bootstrap/assets/API1/version/publication change.
Only three loop-variable renames in the dashboard settings/module-store
adapters; source caches, account links, reading data, translations and installer
policy are untouched. This is a private same-version validation package, not
an OTA to install over beta.7.

Eight new SV/EN cases load the complete real SimpleUI SettingsWindow and
SUIWindow engine, including MenuTable, ListRow, input, navigation and repaint's
actual protected builders. Display/font/service boundaries and final frame
attachment are substituted; native text shaping, physical touch/display and
the server are not tested. Every case fails against the frozen public beta.7
payload under Lua and LuaJIT with the numeric `_` call. Cached source submenu
taps throw uncaught, while refresh/catalog builds log an error and leave no
rows. The three minimal renames make all eight pass in both interpreters:
cached/new source lists, refresh/notification dismiss/back/reenter/selection,
all source types/Unicode names, bundled module/details/cache lifetime, and
row/carousel callbacks with readback. Errors swallowed by native pcall must
now fail assertions. Store suite adds direct real bundled-row construction
and completed-show checks (13 cases); provider suite remains 17 cases.

Both sealed Lua/LuaJIT runs pass all **114 root files**, including these native
menu regressions. Both complete scripts pass: **134 Python tests** (four
unchanged optional source-art skips), 114 root files, **551 Bookshelf suites /
zero failures / three usual native SQLite skips**, all 13 SimpleUI files and
**1,192 Lua syntax** checks. All **43** translation catalogs pass.

Private ZIP **49fd2f18**, 9,598,129 bytes / 28,419,697 expanded, manifest
**56cc03b0**, exact **2,000 installed paths**. Inventory and every projected
source byte/hash pass; only the two executable adapter files differ from the
published runtime (plus manifest and already-existing c820a54b receipt docs).
Bootstrap/component bytes/pins/assets/VERSION and public dist **c5befabd** are
unchanged. New-blob held-artwork check passes. Evidence:
test-results/dashboard-catalog-menus-20261108. No real device/plugin install,
server request/deployment, push or publication. Physical source-picker,
module-library and display-choice retests on Bigme remain pending.

## 2026-11-08 — 1.1.0-beta.7 release candidate

User explicitly requests push/publication after the local BookOrbit-card report
disclosed outstanding real Bigme/live-server gates. Start at 72190eaa; only
version/release notes and OTA-channel coverage change from the preserved feature.
No new upstream/pin/component/artwork/bootstrap/API1 or sync-owner change. Keep
27 exact lazy helpers/407 canonical identities, 2,000 installed files and all
previous public tags/assets, stable/latest and maintenance1.0 unchanged.

Run both full scripts/43 catalogs, sealed Lua/LuaJIT roots, real frozen BookOrbit
catalog methods and minimum/current native input/buffer dashboard supplements.
Verify actual older public installers (including beta.6), source/package/hash/
history/artwork/secrets, exact main/tag CI payloads, downloaded draft/public
assets and preview/stable/latest selection before publishing. Native installer
checks use isolated temporary folders, not the device. No actual plugin install
or server operation. Evidence test-results/preview11-beta7-20261108.
Physical source lists/membership/link coverage/menus, SV/EN/day/night/sleep and
Bigme latency/RSS remain open; no measured speed or universal compatibility claim.
Receipts and exact frozen candidate follow here and in OTA/MERGE_LOG.

Published **2026-11-08 14:21:06 UTC**, release **438291937**, frozen source/tag
**c9366f527f7121a3743a267d4a6202d3e47d27d6 / v1.1.0-beta.7**. ZIP SHA-256
`c5befabd597cbb6811d17c8c48aa852902d3d3e269a6526f06b94fe7c9b5fc17`,
9,597,006 bytes / 28,415,693 expanded, manifest **eff14dab**, API1/2,000 paths.
Both complete scripts pass: 134 Python/four unchanged optional source-art skips,
113 root files, 551 Bookshelf suites/zero failures/three usual native SQLite
skips, 13 SimpleUI files, 1,191 Lua syntax and 43 translation catalogs. Sealed
roots repeat in Lua/LuaJIT, including the 18-case native frozen BookOrbit method
supplement; native minimum/current input/FFI dashboard plus exact Silverfish
adapters pass all 23 cases each. Existing native TextWidget/Trapper/night/
SQLite/EPUB/thumbnail/search and owned module-store tests also pass.

All four main/tag CI jobs **42488973659 / 42488973545** succeed on that exact
source; payloads from both interpreters in both runs match every frozen file.
Downloaded draft/public ZIP/checksum and release fields are exact. Ten actual
older installers pass native archive/hash/activation/restart/rollback/recovery
offline; nine also pass anonymous public-HTTPS discovery/download/recovery,
including public beta.6. These run in temporary test folders, not the Bigme.
All 91 older release records/assets and 157 previous tag refs remain unchanged.
Stable/latest 1.0.0 and maintenance/1.0 are unchanged; public dist is beta.7.
Source/manifest/history/new-blob/artwork/secrets checks pass. No actual
BookOrbit-server, plugin/device install or physical acceptance. Following
verification receipt changes docs only; physical/live-server gates stay open.

## 2026-11-08 — local BookOrbit dashboard source cards

Branch feature/bookorbit-dashboard-rows-20261108, base edf54516. No upstream,
release/push/version, actual device/plugin install or server operation. Public
beta.6/dist and stable1.0 remain unchanged. Native catalog sources and exact
local stable links only; no extras patch or new sync writer. New root adapter
exchanges one runtime path with a lossless folder-label embed (27/407, API1 cap
2,000 unchanged). Existing v1/v2 placements remain valid; new cards require v3.

Focused `test_bookorbit_rows.lua` covers passive cached paint, source discovery,
all three native filter IDs, complete/repeating pagination, stable local-only
mapping and ambiguity/deletion, request coalescing/TTL, account/key/policy/map/
suspend/navigation retirement, offline/cancellation/unsupported clients, missing
sources, malformed descriptors/cache, v3 independent placements and SV/EN.
`test_dashboard_modules.lua` adds real host row-subtree refresh/free/paging,
native book tap/hold, carousel and hidden-page guards without rebuilding peer
modules. Evidence test-results/bookorbit-rows-20261108.

Final frozen candidate **8a5af49b** (executable change 2e6024be), private ZIP
**c3fbacca**, 9,593,528 bytes / 28,404,179 expanded, manifest **0545b9f4**.
Both full scripts pass: 134 Python/four unchanged optional source-art skips,
113 root files, 551 Bookshelf suites/zero failures/three usual native SQLite
skips, 13 SimpleUI files, 1,191 Lua syntax and all 43 catalogs. Final frozen
sealed roots repeat under Lua and LuaJIT after the final UI/test correction;
all 113 root files pass in each interpreter. Focused provider suite is 17
cases, or 18 with the real frozen BookOrbit API/params methods from a96ff0c8;
those exact methods are exercised GET-only against fixtures, never the server.
Both minimum/current native input plus real FFI buffers pass all 21 dashboard
cases. A fresh source catalog must not delay a new row; failed requests keep
cached files and show a reason. Hold preference changes apply through normal
card/layout redraw, not by mutating already-rendered controls in tests.

Source/manifest/hash projection, helper byte identity, 2,000 installed files,
held-artwork/new-blob audits and unchanged bootstrap/component source/pins/
assets/VERSION pass. Public beta.6 dist stays byte-identical **a198828f**.
Actual public beta.5 installer passes native archive/hash/activation/restart,
rollback and truncated-download recovery in isolated temporary directories;
no user install. This same-version private candidate is not a new public OTA.
The following receipt changes docs only. Physical/live limits below remain.

Pending physical/live gates: actual BookOrbit catalog responses on the user's
connection; source refresh and rename/removal; library/collection/smartscope
membership; stale/offline and account switch; link coverage for real local
downloads; cover row/carousel/size/edit menus in SV/EN and day/night; swipe,
hold, suspend/resume and read-return; measured Bigme start/latency/RSS. Headless
and frozen-source adapter tests are not a server or Bigme acceptance result.

## 2026-11-08 — 1.1.0-beta.6 release candidate

User requests push and a new beta after the module-library desktop-only report.
Preserve 479c4d84 runtime and earlier reviewed main backlog; only version/release
documentation and OTA-channel coverage change here. No new upstream import or
pin/asset/bootstrap/reading/sync/server change. Existing 26/407 lazy helpers and
2,000 API1 path cap remain. New explicit first-install catalog and dashboard
cards still need physical Bigme/complete Silverfish acceptance; thumbnail
improvement is a desktop scaler-call result, not measured device latency/RSS.

Run both complete scripts/43 catalogs, sealed roots and retained native input/
TextWidget/Trapper/night/SQLite/EPUB/thumbnail/dashboard/exact Silverfish archive
checks. Test actual old installers including latest public beta.5 to the new
version; source/artwork/history/secrets/package and old release/tag immutability
gates precede push. Main/tag CI and exact downloaded draft/public bytes are
required before handoff. Independent module catalog remains unpublished.
Publication receipts follow here and in OTA/MERGE_LOG; evidence
test-results/preview11-beta6-20261108. Stable/latest 1.0 is not promoted/changed.

Published **2026-11-08 12:56:30 UTC**, release **438244122**, tag/source
**26924cc2f6583749a905005a9b9cfa7738b73259**. Both full scripts pass: 134 Python
tests/four unchanged optional source-art skips, all 112 root suites, 551
Bookshelf suites/zero failures/three normal native SQLite exclusions, 13
SimpleUI files, 1,189 syntax checks and 43 translation catalogs. Sealed roots
repeat under Lua/LuaJIT plus retained native TextWidget/input/Trapper/night/
SQLite/EPUB, three search-widget API versions, current/minimum cover-reuse and
both 21-case dashboard/Silverfish adapter supplements. Real pinned Silverfish
ZIP smoke verifies hashes/extraction/licenses/user data without initializing
the pet. No new physical acceptance is claimed.

Public archive **a198828f4c48110b5b3d9084376f46971e1da4c299f359b7cb65e5942cc81746**,
9,580,403 bytes, expanded 28,359,397; exact source projection/API1/2,000 files.
Main/tag CI **42482149058 / 42482148698** pass all four jobs. Both downloaded
CI payloads match every packaged file and manifest **6a4a6738**. Authenticated
draft and anonymous public assets match exactly; nine earlier actual installers
pass offline and eight pass real public-HTTPS discovery/download/activation/
restart/rollback/cancel/external snapshot/cleanup recovery, including current
beta.5. Preview resolves beta.6, stable/latest stays 1.0.0; 90 older releases,
155 previous tag refs and maintenance/1.0 are unchanged. Source/history/held-art/
secrets pass. This later documentation receipt does not replace published bytes.

Non-gating observation watch **42482149200** fails its Kobold history check.
GitHub compare independently confirms **diverged**, 23 commits ahead/12 behind
the reviewed 556dad48, merge base 4f725f22. Do not reset that baseline or import
code automatically. Silverfish's source/release observation succeeds. This
external-history warning is separate from the four successful beta CI jobs;
record it rather than presenting every repository workflow as green.

## 2026-11-08 local module-library prototype

User approves trying the curated executable-plugin catalog, not publication or
device installation. Branch feature/module-library-20261108 above 82f76b75.
test_module_store covers pinned/bounded catalog/source/test scope, rollback and
same-version/revision reuse including removal history, unknown artifact refusal,
staging vs commit, no downloaded execution, original ZIP recheck and tampered
payload replacement, legacy/manual/extra-path/link conflicts, partial cancellation,
changed-code status, checksum/corrupt state/foreign plan, destination race, disk
full/failed rename retry, protected save fixture, unsafe paths/duplicates/links/
native binary/bytecode/syntax/missing entry points/size limits, separate catalog
channel, native plugin search-path preservation/disabled preferences, explicit
consent/single-flight/cancelled task, per-open verification cache, late closed
repaint retirement, and SV/EN scope wording. Current suite: 12 cases both Lua/LJ.

scripts/smoke-module-store.lua exercises real filesystem/libarchive/SHA-256/JSON
using the exact downloaded official Silverfish 2.0.0 archive 959d6179, only in
new ignored test-results/module-library-20261108/native.* directories. Compile
but never initialize main/_meta/pet. Verify pinned adapter hashes, license files,
new-directory rename, changed-version refusal, user save and personal-note
preservation. Activation CPU ~0.12 s on this desktop, **not** a Bigme timing.
No native binaries/plugin dependencies are installed into the user's KOReader.
The earlier full dashboard native minimum/current input/BlitBuffer adapter
evidence remains a separate fixture-scoped check, not full Silverfish approval.

Full scripts, translations, sealed source/package/API1/hash and outgoing
history/artwork/secret audits must pass before handoff. Public dist/beta.5 stays
fixed. Package uses 26 exact lazy helpers/407 identities, two source paths
exchanged for the new host core/adapter; no API1/bootstrap/pin/asset changes.
Physical gates: Bigme installer UI pagination/SV-EN, online/offline/cancel/free
space, restart/native plugin disable/legacy conflict, real Silverfish welcome/
save/screensaver and dashboard fonts/touch/night/rotation/sleep. Manual update/
rollback/removal is a documented first-version limitation. No independent
catalog has been published; its no-catalog/bundled fallback message is expected.

Final executable **3276a058ef9e2e3899c7c1ce1c87c92142f03f05** passes both complete
scripts: 134 Python tests/four unchanged optional source-art exclusions, all
112 root suites, 551 Bookshelf suites/zero failures/three normal native SQLite
exclusions, 13 SimpleUI files, 1,189 syntax checks and 43 translation catalogs.
All 112 sealed roots repeat in Lua/LuaJIT; 12 module-store cases, 18 runtime
cases and both minimum/current native dashboard/Silverfish adapters (21 each)
pass. Sealed native real-archive smoke passes without executing pet code.
Public Beta 20's actual API1 installer accepts/extracts/verifies this private
candidate and passes activation/restart/code rollback/truncation/external
snapshot/cleanup recovery. A same-version beta.5-to-beta.5 attempt correctly
offers no update; no public OTA path to this private candidate exists.

Private development archive: **ddd935630e5cf150de58162bc514d2cde0fd02aa040debae3f83e7d32f3fbb7d**,
9,577,127 bytes, 2,000 installed paths, exact source projection and API1. Only
the two new host paths replace the two unchanged helper source paths now lazily
embedded; 26 helper sources/407 identities. Pins, component bytes, assets,
bootstrap and VERSION match the starting source. Public dist **2cc94f4f** and
stable/preview releases are untouched. Outgoing artwork/history/secret audits
pass (62 blobs, seven local commits); documentation receipt follows without
executable changes. No push/release, device/plugin install or server operation.

## 2026-11-08 local pluggable Reading dashboard

User approves the generic module picker, with Silverfish as first compatibility
target. Branch feature/dashboard-modules-20261108 preserves the local thumbnail
work (5e4a3468); no merge, push, release, ADB installation or server change.
Keep public beta.5/dist and stable 1.0 unchanged. No source pin, artwork, native
component, dependency, bootstrap/API1/path or VERSION change.

test_dashboard_modules covers explicit/per-screen/non-destructive bounded adds,
v1/v2 and missing-plugin normalization, late register/unregister through the
real SimpleUI registry, picker-only discovery/no preview render, custom action
set/list shapes, inherited demand without standalone enable, pagination/sizing/
nonoverlap, actual native Bookshelf render(ctx), private child/clock context,
malformed builders/freeing, native action routing, contained paint/input errors,
coalesced cell-only refresh and stale child/page/closed callbacks. Verify visible
minute hooks, suspend/park/cover, placeholders/holds/remove, native action editor,
deferred settings close refresh/no unrelated layout writes, network-card consent,
and all owned SV/EN labels/help. Existing dashboard suites cover the original
512 visibility configurations and book/cover/swipe/goal/night/colour behavior.

Optional ORBITUI_SILVERFISH_ROOT points to an external, frozen checkout's
silverfish.koplugin directory, never packaged. Freeze Silverfish 2.0.0 commit
d3da0797b6e51ee73afdb4da6745b297b3a19830. Execute its complete unmodified
traca_simpleui.lua and bookshelf_modules/traca.lua/traca_bookshelf.lua: real
registration, render geometry, clipped drawing and own-plugin opening. Stub only
the pet state/sprite/font services; don't start its main.lua or read/write a real
pet. Optional minimum/current ORBITUI_NATIVE_INPUT_DIR runs complete native
WidgetContainer/InputContainer, not just direct callbacks. ORBITUI_NATIVE_BB_DIR
and ORBITUI_NATIVE_BB_LIB exercise native FFI/C blitter clipping. This is desktop
API/pixel containment, NOT full Silverfish/Android/e-ink/font/performance proof.

Both full scripts, 43 catalogs, exact clean committed-source private ZIP/sealed
root/native reruns and source/history/art/secret audits are required. Results
are recorded below after completion. Evidence: test-results/dashboard-modules-20261108.

Final executable **7c02737e**: both full scripts pass (134 Python/four unchanged
optional source-asset skips, 111 root suites, 551 Bookshelf/zero failures/three
normal native SQLite exclusions, 13 SimpleUI files and 1,185 syntax checks).
The final sealed candidate repeats all 111 roots in Lua/LuaJIT and runs 19
ordinary/21 minimum-current native input/FFI/Silverfish cases. The exact earlier
ffa20542 candidate fails the close-during-minute-hook regression; the final
candidate does not rearm that retired timer. All 43 catalogs validate, with
unchanged upstream header warnings. No failure allowance is added.

Private same-version development ZIP **3a72094e**, 9,561,420 bytes: exact frozen
7c02737e source projection, same 2,000 public API1 paths/24 embedded helpers/407
canonical identities. Components/pins/bootstrap/assets and public beta.5/dist
remain unchanged. Outgoing history checks 37 blobs against the artwork hold;
Gitleaks scans five local outgoing commits without findings. This is NOT a beta
publication, a device install, a Bigme speed measurement or physical acceptance.
Receipt-only documentation does not rebuild or retag that private artifact.

Physical gates (no device is installed/used by this task): install Silverfish
separately in a test setup, restart, add either card through +/SV/EN menus;
resize/move across pages, tap to open/return, restart retaining layout and pet;
disable/remove the external plugin and check recovery without save loss. Test
native fonts, greyscale/colour/night, orientation, suspend/resume while a card or
editor is open, action navigation and large-library first/warm Home performance.
Confirm ordinary clocks/layouts and original cover holds/row swipes remain intact.

## 2026-11-08 local Library-GUI-inspired thumbnail reuse

User approves investigating metadata/cover reuse and implementing justified
optimizations. This is not a merge/push/release/device/server request. Baseline
d1b6754e, performance/library-cache-20261108; stable 1.0 and public beta.5 remain
immutable. Existing batched/lazy/shared text, canonical RAM/disk, hero and
exact-size thumbnail caches are retained, not credited as new work.

test_cover_thumbnail_cache executes the actual native helper and complete
warm-cover renderer. The exact baseline fails hot-entry promotion, proving its
queue is FIFO, not LRU. The new shared byte-bounded LRU uses weak source identity
so derived copies cannot pin larger canonical buffers; geometry/type/rotation/
inverse/strides must still match. Ten ordinary cases cover reuse, independent
size/identity, failure/retry, 24-colour-cover working set, 12 MiB/96-entry limits
(one oversized newest entry remains usable), surgical native invalidations/
return-nils/errors, live borrowed widgets, repeated teardown and external owners.
The loader regression verifies both explicit module adapters without eager work.

Optional eleventh case runs actual ImageWidget _loadimage/_render/free from
v2025.08 and 9040116701c888889bd35233b23b83283be66745 with real native grey/RGB
Blitbuffers, CBB/software and normal/inverse modes. Compare every output pixel
and borrowed-image lifetime, reuse and weak cdata-source collection. Native BB
scaling stands in for RenderImage's scaler: this is not MuPDF performance or
physical rendering acceptance. No source pixels, saved budgets, disk-cache/
contrast policy, metadata/reading/sync owner or installed paths change.
This also executes the complete native external-cover path with minimum/current
ImageWidget: frozen d1b6754e scales twenty times across twenty warm smaller-slot
renders; the optimized path scales once. Compare pixels and replacement stamps,
retaining fill/non-fill/standalone behavior. No measured device latency follows.

Reproduce work/reference accounting with:

    lua tests/benchmark_cover_thumbnails.lua
    luajit tests/benchmark_cover_thumbnails.lua

Mixed symbolic trace: 769 requests, baseline 389 scales / optimized 385 (four
unnecessary hot-image scales removed, not a general latency claim). After cold
source references are dropped and collected, old thumbnails keep 95 sources
representing 91,200,000 pixel bytes; the new cache keeps zero source references.
This is reference/nominal-pixel-byte accounting, NOT measured RSS or device RAM
saved, and excludes canonical buffers still legitimately held elsewhere. Both
paths scale a 24-cover colour page once each across 264 repeated requests.
For 200 larger colour copies the new cache retains 52 entries/12,480,000 bytes;
the old 96-entry queue would retain 23,040,000 thumbnail bytes plus its sources.
Fixtures use symbolic buffers, so no emulator/UI/SQLite/disk/e-ink timings follow.

Both complete scripts/catalogs and a clean committed-source same-version archive
plus sealed/native reruns must pass before readiness. Results follow below.
No ADB device is connected: Bigme first/warm Library and Manga timings, real
memory pressure/RSS, custom/contrast/night/rotation/sleep visual and touch
acceptance remain open. Do not promise faster cold library opening. No source
pin, bootstrap/API1 path, VERSION/public beta.5/dist or stable/latest 1.0 change.
Evidence: test-results/cover-thumbnails-20261108.

**Final executable candidate: 20167c742a23afe1a5d2e7c926edf1a90b4cbeb1.**
Both fresh complete scripts pass: 134 Python tests/four unchanged optional skips,
110 root files, 551 Bookshelf suites/zero failures/three normal native SQLite
exclusions, 13 SimpleUI files, 1,184 syntax files and 43 catalogs. All 110 root
files run again with the sealed root under Lua/LuaJIT. Ten new ordinary cases,
eleven with actual minimum/current ImageWidget and native buffers, pass; the
exact old external renderer reproduces twenty scaler calls and the fixed one
uses one. Retained minimum/current quick-controls/measured-font alphabet and
grey/RGB/CBB/software/inverted/Android night supplements pass. Earlier initial
full logs precede the external-cover fix and are not counted as final gates.

Private same-version archive: **9,548,338 bytes**, expanded **28,257,033**,
SHA-256
81865063f9ab712c7b37d7a56d35a9937fb06cf1b7005b0bd064d78118da75f1;
manifest d24cc9bdc3688af5c78b35b17f6e8bf1fdf760664688cdc58e3d00c1b5d2bb11.
Exact committed-source projection, the same 2,000 API1 paths/24 helpers/407
canonical identities, original artwork/bootstrap/pins/metadata/sync owners and
outgoing held-artwork/secret checks pass. Removing only the optional seams
reproduces the exact baseline component bytes. Receipt docs do not rebuild or
replace this frozen private artifact. Public beta.5/dist remains 2cc94f4f;
stable/latest 1.0 is unchanged. No push, CI run, tag, release, OTA publication,
ADB write, real-book change, server deployment or new physical acceptance.

## 2026-11-07 reviewed Bookshelf 6.3.3 / SimpleUI 3.0.3 merge

Merge-only request, including the standing audited main push and prior local
word-suggestion source, not a beta/tag/release/device/server change. Exact
targets c014b133/4426601f, imports 71894ea3/ac06c803. Retain local POT messages;
repair incoming Italian header/50 plural indices without deleting translations
or relaxing msgfmt. The changed popup kit must be regenerated in its existing
exact lazy embed; same 24 helpers/407 identities/2,000 paths/bootstrap/assets.
VERSION/public beta.5/dist and stable/latest 1.0 remain unchanged.

Nine host regressions execute actual full book-modal assembly, complete native
Arrange module/showArrange footer callbacks and actual virtual-list producer.
Check Cover text/icon crop feedback, scroll crop/HTML/resource ownership,
four sorts/metadata identity, repeated native own-save table replacement,
closed/covered/replaced/FM/path/navigation guards, native popup identity,
dismiss/reopen without reviving old callbacks, gettext labels and repaired plural
syntax. Native UIManager repaint/invert from v2025.08 and
9040116701c888889bd35233b23b83283be66745 add a tenth case:
the exact old modal fails text/icon feedback, while the new one passes. Widget
painting is a fixture; no physical glyph/panel output is implied. Retain all
word-suggestion/alphabet/tag/reader/settings/night/external-owner tests.
Upstream adds two cover-crop and two refresh-notice tests, including panel
submission and fallback-yield ordering. Full interpreter/catalog/sealed/native/
older-installer/source/history/secret/CI results are recorded below.

Physical Bigme/Boox Cover paging (tap-flash on/off), scroll/detail tabs and close,
refresh notice/shelf return, collection sorts/reordering, SV/EN fonts/keyboard,
night/sleep/rotation and actual timings remain open. Neither the MediaTek Kindle
report nor desktop tests prove a Bigme speedup. No reading data, accounts,
external sync writer, installed patch or production server is changed.
Evidence: test-results/upstream-20261107.

**Final executable candidate: 99dd847a14f5a3525a8c8f2c34fe96603a67de41.**
Both complete scripts pass on this final runtime: 134 Python tests/four unchanged
optional skips, 109 root files, 551 Bookshelf suites/zero failures/three normal
native SQLite exclusions, 13 SimpleUI files, 1,182 syntax files and 43 catalogs.
All 109 root files repeat from the sealed archive under Lua/LuaJIT. The nine
new cases pass; all ten with actual minimum/current UIManager and native dialog
Close pass in both interpreters, including the premerge failure counterfactual.
Retained native input/quick-control/measured-font alphabet, all three native
suggestion-dialog versions, Trapper/VerticalSpan, SQLite tag/series, native EPUB
archive and grey/RGB/software/CBB/inverted/Android night supplements pass.

Earlier full attempts exposed stale 6.3.2 version expectations and a test-only
single-line PO-header assumption. Update the version assertion to 6.3.3 and
exercise the real PO reader with the now-wrapped Russian header; no runtime
parser or failure baseline is relaxed. A preliminary full Lua pass preceded
the final dismiss/reopen correction and is not counted above. The final Lua
and LuaJIT logs both include that correction; all checks use the frozen candidate.

Private development-only, same-version archive: **9,542,014 bytes**, expanded
**28,238,338**, SHA-256
`79615586858a41b5ccf70ae8341c0890a46da45bf62f63308e21c129f8f7c14b`;
manifest `572382740ba3a56a9f2e49a6790caf5dcdccabbdace97dd92d17ef03e0463ce7`.
Exact committed-source projection, original 2,000 API1 paths/24 lazy helpers/
407 identities, unsquashed reviewed pins, artwork/bootstrap/sync owners and
all outgoing held-artwork/secret checks pass. Eight actual older local OTA
installers (0.1 beta5/9/29, RC2, stable1.0, 1.1 beta2/3/4) pass validation,
activation/restart/rollback/interruption/recovery/external snapshot/obsolete
cleanup. No public-HTTPS upgrade to this private same-version candidate exists.
Read-only final upstream observation sees both reviewed tips current/zero missing
commits. Main CI is verified after the audited push; logs remain in the evidence
directory. Receipt docs never rebuild or retag this archive. Public beta.5/dist
2cc94f4f, stable/latest 1.0 and maintenance/1.0 remain unchanged. No physical
device, production server, release, OTA channel, reading or external sync action.

## 2026-11-07 local search word suggestions

User confirms beta.5 alphabet visibility now works on Bigme and requests the
next Library GUI review item, local word suggestions. This is implementation
approval, not permission for a new merge/push/release/device/server change.
The reported alphabet success is not blanket font/night/rotation/sleep QA.
Independent host logic, with a minimal passive Bookshelf cache cursor, stays in
existing runtime paths. VERSION/public beta.5 ZIP, upstream pins, artwork,
bootstrap/API1, reading data and external sync owners remain unchanged.

`test_search_suggestions` covers accents/spelling/multiword completion, two-
character threshold, no mid-text/selection overwrite, no automatic book/search
launch, opt-in/SV labels, duplicate/path/large-metadata bounds, a synthetic
3,341-book vocabulary, eight-candidate turns, positive timers, typing debounce,
exact current source/filter/sort/profile scope, deleted scopes and missing caches,
retirement after close/sleep/rotation/cover/navigation/metadata/replacement,
keyboard retention and still-usable Close. The component regression exercises
the actual warm scoped cursor with filesystem access made fatal; invalidation
retires snapshots and uncached/remote/different sources cannot widen scope.

Supplement runs actual KOReader InputDialog construction and InputText edit/
Unicode cursor/keyboard APIs from the declared v2025.08 baseline, recommended
v2026.03 and current
9040116701c888889bd35233b23b83283be66745, under Lua/LuaJIT. Containers/font metrics/
buttons are fixtures; this is not native glyph shaping or physical rendering.
Fixture portrait/landscape/DPI sizes must retain input/control/keyboard room.
Full source scripts, catalogs, clean committed-source ZIP and sealed root/native
reruns are required before handoff; final results go below. Evidence:
test-results/search-word-suggestions-20261107. Physical Bigme/Boox suggestion
visibility, keyboard ergonomics, real fonts/night, sleep/rotation and device
latency/memory remain open. No device speedup or publication is claimed.

**Final local candidate: 8c6e9ec0a42f60228b909b880ac21e60007ceaa9.** Both fresh
complete scripts pass on that executable source: 134 Python tests/four unchanged
optional skips, 108 root files, 549 Bookshelf suites/zero failures/three normal
native SQLite exclusions, 13 SimpleUI files, 1,179 syntax files, 407 module-map
identities and 43 catalogs. The actual repository suite has 271 cases including
the passive cursor regression. All 108 root files repeat from the sealed ZIP
under Lua/LuaJIT. Suggestions have 14 ordinary/16 actual-dialog cases; all three
native dialog/text versions pass in both interpreters on sealed bytes. Retained
minimum/current quick-control and measured alphabet-input supplements also pass.

Development-only same-version ZIP: **9,522,853 bytes**, expanded **28,187,564**,
SHA-256 `57c9a4f752aff5e763b3789014d63c1d37346e053fecd621e11eff2423ff1f02`;
manifest `cf871c6c8e6f0be40c050d77a51390cb88a441b21d977d1f537601322ac8036c`.
Exact committed-source projection, unchanged 2,000 API1 paths/24 embedded helpers,
artwork/bootstrap/pins/sync owners and outgoing held-artwork/secret checks pass.
Public dist remains beta.5 **2cc94f4f**. This private archive is not a replacement
beta.5 release/OTA, and receipt docs do not rebuild or retag its frozen bytes.

Synthetic 3,341-book desktop checks retain about 895–975 KiB; build CPU is
61–81ms, eight-row turns <=0.46ms and prefix lookup mean <=0.004ms in these runs.
These exclude intentional cooperative timer waits, are not end-to-end latency
or Bigme results, and do not certify device font/rendering/gesture acceptance.
No push, tag, release, ADB, server deployment or external sync test is performed.

## 2026-11-07 1.1.0-beta.5 visibility-correction release

User explicitly approves push/publication after green gates. Include the local
label correction below, VERSION/docs and preview-order regression only. Repeat
both full scripts/43 catalogs on exact committed source, all sealed roots,
minimum/current input AND native TextWidget/real bundled-font sizing, native
raster/SQLite/archive supplements and eight older local installers (adding
beta.4). Require source/artwork/history/secrets, main/tag CI, exact draft/public
assets and stable/preview/latest/old-release immutability checks. Evidence:
test-results/preview11-beta5-20261107. Physical Bigme/Boox confirmation is not
inferred; no new upstream or device/server action. Stable/latest 1.0 unchanged.

**Published 2026-11-07 17:17:30 UTC**, release **437717781**, immutable source
**38cadd99f09d692f11c7cbb491e0682abfdfa8f2** / `v1.1.0-beta.5`.
Fresh full scripts pass under Lua/LuaJIT: 134 Python tests/four unchanged
optional skips, 107 root files, 549 Bookshelf suites/zero failures/three normal
native SQLite exclusions, 13 SimpleUI files, 1,178 syntax files and 43 catalogs.
All 107 sealed roots repeat under both interpreters. The alphabet suite now
has 26 ordinary/27 native-raster cases, with actual minimum/current input AND
TextWidget size/padding control flow against bundled Inter's real FreeType
line metrics/advances. Grey/RGB/CBB/software/inverse/Android, Trapper/VerticalSpan,
archive/JSON/UIManager and actual SQLite tag-index/series/Bookshelf facts/OPDS/
ornament-deck supplements pass. Font services/glyph painting remain test stand-
ins, not native glyph shaping or physical display proof. A fresh counterfactual
in each interpreter on the exact public beta.4 archive fails specifically with
"active strip has no visible letters"; fixed source passes. Earlier pre-version
Lua verification completed; its LuaJIT run was deliberately stopped before the
version bump and is not counted as a release gate. Fresh exact-source logs are
under preview11-beta5-20261107, not the preliminary visibility folder.

ZIP **9,514,172 bytes**, expanded **28,157,249**, SHA-256
`2cc94f4fc3596627f5e49ee7449b7889e00b01c2110adb94b01eb2f399d1eb03`;
manifest `366a3bbd42dd3433f9fc665d9da6a7e7c15ee47d465d12c95398cecf80d59cf1`.
The clean-commit package script reproduces it. Exact source projection/manifest,
same 2,000 API1 paths/24 lazy helpers/407 canonical identities, original artwork/
components/pins/bootstrap/external sync owners and 14 outgoing blobs pass.
Gitleaks finds no leaks in the two outgoing source commits; no raised baseline.
Eight actual older local installers (0.1 beta5/9/29, RC2, stable1.0, 1.1 beta2/3/4)
pass full validation/activation/restart/rollback/interruption/recovery/external
snapshot/obsolete-cleanup scenarios. Main/tag CI **42395143967 / 42395143921**
pass all four jobs; main LuaJIT's independent artifact validates and has the
identical runtime manifest. Draft/anonymous public assets match frozen bytes
and GitHub digests, asset IDs **721356970 / 721356971**. All **89** older releases
and **153** old tag refs remain unchanged. Preview selects beta.5; stable/latest
1.0 and maintenance/1.0 (2d77cb98) stay fixed. Public dist is verified beta.5.
Seven actual older installers (0.1 beta9/29, RC2, stable1.0, 1.1 beta2/3/4)
also pass public-HTTPS discovery/download plus full native validation/activation/
restart/rollback/interruption/recovery/snapshot/cleanup scenarios. Legacy 0.1
beta5 passes locally; its old latest-release discovery is not counted as a
preview-HTTPS check. Final public bytes remain the exact frozen ZIP. Receipt
docs never rebuild/move frozen release source/tag/assets. No ADB/device/server
action or new physical acceptance is claimed; please confirm visible labels on
Bigme/Boox with the user's actual UI font/scale/theme and interrupted gestures.

## 2026-11-07 local alphabet-label visibility fix

User reports the beta.4 margin accepts drags but shows no letters. No ADB/device
connection is used. The old scalar-font stub returned height <= 10 and tests
checked surface fills, not that any text actually painted. A realistic scaled
line-height/default-padding model reproduces zero visible letters on the exact
old beta.4 adapter. Actual KOReader TextWidget from v2026.03 and current
9040116701c888889bd35233b23b83283be66745 are tested separately against bundled
Inter's FreeType line height/ascender/advance measurements. Native size/padding control flow is
real; font services and glyph painting are test stand-ins, not native shaping
or physical e-ink proof. The old beta.4 archive fails the new visible-text
assertion; the fix passes. Preserve exact reference SHA in the evidence folder.

Owned labels use padding=0; measured regular/bold line height determines label
stride, and bounded cached size fitting handles width/height of the normal
label, selected row and large feedback. No forced-height clipping or silently
skipped oversized text. All touch positions, cover/row geometry, data producers,
source pins, settings/sync owners, bootstrap/API1 and user reading data remain.
Four new regressions assert real visible glyph calls at rest/selection, DPI and
narrow-margin fit plus stable text-cache size on repaint. Standard count is 26;
actual grey/RGB/CBB/software supplement adds the 27th. Evidence:
test-results/alphabet-visibility-20261107. Full scripts/catalogs/native/package
gates remain required. No publication, tag, push, device/server change or new
physical acceptance is inferred. VERSION/public beta.4/dist remain unchanged.

## 2026-11-07 1.1.0-beta.4 preview release

User explicitly requests the next beta with the completed local alphabet strip.
No additional upstream merge: component source/pins stay fixed. VERSION/SV/EN
release notes and preview-order regression change; full Lua/LuaJIT scripts,
43 catalogs, exact committed source/manifest/path/artwork/bootstrap/sync checks,
sealed root/native input/raster/SQLite/archive supplements, seven actual older
local installers (adding beta.3), outgoing history/secrets and main/tag CI are
gates before draft/public byte verification. Evidence:
test-results/preview11-beta4-20261107. Stable/latest 1.0, old tags and assets
remain immutable. Physical alphabet gates listed below remain outstanding;
headless automation does not imply Bigme/Boox acceptance or measured gains.

**Published 2026-11-07 15:33:18 UTC**, release **437660137**, immutable source
**b65e909819452057de158035db87dca3dde2a3cf** / `v1.1.0-beta.4`.
Fresh complete scripts pass under Lua and LuaJIT: 134 Python tests/four existing
optional skips, 107 root Lua files, 549 Bookshelf suites/zero failures/three
normal native SQLite exclusions, 13 SimpleUI files, 1,178 syntax files and all
43 catalogs. All 107 sealed roots repeat in both interpreters; 22 ordinary/
23 actual raster alphabet cases, minimum/current native input, Trapper/
VerticalSpan, grey/RGB/CBB/software/inverse/Android, archive/JSON/UIManager,
SQLite tag index/series and actual Bookshelf facts/OPDS/ornament decks pass.
Fonts remain stubbed in raster supplements; no physical shaping/timing claim.
Seven actual older native installers (Beta 5/9/29/RC2/stable1.0/beta.2/beta.3)
pass local discovery/hash/extraction/activation/restart/rollback/interruption/
recovery/external snapshot/obsolete-cleanup checks on the final package.

ZIP **9,509,281 bytes**, expanded **28,142,626**, SHA-256
`b5692f542d895e3390f42d317d515aff91fcf7e8b1000ff449fb17e0e4e71c91`;
manifest `24dfaf64f99d06e74a8087b1420fc620213611c428e39630e46db34b32cd514c`.
The clean-commit package script reproduces the frozen ZIP. Exact source
projection/manifest, 2,000 paths/API1, 24 lazy helpers/407 canonical identities,
unchanged components/source pins/bootstrap/assets/external sync owners and all
27 outgoing blobs pass. Gitleaks finds no leaks across six outgoing commits;
no raised exception baseline. Main/tag CI **42386627139 / 42386627270** pass all
four jobs. Main LuaJIT's independently built artifact validates and has the
identical runtime manifest (ZIP container encoding differs). Both downloaded
draft/anonymous public assets match frozen bytes and GitHub digests, asset IDs
**721083800 / 721083799**. All **88** older releases and **151** old tag refs
remain unchanged. Preview selects beta.4; stable/latest remains 1.0 and
maintenance/1.0 remains 2d77cb98. Public dist is the verified beta.4 bytes.
Six actual older installers (Beta 9/29/RC2/stable1.0/beta.2/beta.3) also pass
public-HTTPS discovery/download and the full native validation/activation/
restart/rollback/interruption/recovery/snapshot/cleanup scenarios. Beta 5's
local scenario passes; its older latest-release discovery is not counted as a
preview-HTTPS test. Final public runtime bytes remain the exact frozen ZIP.
Receipt documentation does not rebuild or retag the frozen release. No device/
server action; all physical alphabet acceptance gaps below remain open.

## 2026-11-07 local alphabet strip (not released)

Feature approved on feature/alphabet-strip-20261107 from public 13087a61.
test_alphabet_strip has 22 standard cases: Unicode/#/ÅÄÖ/reverse/native sort
keys and proxies, default-off/untouched geometry and settings, gesture routing,
coalesced zero-read/no-rebuild drag, release outside strip, scoped quick filters,
missing/error/partial data, real native module visual-slot mapping, fixed-profile
folder priority, actual spine cursor semantics, unsupported contexts, stale/
covered/closed/rotated/suspended owners, interrupted bubble restoration, visible
resume, first-tap ownership after reader/navigation return, dark page paint
space, owned text cleanup, landscape/tight margins and future/per-place
bilingual preferences.

Both Lua and LuaJIT pass with actual minimum/current KOReader InputContainer/
WidgetContainer modules. An optional 23rd real Blitbuffer/ClipBB supplement
passes grey/RGB x CBB/software x inverse, including IS_ANDROID=1: outside pixels
and target buffer flags stay unchanged and bubble/strip contrast remains.
These use stubbed font glyphs, not physical font shaping/screenshots. Evidence:
test-results/alphabet-strip-20261107. No source pin, bootstrap, installed path,
public dist, VERSION, user-device or server change is authorized in this turn.

Verification complete locally. Both full scripts and 43 catalogs pass: 134
Python tests/four existing skips, 107 root files, 549 unchanged Bookshelf
suites/zero failures/three normal native SQLite exclusions, 13 SimpleUI files
and 1,178 syntax files. The launch fixture now supplies/asserts the new adapter
hook; no failure baseline is raised. After the final palette/reader-return
follow-ups, frozen candidate **ce918297ab6dc95de035d036c2db209f36fd136b** repeats
all 107 sealed root files in Lua/LuaJIT, including 22 ordinary/23 raster alphabet
cases, minimum/current native input, Trapper/VerticalSpan, real SQLite tag index/
series, native archive/JSON/UIManager tags and CBB/software grey/RGB supplements.
Components themselves remain byte-identical. Six actual older native installers
(Beta 5/9/29/RC2/stable1.0/beta.2) pass local validation/activation/restart/
rollback/interruption/snapshot/cleanup scenarios on that final archive.

Private development ZIP **9,506,144 bytes**, expanded **28,133,591**, SHA-256
`55ca742e65606c8bfb5b2727d6fee2a19af573bccd0e78f03e5cc84e13b4e1b5`;
manifest `8ab1b0d6d1280adb1be401acf095d3cf46540bdb3e2811842e432d5adef5d0ae`.
Exact-source projection, original artwork, unchanged API1/bootstrap/module map/
2,000 paths/components/pins/sync owners and outgoing held-artwork/secret scans
pass. Public dist remains beta.3 SHA dbaa735a. The private archive retains the
unchanged VERSION for testing only: it is NOT a replacement beta.3 release or
OTA. No push, public release/tag, CI publication, ADB or server action. Earlier
candidate evidence is preserved under initial-e2e; receipt docs do not rebuild
the frozen private archive. Physical gates below remain outstanding.

Required physical checks: SV/EN portrait/landscape and large UI/fonts; right
margin/thumb ergonomics and short-layout letter density; Manga series boxes,
Oneshots/folders, quick filters/reverse, module grids and page-footer/dock hit
boundaries; release outside the strip, missing letters, reader/menu interruption,
sleep/resume/rotation and day/night/theme contrast/ghosting. Compare cold/warm
explicit-jump timing; automated zero-read drag is not a measured device gain.

## 2026-11-05 reviewed SimpleUI follow-up / 1.1.0-beta.3

User explicitly requests merge and publication in the separate preview cycle.
Candidate includes local Series / Volumes work plus SimpleUI 4bf2d2c5's two
reviewed fixes; Bookshelf d47edfcc has no pending commits. Five tests execute
the actual native navpager function against foreign/chooser/injected/replaced
owners and disabled preferences; existing runtime tests retain read-only patch
compatibility. Both full scripts, catalogs, exact sealed Lua/LuaJIT/native
supplements, actual SQLite tag-series/index/Bookshelf suites, old native OTA
installers, source/path/artwork/bootstrap/history/secret audits and main/tag CI
are gates, not assumed results. Evidence: test-results/preview11-beta3-20261105.
No device/server installation or physical acceptance implied. Outstanding:
SV/EN portrait/landscape Series/Volumes, first-volume preview with filters,
Stop/Close/sleep during indexing/grouping and real menu refresh/reader returns.
Stable 1.0 and its maintenance branch/assets must remain immutable.

**Published 2026-11-05 11:01:37 UTC** as `v1.1.0-beta.3`, release
**435083775**, frozen source **cac8233a88ef8f2436aa586d78b2f9f186405f8c**.
Both complete scripts pass: 134 Python tests/four existing skips, 106 root Lua
files, 549 Bookshelf suites/zero failures/three native-runtime exclusions,
13 SimpleUI files, 1,177 syntax files and 43 catalogs/zero failures. All sealed
root suites repeat under Lua/LuaJIT; actual native input/Trapper/VerticalSpan,
grey/RGB/CBB/software night and archive/JSON/UIManager supplements pass.
The series suite has 19 ordinary/20 real-SQLite cases, the tag-index supplement
passes seven, native tag search passes 48, and Bookshelf's actual SQLite facts/
OPDS/ornament decks pass 20/100/seven. The new navpager regression fails on
the pre-import source and passes after import. No exception baseline is raised.

ZIP **9,495,686 bytes**, expanded **28,099,240**, SHA-256
`dbaa735a634072aaf79f0d260dd9b43442602ce59bb651255a6fa251b1cbdb97`;
manifest SHA-256 `bf3340ad3874a2c78c0c2d067e73c000547b12dfa75cdaefb1484f78087563fc`.
Exact source projection, unchanged 2,000 API1 paths/24 lazy helpers/407 module
identities, original assets/bootstrap/sync owners and 31 outgoing blobs pass.
Gitleaks reports no leaks across the outgoing source history. Actual Beta
5/9/29/RC2/stable1.0/beta.2 installers pass local scenarios. Main/tag CI
**42014846339 / 42014845959** pass all four matrix jobs. Draft and anonymous
public downloads match frozen assets **713078387 / 713078393**. All **87** older
releases and **149** old tag refs remain unchanged. Actual Beta 9/29/RC2/
stable1.0/beta.2 installers pass public TLS discovery/download, hash/extraction,
activation/restart/rollback/interruption/recovery/snapshot/cleanup checks.
Preview selects beta.3; stable/latest remains 1.0.0 and maintenance/1.0 stays
2d77cb98. Final watch has zero pending commits for both pins. Public dist now
matches beta.3. Receipt docs do not rebuild/move frozen source/tag/assets.
No ADB/device/server action or new physical/performance acceptance is claimed.

## 2026-11-05 local tag discovery: Series / Volumes

Local feature work from public 07c1c09d, not a new publication or device test.
The focused tag-series suite covers grouping and author/profile identity,
numeric order/unknown indexes, first untagged local volume, one-shots/unknown
metadata, warm zero-SQL grouping, bounded slow turns, read-only bound-query
failure/retry, paused/retired handles, native text-priority/no-EPUB repair,
actual native initial-tab construction, remembered tab/no-rescan callbacks,
missing-first warnings, close/sleep/stop, and borrowed/owned cover aspect and
lifetime. The retained reveal suite now executes the native jump-list series
branch, pinned membership, actual selected cover/description, missing first
members and stale deferred navigation without ReaderUI.

Optional real SQLite supplement:
`ORBITUI_NATIVE_SQLITE_DIR=$PWD/test-results/upstream-20261025/koreader/common luajit tests/test_tag_series.lua`.
It creates a disposable text-only BIM fixture, exercises quoted Unicode bound
paths on the actual KOReader SQLite implementation, and compares database bytes
before/after discovery. Logs: test-results/tag-series-20261105.

Local candidate **37f2d3d304cb9a4e172bbe879fe59ac43848152c** is committed.
Both full scripts pass: 134 Python tests/four existing skips, 105 root Lua
files, 549 Bookshelf suites/zero failures/three native-runtime exclusions,
13 SimpleUI files, 1,176 syntax files and 43 catalogs/zero new failures.
The final sealed archive repeats all 105 root files under both interpreters;
the series suite passes 19 cases normally and 20 with real SQLite. Native
libarchive/JSON/UIManager tag-search supplementation passes 48 cases, and the
retained real SQLite tag-index suite passes. The native reveal suite passes
12 cases. One-commit Gitleaks scan reports no leaks.

Development-only ZIP: **9,492,169 bytes**, SHA-256
`80743ebb79f76b3a31344285d4e8f044b28d01039229ff24ce435c8b281bc5d9`.
Sealed source/manifest/recovery checks pass with exactly the same **2,000**
installed paths/API1. No upstream pin, bootstrap, resource or version change.
This is NOT a replacement beta.2 release: public dist retains SHA-256
`0d033933261b5a715c744c46b6dbf33d2ef00154f2943e60a8ab5acbd1be9dea`.
No push, public release, external message, ADB installation or server action.

Required physical acceptance remains: Bigme/Boox portrait/landscape and SV/EN
tab labels/thumbnail/long warnings, switching while checking, slow metadata
Stop/Close/sleep, one-shot and metadata-incomplete rows, returning from a pinned
series with filters, and cold/warm timings on the real manga library. No new
device speedup, unattended nightly pass or release is claimed.

## 1.1.0-beta.2 — final explicit-choice timer regression

An extra actual-picker test fails on beta.1 before publication: a pending page
selection overrides an explicit choice. Direct card/header choices now cancel
the pending timer; a captured closed-page handler cannot arm new work. Preserve
the public beta.1 tag/source, never publish its draft; beta.2 carries this narrow
fix plus version/docs. No new upstream import, assets/sync/data/boot change.
The complete beta.1 checks below remain historical evidence, not proof of this
new fix. Repeat both full scripts/catalogs, sealed/native/package/source/history/
secrets, older-installer and main/tag CI/draft/public/channel/immutability gates
on beta.2. Evidence: `test-results/preview11-beta2-20261104/`. Same 1.1 physical
new-UI gaps and hosted safety deferrals; stable 1.0 remains untouched.

Corrected candidate `3d908e4247b953196684d6b6ae88f8adccc2a41d` passes fresh full
Lua/LuaJIT scripts: 134 Python/four inherited skips, 104 root files, 549 Bookshelf
suites/zero failures/three inherited skips, 13 SimpleUI files, 43 catalogs and
1,175 syntax files. Both sealed root/native supplements, 20/100/seven actual
SQLite cases and actual Beta 5/9/29/RC2/stable1.0 local installer scenarios pass.
The new actual-picker direct-choice test fails before the fix and passes under
both interpreters afterward. No additional skip or physical test is claimed.

Frozen ZIP `0d033933261b5a715c744c46b6dbf33d2ef00154f2943e60a8ab5acbd1be9dea`,
9,482,898 bytes / 28,055,513 expanded; manifest
`96182f8f249ddc6ce42a2d734764478145240fe06077d720b693b3503715ebf1`.
Exact source projection and identical 2,000 paths/API1/24 helpers/407 identities
pass, original artwork/bootstrap/sync owners unchanged. Initial 217 new blobs
exclude held artwork; 60 commits pass Gitleaks. Public dist remains stable 1.0
during staging. Unpublished draft 433577941 is deleted only after checking its
exact target/assets; its metadata, bytes/tests and public beta.1 tag are retained.
Main/tag CI, exact downloaded draft/public bytes, stable/latest isolation,
unchanged previous tags/releases and live native installer checks remain gates.

**Published 2026-11-04 06:38:01 UTC** as preview-only
[v1.1.0-beta.2](https://github.com/komadorirobin/orbitui.koplugin/releases/tag/v1.1.0-beta.2),
release **433586379**, source/tag `3d908e42`; verified main `149fc23f`.
Main/tag CI **41786359176 / 41786359029** pass all four jobs. Downloaded draft
and anonymous public ZIP/checksum match `0d033933`; assets **708505713/708505714**.
Preview selects beta.2; stable and GitHub latest stay 1.0.0. All 86 prior
releases and 147 old tag refs (including unpublished beta.1) are unchanged.
Actual Beta 9/29/RC2/stable1.0 installers pass anonymous public-HTTPS discovery/
download, extraction/hash, activation/restart/code rollback, interrupted recovery,
external snapshots and cleanup. Fresh watch is caught up on both reviewed pins.
Public dist now holds the beta.2 bytes, with stable 1.0 retained separately.
Frozen source/tag/assets are not rebuilt for this receipt. No reader/server
changed; new 1.1 physical UI/lifecycle and timing acceptance remain open.

## 1.1.0-beta.1 — reviewed upstream, physical retest pending

Separate stage explicitly approved after stable 1.0. Sources Bookshelf `d47edfcc`
/ SimpleUI `633ffbff`; imported independently, stable maintenance/1.0 and public
1.0/RC2 stay immutable. Keep C01-C11, existing API-1/bootstrap/path/art/language
sets and sync owners. New metadata fingerprints/group invalidation preserve
cooperative read-only windows. File-date automatic jobs and folder-delete are
deferred only in the host for lifecycle/data safety, not silently enabled.
Targeted tests execute the new actual lookup/queue boundary, metadata reload,
allocation math and wallpaper late page/tab/close callbacks; the native refresh
suite covers a moved BIM after completion. Existing native tests cover the new
facts, year sort, parser, render guard, cover match and wallpaper paths.

Required: both full scripts, translations, exact lazy source parity/2,000 paths,
sealed roots/native supplements, real SQLite facts and actual older installers
including stable 1.0. Outgoing history/artwork/secrets, main/tag CI, downloaded
draft/public byte parity, immutable previous releases/tags and stable/latest
remaining 1.0 must pass before preview publication. Evidence:
`test-results/upstream-20261104/`. No physical Bigme/Boox 1.1 install or server
change. New book-menu/date/year sorting, CJK titles, wallpaper fit/night/paging,
large-library indexing, real reader-return/suspend need device testing. Expected
benefits from upstream benchmarks are not measured OrbitUI/Bigme improvements.

Exact candidate `867a1da5f6b0881f72377ec669304a40aac27679` passes both complete
scripts: 134 Python/four inherited optional skips, 104 root Lua files, 549
Bookshelf suites/zero failures/three inherited SQLite skips, 13 SimpleUI files,
43 catalogs and 1,175 syntax files. Both sealed roots/native minimum/current
input/dialog/Trapper/span, real SQLite/EPUB/UIManager and Android/frame/night/
raster supplements pass. Actual SQLite source suites separately pass 20 facts,
100 OPDS and seven ornament-deck cases. No new skip allowance. Updated test
fixtures retain the Android refresh callback (balanced table extraction), new
Critter dependencies/shadow checks and exact 24-helper/407-identity assertions.

Frozen ZIP `877ce353a2050cbc2b580a3ca1eed17b1c1868f2b27091dc0eaa271dd2732fad`,
9,480,927 bytes / 28,049,356 expanded; manifest
`4c20bc82bf71deb3a8de639e58dc0311289dfc3dea09a786ad6bc5c7f2eab12e`.
Exact source projection, all identical 2,000 installed paths, lazy helper parity,
unchanged original artwork/bootstrap/reading-sync owners and reviewed provenance
pass. All 206 initial outgoing blobs exclude held artwork; Gitleaks finds no
leaks across 58 commits. Fresh watch reports zero missing commits for both pins.
Actual Beta 5/9/29/RC2/stable-1.0 native installers pass local discovery/hash/
extraction, activation/restart/code rollback, interrupted recovery, external
snapshots and obsolete-code cleanup. Public dist is restored to stable 1.0 during
staging. Main/tag CI, draft/public parity, preview-only selection/stable/latest
1.0, previous tag/release immutability and public-byte installer checks remain
publication gates. Candidate bytes are frozen; receipts do not rebuild them.

## 1.0.0 — stable promotion of user-accepted RC2

On November 4 the user reports RC2 stable/good/ready and approves the strategy:
promote its unchanged runtime to stable 1.0, then integrate upstream separately
for 1.1 beta. This is general user acceptance and explicit stable publication
approval, not a claim that the agent ran all historical physical exit criteria.
No device/server is touched by release preparation. Record unrun model-specific,
full-library/soak/recovery and optional-integration cases honestly; status import
remains experimental/OFF. Existing RC1/RC2 test receipts are historical, not
overwritten to suggest additional tests took place.

Release gates: runtime/components/pins/assets/bootstrap byte parity with exact
RC2 `e3aa55c8`; only VERSION/release documentation/tests change. Both full
Lua/LuaJIT scripts, all catalogs, sealed/native supplements, 2,000 API-1 paths,
old native installers including RC2, exact source/hash/history/artwork/secrets,
main/tag CI, draft/public asset parity and unchanged previous releases/tags.
Stable and preview select 1.0 over RC2; subsequent 1.1 prereleases cannot enter
stable. Evidence: `test-results/stable1-20261104/`. Results are recorded below
after execution, not assumed from prior green RC2 runs.

Exact candidate `71ba334216801ab8392921963531e77d1b95a62c` passes both complete
scripts: 134 Python tests/four inherited skips, 103 root Lua files, 542 Bookshelf
suites/zero failures/three inherited SQLite skips, and 13 SimpleUI files. All
43 catalogs, 1,165 syntax files and 405 canonical identities pass. Both sealed
root runs and native minimum/current input/dialog/Trapper/span, real SQLite/
EPUB/UIManager and Android/frame raster/night supplements pass. Actual Beta
5/9/29/RC1/RC2 installers pass local discovery/extraction/hash, activation/restart,
code rollback, interrupted recovery, external snapshots and obsolete-code cleanup.

Frozen ZIP `79fec78864b901457458c7f4286475c70b1653fc4549edb767c0599f90b1d66f`,
9,444,672 bytes / 27,920,797 expanded; manifest
`321dc6f49ccd9002e21c19a34e920fe4a40d99a03b73bd8739a79c5e5903f538`.
Exact optimized source projection and all identical 2,000 API-1 paths pass.
Runtime/components/pins/artwork/bootstrap are byte-identical to RC2. Only
VERSION/README/existing release docs differ inside the package. Nine initial
outgoing blobs exclude held artwork; Gitleaks is clean. Main/tag CI and draft/
public parity/channel/old-release immutability plus public-byte native checks
remain publication gates. No new physical-reader/server test is claimed.

Published **2026-11-04 06:02:21 UTC** as stable/latest
[v1.0.0](https://github.com/komadorirobin/orbitui.koplugin/releases/tag/v1.0.0),
release **433563970**, source/tag `71ba3342`; main verification `220c7cb2`.
Main/tag CI **41782513993 / 41782513892** pass all four matrix jobs. Draft and
anonymous public ZIP/checksum match the frozen source above; assets
**708419761 / 708419760**. Both stable and preview select 1.0; GitHub latest is
1.0. All 85 older releases and 143 old public tag refs are unchanged. An unrelated
local-only Bookshelf `v1.0.0` tag (`41276cc3`) is preserved as
`upstream/bookshelf/v1.0.0` before creating OrbitUI's public tag; no old remote
tag is replaced. Actual Beta 9/29/RC2 installers also pass public-HTTPS
discovery/download, extraction/hash, activation/restart/rollback, interrupted
recovery, external snapshots and cleanup. Public dist holds those exact bytes.
Receipts do not rebuild the immutable source/archive. No reader/server changed.

## 1.0.0-rc.2 — publication checks

User explicitly requests push/publication after the local implementation and
disclosed physical-test gap. Prepare preview-only `1.0.0-rc.2`, not stable 1.0,
from `8272a042`; no new implementation or upstream import. The tested local
tag lifecycle fix/shelf-reveal behavior below is retained exactly. VERSION,
SV/EN release presentation and explicit RC2 discovery/order tests change only.
Keep reviewed pins, components/assets/bootstrap, installed path set, reading
data, cache schemas and external BookOrbit/Hardcover/MAL/patch ownership intact.
Evidence: `test-results/rc2-20261102/`.

Gates: both full scripts/translations; sealed roots/native input/SQLite/EPUB/
UIManager and presentation supplements; native older-installers including RC1
-> RC2 discovery, activation/restart/rollback/recovery; exact source/manifest/
2,000-path and outgoing history/artwork/secret audits. Main and exact-tag CI must
pass before publishing the byte-checked draft. Download anonymous public assets,
verify preview selects RC2/stable ignores it, and confirm all old tags/releases
including RC1 are unchanged. Do not rebuild the frozen package for verification
receipts. No physical device install, actual reading/sync mutation or server
deployment is authorized here. Physical sleep/wake during all 3,341 files,
Close/Continue, selected cover/description, cold/warm/parked transitions and
on-device update/recovery remain open. The earlier synthetic reproduction does
not establish the exact trigger on this device or stable-1.0 acceptance.

Exact source `e3aa55c817fe66883a33b5300a16981dd4d5d698` passes both full
scripts: 134 Python tests/four inherited optional skips, 103 root Lua files,
542 Bookshelf suites/zero failures/three inherited SQLite skips and 13 SimpleUI
files. All 43 catalogs, 1,165 syntax files and 405 canonical identities pass.
Both complete sealed root suites and native minimum/current input/ButtonDialog/
Trapper/TrapWidget/span, real SQLite/EPUB/JSON/UIManager and Android/frame night/
contrast/raster supplements pass. The 46 local-tag cases become 48 with native
supplements; nine native-method reveal scenarios and existing importer native
sidecar/decision-baseline supplements remain green. Real previous installers
Beta 5/9/29 and RC1 pass native extraction/hash, offered update (including
RC1 -> RC2), activation/restart/code rollback, truncated recovery, external
snapshot and obsolete-runtime cleanup. Old input ZIPs match GitHub digests.

Sealed RC2 ZIP
`783431f03b15e53ba91c5cc0812520a1827a9657bc9443c5f05f6199b795a11b`,
9,440,887 bytes / 27,908,346 expanded; manifest
`b9f6749dce98c766e74ba7d7e5c85c309813b8f3d4f725b2eb0c437f1521ec55`.
All 1,999 inventory hashes/sizes match the exact optimized source; exactly
the same 2,000 API-1 installed paths as RC1. Tested-fix runtime, components,
pins/assets/bootstrap/languages and the status-import implementation are
byte-unchanged. Initial audit covers 26 outgoing blobs, no held bitmap; Gitleaks
finds no secrets. Public RC1 ZIP/checksum `dfc2cced` is restored after private
packaging. Receipts do not rebuild this candidate. Proceed to audited main/tag
push, exact CI/draft/public/channel/old-release immutability gates; physical
acceptance is still open.

### RC2 publication receipt — preview only

Published **2026-11-02 10:12:48 UTC**:
[OrbitUI 1.0.0-rc.2](https://github.com/komadorirobin/orbitui.koplugin/releases/tag/v1.0.0-rc.2),
release **431307659**, `draft=false`, `prerelease=true`, not latest/stable.
Tag resolves to exact tested source `e3aa55c8`; audited main verification
descendant `e0229482` is pushed with it atomically. Main CI **41426196528** and
exact-tag CI **41426197224** pass all four matrix jobs, including Linux native
OTA checks. Draft ZIP/checksum assets **701308095 / 701308093** are downloaded
and byte-checked before publishing that same release once. Anonymous public
downloads match the sealed candidate hashes/sizes above; public dist now
matches RC2 `783431f0`, not RC1 or a private same-version verification build.

Fresh discovery advances preview RC1 -> RC2; stable remains absent. All 84
previous releases and 141 old tag refs, including RC1, remain unchanged.
After publication, native actual Beta 9/29/RC1 installers pass discovery and
download from public HTTPS assets, exact extraction/hash verification,
activation/restart/code rollback, truncated-download recovery, external
snapshots and obsolete-runtime cleanup. These are headless native tests, not
a reader installation. Final source/history/artwork/secret checks pass; no
device, real-book sync mutation or server deployment. Verification-only docs
do not rebuild/move the immutable candidate/tag/assets. Physical RC2 sleep/
full-library/reveal and all other affected acceptance gates remain open.

## RC1 tag-search stall and shelf reveal — local fix, device retest open

November 2 user report: offline tag-result modal stays at 2,090/3,341; Stop
search and Close visibly respond but perform no action after device sleep.
The screenshot is the result search, not the separate explicit index manager.
No connected ADB device; the exact on-device trigger/logs remain unverified.

Diagnostic `test-results/rc1-tag-stall-20261102.lua` injects checks into the
unchanged local-tag fixture. With 3,341 mock EPUBs, it advances 2,090 reads,
changes `_simpleui_navigation_generation` while leaving the modal shown, then
drains tasks and invokes both footer callbacks. The worker retires without
clearing the view's busy state; Stop search remains and guarded Close no-ops.
Direct native modal close works and all 2,090 written cache entries remain.
The index manager also retains a dead guarded Close after such invalidation.
Both Lua/LuaJIT pass the 38 existing cases and these two diagnostic assertions;
these assertions reproduce defects, not a fix or physical sleep acceptance.
No runtime implementation, tag/assets/release, device or user data is changed.
Do not infer a damaged EPUB or lost reading data from the frozen count.

The user subsequently requests the fix and title-tap navigation to the book's
actual shelf, selected with cover/description rather than opening ReaderUI.
Local implementation separates visible-modal lifetime from work validity.
Stale work releases busy controls/index ownership and never adopts results;
Close is always usable while its own modal is shown. Suspend pauses/checkpoints
without painting or automatic wake work; explicit Continue/Refresh reuses
successful reads. A changed navigation generation asks to reopen the page and
disables unsafe start/reread controls. Stop also settles stale work before its
queued callback notices invalidation. Existing tag cache/database schemas stay.

Local and BookOrbit tag hits recheck source/file and local membership, retire
the search, and use the normal shelf transition plus native folder/page
resolution. Selection/hero preview is set explicitly; native _previewBook can
open on a repeated call and is deliberately never used. Resolve pagination
after collapsing an expanded view; spine pages anchor the actual target, not
an estimated capacity. Unprofiled hits use the actual native folder listing
without creating permanent profiles/chips or clearing filters. Missing files,
missing/filtered targets, hidden/unavailable shelves, superseded requests and
newly active readers cannot open/select another book. Parked-reader shelves
remain supported. Long-press details and non-tag reader/search actions retain
their existing paths. New labels/help are Swedish/English.

Evidence: `test-results/rc1-tag-fix-20261102/`. Both complete scripts pass
134 Python tests/four inherited optional skips, 103 root files, 542 Bookshelf
suites/zero failures/three inherited SQLite skips and 13 SimpleUI files;
43 catalogs pass. Latest modified-root checks include 46 local-tag cases,
16 BookOrbit-tag cases and nine shelf-reveal cases under Lua/LuaJIT. Native
real SQLite, libarchive/EPUB/JSON and UIManager input supplements pass (48 local
tag cases with native supplements). A construction-time regression simulates
eager native footer evaluation:
Update must be enabled before show, while Pause/Continue stay disabled. Work
still requires a shown owner; only button construction uses the valid-view
guard without requiring the not-yet-shown modal. Reveal tests execute native profile
location, folder ordering, hydration and selected-file methods, including
repeated selection with reader opening forbidden. Native font/panel/touch,
physical sleep/wake at full 3,341 files, actual cover/description/selected-cover
layout on Bigme/Boox and real cold/warm/parked navigation still need device
retests before this RC1 blocker can be closed. No publication, device install,
reading-data mutation or server deployment.

Final private candidate `cca558c4bbfe0d957ee88bde8869342b7369e232` (after
initial implementation `8d89a04f`) passes BOTH complete scripts again, all
43 catalogs, 1,165 syntax files / 405 module identities, both complete sealed
root suites and the native SQLite/EPUB/UIManager supplements. Private ZIP
`61b90676a596462961e6aff8c7f1642fb06762dce9324a879e28abcdc6616f63`,
9,438,262 bytes / 27,899,750 expanded; manifest
`a4c3e5c7403c343c0454e822a70bc3816cc5f37189560c59fbac9fd633c174a3`.
All 1,999 inventory sizes/hashes match the exact optimized source, with
identical 2,000 installed paths / bootstrap API 1. Component sources, pins,
artwork, bootstrap, VERSION and the status-import implementation are byte
unchanged. History/artwork and Gitleaks checks pass; no leaks found. Public
dist remains original RC1 `dfc2cced`, and its tag remains `66410c3b`. Do not
publish this private same-version archive as replacement RC1. Verification-only
documentation receipts do not rebuild it. No push, tag/release/CI dispatch,
device install or server operation; affected physical acceptance stays open.

## 1.0.0-rc.1 — frozen candidate and 1.0 exit criteria

User approves the RC1 direction/feature freeze on November 2. Candidate source
starts at main `bf59c980`, retains Bookshelf `b512cd90` / SimpleUI `fdf83c7d`,
and includes the already reviewed status-reporting fix. No additional runtime
feature, upstream import, default/sync/data migration or bootstrap change.
Retiring the unavailable Bookshelf-OS inspiration source is separate monitoring
maintenance (`ffd6b56b`); the five remaining references collect successfully.
Existing settings cards/quick controls and historical attribution remain.

The user separately chooses "Publicera RC1 efter tester", with physical gates
still open. RC1 must be a prerelease in preview, never stable. Do not infer stable 1.0 approval from this preparation
or from a green CI result. Evidence: `test-results/rc1-20261102/`. No ADB device
is connected at preparation; no physical RC1 test or installation is claimed.

Automated gates: both complete Lua/LuaJIT scripts, 43 catalogs, sealed all-root
tests/native supplements, exact source/manifest/path/bootstrap/artwork/secret
audits, and older-installer upgrade/restart/rollback/recovery including public
Beta 29 -> RC1. New OTA tests require RC1 > Beta 29, RC2 > RC1, stable 1.0 > RC1,
draft exclusion and preview-only discovery. Stable release/channel state stays
unchanged. New monitor tests remove the retired source once without repeated
dashboard comments; retained mappings/pins and generic guards remain unchanged.

Exact candidate `66410c3b0f939b99f9eb7fa1990490d58caeca5a` passes both full
scripts: 134 Python tests/four inherited skips, 102 root files, 542 Bookshelf
suites/zero failures/three inherited SQLite skips, and 13 SimpleUI files. All
43 catalogs, 1,164 syntax files and 405 canonical identities pass. Both sealed
roots/native minimum/current input/Trapper/span, real SQLite/EPUB/UIManager and
Android/frame night/contrast checks pass, including 28 importer supplements and
1,080 Beta 29 decision comparisons. Native actual Beta 5/9/28/29 installers pass
upgrade/restart/code rollback, interrupted recovery, external snapshots and
obsolete-runtime cleanup; major RC1 discovery is not inferred only from new code.

Sealed ZIP
`dfc2cceda1249aa5459eafdaf136d98ae5c45bbca717e6d56d406e4f8fef6282`,
9,430,364 bytes / 27,875,101 expanded; manifest
`ca79767f43ae4481c18c01b871c3a15333d1d0859c48ef4d0d2df337f2338791`.
Exact optimized source projection, all 1,999 inventoried files and identical
2,000 API-1 paths pass. Core/adapters/components/assets/bootstrap and source
pins are byte-unchanged from reviewed `bf59c980`; only the VERSION/user docs and
monitoring configuration/tests change. Five retained reference mappings/pins
are exactly unchanged, and fresh collection succeeds. Main monitoring removal
`ffd6b56b` has green runtime CI **41396006527** and Inspiration watch
**41396007373**. Initial history audit covers 14 new blobs with no held bitmap;
Gitleaks finds no secrets. Preserve these candidate bytes through verification
receipts. Main/tag CI, draft download/byte checks, public assets, preview/stable
selection, public-byte native OTA and old-release/tag immutability remain
publication gates. No physical device/server acceptance is implied.

### Publication receipt — preview only

Published **2026-11-02 06:05:57 UTC** after the approved gates:
[OrbitUI 1.0.0-rc.1](https://github.com/komadorirobin/orbitui.koplugin/releases/tag/v1.0.0-rc.1),
release **431117603**, `draft=false`, `prerelease=true`, not latest/stable.
Annotated tag `v1.0.0-rc.1` resolves to exact candidate `66410c3b`; the
documentation-only verification descendant `a7781a9e` is pushed to main.
Main CI **41397184439** and exact-tag CI **41397184468** pass both Lua/LuaJIT
matrix jobs, including Linux native OTA. The existing draft is recovered by
numeric ID after tag lookup returns 404; no second draft or replacement is
created. Both draft assets and anonymous public HTTPS downloads match the
sealed candidate ZIP/checksum byte-for-byte. Assets **700697376/700697377**
retain the hashes/sizes above; public dist is the same RC1 bytes, not rebuilt
for documentation receipts.

Fresh release discovery selects RC1 only for preview; no stable 1.0 exists.
All 83 previous releases and 139 old tag refs remain unchanged. After
publication, native actual Beta 9/28/29 installers pass discovery and download
from public HTTPS assets, verified extraction, activation/restart/code rollback,
interrupted recovery, external snapshots and obsolete-runtime cleanup. These
are headless native installer tests, not installation on a reader. Final
source/history/artwork/secret checks pass; no physical device, real-book sync
write or server deployment occurs. All physical exit criteria below stay open.

### Physical exit criteria (all open for the exact RC1 bytes)

1. **Install and recovery:** fresh setup plus Beta 29 -> RC1 on the target
   device. Preserve settings, standalone rollback, book sidecars/history and
   optional-plugin state. Exercise real restart/code rollback and a controlled
   interrupted update with independently verified backups; never deliberately
   corrupt the user's only working installation.
2. **Everyday reading:** Home -> Library/Manga -> actual EPUB/CBZ -> native menu
   fast return to the right profile/chip/folder/page. Book details/metadata
   refresh, bookmark/end-of-book, rotation and suspend/resume, including a
   parked reader and repeated navigation. No reproduced crash, wrong-book/profile
   opening or loss/reset of reading data. Check both SV/EN controls and Close/Back.
3. **Large library:** finish a full 3,000+ EPUB tag index, not a partial counter;
   pause/resume after restart, retry errors, open AND/OR tag chips and partial/
   completed results. Record actual cold and warm Library/Manga tap-to-paint
   timings and memory; agree acceptable behavior rather than inventing a speed
   claim from a headless benchmark. Bounded memory/no repeated stalls matter.
4. **E-ink presentation:** Bigme and, separately, Boox light/dark/night, colour/
   monochrome where available, covers, cards, footer hitboxes, picker swipes,
   dock clearance and long text. Native raster tests do not prove panel quality.
5. **Optional integrations:** confirm experimental status-import results and
   the real reason for the prior 469 skips using its new details. Test native
   BookOrbit/Hardcover/MAL/patch compatibility only with explicitly approved
   isolated fixtures/sync controls; no real-book remote mutation, duplicate
   completion or forced overwrite is authorized here. Missing server extensions
   and OFF settings must remain safe. Features not accepted stay experimental.
6. **Soak/sign-off:** several days of ordinary reading on the same frozen
   candidate, with no unreviewed feature merges in between. Record actual
   versions/ZIP hashes/devices/results. Re-test affected gates after each fix;
   elapsed time alone does not close a failed or unrun item. Stable 1.0 needs a
   separate explicit decision after blocking crash/data-loss/navigation/update
   findings are resolved.

**Svenska:** RC1 innebär funktionsfrys, inte enhetsgodkännande eller stabil 1.0.
Alla fysiska punkter ovan är öppna för just RC1. Kontrollera säker installation/
uppgradering/återställning med bevarade läsdata, normal Hem–Bibliotek/Manga–bok–
snabbåtergång, bokdetaljer/metadata, bokmärken/utläsning, rotation och vila. Slutför
taggindexeringen av 3 000+ EPUB-filer, prova paus/omstart/fel och kombinerade
taggchip. Mät kall/varm öppning och minne på enheten. Prova nattläge, färger,
omslag, knappar och menyer på Bigme respektive Boox, på svenska och engelska.
BookOrbit-statusens 469 överhopp behöver en ny kontroll för sin faktiska orsak;
inget skydd får kringgås. Integrationstester använder bara separat godkända
testböcker och synkkontroller. Kör samma frysta bygge några dagars vanlig läsning;
en fix kräver omtest. Otestade punkter blir inte godkända av väntan. Publicerad
RC ska ligga i förhandskanalen; stabil 1.0 kräver ett separat klartecken.

## November 2 documentation-only upstream merge (main push only)

Fresh collection finds Bookshelf `b512cd906cc494cc8d32ed6b9bdb582c12fe1078`,
two commits after `78f582fd`; SimpleUI `fdf83c7d` already current. Complete
commit/net-diff review: only `micromodules/README.md`, no runtime implementation,
new path/asset/dependency/migration/hook change. Unsquashed import `1882a227`
is conflict-free; the pin advances separately. Every C01-C11 adaptation and
the earlier, locally tested status-reporting follow-up remain intact. This
request includes a verified main push, not a new beta/tag/OTA, server or device
operation. VERSION/public Beta 29 remains immutable.

Evidence: `test-results/upstream-20261102/`. Rerun both full scripts, all 43
catalogs, exact sealed roots and native supplements (including the 28 importer
tests with its native no-echo payload and immutable Beta 29 decision baseline).
Validate source/manifest hashes and identical 2,000 API-1 paths, no new runtime
code versus `f0769cd9`, unchanged bootstrap/assets/components except the reviewed
README. Check native older-installer upgrade/rollback and all outgoing history/
secrets before main push. Restore the public dist ZIP/checksum afterwards.
Physical reporting scroll/Close/Back/legibility and original 469 skip causes
remain unverified; no speed improvement or new visible feature is attributed
to the two upstream documentation commits. Final results are recorded below.

Verified source `c2237ca3b99fb46ebb00bd6d9a0298283b4c3473`: both full scripts
pass 133 Python tests/four inherited skips, all 102 root files, 542 Bookshelf
suites/zero failures/three inherited SQLite skips and 13 SimpleUI files. All
43 catalogs, 1,164 syntax files and 405 module identities pass. Both sealed
roots and minimum/current native input/Trapper/span, real SQLite/EPUB/UIManager
and Android/frame night/contrast supplements pass; importer supplements remain
28 cases including 1,080 Beta 29 decision comparisons. Native older-installer
scenarios from Beta 5/9/27/28 pass verified extraction, activation/restart/code
rollback, interrupted recovery, external snapshots and obsolete-runtime cleanup.

Private same-version ZIP
`be284f8139780d44de7cc2b017421badb52b094585fc72915d605d2017f92943`,
9,423,713 bytes / 27,856,571 expanded; manifest
`82330898a04fa6c1625f6eb0de306fdad19afe203f0a59f3c740744b490cc871`.
Exact optimized source projection, all 1,999 inventory sizes/hashes, identical
2,000 installed paths, unchanged bootstrap/assets/module map and provenance
pass. The merge adds no runtime code versus `f0769cd9`; existing status-report
work is the only new runtime versus public Beta 29. Initial outgoing history
audit checks 17 new blobs for held artwork; Gitleaks scans five non-merge
commits with no leaks. Fresh read-only watch finds zero missing commits in both
components. Public Beta 29 ZIP/checksum are restored byte-for-byte (`60fc00b3`).
No public release, tag, OTA channel, device or server change. Verification-only
receipts do not rebuild the private candidate. Final push/CI status follows.

Audited main push `78e67985..cb976654` completes. Runtime/source CI
**[41392861973](https://github.com/komadorirobin/orbitui.koplugin/actions/runs/41392861973)**
passes both matrix jobs, including full suites, translations, packaging and
Linux native OTA. Upstream-watch **41392861974** passes. The final pre-push
audit checks 20 outgoing blobs with no held artwork and Gitleaks finds no
secrets. This documentation-only receipt does not rebuild the private candidate
or change public dist/checksum bytes. No beta/tag/OTA/device/server publication
or physical status-view acceptance; the original 469 skip causes remain unknown.

## November 1 status-import reporting follow-up (local, unreleased)

User approves correcting the ambiguous skipped summary after Beta 29. No
import/write rule is loosened. Reports separate server-unchanged (no sidecar
read), locally equal, missing files/data, protected/uncertain, newer-local
conflicts and neutral/absent server statuses. Same-day/missing/invalid local
dates still skip safely. Legacy results never invent a new category split.
Counts-only persistence and up to 50 length-bounded basename/reason samples in
session memory; the viewer is native and read-only, with SV/EN labels. No new
installed path, bootstrap change, remote write, device/server action or release.

`test_bookorbit_status_import` extends the original decision/ownership tests
with 469-missing-sidecar and 469-equal-status reproductions, mixed results,
apply-time guard reasons, uncertain dates, partial errors, legacy/restart/account
scope, malformed counts, retained-table store privacy, sanitized UTF-8 sample
bounds and read-only bilingual viewer delegation. Worker return values are
copied to avoid assuming parent/child shared tables. Exact evidence and final
full/sealed/package checks: `test-results/status-report-20261101/`.

Verified candidate `e3f2ce14f86bdaf972bb142037c9e92466e3bc11`: both complete
Lua/LuaJIT scripts pass 133 Python tests (four inherited skips), all 102 root
files, 542 Bookshelf suites (zero failures, three inherited SQLite skips) and
13 SimpleUI files. All 43 catalogs, 1,164 syntax files and 405 module identities
pass. The importer has 26 normal tests, 28 with the pinned native no-echo payload
builder and 1,080-combination counterfactual against the immutable Beta 29
decider (same first two returns, including writes refused). Both sealed roots
and minimum/current native input/Trapper/span, real SQLite/EPUB/UIManager and
Android/frame raster/night/contrast supplements pass.

Private same-version verification ZIP
`10568ac9393f7ddfa4b466d6e54bfac4c5d7c482e66332970d39c834112b2e36`,
9,420,987 bytes / 27,847,957 expanded, manifest
`6447e864fe1288fc75ec434a5bbf6ee4eed5f1eafb82b471ecf152a5fd83baa7`,
has exactly the old 2,000 API-1 paths / 1,999 inventory entries and exact
optimized candidate-source bytes. Bootstrap/version/pins/assets/components are
unchanged. Seven new source blobs exclude the held artwork. Public dist ZIP
and checksum are restored byte-for-byte (`60fc00b3`). This private ZIP is test
evidence only: never publish it as a replacement Beta 29. Later documentation
receipts do not rebuild its bytes. No push/release/device/server operation.

Physical acceptance remains open: on Bigme/Boox run a manual status check, open
Integrations > BookOrbit > Import reading status > Status check details, verify
scroll/Close/Back, SV/EN and the actual reasons for this device's skipped files.
Headless reproductions do not establish the cause of the user's 469 skips. New
reports apply only to a newly installed build; public Beta 29 is unchanged.

## November 1 Beta 29 publication gates

The user explicitly requests a new beta after disclosure that the freshly
reviewed Bookshelf 6.2 changes still need physical Bigme acceptance. Start at
clean/pushed `86f65e71`; prior runtime/receipt CI **41351394477 / 41351698356**
and upstream-watch **41351394509** pass. Version becomes `0.1.0-beta.29`;
Bookshelf `78f582fd` and SimpleUI `fdf83c7d` stay pinned. No further runtime
implementation, module-map, asset, bootstrap, setting, sync-owner or server
change. Bilingual notes/README describe contrast/footer/swipe/night/minute
behavior and unchanged defaults. Current ADB inventory is empty; release is
a prerelease with no device installation, fresh visual/timing acceptance or
server deployment. BookOrbit status import remains OFF by default.

Evidence: `test-results/beta29-20261101/`. Rerun both full scripts and all
43 catalogs; seal the exact clean candidate, verify old 2,000-path equality,
optimized source projection and retained source/artwork/bootstrap identities.
Run both sealed roots/native minimum/current input/Trapper/span, real SQLite/
EPUB/raster/contrast and native older-beta installer checks. Audit all outgoing
history for held artwork/secrets. After main/tag CI, download and byte-check
the draft before publishing those exact bytes; verify anonymous public assets,
preview selection, native live OTA and old tag/release immutability. Record
results below rather than inferring physical acceptance from these tests.

Exact candidate **`98be962a8d8762ff1ddab3a877b392e47e9ea554`**, sealed ZIP
**`60fc00b394dc18a2567daaa4d2c8b5a2c5bbbd194e1286a8c9f23ecc8b4b14bc`**:
9,414,999 bytes, 27,826,834 expanded; manifest
`f4b1f64b29b812f60771be202e6dd0d32c2f495ed7964ee5ca358cd3d96ded43`.
Both full scripts pass: 133 Python tests/four inherited source-cache skips,
102 root Lua files, 542 Bookshelf suites/zero failures/three inherited SQLite
skips and 13 SimpleUI files. All 43 catalogs, 1,164 Lua syntax files and 405
canonical identities pass. Both sealed roots plus minimum/current native
dialog/input/Trapper/span, real SQLite tag index, native EPUB/libarchive and
UIManager input windows pass. Android/frame/CBB/software/rotation night and
four-format contrast/alpha/derived-copy checks pass on the sealed source.

Native old-installer scenarios from Beta 5, 9, 27 and 28 pass extraction/hash
verification, activation/restart, code rollback, interrupted-download recovery,
external-runtime snapshots and bounded obsolete-runtime cleanup. Exact optimized
source projection, every manifest size/hash, identical old 2,000-path set,
unchanged bootstrap/artwork/SimpleUI and no new code versus reviewed `86f65e71`
pass. Full outgoing post-Beta-28 history contains no held bitmap; gitleaks finds
no secrets. Fresh read-only watch finds zero missing commits in both components.
Keep these exact candidate ZIP bytes across verification-only documentation
descendants. Main/tag CI, draft/public and immutable-release checks follow;
no device/server change or measured physical speedup is claimed.

**Published 2026-11-01 21:59:45 UTC.** Audited main `48234e73` and annotated
tag/source `98be962a` complete; GitHub CI **41354378033 / 41354377995** passes
all four Lua/LuaJIT matrix jobs, including Linux native OTA. Draft **430882883**
contains exactly the ZIP/checksum, downloaded and byte-verified before that
same prerelease is published. Anonymous public API/ZIP/checksum match `60fc00b3`;
preview selects Beta 29 and stable remains absent. All **82** prior releases
and **137** old tag refs are unchanged. Public-byte native upgrades from Beta 9,
27 and 28 pass discovery/full inventory/hash checks, activation/restart/code
rollback/truncated-download recovery, external snapshots and bounded obsolete-
runtime cleanup. Final source/history/secret checks pass. Verification-only
documentation receipts never rebuild or replace these public assets. There
is no device install, physical acceptance, server change or measured speedup.

## November 1 Bookshelf 6.2.0 merge-only gates

Exact reviewed upstream `78f582fd8e4f2612b2d41498e6878af90d30f31e`, import
`dc77c11a`, 23 commits. SimpleUI `fdf83c7d` is unchanged/current. Hosted
adaptations preserve C01-C11; VERSION/public Beta 28 is not rebuilt for release.
Evidence lives under `test-results/upstream-bookshelf62-20261101/`.

New `test_bookshelf62_merge` covers shared menu-hook owner lifetime and later
external wrappers, real host attach/detach, custom footer reserve/dock geometry,
invisible-footer paint failure restoration/free, coalesced and stale minute
callbacks, Android/CBB/software RGB inverse restoration and SV/EN/defaults.
Optional native FFI supplements exercise real BB8/BB8A/RGB24/RGB32 pixels,
stride/alpha, raw-copy preservation and once-only/derived boost marks. Existing
native Android/frame/CBB/software/rotation/night tests retain the pre-fix
counterfactual while verifying the new native color entry point too.

Full, sealed, source/history and installer results follow when complete. The
private same-version candidate must have exactly the old 2,000 runtime paths,
unchanged API-1 bootstrap, all original artwork and SimpleUI bytes; the two
new helpers live only as exact lazy source strings in the existing map. Verify
all 43 catalog semantics. Restore the public dist ZIP/checksum afterwards.
No device/server change is authorized by this merge request. Physical Bigme
night/contrast, footer reveal/hitboxes, module-minute timing, menu flashing and
warm/cold navigation still need acceptance; no measured speedup is claimed.

Integration checks first caught stale version/embedded-count expectations and
old series/footer fixtures that lacked the new native look/default/geometry
dependencies. These retain their assertions with current native-shaped fixtures.
The all-picker swipe assertion exposed three local dialogs lacking the new hook;
production routing was completed rather than exempting them. The isolated night
fixture now loads the exact sealed lazy helper. Disk-cache tests use unique short
native temp names: parallel second-resolution names collided, and long TMPDIR
paths exceeded the deliberately tiny 400-byte fixture budget. No production
cache budget, eviction rule, skip list or assertion was weakened to pass tests.

Final private candidate **`b3fd8887ecc3d83ff1ee30ed151647708f5400e2`** seals
as **`5ff334e238bac8e602443e6bc2d9947debffaeb8851fda7c7ee33440b0333f54`**,
9,410,973 bytes, 27,815,144 expanded; manifest
`b22c75d1a4b08a193cef3d0bd93f05c8d30f5776f5f8545706a21eb825ca499a`.
Both complete `sh scripts/test.sh` runs pass: 133 Python tests/four inherited
source-cache skips, 102 root Lua files, 542 Bookshelf suites/zero failures/three
inherited SQLite skips, and all 13 SimpleUI test files. All 43 catalogs,
1,164 Lua syntax files and 405 canonical module identities pass. Both sealed
102-root runs and minimum/current native dialog/input/Trapper/span supplements
pass, including the pinned real status payload builder. Real SQLite/tag index,
libarchive EPUB, UIManager input windows, Android/frame/CBB/software/rotation
night raster and four-format contrast/alpha/derived-copy checks pass.

Every sealed file matches optimized candidate source, size and SHA; exactly
2,000 old paths, unchanged bootstrap, artwork and SimpleUI bytes. Both new
helpers match tracked source exactly and are absent as separate ZIP files.
Native old-installer extraction/activation/restart/rollback/interrupted-download/
external-snapshot/obsolete-runtime-cleanup tests pass from Beta 5, 9, 26 and 27.
Outgoing history has no held bitmap and gitleaks finds no secrets. Fresh read-only
watch reports both exact pins current with zero missing commits. Public dist is
restored to Beta 28 `3fd75c19`; this private same-version ZIP is never uploaded
as a replacement release. Verification-only documentation descendants do not
rebuild the verified candidate. Main push/CI is separate from these local gates;
no device install, public release, OTA or server deployment is performed.

Audited runtime main push is `c5656b02`. GitHub matrix/package/native-OTA
results are [41351394477](https://github.com/komadorirobin/orbitui.koplugin/actions/runs/41351394477);
upstream-watch **41351394509** passes. A documentation-only receipt preserves
the exact verified private ZIP and restored immutable public Beta 28 bytes.

## November 1 companion status server publication/deployment

Separate user authorization publishes BookOrbit Extras **v0.3.0** and deploys
the reviewed **Littex** server build, preserving that installation's existing
legacy-0101 undo implementation. No OrbitUI runtime, installed reader, version,
upstream pin, release tag or public ZIP changes in this follow-up.

Extras CI **41341624599** passes all six jobs. Exact production source
`819daf51` passes 1,567 server tests, 14 client tests and typecheck/lint/build.
Thirteen real undo database tests pass on an isolated restored copy with
outbound network blocked. Runtime migrations are byte-identical; applying the
native migrator changes none of the 177 restored table fingerprints. The fresh
pre-cutover database backup also restores all 177 tables exactly, and stopped
appdata backup matches its source. No production database restore is performed.

Healthy deployment **19:54:13 UTC**, then authenticated loopback and public
HTTPS read-status requests return the expected 198 distinct canonical rows
from 200 supplied IDs. Anonymous/invalid/oversized requests are rejected and
no-store is retained. Twelve protected reading/book/migration tables remain
unchanged after startup and API checks; no actual reading-state or Hardcover
test writes. Existing undo and unrelated containers/configuration are retained.
Normal anonymous login/Legal notices render Littex and BookOrbit attribution,
SV/EN modification notice and the complete-source link without console errors.

Full source and checksums are public in Extras 0.3.0; see its VERIFICATION.md
for exact image/source/archive hashes and the generic-0132 versus personal-0101
distinction. Physical Bigme status import, lifecycle/conflict UI and latency
remain untested. Client import stays OFF by default; no new device acceptance
or general performance improvement is inferred from server acceptance.

## November 1 Beta 28 merge and release gates

Candidate preparation starts at `8cada8ca`. Reviewed unsquashed Bookshelf merge
`ceb86a6d` integrates exact `0d976875` (two commits): only OPDS publication-year
mapping and its existing regression file change. SimpleUI remains `fdf83c7d`.
The previously local optional status importer is included, still OFF by default;
its separate server patch remains local/undeployed. All C01-C11 safeguards,
API-1 bootstrap and 2,000 installed paths remain. New fresh device acceptance
and timing are not claimed: ADB inventory is empty. Automated/sealed/native OTA,
outgoing source/history/secret and final/public checks are recorded below when
completed. Evidence: `test-results/beta28-20261101/`.

Final candidate **`e9d3e084128fe82ca3d5ef4a688c116ba72094de`**, ZIP
**`3fd75c19cd7287d8d3e9ec349df5f5bb9dba11beb55c3111ee2f7ccd685cf9dd`**:
9,376,824 bytes, 27,706,820 expanded; manifest
`c3f9ce5293a0eec3a6e54cd8810c07663b46015b8a8750b0839a3fd1e0cf43d4`.
Both complete Lua/LuaJIT scripts pass: 133 Python tests/four inherited skips,
101 root Lua files, 533 Bookshelf suites/zero failures/three inherited SQLite
skips and 13 SimpleUI files. OPDS feed reports 269 passes, zero failures.
All 43 catalogs, 1,152 syntax files and 403 module identities pass. Both sealed
101-root runs and minimum/current native dialog/input/Trapper/span checks pass;
status import includes the pinned real BookOrbit payload builder (17 cases).
Seven real SQLite tag-index cases, native libarchive EPUB, actual UIManager
input-window and native Android/software grey/RGB night/raster checks pass.
These desktop/native-source supplements are not a physical-device session.

Exact optimized source projection, every manifest size/hash and identical
Beta 27 path set pass: 1,999 manifest entries plus manifest = 2,000 files.
Stable bootstrap, assets, SimpleUI tree, module map and export policy are
unchanged. The OPDS delta is exactly upstream while existing authorization/
redirect adaptations survive. Full outgoing history has no held bitmap;
gitleaks passes. Native old-installer tests from Beta 5/9/26/27 pass extraction,
activation, restart, rollback, interrupted-download recovery, external snapshot
and bounded obsolete-runtime cleanup. Fresh read-only watch confirms both
pins current with zero missing commits. No server or device was modified.

The user explicitly approves publication despite these untested-device limits,
with the status feature OFF by default. This is a prerelease authorization,
not physical acceptance or server-extension publication. Push/CI/draft/public
byte checks follow; verification-only documentation does not rebuild this ZIP.

**Published 2026-11-01 18:38:40 UTC.** Main `f0665548` and tag/source `e9d3e084`
CI **41337249777 / 41337305703** pass both matrix jobs each, including native
OTA on Linux. Draft **430776228** is downloaded/byte-verified before publishing
that same prerelease. Anonymous published API/ZIP/checksum exactly match;
preview chooses 28 and stable remains absent. All 81 previous releases and
135 previous tag refs are immutable. Native anonymous-public-byte upgrades
from Beta 9, 26 and 27 pass full inventory/hash verification, activation,
restart/rollback/recovery, external snapshot and obsolete-runtime cleanup.
Outgoing source/history/secret audits pass. No exact-candidate device install,
physical acceptance or server/API deployment is claimed. Extras `ab47cd2`
remains local/unpushed; original private same-version ZIP is not published.
Documentation-only descendants retain the exact public bytes.

## November 1 optional BookOrbit status import (original LOCAL verification)

Final runtime source `f3aa3ff6`, private ZIP
`6ad7b4b8c4bc2c013f8aa77fb8765bf94b50b8f9a37c26da3be4112f0ab86aec`
(9,373,240 bytes), source tree `828e219d`. All 2,000 paths match the public
Beta 27 path set; 1,999 manifest records match the exact optimized source
projection and no held bitmap is present. Public dist remains `7f4d19ba`.
Both sealed status suites pass 17 cases with native BookOrbit Sidecar source.
Six native input-forwarding cases pass for both minimum/current Trapper.
All 101 final root Lua files pass; full Lua/LuaJIT runs, 43 catalogs,
1,152-file syntax and 403-path module map pass. Known SQLite/environment skips
remain, not device results. Combined server builds 1,504 files with zero type
issues. Final guarded persistence and callback failure cases are included.
Evidence: `test-results/status-import-20261101/`. This is a private test
archive, not an OTA release. Verification-only documentation descendants do
not rebuild or replace those exact bytes.

User approves the OrbitUI implementation and explicitly approves building the
read-only server extension locally in BookOrbit Extras. No release, push,
upstream import, device installation or production deployment is authorized.
Beta 27 public bytes/version/pins stay unchanged. ADB reports no connected
device; startup/return/Manga latency and native layout are NOT remeasured.

`test_bookorbit_status_import` exercises 3,000 saved matches: zero work before
the deferred startup callback, 15 GET-only batches of 200, four-sidecar maximum
per publication slice and zero sidecar reads/writes on an unchanged repeat.
It tests conservative local dates, native status mappings, neutral statuses,
malformed/unexpected/duplicate IDs, missing/inaccessible rows, unsupported
servers, cancellation/partial failures, stale accounts/credentials/links,
policy off/on, navigation/suspend/native coordinator guards, active/parked
readers, pending Undo, file/sidecar races, corrupt/missing identity, atomic
write errors, competing metadata copies and temp files. Other reading fields
remain unchanged. The nonrepairing sidecar reader never calls native
DocSettings:open; sidecars above 4 MiB, conflicting locations or symlinks are
protected rather than reparsed/repaired. Existing backups are not rewritten.

Run the same suite with `BOOKORBIT_STATUS_SOURCE` pointing at the cached exact
BookOrbit plugin 2.1.0 source `a96ff0c` for its additional real native
`buildStatePayload` assertion: an acknowledged imported completion yields no
new status upload. This is source-level integration, not a live server test.
The existing native Trapper input-resend tests cover the reused quiet worker.
Timezone checks include Europe/Stockholm and Pacific/Honolulu. Synthetic I/O
counts do not establish real hardware latency or energy use.

The exact-3.6.0 GET endpoint in Extras has strict 1..200 safe-ID DTO validation,
KOReader auth/GET/no-store controller checks, per-user/library/present/content
scope with status-only SQL selection, canonical timestamps and no side effects.
Status-only DTO/controller/service/SQL suites pass 194 tests. Combined
undo+tags+status source suites pass 1,058 tests in 44 files; server typecheck
and targeted ESLint pass. Six exact-source preparation-helper tests cover
status-only, unchanged `both`, all-three composition, complete source export,
dirty-checkout/archive protection and wrong target rejection. No database
migration, production data/credentials or external Hardcover records are used.

Before activation/publication: build/deploy the separate server addition only
with explicit approval; back up sidecars/native sync state; use synthetic test
books to verify native menus, first-tap cancellation, status badges, return
to both libraries and account/Undo protection. Measure enabled/disabled
startup and warm/cold Library/Manga with slow/offline responses. Current
cache invalidation deliberately waits for normal navigation rather than
forcing an expensive Manga/Home rebuild after each import.

## November 1 tag-index manager / Beta 27 release gates

User approves explicit all-library offline indexing and publication of pending
OrbitUI work. No new upstream import, installed slot, component pin, cache wipe,
sync writer or BookOrbit deployment. Focused tests cover a complete 3,303-EPUB
pass beyond the 400-match view cap, normal reuse/error retry, new/changed/deleted
files, forced same-run persistence and restart resume, inventory revalidation,
explicit pause/navigation/scope cancellation, single ownership, malformed/future
journal replacement, journal/per-file write failures, snapshot invalidation and
passive/native modal ownership with SV/EN controls. The native UIManager test
exercises both search and index-only cancellation with slow archive/repaint work;
the real SQLite supplement checks stamp-only prefetch, including known-empty
rows. A result list's global reread redirect and stale confirmation are tested.
Private evidence: `test-results/tag-index-manager-20261101/`. Full/sealed/package,
device, outgoing-history/secret and local/live OTA results are recorded after
they run. These focused desktop tests are not whole-library physical acceptance.

Final source **`617848a816559eac25ddbd4517a2d5de74a71144`**, exact Beta 27 ZIP
**`7f4d19ba5d544a8659c526a8ff5b8bd66e4762cc04285614dd224768ded2b05d`**:
9,359,164 bytes, 27,649,808 expanded; manifest
`eb8750dd1dfd3e4d5fe7a9fbc83d6a4d320d2f239d899b8c4fb741e174a33e06`.
Same 1,999 inventoried files plus manifest / all 2,000 API-1 slots. Exact source
projection, all hashes, retained paths/bootstrap/pins/assets and outgoing held-art
checks pass. Sequential final full Lua/LuaJIT gates pass 133 Python tests/four
existing exclusions, all 100 root Lua files, 533 Bookshelf suites/zero failures/
three existing native-SQLite exclusions and 13 SimpleUI files. Map 403, syntax
1,151; all 43 catalogs pass. Final sealed all-root/native input, minimum/current
Trapper/span, EPUB/archive and both Android/framebuffer night/raster supplements
pass: 38 regular EPUB cases, 39 with native scheduler, 40 with native archive;
12 chip cases and seven actual SQLite cases. No new skip exception. Native
older-installer OTA passes from public Beta 5/9/26 and the actual local index
candidate: preparation, restart, rollback, truncated-download recovery, external
snapshot and verified cleanup/retained data. Evidence: `test-results/beta27-20261101/`.

Bigme actual all-profile inventory is **3,341 EPUBs**, not a fake catalog. Final
sealed runtime is installed/accepted, pending=0, previous `6df633e0` retained;
all 2,000 hashes pass before activation and after testing. The preceding UI
candidate is archived recoverably outside active versions, not used as rollback.
Native settings route, portrait SV wrapped status/counts, Update, real Pause,
Continue after normal process restart, reread confirmation/Cancel, Close and
normal Home/Quit pass. Final instrumented input records actual touch/tap inside
the enabled Pause rectangle, action 2/2, then paused at 1,780 checked with
one fresh read / 1,779 cache hits, before the diagnostic's timeout. Earlier
injected Pause taps without an action dispatch are not counted as acceptance;
the bounded timeout was a safety guard, not proof of working touch. Broader
touch/repaint stress reliability remains open. There is **no whole-library
completion, full forced reread, physical panel/speedup, smart-chip keyboard/Home
pin, English-device, rotation/suspend/reader-return or Boox acceptance claim**.
The native derived DB quick_check is OK (1,781 rows, including an older isolated
fixture outside current roots). Keep the real job paused/resumable, not complete.

No document was opened. Original reader/navigation/sync flags are restored and
round-trip hashes match. History, all 50 old KOSync queue rows and BookOrbit state
are byte-identical. Keep only normal patch-manager check/readonly Hardcover goal
cache refreshes and derived tag/index progress. The diagnostic patch is inactive,
outside patches; KOReader is normally CLOSED on the final tested slot. Initial
inventory verification raced the first candidate's file transfer and is rejected;
no activation occurred until a subsequent complete 2,000-file check passed.
Do not rebuild these exact tested bytes for verification-only documentation.

**Published Beta 27:** annotated tag remains on `617848a8`; main verification
head `fd70572a`. CI **41322288961 / 41322288865** passes both interpreter jobs
on each head, including Linux native packaged OTA. Draft assets downloaded by
authenticated CLI and anonymously downloaded public assets match the sealed
ZIP/checksum exactly. Draft lookup by the REST tag endpoint returned 404;
recover the existing draft by release ID **430677833**, never create a duplicate.
The existing draft is published at 2026-11-01T15:44:00Z. Anonymous native-TLS
installation of the public bytes from public Beta 9/26 and actual local index
candidate passes discovery/download, native validation, activation, restart,
rollback, truncation recovery, external snapshot and cleanup/retained-data
phases. Preview selects 27; stable stays absent. All **80 previous releases**
and **133 old tag refs** are unchanged. No later source import/device/server
change. The normal-lua channel check lacked cjson in the host's Lua 5.5;
rerun successfully under the documented LuaJIT/native dependency environment.
These verification-only notes preserve the immutable tested/public archive.

## November 1 smart EPUB tag chips (local first stage)

User approves implementation after the feasibility proposal, starting clean at
`b99d32c2`; no push/release/import/version/device-install authorization. Existing
Bigme slot `711d507e` / `6df633e0` and immutable public Beta 26 are unchanged.
No runtime file added: integration/query/search/library-settings/host/i18n only,
with root tests/docs. Existing profile schema stores versioned tag rules; the
existing independent tag cache stores bounded derived snapshots, never book or
reading data. All-local and selected-library scopes remain distinct.

Focused cases exercise literal Unicode/punctuation/case, AND/OR deduplication,
invalid/future/empty rules, one-pass scope/origin handling, cache-only misses and
changed stamps without archive opens, guarded pill holds, staged Save/Cancel,
stable IDs, exact manual tag entry, stale/concurrent edits, scope/cache isolation,
native producer arguments, deferred visible-chip work/TTL, parked vs active
reader owners, opening guards and unrelated global-search opening, registered
source privacy and Swedish strings. The real native SQLite supplement adds a
combined AND/OR parameterization test, including SQL metacharacters and Unicode.
The actual native UIManager scheduler regression is retained (30 total EPUB
cases with the supplement), including slow-archive cancellation after repaint.

Private evidence: `test-results/tag-smart-chips-20261101/`. Initial full run
used system Python without Pillow and is rejected; use the existing isolated
Pillow environment plus sequential TMPDIR=/tmp full gates. Final full/package
results are appended after verification. No physical font/touch/footer fit,
keyboard, orientation, full-library latency, changed-file/user-refresh or Home
pin acceptance is inferred from headless tests. No new device speedup claim.

Sequential full Lua/LuaJIT gates pass 133 Python tests/four unchanged source
cache exclusions, 100 root Lua files, 533 Bookshelf suites/zero failures/three
documented native-SQLite exclusions and 13 SimpleUI files. Map 403, syntax 1,151;
43 translation catalogs pass. After the last immutable-label capture refinement,
rerun all final root tests under both interpreters, not only the focused cases.
The focused final editor/source suite has 12 cases, including the actual native
MenuHost's nested choice/summary refresh/Cancel path; 29 regular EPUB cases,
30 with the actual native scheduler, plus six real SQLite cases pass. No new
skip exception. These are desktop/native-service supplements, not a physical
reader test. Package identity/inventory follow the clean implementation commit.

Clean implementation **`9bd76331`**, private same-version validation ZIP
**`969b908fd83ca938fed44d7f7f0648def42068fc6e8c3f33411615624c1a73c8`**,
9,351,377 bytes. Native package checks, exact committed source/manifest hashes
(including the normal PO-location-only transformation), held-art exclusion and
the identical public-Beta-26 path set pass: 1,999 inventoried files + manifest,
all 2,000 API-1 slots. Eleven focused/retained suites pass against extracted
sealed runtime under both interpreters (including the 12 tag-chip and 30 native
EPUB cases); all six actual-SQLite cases also pass against those sealed bytes.
The final all-100-root reruns pass both interpreters after the last editor
refinement. No installed path, pin, component, asset, bootstrap or version change.
Public ZIP remains `6800190a`; Bigme remains on `711d507e` / `6df633e0`, normally
closed, with no device/settings/reading/server changes. No push or publication.
Verification-only descendants do not rebuild this exact validation archive.

## November 1 aggregate offline index / progressive results (local follow-up)

User explicitly proceeds beyond the already installed step-1/2 candidate.
Start clean at `56924edc`; no upstream import, push/tag/release, public ZIP
replacement, version bump, installed file slot or BookOrbit server change.
Separate lazy SQLite stores derived paths/stamps/literal tags only, under
`cache/bookshelf/orbitui_epub_tag_index_v1.sqlite3`; it never opens BIM/reading
databases. 128-path bound SQL batches replace per-file zstd reads, with actual
mtime/ctime/size validation before every hit. Transactions checkpoint <=32
successful entries and close on completion/cancel/retirement; empty tags are
known entries, not failures. A tiny independent epoch marker retires prior SQL
rows after faults/marker loss without deleting caches. No automatic background
indexer or network calls. The originating local EPUB is checked first, without
narrowing scope. Inline checked/total notices identify partial results; Stop
keeps checked matches and completed work, Refresh resumes through valid caches,
and actual opening still rechecks the file/tag. Single-book native notices and
online BookOrbit matching are unchanged.

Focused worker/UI tests cover incremental changes, failures, exact tags, owned
native progress, index hit/miss/fallback, same-stamp manual reread updates,
partial open/stop/retry/stale-scope behavior and throttled nonaliasing snapshots.
An optional real KOReader ljsqlite3 supplement exercises SQLite persistence,
empty tags/replacement, binary Unicode/literal parameterization, 128-path reads,
1,305 entries, missing-marker generations, atomic injected-commit rollback,
25ms locking and read-fault fallback without DB deletion. It is run explicitly
under LuaJIT; plain Lua reports the optional native exclusion, not a fake SQL
pass. Broader full/sealed gates and physical outcomes are recorded when done.

First actual-native Bigme worker experiment loads isolated old/new source on the
unchanged installed step-1/2 runtime, same 300 real already-cached local EPUBs:

| Run | Previous step | Aggregate index | Per-file cache reads |
| --- | ---: | ---: | --- |
| 1 | 186.3ms | 56.2ms | 300 vs 1 generation read |
| 2 | 280.4ms | 75.4ms | 300 vs 1 generation read |
| 3 | 260.1ms | 74.4ms | 300 vs 1 generation read |

Medians 260.1 -> 74.4ms (~3.5x) for this warmed 300-file worker only, with no
archive opens/skips. First index fill takes 687.7ms and 301 cache reads. A
sequential 30-file forced reread takes 622.1 vs 736.2ms, both opening 30 archives;
index writes add work, and storage is not cold-controlled. Enumeration/modal
paint are excluded. This experiment predates only origin-priority validation,
which its no-origin requests do not exercise. Do not combine its numbers with
earlier hardware/cache conditions or claim complete first-library acceptance.

Private evidence: `test-results/tag-index-20261101/`. Both automatic sync owners
are backed up/paused/hash-verified before launching KOReader. No books open in
the worker experiment. The temporary worker diagnostic is already outside
patches after normal quit; final package/UI/state restoration follows.

First source/package `5148c077` /
`01008d9bd99e9b5137db6e0f5965674a325688cd5b622a6574e4eb12ce262561`
passes both full interpreter suites, all 43 catalogs, both sealed-root suites,
five real SQLite cases and exact 2,000-path inventory/held-art/source checks.
Initial concurrent full runs collide in the upstream cache fixture's same-second
temporary directory; they are discarded, not called passing or "fixed" through
changed production code. Sequential TMPDIR=/tmp repeats pass (133 Python/four
existing skips, 99 root files, 533 Bookshelf/zero failures/three exclusions,
13 SimpleUI, map 403, syntax 1,150). New focused source has 24 dependency-free
cases plus the optional real scheduler case described below.

That first package is deliberately NOT device-accepted. All 2,000 files were
completely copied and verified before activation; bootstrap pending=0. Actual
all-profile native search (no repository/catalog fake) finds 3,342 EPUBs, with
an additional synthetic origin outside roots. Partial match/counters display
correctly. A scheduled native-footer stop at 980 files/20.45s keeps the checked
match; real Refresh revalidates that prefix and reaches 981 by 1.37s. However,
subsequent actual Stop taps/Back are not polled while slow uncached Manga
archives cause a repaint every turn. The UI queue repeats _checkTasks/repaint;
painting outlasts the 1ms continuation, so it remains perpetually due and touch
is starved. No crash and no complete-library claim. Stop this owned test process
through Android force-stop after ordinary tap/Back fail, with no book open and
both automatic sync owners paused. Preserve caches/reading/settings backups;
move its temporary diagnostic outside patches. It is not a normal-quit pass.

The repair explicitly drains the progress repaint BEFORE scheduling the next
step. A regression executes unmodified captured native handleInput, _checkTasks
and forceRePaint with primitive clock/archive/paint/input fakes (300ms archive,
8ms repaint). Old sealed source reads all three archives before polling input;
the fixed code polls after one and cancels with honest partial results. Passes
Lua/LuaJIT, with 25 focused cases when enabled via ORBITUI_NATIVE_UI_MANAGER.
This is stronger scheduler proof than the FIFO harness, but final actual touch,
corrected sealed source/ZIP/inventory, normal shutdown and restoration still
must be recorded before marking the corrected candidate accepted.

Second source/package `b9c07cff` /
`7631ca9d05da0850d3cdf4c6fa56d2d8dae95c187ae9765f43569b8f19bcd2cd`
also passes desktop/sealed/native primitive gates but does NOT pass actual
touch. All 2,000 paths are verified after copying/delta staging before activation.
Draining paint alone leaves too little time for Android's remaining frame
bookkeeping; the 1ms continuation still repeatedly becomes due before polling.
Stop via scheduled callback works, actual Stop does not. Force-stop only this
owned test again (no books open, sync paused), preserve derived rows and move
diagnostic out of patches. Do not leave this source as an accepted candidate.
The next revision reserves 50ms after a visible progress repaint, retaining 1ms
for ordinary nonpainting cached batches. Strengthen actual native-loop regression
with 5ms bookkeeping on every repaint call, even when its dirty list is empty;
this rejects the second source too. New final-package touch proof follows.

### Final local candidate and bounded device acceptance

Final source **`711d507e`**, exact sealed ZIP
**`6df633e02b10dbad03341e3fd71de94cdac6fb05916b1c5b72a5c7ddaa7c50d5`**
(`orbitui.koplugin.input-window.zip` in the private evidence folder). This
supersedes the two rejected local candidates, NOT immutable public Beta 26.
A fresh final full LuaJIT gate passes: 133 Python/four existing skips, 99 root
files, 533 Bookshelf/zero failures/three SQLite exclusions, 13 SimpleUI, syntax
1,150/map 403. Both final sealed-root suites execute 25 tag cases including the
actual native scheduler methods; five additional real SQLite cases run with
LuaJIT. Final plain Lua proof combines that final sealed/native root pass with
the preceding unchanged-component/full gate; it is not a separately repeated
complete post-window script. All 43 catalogs pass; input-window changes add no
new UI text. The strengthened regression rejects the second source too.

Archive/module/source/held-art inventory checks pass. Same 2,000 installed paths,
bootstrap, pins, assets, catalogs and public ZIP. One copied-slot inventory probe
ran before copying finished and was discarded; deltas were reapplied and all
paths verified before activation. No incomplete slot was booted. Final staging
uses a single pushed ZIP and Android unzip into an isolated staging directory,
then moves/verifies the exact slot. Before/after on-device hashes pass;
pending=0 and **known-good `2ac22d61`** is rollback, not either rejected slot.
All previous slots are retained.

The actual final query uses the real all-profile repository, no fake catalog:
3,342 total EPUBs INCLUDING the isolated synthetic origin. Diagnostic observes
scalar counts/timing/input only, with a non-reading guard opener. First checked
match is delivered at 32 files/106.1ms (callback time, NOT tap-to-paint), the
cached prefix is reused, and uncached Manga files continue. Actual injected Stop
tap is observed as native input and cancels at 1,706 files/27.457s, BEFORE the
harness's 60s timeout; checked match stays with explicit incomplete status.
Actual Refresh continues past that prefix. Actual tap on the partial synthetic
match retires work, invokes only the guard callback and returns Home; NO document
opens and scanning stops. Normal native power-menu Quit succeeds. This proves
actual touch/progressive/Stop/Resume/guarded-selection, not end-to-end reading,
whole-library completion, English device UI, rotation, panel or 1.0 acceptance.
The input window adds visible-update latency; no-paint worker measurements are
not final UI latency. Uncached Manga still reads slowly; no daemon is left to
finish the first scan. Independent index copy: quick_check OK, 1,734 saved rows,
including durable progress across the earlier forced stops.

After normal shutdown, restore both automatic sync flags and original lastdir
with targeted edits; both pushed hashes match. Retain only normal Patch Manager
check timestamp and Home Hardcover goal-cache JSON/time. The inspected Hardcover
operation is a read-only `me { goals ... }` query, not a status/progress writer;
do not claim zero network traffic. All other reader/KOSync fields match original
values. Original history, all 50 KOSync queue rows and BookOrbit sync-state file
are byte-identical across the entire experiment. No document opens. Diagnostics
are outside patches, fixtures outside library roots, KOReader normally CLOSED
with the final local slot installed. No preference/cache/reading reset, server
deployment, push/tag/release or public-byte replacement. Verification-doc
descendants must not rebuild or replace this exact tested archive.

## November 1 offline tag-search optimization (local step 1/2)

User approves the staged optimization proposal: begin with cache-aware normal
Refresh and bounded cached-entry batches, then measure before an aggregate index.
No upstream import, push, publication or version bump. No new runtime path,
cache schema/namespace, provider, background indexer or sync writer. The public
Beta 26 ZIP remains immutable.

Seventeen focused cases pass Lua/LuaJIT: existing archive/XML/cache/membership
and native progress guards plus bounded hot batches, elapsed I/O budget,
inter-turn cancellation, mixed hit/miss attempts, restart after cancellation,
ordinary Refresh (changed/new/deleted/retryable files), separately confirmed
reread-all, cancelled/stale confirmation and Swedish wording. The new timing
expectation fails against the old worker before implementation. Both full
gates pass: 133 Python/four existing skips, 98 root files, 533 Bookshelf/zero
failures/three documented SQLite exclusions, 13 SimpleUI files, syntax 1,149,
map 403. All 43 translation catalogs pass. Initial macOS-long-TMPDIR cover-cache
fixture failures reproduce unchanged; the focused suite passes 27/27 and both
full repeats use the already documented TMPDIR=/tmp. No production cover-cache
budget, assertion, source or exclusion changes.

Bigme worker benchmark uses the unchanged installed acceptance-fix runtime and
separately loaded exact old/new integration source, with isolated require
environments (no live repository/component monkey-patch). Actual native event
queue/InfoMessage, libarchive, lfs stats and zstd disk cache are used. Both scans
receive the same 300 real local EPUB paths; enumeration and result-modal
rendering are excluded. A cache-priming pass takes 1519.0ms with zero archive
opens. Alternate old/new warm runs:

| Run | Old worker | New worker | Archive opens / skipped |
| --- | ---: | ---: | --- |
| 1 | 4174.8ms | 542.8ms | 0 / 0 in each |
| 2 | 3731.7ms | 611.1ms | 0 / 0 in each |
| 3 | 3734.6ms | 561.9ms | 0 / 0 in each |

Medians 3734.6 -> 561.9ms, about 6.6x for this already-cached subset. Sequential
forced rereads of 30 paths take 3964.5 -> 1174.6ms with 30 archive opens each;
those are not controlled cold-storage samples and are not a promised reread
speedup. No whole-library first-scan, uncached Manga, tap-to-paint, memory,
physical panel, final installed-modal or 1.0 acceptance is inferred.

Final source is **`a936b718`**, sealed local ZIP
**`2ac22d61f6cdd7eeba95e35e7855b7f5479e326d60136bdf6b7bf19e391521d5`**.
This same-version development candidate never replaces public Beta 26 bytes.
All-root sealed tests pass in both interpreters; archive/compression and all
2,000 installed-path/hash checks pass. Relative to public, only the preceding
three acceptance repairs, these three host runtime files, four existing
verification/contract docs and manifest differ. Bootstrap/pins/assets/catalogs
are unchanged; held artwork is absent. Package goes into a separate version
slot, completely copied and hash-verified BEFORE activation. Bootstrap accepts
pending=0, with the preceding `4d66d68a` acceptance-fix slot as rollback; public
Beta 26's slot is retained too. All 2,000 paths verify again after normal quit.

An explicitly temporary UI harness exercises the exact sealed search/integration
source with an isolated two-synthetic-EPUB catalog, actual native modal/cells/
confirmation/progress/cache/archive, and fixture-only display labels. It never
patches the live repository or opens a document. Native SV controls show two
matches; actual Refresh requests `refresh=false`; cancelling reread confirmation
starts no new request; confirming sends `refresh=true` and returns two matches.
Close returns Home. English has headless translation coverage only. This is
native UI routing/layout proof, NOT actual whole-library enumeration/result
completion, title-metadata hydration, opening, rotation or physical-panel proof.
Those limits and first-scan latency remain open. No persistent aggregate tag
index or progressive results are implemented by these first two steps.

Both diagnostic patches are moved outside patches after normal quit; no book
was opened. Both automatic sync flags were paused BEFORE launch, then restored
with only original lastdir additionally restored. Preserve Ereader Patch
Manager's normal newer check timestamp; all other reader and KOSync fields
compare to their originals. Both pushed restoration hashes match. Original
history, all 50 KOSync queue rows and BookOrbit sync state compare byte-for-byte
before/after BOTH launches. KOReader is left normally closed with the new local
slot installed. Synthetic fixtures and recoverable harnesses remain outside
library roots/patches. No reading/cache reset or production server change.
Raw configs/results stay private under ignored
`test-results/tag-performance-20261101/`. No push/tag/release. Verification-only
descendants must not rebuild or replace this sealed tested candidate.

Additional counterfactual runs load the previous sealed runtime, relax ONLY the
test timer assertion and independently reproduce the semantic regressions:
83 scheduled per-file delays rather than 2 bounded-batch delays, and 6 archive
opens rather than 4 after retrying the one failed file through ordinary Refresh.
The old runtime fails both tests; current/sealed source passes. The first
counterfactual attempt accidentally let the test header prepend current source;
its false passes were discarded, the root selection corrected, and only the
verified old-root failures are used as regression evidence.

## November 1 acceptance fixes (local, not published)

User approves fixing the three findings below and device retesting. Exact
source is `1502f632` on `fix/beta26-acceptance-20261101`, sealed local ZIP
`4d66d68a5a74bc89e0667f997ce11c7e7b9b9f74658c6f508ac65c81794be221`.
VERSION stays Beta 26 for this explicitly local candidate; no push, new tag,
release, upstream pin or public-archive replacement. Public ZIP remains
`6800190ab077407f2fa5d42bc276ee52fdcb6ca33b44441a389fe1571f92817d`.
Evidence: private/ignored `test-results/beta26-acceptance-fixes-20261101/`.

Implementation is restricted to three runtime files:

- Assign only the widget return of the actual app pager to the container.
- Respect `sui_native` in native-widget interception, preserving progress
  identity/lifecycle while ordinary notices still use the facade.
- Route explicitly requested Android single/bulk metadata refresh through the
  existing transactional no-fork queue regardless of safe-mode preference.
  Automatic extraction still follows that preference; no preference is changed
  by code. Switching safe mode off removes automatic pending work only. Existing
  cover data survives decoder failure, coverless results or a rolled-back write.

New real-pager/interceptor/queue regression tests fail against the original
runtime and pass after the changes. Both full Lua/LuaJIT suites pass (133 Python
tests/four optional skips, 98 root files, 533 Bookshelf suites/zero failures/
three normal SQLite exclusions, 13 SimpleUI files, 1,149 syntax/map 403).
All 43 catalogs pass. The affected suites cover 22 app, 12 EPUB-tag and 29 cover
cases; the optional real SQLite commit/BLOB/rollback supplement adds the 30th
cover case. Both-interpreter sealed-root suites, native minimum/current input/
pager/Trapper/VerticalSpan and real EPUB/archive and grey/RGB/night/raster checks
pass. Primitives remain fakes where documented; these are not every physical
UI route. Packaging verifies the unchanged 2,000 installed paths, bootstrap,
source pins, translations and assets. Only the three runtime files, manifest
and verification notes differ from the public ZIP.

Physical Bigme HiBreak / KOReader v2026.07.1 results:

- Add a seventh installed app through the native picker; page 1 -> 2 and hold
  the overflow module without a crash. Restart and use page 2 again: passes.
  The original unset legacy-six preference and Settings shortcut are restored.
- Open a valid synthetic EPUB's Tags tab and read its two literal embedded
  tags: passes, progress closes and pills appear. Start full local matching and
  tap Cancel: the notice closes and the modal reports cancellation correctly.
  The full first-library scan advances its disk cache (observed 778 -> 843
  entries), but is explicitly cancelled after several minutes to continue other
  tests. **Whole-library completion/result opening/performance is not accepted**;
  do not describe this remaining slowness as the repaired identity/self-cancel
  bug, or count a cancelled scan as a result-list pass. A long literal tag also
  overflows the modal title and needs polish.
- Refresh SVG, PNG, JPEG and intentionally coverless synthetic EPUBs separately,
  first with original safe mode off, then with it temporarily on: **eight
  successful refresh invalidations**, no local-extraction warnings, process
  survives and all three covers remain visible. SVG is the opened/parked book;
  raster controls remain unopened. Covers also survive normal quit/restart.
  Safe mode is restored off. A read-only 1.3 GB BIM-cache pull is interrupted
  and named `bookinfo.safe-off.incomplete.sqlite3`; it is not a complete backup,
  restored database or evidence of a full BIM-row comparison.

Installation incident: the first activation was started before the background
ADB copy finished, producing the expected missing-module startup failure. This
is an operator staging error, not a new accepted runtime failure. Quit normally,
finish copying, verify all 2,000 paths, clear only this test attempt's boot marker
and retry cleanly. The complete candidate is accepted with pending=0; public 26
remains its rollback. Final inventory again passes all 2,000 paths. No live
component file is intentionally patched and no diagnostic patch is installed.

Sync is paused **before launch**, including the previously missed bundled
KOSync writer; the installed Hardcover writer guard is hash-verified. No KOSync
pull/push attempt appears in this run's capture. Both 50-row KOSync queue and
BookOrbit's sync-state table compare exactly to their snapshots. The local
Hardcover autolink and history addition belong only to the synthetic SVG;
filtering them yields exact original data. Every pre-existing statistics book
row and event is unchanged, all new events belong to one synthetic book, and
SQLite integrity is OK. Preserve that permitted test statistics row, not reset
the DB. Restore only selected original preferences/links/history after normal
shutdown, preserving current unrelated caches. All six pushed restoration files
are hash-verified. Fixtures/sidecar have host and outside-library device archives;
KOReader is left **closed** with the fixed local candidate installed. This is not
a remote server audit or permission to drain old queues.

Remaining baseline UI polish (stale app-editor header, partial Swedish labels,
app-picker return destination), full large-library tag results/performance,
obscured-search refresh routes, deeper safety/failure recovery and the broader
1.0 checklist remain open. No new controlled speed, memory, e-ink-panel, Boox or
release/OTA acceptance claim is made by these three targeted repairs.

## November 1 Beta 26 physical acceptance pass (blockers found)

User authorizes separate synthetic test books, backups and temporary sync
pauses, preserving real reading data. Test the exact public Beta 26 candidate
`96e10fbf9e7b4703810f87908df39a9da7bc2229`, ZIP SHA-256
`6800190ab077407f2fa5d42bc276ee52fdcb6ca33b44441a389fe1571f92817d`, on
Bigme HiBreak / Android 14 / KOReader v2026.07.1 / 1264x1680. The accepted
bootstrap reports pending=0; all 2,000 installed paths hash-verify both before
and after testing. No source/runtime fix, merge, push, release or new archive.
The earlier full publication gates are not rerun or reclassified as device
acceptance. Raw screenshots, logs, configs and databases stay private/ignored:
`test-results/device-acceptance-beta26-20261101/`.

### Findings requiring work before 1.0

| Priority | Device observation | Evidence and limits |
| --- | --- | --- |
| Blocker | Android apps module crashes with seven choices, including after restart. | Tap the rendered next-page arrow: native CrashReportActivity/process exit. A subsequent hold in the same overflow module also crashes. Restoring the original six removes the failure. |
| Blocker | Read EPUB tags leaves a persistent notice and never produces tags. | Valid embedded `bookorbit:tags` in synthetic EPUBs; notice tap cancels, process remains alive. Clickable local result-list acceptance cannot proceed. |
| High, bounded reproduction | Update metadata loses a previously displayed cover without crashing. | Both opened Alpha and unopened Beta become fallback covers; untouched Gamma retains its cover. All three use SVG covers. Other UI caches still display the original cover. Do not generalize to all EPUBs before PNG/JPEG controls. |
| Polish | App editor title/position stays stale immediately after rename/reorder. | Saved data and ordering survive restart, while current editor header still shows the previous name/index. |
| Polish | Some book-panel/pagination labels remain English in Swedish. | Examples include READING STATUS, RATINGS, Unopened and Show info. Personal saved module/book/dock labels are not translation defects. |

The input failure is isolated in unchanged
`components/simpleui/modules/module_app_launcher.lua`: its final table
expression expands both `PageNav.buildPager` returns into CenterContainer.
The second return is a plain focus-stop list, not a widget. A diagnostic copy
of the 21 existing app tests, corrected to return both pager results, reproduces
`attempt to call method 'handleEvent' (a nil value)` through the captured
official WidgetContainer implementation. The diagnostic's 22 successful
assertions include an **expected failure**, not a fixed runtime or full native
UI pass. Future regression coverage must use the real pager and input tree,
not the old single-return fake.

A separate Lua/LuaJIT diagnostic combines unchanged
`adapters/orbitui_integrations.lua` and
`components/simpleui/features/dialogs/sui_native_widgets.lua`, with primitive
UI/replacement eligibility fakes. `embeddedTagRequest` requests a `sui_native`
InfoMessage, but the interceptor replaces it with a toast without respecting
that flag. Native UIManager's top-level identity comparison cannot find the
original widget. The first scheduled step returns `cancelled` **before any
archive read**, while the replacement remains visible. This explains the
device symptom; it does not validate a repair or the post-repair tag results.

Metadata logs show refresh invalidation followed by `no-cover-fetched`, with
metadata present but `has_cover=false` / `cover_fetched=false`. Existing
`android_safe_mode=false` is preserved. The old missing-settings-method crash
does not recur. Test PNG/JPEG cover EPUBs, both safety modes, extraction/rebuild
and restart recovery before closing the cover finding.

### Physical checks that passed

- Synthetic EPUB opens, turns a page and displays book details (36 pages,
  language, format and file details) without the reported details crash.
- The native reader-menu library/close icon invokes fast-close and returns to
  the correct Fiktion profile and synthetic subfolder, not generic file manager.
- Basic Home, Library and Manga navigation and native status-area/quick-controls
  routes work. Battery/Wi-Fi controls respond; Wi-Fi settings launches the
  Android settings page, and KOReader resumes. No Wi-Fi/debug/permission toggle
  or hardware light value is changed by these checks.
- Day/night Home, Library and Manga framebuffer screenshots have coherent dark
  surfaces, readable primary text and uninverted color covers; day mode is
  restored. These are not physical-panel contrast, ghosting or refresh claims.
- Settings root category cards fit and open in Swedish and English. Swedish
  Bookshelf/cover-scope pages and app picker/settings in both languages are
  checked. Not every category/deep Back/rotation route is accepted by this pass.
- Native app discovery, add, rename, reorder and persistence work before the
  overflow input failure. Original six-app choices and Developer options
  Settings target are restored; no Android app was installed or uninstalled.

One first Manga visit after restart is about **9.4 s**, with existing debug
logging enabled; the folder-section log reports 8,523 ms and a later rebuild
833 ms. This is a single observation, not a matched A/B regression benchmark
or evidence that the earlier median improved/worsened. One RAM snapshot is
not a leak/stress test. Earlier optimization measurements below still belong
to their exact earlier candidate.

### Reading data, sync incident and verified restoration

Back up selected complete configuration/history files and the statistics DB
while KOReader is closed. A separate large cache/settings pull was interrupted
and is explicitly marked incomplete; it is **not** the configuration backup.
Use three generated EPUBs with no real ISBN/server IDs and original SVG covers.
Only Alpha is read. SQLite integrity is OK afterward; every pre-existing book
row and reading-event row is unchanged, with exactly one new synthetic-book
row. Do not restore the entire statistics database or reset real history.

BookOrbit auto-sync is paused before reading, and the installed Hardcover
writer guard is verified. A separately bundled legacy KOSync plugin was
initially overlooked: its existing auto-sync/page interval caused a failed
pull and failed 5.55% synthetic-book push before it was paused. One retry row
was queued. There is no acknowledged successful remote test write, but do not
claim no attempted network writes or a server audit. Hardcover also created a
local fuzzy autolink for the fixture despite no successful writer sync.

After normal shutdown, compare structured tables and independently match the
fixture checksum: all 50 pre-existing KOSync queue rows, all pre-existing
Hardcover records, and all old history entries/order are unchanged. Remove only
the owned fixture queue/history/link additions, using snapshots only after
proving they equal those targeted cleanup results. Preserve the older KOSync
queue and BookOrbit's three already-waiting changes; do not drain or permanently
disable either writer without a separate user decision.

Restore original BookOrbit/KOSync auto-sync, Swedish language, last-book pointer,
font history, menu tab, library chip/page/cursor and unset legacy app list.
Preserve unrelated cache/updater state. All six prepared restoration files
match their device SHA-256 hashes. Archive the fixture folder/sidecar outside
library roots and keep a host copy; the permitted synthetic statistics row
remains. Leave KOReader normally **closed**, so restored sync does not drain
queues as part of testing. The exact public runtime and rollback slot remain
unchanged; no diagnostic runtime patch is installed.

### Still open

Repair/retest the two blockers and cover refresh first. Then complete native
tag load/cancel/result selection, real-pager app input/empty/reset/remove,
raster-cover/safe-mode controls, broader deep-menu/Back/SV/EN layouts,
Manga/CBZ reading and close paths, bookmark/end-of-book, rotation/suspend/resume,
repeated-navigation/memory tests, optional live integrations with explicit
write-safe fixtures, physical OTA interruption/recovery, and another device
(particularly Boox). This pass is not a 1.0 sign-off.

## Automated

### Beta 26 publication (November 1)

Public candidate/tag **`96e10fbf9e7b4703810f87908df39a9da7bc2229`** /
**`v0.1.0-beta.26`** publishes Bookshelf 6.1.1 (`c686f5a3`) and the previously
local Beta 25 changes below. SimpleUI remains `fdf83c7d`. Both full Lua/LuaJIT
gates pass: 133 Python tests/four optional skips, 98 root files, 533 Bookshelf
suites/zero failures/three normal SQLite exclusions, 13 SimpleUI suites,
1,149 syntax checks and 403 module identities. All 43 catalogs pass. The initial
long macOS temp prefix fails the upstream 400-byte cache fixture; the documented
`TMPDIR=/tmp` fixes that test environment and both full suites are rerun. No
runtime cache budget, assertion or skip changes are made.

The new picker test executes actual native LibraryModal refresh, not an
extracted shape assertion, in portrait/landscape/Bigme geometry; it fails before
the 6.1.1 fix. Both-interpreter sealed-root suites and minimum/current native
input/Trapper/TrapWidget/VerticalSpan, real EPUB and CBB/software raster suites
pass. Actual Beta 5/9/24 and local Beta 25 native installers pass full inventory,
activation/restart, missing-module/truncated-download rejection, code rollback
and cleanup preservation. Live anonymous TLS upgrades from Beta 9/24/local 25
pass after publication. Main/tag CI 41290954328 / 41290954313 pass all four jobs.

ZIP SHA-256 `6800190ab077407f2fa5d42bc276ee52fdcb6ca33b44441a389fe1571f92817d`;
9,316,969 bytes / 27,516,914 expanded, unchanged 2,000 API-1 installed files.
Exact source projection, old path/asset/bootstrap/module-map equality, held-art
history and Gitleaks audits pass. Draft/public downloads and both GitHub asset
digests match. Preview selects 26; stable stays absent. The 79 previous releases
and 131 old tag refs remain immutable. Evidence: `test-results/beta26-20261101/`.

At publication ADB is disconnected; the subsequent physical pass above records
final-package verification, partial acceptance and new blockers. Earlier measured
results below belong to their exact earlier candidate. Metadata extraction/
filter-result and broader deep-menu/rotation/sleep/Boox checks remain open. The
user explicitly authorizes this beta despite the old publication pause; this
does not turn those gaps into passes. The external Undo fix is separately
published in Ereader/Extras 0.2.1 and does not change past history or deploy a
server. Verification-only documents must never rebuild the published archive.

### November 1 Bigme library performance pass (local device candidate)

Final tested source is `6271a6f296b2b62368f2944d3b1d7699d3efdaf1`, ZIP
`443fa966cde4df35ce86126b5dd23d9c3c1e04efe68244b8d080eab7af267c4d`.
9,310,576 bytes / 27,499,914 expanded, unchanged 2,000 API-1 installed paths;
all 1,999 manifest records and the manifest itself hash-verified on device.
Bootstrap accepts this slot with pending=0 and retains the b9d423f2 predecessor.
No upstream merge, push, tag, release or OTA publication. Verification-only
documentation descendants must not rebuild/replace these exact tested bytes.

Both complete suites pass: 133 Python/four existing optional skips, 98 root
Lua files, 533 Bookshelf/zero failures/three normal SQLite exclusions, 13
SimpleUI files, syntax 1,149/map 403. All 43 catalogs, sealed-root/native input,
EPUB/libarchive, grey/RGB/CBB/night/tilted-cover and Beta 5/9/24 native OTA,
recovery/rollback/obsolete-code cleanup pass. Minimum/current full native
Trapper/TrapWidget and VerticalSpan supplements pass both interpreters against
sealed source. Exact source projection, bootstrap, resource/source-pin and
outgoing secret checks pass. Private evidence: `test-results/device-performance-20261101/`.

Device is Bigme HiBreak, KOReader v2026.07.1, 1264x1680, plugged in at 100%.
Compare the shortcut-only accepted runtime against c33b93ab/b9d423f2 with the
same profiles, chips, pagination, covers, safe-mode preference and debug logging.
No cache clearing. The temporary method/call-site observers are removed from
`patches/`; instrumented processes are excluded. Timings are tap-to-rebuild,
not physical panel-settling or end-to-end book-open measurements.

| Operation | Baseline | Optimized, before the later UI tests |
| --- | --- | --- |
| First Manga profile visit per process | median 15,760 ms, n=3; 14,887–17,070 | median 6,175 ms, n=3; 5,015–6,795 |
| Fresh-process Library first, matched order | 1,669 ms, n=1 | 732 ms, n=1 |
| Warm Manga | median 215 ms, n=9 | median 227 ms, n=18; no improvement claim |
| Warm Library | median 75 ms, n=8 | median 50.5 ms, n=16; small sample/setup-specific |

Returning to the old runtime after the first optimization restores ~14.9-second
Manga opening (A/B/A control). A legitimate metadata-refresh invalidation still
causes a separately reported 5,902 ms derivation; do not hide it in warm samples
or skip invalidation. Final UI smoke is faster again (~1.35 s), but its book/
metadata state changed, so it is excluded from the fixed-state comparison.
Do not infer reduced RAM, physical e-ink refresh gains or universal device speed.

Physical final checks: all five category cards fit and open their matching
Swedish categories; Back reconstructs the cards. Quick controls open from the
native settings route and battery/clock status areas; Wi-Fi and Battery Close
work without outside taps. Light/network/debug settings are not changed.
Actual Android module long-press, retained six choices/Developer options target,
UTF-8 launcher discovery and picker cancel work; add/remove/reorder persistence
is still headless-only. English catalogs/layout proxies pass, not a switched
English-device session. Not every deep submenu/rotation/sleep path is accepted.

Remaining observations: Ereader Patch Manager's independent startup DROP worker
can still consume its first tap. The native localized datetime formatter shows
an incorrect November label; native power flags report not-charging at 100%
despite AC. These owners/preferences are unchanged. The ordinary protected OTA
cleanup removed 4,253,088 bytes of obsolete code; active/rollback code and host
archives remain. Separate metadata-refresh result acceptance remains open.

Test incident: a menu-exit coordinate unintentionally opened one local book at
its cover; reflow reopened the same file. Native statistics/history and optional
sync therefore may include that opening. The installed undo record is already
registered/done; no manual history/database/server reset was attempted. Preserve
the private evidence and request the user's direction for targeted repair. Do
not claim this session made no reading-state changes or that Undo succeeded.

`test_library_performance` covers shared text derivation, independent nested
scope records, all native invalidations and original nil returns, replacement
rows/batches, TTL expiry, failure/error identity/retry, 4,096-entry eviction and
idempotent hooks. Its real repository fixture exercises profile folder sections
followed by global series-box lookups without a second derivation. The actual
label method/protected cover-grid pin verifies text-only flags and restoration
after errors. Device-observed main-menu labels have explicit SV/EN checks.

Physical baseline is the accepted shortcut-only Beta 25 runtime, not the newer
local app-management ZIP. Preserve the same profile/chip/page/layout/covers,
Android safe-mode false and debug level; separate first process visits from
warm loops. Temporary method/syscall counters are diagnostic only: compare
before/after without that patch active and distinguish tap-to-first paint from
synchronous rebuild and post-paint work. Do not clear library caches or alter
reading status to manufacture a cold result. All raw logs/screenshots remain
ignored under `test-results/device-performance-20261101/`. No release is
authorized. Final suite/package hashes and physical results follow after tests.

First performance candidate `7a19786c` passes both complete suites, 43 catalogs,
sealed/native and exact unchanged 2,000-path checks. Physical Manga first-open
is 6.2 seconds versus baseline 15–17; returning to the old runtime yields 14.9
seconds. Warm Manga does not improve; a metadata refresh causes a separately
reported ~5.9-second rebuild. Preserve c33b93ab ZIP/log evidence before staging
the next candidate. Native v2025.08/current full Trapper + TrapWidget tests
cover quiet cancellation forwarding Tap/Hold/Swipe/PanRelease exactly once,
worker/FD cleanup and unchanged visible-download modal cancellation, on both
interpreters. The new input test fails with the previous false-label call.

Physical `9ae7cb15` review exposes one-page category-card fallback at provisional
pager cleanup: native VerticalSpan has no free method. The corrected fixture
must reproduce it before guarding that call; retain actual LibraryModal and
optional unmodified minimum/current spans, repeated refresh, SV/EN, paging,
rotation and Back. A separate Ereader Patch Manager startup DROP worker remains
an external input issue, not an OrbitUI fix or a benchmark trial.

### Configurable Android apps (unpublished Beta 25 candidate)

`test_android_app_launcher` loads the full actual module, not an extracted
factory. Twenty-one Lua/LuaJIT cases exercise native widget/menu/JNI boundaries:
legacy/fresh/custom-page/empty selections, explicit native-store writes only,
cancel/invalid/manual/duplicate/stale actions, rename and live named-neighbour
ordering, confirm/remove without uninstall, Settings removal/re-addition with
retained Developer options target, UTF-8 discovery/sort/dedup, frame/error cleanup,
bounded discovery/selection, no paint-time query, narrow-width paging and no
page-turn preference writes. Actual SV/EN catalog lookups cover every new label.
JNI/primitive widgets are fakes; these are not physical Android picker tests.

Repeat both full suites, all catalogs and sealed/native/package verification.
Keep all 2,000 installed API-1 paths and previous bootstrap/assets/pins unchanged.
Physical acceptance remains open while ADB has no connected device: long-press
the actual module, select a new installed app, cancel/add/rename/reorder/remove,
verify no uninstall, empty/reset/restart, extra/narrow-layout page arrows and
the existing Settings icon destination. Do not replace live code under a running
KOReader or publish while the earlier metadata-result acceptance is unresolved.

Candidate `3e52650b` passes both complete final gates (133 Python/four optional
skips, 96 root Lua files, 533 Bookshelf/zero failures/three normal SQLite skips,
13 SimpleUI, syntax 1,147/map 403), all 43 catalogs and sealed-root/native
input/EPUB/raster supplements. Actual Beta 5/9/24 native OTA/recovery/cleanup
passes. Exact source/path/bootstrap/pins/assets/history/held-art/Gitleaks checks
pass. ZIP SHA-256
`233d7a61cea392b3feb577dca10554d65ce73a5ceb6fdb6c5cff0207f180facc`,
9,304,185 bytes / 27,482,431 expanded / same 2,000 installed paths. Evidence:
`test-results/beta25-20261031/android-apps/`. The known ADB port refuses a
reconnect; physical app-picker/hold/paging acceptance is still open. No install
or publication. Verification-only docs never rebuild these tested bytes.

### Beta 25 Android metadata-refresh fix

The user-provided live ADB reproduction on Bigme / KOReader v2026.07.1 proves
the missing `nilOrTrue` call at Android cover adapter line 10. The corrected
cover-test fixture first reproduces that exact error. The actual component
loader, settings store and storage adapter now test safety-policy reads for
unset/on/off/non-Android without changing preferences or loading the editor.
Both affected suites load the adapter/store from `ORBITUI_TEST_ROOT` when
checking sealed bytes. All 26 existing queue/row-preservation/cancel/failure
cases remain required. Repeat the full interpreter/package/catalog/native-OTA
gates and perform the approved physical metadata-refresh test before publishing
the exact Beta 25 candidate. Keep unrelated Bigme/Boox acceptance gaps open.

The additional approved device-local Settings shortcut uses the real App
Launcher module, menu callbacks and previously built tap widgets over fake
primitive widgets/JNI. Check absent/unknown values retain normal Settings;
only explicit opt-in uses the public Developer options action. Verify one
preference write/flush, reversible choice, shared scope across Home pages,
unchanged Settings artwork and other five apps, and real SV/EN translations.
Physical acceptance must launch from the actual SimpleUI icon, not merely
`adb am start`; verify Developer options > Wireless debugging without toggling
any system switch. The earlier public-action preview is not this final test.

Candidate `2fdd1e97`, ZIP SHA-256
`3115c35d49175230f46b5f96a155bb4296109c227118210b1b3e9daefc485f46`, passes both
full gates (133 Python/four skips, 96 root Lua files, 533 Bookshelf/zero failures/
three SQLite exclusions, 13 SimpleUI, syntax 1,147/map 403), all 43 catalogs,
sealed-root/native input/EPUB/raster, actual Beta 5/9/24 native OTA and exact
source/path/history/held-art/secret audits. Device ZIP/all inventory hashes match;
startup accepts the new runtime and retains Beta 24 rollback. Actual SimpleUI
icon > Developer options > Wireless debugging passes without changing system
switches; destination persists after another launch without the removed setup
helper. One physical Refresh metadata returns without the original crash and
retains the process, but the selected book leaves the current filtered page.
Do not claim extraction/filter acceptance from this alone. Existing Android
safe mode is explicitly false and untouched; physical local-safe-mode behavior
and the user's original-book check remain open. No publication yet. Evidence:
`test-results/beta25-20261031/settings-shortcut/`. See MERGE_LOG for details.

### Beta 24 publication

The user explicitly requests push/publication of the reviewed Bookshelf 6.1
merge from clean `bfd9a9d9`. VERSION becomes `0.1.0-beta.24`; existing release
documents gain SV/EN notes without a new installed path. Runtime code, source
pins, API-1 bootstrap and resources remain byte-identical to the verified merge.
Repeat both full interpreter gates, 43 catalogs, sealed all-root/native input/
EPUB/raster tests, exact source/path/history/held-art/Gitleaks checks and actual
older native OTA upgrade/recovery/rollback before publication. Verify exact
draft/public bytes and live anonymous application-TLS upgrades, unchanged old
releases/tags and preview-only channel selection. See MERGE_LOG for results.
The physical popup/editor/cache acceptance list below stays open.

Beta 24 is now public at `6532b06b` / `v0.1.0-beta.24`, published
2026-10-31 20:51:49 UTC, prerelease true. Both full gates pass 133 Python/four
unchanged skips, 95 root Lua files, 533 Bookshelf/zero failures/three SQLite
exclusions, 13 SimpleUI, syntax 1,146/map 403 and all 43 catalogs. Sealed-root,
minimum/current input, native EPUB and Android/non-Android night/tilted-cover
checks pass. Actual Beta 5/9/23 native upgrade/recovery and live anonymous
application-TLS upgrades from Beta 9/23 pass. Exact source/path/history/secret/
draft/public checks pass; main/tag CI `41240494963` / `41240495034` are green.
Preview selects Beta 24, stable stays absent, and all 78 old releases/assets
and 129 tag refs remain unchanged. Evidence is in `test-results/beta24-20261031/`;
verification-only docs never rebuild published bytes. These are headless tests,
not physical popup/editor/cache acceptance on Bigme/Boox.

### October 31 Bookshelf 6.1 reviewed merge (not a release)

Targets: Bookshelf `7ff93b9d`, SimpleUI `fdf83c7d`; VERSION stays Beta 23.
`test_bookshelf61_merge` checks all 20 exact embedded helpers, module identities,
real scaled-font/bold-clone callbacks, default no-hook behavior and new SV/EN
labels. Adapt prior editor tests to the actual page model, not old row shapes:
legacy unset views, OPDS restrictions, all-cover read-only settings, caption/
binding ownership, cover-size clamping and ornament overrides. Complete native
Tags, LibraryModal, icon picker and keyboard-first-focus tests retain real
owners over the existing font/widget boundary. Native disk-cache tests cover
independent budgets, free-space caps, last-use recency, orphan preference,
bounded cancellation, failed deletion/write accounting and exact session tally.
Use `TMPDIR=/tmp` locally for upstream's fixed 400-byte cache fixtures: macOS's
long per-user temp prefix can itself make one fixture exceed the 85% target.
Do not change production budgets or weaken assertions to accommodate it.

Run both full interpreters, all 43 catalogs, exact source/path/held-art/secret
audits, sealed all-root and native EPUB/input/RGB/grey/CBB owners, and an older
native API-1 upgrade/recovery/rollback. Development ZIPs never replace Beta 23.
Physical Bigme/Boox acceptance: new popup tabs/status/Tags, all menu close/back
paths, profile/chip edits and live reorder, font scaling, night/day and rotation,
reader return, folder/MAL actions, cache reuse after restart and low-space
behavior. No device speedup or visual correctness is inferred from headless tests.

### Beta 23 publication

The BookOrbit controls are public in `v0.1.0-beta.23`, exact candidate
`51f63ed9`. Both full interpreters pass 133 Python/four unchanged skips, 94
root files, 487 Bookshelf suites/zero failures/three normal SQLite exclusions,
13 SimpleUI files, map 396 and syntax 1,091. All 43 catalogs pass. All 13
policy/help cases and 16 Tags cases pass, including actual English/Swedish
extras-help callbacks. The bundled Python/Pillow runtime resolves an initial
environment-only missing-PIL error; no new skip or exception is introduced.

All sealed root/native EPUB/input/dialog/raster cases pass. Native actual
Beta 5/9/22 installers and live anonymous application-TLS upgrades from Beta
9/22 pass full verification, activation/restart/code rollback, truncated
download, external snapshot and interrupted cleanup/retained-data checks.
Main/tag CI `41211382356` / `41211383347` pass all four jobs at that candidate.
Exact source/path/history/held-art/secret/draft/public byte audits pass. The
same 2,000 API-1 paths, pins, bootstrap, assets and languages remain. Preview
selects Beta 23; stable stays absent; all 77 prior releases/assets and 127 old
tag refs are unchanged. Digest, metrics and evidence are in MERGE_LOG and
`test-results/beta23-20261031/`. Verification docs never replace tagged bytes.

These are not physical-device tests or a BookOrbit deployment. Bigme/Boox
settings/source-switch/refresh/input/Back/sleep/rotation/reader-return and
optional authenticated live tag API acceptance remain open.

### BookOrbit settings and optional extras (Beta 23)

`test_bookorbit_controls` executes actual Want provider queue/subprocess paths
with fake transport/storage. It covers passive settings inspection, default
compatibility, independent switches, master off/on, real menu callbacks,
deferred Home/shelf invalidation without navigation reset, persisted-source
fallback gating, rejection before scheduling, retirement after requests were
sent, unchanged-membership timestamp durability and SV/EN names/help without
global gettext changes. `test_bookorbit_tags` additionally confirms online
switches retire a session and leave only the independent offline Tags section.
Keep the real native Tags/modal/settings/dashboard suites, not a string-only
mock of the UI. Physical source refresh, fonts, paging, touch/keyboard/Back and
reader return on Bigme/Boox remain required. Never interpret an already-sent
server write as canceled merely because a local result is retired.

The separate BookOrbit Extras repository mirrors exact Ereader device bytes
and now provides composable patches for exact official 3.6.0, alongside the
separate legacy artifacts. It does not deploy a server or
install/disable a device patch. Packaging validates hashes/licenses, each
server diff against its base, undo state and all three pinned native plugin
profiles plus the original Hardcover single-writer regression in Lua/LuaJIT.
The unchanged local tag API branch retains its auth/access/bounds contracts.
The earlier local candidate `18a8547c` passes both complete interpreter gates: 133
Python/four unchanged skips, 94 root Lua files, 487 Bookshelf suites/zero
failures/three normal SQLite exclusions, 13 SimpleUI suites, syntax 1,091/map
396 and all 43 catalogs. All final sealed root/native EPUB/minimum-current
input/night-raster/tilted-cover supplements and native archive/hash/OTA/
restart/rollback/truncation/external-snapshot/cleanup recovery checks pass.
The native filesystem supplement replaced a deliberately stopped slow shell
harness, not a failing runtime test. All 12 new policy and 16 Tags cases pass
in both interpreters. Exact source/path/held-art/history/secret audits pass;
all 2,000 installed paths and original bootstrap/assets/pins remain unchanged.
The same-version ZIP is DEVELOPMENT ONLY, not a replacement public Beta 22.
Extras CI `41204384358` is green at public `0c8302d`; exact device profiles and
separate server bases pass, with 215 fresh API tests and backend typecheck/lint.
No production deployment or physical acceptance. Exact archive metrics and
ignored evidence paths are in MERGE_LOG; verification docs never rebuild it.

### Local-first EPUB tags and Beta 22 preparation

The user approves offline embedded tags followed by merge/push/new beta.
`test_local_epub_tags` covers EPUB 2/3 namespaced JSON, exact Unicode names,
deduplication, comments/CDATA/prefixes/quoted > and numeric entities, malformed
XML/JSON/DTD/control/size rejection, always-closed archive ownership, stat-keyed
cache/refresh/deletion and retryable errors, unlinked/profile/deduplicated local
scope, one-file-per-tick scans, cancel/closed/scope guards, incomplete/cap notices,
actual host Tags pills/result modal and unchanged original reader callbacks.
The optional real-ZIP supplement uses unmodified KOReader libarchive and real
JSON decoding without a document engine or BookOrbit. Retain all existing
native Tags/scroll/zoom/modal/reader regressions in both interpreters. Record
final full/sealed/OTA/CI/public-byte results in MERGE_LOG before completion.
The API addition stays local; physical Bigme/Boox tag layout, scan latency,
Cancel/Back/sleep/rotation and reader return remain required device checks.

Beta 22 is now public at exact candidate/tag `db909dcf` / `v0.1.0-beta.22`.
Both full interpreter gates pass (133 Python/four unchanged skips, 93 root Lua
files, 487 Bookshelf/zero failures/three normal SQLite exclusions, 13 SimpleUI,
map 396, syntax 1,090, 43 catalogs). All sealed root/native EPUB/modal/input/
raster supplements pass. Main/tag CI `41199505965` / `41199887141` pass all four
jobs. Exact source/path/history/held-art/secret/draft/public byte checks pass;
all 2,000 runtime paths and bootstrap/pins/assets remain. Actual Beta 5/9/21
native upgrade/recovery/rollback passes, as do live anonymous application-TLS
published-byte upgrades from Beta 9/21. Preview selects Beta 22; stable remains
absent, and all 76 previous releases/assets and 125 old tag refs are unchanged.
Exact digest/metrics are in MERGE_LOG and `test-results/beta22-20261031/`.
Verification-only notes never rebuild/replace the published bytes. Physical
and live optional BookOrbit API acceptance remain separate and open.

### Local BookOrbit tag navigation

`test_bookorbit_tags` exercises the real native `_showBookDetail` factory and
its actual Tags body builder with primitive widgets stubbed, including the new
section, all original sections, focus tables, narrow geometry and per-tab font
size. Provider/UI tests cover passive opening, exact Unicode tag identity,
separate genres/collections, current-account/public local maps, 200-ID batches,
the 400-hit notice, missing/deleted/remote files, unknown returned IDs, invalid
arrays, partial errors/old servers, cancel/offline/deferred callbacks, retired
modal/navigation/link/account owners, explicit load/refresh, paged metadata-only
hydration and unchanged reader callbacks. Swedish labels/user-entered names are
tested. Existing 20-case true modal lifecycle regression remains required.

BookOrbit's separate local branch tests actual ValidationPipe DTO transforms,
mandatory/bounded/invalid/extra inputs, controller KOReader auth/no-store scope,
current-user service delegation, literal SQL parameterization, requested IDs,
accessible libraries, present status and content-filter subqueries. It selects
only IDs without per-book hydration or any status/progress writer. No production
server/database/device is touched. Physical fonts, input/cancel/scroll/zoom,
native reader return and live deployment acceptance are not established by
these headless tests. No push/release/deployment is authorized by this work.

Final source/package candidate `dd31edcb` passes both fresh full interpreter
gates: 133 Python tests/four unchanged optional skips, 92 root Lua files,
487 Bookshelf suites/zero failures/three normal SQLite exclusions, 13 SimpleUI
files, map 396, syntax 1,089 and all 43 catalogs. All 15 new tag cases pass in
Lua/LuaJIT, including the real native Tags body; existing 20 UI-refinement/modal
and 13 shared-book-panel cases remain green. Fresh sealed-root invocations pass
in both interpreters, backed by exact source/path/history/held-art/secret audits.
Actual public Beta 20 native installer/recovery/rollback/cleanup passes. Actual
Beta 21 correctly refuses the same-version development package before activation;
the expected negative guard is checked explicitly, not bypassed. BookOrbit's
four targeted suites pass 215 tests; full backend typecheck, full backend ESLint,
formatting and new-history Gitleaks pass under Node 24.19. Exact development
metrics/digest are in MERGE_LOG. No earlier public bytes are replaced; verification
docs do not rebuild the sealed ZIP. Live API and physical acceptance remain open.

### Beta 21 book-details crash fix

`test_ui_refinements` now invokes the real information tab builder through
native ReviewsModal tab switching, active body, assembly, scroller, font-key/
zoom, resize/rebuild and close/free paths. Only render primitives are stubbed;
no native MuPDF/e-ink or physical-device claim. The same test fails on sealed
Beta 20 with `attempt to index local 'top' (a nil value)`. It checks native CSS,
body geometry, scaled independent zoom, swipe-down yielding only at page one,
repeated Edit/information transitions and single release of every replaced HTML
body. Both interpreters pass after the host-only headerless-scroller fix.
Physical test: open Bokdetaljer, scroll, zoom, switch tabs repeatedly, close and
return to the same shelf on Bigme/Boox. Existing book/read/plugin actions stay.

Published Beta 21 candidate/tag `3116ed1c` / `v0.1.0-beta.21` passes fresh full
sequential LuaJIT/Lua gates: 133 Python/four unchanged optional skips, 91 root
Lua files, 487 Bookshelf suites/zero failures/three normal SQLite exclusions,
13 SimpleUI files, map 396, syntax 1,088 and all 43 catalogs. The refined UI
suite has 20 cases; the original shared book-panel suite retains all 13 cases.
Fresh sealed-root reruns pass under both interpreters, along with all 28 native
quick-control cases using minimum/current owners, 11 native night raster and
seven tilted-cover cases in Android/non-Android CBB/software modes. Main/tag CI
`41192857769` / `41192857730` pass all four jobs, including native archive/hash
OTA. Actual public Beta 5/9/20 installers pass complete temporary upgrade,
restart, rollback, truncation/external-snapshot recovery and cleanup-preservation
checks. Beta 9/20 additionally pass anonymous application-TLS discovery/download
and every native phase against published bytes. Exact source/path/history/
held-art/secret/draft/public audits pass; all 75 previous releases/assets and
123 old tag refs stay unchanged. Preview selects Beta 21; stable remains absent.
Metrics/digest are in MERGE_LOG and ignored `test-results/beta21-20261031/`.
Verification-only docs do not rebuild assets. Physical acceptance remains open.

### October 31 upstream and Beta 20

`test_upstream_20261031` tests the actual Cover Deck tilt/cache/paint functions
with real native Memory/LRU helpers. Cases cover mismatched screen conversion,
same-format allocation avoidance, resident RGB byte accounting, failed-allocation
fallback/retry, borrowed stretch cloning, generated-source release, byte-budget
eviction with live widget references and day/night trapezoid blits. The optional
`ORBITUI_NATIVE_BB_DIR`/`ORBITUI_NATIVE_BB_LIB` supplement executes the real warp
and KOReader blitbuffer/CBB with grey/RGB screen types, CBB on/off and both paint
modes. Run it with `IS_ANDROID=1` and unset. Public Beta 19 reproduces the format
mismatch in the same fixture. This is not physical-reader acceptance.

The user explicitly requests a reviewed merge, push and new prerelease. Include
the previously local night/UI refinements below, preserving every existing
installed path and the API-1 bootstrap. Retest tilted Cover Deck colour/greyscale
and generated covers on Bigme/Boox, day/night/day, cache pressure, rotation,
sleep and all shared UI cases below. Record final release checks separately.

Published Beta 20 candidate/tag `32603575` / `v0.1.0-beta.20` passes fresh full
sequential LuaJIT/Lua gates: 133 Python/four unchanged optional skips, 91 root
Lua files, 487 Bookshelf suites/zero failures/three normal SQLite exclusions,
13 SimpleUI files, map 396, syntax 1,088 and all 43 catalogs. Fresh sealed-root
invocation reruns pass under both interpreters; legacy source-only fixtures are
backed by the exact byte-projection audit. All 28 quick-control cases pass with
minimum/current native owners, all 11 night raster cases and seven tilted-cover
cases pass on sealed bytes with Android/non-Android native CBB/software paths.
Main/tag CI `41183802880` / `41183802884` pass four jobs, including native OTA.
Actual Beta 5/9/19 installers pass temporary upgrade/recovery/rollback/cleanup;
Beta 9/19 also pass anonymous discovery/download/application-TLS installation of
published bytes. Source/path/history/held-art/secret and exact draft/public audits
pass. All 74 earlier releases/assets and 121 old tag refs stay unchanged; preview
selects Beta 20 and stable is absent. Exact digest/metrics are in MERGE_LOG and
ignored `test-results/beta20-20261031/`. Verification docs do not rebuild assets.
Physical device acceptance remains outstanding, as listed above and below.

### October 31 UI refinements (Beta 20)

`test_ui_refinements` covers exact/normalised/typo ranking, transpositions,
prefixes, UTF-8 preservation, excluded genres, native matcher-before-limit,
record identity, per-place/future-schema preference ownership, local 5-percent
classification, sorting-only avoiding progress IO, native comparator keys,
compact geometry inputs, filter-before-pagination, metadata-only whole-list
fetches, stale navigation/menu callbacks, date rollover, escaped/lazy technical
details, retained active native tab/open callback, real MenuHost ancestor jumps,
cover-preview priority and listing-cache expiry. `test_shelf_sort` additionally
executes quick bookcase ordering against the real native engine and retains
Moberg's series blocks/volume numbering. Existing shared search, panel, settings,
Android covers, native-reader return, quick controls and night tests still apply.
Path-only group fixtures additionally exercise real native TokenRecord history
and filesystem-time resolution, preserving the original metadata records.

Final source/package candidate `885b16f6` passes fresh complete Lua and LuaJIT
gates: 133 Python tests/four unchanged optional skips, all 90 root Lua files,
487 Bookshelf suites/zero failures/three normal SQLite exclusions and 13 SimpleUI
files. Map 396, syntax 1,087 and all 43 catalogs pass. Fresh sealed-root-invocation
reruns pass in both interpreters (legacy source-only fixtures remain backed by
the exact source-projection audit). All 28 quick-control cases pass with complete
minimum/current native owners; all 11 night raster cases pass in Android and
non-Android modes on sealed bytes. Actual public Beta 18's native installer
passes the full temporary extraction/activation/restart/rollback/recovery and
cleanup sequence, preserving active/rollback/unknown/modified/user files.
Source/inventory/path/checksum/history/held-art/Gitleaks audits pass. Development
ZIP digest/size are in MERGE_LOG and ignored `test-results/ui-refinements-20261031/`;
it is NOT a replacement public Beta 19. Verification-only docs do not rebuild it.

`scripts/benchmark-ui.lua` reports CPU p50/p90/max over synthetic metadata at
200/2,000/5,000 books. It asserts late exact/fuzzy hits survive, but imposes no
machine-dependent speed threshold. It excludes filesystem scans, native image
memory, asynchronous jobs, UI build/paint and e-ink refresh. Do not present its
numbers as a Boox/Bigme speedup. Existing optional device-side timings additionally
record search/browse/settings/detail calls without queries/paths/titles/errors.

Required device checks: SV/EN narrow/landscape/large-font menus and ancestor
jumps; top-level and grouped profile scopes; sort/filter/defaults and restart
persistence; native group/default presentation; compact one/two-column fallback;
spines/volume order/preview pin; covers before/after paging and return; technical
tab and independent zoom; unchanged read/open/plugin/BookOrbit/Hardcover behavior;
night/day, rotation and suspend. No physical-device acceptance is implied.

### Night-mode correction (October 31, Beta 20)

`test_night_mode` exercises the shared runtime tone, error-safe Android inverse
guard, explicit loader seams, preserved external callbacks and pinned shelf look,
full/region/restore/scratch paint ordering, blur tone identities and SimpleUI's
whole wallpaper/legacy facade/partial eraser. Day preferences are never written;
source rasters remain owned by native caches and unmodified by shading. Dashboard
tests add night hero ink/fill coverage for Off/Accents/Tinted without changing the
day preference or book widgets/actions. The dock retains native tone/ink with a
90% night opacity floor, including pinned Light, without changing day opacity or
another consumer's memoized surface. Eight new ordinary cases plus one full
dashboard case run under both interpreters.

The optional native supplement uses unmodified KOReader-base
`fe41d7698ad8a6a7caf794d9b601229009a34053` blitbuffer.lua and blitbuffer.c/h,
built only in ignored `test-results/night-mode-20261030/native/`. Execute
`ORBITUI_NATIVE_BB_DIR=... ORBITUI_NATIVE_BB_LIB=... luajit tests/test_night_mode.lua`
both with `IS_ANDROID=1` and unset. A minimal libc/idiv shim is test-only. It
reproduces the UNGUARDED Android corner mismatch, checks the corrected pixels
at all four rotations with CBB on/off, caps displayed RGB/grey night wallpaper
brightness, preserves source pixels and compares full paint, corner restore and
the real native blur. Three native cases supplement the eight ordinary ones;
they are not an Android framebuffer/window or physical reader acceptance claim.

Run fresh complete Lua/LuaJIT gates, all catalogs and clean-commit/sealed-package
checks before handing off. Same-version development ZIPs must never replace the
public Beta 19 asset. Retest the three reported views on Bigme/Boox: headers,
hero/stat/caption contrast, rounded corners, dock/status/paging labels, opaque/
transparent/blurred panels, covers' original colours, pinned Light/Dark/Auto,
day/night/day toggles, reader return, rotation and sleep. Record results below
and in MERGE_LOG. No push/release or measured performance gain is implied.

Verified local source/package candidate `67bbe60c`: both complete interpreter
gates pass (133 Python/four unchanged optional skips, 89 root Lua files,
487 Bookshelf/zero failures/three normal SQLite exclusions, 13 SimpleUI files,
map 396, syntax 1,085), followed by fresh final 89-root-suite sealed reruns
under both interpreters. All 43 catalogs pass, as do all 28 quick-control cases
with complete minimum/current native owners and all 11 night raster cases with
both Android/non-Android CBB and software paths on sealed bytes. Exact source/
manifest/path/checksum/history/held-art/Gitleaks checks pass. Same 2,000 installed
paths; development ZIP digest and precise metrics are recorded in MERGE_LOG.
Actual public Beta 18's native libarchive/SHA installer passes extraction,
activation/restart/rollback, truncated recovery, external snapshot/restart/
persistent rollback and interrupted cleanup retaining active/rollback/unknown/
modified/user files. Only temporary fixture installs, no live/public OTA or
device changes. Verification-only docs do not rebuild or replace the ZIP.

### Published Beta 19 (October 30)

Exact candidate/annotated tag `89d23c78` / `v0.1.0-beta.19` passes fresh
sequential complete Lua/LuaJIT gates: 133 Python tests/four unchanged optional
source-pixel skips, all 88 root Lua files, 487 Bookshelf suites/zero failures/
three normal SQLite exclusions and 13 SimpleUI files. Map 396, syntax 1,084
and all 43 catalogs pass. All sealed root suites pass under both interpreters;
all 28 quick-control cases also pass with minimum/current native input/dialog
owners. Main/tag CI `41139100244`/`41139100184` pass all four jobs, including
packages and native OTA. Existing runner deprecation warnings are not failures.

The clean-commit sealed ZIP is 9,024,426 bytes / 26,493,380 expanded bytes,
2,066 ZIP entries and the identical 1,999 inventory files plus manifest / 2,000
API-1 installed paths. SHA-256
`86b5ffc63ddbd820a1e335c8a8cb21651683edba1b336785057e9455a71d9e64`.
Exact source projection, inventory/checksum, unchanged bootstrap/entry/assets/
fonts/pins/runtime since reviewed main, held-art exclusion and Gitleaks pass.
Both uploaded draft assets and both anonymous public downloads match local
sealed bytes and GitHub digests/sizes. All 73 previous releases/assets and 119
previous remote tag refs remain unchanged. Stable remains absent; the anonymous
preview catalogue selects Beta 19.

Actual Beta 5, 9 and 18 installers pass full native libarchive/SHA inventory,
missing-module rejection, activation/restart/code rollback, truncated recovery,
external snapshot/restart/persistent rollback and interrupted obsolete-runtime
cleanup retaining rollback/unknown/modified/user files. Actual Beta 9 and 18
also pass anonymous real LuaSocket/LuaSec TLS discovery/download and every phase
using the published bytes, not a substituted fixture. The existing reviewed
macOS POSIX filesystem shim and isolated TLS dependencies are test-only; no
device/global installation is changed. Evidence: ignored
`test-results/beta19-20261030/`. Verification-only docs never rebuild assets.
Physical SV/EN fonts/touch/keyboard, search/history/scopes, collection views/
search/clear/paging/Save/Cancel, Insights/year picker, reader return, rotation
and sleep acceptance remain outstanding. Hardcover is deliberately unchanged.

### Local search/collections and inspiration watch (October 30)

New `test_shared_search` cases cover ten-item history, scoped deduplication,
storage copy/future-schema preservation, missing-scope refusal, sort/query
retention, ranking before the cap, original record identity and cancelled
deferred navigation. `test_collection_contents` covers draft/undo counts,
single-collection Save, unrelated concurrent changes, stale/replaced collections,
missing additions, native write failure/retry, favourites/folder ownership,
native modal search/sort/Cancel/Save/retirement and the optional loader seam.

`python3 -m unittest discover -s tests -p test_inspiration_watch.py -v` runs
offline filters, fingerprints, rename/revert/delete Git fixtures, missing-path/
rewritten-history/limit/fetch failures, release asset replacement, destination
mapping and retry-safe issue reporting. Collection is also tested read-only
against all six real references. No issue is created and no workflow activated
by local collection; the separate daily workflow awaits an authorized main push.

Run both complete interpreter gates, all translation checks and sealed packaging
before declaring the candidate ready. VERSION/source pins/bootstrap/artwork and
all 2,000 installed paths must remain unchanged. These are development bytes,
not replacement assets for the existing public Beta 18. Physical search/modal
acceptance listed in SHARED_UI remains outstanding; no measured speedup claimed.

Verified development source/package `3e01ee0f`: both complete gates pass (133
Python/four optional skips, 88 root Lua files, 487 Bookshelf/zero failures/three
SQLite exclusions, 13 SimpleUI files), followed by final sealed root reruns
under both interpreters. Map 396, syntax 1,084 and all 43 catalogs pass. The
complete native dialog-builder case catches nil-on-clear, picker/keyboard/focus/
paging/close and landscape geometry. Exact source/path/checksum/history/artwork/
secret audits pass; no new installed path. Evidence and immutable development
digest are in MERGE_LOG and `test-results/search-collections-watch-20261030/`.
Nothing is pushed/published or installed on a device by these local checks.

### October 30 evening reviewed upstream merge (not released)

Source/package candidate `b4332ea8` passes both complete interpreter gates:
123 Python tests/four unchanged optional skips, all 87 root Lua files,
487 Bookshelf suites/zero failures/three normal SQLite exclusions, 13 SimpleUI
files, map 396, syntax 1,083 and all 43 catalogs. All root suites pass on sealed
bytes under both interpreters, including twelve new evening-merge cases; all
28 quick-control cases also pass with complete minimum/current native input/
dialog owners. Real SQLite checks the actual monthly books/pages query.

New cases cover missing/busy/incomplete monthly reads, empty-result sentinel,
finished-ledger completeness, partial/full invalidation, future-year rollover,
same-window retries, custom-screen Dispatcher restoration on success/error,
passive-toast versus modal/stale navigation, monotone zero-safe chart curves,
RGB clipping and Swedish/English labels. Exact source/inventory/hash checks keep
the same 2,000 installed paths and unchanged bootstrap/Bookshelf/artwork bytes.
Outgoing history/artwork/secret audit and actual-Beta-17 native installer/
restart/rollback/interrupted-cleanup checks pass. Evidence and development-only
digest are in MERGE_LOG and `test-results/upstream-20261030-evening/`.

New Insights chart fonts/contrast/touch/year-picker and custom-screen actions
still need Boox/Bigme testing, including rotation and sleep. No measured speed/
memory result, new release or live public-byte OTA test of this unpublished
build is implied. VERSION/public Beta 18 and its public bytes remain unchanged.

### Beta 18 verified publication (October 30)

The user now explicitly authorizes publishing the reviewed quick-control fixes
below as a new beta, superseding the earlier local-only restriction. Runtime is
unchanged from reviewed `c1fe57df`; VERSION and release documentation advance to
Beta 18, never replacing Beta 17's assets. Candidate/tag `7c0f7057` is public
since 16:31:24 UTC. Both complete local interpreter gates pass: 122 Python/four
unchanged optional source-pixel skips, all 86 root Lua files, 487 Bookshelf suites/
zero failures/three normal SQLite exclusions and 13 SimpleUI files. Map 396,
syntax 1,082 and all 43 catalogs pass. All root suites also pass on sealed bytes
under both interpreters; 28 quick-control cases pass with whole minimum/current
native input/dialog owners. Native actual-Beta-5/9/17 upgrade/recovery and live
public-byte application-TLS OTA from Beta 9/17 pass. Main/tag CI
`41089949928`/`41089950111` are green. Exact source/path/history/artwork/secret/
draft/public-byte audits pass; all 72 previous releases/assets/tag refs and stable
remain unchanged. Preview selects Beta 18. Evidence:
`test-results/beta18-20261030/`; exact artifact digest/details are in MERGE_LOG.
Verification-only documentation does not rebuild or replace the tagged ZIP.
Physical panel/touch/system-return checks remain outstanding. The separately
published Bigme hardware userpatch is not included in this release.

### Local Beta 17 quick-control device regressions (October 30; not published)

The user's screenshots/tests expose gaps in the original 22-case boundary suite:
Home's full-width parent menu zone preempts the child status target, and a real
SimpleUI NativeSheets replacement silently blocks the exact-dialog guard. The
expanded `test_quick_controls.lua` has 28 cases. It loads complete `sui_core`
and `sui_native_sheets`, exercises real owner-level priority dispatch and keeps
a positive ordinary-dialog conversion control. The new cases fail on Beta 17
before the fixes and pass with them. Optional native dispatch is enabled with
`ORBITUI_NATIVE_INPUT_DIR` pointing to inspected `inputcontainer.lua` and
`widgetcontainer.lua`, alongside `ORBITUI_NATIVE_BUTTON_DIALOG` as below.
Minimum `v2025.08` and current `801277394b7fdb77da5580459a9827e9d95e95a4`
input/dialog supplements pass under Lua and LuaJIT; fonts/hardware/rendering
remain boundary stubs, not physical acceptance.

Added checks: cold-disabled cells activate/deactivate in place without rebuilding
books/providers; current mounted cell/painted geometry only; configured corners,
holds/swipes and previous host hooks win as before; hidden/retired/covered and
touch-disabled cells do not open; already-installed priority closures see the
new host hook. Native, unanchored Wi-Fi/battery/clock/light panels retain identity,
tabs/refresh/Close/system Wi-Fi/night actions work, and retired callbacks remain
inert. Other native dialogs keep their normal SimpleUI sheet conversion.

Physical retest remains required: toggle while Home stays live, tap actual status
fields versus blank topbar/chevron; custom screens/corners/holds; open the panel
from settings and the added action (without an anchor), switch every tab, Refresh,
Close/outside/Back, Android Wi-Fi return, reader return, rotation and sleep.
The user's separate Bigme light failure also occurs in native KOReader with
OrbitUI disabled; no hardware support or ADB/device change is included here.
Local VERSION stays Beta 17. Never replace the published Beta 17 ZIP with this
same-version development build. Gate/package details are recorded in MERGE_LOG.

Source/package candidate `c1fe57df` passes both complete interpreter gates and
fresh final reruns of all 86 root suites. The 28 quick-control cases pass on
sealed bytes under both interpreters, also with current native input/dialogs.
All 43 catalogs and exact source/hash/path/asset/bootstrap/secret checks pass.
Development-only SHA-256:
`2ccca671a32ac5a74f8f0042bd695892051d2d9b34cbb2c95d356ef7d71ce9c7`;
8,964,450 ZIP bytes, 26,316,699 expanded, same 2,000 installed paths. Evidence:
ignored `test-results/quick-controls-input-20261030/`. Verification-only docs
do not rebuild this ZIP or authorize publishing it. Device acceptance stays open.

### Beta 17 publication (October 30)

Exact candidate/tag `ab2e0bd7` passes both full interpreters: 122 Python/four
unchanged optional skips, 86 root Lua files, 487 Bookshelf/zero failures/three
normal SQLite exclusions, 13 SimpleUI files, map 396, syntax 1,082, all 43
catalogs. Every root suite passes on the sealed ZIP under Lua and LuaJIT.
Actual Beta 5/9/15/16 installers pass native archive/hash/recovery gates;
anonymous public-byte application TLS/native OTA also passes from Beta 9/16.
Main/tag CI `41034381766`/`41034383748` are green. Exact candidate/source/
inventory/artwork/secret/draft/public-byte audits pass; previous releases/tags
remain unchanged. See MERGE_LOG and `test-results/beta17-20261030/` for evidence.
No physical device acceptance, new measured speed/RAM result or stable release.

### Quick controls (included in Beta 17)

`test_quick_controls.lua` exercises the complete shared chrome adapter over
native widget/hardware boundaries: default-off taps/isolated preference write,
capability gating, cold NetworkMgr refusal, honest Android no-toggle state and
system settings, native non-Android connection/chooser delegation, native light
ranges/warmth conversions/readback/retired slider callbacks, short-screen native
fallback, unknown battery/errors/zero charge, existing plugin statistics/calendar
and clock formatting. It covers one-popup replacement, copied anchors, double/
stale callbacks, navigation/modal/rotation/suspend/teardown guards, unchanged
expanded shelf/custom gesture/job Stop paths, hero ownership, topbar dimensions,
SV/EN/error text and complete native Topbar construction/label identities.
Set `ORBITUI_NATIVE_BUTTON_DIALOG` to an inspected official `buttondialog.lua`
to repeat against its whole native dialog implementation. Boundary sizing is
not native font shaping or an emulator/device result. Candidate `493775af`
passes both complete interpreter gates, all 86 root suites on final sealed bytes,
43 catalogs, exact package/source/path/artwork/secret audits and actual-Beta-15
native installer/restart/rollback/cleanup checks. All 22 new cases pass with
both interpreters against the complete `v2025.08` and official current
`801277394b7fdb77da5580459a9827e9d95e95a4` ButtonDialog. Evidence and exact
development ZIP digest are recorded in MERGE_LOG; no new release is published.

Physical checks remain: enable the opt-in through SV/EN navigation settings;
Home fields at all saved placements/scales, hidden/disabled fields and corner/
hold gestures; Bookshelf hero/micro status, active job Stop/page dots, expanded
return; small/landscape/large-text layout, touch/sliders/D-pad/Back/outside close;
Boox/Bigme Android Wi-Fi settings return without fake connection indications;
actual light minimum/maximum/warmth/resume and no-API fallback; plugin-disabled
battery/calendar; unknown/full/charging state; day/night underlay, reader fast
return/profile state, rotation and sleep during drag/dialog/action. No poller,
automatic scan/connect, metadata extraction or network-provider call is expected.

### October 30 reviewed merge (not a release)

`test_upstream_20261030` covers thirteen embedded source identities/Lua syntax,
copy-only scoped Critter defaults, native Android/absent Kindle Bluetooth,
protected/restorable menu pruning and read-only snapshots/last-owner teardown,
pure games, bounded hidden-Recent book facts, opt-in grid capacity, stale boot
warm callbacks/one-folder ticks, plural headers, scrolling long messages and
page-turn aggregate/error semantics. Extended runtime tests exercise sealed
compilation, legacy/canonical identity, preload priority and both read-only
compatibility entry modules. The actual shared reader-menu suite covers a
hidden cabinet descriptor, exact profile return and owned unbinding too.
All prior category-card/Home/reader/Android cover/series/ornament tests remain.

Physical checks still required: hide/show/restore menu items with safe settings
access; cabinet/Book quick-panel exit to exact chip/page with both hidden/visible
tabs; touch/D-pad/rotation/suspend; grid scales and six-cover rows; old per-screen
Critter choices, panel on/off, games, conversation and close/reopen; native colour/
night frames; startup warm cancellation and Android covers. No headless test is
a measured Bigme/Boox speed, RAM, e-ink or document-engine acceptance result.

### Local category-card settings start (October 29)

`test_settings_start.lua` loads the complete actual LibraryModal and OrbitUI
settings adapter over a native widget/font/display boundary stub. Eleven cases
cover the five static bilingual categories and existing icon assets, unchanged
stores/lazy shelf access, native category and Back routes, stale/double taps,
search/cancel/query Back, list/card switching, touch-only and D-pad/footer exits,
rotation and deferred-library cancellation, missing UI/tiny-screen fallback.
The geometry matrix has six portrait/landscape/narrow sizes (including native
1264x1680 and 1680x1264), SV/EN and three font-scale factors: 36 fixtures per
interpreter. Actual native grid/pagination/focus code runs, but text wrapping uses
a conservative boundary proxy, NOT native fonts/shaping or a rendered screen.
Opening cards never loads providers, initializes a shelf or writes preferences.

Physical acceptance still required: both languages and UI fonts, large DPI,
portrait/landscape paging and touch targets, category/list/search Back and Cancel,
hardware keys, close/reopen, display contrast/night mode and return to the exact
underlying Home/shelf/reader after rotation/suspend. No new release is implied;
the local same-version Beta 16 ZIP must never replace its public asset.

Candidate `8133c7aba6260d5e018564f955e72f7b6e8a0ff5`: complete sequential local
Lua/LuaJIT gates pass 122 Python tests/four unchanged optional source-pixel skips,
84 root Lua files, 487 Bookshelf suites/zero failures/three normal SQLite
exclusions and all 13 SimpleUI files. Map 383, syntax 1,067, catalogs 43/zero
failures. ALL 84 root files additionally pass on the final sealed bytes under
both interpreters, including the final eleven card-start cases. Exact candidate
Git archive/approved PO projection/manifest/hash/checksum audit passes with the
same 1,999 inventory files plus manifest/all 2,000 installed paths. Native actual
public Beta 15's installer accepts this LOCAL fixture package, including archive/
SHA, restart/rollback, external snapshot and interrupted cleanup/resume checks.
It is not live public discovery of a new release. No reader or public asset is
changed. Evidence: `test-results/settings-start-20261029/`. Follow-up verification
docs do not rebuild the candidate ZIP. Native font/display acceptance stays open.

### Beta 16 publication (October 28)

Exact release candidate/tag `5c846730d5fbcaafc805fce9db97f6b57257139d` passes both
complete Lua/LuaJIT runs: 122 Python tests/four unchanged optional source-pixel
skips, 83 root Lua files, 487 Bookshelf suites/zero failures/three normal SQLite
exclusions and 13 SimpleUI files. All 83 root suites also pass on actual sealed
bytes under both interpreters. Map 383, syntax 1,066; all 43 catalogs validate.
Main/tag CI `40750773286`/`40750773783` passes, including native archive/SHA OTA.
Exact source projection, manifest/checksum/path inventory and outgoing history/
artwork/secret audits pass. No bootstrap, source-pin, asset or installed-path change.

Draft downloads and anonymous public assets match the exact candidate ZIP:
SHA-256 `a9a1b6f6a36376b11091f195f2a0230208898909b483914c4cddd0e80d4aff98`,
8,781,021 bytes, 25,632,378 expanded and 1,999 inventory files plus manifest.
Native actual-public-Beta-5/9/14/15 installers accept the new full package;
activation/restart/rollback, missing-module/truncated recovery, external snapshot
and interrupted obsolete-code cleanup/resume preserve retained and unknown data.
Live anonymous application-TLS public-byte upgrade from Beta 9/15 passes with
native archive/SHA and the same recovery scenarios. Preview selects Beta 16;
stable stays unchanged with no stable release. All 70 previous public releases/
assets and all older remote tag refs remain unchanged.

Evidence: `test-results/beta16-20261028/`. The local POSIX shim and locally built
TLS/JSON test dependencies stay outside the reader package and global install
paths. No actual reader installation or display is touched. Follow-up verification
docs do not rebuild the release ZIP. The device protocol below remains open;
optional profiles remain opt-in and no measured device speed/RAM gain is claimed.

### Local UI/performance follow-up (October 28, not a release)

`test_dashboard_demand.lua` runs the real registry against all 512 card visibility
combinations, Home/custom-screen scopes, native Recent sources, local/Hardcover
goal ownership and unsupported/disabled configurations. It must not load stats,
book/remote providers or rewrite existing settings merely to calculate demand.
`scripts/benchmark-dashboard-demand.lua` prints the same seven declared-demand
cases before/after the change. It does NOT count actual provider calls or measure
UI startup, native buffers or device latency; another enabled Home module can
legitimately still request the same data. Evidence: before/after CSVs in
`test-results/performance-20261028/`.

`test_performance.lua` covers both real native-free cover-cache implementations,
borrowed buffer retention, oversize guards, reversible base budgets and later
user changes; invalid/unknown memory readings; shown versus parked readers;
one-shot/cancelled/superseded/suspended/last-owner work; opt-in bounded timing,
nil/error identity, CPU-versus-elapsed series, privacy allowlist, idempotent hooks
and later external wrappers; animation/screen seams and bilingual read-only menus.
It does not emulate C image allocations or the Android document renderer.

### Physical performance acceptance (still required)

In Swedish: **OrbitUI-inställningar → System och underhåll → Snabbhet, minne och
diagnostik**. In English: **OrbitUI settings → System & maintenance → Speed,
memory & diagnostics**. Existing behaviour remains the default. Enable **Mät
prestanda / Measure performance** explicitly, then view/copy the local report.
Capture is opt-in, in memory, capped at 60 recent samples per operation. Reset
clears timings only; no persistent report or upload is automatic. Reports contain
fixed operation labels, numeric cache/memory/queue counters and error counts,
never file/title/profile/account strings, raw errors or screenshots. No forced GC.

Use the SAME books, library profile, chip/page, cover mode, orientation and
KOReader version for each variant. Keep Android safe mode enabled. Separate cold
startup/first visits from warm loops (two warmups, at least ten measured repeats).
Compare existing, Adaptive and Responsive separately: Home, shelf/chip navigation,
opening from Home and shelf, cabinet fast return and normal fallback. Verify the
exact profile/chip/cursor and unchanged cover quality after every return. Include
rotation, settings over reader/shelf, suspend/resume, repeated opens and low-memory
conditions on both Boox and Bigme. The Home/Bookshelf quick guide must remain
read-only until a native setting is explicitly selected; inspect SV/EN wrapping,
Back/close and clipboard-unavailable fallback on the device.

Current timings are SYNCHRONOUS METHOD intervals, not the benchmark project's
settled end-to-end transitions: deferred stats/prewarm/reader work and physical
panel refresh are not included. A close-event sample is not full book-close
latency. Lua heap excludes C image buffers; cache bytes omit image references
still legitimately held by live/parked widgets and allow one oversized newest
entry. OS available RAM may include reclaimable caches and is not process RSS.
Missing/invalid readings keep native budgets. Do not compare these reports with
the published macOS SDL numbers or claim speed/RAM gains without device evidence.
No complete runnable KOReader emulator was available during this local task.

Candidate `5def9a06a65c081dd05d8cb9c00e4447ef4f089a` passes complete sequential
Lua/LuaJIT suites: 122 Python/four unchanged optional source-pixel skips, 83 root
Lua files, 487 Bookshelf suites/zero failures/three normal SQLite exclusions and
all 13 SimpleUI files. Map 383; syntax 1,066; catalogs 43/zero failures. Both
interpreters additionally rerun ALL 83 root files against the sealed package,
including the 14 performance cases, four demand cases/all visibility combinations,
existing Home/cover/navigation/menu/OTA/storage/translation cases. Exact Git
archive→approved PO projection→manifest/hash/checksum audit passes with the same
1,999 inventory files plus manifest. Native actual-public-Beta-14 upgrade,
extraction/SHA/restart/rollback/truncated/external-snapshot and interrupted code-
cleanup/resume/retained-data checks pass on macOS using the existing test-only
POSIX shim. No reader installation or physical display is touched. Evidence:
`test-results/performance-20261028/`. This is an unpublished same-version test
ZIP, not a replacement Beta 15 asset. Follow-up docs do not rebuild its bytes.

Local October 28 storage cleanup: `test_update_storage.lua` exercises the real
collector/validator/bootstrap reads and Lua syntax checks on a confined in-memory
filesystem, without touching a reader. Fifteen cases cover current/rollback/
factory and user-data preservation, full retained-package verification, strict
older-version filtering, one-snapshot budget, pending/stale/recovered/unconfirmed
startup, links/unknown/modified/missing files, manifest/bootstrap failures,
interrupted quarantine/resume, empty final quarantine, changed selection and
rename failures and a full 1,999-file API-1 inventory. Preparation must preserve
arbitrary hash-named user directories.
Four added updater cases check health/deferred-worker ordering, idempotence,
failed startup, cleanup failure/cancellation, following external/daily checks and
a stale rollback confirmation while busy. `smoke-ota.py`/`.lua` add actual-file,
native SHA/libarchive cleanup plus interrupted-delete restart/resume and retained
rollback/data checks after the ordinary older-installer scenarios. Full results
are recorded in `MERGE_LOG.md`; this is not device or publication acceptance.

Candidate `ff972412`: complete sequential Lua/LuaJIT runs pass 122 Python/four
unchanged source-cache skips, 81 root Lua files, 487 Bookshelf suites/zero
failures/three normal SQLite exclusions and 13 SimpleUI files. Map 383; syntax
1,063; translations 43/zero failures. Final targeted/sealed reruns include all
15 collector and 12 total updater cases, plus bootstrap/OTA/external/menu/HTTP
regressions. Actual public Beta 14's older installer accepts the full local ZIP;
native extraction/hash/activation/rollback/external-snapshot and real-file
collector interruption/reload/resume/unknown-and-modified-data preservation pass.
For this supplemental macOS run the optional `ORBITUI_TEST_NATIVE_FS` adapter
uses locally compiled POSIX lstat/mkdir/rmdir/opendir/readdir, avoiding thousands
of shell processes; the normal smoke harness remains compiler-free. The obsolete
native fixture is a small synthetic complete manifest, not a whole reader install.
The full 1,999-file deletion is exercised in memory. Evidence:
`test-results/update-storage-20261028/`. No new failure waiver/device claim.

Local October 28 package-size work: `test_release_package.py` checks narrow PO
source-reference omission (including CRLF/UTF-8/indented comments, literal `#:`
inside strings, legal/translator comments, headers/plurals/flags/obsolete text,
idempotence and non-catalog exclusions). All 43 tracked catalogs must compile
to byte-identical `msgfmt --check --no-hash` output before/after the transform;
the source files remain unchanged. Sealing tests verify the same path set and
recomputed ZIP sizes, manifest sizes/hashes and whole-archive checksum. The
transformed PO bytes, not their larger Git sources, are the source-audit target.
The local package at candidate `edc2c850` passes complete sequential Lua/LuaJIT
gates: 122 Python/four unchanged external-source skips, 80 root Lua files,
487 Bookshelf suites/zero failures/three normal SQLite exclusions and 13
SimpleUI files. Translations 43/zero failures; map 383; no new skip/waiver.
Actual older public Beta 14 installer passes native libarchive/SHA extraction,
activation/restart/rollback, truncated recovery and external snapshot/recovery
with the local ZIP on macOS; no device or live publication test is implied.
Both real component PO loaders compare all 43 catalogs on source versus sealed
bytes under Lua/LuaJIT: 54,517 singular/fallback and 327,102 plural comparisons
per interpreter agree. Source/manifest/checksum/path audits pass. Test ZIP is
8,756,519 bytes / 25,554,846 expanded, retaining all 2,000 installed paths.
This local build change does not republish Beta 15; exact size comparison and
older-installer verification are recorded in `MERGE_LOG.md`. Evidence lives in
`test-results/slim-translations-20261028/`.

2026-10-27 public Beta 14 at exact candidate/tag `575fdb7a`, 13:22:20 UTC:
complete sequential Lua/LuaJIT and main/tag CI `40510806422`/`40510806468` pass
119 Python/four unchanged source-cache skips, 78 root Lua files, 483 Bookshelf
suites/zero failures/three normal SQLite exclusions and 13 SimpleUI files.
Map 383; syntax 1,056; translations 43/zero failures. Ten new upstream cases and
retained editor/reader-menu/Home/cover/navigation regressions pass on sealed
bytes. Eight changed modules pass undeclared-global lint. Official utf8proc
wrapper/system ABI supplement passes without util.stringLower (not an exact
reader-library build). No new exclusions. Physical device acceptance stays open.

Exact source/manifest/draft/public audits pass, with no new/removed runtime paths,
unchanged bootstrap/assets/fonts/map and no destructive cache migration. ZIP
SHA-256 `01010c252a9abd5842cd0e7e3c539cb9e609fec07358a1196039911f80c30bc0`,
9,363,469 bytes/29,300,429 expanded; 1,999 inventory plus manifest/all 2,000 API 1
slots. All 69 outgoing blobs exclude held artwork; 14 non-merge commits pass
Gitleaks. Actual Beta 5/9/13 native local installers and Beta 9/13 public-byte
live-TLS upgrades pass discovery, extraction, activation/restart/code rollback,
truncated recovery and external snapshot/restart/rollback. Previous assets remain
immutable. Evidence: `test-results/beta14-20261027/`; follow-up docs do not rebuild.

2026-10-27 LOCAL library/chip editor refinement, not pushed/released:
`test_library_settings` now has 18 cases under Lua/LuaJIT, including the real
Bookshelf menu host with a stub native widget. It checks separate profile/chip
ordering, immediate list/position/boundary updates, stable-ID stale callbacks,
disabled libraries, non-folder source labels, isolated chip folder changes,
out-of-root consent/cancel/stale/invalid paths, explicit broad root replacement,
live parent controls and SV/EN wording. Search regressions include Order chips,
Ordna bibliotek, Placera före and Source without native providers or writes.
The underlying roots, metadata model, IDs and stored appearance remain intact.
No new runtime paths or component edits are introduced by this refinement.
Evidence: `test-results/library-chip-settings-20261027/`; final full gates and
sealed package results are recorded in `MERGE_LOG.md`.

Source `5810c567` passes complete sequential Lua/LuaJIT suites: 119 Python/four
unchanged external-source skips, 77 root Lua files, 483 Bookshelf suites/zero
failures/three normal SQLite exclusions, 13 SimpleUI files, map 383, syntax 1,055,
translations 43/zero failures. Targeted 18 library/19 settings/12 navigation and
retained 23 reader-menu cases plus host/Home/panel/Android-cover cases also pass
against sealed bytes under both interpreters. Exact source/manifest/history
audit passes: 25 outgoing blobs exclude held artwork, three local commits pass
Gitleaks, no new runtime path or upstream/component/VERSION/bootstrap/asset change.
Development ZIP SHA-256
`e41141216342ed6d9710a9636c1313630e0c06d2cc997a2fdffe454c6b4250ee`,
9,329,310 bytes/29,229,702 expanded, 1,999 files plus manifest/zero API 1 slots
free. Main/origin/tag/public ZIP remain unchanged; verification-only follow-up
docs do not rebuild the artifact. Not a replacement Beta 13 or a published OTA.

Physical acceptance still required: SV/EN long-path wrapping, small-screen and
multi-page order lists, selected position/boundaries, touch/Back/close, restart,
old and newly selected folder membership, root remapping, Home links, navigation
targets and reader return on Boox/Bigme. No physical-device claim is made.

2026-10-27 native reader-menu LOCAL candidate `1f2bb837`, no push/release:
complete final sequential Lua/LuaJIT suites pass 119 Python/four unchanged
source-cache skips, 77 root Lua files, 483 Bookshelf suites/zero failures/three
normal SQLite exclusions and 13 SimpleUI files. Map 383; syntax 1,055;
translations 43/zero failures. No new exception. All 23 new reader-menu cases
pass under both interpreters with whole actual KOReader ReaderMenu references
at `f0db5fcb3c3e35949a99c8bff3dc36837a3f0fd6` and minimum `v2025.08`. Native UI/
sorter/document services remain explicit stub boundaries, not a whole reader UI.
The first full-menu case fails on public `33b13a08` before this fix. Those cases
plus retained host/settings/library/Home/panel/cover regressions pass on the
sealed bytes. Exact source/manifest audit: no runtime paths added/removed,
1,999 inventory plus manifest/all 2,000 API 1 slots; bootstrap/assets/fonts/pins/
VERSION/module map unchanged. ZIP SHA-256
`f3aa81c4bf2a36a2e6dcf649318daa6f621edff4411ac0b1a63aadd15208ecee`,
9,322,410 bytes, expanded 29,207,174. All 12 outgoing blobs exclude held artwork;
source commit passes Gitleaks. Evidence: `test-results/native-reader-close-20261027/`.
Same-version development ZIP, NOT a replacement public Beta 13 or a new OTA.
Main/origin/tag/public assets are unchanged; follow-up docs do not rebuild it.

Physical acceptance still required: cabinet-button exits from arbitrary saved
profiles/chips/pages and Home/shared search; cold/not-ready and rotated returns;
repeated menu rebuild/reload/close/open; suspend/resume; the live SV/EN opt-out;
unchanged Home gestures/end-of-book/exit; actual saved reading position and one
intended BookOrbit/Hardcover writer. No measured speed/native-crash claim.

2026-10-27 Beta 13 is public at exact candidate/tag `f9d3b3a2`, 06:04:40 UTC,
after explicit push/publication approval. Complete sequential local Lua/LuaJIT
and main/tag CI `40458588212`/`40458587953` pass: 119 Python/four unchanged skips,
76 root Lua files, 483 Bookshelf/zero failures/three normal SQLite exclusions,
13 SimpleUI files, module map 383, syntax 1,054, translations 43/zero failures,
332 static search phrases. Both interpreters pass the 19 settings cases and
retained shared settings/library/Home/navigation/cover/updater sealed regressions.
Undeclared-global lint passes all six changed host modules. No new exclusions.

Clean source/manifest audit: 1,999 files plus manifest equals the exact 2,000
installed API 1 boundary; only the new release note adds a path, none removed.
Bootstrap/entry/assets/fonts/upstream pins/module map remain unchanged. ZIP
9,314,791 bytes, expanded 29,182,623, 2,065 entries; SHA-256
`65ce2609b4bf914c298abb2f812c98d0e3ae84fad0863bf7786e1d54ac4a6c63`.
All 30 outgoing blobs exclude held artwork; five commits pass Gitleaks. Actual
Beta 5/9/12 native Linux installers pass all local OTA/recovery/restart/rollback/
external-snapshot phases at that file boundary. Exact draft and anonymous public
assets match local bytes and API digests; Beta 12 metadata/assets are unchanged.
Published-byte native TLS discovery/download and every phase pass from Beta 9
and Beta 12 without credentials. Evidence: `test-results/beta13-20261027/`.
Follow-up docs do not rebuild/replace immutable release bytes. Temporary installs
are not physical-reader tests. SV/EN layout/touch/Back, SimpleUI custom screens,
themes, reader return/rotation/sleep/wake remain open. No speed/device claim.

Historical local settings final verification: source candidate `ffd3ef34` includes the
native Menu:init ordering fix after `d905e04c`. KOReader's actual Menu:init resets
constructor-supplied paths; parent breadcrumbs and the footer arrow are now set
after construction, before first paint. The native-boundary stub intentionally
matches that reset so the regression cannot pass by assuming the options survive.
Official reference saved in the evidence directory:
`https://raw.githubusercontent.com/koreader/koreader/master/frontend/ui/widget/menu.lua`.

Complete sequential suites pass 119 Python/four unchanged skips, 483 Bookshelf/
zero failures/three standard SQLite exclusions and 13 SimpleUI files. Both
interpreters rerun all 76 root Lua files against final source. The final parent-
arrow fix and all 19 settings cases are rechecked on sealed bytes under Lua/
LuaJIT, alongside retained shared-settings, library, Home, navigation, cover and
update cases. Native MenuHost and hero-region suites also rerun after the fix.
Module map 383, syntax 1,054, translations 43/zero failures, static vocabulary
332. Package/source/hash audit: no runtime paths added/removed; 1,998 files plus
manifest, one API 1 slot. ZIP 9,309,755 bytes, expanded 29,170,091; SHA-256
`2fc49a0db048e32b34faf2fd568987e12a96df7309148aacc86428d062c5c4f7`.
All 23 outgoing blobs exclude held artwork and both source commits pass Gitleaks.
Evidence includes `lua-final.log`, `luajit-final.log`, `*-root-sealed-source.log`,
`native-host-final.log`, `sealed.log`, `audit-local.json` and `gitleaks.log` under
`test-results/settings-navigation-20261026/`. Final docs are audited separately;
do not rebuild or publish this same-version development ZIP as Beta 12. No push,
tag, release, live OTA or physical-device installation occurs in this task.

2026-10-26 local settings redesign, not published: `test_settings_navigation`
exercises the five task areas, explicit SimpleUI ownership, complete SV/EN owned
labels/scopes and 332 native search phrases, literal/bounded bilingual search,
no eager providers/preferences, real native region/tag callbacks and preserved
templates/categories, effective label-line behavior, canonical/search Back versus
close-all, scope inheritance, stable native IDs/future-control retention and
deferred-open cancellation. It cold-loads the complete SimpleUI settings window
and applies hosted titles before window construction, keeping custom-screen
context unchanged. It also loads the real Bookshelf settings module and MenuHost
with only native UI boundaries stubbed. `test_settings_i18n` checks format
parameters, inherited-only duplicate keys and static vocabulary/UTF-8 byte escape
decoding. Existing settings/navigation/Home/cover suites remain required.

Both full interpreters, translations and clean-commit/sealed package gates are
run in `test-results/settings-navigation-20261026/`. This does not authorize a
push/release or replacing Beta 12 bytes. VERSION and installed API 1 limits stay
unchanged; no runtime paths are added/removed. Physical SV/EN pagination/title
width, scope comprehension, genre/labels, shelf/panel shortcuts, nested Back,
native SimpleUI windows, custom-screen state, reader return/rotation/suspend
remain untested. The user separately confirms Beta 12 covers now display
correctly on the affected Boox; that is not acceptance of this settings redesign.

2026-10-26 Beta 12 published at exact `ea8bbaf0`, 20:42:10 UTC. Both main/tag
CI runs `40397510037`/`40397510247` pass complete clean-source Lua/LuaJIT,
translation/package and native OTA gates. Local complete sequential suites also
pass 117 Python/four unchanged skips, 483 Bookshelf/zero failures/three normal
SQLite exclusions and 13 SimpleUI files. All 75 root Lua files are additionally
rerun on the final committed source under both interpreters. Module map 383;
syntax 1,053; translations 43/zero failures; changed-host undeclared-global lint
passes. The new suite passes 26 cases under each interpreter and 27 with the
real KOReader SQLite binding; sealed bytes repeat these and Home/navigation/
updater/Bento regressions under both interpreters.

Local native installers from public Beta 5/9/11 pass all five phases. Anonymous
real LuaSocket/LuaSec TLS discovery/download plus all phases pass from Beta 9
and Beta 11 against the published bytes. Draft/public downloads, API digests,
manifest and committed source match. ZIP SHA-256
`fe54c593c9b06fc0ba6055c82d6544a2807ee7e96efd9fd158b9c40d41dbafe2`,
9,286,577 bytes, 1,998 inventoried files plus manifest, 2,064 entries and
29,092,889 expanded bytes. One API 1 installed-file slot remains; no installed
path is removed and no bootstrap/API/assets/fonts/pin changes occur. Thirteen
outgoing blobs exclude held artwork; Gitleaks scans the candidate without leaks.
Evidence: `test-results/beta12-20261026/`. Follow-up documentation is audited
separately and does not rebuild/replace immutable release bytes. Physical Boox/
Bigme quality, UI responsiveness/memory and lifecycle acceptance remains open.

2026-10-26 Beta 12 preparation: user confirms Android safe mode is enabled on
the affected Boox and explicitly requests the fix plus immediate release.
`test_android_covers` exercises local extraction without the subprocess BIM
extractor, native dimensions/no fake upscale/no thumbnail downgrade, cold module
load, custom-cover API, live-reader borrowing without reload/close, metadata
preservation/ignore flags, failed decode/compress/DB/resource cleanup, visible
hero-first work, foreign-indexer/no-network/provider exclusions, bounds,
cancellation/stale callbacks, cooldown/retry and actual single/bulk refresh
seams. Optional `ORBITUI_NATIVE_SQLITE` points at KOReader's pinned binding for
a real SQLite BLOB commit and failed-write savepoint rollback. Full Lua/LuaJIT,
translation, sealed-package, older native OTA, exact asset/CI/history/artwork/
secret release gates follow. Evidence: `test-results/beta12-20261026/`.
Device checks: keep Android safe mode ON, pause/browse affected shelf pages,
refresh a selected book/batch, compare hero/slot resolution, interrupt by reader,
Home/menu/suspend/rotation, restart and verify saved covers/custom covers and
normal progress. Home has no new Android extractor; one synchronous native
document cannot be preempted, and native crashes/latency remain physical gaps.

2026-10-26 Beta 11 published: `v0.1.0-beta.11` at `03106015`, 18:43:59 UTC,
prerelease. Both full suites pass 117 Python tests/four unchanged source-cache
skips, 74 root Lua files, 483 Bookshelf suites/zero failures/three normal SQLite
exclusions and all 13 original SimpleUI files. Module map 383; syntax 1,051;
translations 43/zero failures. Sealed-byte runs under Lua/LuaJIT pass 8 HTTP,
8 updater/Trapper, 4 real menu-builder/root-dialog, 12 navigation, 3 whole-Home,
14 first-run/error, 4 book-helper, 8 October 26 and 15 Bento geometry cases.
Undeclared-global checks pass three changed host modules. Existing October 26
actual-SQLite supplements remain latest; no database code changes in this fix.

Clean package/source/inventory match; 1,996 files plus manifest, three installed
API 1 slots, 2,062 entries, 29,058,002 expanded bytes. Bootstrap/assets/fonts/
pins unchanged since reviewed main; only the optional two-line native menu seam
changes component code. All 15 outgoing blobs exclude held artwork; one-commit
Gitleaks is clean. Draft and anonymous public assets/API digests match exactly:
ZIP SHA-256 `b9a78e82ffdceaf3b2d0c77da1ec4e7c60319df4eaab60a81dfacd0b68b9b391`,
9,274,291 bytes. Actual Beta 5/9/10 installers pass local Linux native inventory,
rejection/recovery/activation/restart/code rollback and external snapshot/adoption/
persistent rollback; macOS Beta 9 passes all phases too. Anonymous published-byte
LuaSocket/LuaSec discovery/download and all phases pass from Beta 9 and Beta 10.
Main/tag CI `40379763363`/`40379764285` pass. Evidence:
`test-results/beta11-20261026/`. Follow-up docs leave runtime/ZIP unchanged;
older tags/assets remain immutable. Temporary installs do not prove the photo's
403 cause, real menu rendering or physical Bigme/Boox lifecycle/new upstream
acceptance. No automatic index/reset, network bypass or measured speedup.

2026-10-26 Beta 11 preparation: user approves updater UI/error fix and release.
Native Bookshelf menu-builder tests must exercise the optional hosted menu seam
and unchanged standalone fallback, actual OrbitUI version/preview/daily controls,
Swedish labels and real root dialog checkbox callbacks/disabled recovery actions.
HTTP tests must distinguish generic/confirmed 403, 429, 404 and 5xx, preserve the
longest bounded header wait, reject malformed/unbounded timing, omit private
response details and retain TLS/host/byte limits. Trapper/check tests must carry
safe diagnostics, suppress quiet/manual network work until cooldown expires and
retry afterward without activation or preference resets. Run complete Lua/
LuaJIT/translation/sealed/native OTA, clean source/inventory/history/secret and
draft/public/main/tag gates. Evidence: `test-results/beta11-20261026/`.
New device/network UI checks and the October 26 upstream acceptance gaps remain
open; no actual cause of the photographed 403 or measured speedup is inferred.

2026-10-26 upstream main verified/pushed at `706b7341`, not released: both
complete sequential Lua/LuaJIT gates pass 117 Python tests/four existing
external-source skips, 74 root Lua files, 483 Bookshelf suites/zero failures/
three normal SQLite exclusions and 13 original SimpleUI files. Module map 383;
syntax 1,051; translations 43/zero failures. Fresh real-SQLite supplements pass
7 deck, 16 facts, 100 OPDS cases and the daily/year/pages/invalidation ledger.
Sealed-byte runs under both interpreters pass 12 navigation, three whole-Home
cold-load, 14 first-run/error, four book-helper, eight October 26 merge and 15
Bento geometry cases. Native underlay has 16 passing ownership/wake cases.

Every validation-package path/hash/size matches clean candidate source. No
installed path is added/removed; inventory 1,995 plus manifest leaves four API 1
slots, 2,061 ZIP entries and 29,032,084 expanded bytes. Host/bootstrap/assets/
fonts/VERSION remain unchanged. All 194 outgoing blobs exclude held artwork;
Gitleaks scans 13 non-merge commits without leaks. Validation ZIP SHA-256
`119cd716929a3797c0d8cc13ff13ccd74323994ed2a37a433481fede8b80a6e4`,
9,265,056 bytes. Actual public Beta 9 native installer passes local macOS native
SHA/libarchive inventory, missing-module rejection, activation/restart/code
rollback, truncated-download recovery and external snapshot/adoption/persistent
rollback against candidate bytes. Temporary installations only; no device or
public release changes. Final evidence uses `*-current.log` and
`audit-current.json` in `test-results/upstream-20261026/`, not initial-target
logs. The immutable public Beta 10 ZIP/tag are unchanged. Headless success does
not close physical editor/rotation, wallpaper/night, image-screensaver wake,
module-toggle or Fast Book Closing/external-plugin acceptance gaps.
Main CI `40374393514` passes both interpreter jobs at this exact candidate,
including integration/translations/package/native OTA. Node/runner migration
annotations are warnings. Follow-up verification docs leave runtime/ZIP intact.

2026-10-26 upstream maintenance preparation (no release): five Bookshelf commits
through `c37580a1` (6.0.3), four SimpleUI commits through `b1580f90`. Preserve
C01-C11, VERSION/public Beta 10 bytes, existing layouts/profiles/settings/artwork.
Eight new merge cases exercise the whole wallpaper module's single-raster ownership,
legacy painting API, bounded decode/error retry, constructor/allocation/fill/paint
cleanup, copy-only library-opacity migration, fixed-grid stacking opt-in, free
percentages, later-page statistics demand and Flow night-mode source ownership.
They also cover categorized/instanced module lookup and actual picker navigation,
retaining external OrbitUI modules under Other and adding only the chosen item.
The existing geometry suite gains two real page-builder cases for stacked gaps,
warm mode invalidation and unsnapped free widths. Native underlay coverage adds
screen-hook nil results/owner-safe teardown/reinstallation beside new sleep/wake
cases. Native rendering/services are stubbed. Full gates, translations, sealed
package/source/history/artwork/secrets and native OTA validation are required;
evidence `test-results/upstream-20261026/`. New editor/rotation, wallpaper/night,
screensaver wake, module switches and Fast Book Closing/BookOrbit/patch device
checks remain open; no measured Bigme speedup or OTA publication is inferred.

2026-10-25 beta.10 published: tag `v0.1.0-beta.10` at `0a2ea22b`, 22:58:45 UTC,
prerelease. Complete sequential Lua/LuaJIT gates pass: 73 root Lua files,
117 Python tests/four unchanged external-source skips per run, 482 Bookshelf
suites/zero failed/three normal SQLite exclusions, all 13 original SimpleUI
files. Module map 383; LuaJIT syntax 1,049; translations 43/zero failures.
The four whole-module helper/opener, 12 navigation, three cold-load Home and
14 first-run/error cases also pass on sealed ZIP bytes under both interpreters.
All eleven changed runtime modules pass Luacheck's undeclared-global checks
with the explicit KOReader host globals; optional broader style lint reports
unused/shadowing warnings, not undeclared globals. Fresh actual-SQLite runs
pass 7 deck, 16 facts, 100 OPDS cases and the SimpleUI ledger checks.

Every package file matches committed source and manifest hash/size. No old path
is removed; only the Beta 10 note is added. Inventory 1,995 plus manifest leaves
four installed API 1 slots; 2,061 entries, 27,950,557 expanded bytes. All 42
outgoing blobs exclude held artwork; Gitleaks scans ten non-merge commits with
no leaks. Host/SimpleUI/assets/fonts/bootstrap remain unchanged; Bookshelf
matches the reviewed import. ZIP SHA-256
`d461f9afd5a1e122df4bacfa44b4e6595b27a024acc0e43b9bd78739d21cdd43`,
9,035,141 bytes. Draft and anonymous public bytes/digests match exactly.

Actual public Beta 9 and Beta 5 installers pass local Linux and public-byte
anonymous TLS discovery/native SHA/libarchive inventory, missing-module
rejection, activation/restart/code rollback, truncated-download recovery and
external snapshot/adoption/restart/persistent rollback. Local macOS Beta 9
also passes all phases. Main/tag CI `40242459682`/`40242459905` and upstream
watch `40242459666` pass at the exact candidate. Evidence:
`test-results/beta10-20261025/`. These are temporary installations, not reader
tests. Home/navigation has user confirmation; new cover refresh/repaint/tick/
module-key and broader Bigme/external-plugin physical acceptance remains open.
Verification follow-up docs do not rebuild or replace the immutable assets.

2026-10-25 beta.10 preparation: explicit user request to merge upstream, push
and publish. Review all eight Bookshelf commits through `5f726c25` (6.0.2),
retain SimpleUI `40b301f0`; conflict-free unsquashed merge `0db81b46`.
New native cases cover refresh/requeue, clipped colour shadows, status bounds,
covered-window ticks, module book helpers and editor key focus. The four-case
`test_module_book_integration` loads both entire helper/opener modules with
native services stubbed, checking live-host/deferred-close delivery, detail
hydration, ReaderUI fallback and adopted surface ownership. Update the runtime
version fixture, not production code, from 6.0.0 to 6.0.2. Re-run both complete
gates, translations, sealed-byte regressions, inventory/history/artwork/secrets,
actual public Beta 9/Beta 5 native OTA and draft/public/main/tag verification.
Evidence: `test-results/beta10-20261025/`. No new runtime path or data migration;
one installed release note should leave four slots under the old API 1 limit.
User confirms Home and Beta 9 navigation work on Boox; new cover-refresh,
colour repaint, minute-tick/overlay, module-key, rotation and Bigme lifecycle/
external-plugin checks still need physical testing. No native Android mutex
crash diagnosis or measured speedup is inferred.

2026-10-25 beta.9 published: tag `v0.1.0-beta.9` at `a4bb9acb`, 19:49 UTC,
prerelease. Both complete Lua/LuaJIT suites pass: 72 root Lua files, 117 Python
tests/four unchanged external-source skips, 478 Bookshelf suites/zero failures/
three normal SQLite exclusions, all 13 original SimpleUI files. Module map 383,
LuaJIT syntax 1,044, translations 43/zero failures. The 12 navigation, three
whole-Home-load and 14 first-run cases also pass on sealed ZIP bytes under both
interpreters. Explicit-host-globals Luacheck passes on all seven changed runtime
files. Source/inventory comparison, all 31 outgoing blobs/held-artwork checks and
four-commit Gitleaks pass. No existing path is removed; only the new release note
is added. Components/pins/bootstrap/fonts/artwork are unchanged; 1,994 inventoried
files plus manifest leave five API 1 slots. Local and anonymous published-byte
Linux/LuaSec/native OTA from actual Beta 8 and Beta 5 pass release discovery,
SHA/archive verification, activation/restart, rollback, missing-module/truncated
download rejection and external snapshots/adoption/persistent rollback. Main/tag
CI `40227604923`/`40227604800` pass. Draft/public assets match the build exactly:
ZIP SHA-256 `3a2c8fab178e01ff99822b8b8a6105bc4d70228f42a2f6fa227a6275403842c9`,
9,025,063 bytes. Evidence: `test-results/beta9-20261025/`. No database supplement
was repeated for this host-only change; recorded Beta 6 supplements remain latest.
New physical Boox/Bigme navigation/reader-transition checks below remain open.
The earlier user-confirmed Beta 8 Home check is not native Android crash acceptance.

2026-10-25 beta.9 publication preparation: the user explicitly approved push
and publication after disclosure that the new navigation flow still needs device
testing. Re-run both complete suites and translations on the versioned tree,
the 12 navigation cases and retained Home regressions against sealed ZIP bytes,
source/inventory/history/artwork/secret audits, real public Beta 8/Beta 5 native
installers against local and public bytes, draft/public digest checks and main/tag
CI. Preserve all component source/pins/fonts/artwork/bootstrap API 1. Only the new
release note adds an installed file: expected 1,994 plus manifest, five API 1
slots remain. Evidence: `test-results/beta9-20261025/`. Physical checks below
are not replaced by these headless gates. Keep Beta 8's public assets immutable.

2026-10-25 Bookshelf navigation (local/unreleased): the user confirms Beta 8
Home works, then reports a silent `open_bookshelf_prose` navbar action on a fresh
Boox. Reproduce missing legacy profile rejection and cover a first-class default
Bookshelf action without prose/comics, saved-bar/label/icon preservation,
explicit persistent removal, direct profile buttons/targets, same-view defaults,
missing/disabled repair, full-bar explicit replacement, correct generic/specific
indicators, real deferred profile enforcement after simulated reader parking,
newer-request ownership, and minimum/navpager limits. The 12-case new suite loads
the complete config and QA modules, real library model/profiles, bridge and host
adapters; native delivery/rendering/reader lifecycle are stubbed. Run both full
gates, translations and a clean local validation ZIP; do not publish or replace
Beta 8 assets. Evidence: `test-results/bookshelf-navigation-20261025/`.
Verification completed locally at candidate `2366897f`: both complete Lua/LuaJIT
gates pass (117 Python/four unchanged skips, 478 Bookshelf/zero failed/three
normal SQLite exclusions, all 13 original SimpleUI files). All 72 root Lua files
were rerun under both interpreters after the final label/test refinements.
Module map 383, LuaJIT syntax 1,044, translations 43/zero failures. All 12 new
cases also pass under both interpreters against the extracted sealed ZIP using
`ORBITUI_TEST_ROOT`. This includes an empty profile inventory/no chosen home,
not merely a home-folder-generated Library. Package/source/hash comparison
passes: the same 1,993 inventoried paths plus manifest; no additions/removals,
unchanged component source/pins/bootstrap/fonts/artwork, six API 1 slots remain.
All 15 candidate blobs exclude the held artwork; Gitleaks reports no secrets.
Local validation ZIP SHA-256:
`10fd487498b313add62e47c719f52b2456a069944c8eb9ebd819bf6f56681735`.
This same-version ZIP is validation only, not a replacement public Beta 8 or an
install recommendation. Follow-up tests/docs do not change candidate runtime.
Physical acceptance: fresh Boox with no home/with a chosen home; open Bookshelf
from Home and the file browser; create Prose/Manga with separate chips; select
each as a button target and as separate buttons; full-bar replacement/cancel;
remove/restart; rename/disable a target; verify Bigme's existing aliases and
chip style settings; parked-reader returns, rotation and dock indicators.

2026-10-25 beta.8 published: tag `v0.1.0-beta.8` at `50edce78`, 19:00 UTC,
prerelease. Both complete suites pass: 71 root Lua files, 117 Python tests/four
unchanged skips, 478 Bookshelf suites/zero failed/three normal SQLite exclusions,
all 13 original SimpleUI files. Module map 383, LuaJIT syntax 1,043, translations
43/zero failures. The three whole-engine and 14 first-run cases also pass on
sealed ZIP bytes under both interpreters. Explicit-host-globals Luacheck passes
for the complete engine/Home/navigation sources. Inventory/source equivalence,
all nine outgoing blobs/held-artwork checks and two-commit Gitleaks pass.
The sole runtime difference from Beta 7 is one import; no file is removed.
Both public Beta 5/Beta 7 native installers pass local and anonymous published-byte
Linux/LuaSec discovery, native hash/archive verification, activation/restart,
rollback, missing-module/truncated-download rejection and external snapshots.
Main/tag CI runs `40223707342`/`40223707268` pass. Draft/public assets exactly
match the sealed build: ZIP SHA-256
`ebd0271530e30cb2173ca9e87c974351321b60b7c314ffc38179e3f111b82bca`,
9,012,570 bytes; 1,993 inventoried files plus manifest, six API 1 slots remain.
Evidence: `test-results/beta8-20261025/`. Physical Go Color 7 Home/native-crash
and wider Bigme acceptance remain outstanding. No new database supplement was
needed for this import-only hotfix; Beta 6's recorded supplements remain latest.

2026-10-25 beta.8 preparation: the supplied photo identifies a missing
`Blitbuffer` global at engine module initialization, line 288. The new
`test_home_module_load.lua` loads the ENTIRE engine without ambient Blitbuffer
or logger, not an extracted factory. Both interpreters reproduce that exact
error before the one-line import fix and pass afterward. Three cases cover
whole-module exports/colour initialization and Home/Custom Screen opening,
fresh/existing settings, identity, callbacks and cached-state preservation.
Native construction/rendering and surrounding services remain stubbed. Retain
the 14 first-run/error/retry tests too; run both suites against sealed ZIP bytes,
both full gates, translations, package/history audits and real Beta 5/Beta 7
native OTA/rollback. Evidence: `test-results/beta8-20261025/`. Neither this
reproduction nor headless tests establish native Android crash resolution.

2026-10-25 beta.7 published: tag `v0.1.0-beta.7` at `31f287e1`, 18:34 UTC,
prerelease. Both complete Lua/LuaJIT suites pass (70 root files, 117 Python tests
with four unchanged skips, 478 Bookshelf suites with zero failures/three normal
native-SQLite exclusions, all 13 original SimpleUI files). Module map 383,
LuaJIT syntax 1,042, translations 43/0 failures. All 14 new cases also pass on
the extracted sealed ZIP under both interpreters. Exact source/inventory and
outgoing held-artwork/secret audits pass. Both public Beta 5/Beta 6 installers
pass local and anonymous published-byte Linux/LuaSec discovery, native hash/
archive verification, activation/restart, rollback, missing-module/truncated
download rejection and external snapshots. Main/tag CI runs
`40221675093`/`40221674987` passed; draft/public assets match the tested build.
Evidence: `test-results/beta7-20261025/`. Physical Home/native-crash retesting
on the affected Go Color 7 and wider Bigme acceptance remain outstanding.

2026-10-25 beta.7 preparation: reproduce the missing-logger failure on a fresh
Home, not only a configured/onboarded fixture. `test_home_first_run.lua` executes
the real Home facade and generic open factory with native services stubbed;
all 14 cases pass under Lua/LuaJIT after the first case fails on the previous
source. Cover absent/false/true onboarding flags, host no-op onboarding, original
callbacks/shared identity, real require failures and owned-sentinel cleanup,
retained initial cause, partial constructor/show/hook failures, close/notification
failures, third-party replacement ownership and the actual Home action.
Persistent error messages must not auto-reopen Home on close. Run this suite
against extracted release bytes too, then both full gates, translations, clean
packaging and public Beta 5/Beta 6 native OTA/rollback. Evidence:
`test-results/beta7-20261025/`. No physical Home/native-crash resolution is inferred.

2026-10-25 beta.6 publication completed: tag `v0.1.0-beta.6` at `7e573fd9`,
published 17:52 UTC as a prerelease. Both complete local Lua/LuaJIT runs and all
43 translations pass; native SQLite deck/facts/OPDS/ledger checks also pass.
The sealed package contains 1,991 inventoried files plus manifest (eight API 1
file slots remain). All 876 outgoing blobs exclude the held bitmap; Gitleaks
reports no leaks across 188 commits. Draft/public downloads match the build
exactly. Local macOS/Linux and anonymous public-byte Linux/LuaSec OTA from the
actual Beta 5 installer pass discovery, full native hash/archive verification,
missing-module rejection, activation/restart, code rollback, truncated download
and external snapshots/restart/persistent rollback. Main/tag CI runs
`40218238089`/`40218233505` passed. Evidence: `test-results/beta6-20261025/`.
Beta 5 remains immutable; the physical Bigme checklist remains open.

2026-10-25 beta.6 publication preparation: the user explicitly requested push
and publication after disclosure of the remaining Bigme checks. Keep prerelease
status; no new physical-device acceptance is claimed. Re-run both complete
Lua/LuaJIT suites and translations on the versioned tree, seal/audit the exact
clean-commit ZIP and all outgoing history/artwork/secrets, and retain bootstrap
API 1 and existing assets/fonts. Exercise the actual public Beta 5 installer
against local and downloaded public Beta 6 bytes, including activation/restart,
rollback and external snapshots. Verify draft/public asset digests and main/tag
CI. Evidence: `test-results/beta6-20261025/`. The device checklist below remains
open. The standing merge authorization now includes audited pushes, not releases.

2026-10-25 reviewed upstream import (unpublished): Bookshelf 6.0.0 plus
follow-ups through `fc1103a3`, SimpleUI 3.0 through `40b301f0`. Reconcile the
previous ZIP snapshot without discarding original suites or OrbitUI choices.
Regression coverage includes scoped group restoration, hosted grid/deck rollback
keys, failed SQLite transactions, complete/retryable daily statistics, Insights
year ranges, bounded aspect-true sticker ownership, independent labels/bindings,
top/dock gesture exclusions, nil-return/third-party underlay hooks and navigation
generations. Full sequential Lua/LuaJIT and translations are required; supplement
the normal runner's three SQLite exclusions with actual native database runs.
Evidence: `test-results/upstream-20261025/`.

Bigme checks still required: existing top-panel and fullscreen module layouts
before/after migration and rotation; module move/resize/page/palette controls;
Shelf/Ornament modules among books; Pin here alongside bound add-ons; labels,
bindings, captions and aspect-true series stickers; Highlights from both Home
and Library; menu/sleep underlay restoration, day/night/grayscale; statistics
after reader return or cloud import; external BookOrbit/MAL/Patch Manager hooks.
Headless checks do not establish device performance or physical acceptance.
VERSION remains Beta 5 until a separate release request; a local validation ZIP
must never replace the public Beta 5 asset or be described as a new OTA release.

2026-10-23 beta.5 publication: user explicitly requested push and publication
after disclosure of the remaining Bigme checks. Retain the existing beta's
limited device evidence; this is a prerelease, not new physical acceptance.
Re-run both full Lua/LuaJIT suites and translations on the versioned tree,
audit all outgoing Git objects (including the release-snapshot parent), secrets,
held artwork, sealed inventory and unchanged bootstrap/Bookshelf/artwork.
Exercise the actual public Beta 4 installer locally and against anonymous public
Beta 5 bytes, including restart, rollback and external-runtime snapshots. Verify
main/tag CI and exact downloaded draft/public assets before handoff.
Evidence: `test-results/beta5-20261023/`; the device checklist below remains open.

2026-10-23 SimpleUI 3.0 release-ZIP import (unpublished): verify the exact official
asset against its recorded digest, then preserve all original suites. New
regressions exercise copy-only badge/folder migrations, failed-migration retries
and embedded deferral, legacy stacked/percentage Bento layouts and explicit
fixed-span activation, independently aligned new rows, retryable chart/session
queries, the old Reading Stats module alias, Lua 5.1 varargs and owner-safe
night-mode teardown beneath external wrappers. Native search tests execute the
new dialog facade; icon tests retain custom sources, weights, cancellation and
both legacy picker signatures. Package all new fonts/OFL notices, critter assets
and module paths; keep the public VERSION/bootstrap and Bookshelf pin unchanged.
Evidence: `test-results/upstream-simpleui3-20261023/`.

Physical acceptance still required on Bigme B7 Pro: existing Home/Custom Screen
layout before editing, new preview and width/movement controls, detailed stats
and charts after reader return, accent day/night and grayscale, font selection
and fallback, optional Tiny Critter, dialog keyboard/touch/D-pad, suspend/resume,
and BookOrbit/MAL/Patch Manager interactions. No device acceptance or release
approval is inferred from headless tests or this import request.

2026-10-22 beta.3: reviewed Bookshelf 5.5.5 plus PR #544. Run both complete
Lua/LuaJIT suites, including the upstream tests for base-shelf Back/Folder up,
refresh action, cached ratings, read-state sort invalidation and spine colour
reset. Additional regressions preserve doc_pages/rendered-cache priority with
stable labels disabled, lazy variable-width glyph construction and the Shelf
size translator after wrapping/repainting. Verify unchanged bootstrap and
artwork, sealed packages, public bytes and native Beta 2 upgrade/rollback.
No new physical-device test is claimed: check corner-star fit, tall top panels,
gesture navigation, colour resampling and your Home/Library/Manga layout after
updating. Evidence: `test-results/beta3-20261022/`.

2026-10-19 beta.2: user requested publication after the reported headless tests
and remaining device gap. No new physical-device result is claimed. Coverage
includes complete external-root snapshots, deferred main-process activation,
unchanged/older factory copies, incomplete/corrupt inventories, symlink parents,
cancelled/stale activation, failed startup, manual rollback and explicit retry.
The stable bootstrap and API 1 remain unchanged. The packaged native smoke test
also exercises import/restart/rollback after ordinary OTA installation.

Ornament channel migration accepts only the exact old/new repository prefixes,
retains cached catalogs and registry state, and rejects changed immutable pack
versions. All six ZIPs and previews in the new repository are byte-identical to
the original release; the legacy release remains intact. Native HTTPS/archive
testing installs from legacy URLs, refreshes the new catalog and verifies that
updates preserve local captions, deletions, enablement and placement. Actual
app-store installation and the extra-restart prompt still need device feedback;
Storefront's separate installer fix must be released first.

2026-10-19 beta.1: the user confirmed the alpha.55 ornament menu now works and
explicitly approved the first public beta. Earlier reader feedback confirmed
the retained layout, restart and setup/preset controls. This is limited device
evidence, not a completed fresh-install/device matrix.

Release review found native Bookshelf 5.3+ settings were not selected by the
flat-path adapter. Beta.1 reads the existing native layout in place when no flat
settings/backup exists, retains native reader-line keys, snapshots native Lua
settings and recognizes that install as existing during onboarding. Regressions
cover both layouts and `.old`, deterministic flat precedence, stable per-session
paths, auxiliary stores/caches/SQLite companions, no file moves, native read/write,
backup failure and preservation, and no automatic setup prompt. Native standalone
migration still needs wider physical-device feedback. No upstream pins or artwork
changed. Public documentation now separates upstream credit, OrbitUI additions,
installation, limited backup coverage and rollback caveats.

2026-10-19 alpha.55 release preparation: reproduce opening the
ornament add-on menu from Home with pre-existing, unmanaged ornament folders.
The status-label branch shadowed the gettext function with the numeric loop
index, failing before the menu opened or any download started. The regression
test fails on the released code under both Lua and LuaJIT, then passes after
renaming the two loop indexes. Cover each legacy Manga folder in both native
roots, with Swedish and English labels, and assert opening the menu neither
downloads/adopts artwork nor changes installed state or theme switches. Preserve
the existing install/update/placement tests. Device confirmation is still needed.

2026-10-19 ornament placement (unpublished): test the read-only matching default,
per-pack random choices, disabled-state preservation, failed atomic writes,
restart, stale update plans and preference retention across update/reinstall.
Use the real native dealer/planner for mixed modes, ordinary bust row limits,
targeted author priority, broad/narrow rows, bare shelves and pagination/render
agreement. Check default spacing vs random spacing, dynamic bindings, saved
manual deck order and parked page-cache invalidation. Exercise the translated
menu's selection/cancel path. Device acceptance still needs mode switching,
paging, restart and updating a pack in both Library and Manga; headless tests
do not prove native touch-menu layout or e-ink rendering.

2026-10-19 ornament languages (unpublished): every information card in all six
add-on packages must carry Swedish and English text, identical source/licence
links, and captions no longer than the native 4000-byte limit. Changed source
text requires reviewed translations. Exercise Swedish locale variants, English
fallback for other/missing languages, native caption-layer precedence, custom
text preservation and three-way metadata updates with Lua and LuaJIT. Check the
actual built ZIPs, not only the translation source. On-device acceptance still
needs installing/updating a pack, opening zoom cards in both languages after
restart, and verifying a reader-edited caption remains unchanged.

2026-10-19 alpha.53 publication preparation: the user explicitly chose one final
OTA test alpha because the standalone build has not been tested on the reader.
Release all four configuration stages together; do not label this beta. Re-run
the complete sequential Lua/LuaJIT suites, translations and clean-commit package.
Audit runtime changes against public alpha.52, exact assets/bootstrap/upstream
pins, outgoing history, held artwork and secrets. Exercise alpha.52's native
installer before publication and against anonymous public bytes, including
activation, restart, rollback and interrupted download recovery. Verify main/tag
CI and downloaded draft/public assets. Evidence: `test-results/alpha53-20261019/`.
The release checklist in `releases/0.1.0-alpha.53.md` requires physical tests of
both preserved upgrades and an isolated fresh setup before beta approval.
The first full run caught an obsolete source-shape assertion in Bookshelf's
ornament-frequency test. Replace it with execution of the real dial row,
covering live apply plus host override, read-only callbacks and restoration of
the saved frequency. Re-run both complete suites; no runtime workaround is used.

2026-10-19 standalone appearance stage 4 (unpublished): test neutral defaults
before component seeding, existing OrbitUI defaults, first-time adoption over
standalone component settings, persistence, unknown schemas and failed writes.
Exercise native per-chip/profile/global orientations and series toggles, reversible
Classic/Minimal overrides, singleton grouping, active/parked pagination caches,
targeted and ordinary ornament suppression, optional independent pack installation,
session shuffling, confirmation/cancel and setup drafts. Both runtimes must pass
the existing geometry, ornament, settings, integration and upstream suites.
Evidence: `test-results/appearance-presets-20261019/`.

Device acceptance additionally needs all three presets on physical shelves in
Library and Manga, after paging, opening/returning from a series, restart and
changing a native chip style. Test a fresh settings copy without integrations,
and an existing setup with custom packs/backgrounds/icons. Confirm no artwork
is installed on any first launch or preset selection; Add-ons explicitly installs
the packs, Minimal hides every ornament, and returning to Shelf settings restores
saved choices. Test profile chips sharing IDs with native tabs. Verify touch-menu
refresh and Home/back navigation. Do not infer device acceptance from headless tests.

2026-10-19 standalone setup stage 3 (unpublished): exercise detection before
component defaults, fresh/FileManager and reader-first launches, preserved
upgrades, one automatic prompt per session, pending/skip/reopen, teardown and
late callbacks. Draft tests cover folder changes, stable IDs, stale snapshots,
removable drives, launch targets, additive dashboard pages, ordered/capped bar
buttons, save/flush failures and touched-key rollback. Verify standalone
SimpleUI still owns its original onboarding while the embedded instance does
not overwrite launch/book-close choices. Optional integration inspection must
work without installed providers and make no provider/client calls or show
credentials. Run both runtimes, translations and a sealed development ZIP from
the actual working tree, without committing or changing VERSION/upstream pins.
Evidence: `test-results/setup-guide-20261019/`.

Device acceptance for this stage: use an isolated fresh KOReader settings copy,
then a copy of an existing OrbitUI setup. Test Cancel, Skip, Review/Apply and
reopening from settings; folder picker/keyboard/back in both orientations;
reader-first startup; changes to the dock and Home after restart; disabled or
missing providers and no network. Verify old shelves, custom pages, icons,
book-close behavior and credentials remain intact. Recovery tests include
unwritable settings and interrupted startup. Headless tests are not device
acceptance; artwork/public-release review remains separate.

2026-10-19 alpha.52 publication preparation: explicitly requested for Manga III.
The implementation passed 696 Lua / 697 LuaJIT root cases in 54 suites,
407 Bookshelf suites (two existing environment skips), all 13 SimpleUI files,
108 Python tests (four existing external-source skips), 43 translation
catalogues and clean-commit packaging. Re-run both runtimes for the release;
audit the exact runtime delta against public alpha.51, outgoing history,
held artwork and secrets. Verify both CI refs, downloaded draft/public bytes
and alpha.51's native installer, including activation, restart and rollback.
Only the new Manga III artwork/metadata and its series registration are added;
older assets, component code, upstream pins and bootstrap remain unchanged.
Evidence belongs in `test-results/alpha52-20261019/`. Keep prerelease status;
physical Bigme appearance and interaction remain unverified.

2026-10-19 alpha.51 publication preparation: explicitly requested after the
Oneshots/singleton boxes, enlarged dashboard pagination/swipes and editable
card headings. Only VERSION and release documentation change during preparation.
Re-run full sequential Lua/LuaJIT suites, translations, clean-commit packaging,
outgoing-history/artwork/secret audits and both CI refs. Compare all runtime
changes with public alpha.50; bootstrap, assets and upstream pins must remain
identical. Exercise alpha.50's native installer before publication and against
anonymous published bytes, including activation, restart, rollback and failed
download recovery. Verify downloaded draft/public hashes. Evidence belongs in
`test-results/alpha51-20261019/`. Keep prerelease status; no physical Bigme
acceptance is inferred from these headless tests.

2026-10-19 Oneshots and singleton boxes (unpublished): exercise exact local
directory matching, nested title folders, duplicate files, separate same-named
directories, real series named Oneshots, cached metadata, grouped stubs and
one-volume series on ordinary and profile shelves. Verify unmodified native
defaults, incomplete/windowed-list guards, grid/search/OPDS exclusions, scoped
folder chips, pagination/letter-jump identity and source-record immutability.
Native folder tap/hold and image callbacks, path-only navigation restore and
fresh membership fetch must work; the open folder must not rebox its members.
Render singleton and folder counts before/after completion in both colour modes,
and exclude misleading representative ornaments, series binding names and MAL
ratings. Evidence belongs in `test-results/oneshots-boxes-20261019/`. Run full
sequential Lua/LuaJIT, translations and a clean-commit package. No publication
or upstream pin change is part of this request.

Completed automated gates: 694 Lua / 695 LuaJIT root cases in 54 files,
407 Bookshelf suites and all 13 SimpleUI files on both runtimes. Python:
103 tests with four existing external-artwork-source skips; Bookshelf retains
two environment suite skips. All 43 translation catalogues, 318 module paths
and 874 syntax files pass. Physical Bigme rendering, navigation and read-status
acceptance remain open.

2026-10-19 dashboard pagination and swipes (unpublished): test larger arrows,
page-counter type and hit targets near each card bottom at five screen sizes
and three DPI factors, preserving portrait cover size and footer/dock bounds.
Exercise independent west/east paging, mixed arrow/swipe use, clamping, no-op
boundary/empty/single-page swipes, pending-hold cancellation and refreshed data.
Run the native SimpleUI screen-routing methods against the real dashboard
handler: other cards still turn Home pages, hidden modules do not consume
swipes, and vertical and edge gestures retain their file-manager actions.
Evidence belongs in `test-results/dashboard-pagination-20261019/`. Run complete
sequential Lua/LuaJIT, translations and clean-commit ZIP validation without
updating VERSION or public alpha.50 assets. Physical Bigme touch, typography,
redraw, rotation and swipe-direction acceptance remain open.

Completed automated gates: 684 Lua / 685 LuaJIT root cases in 54 files (34
dashboard cases), 407 Bookshelf suites and all 13 SimpleUI files on both
runtimes. Python: 103 tests with the four existing external-artwork-source
skips; Bookshelf retains two environment suite skips. All 43 translation
catalogues, 318 module paths and 874 syntax files pass. The optional schematic
was rendered and inspected with synthetic covers, not native device fonts.

2026-10-19 dashboard card headings (unpublished): exercise all nine editors from
both the shared and native module settings entries. Cover saving, cancel,
per-card reset, blank/invalid values, module reload, per-screen isolation,
Swedish/English menus and unchanged user text after language switches. Renderer
checks cover long UTF-8 headings at three screen sizes and DPI factors in both
hero colour modes, refresh/paging retention and dynamic hero/goal defaults.
Evidence belongs in `test-results/dashboard-headings-20261019/`. Run full
sequential Lua/LuaJIT suites, translations and a clean-commit package; do not
replace the published alpha.50 asset. Bigme keyboard/menu, font truncation and
immediate redraw acceptance remain open.

Completed automated gates: 677 Lua / 678 LuaJIT root cases in 54 files (27
dashboard cases), 407 Bookshelf suites and all 13 SimpleUI files on both
runtimes. Python: 103 tests with four existing external-artwork-source skips;
Bookshelf retains two existing environment skips. All 43 translation catalogues,
318 module paths and 874 syntax files pass. No new exceptions were added.

2026-10-19 alpha.50 publication preparation: explicitly requested after the
verified Bookshelf 5.5.4 merge at `82fd72c9`. Only VERSION and release documents
change during preparation. Re-run complete sequential Lua/LuaJIT suites and
translations, seal a clean-commit runtime and audit all outgoing history for
held artwork and secrets. Compare bootstrap files, SimpleUI and existing assets
with the public alpha.49 ZIP. Exercise the actual alpha.49 installer's native
upgrade/restart/rollback and failed-download recovery; verify both CI jobs and
downloaded draft/public bytes, including anonymous OTA discovery. Evidence
belongs in `test-results/alpha50-20261019/`. Publish as a prerelease; the physical
Bigme checks below remain open, and no device acceptance is inferred.

2026-10-19 reviewed Bookshelf 5.5.4 merge (unpublished): import `982375a7`
after `c7a9db2c`; SimpleUI stays at `7eb80f9e`. Run complete sequential Lua and
LuaJIT suites, translations, then a clean-commit package. Evidence belongs in
`test-results/upstream-20261019/`. New regressions cover native/host binding
control exclusivity, preserved profile/series choices, per-root history sorts,
and embedded dock priority with FileManager or a parked reader. All incoming
cache, deferred-statistics, e-ink refresh, binding and gesture suites must run.
No new failure allowances or upstream settings migrations are permitted.

Completed: both runtimes pass all 407 Bookshelf suites, all 13 SimpleUI files
and root integration tests (670 Lua / 671 LuaJIT cases including the four
separately run Lua dock cases). All 43 translation catalogues, 318 mapped paths,
874 syntax files and the 103 Python checks pass, with the existing four artwork
cache and two KOReader-SQLite suite skips. The added profile-scoped history-sort
case also passes its focused Lua run. Clean committed source `05cb0b83` packages
successfully with 1,888 manifest files and stays within the reviewed OTA bounds.
The final documentation-only commit is repackaged, never published over alpha.49.

On the Bigme, still verify Pocket/Kanzenban and series overrides, completed and
partly filled boxes, MAL/title cutouts, Library/Manga dock taps/holds, gestures
in ornament zoom/book details after returning from reading, opt-in full-refresh
cadence in day/night mode, and reopening cached statistics cards. Headless
tests do not establish device timing, rendering or touch acceptance. VERSION
and published OTA assets remain unchanged until a separate publication request.

2026-10-18 alpha.49 publication: the user confirmed the alpha.48 installation
and restart, satisfying the bridge prerequisite. Publish the pending Manga /
Manga II ornaments and Solar v1.1.0 icons with the already-reviewed updater.
Re-run sequential full Lua/LuaJIT suites, translations, clean-commit packaging,
original-artwork/outgoing-history audits, native alpha.48 upgrade/rollback,
CI and downloaded draft/public bytes. Evidence belongs in
`test-results/alpha49-20261018/`. Keep bootstrap files and upstream pins intact,
and preserve the unpushed design branch. No physical-device acceptance of the
new artwork is claimed; check series adjacency, enabled-pack selections,
tap-to-zoom and icon rendering on the Bigme after installation.

2026-10-18 alpha.48 bridge preparation: the user chose an OTA-compatible small
intermediate release before publishing the larger artwork bundle. Build from
public alpha.47 only; keep all assets, bootstrap files and upstream pins
byte-identical. Test 128 MiB ZIP / 256 MiB expanded bounds, retained per-file,
file-count and manifest limits, and the longer bounded file-download timeout.
The package sealer enforces the same limits and the native smoke harness now
executes release selection before download/extraction.

Gates: full sequential Lua/LuaJIT suites, translations, a clean sealed ZIP under
64 MiB, actual alpha.47-to-alpha.48 native OTA/rollback, a private over-64-MiB
fixture accepted by alpha.48 but rejected by alpha.47, outgoing-history/artwork
audits, both CI jobs, draft download hashes and anonymous public OTA. Evidence
belongs in `test-results/alpha48-bridge-20261018/`. Headless checks are not Bigme
device acceptance. Do not publish the large successor until the user confirms
alpha.48 has been installed and KOReader restarted.

2026-10-18 alpha.47 publication preparation: requested after `31f5fdfc`, including
the opt-in Reading dashboard, independent two-way book-row paging and the earlier
per-shelf title-on-cover option. Re-run complete sequential Lua/LuaJIT suites,
translations and a clean-commit package. Audit all outgoing history/runtime
assets against published alpha.46, retain stable bootstrap/API 1, and test the
actual alpha.46 installer's upgrade/rollback and failed-download recovery.
Verify both CI jobs, downloaded draft assets and anonymous public discovery,
download and installation. Evidence belongs in `test-results/alpha47-20261018/`.
No device acceptance is inferred from these gates: physical Bigme typography,
touches, night mode, rotation and reading-return behavior remain to be checked.

2026-10-18 optional Reading dashboard (unpublished): `tests/test_dashboard.lua`
checks additive enable/disable and later user edits, duplicate/finished/abandoned
book filtering, existing cached goal/source selection, no-cache/offline handling,
auto-refresh opt-out, card chrome ownership, footer/margin reservation, five
screen geometries at three DPI factors, native book/hold actions, independent
two-way cover pagination, disabled end arrows, partial last pages, changed lists,
progress refresh and borrowed-cover replacement. Shared-menu tests cover its
registration and entry point. The optional
`ORBITUI_DASHBOARD_PREVIEW=/path/preview.svg lua tests/test_dashboard.lua`
renders a schematic of those widget positions with illustrative data/cover art
and approximate fonts; it is not a native raster/font test. Full evidence lives
under `test-results/dashboard-20261018/`.

2026-10-18 per-shelf series-title placement (unpublished follow-up to alpha.46):
complete sequential Lua/LuaJIT runs passed with 626/627 root cases in 52 files,
395 Bookshelf suites, all 13 SimpleUI files and 91 Python checks. All 43
translation catalogues pass; 317 module paths and 852 LuaJIT syntax files pass.
Existing SQLite/native-font/absent-Bookends and four external artwork-source
audit skips remain; no new failure allowances. Evidence is under
`test-results/series-title-20261018/`.

Focused tests cover independent native/nested/prose/manga shelf choices,
reload and invalid preferences, English/Swedish menus, immediate invalidation,
warm planner/pagination parity, full-height aspect-true bottom fitting, long
and CJK titles, tiny images, completed boxes, MAL/count separation, changing
custom-image dimensions, day/night/DPI and text reinit/free ownership. A
schematic preview from native paint calls was inspected; it is not a device
screenshot and uses placeholder art, stubbed spines and approximate fonts.
Package only a clean commit and compare its complete inventory to published
alpha.46; never replace the published asset. VERSION remains alpha.46, with
no push, tag, release or OTA change. Physical Bigme font legibility, colour/night,
small/large boxes, Paperback/Kanzenban and tap/hold still need device acceptance.

2026-10-18 alpha.46 publication preparation: explicitly requested after the
rounded rating-notch follow-up `fdc7958d`. Complete sequential Lua/LuaJIT gates
passed on the versioned tree: 615/616 root cases in 51 files, 395 Bookshelf
suites, all 13 SimpleUI files, 91 Python checks, 43 translation catalogues,
317 module paths and 850 syntax files. Nine actual MAL provider probes also
passed on each runtime, using fixture settings without plugin initialization
or network. Existing SQLite/native-font, absent-Bookends and four external
artwork-source skips remain; no failure allowances were added.

The remaining publication gates seal a clean-commit package.
Audit the full inventory and outgoing history, including held artwork; compare
bootstrap/API, upstream pins and assets with public alpha.45. Exercise the
actual alpha.45 installer for upgrade/rollback and truncated-download recovery,
both CI jobs, downloaded draft hashes and anonymous public discovery/install.
Store evidence in `test-results/alpha46-20261018/`. Only VERSION and release
documentation change during publication preparation. Physical-device corner,
colour/night, typography and interaction checks remain open; this is a prerelease.

2026-10-18 rounded MAL cutout (unpublished follow-up to alpha.45): the rating
uses the native stencil, mirrored to the top-left, instead of an overlay frame.
Focused checks cover mirrored light edges/curves, text-dependent notch widths,
unchanged aspect/geometry, label/count/title separation, tiny-cover omission,
score removal/restored pixels, day/night ink, custom-image refits/fallbacks,
provider isolation and text lifecycle. Complete sequential Lua/LuaJIT gates
pass 615/616 root cases in 51 files, 395 Bookshelf suites, all 13 SimpleUI files
and 91 Python checks. All 43 translation catalogues, 317 module paths and 850
LuaJIT syntax files pass. Existing SQLite/native-font/external-artwork/absent-
Bookends skips are unchanged. Nine actual MAL-provider fixture probes also
pass on each runtime without plugin initialization or network access.
Logs, the shape-only preview and clean-commit package audit belong in
`test-results/rating-notch-20261018/`; no device acceptance or publication is
implied. The package comparison allows only the two renderer/adapter files
and four documentation files to differ from published alpha.45.

Device checks still required: inspect the corner on actual colour and greyscale
e-ink, particularly Paperback/Kanzenban, small covers, large badge fonts, night
mode and fully read series. Confirm rating refresh/unlink, count/overflow/name
clearance and unchanged tap/hold behavior. The preview uses schematic artwork
and approximate fonts, not native device pixels.

2026-10-18 alpha.45 publication preparation: explicitly requested after the
Kanzenban (`a8dd8f45`) and MAL star-rating (`f15f666e`) follow-ups. Re-run complete
sequential Lua/LuaJIT gates and translations on the versioned tree, then build
from a clean commit. Audit runtime and outgoing history for held artwork;
compare bootstrap/API, upstream pins and assets with public alpha.44. Exercise
alpha.44's real installer for upgrade/rollback and truncated-download recovery,
both CI jobs, downloaded draft hashes and anonymous public discovery/install.
Evidence belongs in `test-results/alpha45-20261018/`. Only VERSION and release
documentation change in this step. This remains a prerelease; the physical
Bigme height/rating/interaction checks below remain outstanding.

The versioned tree passes 610/611 Lua/LuaJIT root cases in 51 files, 395
Bookshelf suites, all 13 SimpleUI files and 91 Python checks. Translation
validation passes all 43 catalogues; module/syntax checks cover 317 paths and
850 Lua files. Existing skips are unchanged. The nine actual MAL-provider
fixture probes also pass on both runtimes, without plugin initialization or
network access. Final package, CI and publication receipts live with the logs.

2026-10-18 MAL series-box rating (unpublished follow-up to Kanzenban): 13 new
provider/lifecycle cases exercise shared folder links, common-directory
resolution, cached refresh/relink/unlink, missing/invalid/failing providers,
late plugin registration, shared badge typography/palette, font scale/DPI,
tiny-cover omission and explicit text ownership. A new real native box-paint
case covers 2/8/120-member completed series, portrait/square/landscape covers,
1/1.5/2/3x DPI, day/night, and separation from read-total, `+N` and the title.
Existing custom-image, cover-aspect, binding and navigation cases remain on.

Complete sequential Lua/LuaJIT runs pass 610/611 root cases in 51 files,
395 Bookshelf suites, all 13 SimpleUI files and 91 Python checks. All 43
translation catalogues, 317 module paths and 850 LuaJIT syntax files pass.
Existing SQLite/native-font/external-artwork/absent-Bookends skips are unchanged.
Nine additional fixture-only probes execute the actual MAL 1.5.2 cached
provider methods from local revision `f6b4dff6`, on both runtimes, without
plugin initialization or network. They cover custom Manga roots, Android
aliases, explicit links, normalized series names, missing/zero scores and
personal-score isolation. No external plugin source was changed.
Logs and clean-package audits: `test-results/series-rating-20261018/`.

Device checks still required: compare the same linked series' folder badge
and physical box (`star + score`); test long and fully read series, first/custom
covers, Paperback/Kanzenban, day/night and smaller/larger cover and badge sizes.
Confirm no label collision, unchanged tap/hold, and refresh/unlink after repaint.
No Bigme/device acceptance or public release is implied by headless checks.

2026-10-18 Kanzenban replacement (unpublished follow-up to alpha.44): the 20
binding cases cover Swedish/English menus, read-only legacy Tankobon-to-Paperback
resolution, scoped choices, warm plan invalidation, 12% growth with unchanged
page-derived widths, and actual planner/painter box bounds. Exercise portrait,
square and landscape cover aspects, 1/1.5/2/3x DPI, 50/100/150% cover sizes,
2/6/12/120-member boxes, partial interiors, shadows, count/overflow separation,
colour/night rendering and unchanged source metadata. Existing navigation,
opening, completed-series and first-cover fallback cases remain enabled.
Logs and the shape-only comparison live in `test-results/kanzenban-20261018/`;
the comparison uses placeholder covers and approximate fonts, not device pixels.

Complete sequential Lua/LuaJIT runs pass 596/597 root cases in 50 files,
395 Bookshelf suites, all 13 SimpleUI files and 91 Python checks. All 43
translation catalogues, 317 module paths and 848 LuaJIT syntax files pass.
Existing SQLite/native-font/external-artwork/absent-Bookends skips are unchanged;
no new failure allowance. Clean-commit package and held-artwork/stable-asset
audits are recorded in the same evidence directory, not as a public release.

Device checks still required: compare Paperback and Kanzenban on the same
Manga series, including small/large covers and tall covers at the height cap.
Verify chip defaults, series overrides, opened/pinned series and restart.
An old Tankobon choice must show Pocket/Paperback without selecting Kanzenban.
Check row clearances, colour/night mode, opening, and complete/partial boxes;
read totals and navigation must still include all volumes. No public release
or physical Bigme test is implied by these headless checks.

2026-10-17 alpha.44 publication preparation: explicitly requested after
partial-fill implementation `e1ce48bb`. Re-run complete sequential Lua/LuaJIT
gates and translations on the versioned tree, then seal a clean-commit package.
Audit runtime/outgoing history for held artwork and compare stable bootstrap,
upstream pins and assets with public alpha.43. Exercise the published alpha.43
installer's upgrade/rollback and corrupt-download rejection; verify both CI
jobs, downloaded draft hashes and anonymous public discovery/download/install.
Evidence belongs in `test-results/alpha44-20261017/`. This step changes only
VERSION and release documentation. The partial-fill device checks below remain
open; this is a prerelease. Binding-label smoke checks confirm sv/sv_SE use
Swedish and en/en_US/de/fr/unset use the English fallback.

2026-10-17 partial box fill (unpublished follow-up to alpha.43): thirteen new
geometry/cache cases cover host-only hooks, consistent widths across series
lengths and title-fit widths, whole-prefix packing, eight-member work bound,
page-count provenance/fallback, invalid counts, status independence,
DPI/row/shelf thickness, too-narrow boxes and low empty-space shadows.
Two additional real-painter cases cover all three bindings, colour/night
interior shades, untouched air above the gap, and separate `+N` / read-total
labels. Existing aspect, hydration, completion, opening and navigation cases
remain enabled. Logs and shape-only preview live in
`test-results/series-box-fill-20261017/`; the preview uses placeholder covers
and approximate fonts, not device rendering.

Complete sequential Lua/LuaJIT runs pass 590/591 root cases in 50 files,
395 Bookshelf suites (zero failures, two existing SQLite skips), all 13
SimpleUI files and 91 Python checks (four existing source-artwork skips).
All 43 translation catalogues, 317 module paths and 848 LuaJIT syntax files
pass. Existing native-font/absent Bookends-checkout skips remain unchanged.
Clean-commit package validation and an inventory/hash comparison with public
alpha.43 are recorded separately in the same evidence directory. This is an
unpublished preview, not replacement alpha.43 release assets.

Device checks still required: compare two short and long Manga series with
similarly sized volumes; verify the short box has a contiguous empty right
interior and matching shadows. Check known thicker/thinner volumes, unknown
page counts, small/large cover sizes, all binding overrides and night mode.
Confirm `+N` means undrawn volumes while read/total and opening still include
all members, including after marking the final volume finished and restarting.

2026-10-17 alpha.43 publication preparation: explicitly requested after
`b3849c5d` and `5104eff4`. Re-run complete sequential Lua/LuaJIT gates and
translations on the versioned tree, then seal a clean-commit package. Verify
runtime and outgoing history exclude the held artwork, the public alpha.42
installer upgrades/rolls back and rejects corrupt downloads, both CI jobs,
downloaded draft hashes and anonymous live discovery/download/installation.
Evidence belongs in `test-results/alpha43-20261017/`. Only VERSION and release
documentation change in this step; upstream pins, bootstrap/API and artwork
stay unchanged. The device checks below remain open; this is a prerelease.

The versioned tree passes both complete suites sequentially: 575 Lua / 576
LuaJIT root cases in 49 files, 395 Bookshelf suites, all 13 SimpleUI files and
91 Python checks. All 43 translations, 317 module paths and 847 syntax files
pass. Existing SQLite/native-font/external-artwork/Bookends-checkout skips are
unchanged. Final package, public-byte and OTA evidence is retained separately
in the release evidence directory, not claimed as physical-device acceptance.

2026-10-17 larger slipcase art and scoped bindings (unpublished): focused tests
cover independent native/child/profile shelf choices, series precedence and
reset, reload, invalid settings, pinned/drilled light-member fallbacks, live
menu saves, real plan-cache refresh, real spine/top-block drawing at multiple
DPI and in night mode, contrasting Latin/Japanese jacket text, bitmap cache
keys, and propagation into real box member slots. A loader test verifies that
ornament and binding adapters both run. Aspect tests compare the old/new art
area for small/large series and portrait/square/landscape images; count and name
remain outside the image. Existing completion, hydration and picker cases stay.
Logs and generated shape-only preview: `test-results/book-bindings-20261017/`.

Device checks still required: long-press Fiction and Manga chips > Book binding;
change each independently. Override one box, open it, switch shelves and
restart; choose Follow shelf and confirm inheritance returns. Check thin
pocket boards and the light manga jacket in colour and night mode, opening
animation, and 2/8/120-volume boxes at small/large cover sizes. Confirm covers
are larger without stretching, read totals remain legible after completion,
and ornaments, taps, paging and series order are unchanged. The generated
preview exercises shape paint calls, not real cover art, fonts or Bigme output.
Complete sequential Lua/LuaJIT runs pass 575/576 root cases in 49 files,
395 Bookshelf suites (zero failures, two existing SQLite skips), all 13 SimpleUI
files and 91 Python checks (four existing source-artwork skips). All 43
translation catalogues, 317 module paths and 847 LuaJIT syntax files pass.
Existing native-font/absent Bookends-checkout skips are unchanged; no new
failure allowance. Clean-commit package validation is recorded separately in
the same evidence directory's `package.log`.

2026-10-17 alpha.42 device-report follow-up (not yet published): the series-box
test now executes SpineWidget's real init/cover-selection gate with light
members. It reproduces the placeholder regression before the fix and covers
embedded, external and absent covers, fallback resizing, and borrowed-buffer
exclusion without mutating group members. Seven image-picker cases cover
missing/deleted image-library paths, bounded path fallback, image filtering,
500 folders without descendant-count/metadata queries, all three apply
callbacks, and isolation from SimpleUI's virtual series grouping.
The new picker keeps native PathChooser navigation/confirmation but uses
filename sorting and plain entries rather than book metadata and folder counts.
Device validation is still required: open/cancel/select a series image in the
large Manga library, then verify automatic first-book covers after paging and
restart. No device log was provided; these tests do not establish that the
observed forced-exit hang was caused solely by the removed synchronous work.
Full sequential Lua/LuaJIT runs pass 561/562 root cases in 48 files,
395 Bookshelf suites (zero failures, two existing SQLite skips), all 13
SimpleUI test files, and 91 Python checks (four existing external-image skips).
All 43 translation catalogues, 317 module paths and 845 LuaJIT syntax files
pass; existing native-font and absent Bookends-checkout skips are unchanged.
An additional smoke test loads KOReader's actual FileChooser/PathChooser code
against a simulated 500-folder directory: the original picker scans 501
directories and queries book metadata; the corrected picker scans one and
does no book-metadata work. Native long-press confirmation and close pass.

2026-10-17 alpha.42 publication preparation: explicitly requested after the
reviewed Bookshelf 5.5.2 / SimpleUI merge. Re-run full sequential Lua/LuaJIT
gates and translations on the versioned tree, then seal a clean-commit package.
Verify outgoing history and runtime exclude the held artwork, both CI jobs,
the published alpha.41 installer's upgrade/rollback and corrupt-download
rejection, downloaded draft hashes and anonymous live discovery/download.
No additional runtime, upstream, bootstrap/API or artwork changes are included.
Physical-device gaps and rollback caveats remain; this is a prerelease.

2026-10-17 reviewed Bookshelf 5.5.2 / SimpleUI `7eb80f9e` merge: nine new
integration cases cover surface defaults, copy-only legacy migrations,
quick-settings opacity, UTF-8 metadata bounds, main-menu ownership and deferred
Home/custom-screen restoration versus Library/Manga navigation. Three added
box cases cover custom-art aspect, stale tags, lookup/probe/decode failure
fallback, retry and scaled-buffer cleanup. The full box file now has 26 cases.
Native SimpleUI fixtures supply `util.trim` for the new shared text helper;
no tests or failure allowances are removed. Clean adaptation `157ecc21` passes
complete sequential Lua / LuaJIT gates: 553 / 554 OrbitUI cases in 47 files,
395 Bookshelf suites (zero failures, two existing SQLite skips), all 13 SimpleUI
files and 91 Python checks (four existing source-image skips). Existing native
font skips and absent Bookends parity checkout remain. All seven slow suites,
43 translation catalogues, 316 module paths and 843 LuaJIT syntax checks pass.
Sealed clean-commit packaging verifies all 1728 manifest files / 1781 entries,
every size/hash, exact pins/ancestry, unchanged bootstrap/API and held-artwork
exclusion. Package hash and details are in the matching MERGE_LOG.md entry.

Device checks still required: custom portrait/landscape series images and
missing-image fallback at cover-size extremes; last-volume completion/reversal;
Random Book's default preview versus direct opening with path-based profiles;
old wallpaper/navbar/quick-setting appearance before/after migration; live dock
margin changes in Home/Library/Manga; main menu over Home, temporary plugin
fullscreen return, and navigation away before a scheduled restore. Check colour
and night mode. The software overlay fallback primarily targets devices without
the C blitter; host tests do not establish Bigme rendering or performance.
This merge is local, unpublished and leaves VERSION at alpha.41.

2026-10-17 alpha.41 publication preparation, explicitly requested after the
aspect-preserving slipcase refinement. Complete sequential Lua / LuaJIT runs
on the versioned tree pass 541 / 542 OrbitUI cases across 46 files, 394 Bookshelf
suites (zero failures, two existing SQLite suite skips), all 13 SimpleUI files
and 91 Python checks (four existing external artwork-source skips). Existing
native-font skips and absent adjacent Bookends parity checkout remain. All seven
slow suites run; all 43 translation catalogues, 315 module paths and 840 LuaJIT
syntax checks pass. Clean-commit packaging is the next gate.
Validate the published alpha.40 installer's upgrade/rollback and corrupt-download
recovery, outgoing Git/runtime artwork exclusion, both CI jobs, downloaded draft
hashes and anonymous live discovery/download before completing publication.
No new skip/failure allowance, upstream import, stable-bootstrap/API or artwork
change. Existing physical-device gaps and rollback caveats remain; the request
authorizes a prerelease, not a claim of Bigme visual acceptance.

2026-10-17 aspect-preserving slipcase follow-up: eight added host cases cover
the opt-in boundary, 70%-to-native-max width range, full-image proportions and
centered fitting across portrait/square/landscape art, small and large series,
count/name placement, invalid aspect fallback, large read totals at small
sizes, high-DPI tile-border removal and scratch cleanup/retry. Existing box
completion/reversal, day/night drawing and scoped navigation cases still run.
The focused host file passes 23 cases in Lua and LuaJIT; the standalone native
box suite retains its original defaults. Complete sequential Lua / LuaJIT runs
pass 541 / 542 OrbitUI cases across 46 files, 394 Bookshelf suites (zero failures,
two existing SQLite skips), all 13 SimpleUI files and 91 Python checks (four
existing external artwork-source audit skips). Existing native-font skips and
absent adjacent Bookends parity checkout remain. All seven slow suites run;
all 43 translation catalogues, 315 module paths and 840 LuaJIT syntax checks
pass. No new skip or failure allowance. Clean candidate `d1b1f74f` passes sealed
ZIP validation (1726 manifest files / 1779 entries), every inventory size/hash,
unchanged bootstrap/API and upstream pins, and exclusion of the held bitmap
and old core renderer. This is an unpublished development change, not
replacement alpha.40 release bytes; package details are in `MERGE_LOG.md`.
Physical Bigme rendering is not established by these bounded-surface tests.

2026-10-16 alpha.40 publication preparation, explicitly requested after the
upstream slipcase trial: both full suites rerun sequentially on the versioned
tree and pass 533 / 534 OrbitUI cases in Lua / LuaJIT across 46 files,
394 Bookshelf suites (zero failures, two existing SQLite suite skips), all 13
SimpleUI files and 91 Python checks (four existing external artwork-source
skips). Existing native-font skips and absent adjacent Bookends parity checkout
remain. All 43 translation catalogues, 315 module paths and 840 LuaJIT syntax
checks pass. No new skip or failure allowance; all seven slow suites run.

Gate publication on sealed clean-commit packaging, the actual published
alpha.39 installer's upgrade/rollback and corrupt-download
checks, both CI jobs, downloaded draft-asset hashes and anonymous live discovery
and download. Audit outgoing Git objects and runtime bytes for the held Mann
bitmap. No additional upstream import, bootstrap/API or artwork change is
included. The trial and broader physical checklists below remain outstanding;
this is a prerelease, not a claim of Bigme acceptance or improved performance.

2026-10-16 upstream slipcase trial, explicitly requested after the 5.5 merge:
old design and all 30 associated host tests retained on local branch
`design/orbitui-series-boxes` at `1ae66bd0`. Main uses the native renderer with
15 replacement integration tests; the decrease in host cases is deliberate,
not a new skip or relaxed failure allowance. Component source remains unchanged.

Complete sequential Lua / LuaJIT runs pass 533 / 534 OrbitUI cases across
46 files, 394 Bookshelf suites (zero failures, two existing SQLite suite skips),
all 13 SimpleUI files and 91 Python checks (four existing artwork-source audit
skips). Existing native-font case skips and absent Bookends parity checkout
remain. All 43 catalogues, 315 module paths and 840 LuaJIT syntax checks pass.
Clean candidate `2368cd46` passes sealed ZIP checks (1725 manifest files / 1778
entries), plus every file size/hash and absence of the old core box modules
and held artwork. Details are in `MERGE_LOG.md`; alpha.39 is not republished.

Physical trial checklist: two-volume/large-series slipcases, read-total after
marking/reverting the final volume, restart inside an old scoped series,
letter/page/back navigation, cover-size extremes, colour/night rendering and
ornament/plank/dock clearance. The new count and exposed member-spine marks
replace the old separate badge and whole-box completion mark/fade on purpose.
Ordinary books still face out. No device acceptance or speedup is claimed.
Keep install/settings backups and the broader upstream device checks below.

2026-10-16 reviewed Bookshelf 5.5 merge (local, unpublished; VERSION stays
alpha.39): complete sequential Lua / LuaJIT gates pass 548 / 549 OrbitUI cases
across 46 files, 394 Bookshelf suites (zero failures, two existing SQLite suite
skips), all 13 SimpleUI files and 91 Python checks (four existing artwork-source
audit skips). Native-font case skips and absent adjacent Bookends parity
checkout remain. All 43 catalogues, 315 module paths and 842 LuaJIT syntax
checks pass. The runner enables all seven slow filesystem/theme suites; no new
skip or failure allowance is introduced.

Bookshelf is pinned to `048ab4ba` (v5.5.0 plus README follow-up); SimpleUI stays
at `36e7430f`. Native PR #508 is now merged upstream, but OrbitUI retains its
own series-box renderer, badges, completion/fade and settings without a second
native preparation pass. Clean candidate `d65badec` passes sealed ZIP validation
(1727 manifest files / 1780 entries), including every file hash, upstream pins,
bootstrap/API and held-bitmap exclusion. Package hash and recovery details are
in `MERGE_LOG.md`. This development ZIP must not replace public alpha.39.

Physical Bigme checks remain: explicit author-photo lookup/bulk Stop and both
image-library roots; page/percentage badges in colour/night mode; OPDS redirect
access; scan cancellation/quarantine; nested-chip refresh, captions, dock and
existing series-box completion/ornaments. Author photos are separate from bust
ornaments. No device acceptance or measured speedup is claimed. Preserve the
earlier SimpleUI device checklist below and installation/settings backups.

Earlier 2026-10-16 reviewed SimpleUI merge (local, unpublished; VERSION stays
alpha.39): complete sequential Lua / LuaJIT runs pass 546 / 547 OrbitUI cases
across 46 files, 385 Bookshelf suites (zero failures, two existing SQLite suite
skips), all 13 SimpleUI files and 91 Python checks (four existing artwork-source
skips). Two native-font case skips and the absent adjacent Bookends parity
checkout remain. All 43 catalogues, 306 module paths and 824 Lua syntax checks
pass; no new skip/failure allowance. The 12 new cases cover central hook
ownership, LRU/reset/scratch-buffer failure recovery, source filtering/ranking,
tab selection/empty states/stable height and preserved default/order settings.

SimpleUI is pinned to `36e7430f`; Bookshelf is unchanged at `aeada050`. Both
tracked branches have zero missing commits at the 19:22 UTC collection.
PR #508 remains deferred. Clean-candidate package details are in `MERGE_LOG.md`.
Candidate `0066a6c4` passes sealed ZIP validation (1718 manifest files / 1771
archive entries), including every file hash and held-bitmap exclusion.
Existing physical shelves, series boxes, artwork, bootstrap/API and adapters
are unchanged. Tabbed Grid and Reader Book quick settings are opt-in.

Device checks still required: Tabbed Grid with book/group/empty sources and
paging in Home/Bento/custom screens; hidden Recent and BookOrbit sources;
Reader Book panel, dragging sliders and reading statistics; colour/night-mode
text, custom icons and patch enable/disable; repeated reader returns and
Home/Library/Manga navigation. No Bigme acceptance or speedup is claimed.
Keep installation/settings backups; old ordering keys remain readable for
rollback, but new grouped-order/module edits are not mirrored to old code.
No publication or replacement of the public alpha.39 archive is authorized.

2026-10-14 alpha.39 release preparation: both full suites rerun sequentially
after the version/documentation change and pass 534 / 535 OrbitUI cases in
Lua / LuaJIT across 45 files, 385 Bookshelf suites (zero failures, two existing
SQLite skips), all 13 SimpleUI files and 91 Python checks (four existing
external-artwork source skips). Native-font skips and absent adjacent Bookends
parity checkout remain. All 43 catalogues, 289 module paths and 806 Lua syntax
checks pass. No new skip or failure allowance. The extra LuaJIT case verifies
guarded writes to real 8/24/32-bit framebuffers.

Release gates use sealed clean-commit packaging, both CI matrix jobs, the actual
published alpha.38 installer for native upgrade/rollback and corrupt-download
rejection, downloaded draft-asset hashes, and anonymous live discovery/download
after publication. Bundled artwork and bootstrap/API 1 remain unchanged; the
held Mann bitmap is excluded from outgoing history and the runtime archive.
Physical Bigme checks and rollback caveats below still apply. This explicit
publication request does not claim new device acceptance or a measured speedup.

2026-10-14 reviewed upstream merge (local, unpublished; VERSION remains
alpha.38): complete sequential Lua / LuaJIT runs pass 534 / 535 OrbitUI cases
across 45 files, 385 Bookshelf suites (zero failures, two existing SQLite suite
skips), all 13 SimpleUI files and 91 Python checks (four existing external-artwork
source skips). Two native-font case skips and absent adjacent Bookends parity
checkout remain. All 43 translation catalogues, 289 module paths and 806 Lua
syntax checks pass. No new failure/skip allowance. `test_upstream_20261014`
adds migration/ledger rollback, transient failure retries, wrapper ownership,
format-index isolation and perspective-geometry cases; LuaJIT additionally
checks real guarded 8/24/32-bit framebuffer writes. Existing native tests use
the new renderer/planner modules without removing behavioral assertions.

Targets are Bookshelf `aeada050` and SimpleUI `84a9c0e9`, with no missing
tracked-branch commits at 19:02 UTC. PR #508 remains excluded; OrbitUI's
series-box, completion, ornament and profile tests remain green. The new Flow
carousel is opt-in. Legacy settings survive copy-only migrations, but new ledger
edits are not backported to old code during rollback. Clean-candidate packaging
is recorded in `MERGE_LOG.md`; this is not a new alpha.38 release artifact.

Physical Bigme verification remains: Home statistics/manual entries and
BookOrbit completion through restart; finished visibility and patch filters;
per-view series grouping; optional Flow swipes/zoom/close in colour/night mode;
custom icons, Bento gaps, labels and dock reflow; Favourite first sorting;
plugin-format discovery and OPDS-PSE resume with those plugins installed.
Keep the prior installation/settings backup. No measured speedup or new device
acceptance is claimed, and no public release is authorized by this merge.

2026-10-12 alpha.38 release preparation: both full suites rerun sequentially
after the version/documentation change and pass with 522 OrbitUI cases across
44 files, 382 Bookshelf suites (zero failures, two existing native SQLite
skips), all 13 SimpleUI files and 91 Python checks (four existing artwork-source
audit skips). Native-font skips and the absent adjacent Bookends checkout
remain. All 42 catalogues, 278 module paths and 791 Lua syntax checks pass.
Sealed clean-commit packaging and upgrade/rollback gates use the actual public
alpha.37 installer, followed by anonymous live discovery/download after
publication. Preserve the physical Bigme checks below; no new device
acceptance is claimed. Artwork and the stable bootstrap remain unchanged.

2026-10-12 Bookshelf 5.4.4 follow-up (local, unpublished; VERSION stays
alpha.37): complete sequential Lua/LuaJIT runs pass 522 OrbitUI cases across
44 files, 382 Bookshelf suites (zero failures, two existing native SQLite
skips), all 13 SimpleUI files and 91 Python checks (four existing external
artwork-source audit skips). Two native-font case skips and absent adjacent
Bookends parity checkout remain. All 42 catalogues, 278 module-map entries
and 791 Lua syntax checks pass, with no new skip or known-failure allowance.

Seven new cases cover per-level list density in both profiles, reloads,
pinch writes/clears, inherited rows versus independent expanded zoom, native
namesake isolation, legacy/search/non-list behavior and favourite-glyph corner
geometry. The new native density and finished/favourite tests run too. Existing
all-face-out, labels, series-box completion, ornaments and dock tests stay green.
SimpleUI changes only its Czech and Chinese catalogues; retain the corrected
single Chinese plural form. Both tracked branches are caught up at 08:43 UTC.
Clean-commit candidate `67436938` passes sealed ZIP validation: 1687 manifest
files and 1740 archive entries, including modules, assets, licenses and recovery
docs. This is a local development package, not a public update.

Physical Bigme checks remain: Auto/List at both levels with different rows and
columns, Library/Manga independence after pinch/back/restart, and favourite
heart/star alongside finished marks and above/below labels in day/night mode.
No device acceptance or performance gain is claimed. Keep the existing install
and settings backup. This merge does not publish or replace alpha.37 assets.

2026-10-12 alpha.37 release preparation: both full suites rerun sequentially
after the version/documentation change and pass with the same counts and
existing skips documented below. All 42 translation catalogs pass. Release
packaging and upgrade/rollback gates use the actual public alpha.36 installer;
the prerelease notes retain the physical-reader acceptance gaps. Artwork and
the stable bootstrap files are unchanged from alpha.36.

2026-10-12 Bookshelf 5.4.3 / SimpleUI October 12 upstream merge (local,
unpublished; VERSION stays alpha.36): full Lua/LuaJIT runs pass 515 OrbitUI
cases across 43 files, 380 Bookshelf suites (zero failures, two existing native
SQLite skips), all 13 SimpleUI files and 91 Python tests (four existing external
artwork source-audit skips). Existing native-font skips remain. Final profile
OPDS isolation is also covered by rerunning all integration tests and native
view/row-budget suites on both interpreters. All 42 catalogs, 278 module paths
and 788 Lua syntax checks pass; no additional skip allowance.

New cases exercise profile-specific Auto level persistence, the legacy unset
policy, scoped caption hero reserves, byte/count-bounded raster reuse and freeing,
same-size clock updates, isolated topbar rebuilds, clock backgrounds and live
metadata/status invalidation. Existing boxes, ornaments, dock, Bento, custom
icons, hidden Recent books and synchronization tests still pass.

Bigme checks remain: Auto Level 1/2 on Library, Manga and native/nested chips;
switch between labels above/below/none without a jumping hero or dock overlap;
revisit author/folder ornaments and manually shuffle; open the selected cover
over wallpaper; change read status and return Home; clock ticks and suspend/
resume on Home/custom screens; colour/night rasters; native metadata browsing
with Show Uncategorized Items off/on. No measured speedup or reader acceptance
is claimed. Keep the previous installation/settings backup. No publication or
replacement of published alpha.36 bytes is part of this merge.

The clean-commit package at `1e280cda` verifies 1686 manifest files and 1739
archive entries, including the new raster-cache module and all asset/license/
recovery entries. It is a development build, not a public OTA update.

2026-10-11 Bookshelf 5.4.1 upstream merge (local, unpublished, VERSION still
alpha.35): both full Lua and LuaJIT runs pass 508 OrbitUI cases across 42 files,
380 Bookshelf suites (zero failures, two existing native SQLite suite skips),
all 13 SimpleUI test files and 91 Python checks (four existing external artwork
source-audit skips). Native-font skips remain. No skip/known-failure allowance
was added. All 42 catalogs, 277 module-map paths and 786 syntax checks pass.

Added regression coverage exercises the actual child-theme resolver/menu with
both profile namespaces, native versus OrbitUI caption-menu ownership and the
new grid-strip helper respecting scoped text/placement even when native caption
fields disagree. Existing above-cover geometry, preview/cancel, gestures,
bookcase, series-box and ornament suites remain green. Upstream's new native
per-shelf caption tests run as well; standalone behavior is not disabled.

Adaptation commit `c4552ed9` passes clean-commit sealed packaging: 1684 manifest
files and 1737 archive entries, including module/asset/license/recovery checks.
Do not replace published alpha.35 with this local development package. No
device rendering, public push, version bump, tag or OTA publication is claimed.
Check nested-theme selection and clearing, the series-author switch, and all
per-chip caption modes/placements in grid, full-screen and physical shelves
on the Bigme. Existing appearance and both profile settings must remain intact.

2026-10-10 per-shelf cover text (local, unpublished, VERSION still alpha.33):
complete Lua/LuaJIT regression runs pass, with final adapter-suite reruns passing
499 OrbitUI cases across 42 files on both interpreters. Fourteen new cases cover
native/nested/profile chip isolation, persistence without losing themes/layout,
custom token editing and delayed preview cancellation, label budget/cache keys,
light-metadata fallbacks, per-chip menus and bounded physical-card painting/freeing.
Bookshelf passes 379 suites with the same two native SQLite skips; all 13 SimpleUI
test files pass. Python passes 91 checks with the four existing external artwork
audit skips. Artwork is unchanged. All 42 translation catalogs pass, 277 module
paths verify, and 784 Lua files pass LuaJIT syntax checks. No new skip allowances.

Physical labels reuse the existing card and opening/status layers, without cover
decodes or additional shelf height. Device font metrics, colour/night appearance,
touch interaction and completed-cover/box rendering still need Bigme acceptance
(see SHARED_UI.md). No device result, version bump, public push or OTA change is
claimed. A local preview ZIP must not replace the published alpha.33 artifact.

2026-10-10 Bookshelf 5.4 upstream merge (local, unpublished, VERSION still
alpha.32): both complete Lua and LuaJIT runs pass 485 OrbitUI cases across
41 files, 379 Bookshelf suites (zero failures, two existing native SQLite suite
skips), and all 13 SimpleUI test files. Existing native-font skips remain.
Python runs 91 tests successfully with the same four external source-photo /
museum-cache audit skips; artwork is unchanged. All 42 translation catalogs
pass, 277 module-map paths verify and 781 Lua files pass LuaJIT syntax checks.
No new skip or known-failure allowance was added by the compatibility work.
Bookends parity helpers have no adjacent checkout and check no files/regions.

New regressions cover profile-qualified theme/deck isolation, legacy deck
migration, deferred persistence, same-chip cross-profile navigation, stable
session ornament choices, pagination/dock hit boundaries and clipped 3D pose
writes. Existing series-box completion, cover-size, dock and sync tests pass.
Adaptation commit `77a347c1` passes clean-commit sealed ZIP validation: 1678
manifest files and 1731 archive entries, including module/asset/license/recovery
checks. ZIP SHA-256:
`4b132c174575a0be0567f67e602eff7cecf8b71673c68f521edbad0f4c33f57b`.
This local development package must not replace the published alpha.32 asset.

Physical Bigme checks remain: first launch preserving the current appearance,
separate Library/Manga themes and return navigation, ornament placement and
revisits/shuffle, completed boxes, live shelf editor, blur in colour/night mode
and opening poses at screen edges. Keep the previous install and a settings
backup: native theme storage migration cannot be undone by code-only rollback.
No device test, measured speedup, public push or OTA publication is claimed.

2026-10-09 second upstream merge (local, unpublished, VERSION still alpha.31):
both complete Lua and LuaJIT runs pass 475 OrbitUI cases across 40 files, 351
Bookshelf suites (zero failures, two existing native SQLite suite skips), and
all 13 SimpleUI test files. Two existing font-dependent cases remain skipped.
Python runs 91 tests successfully with the same four external source-photo /
museum-cache audit skips; no artwork changes. All 42 translation catalogs pass,
265 module-map paths verify and 739 Lua files pass LuaJIT syntax validation.
No assertion, test suite or known-failure gate was removed to accept the merge.

The new follow-up suite exercises lazy radio/alignment menus, per-instance
settings, retained BookOrbit Want to Read and unsaved collection sources,
unchanged visual defaults, placeholder hook ownership across later third-party
patches, bounded shadow buffers with collision-free keys, and disposal of
off-screen placeholder sheets while cropped widgets own their slice buffers.
Existing series-box, completed-box, dock, Bento and ornament tests still pass.
Adaptation commit `67f00890` passes clean-commit sealed ZIP validation: 1663
manifest files and 1716 archive entries, including module/asset/license/recovery
checks. The local development ZIP does not replace the published alpha.31 asset.
Physical Bigme checks still required: no-cover book rendering/cropping in native
grids and Cover Deck, default/classic folder stacks, repeated native menus,
day/night shadows/backdrops and coexistence with external placeholder patches.
No device test, speedup, public push or OTA publication is claimed.

2026-10-09 upstream merge (local, unpublished, VERSION still alpha.30): both
complete Lua and LuaJIT runs pass 468 OrbitUI cases across 39 files, 351
Bookshelf suites (zero failures, two native SQLite suite skips) and all 13
SimpleUI test files. The existing font-dependent cases remain skipped. Python
runs 91 tests successfully with four original-photo/museum pixel audits skipped
because their external source caches are unavailable; artwork is unchanged.
All 42 translation checks pass with no baseline exceptions or new failures.
The generated module map verifies 264 paths and syntax checks cover 737 runtime
Lua files. No skip or known-failure allowance was added for this merge.

The new October 9 suite exercises legacy/new page state, non-destructive close
target migration, legacy badge scales, classic versus opt-in tab icons, shared
hook lifetime and exception-safe margins, retryable SQL/cover failures, DB/WAL
cache invalidation, native reader close targets and day/night wallpaper erasers.
Additional regressions cover direct layout saves and transient decoded-cover
failures without losing warm-cache reuse. Existing icon, navbar, Bento, reading
sync, statistics, series-box and ornament tests remain green. Read-only upstream
collection at 05:11 UTC reports zero missing commits for both components.

Still needs physical Bigme verification: closing books to each configured
destination, repeated menu/reader opens without shrinking margins, Bento and
custom-screen spacing, live bottom-margin changes on Home and Bookshelf, optional
titlebar tabs with custom icons, paginated backdrop opacity and night mode.
No device test or measured speedup is claimed. Adaptation commit `bf5ea7b2`
passes clean-commit sealed ZIP validation: 1661 runtime files, 1714 archive
entries, all module/asset/license/recovery checks. This is a local development
package, not replacement bytes for the published alpha.30 release. This task
does not publish, tag, change OTA or modularize the UI. The older checkpoints
below describe their own historical candidates.

Frontal Ahrens/Mann replacement (local, unpublished): eight Python asset checks
cover exact source-photo/mask reproduction, hashes and licenses, unchanged
author biography and other ornament PNGs, frozen published baselines, and
recognition of the real alpha.23 metadata/notices. The shared artwork updater's
32 Lua cases include completed alpha.23 markers, custom/deleted/linked artwork,
native placements, interrupted writes and retry. The full source-audited Python
suite passes 88 checks; full Lua and LuaJIT runs pass 389 OrbitUI cases, 351 Bookshelf
suites (two SQLite suite skips; existing native-font cases also skipped), all
13 SimpleUI files, and all 41 translation checks. The light/dark shelf comparison
was visually reviewed; it is not a screenshot from a reader. An isolated-index
runtime ZIP passes inventory and archive integrity checks (1320 manifest files,
1371 entries); its embedded Mann PNG matches the reviewed SHA-256. This is an
unpublished working-tree package, not a replacement alpha.23 release or a
clean-commit release build. Physical-device appearance and migration remain
untested. No publication requested.

Mann/Molgreen replacement (local, unreleased): fifteen targeted Lua cases
cover both old image hashes, a completed v1 marker, current-image retries,
old versus custom notices, default placement triples, custom/deleted/linked
artwork and byte-limited captions. Seven Python cases include source/mask/PNG
provenance, exact reproduction from the original photo, repeatable credit
generation, native zoom/colour/base alignment and unchanged Joyce/Woolf/Kafka.
The clean contour was visually reviewed on light/dark backgrounds. Full Lua and
LuaJIT runs pass 372 OrbitUI cases, 82 Python checks (museum and sculpture source
audits included), 351 Bookshelf suites (two native SQLite suite skips) and all
13 SimpleUI test files. The existing font-dependent cases remain skipped.
All 41 translation checks pass. Clean-commit runtime packaging is the final
local gate; no version bump or public artifact replacement is authorized here.
Physical-device appearance and migration remain untested. No release or public
push is implied; the retired Mann bitmap remains held in unpublished history.

Earlier checkpoints (before the Molgreen replacement):

Authors II (local, unreleased): full Lua/LuaJIT runs pass 370 OrbitUI cases,
80 Python checks, 351 Bookshelf suites (two native SQLite suite skips), all
13 SimpleUI files and 41 translation checks. The two new author bindings are
included in name/alias, row-placement and 27 pagination configurations; two seed
regressions cover additive installation and retries without rewriting old packs.
Five asset checks cover photo/mask/PNG provenance, byte-for-byte reproduction,
colour/alpha, native base offsets, zoom/info, caption limits and reproducible
metadata generation. All original-photo audits ran with the external source
cache. Both cutouts were visually reviewed on light/dark backgrounds.
Existing Modernists/Authors images and frozen migration baselines are unchanged.
The clean-commit runtime ZIP is checked separately. Physical-device placement,
native zoom/info and colour display still need user testing; Hemingway's large
zoom is limited by source detail. Dazai is deferred, not bundled. No public
release or claim that Mann's existing rights hold has been resolved.

Six photographic author replacements (local, unreleased): full Lua and LuaJIT
runs pass 366 OrbitUI cases, 75 Python checks, 351 Bookshelf suites (two native
SQLite suite skips), and all 13 SimpleUI files. All 41 translation checks pass.
The Python run includes both the museum-original audit and the six source-photo
pixel audits. New tests cover resumable checksum-only upgrades, custom/removed/
linked artwork and captions, frozen old hashes, source/mask provenance, RGBA,
base alignment, biography limits and startup ordering. Light/dark cutouts were
visually reviewed; Joyce/Woolf/Kafka/Mann PNG hashes are unchanged.

Run the extra source audit with `SCULPTURE_SOURCE_CACHE=<downloaded-photo-dir>`.
Without the cache, that single audit is skipped, not silently claimed complete.
The installed-device upgrade, colour-screen appearance and native zoom/info
still need physical-device testing. Dostoevsky's enlarged image is source-detail
limited. No public release; Mann's separate sculpture-rights hold remains.

Mann replacement (local only): thirteen Lua/LuaJIT cases cover exact-checksum
replacement, custom/deleted artwork and metadata, linked paths, one-time cost,
corruption, byte-limited captions and interrupted writes/retries. Five Python
checks verify provenance, transparent colour output, native base alignment,
frozen old credits, release hold and unchanged other authors. Integration tests
cover migration ordering and the generic biography updater's Mann exclusion.
Physical-device appearance, touch/zoom/info and installed-default migration
remain manual checks. Public redistribution is on hold; see the Seitz notice.

Lispector retirement (unreleased): ten Lua/LuaJIT cases cover exact-checksum
deletion, custom replacements, absent images/packs/metadata, symlinks, hash/remove
failures, interrupted markers, intervening edits, one-time cost and retained
custom-image author binding. Biography tests cover the missing retired runtime
entry and startup ordering. Pack validation must reject a bundled Lispector PNG;
the old biography source and frozen historical baselines remain available.
No device test or OTA publication is implied by these headless checks.

The unreleased Kafka replacement adds ten Lua/LuaJIT migration cases and four
Python asset checks. Cover old/current image checksums, caption/notice migration,
custom and deleted files, custom positioning/enablement/native overrides,
interrupted atomic writes through marker completion, retry after intervening
edits, corrupt input and no hashing after completion. The biography suite also
checks that Kafka's credits are owned by the artwork-aware migration. Check
RGBA transparency, retained bronze colour/provenance, native base alignment and
the distinct photo/sculpture rights notice. Physical Bigme appearance, scale,
tap-to-zoom/info and migration from an actual alpha.20 install remain device checks.
Full Lua/LuaJIT verification passes 335 OrbitUI cases, 65 Python checks (museum
pixel audit included), 351 Bookshelf suites (two native SQLite skips), all 13
SimpleUI files and all 41 translation catalogs.

The unreleased author-info addition has 12 Lua/LuaJIT regressions for caption-only
updates, independent markers, startup ordering, custom/empty/deleted fields,
unchanged placement/enablement, reader overrides, deleted packs, bad JSON,
UTF-8 byte limits, atomic write/close/rename failures and partial-update retries.
Three Python checks cover all eleven sourced biographies, reproducible cards,
verbatim artwork credits, default README updates and unchanged metadata fields.
Existing PNG/provenance hash checks remain in force. The native zoom/info panel
is reused without changes. Physical Bigme scrolling, Swedish text and taps are
still device checks; automated tests do not render its native widgets.
Both full Lua/LuaJIT runs pass with 324 OrbitUI cases, 61 Python checks including
museum-source pixel auditing, 351 Bookshelf suites (two native SQLite skips)
and all 13 SimpleUI files. All 41 translation checks pass.

The unreleased gallery height follow-up extends the native placement regression
to 240 DPI/row-height/aspect/width combinations using the actual plank geometry.
It reproduces alpha.20's overlap and requires at least 5% of the stand height
as clear wall above the plank's back edge at the new 20% lift, without crossing
the upper row. Five additional Lua/LuaJIT cases cover v2-to-v3 migration,
zero-valued reader overrides, custom positions, deletions, no replay of v2,
atomic failures and interrupted notice/marker writes. A Python check locks the
compact alpha.20 baseline and all 27 new defaults. Physical Bigme spacing still
needs confirmation; the gallery preview is only an asset contact sheet.
Both full Lua/LuaJIT runs passed with 312 OrbitUI cases, 58 Python checks
(museum-source pixel audit included), 351 Bookshelf suites (two native SQLite
skips) and all 13 SimpleUI files. All 41 translation checks passed.

Alpha.20 packages the reviewed October 6 import and the gallery correction below.
Publication gates rerun the full Lua/LuaJIT suites, translations and clean-commit
sealed packaging, then exercise native OTA from the actual published alpha.19
installer. Downloaded draft assets, both CI jobs and anonymous public OTA must
pass before closing publication. These are headless checks, not Bigme acceptance.

The 2026-10-06 reviewed SimpleUI import adds 13 regressions covering isolated
layout drafts, repeated saves, module removal/re-addition, preserved clock
visibility, custom screens, legacy layout normalization, live start-view settings,
native radio callbacks, Unicode fallback, quote line-break rules and action-list
widths. These tests execute native functions with settings/widget stubs, not a
physical reader. Both full Lua/LuaJIT suites pass: 307 OrbitUI cases, 57 Python
checks with source-cache pixel auditing, 351 Bookshelf suites (two native SQLite
skips) and all 13 SimpleUI test files. All 41 translation catalogs pass.
See MERGE_LOG.md for the reviewed revisions and final packaging gate.

The alpha.20 gallery wall/info correction adds 10 Lua/LuaJIT cases for the
v1-to-v2 metadata migration and native placement calculations across 60
height/aspect/width combinations. Tests preserve reader/pack overrides, images,
theme files and deletions, and exercise corrupt JSON, failed writes/renames and
partial-upgrade retries. A Python regression locks unchanged PNG/theme bytes
against alpha.19 and checks that only lift/info defaults change. Info cards
remain below the native 4000-byte (not character) limit and label their sources.
Full Lua and LuaJIT runs passed: 294 OrbitUI cases, 57 Python checks (including
the museum-original pixel audit), 351 Bookshelf suites (two native SQLite skips)
and all 13 SimpleUI test files. Translation validation passed all 41 checks.
The full release gates remain required; none of these tests simulate Bigme UI.

Alpha.19's Ukiyo-e Gallery adds 8 installer/native-theme cases, one session
shuffle regression and 10 asset/build checks. The museum source-cache pixel
audit is enabled with `UKIYOE_SOURCE_CACHE=/tmp/orbitui-ukiyoe-sources` (Pillow
required). It checks actual source hashes and unchanged art pixels in all 27
frames. CI can run metadata/hash/format checks without Pillow or networking;
optional pixel audits clearly skip when their build-time inputs are absent.
Both complete Lua/LuaJIT suites pass with 284 OrbitUI cases, 56 Python checks
(including the source-cache pixel audit), 351 Bookshelf suites (two native
SQLite skips), and 13 SimpleUI test files. All 41 translation catalogs pass.
The release gates also cover a sealed archive, native OTA from the published
alpha.18 installer, draft-asset byte verification, both CI jobs and anonymous
public discovery/install/rollback. The stable bootstrap/API 1 and upstream pins
remain unchanged.
Visual proof sheets are not physical e-ink acceptance; see `ORNAMENTS.md`.

Alpha.18's Bento margin fix adds 12 OrbitUI cases executing the real page
builder over geometry-only widget stubs. It covers independent column/stack
margins, a warm layout cache, legacy module order, full-width/three-column rows,
topbar-off padding, narrow-row horizontal centring, landscape, custom screens,
labels/backgrounds and clock/book slot ownership. These are layout calculations,
not native painting or Bigme touch verification.
Both full Lua/LuaJIT runs pass with 275 OrbitUI cases, 46 Python checks,
351 Bookshelf suites (two native SQLite skips) and 13 SimpleUI test files.
All 41 translation catalogs pass. The alpha.18 publication request adds the
release gates: rerun both suites/translations on the versioned tree, sealed ZIP
checks, native OTA from the published alpha.17 installer, draft-asset byte
verification, both CI jobs and anonymous public discovery/install/rollback.
The stable bootstrap/API 1 and the previously reviewed upstream pins remain
unchanged; new physical-device verification is still pending.

The ordinary-ornament row limit adds ten OrbitUI regressions and strengthens
the 27 author-placement pagination configurations. Tests cover bust priority,
multiple author busts sharing a row, book/bust carry-over, group/end slot
competition, optional native defaults,
empty/oversized pieces, balanced row constraints, saved page-start deck state
and the real planner's constraint wiring. Device checklist: `ORNAMENTS.md`.

The 2026-10-04 upstream merge adds 13 focused OrbitUI cases for SimpleUI's
Android zlib fallback, fresh header/callback ownership, streak mutators and
live-stat refresh routing. Four more component cache tests cover streak-only
invalidation of partial, valid, fully invalidated and previous-day book counts.
Bookshelf's optimized exhaustive row-budget suite now runs by default.

Alpha.17 extends coverage to 240 OrbitUI cases and 46 Python checks. New cases
cover eleven authors, independent/additive pack installation, native alphabetical
series-block sorting, five colour Japan ornaments and a session-stable startup
shuffle. The release OTA smoke test uses the actual published alpha.16 installer.
The complete component suites and translation checks remain required. Physical
Bigme rendering, touch, series navigation and sleep/restart behavior still need
the checklists in `ORNAMENTS.md` and `SHARED_UI.md`.

Alpha.14 adds 23 Lua tests for author-bound busts, native fill/balancing and safe
one-time asset installation, plus two Python checks for the reviewed PNG bytes,
alpha format, placement metadata, prompts and separate artwork notices.
Pagination/render parity is checked in 27 combinations of width, row count and
ornament frequency. The native OTA upgrade uses the published alpha.13 installer.
Physical e-ink appearance and native touch/zoom remain device checks.

- `sh scripts/test.sh`: LuaJIT syntax, integration tests, and original component suites.
- `LUA=luajit sh scripts/test.sh`: the same test bodies under KOReader's Lua dialect.
- `sh scripts/check-translations.sh`: validate catalogs with explicit baseline exceptions.
- `python3 -m unittest discover -s tests -p 'test_upstream_watch.py' -v`: monitor,
  error handling, real Git ancestry and idempotent reporting tests; no network.
- `sh scripts/package.sh`: clean-commit runtime ZIP, archive integrity and layout checks.
- `tests/test_shared_*.lua`: shared panel/controller ownership, native registered
  actions, Home pin persistence and isolation, live source resolution, scoped
  search, settings routing and native source fallback boundaries.
- `tests/test_face_out_shelves.lua`: all-cover shelf policy for existing Library
  and Manga settings, native shared render/pagination options, no recent-book
  scan, read-only native style row and untouched saved drafts. Standalone
  Bookshelf configuration and grid/list/Auto/OPDS behavior remain native.
  Physical rendering, page turns, rotation and tap targets still require the
  shelf check in `SHARED_UI.md`; these tests do not simulate native painting.
- `tests/test_icons.lua` exercises the actual icon pickers/render helpers and
  shared modal init/refresh with native widget stubs: Material SVG paths,
  unchanged Nerd rendering, image-only
  destinations, per-icon selection/cancellation, rejection of the legacy bulk
  preset, retained preferences and rebasing old OTA asset paths. The Font stub
  rejects Material font loads; both pickers exercise all 110 icons. Weight
  tests round-trip all 440 qualified choices through IDs, tokens and OTA paths,
  preview every weight, preserve search/category/page state, reopen saved
  weights and verify cancel/no-write behavior and independent icon settings.
  Material modal construction runs in English and Swedish, portrait/landscape,
  with and without directional keys. Tests cover category labels, rendered cell
  paths, search/filter refreshes, pagination and empty results. Native painting,
  text measurement and keyboard behavior are still not simulated.
  `tests/test_icon_recovery.lua` covers the real module resolver/store with
  fake persistence: delayed startup loading, no writes/deletes, unrelated reads,
  idempotence, an existing preload and restoration when the patch is removed.
  `tests/test_material_assets.py` verifies the pinned asset inventory, static
  TTF character coverage, self-contained SVGs and license notices. It verifies
  the four weight inventories, distinct outlines, the weight-300 static font
  and byte-identical legacy aliases. The build
  requires FontTools only when regenerating assets, not for tests or on-device.
  Solar/Tabler extend the same modal tests to all three sources, both languages,
  orientations and key modes. All 235 vector SVG identities round-trip through
  values, Bookshelf tokens and old OTA paths. Material weight changes leave
  these sources unchanged. Per-icon cancellation, image-only gating, native
  tab registration and alpha-renderer routing are covered without loading fonts.
  The additional Solar Database, Cloud Download, Download Minimalistic and
  Library icons have focused search/category and selection coverage in both styles.
  `tests/test_vector_assets.py` checks pinned sources, exact output checksums,
  local SVG geometry, styles and attribution. The optional CairoSVG/Pillow
  contact sheet is a desktop preview, not a KOReader/e-ink rendering test.
- OTA tests cover release channels, semantic versions, archive safety, TLS host
  checks, deferred activation, interrupted startup and rollback. `OTA.md` records
  the protocol and recovery limits. Package tests verify inventory and checksum bytes.
- The LuaJIT CI job tests the full packaged installer against pinned KOReader-base
  archive/SHA modules (`fe41d7698ad8a6a7caf794d9b601229009a34053`) and system
  libarchive. The smoke harness substitutes only the filesystem/network/JSON
  adapters, not archive extraction or hashing. It tests activation, restart,
  rollback, a missing runtime file and a truncated download in a temporary install.
  `scripts/smoke-ota.py ZIP REFERENCE_DIR --live` additionally tests anonymous
  release discovery and download with real LuaSocket/LuaSec and `lua-cjson`.
- CI validates both components' translation files and stores an experimental ZIP
artifact. It does not publish releases or modify upstream repositories.

`scripts/test.sh` includes the monitor tests. Python 3.9+ is a development/CI
dependency only; it is not installed or needed on KOReader. The monitor has a
separate workflow and cannot publish plugin packages. See `UPSTREAM.md`.

Run the two full suites sequentially on the same host. Some upstream tests
use hard-coded, second-resolution `/tmp` paths (for example the start-menu
module fixture), so separate `TMPDIR` values alone do not prevent collisions.

`tests/test_shelf_cover_labels.lua` also covers per-chip text placement, its
menu callbacks and persistence across profile reloads. It executes the native
grid-slot and physical face-out layout branches with widget doubles to verify
above-label ordering, fixed row budgets, selected-book lift and unchanged book
feet. The above-label helper is tested at multiple DPI/font scales, including
tiny rows, long labels, disposal, fading and forwarding tap/hold/double-tap to
the actual cover. These geometry checks are not a substitute for checking the
fonts, dark plates, night mode and opening animation on the reader.

Bookshelf's two native SQLite suites require KOReader's runtime and remain
explicit skips. Since the 2026-10-04 upstream merge, its exhaustive list geometry
sweep runs by default after upstream memoised the repeated source matching.
These headless checks must not be presented as device verification.

All 41 catalogs pass `msgfmt --check` after the 2026-10-03 merge. Upstream fixed
the Italian header; the integration removes identical extra plural forms in
five single-form languages and corrects the Lithuanian plural rule. No failure
exceptions remain in `tests/translation-baseline.txt`. Header-only warnings in
some catalogs remain upstream debt; passing syntax does not verify translation
quality or completeness.

## Before calling the alpha device-tested

- On Manga/Serier physical shelves, confirm the Oneshots box contains every
  local member (including nested title folders), preserves read/total counts,
  opens the real folder and offers the folder menu on hold. Check folder image
  overrides, restart/Back and added/deleted books, with no nested Oneshots box.
  Named one-volume series must box too, including in Library, and open to their
  individual volume. Confirm completion, cover proportions, bindings and
  pagination on the Bigme; no shared MAL score belongs on the Oneshots box.

- Enable **OrbitUI settings > Reading dashboard > Show dashboard as first Home
  page**. Confirm older Home pages still appear on swipe, retain their settings,
  and are unchanged after disabling the dashboard, including edits made while
  it was enabled. Repeat after restarting KOReader.
- On the dashboard check portrait/landscape, actual DPI/font choice, long titles,
  dark/light hero, night mode and large dock/pager margins. No card should paint
  under the pager/dock. Covers keep their proportions and colour.
- Rename cards via Reading dashboard > Headings from both settings entry points.
  For Beta 15 also test **Home (SimpleUI) > Reading dashboard > Card colours**
  (Hem (SimpleUI) > Läsöversikt > Kortfärger) and native module settings:
  Off/Accents/Tinted cards, before/after restart and independently on Custom
  Screens. Existing installs must remain Off. Check real coloured fills/borders
  and progress on Boox/Bigme, dark/light hero with colourful/grey/missing/custom
  covers, night-mode flips, colour rendering on/off and an actual monochrome
  reader. Cover arrival must only recolour its frame, not change text, row pages,
  sources or book actions. Check portrait/landscape, language/search, Back,
  reader return, sleep/resume and tinted-area ghosting without changing native
  refresh preferences. Schematic SVGs/contrast tests are not display acceptance.
  Check the keyboard, immediate redraw, long Swedish/CJK titles, persistence
  after restart and language changes, Cancel, blank input and Restore default.
  Other Home modules and Custom Screens must retain their own names; reset must
  restore the current-book status title and configured reading-goal title.
- Open and hold the hero, each ongoing book and both cover rows. Change progress
  and completion status, return from the reader, switch pages and sleep/resume;
  check updated counts/bars and no stale/freed covers. Page Want to Read and New
  Books independently with the larger arrows and left/right swipes anywhere
  within each card. Check the counters, first/last-page stops and empty or
  single-page lists never switching Home pages. Other cards should still allow
  Home-page swipes; edge gestures retain their configured actions. Check the
  larger targets never cover a book or the Home pager/dock. Verify BookOrbit auto-refresh
  opt-out, offline cached data, missing cover/goal states and Hardcover/local
  annual goal selection.

The user reported successful initial startup/navigation on the Bigme with
`0.1.0-alpha.2`, and a subjective impression of faster dock navigation. This is
not a timing measurement, full acceptance, or a device OTA/recovery test.
The upstream merge and renamed menus in `0.1.0-alpha.3` still need device testing.
The shared surfaces in `0.1.0-alpha.4` also await device acceptance.
Version `0.1.0-alpha.5` remains a preview: its Bookshelf 5.3.1 changes and
transparent folder-pagination fix have headless regression coverage, not a
completed physical-device check.
Version `0.1.0-alpha.6` added the optional Material icon pack. The user reports
that choosing its bulk preset causes repeated startup crashes on the Bigme.
There is no crash log yet; the user cannot reach the log-export menu. The exact
crash site is unconfirmed. The old tests accepted any Font path and missed the
native rendering risk: KOReader does not resolve bare relative custom-font paths
like absolute or `./` paths, and a missing face can fail inside TextWidget.
The user restored alpha.5 and reports that KOReader starts again. That confirms
recovery, not alpha.7 device acceptance. The alpha.7 correction removes Material
font rendering and bulk application, with 16 focused icon tests and 6 recovery
tests. The native OTA smoke harness also accepts the published alpha.5 archive
via `--base-zip` to test the old installer rather than only a simulated version
number. Those tests and the asset checks do not replace physical-device startup,
touch, layout and e-ink checks.

After alpha.7, the user reported a crash on opening Material from the individual
icon picker. This is reproduced in Lua and traced to the adapter's category loop:
its numeric `_` index shadowed the translation function, failing in real modal
initialization before any SVG was rendered. Renaming that index fixes this
specific crash without changing saved icons. The original tests replaced the
whole modal with a passive widget, so never called its category callback. They
now construct and refresh the real modal over native widget stubs, and the
regression fails against the old adapter. This correction is not yet a
physical-device verification or evidence for the earlier alpha.6 startup cause.

The alpha.9 per-icon weight control uses the same SVG rendering path, with
300 as the requested new default. Its 23 focused icon tests pass in Lua and
LuaJIT; the added popup, native preview appearance and touch interactions still
need device verification. Existing unweighted Material choices intentionally
become lighter, without changing their identity or rewriting settings.

The alpha.10 Solar/Tabler sources have 29 focused icon tests and 4 additional
asset tests, plus desktop rendering checks for all 227 packaged SVGs and both
custom source SVGs. Its real-modal tests still stub native widgets. Device
startup, touch selection, sizing, night mode and duotone contrast remain to be
verified. No existing icon choice or Material weight changes in this release.

Alpha.11 adds eight packaged SVGs (four icons in two Solar styles) and one
focused search/category/selection test, for 30 icon tests and 235 vector icons.
All eight additions were previewed at 144 and 40 pixels on desktop. The native
OTA smoke test uses the published alpha.10 installer; physical-device rendering
and selection still need verification. No renderer or bootstrap changes are made.

Alpha.12 makes all books cover-forward in the shelf/spines style. Five focused
tests exercise the integration policy and real native geometry/editor helpers;
the existing component suites retain planning and pagination coverage. Native
OTA checks use the published alpha.11 installer. Bigme shelf rendering, page
turns, rotation and tap/hold targets still need the checks in `SHARED_UI.md`.

The user confirms alpha.12's cover-facing appearance but reports its lower shelf
overlapping pagination and the dock. The alpha.13 height correction adds seven
tests to Bookshelf's `_test_tall_screen.lua`: the 1264 x 1680 case, live dock and
footer sizing, retained hero height, expanded viewport behavior and a 432-case
portrait/landscape, row-count, chip-visibility and footer-settings matrix.
Five of these tests fail against alpha.12, including a 160px dock overlap in the
two-row fixture; the corrected geometry passes. The tests load the real widget
over native stubs, not a painted KOReader screen. Device verification is pending.
Native OTA checks use the published alpha.12 installer, including activation,
restart, rollback and incomplete-package rejection.

Use the Bigme B7 Pro at its native 1264 x 1680 resolution. Retain a recovery path.

- For the 2026-10-06 import, hide the clock face but keep date/battery visible;
  save/reorder other modules repeatedly, then remove and re-add the clock on
  Home and a custom screen. Confirm the expected visibility and style resets.
- Switch the start view through both native and OrbitUI menus, restart, and
  check that the selected destination opens. Inspect quote, clock and action-list
  horizontal margins with/without module backgrounds in narrow Bento columns;
  check quote wrapping on the reader's native text engine.
Record KOReader version, installed patches and active plugins, plus crash.log.

- Verify original-plugin conflict detection before enabling the alpha normally.
- Confirm Home layout, dock, backgrounds, icons, custom screens, fonts and language.
- For the corrected Material picker, follow `ICONS.md`'s device checklist. Verify
  readable manga icons in the dock and shelf chips, correct resizing/dimming and
  native menu tabs, mixed old/new icons, restart and an OTA-slot change. Loading
  the new build alone must not change an existing icon identity. Unweighted
  Material choices now use 300, while explicit weights and other icon sources
  must remain unchanged. Check all four preview weights, reopen individual
  selections and cancel both the thickness popup and the main picker. Headless tests do
  not verify native SVG rendering, e-ink contrast or real touch/layout behavior.
- With transparent book titles/page indicator enabled, check the root shelf,
  a folder list, a nested folder and full-screen modules for a line-free pager.
  The hero/chip/list panels and dock separator must remain unchanged. Toggle
  the option off/on and check both orientations and custom pagination margins.
- For the Bookshelf 5.3.1 import, verify pagination focus/page-turn refreshes
  above the dock without flashing the hero or leaving an old focus ring. With
  directional keys, reach every spine book, switch detail tabs and cover buttons,
  navigate the shelf editor, and cancel shelf/top-panel resizing with Back.
- From a filtered shelf and Home/search book panels, open a series, author,
  genre and collection via their pills. Verify the whole group, return from a
  book and search the current group; keep the prose/manga scope and the original
  shelf filter. Ordinary shelf stacks and folder navigation retain that filter.
- Test new per-element fonts and module opacity alongside existing light
  backgrounds; verify section labels and live cover/stat updates after swipes.
- For Bento margins, put a 55% Want to Read carousel beside 45% Recent Books
  and 45% New Books stacked on the right. Change New Books' Top Margin through
  0%, 100% and 300% from both module settings entry points. Only that module
  should move within the row; its label must move with its covers. Check the
  first right-column module independently, change pages and return, restart,
  and repeat in landscape/a Custom Screen with labels/backgrounds toggled.
  Columns now start at the row's top rather than being vertically centred;
  retain saved settings and verify full-width spacing is unchanged.
- Check shelf themes, planks, ornaments and wallpaper picking at both orientations.
- For the Manga ornament pack, check Akira's motorcycle, Dungeon Meshi's mushroom
  and The Apothecary Diaries' mortar beside both series boxes and individual
  volumes. Browse forward/back, return from a book and restart: no miniature
  may migrate to an unrelated series or an empty shelf. Verify at most one per
  row, author-bust priority and several busts still sharing a row. Check the
  pack/individual off switches and None frequency, tap-to-zoom info, colour and
  monochrome, foot alignment, tight widths and custom size/height adjustments.
  Confirm an edited or deleted PNG stays edited/deleted after another startup.
- Confirm existing settings, Hardcover links and status-line preferences remain
  in their original files after startup, edits, restart and rollback.
- Open Fiction and Manga from the dock, and switch between them repeatedly.
- Open books from Home, Want to Read, Currently Reading, search and a folder.
- Verify the expected automatic reading profile for every opening path.
- Close using the custom gesture, native menu and end-of-book dialog; confirm the
  intended destination and no unintended reopening or duplicate menu layer.
- Verify rotations, overlays, menus, long-press actions and exit/restart.
- For the shared UI work in `0.1.0-alpha.4`, execute the focused device checklist in
  `SHARED_UI.md`. Headless widget stubs do not verify fonts, layout, touch hit
  regions or the complete real FileManager/ReaderUI transition.
- Suspend and resume on Home, in each library view and inside a book. Repeat
  several cycles, including an overnight resume.
- Confirm BookOrbit progression prompts actually move the reading position.
- Check Hardcover linking and one intended sync writer; confirm no duplicate reads.
- Check MAL folder actions, badges and a completed-volume update.
- Check manga header, volume suffix and bookmark ribbon/userpatch compatibility.
- Confirm component update actions cannot download or install standalone plugins.
- Install an OrbitUI preview through its common updater, cancel a download,
  restart into the staged version and test previous-version rollback. Confirm
  the public release is found without a GitHub token and its displayed version
  matches the active runtime. Check cancellation and restart dialogs on Android.
- Test rollback without resetting book progress, links or UI configuration.

Record cold-start, warm Home/library switch and book-close times against the
published predecessor versions with the same books and settings. Compare memory
after repeated open/close cycles. Do not claim a performance gain without these
measurements.

Device acceptance is outstanding until this checklist has been executed. A
single plugin package alone is not evidence of improved performance or stability.
