# Reviewed import and merge log

This log is the durable handoff between development conversations. It records
approved imports, not merely upstream commits seen by the monitor. An entry
does not imply a public release or successful device testing.

## 2027-01-01 — Library notifications, shortcuts and BookOrbit

Starting point `5cc1fbae092e3385fe63d2db443e8d4abe008ffb` on main.
Both subtrees retain their upstream history and original fork pins.

- Bookshelf master moved from `069deca099a66d46a5cba98d13eb5f7b9556d973`
  to `37a57d36053df4714790267d4b641f9a3b0c4195` in `d5c97a81`.
  Cache listeners receive the new epoch after a library change. A directory
  timestamp alone does not count as a book change. Keep OrbitUI's single
  validation per second and its narrower progress invalidation.
- SimpleUI main moved from `ba8da5173828c0ad46aa1d63920c2783b2a25dcd`
  to `04d97c5ef30d7f6ce2d5df7dc3e1b3bcf5874c09` in `969daa28`.
  Integrated the launcher, layout, long press, cover and settings changes in
  `2794451e` and the optional KOReader status button in `73f03558`.
  Keep the combined hook owner, canonical module names, the existing menu
  installer, Material icon picker, wallpaper and dock controls, guarded
  migrations and OrbitUI updater. The standalone loader, global JIT pause,
  file deletion, switch removal and extra patch installers stay out.
  New helpers load from the generated map within the API 1 file budget.
- Merged #11 (`bc4dc30a`), #12 (`b87e4905`) and #13 (`e4f345cb`).
  The optional QuickPanel receives an isolated Bookshelf context. BookOrbit
  uses the catalog body dimensions above the dock. Dashboard cards use one
  background request for the visible BookOrbit statistics and keep the last
  valid account snapshot with its date when offline.

The upstream review found overlapping work on shortcuts and library caches.
No explicit attribution to an OrbitUI patch was found in the imported commits.
Do not infer a backport from similar behavior. See [testing](TESTING.md) and
[release records](OTA.md) for verification and remaining device checks.

## 2026-12-26 — Bookshelf 7.0.2 and SimpleUI reader menus

Started from `89a1f063eb501d3433631a107ad21018b64b25ca` on main.
The subtree merges retain the original parents and fork pins.

- SimpleUI main from `d9dd399ebcae1b3801f621195027a5037b72342c` to
  `61dd7d260bb4a8515816352b3516f733ade8dde0` in
  `6d0e062de8894fd16916f78881b369e32a2f7014`.
- Bookshelf master from 6.9.0 at `49d907172751dd18f816beec8840a0f3fd5dbf0d`
  to 7.0.2 at `069deca099a66d46a5cba98d13eb5f7b9556d973` in
  `acfc60bc80ebbd4ae5015a9259dd565394418e48`. Integration and packaged
  test changes are in `48dbe9d26` and `2eb5880f3`.
- SimpleUI's subsequent reader fix through `ba8da5173828c0ad46aa1d63920c2783b2a25dcd`
  arrived during testing. Merged in `7281edc1528b0224d9aedc7e24b3ad7c592bf71f`
  and integrated in `2402515c1`.

**C01–C03**. Kept shared menu ownership and teardown. Closing Quick
Settings in the reader dismisses the lower menu before the upper menu.
Closing the focus bridge from outside releases the dock and repaints the
old ring. A late close cannot release a newer bridge. Opening a group
starts at its first book and Back returns to the previous shelf page.

**C04–C06**. Library snapshots distinguish roots, including manga. Stored
counts and page estimates reduce repeated work on large shelves. Kept
OrbitUI's cache and shutdown ownership, book opening routes, BookOrbit,
MAL and patch hooks. Online tools and manual description searches remain
user actions. The separate BookOrbit status work stays outside this merge.

**C07, C10, C11**. Kept Home and Bento layouts, Library and Manga
preferences, face-out choices, Oneshots, bindings, cover sizing, stickers
and author ornaments. Arrange respects the active shelf even when a native
shelf shares its name. Optional nested groups split on dots or on dots
and colons. Short labels retain the full series identity. Kept reading
map position controls ahead of sub-shelf search. Reviewed ornament spacing,
row limits and Swedish strings for the new controls.

**C08–C09**. Kept older per-book settings readable across rollback and
respected existing v4 stores. The 16 new modules use the exact-source
registry to retain the installed API 1 file set. No contract, version,
updater, release or public channel change.

The series-box module already credits OrbitUI in its header. None of the
57 incoming commits documents a new port. OrbitUI `b78b088e1` already
released the dock on external close. SimpleUI `b93114397` also invalidates
the painted ring. The overlap alone does not establish a port.

See the [host and device checks](TESTING.md#december-26--bookshelf-702-and-simpleui).

## 2026-12-21 — SimpleUI focus and status items

Started from `d6fa275d53cf26cd93e41a363c2c26e6dcb7da9b`. Reviewed Bookshelf
master at the existing `49d907172751dd18f816beec8840a0f3fd5dbf0d`.
Merged SimpleUI main from `569c9257208149ace1cc5b7108971099bba95ca3`
through `d9dd399ebcae1b3801f621195027a5037b72342c` in
`d3fef53801771e73fabfc6d6df8b32409f10211e`. Integration commits are
`b78b088e1` and `e7f7f3d32`. The seven incoming commits contain no
direct attribution to Robin or OrbitUI.

- **C01–C03**. Integrated the menu title, row focus and dock hooks into
  OrbitUI's shared patch owner. Kept the host's file manager, menu,
  navigation state and window handling to avoid duplicate wrappers.
  Replaced the previous keyboard row list and wrap handler with one
  spatial focus scope. Dock actions still use the live plugin and router.
  On D-pad devices the menu repaints the whole ring when focus changes.
- **C04–C06**. The public top bar registry observes a provider's refresh
  event while forwarding it once to the normal handler. Missing providers
  retain their configured positions. Kept clock label cleanup, bounded
  caches, Critter integration and existing sync owners. No new required
  plugins or network calls.
- **C07, C10**. Resolved screen, module and catalog conflicts with the
  hosted card dimensions, colors, wallpaper contrast, dashboard sources
  and collection-specific rules intact. Sorting uses an action sheet with
  a live dialog check. Reading Dashboard exposes the current action
  rectangles to key navigation, including only Undo and Keep during
  replacement previews. Kept Polish and both Chinese catalog updates.
- **C08–C09, C11**. Embedded seven new Lua modules in the generated map
  to retain the API 1 file budget. Shelf profiles, series boxes, ornaments,
  patch integrations and public channels are unchanged.

The [verification record](TESTING.md#december-21--simpleui-integration)
covers the local suites, Android emulator and upgrade paths.

## 2026-12-18 — SimpleUI bookmarks, library cards and recent folders

Started from `b6035c284842e77751449b79ffe746122b0e7db9`. Reviewed Bookshelf
master at the existing `49d907172751dd18f816beec8840a0f3fd5dbf0d`.
Merged SimpleUI main from `c90f60be8a81c8537a85cb6e7e3560787176473a`
through `569c9257208149ace1cc5b7108971099bba95ca3` in
`7ea61dd2e0f2af8b0b88afe1254059ca1634133e`. Integration commits are
`85ef9d765`, `e68367dd3` and `aa674a72e`. Upstream `73656ca99` and
OrbitUI's earlier fan fix `fdc89ba3f` both account for the actual border
width. No direct attribution was found in the ten incoming commits.

- **C01–C03**. Resolved main and migration conflicts in favor of the
  hosted launch sequence. Kept the standalone cache deletions and global
  collection default change out of hosted startup. Folder history is
  opt-in, remembers four paths, shows up to two existing folders and
  clears when disabled. Ignore virtual paths and resolve the Android home
  alias. The existing router owns the reader exit. A late folder action
  must yield to a new book, navigation, suspension or disabled history.
- **C04–C06**. Combined the grid, shared book data, cover widgets and
  screen engine changes with hosted cache bounds, cover slots and label
  reuse. Kept the backup exclusions for runtime data and migration flags.
  Each screen owns its preview. A deleted screen forgets its snapshot.
  Reflow on a changed height or an empty module, retaining the mounted
  widget on build errors. Preserve page counts on badge refresh. Existing
  synchronization and plugin owners remain unchanged.
- **C07, C10**. Merged the gettext template and translated the new labels
  into Swedish. Imported bookmark indicators and optional library status
  and book pile charts. Count library states only for selected cards.
  Preserved the statistics defaults, Bento choices and collection toggle.
- **C08–C09, C11**. Embedded the new folder helper in the module map.
  The API 1 ZIP retains 2,000 files including the manifest. No changes
  to shelf profiles, series boxes, ornaments, patches or release channels.

The [verification record](TESTING.md#december-18--simpleui-integration)
covers the local suites, emulator and update tests. Physical Bigme checks
remain open.

## 2026-12-15 — Reading Goals and Silverfish 2.0.2

From `116ef58b3475394026c1dea44c91ed16671409b3`, reviewed Bookshelf
master at the existing `49d907172751dd18f816beec8840a0f3fd5dbf0d`.
Merged SimpleUI main from `a31feeafe38693767d3d9e2a4e4ef639fa6ba281`
through `c90f60be8a81c8537a85cb6e7e3560787176473a` in
`90711cb9d308f947aef18c8644c96c95f752800c`. Integration commits are
`8e24d40d6`, `10a6ace32` and `6401cd507`. No documented OrbitUI round
trip was found in the four commits.

- **C01–C03**. Ported the multi-instance defaults into the hosted registry.
  The original goal remains enabled by default. Book opening and navigation
  retain their existing owners.
- **C04–C05**. Resolved the statistics module and ledger documentation
  against the hosted provider. Only selected cards request library counts
  and the year-ago query. A missing database remains retryable and an empty
  result is cached until invalidation or a new day. No new sync owner.
- **C06**. Reviewed Silverfish 2.0.2 at
  `6b8197f15873e8f31b19abe5913fdfa8077d4219` in `e750e128c` and
  `c78f9c37c`. Catalog revision 4 points to the renamed upstream repository.
  The adapter still observes the loaded instance and supports 2.0.0 and
  2.0.1. No pet files are bundled or replaced.
- **C07, C10**. Resolved the goal module using per-instance labels, the
  existing screen prefix and memory reset. Combined upstream and hosted
  gettext entries and translated new controls into Swedish. The two new
  goals start hidden. Existing dashboard choices and colors are preserved.
- **C08–C09, C11**. Embedded three helpers in the existing map. The API 1
  archive remains at 2,000 files including the manifest. No changes to
  updater channels, shelf profiles, series boxes, MAL or ornament assets.

See the [verification record](TESTING.md#december-15--reading-goals-and-silverfish-202)
for emulator, host and package checks. Physical Bigme testing remains open.

## 2026-12-14 — SimpleUI landscape layout and Reading Stats

Started at `8ccf4547b4ce8c95b46b0c5ae820bb334e384363`. Bookshelf master
remained at `49d907172751dd18f816beec8840a0f3fd5dbf0d`. Merged SimpleUI
main from `f0ef6fdc20ae2f6c88902c6279ac5edf3843ede3` through
`a31feeafe38693767d3d9e2a4e4ef639fa6ba281` in
`35a17580886c226c36d046e3511ae36bd642c2df`. Hosting and tests are in
`db18b8effd8767715d7dfdb9e768611a6cd2ce6e`. No version or update channel
changed. No documented OrbitUI round trip was found in the reviewed changes.

- **C01–C03, C06**. Kept the shared patch, navigation and book-opening
  paths. Folded the upstream registry comment into the hosted registry
  without adding a second registry. The Wi-Fi indicator can show a radio
  without a connection when KOReader exposes both states.
- **C04–C05**. Resolved the finished-book ledger and provider together.
  The third result remains the reconciliation flag. Monthly totals and
  the last 30 days follow it. Incomplete scans stay retryable and cannot
  replace the last complete counts. No new sync or background owner.
- **C07, C10**. Resolved the grid and screen engine changes by keeping
  progress labels within column widths and top-aligning fitted pages.
  The fit reserves footer space, resets clock references and drops cover
  requests from discarded attempts. Added Swedish strings for the four
  optional Reading Stats cards. Existing dashboard choices are retained.
- **C08–C09, C11**. Registered the projection helper in the embedded map.
  The installer still has 2,000 files including the manifest. Bootstrap,
  shelf profiles, series boxes, MAL and ornament handling are unchanged.

The separately requested Silverfish fix is in
`9b9227152236669cc8a0fc22ad3ee562d318c120`. It reuses the bounded
container when a live companion needs more pixels than the footer offers.
The [verification record](TESTING.md#december-14--simpleui-and-silverfish)
covers both interpreters, package checks and the Android emulator. A
physical Bigme check of rotation, Wi-Fi and real companion state remains open.

## 2026-12-12 — Bookshelf 6.9.0 and SimpleUI

Starting from the Home and Manga changes at `1ec194422`, merged Bookshelf
master from `15c84aa0db0c390d267e60e6e46920337a6da435` through
`49d907172751dd18f816beec8840a0f3fd5dbf0d` in `9aa34322b`, then SimpleUI
main from `52e2578cd2ff59dda9a22b7dc7964ae96ff9f24b` through
`f0ef6fdc20ae2f6c88902c6279ac5edf3843ede3` in `e62f81e8f`. Integration
changes are in `84438e3b1` and `ad927fda4`. No release or version change.

- **C01–C03, C06**. Ported the rotation queue, dispatcher order, temporary
  folder marker and native bar repaint into the combined patch owner.
  Kept the shared book helpers, single Home repaint and dock-aware footer.
  The new animation path retains the anti-ghosting fallback.
- **C04–C05, C11**. Kept the visible Manga page planner and the idle
  work budget. The sticker cache accounts for both the MAL rating and
  the read count. Leaning spines retain the existing shadow geometry,
  binding tints and ornament sequence. Page history is validated before
  following a book. Hosted position settings stay in their existing
  store. No external sync owner changed.
- **C07, C10**. The Home scrim participates in automatic contrast and
  partial redraws. Title button opacity remains independent. Added Swedish
  labels and refreshed search terms. The shelf editor keeps local binding
  and series controls, and saves the opt-in Untidy shelf mode per profile.
  MangaDex search is available when its source is enabled.
- **C08–C09**. Two new Bookshelf helpers use the existing registry.
  Neither standalone updater runs in OrbitUI. The installer remains at
  2,000 files including the manifest. No new artwork pack is required.

The [verification record](TESTING.md#december-12--bookshelf-690-and-simpleui)
covers host and emulator checks, recovery and remaining hardware tests.

## 2026-12-11 — SimpleUI 3.2.0

Merged SimpleUI main from `d4d0a76def1f3427be125be2ac266a3396192e07`
through `52e2578cd2ff59dda9a22b7dc7964ae96ff9f24b` in `84808a8f0`.
Bookshelf master was already at `15c84aa0db0c390d267e60e6e46920337a6da435`.
The merge includes OrbitUI’s opt-in BookOrbit catalog dock from `ee76527c7`.

- **C01–C03, C06**. The existing hook owners handle page changes and native
  widget classification. File, library and Calibre searches share the new
  title-bar selector. Library search uses the OrbitUI integration. File
  search remains available when the selected Calibre plugin is absent.
  Battery styles and percentages share the existing quick-control hit area.
- **C04–C05, C07, C10**. Registered Cover Stack as an optional Home module.
  Each instance has one to three stacks with independent sources. The
  implementation uses the hosted book cache and To Be Read collection.
  The reading overview retains its fan and BookOrbit refresh behavior.
- **C08–C09**. Six new Lua sources ship through the existing module map to
  fit the API-1 installer limit. OrbitUI owns updates and keeps its
  documented KOReader 2025.08 minimum with compatibility fallbacks. The
  standalone SimpleUI updater and its 2026.03 startup gate are excluded.
  Bookshelf settings, series boxes and ornaments (C11) were outside this import.

The [verification record](TESTING.md#december-11--simpleui-320) covers the
packaged runtime, emulator and update-recovery checks.

## 2026-12-09 — SimpleUI Cover Deck, library and statistics

Merged SimpleUI main from `740741f75a4e9516c4f12cb9cd0c3340706bde8f`
through `d4d0a76def1f3427be125be2ac266a3396192e07` in `c76de1175`.
Bookshelf master was already at `15c84aa0db0c390d267e60e6e46920337a6da435`.
The host adaptations are in `7fded7025`.

- **C01–C03, C06**. Integrated the new wake, tab, keyboard focus and
  quick-action behavior into the existing hook owners. Retained shared
  ReaderUI/FileManager teardown and reset support. Installing the standalone
  patch modules alongside them would dispatch the same actions twice.
- **C04–C05**. The Statistics owner releases screen connections before a
  sync, checkpoints SQLite and invalidates the hosted provider afterwards.
  Each deck requests recent history only when its source needs it.
- **C07, C10**. The original deck keeps its settings. Extra decks keep
  their own source, position and preferences. Presets preserve custom-screen
  instances. Retained BookOrbit Want to Read and the separate pinned shelf
  contexts. Integrated folder covers, history exclusions, list metadata,
  warmth, Unicode casing and catalog updates in SimpleUI. Bookshelf series
  boxes and ornaments (C11) are unchanged.
- **C08–C09**. The existing module map loads three new helpers lazily to
  fit the API-1 installer limit. Bootstrap and update channels are unchanged.

Both Lua suites, all 45 translation checks, archive and local recovery
checks passed. The [December 9 test record](TESTING.md#december-9--simpleui-integration)
covers the emulator runs and remaining physical checks. No release was made.

## 2026-12-06 — Bookshelf 6.8 and SimpleUI quick actions

Imported Bookshelf master `d0fed448c..15c84aa0d` and SimpleUI main
`0572dd048..740741f75` with their full histories. Bookshelf groups series
on the top level of paged sources, can fade completed boxes, and supports
individual shelf poses. The host keeps its profile-specific bindings and
singleton policy. A minimal shelf still reports its disabled ornaments as
“None”. Other shelves call the lowest setting “Pinned only”.

The single quick-action router reuses the hosted hooks for leaving ReaderUI
and exposing the file manager. The two KOReader close-refresh hooks share
the file manager and reader lifetimes. Android creates gallery exclusion
markers locally since the existing installer rejects dotfiles inside a ZIP.
On flat-layout installations this includes the three legacy image caches.
The source registry supplies the new helpers to installed API-1 clients.
The [device record](TESTING.md#december-6--upstream-integration) describes verification.

## 2026-12-04 — Bookshelf 6.7.0 and SimpleUI statistics

Reviewed both tracked branches from the public beta.2 source. The unsquashed
imports are Bookshelf master `017bb619d..d0fed448c` and SimpleUI main
`699e9f13c..0572dd048`. Bookshelf adds optional MangaDex shelves and chapter
downloads, metadata-driven right-to-left manga covers, per-series box looks,
flat stacks on manually arranged shelves and an e-ink anti-ghosting mode.

OrbitUI retains its per-profile bindings and series captions. Explicit shelf
and series choices take priority over automatic manga bindings. MangaDex's
five micromodules remain discoverable as files. New library helpers and
statistics windows use the existing lazy source registry for API-1 packages.

SimpleUI's statistics windows now share the reading ledger. The hosted
finished-book ledger still handles checksum collisions and retries incomplete
reads. The light controls accept a long press to reach either endpoint.
The host retains its existing navigation hook owner, Home/engine identity and
module paths. The standalone hook split and old-file deletion migration are
deferred because the dock, reader return and installed modules use those
entry points. The four legacy stats-window calls delegate to the new windows.

The historical source of series boxes is documented in [Bookshelf PR 508](https://github.com/AndyHazz/bookshelf.koplugin/pull/508).
The new standalone ComicInfo reader follows a request to read the metadata
independently in [Bookshelf issue 482](https://github.com/AndyHazz/bookshelf.koplugin/issues/482).
The [verification record](TESTING.md#december-4-upstream-merge) covers the host
suites, native databases, Tolino navigation and Android issue #5.

## 2026-12-03 — SimpleUI Home-to-library navigation

The full-history merge `3bc00cc68` advances SimpleUI from `29f1cf251` to
`699e9f13c6aae134b865f4fbdb843a2587c2e6ee`. Bookshelf still points to
`017bb619db425e47c1c7b242c5bfe800258c98d9` on master.

The dispatcher and the in-place quick action now check whether the same Home
instance is still visible before restoring its position. This lets a gesture
or quick action leave Home parked beneath the SimpleUI library. The clean merge
keeps OrbitUI's lazy file listing and its separate Bookshelf navigation paths
(C01, C02, C04). The README change describes existing per-tab library options.
The [upstream report and fix](https://github.com/doctorhetfield-cmd/simpleui.koplugin/pull/693)
trace the issue to SimpleUI's new parked Home behavior.

## 2026-12-02 — Bookshelf 6.6.2 and SimpleUI performance changes

Full-history merges advance Bookshelf from `b7be1dd02` to
`017bb619db425e47c1c7b242c5bfe800258c98d9` and SimpleUI from
`eee12b2b2` to `29f1cf251fe6cb010c78710c2be95be6487a4708`.
The original fork anchors remain in sources.json.

Bookshelf raises a buried shelf on an explicit open, retains recoverable parked
shelves, restores series members when the folder source supplies the records,
and aligns reading-time and page totals with KOReader. The Home screen adopts
SimpleUI's incremental statistics and in-place module refresh while preserving
OrbitUI's shared folder index, bounded newest-book ranking, per-module ink and
dashboard card sizing. Six new runtime helpers use their canonical module names
in the embedded registry to fit API-1 installers.

## 2026-11-29 — Bundled FingerTips 0.2.0

Ported the [upstream menu switch](https://github.com/ironicsans/fingertips.koplugin/compare/v0.1.0...v0.2.0)
at `ecfe2806df4a2634d2a5f2c02ef8ed16b38a4df1` to the bundled reader
component and OrbitUI's existing settings page. The shared preference
`fingertips_menu` defaults to on. With lift only, the new-selection handler
receives the complete action registry in either plugin load order. The compact
bar retains its six shortcuts. The standalone plugin still takes precedence.

## 2026-11-28 — SimpleUI Home gestures and cover progress

From the beta.8 receipt `d0e11a614`, merge `c160f52df` imports the full
SimpleUI history from `402686fec` to `eee12b2b2145a5a63d3668852f1a0978ee6c28ed`.
Bookshelf was already current at `b7be1dd02`. Both component versions are unchanged.

Home forwards matching file manager and plugin gestures in KOReader's priority
order. OrbitUI's optional status shortcuts yield to those gestures, and a
declined gesture can reach a child without running the plugin twice (C01/C02).
The new gesture helper is embedded under its canonical name to fit the existing
installation file limit. The library cover banner now offers an icon for a
book in progress, with the percentage as default. The badge setting has a
Swedish label and the upstream Russian translation was updated.

The gesture change uses KOReader's registered zones. Its implementation and
upstream history give no indication of a port from OrbitUI's earlier custom
corner handling. [SimpleUI gesture and badge change](https://github.com/doctorhetfield-cmd/simpleui.koplugin/commit/bc130c30f16c7e31f60b2a9c85f4334088e2300f)
and [Russian translation](https://github.com/doctorhetfield-cmd/simpleui.koplugin/pull/687).

## 2026-11-27 — Bookshelf 6.6.1 and SimpleUI 3.1.1

Starting at the beta.5 receipt `6cb867622`, the unsquashed imports
`6a92909ba` and `7dcb027b2` advance Bookshelf to
[`b7be1dd02`](https://github.com/AndyHazz/bookshelf.koplugin/commit/b7be1dd02cf7a6dc2a18fbad999cc9b608d21d33)
and SimpleUI to
[`402686fec`](https://github.com/doctorhetfield-cmd/simpleui.koplugin/commit/402686fec8ad7d190c1156d45ffce7e68b38da5c).
Both merged cleanly. The original fork anchors remain in history.

Bookshelf's page-count scan skips two forced garbage collections when opening
a document in its render subprocess. A five-minute deadline lets the scan move
past a stalled book and skip it on later scans while its file size matches
(C04). List, hero and token previews truncate at a UTF-8 boundary, including
when KOReader searches menu entries (C07/C10). The upstream contributor traced
the crash on their Kobo and reused Bookshelf's existing cover-label helper.
No incoming change has evidence of an OrbitUI port.
[Kobo report and fix](https://github.com/AndyHazz/bookshelf.koplugin/pull/629)

SimpleUI's finished-book rows show the author before the dates and have a
book-actions icon. Tabs use a larger default label size and more vertical
padding. The French, Polish and Simplified Chinese catalogues were updated.
The hosted component version check follows Bookshelf 6.6.1 (C09). See
[Testing](TESTING.md) for the package and emulator checks.

## 2026-11-25 — Bookshelf search and SimpleUI reading history

The user requested a reviewed upstream merge. Unsquashed import
`fd825f0b9` advances Bookshelf from `5281b3eb1` to `1a10baba7`.
Import `e3a46f147` advances SimpleUI from `a9ae9c5f0` to `ab12b1831`.
Full pins are in sources.json. Component release labels remain 6.6.0 and 3.1.0.

Bookshelf folds Unicode in its built-in searches and takes an ASCII fast path.
The conflict resolution preserves OrbitUI's scoped matching and lightweight
group metadata. OrbitUI's existing Unicode-aware search also bypasses the
Unicode library for plain ASCII. Bookshelf PR #627 credits a Cyrillic search
report and its own text utility. OrbitUI had similar functionality earlier,
but the available evidence does not identify a port.
[Bookshelf search PR](https://github.com/AndyHazz/bookshelf.koplugin/pull/627)

SimpleUI distinguishes finished files with a shared partial checksum, shows
which mode the night toggle selects, reclaims hidden menu pagination space
on layout, and labels the start date explicitly. OrbitUI preserves cover and
card hold actions, pack icon aliases, custom action names and the existing icon
in both modes unless a day icon is selected. The action's settings name stays
stable. Completion lookup also follows an unambiguous moved collision entry
and preserves neighbouring records during status changes and I/O errors.
The bundled FingerTips pin, shelves, boxes, ornaments and external sync
ownership carry forward. Review covered C04 (completion identity), C07 (action
presentation), C09 (imports) and C10 (search and Home). Verification is
recorded in TESTING.md.

## 2026-11-22 — Bookshelf 6.6.0 and SimpleUI maintenance

Unsquashed imports **092a62bfe**, **cf554169d** and **14b3841ea** advance Bookshelf from
**7b81a1bf7** to **5281b3eb1** and SimpleUI from **51b7721ce** through
**b79ddb069** to **a9ae9c5f0**. The final SimpleUI import updates date formats
and Czech and Chinese translations.
The original forks and bundled FingerTips revision are retained.

Bookshelf keeps series boxes inside author/section groups, preserves cover
contrast over wallpaper, respects stable page-number settings for unopened
books and handles more Hardcover edition publisher responses. Its metadata
lookup avoids per-book hashing when the hash sidecar tree has no custom
metadata. The host retains its shared walk and exact lookup on uncertainty.
Startup recovery is restricted to derived files and respects symlinks. The
host's module loader still owns compiled code (C01/C08). The vocabulary card
keeps native dictionary batching and known-word exclusion.

SimpleUI skips redraws under a fullscreen window and after a postponed
screensaver. OrbitUI retains its pending full repaint, wrapped card bounds
and live stats/cover targets. Local calendar days survive UTC offset changes,
and finished-book actions can exclude a book from goals or correct its status.
The public versions and device update channels stay at their previous pins.

Series boxes have a documented OrbitUI origin. Robin's October port into
Bookshelf preceded the November PocketBook report that prompted the grouped
layout fix. The evidence attributes the feature and the later fix separately.
[Original port](https://github.com/AndyHazz/bookshelf.koplugin/pull/508) ·
[PocketBook report](https://github.com/AndyHazz/bookshelf.koplugin/issues/620) ·
[Grouping fix](https://github.com/AndyHazz/bookshelf.koplugin/commit/097acbed4).

## 2026-11-21 — Bookshelf vocabulary card

The unsquashed import **16919ce1c** advances Bookshelf from **d380620a5**
to [**7b81a1bf7**](https://github.com/AndyHazz/bookshelf.koplugin/commit/7b81a1bf788089da5759c448a49c24352f84f68e).
SimpleUI main matches the existing pin **51b7721ce**. Both original fork
anchors remain in history.

C04/C07/C08. The optional Bookshelf start-menu card reads KOReader’s Vocabulary
Builder database and caches definitions from installed dictionaries. OrbitUI
uses KOReader’s native dictionary lookup in batches, including its Android
launcher and configured dictionary directory. The picker preview skips
dictionary lookup. Marking the last word as known empties the review deck.
Swedish labels are included. The module remains a discoverable Lua file in the
ZIP. SimpleUI’s private updater source moves into the existing lazy module
registry so the package still fits API 1. The hosted updater routes through
OrbitUI as before. The import contains no changes to reading progress sync.

## 2026-11-20 — Bookshelf 6.5.3 and SimpleUI 3.1.0 maintenance

Starting at the stable 1.4.0 receipt **7b5a36cc5**, unsquashed merges
**266718a8d** (Bookshelf) and **7a9b89ec8** (SimpleUI) import the reviewed
heads of both tracked branches. The fork anchors are preserved and the
source pins are recorded in **de4b08cf8**.
[Bookshelf revision](https://github.com/AndyHazz/bookshelf.koplugin/commit/d380620a5c4b9f310f45a545eda415b343c98e89) ·
[SimpleUI revision](https://github.com/doctorhetfield-cmd/simpleui.koplugin/commit/51b7721ce66d90e6d9eacb44de949091c4fd9c92)

C02/C03/C04. Bookshelf drains touch input queued during fresh book opens
and parked-reader returns. The park conflict retained OrbitUI's one-second
accidental-reopen guard and its recovery when the live reader is missing
from the window stack. An intentional reopen arms the upstream input guard
after the reader is located. The API-1 registry embeds the new helper.

C02/C07/C10. SimpleUI's statistics cards open their detail screen with a
tap and offer an edit action on hold. Its clock has five date formats.
Back at the root of the native History or Collections subview now closes it
in the Classic and Tabs layouts. Exiting also cleans up open navbar subviews.
OrbitUI's dashboard streak card retains its separate Reading log route.
Bookshelf reserves the analogue clock date's measured height and displays
an OPDS summary when the content field contains only a MIME type.

C07/C08/C09. The Chinese catalogue retains the hosted entries alongside
upstream translations. The Italian catalogue carries upstream's updated
header and plural rules. The Swedish catalogues include the clock choices,
card edit action and Bookshelf's distinct “Läs nu” OPDS action. The ZIP
retains the stable installer's 2,000 paths. This is a source merge on main.
See [device and host verification](TESTING.md).

## 2026-11-18 — SimpleUI 3.1.0 maintenance

Starting from the beta.6 publication receipt **fda80ade6**, unsquashed subtree
merge **aff213af7** imports SimpleUI
[**5946a21e5cb8649a1b862cdb60109e3e9722f428**](https://github.com/doctorhetfield-cmd/simpleui.koplugin/commit/5946a21e5cb8649a1b862cdb60109e3e9722f428).
Bookshelf master and its integrated pin both resolve to **58d776725**.
The fork anchors are retained. The hosted registry is refreshed at **4ab03927e**.

C02/C04/C07/C10. Closing a book refreshes enabled statistics even if the only
known screen is Home and a rebuild is already pending. A still-empty book
module can skip a full-page rebuild after the background book query.
The first emulator run exposed a crash when a newly populated module
returned a lightweight KOReader widget without a `free` method. Hosted fix
**ef90a6dcb** discards trial cover requests in either case and frees widgets
that own resources. Rolling statistics digits are clipped at the drawing buffer edge. In the
file browser, list covers support folder stacks and independent shadow
settings for list, mosaic and Home. The OrbitUI shadow defaults stay opt-in.
The list progress bar uses the width left by its caption.

C08/C09. Reviewed the Polish and Portuguese updates and the Indonesian
catalogue's rename from `id_ID.po` to `id.po`. The language loader falls
back from a region to its base language. The package still installs 2,000
files including its manifest. The diff contains no changes to BookOrbit,
Hardcover, MAL, series boxes, ornaments or the OTA bootstrap. The private
development work was tested in a separate checkout. See TESTING for coverage.

## 2026-11-16 — Bookshelf 6.5.2 and SimpleUI 3.1.0

Reviewed from the beta.5 source receipt **5125e94c4**. Unsquashed imports
**4ea39149f** and **e016127ea** advance the tracked branches to
[Bookshelf **58d776725604d93c7ffabdb6b0a6b843a5bc66ae**](https://github.com/AndyHazz/bookshelf.koplugin/releases/tag/v6.5.2)
and [SimpleUI **44df9c876d36707bd8db6db40b2c757b2a596014**](https://github.com/doctorhetfield-cmd/simpleui.koplugin/releases/tag/3.1.0).

C04/C07. Bookshelf now keys cached spines on their visible marks and uses
the Kindle catalogue's read flag and custom metadata where available.
Its preloaded-page badge paint order is corrected. Hosted page-ahead stays
disabled under the existing cache policy. SimpleUI's file-browser flat view
reuses the bounded scan and its file index, preserving the Bookshelf bridge,
sidecar exclusions and incomplete-scan handling. Retained deferred registry
warmup and added the upstream lazy module descriptors.

C01/C02/C05/C06/C10. The new SimpleUI menu builders run behind the shared
OrbitUI settings and File browser appearance route. Local module IDs, Bento
width and gap keys, wallpaper and dock hooks remain active. Hidden history
records are also excluded from OrbitUI's ongoing lists. The new reversible
setting preserves KOReader history and old Recent-only exclusions. Hidden
pages retain their module configuration. The editor and dashboard toggle
leave a visible page. Bookshelf provider precedence, external sync ownership,
and reader menu actions have no source changes from this import.

C08/C09. Five new SimpleUI helpers use the existing exact-source registry.
The original fork anchors, artwork, API-1 bootstrap and published release
assets remain on their original revisions. This request advances source pins
on main. See TESTING for verification.

## 2026-11-15 — Bookshelf 6.5.1 and SimpleUI maintenance

Reviewed from the published 1.4.0-beta.3 source receipt **756b7ca22**.
Unsquashed Bookshelf import **674a7da92** advances **3020b02c** to
[6.5.1, **51f35fba25fe4c8f7857319e16141921fe04f6d2**](https://github.com/AndyHazz/bookshelf.koplugin/releases/tag/v6.5.1).
Unsquashed SimpleUI import **5c59ca7c4** advances **e6eb04720** to
[**08000cba9f3998c50aa748465aff6a2306f2cd32**](https://github.com/doctorhetfield-cmd/simpleui.koplugin/commit/08000cba9f3998c50aa748465aff6a2306f2cd32).
Both original component fork anchors remain in history.

C04/C07/C10. Favorites can use **Collection order** and move books manually.
Kept the BookOrbit Want to Read source when resolving the adjacent repository
branch. Order changes invalidate the Favorites and matching collection keys.
Unrelated shelves and membership-only sorts retain their caches. The chip
editor’s Arrange shortcut now recognizes a hand-ordered Favorites shelf.
The merged ornament test covers closing the menu and returning to Arrange.

C05/C06. The Bookshelf hero and Hardcover star token round to the nearest
half star. Provider selection, progress ownership and rating writes use the
existing paths. SimpleUI aligns live goal percentages, translates durations,
and handles older KOReader time-left and patch-directory APIs. The old
`formatTimeLeft` helper keeps its output for external callers.

C08/C09. Kept the Turkish source catalog and embedded its runtime text in the
existing generated registry. Reader-provided locale files remain first. The
host adaptation **fe537f314** preserves all 2,000 installed API-1 paths and the
original bootstrap. See TESTING for the emulator and updater evidence. The
private Aleph and Literary Clock changes are outside the outgoing main range.

## 2026-11-14 — Bookshelf 6.5.0

The user approved this import and asked to keep the BookOrbit-only progress
policy personal. From preview baseline **2ec7b04f4**, unsquashed merge
**57e147fe6** imports [Bookshelf 6.5.0](https://github.com/AndyHazz/bookshelf.koplugin/releases/tag/v6.5.0)
at **3020b02c673789f30fdfce7fec665b32c0f73f97**, advancing from **f99a5bc43**
and retaining both fork anchors. Hosted adaptation is **cb2f60c01**.

C02, C04, C06, C07 and C09 cover the moved book popup, OPDS safe mode, empty
shelf dock, cover painting and Hardcover integration. Local tag, book details,
metadata refresh and folder-label behavior now follow the extracted widget
methods. Profile browsing offers Time left. Hand-ordered collection shelves
use Bookshelf’s editable tabs in Library without a fixed profile. Profile
chips keep their separate scopes and settings.

Hardcover uses the normal upstream provider precedence. The optional Bookshelf
API key is explicit. Book and edition linking, ratings and metadata remain
independent of progress synchronization. The original scan for embedded
edition IDs can still repair existing links, using the upstream cancellable
worker and reporting new and corrected links separately. Robin’s separate
KOReader patch remains the sole local override for automatic Hardcover progress
ownership. It is absent from the OrbitUI source and release package.

Eighteen new helpers use the exact-source lazy registry. The API-1 archive
still has the same 2,000 installed paths, including the manifest. The history
audit identified one upstream test value with an invalid eight-byte HS256
signature. The audit exception is scoped to that commit, file and line. No
version bump or release is included in the merge. See TESTING for coverage.

## 2026-11-11 — post-beta.3 reviewed SimpleUI, merge only

Reviewed both tracked branches from OrbitUI **1dce2852**. Bookshelf
**f99a5bc43a0e65cc8f47f83b095289b998ff7978** (6.4.2) was already integrated.
SimpleUI 3.0.3 advances from **a2b677bc** through five commits to
**e6eb047207141cc7c7e95dd3c4b150fdde1a786f**. Import **2ff37d20** is an
unsquashed subtree merge. Resolve the five catalog conflicts by retaining
local active entries and removing obsolete entries. Preserve both fork
anchors and licenses.

The shared native menu entries can mirror File Manager visibility in Reader
after confirmation. Reader-only entries, the OrbitUI settings entry and
Quick Settings retain their existing protections. File Manager placeholders
use the folder name for folders whose books have no usable art. SimpleUI
invalidates cached covers when the cover columns are reset. Tiny Critter
adopts the revised bubble and shadow shapes, preserving its raw-alpha
fallback and omitting shadows that exceed the widget height.

The new SimpleUI editor deletes an existing sidecar cover before writing
the replacement and uses a separate undo path. In hosted OrbitUI, preserve
the native File Manager cover action and the existing OrbitUI/Bookshelf picker.
The five new modules are exact-source lazy embeds. No new active network or
sync path is introduced. Home dashboard, Library/Manga shelves, profiles,
ornaments and external plugin ownership retain the existing OrbitUI routes.
The published beta.3 and stable 1.1.0 stay on their existing tags.
See TESTING for the archive checks and remaining device coverage.

## 2026-11-11 — reader-panel visual correction and live time left

User approves correcting the bottom sheet to the previously accepted sketch
and asks why time left is missing. The earlier Home Finish forecast exists,
but no time source was connected to the reader sheet. Restore the sketch's
visual hierarchy without changing native action routes, bottom-gesture opt-out,
history preparation, AI preference or bitmap ownership. Compact explicit list
information replaces permanent coverage/warning paragraphs. Native status
updates remain fixed-height and do not raise/rebuild the panel under a modal.

Add current-book and chapter time from the matching live native Statistics
instance, only with finite positive observed average and enabled statistics.
Reuse native duration/page-flow methods in memory, without a statistics query,
initialization, fabricated default, date prediction or writer. Preserve the
previously approved book-overview heading-removal experiment in this candidate.
No upstream import, component source, source-pin, asset, installed-path/API1,
version, push, release, device or server change. Both complete gates and 129
sealed root suites per interpreter pass; native widget/formatter/geometry/
gesture checks cover six viewport/scaling configurations. Runtime **bba87174**,
private ZIP **315ad835**, exact unchanged API1 inventory and public dist
**d7abac63**. See TESTING for verification and the physical acceptance limit.

## 2026-11-11 — correct the book overview against the approved sketch

User notes that the native rendering looks worse than the accepted airy sketch,
then approves correcting it and showing a real native rendering before a beta.
Continue the same local feature branch from **571640b3**. Restore the larger
cover, light profile/back navigation, adjacent Read/status actions, personal
stars, divided value-first facts, 16pt preview and 13pt regular rounded tags.
Use #555 for secondary copy. The overview gets its own explicit 12–40 text-size
setting, preserving the full native description zoom. Normal-height screens
retain the hero above scrolling content; short/dense screens scroll it with a
compact fixed Read fallback. Native measurement/paint revealed and corrected a
group-layout cache invalidation issue and glyph/button-height mismatches.
Native personal-star navigation selects the user's review source explicitly.
Source **f816d804**, private ZIP **cdf88a61**. Both complete interpreter gates,
targeted sealed suites and package/source/unchanged-inventory checks pass.
Public dist remains **d7abac63**. No upstream, version, public push/release or
device/server change. See TESTING for native raster and verification receipts.

## 2026-11-11 — airy book-info page, local feature work only

User selects the airy full-page concept and approves building it plus reviewing
the broader UI direction. No import, source-pin, version, release, main push,
device installation or server action in this step. Branch
`feature/book-info-modern-20261111` starts at `702e9c8c`.

The existing host book-panel adapter owns the lazy native overview, settings
toggle and SV/EN labels. Two small Bookshelf seams reuse its thumbnail policy
with explicit bitmap ownership and allow default local details to enter the host
overview after the remote-book guard. Explicit native tabs remain unchanged.
The lightweight Home controller is retained; native-tab handoff carries the
original close callback exactly once. All cached tag actions keep their search/
chip implementations. A cache miss requires the existing explicit tag tools,
not implicit extraction. C07/C10 record this approved presentation change and
the bounded shared-design roadmap. No Aleph source or assets are imported.

Implementation **c394a333**, passive-empty copy **5bf91028** and gesture/feedback
containment **e54d132c** remain local. Private ZIP **6e15d9f7** has the unchanged
API1 inventory and exact runtime/source projection; public dist is **d7abac63**.
Both full interpreter gates and both final 129-root sealed repeats pass.
Targeted layout/lifecycle tests and local actual-widget raster/gesture checks
cover small/landscape/high-DPI layouts, stale buttons, metadata read counts,
native-tab routing and bitmap lifetimes. Full gate results and remaining
physical-device checks are recorded in TESTING. Only the book overview is
implemented; search/settings/Home redesigns are not silently included.

## 2026-11-10 — post-beta.2 reviewed upstream, merge only

User requests merging upstream while testing published beta.2, then asks for
design ideas based on Aleph book details. No release/version/tag or device work.
Branch merge/upstream-20261110-post-beta2 starts at **be0a2170**. Unsquashed
Bookshelf import **1b7621d3** advances 3fe9702d →
**f99a5bc43a0e65cc8f47f83b095289b998ff7978**, 6.4.2, fourteen commits/29 net
files. Unsquashed SimpleUI import **0b6f7ac7** advances 4426601f →
**a2b677bc015610e625a5eaef928602719cce6a88**, still 3.0.3, twelve commits/42 net
files. Original fork provenance remains in sources.json.

Bookshelf brings deferred raw-cover disk writes, shared face-out sizing and
external-cover access, safer RGB/night paint, immediate wake status refresh,
wall-clock timing and deferred series expand/collapse persistence. Preserve
OrbitUI's custom cover-size/plank geometry and series-box eligibility, exact
source thumbnail reuse, underlay return/error preservation and close cleanup.
Use the upstream base face-out sizing helper before OrbitUI's existing scaling.
The native page-ahead feature remains disabled in hosted OrbitUI, including
new data-generation notifications; no claim that its measured upstream gains
apply here. Add 8 MiB/16-buffer/two-writes-per-step queue bounds, stale-callback
identity, slot removal and proper owned/borrowed release. Memory drop retires
pending work; suspend/close flush only the bounded queue.

SimpleUI brings tab sorting, connected/fixed collections, reading-goal layout,
localized critter names and duration-string fixes. Resolve critter menu conflict
with localized labels AND the existing per-screen Settings argument. Retain
local-only Swedish/Chinese catalog entries. The new getMatchingFiles completion
result prevents rule-sync from treating a failed query as empty membership.
Do not rescan all rules automatically at hosted startup; explicit rule actions
and scan-on-show preference remain. Embed the two new helpers in the existing
registry: 35 exact-source helpers, 414 canonical identities, no new installed
paths. Existing host feature defaults, profiles, BookOrbit/MAL/Hardcover,
Silverfish, reader panel and C01–C11 ownership remain.

Regression fixtures now load the actual extracted external-cover/face-out
helpers and wall clock. Installed-version assertion advances to 6.4.2. Add
hosted rescan/page-generation, incomplete-metadata, rapid colour-queue, stale
timer, drop/requeue and ownership regressions. No runtime artwork or Aleph code/assets are imported.
Full-page/compact book-information mockups are discussion-only.

Source **105974ed** passes both full Lua/LuaJIT gates: 134 Python/four unchanged
optional skips, 1,251 syntax files, 128 roots, 588 Bookshelf suites/zero failed/
three usual exclusions, 13 SimpleUI files; 43 catalogs and both 128-root sealed
repeats pass. Private ZIP **c9421fe1**, manifest **06a139c9**, 9,836,220 bytes,
29,224,187 expanded, preserves all 2,000 installed paths, artwork/bootstrap and
VERSION. Exact source/hash/size projection and 157 outgoing implementation-blob
art/secret checks pass; Gitleaks is clean. Stable 1.1 and beta.1 actual native
installers pass upgrade/restart/rollback/recovery. Public beta.2 correctly refuses
the same-version private candidate; no version guard bypass or beta.2-upgrade
claim. Public dist restored to **d7abac63**. Documentation-only receipts are
re-audited before main push. No device/speed acceptance; see TESTING for gaps.

## 2026-11-10 — publish 1.2.0-beta.2 after explicit acceptance of wake-test gap

No upstream import. User explicitly requests the beta after the disclosed
incomplete physical post-wake touch check and completed device recovery.
Published **22:26:05 UTC**, release **440990827**, frozen source/tag
**9caa3511 / v1.2.0-beta.2**, public ZIP **d7abac63**, manifest **ef715f75**.
Runtime equals physically exercised 64c61bac; only README/recovery/publication
documentation differs. Complete/sealed/catalog/source/history/art/secret gates,
18 offline older installers and all four exact main/tag CI jobs pass. Every
CI payload and downloaded draft/public asset matches. Anonymous native channels
select preview beta.2/stable 1.1.0; 99 prior releases/173 remote tag refs and
maintenance branches are unchanged. Seventeen actual older installers also pass
anonymous public-HTTPS discovery/install/restart/rollback/recovery in temporary
local installations, including stable 1.1 and public beta.1.
No device/server operation, X-Ray installation or AI request in this release
workflow. Physical wake/input remains a documented gap. This later receipt
is docs-only and cannot rebuild or replace the frozen tag/assets. Full receipts
and evidence paths are in OTA/TESTING.

## 2026-11-10 — authorized physical QA and conditional beta.2

Later user request "Pusha betan", after the recovery/remaining-wake-test report,
authorizes a beta.2 prerelease with that disclosed device gap. All software,
package, history/art/secrets, exact CI, draft/public and older-installer gates
remain. No new upstream import or device/server action. Final frozen/public
receipts follow after actual verification, not before.

No upstream import. User requests ADB tests and push/new beta only if successful.
Fresh isolated fixture tests verify native reader entry/tools/settings/provider
navigation and ongoing-book switching; details and limits are in TESTING.
The actual short Android surface exposes scrollbar reservation rounding and
retained pre-rotation density. Host-only fix a762aa87 uses native
getScrollbarWidth() in both sheets; regressions exercise both causes. Components,
pins, artwork/bootstrap/API1 and installed paths remain unchanged.

Prepare 1.2.0-beta.2 with README/feature-guide updates and preview/draft channel
regression. No public release has occurred at this preparation stage. Corrected
sealed-device retests, temporary-preference restoration, complete local/sealed
gates, old installers, history/art/secrets, exact CI and draft/public checks are
required. Never replace public beta.1 bytes or promote stable/latest 1.1.0.

Frozen **0e2ed636 / 64c61bac** passes complete/sealed/native gates, exact
package/source/art/pin/bootstrap/history/secret audits and eighteen actual older
offline installers. Corrected on-device compact scroll/config and updater UI
fixtures pass. Wireless ADB loses its port during the remaining wake work;
physical post-wake input/restoration are not accepted. Publication is withheld.
Latest TESTING/PROJECT_CONTEXT checkpoint describes the still-active temporary
settings/guard and fresh-session-only recovery. This later receipt is docs only
and does not rebuild/change the frozen private ZIP or public beta.1 assets.

Recovery after reconnect is now complete and documented in TESTING: five
original files byte-exact, 193 non-fixture book rows/25,875 page-stat rows
unchanged without DB rollback, QA guard outside autoload, no queued diagnostic
command, physical resolution restored. All 2,000 retained accepted-slot hashes
pass; b0dffacc is atomically selected while closed, 64c61bac retained as previous,
pending confirmation at next normal startup. No code slots deleted, no app
restart after restoring real preferences. Remaining post-wake physical-input
acceptance requires a stable connection; publication remains withheld. This is
another local documentation-only receipt, not an upstream import or release.

## 2026-11-10 — default bottom entry with native reading-settings escape

User explicitly requests **default on**, with a disable switch, rather than
the earlier suggested default-off compromise. This deliberately amends C10's
optional-only entry policy, not native reading settings or menu internals.
Parent **d30bb4c5**, same `feature/reader-bottom-panel-20261110` branch. No
upstream/component import, pin/watch, version, device or server operation.

`orbitui_reader_bottom_panel` is on unless explicitly false, with no default
write. Two per-reader-instance gesture wrappers respect the original zones,
tap/swipe activation and north-only pan/swipe. Off takes effect immediately
through the captured callable native handlers. The actual onShowConfigMenu
is never wrapped: direct native keyboard/Dispatcher actions and the added
Reading settings… row below Go to page still open the original config dialog.
Hinting/selection/pan lifecycle, modal/asleep/parked/replaced reader guards,
fallback and raw/inherited/later-wrapper teardown ownership are explicit.
Only host paths change; no new installed file or identity.

New routing unit and optional whole-native ReaderConfig coverage accompany
updated reader/controller, entrypoint, layout and settings tests. Native sheet
geometry/event replay includes the new Reading settings row. Exact final gates,
private package hashes and physical-device limits are in TESTING. No X-Ray
installation, push, release or public OTA change is authorized/performed here.

Frozen **e96e6abf** passes both complete Lua/LuaJIT gates (127 roots, 583
Bookshelf/zero failures, 13 SimpleUI; existing skips only), both sealed-root
repeats, fourteen whole-native-config cases per interpreter and native sheet
raster/event replay. Private package **15a4c642**, 9,784,560 bytes, passes ZIP/
manifest/source-projection/path/size audits, with the same 2,000 API1 files,
untouched bootstrap/pins/VERSION and public dist **25f988ce**. All 163 outgoing
blobs through frozen source pass the held-art audit. Physical acceptance remains
open. This receipt is documentation-only; exact hashes/boundaries are in TESTING.

## 2026-11-10 — reader bottom sheet and optional native X-Ray handoff

Local implementation, not an upstream import. User approves the bottom-panel
prototype and both providers, X-Ray-first Automatic, explicit provider/Hide
choice and **no X-Ray installation on Bigme**. Branch
`feature/reader-bottom-panel-20261110`, parent **f2d21383**. All code stays in
existing host paths; no component code or pin/watch/artwork changes.
Native sheet rendering adds bounded metadata/position/chapters, black selected
tabs, tool tiles, four rich recent-book rows per page, cached-only borrowed
covers and the same native file-manager route as ReaderMenu. The bounded lazy
controller, modal/reader/file/navigation/confirmation guards, native opener,
progress/profile/return/sync ownership are retained. No scan during paging.

`orbitui_reader_ai` is an explicit global choice, lazily read with Automatic
default and refreshed radio feedback. Probe only active live reader instances;
never install/enable/require third-party code. Forced missing disables rather
than selecting another plugin. X-Ray's showFullXRayMenu is reviewed at
**0d8865a8185aaa74d649951f8f80090d01431529**; KOAssistant **0.24.1 / c014efe9**
uses its native showCacheActionPopup after checking the action remains an
enabled cache_as_xray action. OrbitUI initiates no generation on navigation;
native UI owns scope, viewing, spoiler policy and explicit AI requests/cost.
No source/assets from Aleph or either provider are imported into the runtime.

Two new root suites cover eight provider-policy and six sheet cases; settings
navigation adds one radio/discovery regression. Existing reader-controller
regressions remain. Private original-method and native raster/input supplements
live under `test-results/reader-bottom-panel-20261110/`; boundaries and final
gate receipts are recorded in TESTING. No device test/install, push, publication,
server or version change. Existing unpublished updater work is retained, and
this private candidate must not replace public same-labelled beta assets.

Frozen **4457d52a** passes both complete Lua/LuaJIT gates (126 root suites,
583 Bookshelf/zero failures, 13 SimpleUI; existing skips only), both sealed-root
repeats and minimum/current native supplements. Private ZIP **94143f86**,
9,779,636 bytes, passes all runtime/path/manifest/source-projection checks;
same 2,000 API1 files and public dist **25f988ce** unchanged. All 146 outgoing
blobs through frozen source pass the held-art audit. This later receipt is
documentation-only; exact boundaries and hashes are recorded in TESTING.

## 2026-11-10 — independent local updater panel, no upstream import

User approves the BookOrbit-inspired visual prototype and implementation,
including its appearance. Branch `feature/update-panel-20261110` starts at
**f906773fa**; source freezes at **4a7b8d08** after implementation **36fad29e**
and a native-dispatch correction. Idea reference BookOrbit main **022f9d10**
is not a source/assets/dependency import or a changed provenance/watch pin.

The existing host updater path gains a lazy native panel: installed/new version
comparison, expandable bounded plain notes, grayscale rounded framing, outlined
secondary/dark primary pills, progress, verification, cancellation, retry and
explicit restart. Short screens scroll the body, not the actions. One bounded
backdrop is owned/freed. Optional per-job atomic numeric status files throttle
progress to five-percent/256-KiB changes; no credentials/URLs/body in that IPC.
Native Trapper retains worker termination/reaping and quiet resend ownership.
Activation stays in the parent after verification, canceled/closed/stale job
guards and a fresh active-slot check. Existing TLS/hash/archive/inventory/
bootstrap/rollback and settings authority are not replaced by progress UI.

Two new root suites cover 20 cases, plus HTTP callback and native Trapper
coverage. Actual native software raster/event replay caught the modal range
nesting mismatch and confirmed real primary/Cancel/Later dispatch across five
screen geometries. It does not certify physical e-ink/night/RGB, wake/rotation,
XText or actual network OTA on Bigme. TESTING records both passing final full suites,
sealed 124-root repeats and exact package/native installer/audit receipts.
Private package **1ce98317**, 9,767,127 bytes, retains the exact 2,000 API1 path
set, original bootstrap and pinned modules. Same-labelled public **25f988ce**
must not be replaced by this private beta.1 build. No device, server, version,
push, tag or release operation occurred. Prior accepted b0dffacc stays on Bigme.

## 2026-11-10 — Bigme device verification, local heading/Next corrections

User authorizes testing five local Aleph-inspired features and optimizations
on their Bigme, with isolated books, temporary sync pause and restoration. They
approve keeping a passing test candidate. A requested safe USB pause first
restores public 25f988ce and settings; after returning, a new closed-app wireless
backup supersedes morning preferences. They explicitly approve correcting and
retesting the two findings, with no push/publication.

Local commits **73c7fc03**, **db18494e**, **28115129** bound native modal title
paint, defer Next work until uncovered paint, carry its lease across native
same-turn free-before-build only for identical ownership/navigation/page, and
isolate previews from live preparation. The intermediate initial paint-only
fix did not solve the device pause: tracing found native ScreenEngine's
post-open correction frees/rebuilds the loading card. This is addressed and
retested, not suppressed by a test-only liveness bypass. Source changes are
limited to one adapter, one native header method and regression stubs/tests.

Frozen **28115129a7f01ee65392d8aab57d94ccc2ec15f3**, private ZIP **b0dffacc**,
9,754,829 bytes, manifest **15f54a8c**, passes both full scripts, all 122 roots
with sealed root configured, retained minimum/current native supplements,
43 catalogs, exact source/path/API1/held-art/history and redacted-secret gates.
Full counts/package hash and device limitations are in TESTING. Bootstrap,
VERSION/public dist **25f988ce**, upstream/watch pins and server stay fixed.

Device retests verify clipped heading/native similarity tabs, original-series
exclusion/grouping, mounted Next initial/long-press refresh/reader return,
persistent page/text/image references/native thumbnail without page movement,
explicit jump, native reader tools and actual Also reading fixture switch.
Forecast reaches ready on explicit retry after a safe changed-data result;
short sleep/wake recovers Home. No real book was opened through ReaderUI.
Controlled warm native query median is 0.987 vs 9.897 ms, sorts 0 vs 238, same
237 series. A/B/A software first-paint data do not prove faster whole Manga
or Library opening; cold cache/IO dominates. No physical e-ink/RSS/long-night
or optional sync compatibility claim.

Per the user's conditional preference, final b0dffacc remains active/healthy,
public 25f988ce retained as previous. All four fresh-session preferences/history
restore hashes match; temporary test profile/layout/plugin disables are gone.
Closed DB comparison proves all 193 non-fixture books/25,874 page rows unchanged
without rolling back the reading DB. Test EPUBs/sidecars/pin snapshots and
test-only stats remain isolated. KOReader is closed, the diagnostic patch is
outside autoload, no boot marker. Private evidence/backups (credentials) stay
ignored under `test-results/bigme-aleph-20261110/wireless-resume/`. No upstream
merge, push, version/tag/release/OTA or server operation performed. This receipt
updates documentation only, not frozen candidate bytes.

## 2026-11-10 — local prepared series orders and browse sort reuse

User approves the performance review's recommended first stage. Branch
`performance/series-order-20261110` starts at **3dce4cc54**, preserving the five
unpublished Aleph-inspired stages and the user-requested durable review notes.
Aleph **73b0d178** supplied a cache-lifetime idea only; no source, assets,
dependency or source/watch pin imported. No merge/push/release, installation,
server operation or new setting is authorized or performed.

Independent `core/orbitui_shelf_sort` service retains at most four prepared
orders/8,192 aggregate member slots/1,024 shapes, thirty seconds absolute age.
Require immutable native light group identity, exact filtered input sequence,
priority, repository data generation and native collation signature; weak
source-array token, separate caller key records, no covers or
hydrated books. Unknown/dynamic sorts and missing identity use the old path;
failed work is never cached. The sole component change adds its group-array
identity as an optional third argument to the existing host sort hook. Native
filters, participation/degradation, pagination, hydration and standalone output
stay native. C04 documents this seam and its limits.

Shared Query can report proven explicit native flat ordering after flattening
only where the native source registry confirms no external owner. Browse keeps
that order through a local status filter; bookcase alphabetical mode can defer
the otherwise redundant flat producer sort to its final block sort. Registered/
unknown/legacy/group sources, path-only record replacement and lazy date keys
keep their required final sorts. No list/result/reading-state cache is added.

Focused tests: 24 shelf-sort and 10 library-performance cases in Lua/LuaJIT,
including the whole native repository with primitive filesystem/BIM services
stubbed. A synthetic 235-series/3,341-volume case counts 236 initial sorts and
zero on both warm reads. Native flat browsing sorts once cold and zero warm;
scope, metadata/progress/group invalidation, ownership, collation, bounds, TTL,
failures and dynamic fallbacks are covered. These are work counts, not measured
Bigme latency/RSS. Full/sealed/native/source/path/art/secret receipts follow in
TESTING. VERSION/public dist, bootstrap, stable/preview, pins, artwork, device,
server and watch state stay unchanged. Tag/dashboard/no-change redraw ideas
remain separate backlog; incremental previous-search-result filtering is still
deferred at the user's earlier request.

Final review caught an overly broad initial guard: Store.generation changes
four times per native `_persistNavState` page save, defeating the cache on real
page flips. Final identity uses actual sort priority, native key signature,
native shape/filtered-sequence identity and data generation instead. A whole
native repository + real `_persistNavState` regression checks warm reuse across
all four deferred cursor/page saves, while collation/metadata/progress edits
still retire the relevant keys. No navigation persistence or user setting is
suppressed to achieve the reuse.

Frozen **771119c5** (initial 831e81e1 plus cursor-save correction) passes both
complete scripts: 134 Python/four existing source-art skips, 1,237 syntax,
121 roots, 583 Bookshelf suites/zero failures/three usual SQLite exclusions,
13 SimpleUI files and 43 catalogs. The 121-root matrix with sealed root
configured and retained minimum/current panel/pins/forecast, real SQLite index/
series and native EPUB-input supplements pass in their supported interpreters.
Private ZIP **064053a4**, 9,753,270 bytes, manifest **d86239ae**, exact source,
unchanged 2,000 API1 paths/33 helpers/412 identities. Eight intended installed
paths and two excluded tests change; held-art/history/redacted-secret checks
pass. Public dist stays **25f988ce**. A parallel Python artwork-builder fixture
collision is retained in the evidence; nonoverlapping rerun passes with no
exclusion or artwork/code change. Receipt is docs only; no push/publication,
device/server/watch action or physical speed/acceptance claim.

## 2026-11-10 — finish forecast (Aleph-list point 5)

User asks for the next point after the local compact reader panel. Branch
`feature/finish-forecast-20261110` starts at **979f19009**, retaining all four
unpublished stages. Aleph **89419f6f** remains an idea reference only: README
lists Finish forecast; no implementation/assets/dependency or source pin import.
All five selected ideas are now implemented locally, not automatically released.

Independent optional default-OFF Home module/dashboard choice in the existing
home-shelves adapter and dashboard model, with no new installed path at API1's
cap. Follow one current/recent book; defer local nonrepairing sidecar and private
RO statistics reads until a real visible card has rendered. No shared DB opener
(it creates an index), schema, status/statistics/history writer, file/cover/
document/library walk, network or account. Existing native context preparation
retains ownership. C10 records ten matching-pagination pages/five capped minutes,
three active days, fourteen complete calendar days including inactive ones,
two-minute page cap, no today/cross-book default pace, native time-index query
and 4,097-row sentinel, unknown/error/sync/pagination/long-horizon feedback.
Native page_stat's rescaling view is deliberately not queried; mismatched
pagination cannot contaminate page speed. DST-safe calendar dates are estimates,
never deadlines or completion/status changes.

Native schemas/read-only/query-plan tests supplement the bounded pure model,
SV/EN module/lease/cache/lifecycle/error tests. Results stay in eight memory
slots/five minutes with day/source/DB/WAL/native-event invalidation. No startup/
picker query, preview ownership theft, stale dequeued work, double font scaling
or hidden automatic retry. Only native component/menu/input/sync owners remain.
TESTING records exact test boundaries and physical gates. Frozen/full/sealed/
source/art/secret receipt follows. Stable/public preview/dist, VERSION, pins,
components/art/bootstrap, maintenance and device/server/watch state stay fixed;
no push, tag, release, installation or physical acceptance is implied.

Frozen **84100440** includes the native SUI menu correction: explicit refresh
waits while covered, and the mounted card enqueues once on visible paint,
preserving native paint arguments/results without doing SQL there or closing
another window. Both final full scripts pass: 134 Python/four usual skips,
1,237 syntax, 121 roots, 583 Bookshelf/zero failures/three usual SQLite
exclusions and 13 SimpleUI files. All 121 sealed roots pass in both interpreters;
forecast 22 ordinary/24 real-SQLite/native-schema cases, retained panel/pins
25/29 and SQLite/metadata/input 10/29/55 supplements pass, with 43 catalogs
and no new exclusion. Private ZIP **ef9e73db**, 9,745,585 bytes, manifest
**d58f1ca0**, same API1/exact 2,000 paths and 33/412 counts. Exact source/nine
intended installed paths/held-art/history/redacted-secret checks pass. Public
dist remains **25f988ce**. This receipt updates docs only, not frozen bytes.
All five local features remain unpublished and physical Bigme gates remain.

## 2026-11-10 — compact reader panel (Aleph-list point 4)

User approves the next described point: optional native reader tools, Also
reading and access to pinned references. Branch `feature/reader-panel-20261110`
starts at **7c6a6fc0**, preserving all three local unpublished stages. Aleph
**89419f6f** is an idea reference only; no source/assets imported or pin/watch
advanced. The remaining finish-forecast idea is not implemented/authorized.

Extend the existing book-panel adapter lazily rather than adding an installed
path at the API1 cap. Reader-only Tools menu/Dispatcher action opens native
ButtonDialog tabs; native TOC/bookmarks/search/info/go-to and the owned drawer
retain their own UI. HandlerSandbox callable tables are respected. Explicit
Also reading reads bounded native sidecars/custom titles with the nonrepairing
light reader, not DocSettings:open. Four records/8 ms budget per yielding tick,
200-history input cap/twelve unfinished local results, missing/error/pause
feedback and explicit retry; no whole-library scan, cover/document opening,
reading-data writer, network or startup work. C10 records the limits/guards.

Explicit book switching calls native ReaderUI:showReader, not the Home-oriented
ScreenEngine opener: preserve return origin, profiles and native save/sync.
Revalidate live owner/window/history/file/status; keep ask-before-open and
native ConfirmBox's OK-before-close ownership. Stale jobs/windows/confirms
cannot retire/open replacements. Foreign-modal preparation pauses in place;
close/reflow/sleep/rotation/navigation retire without auto-reopen. Independent
host cleanup failure protection preserves existing component/reference events.

Focused native min/current handler/dialog/light-reader checks and remaining
physical limits are in TESTING. Full frozen/sealed/source/path/art/secret
verification receipt follows. Stable 1.1/public beta.1, VERSION, source pins,
components/art/bootstrap, maintenance and public dist stay untouched. No push,
release, installation, server operation or new physical acceptance is implied.

Frozen **a5172c48** passes both full scripts (134 Python/four usual skips,
1,236 syntax, 120 roots, 583 Bookshelf/zero failures/three usual exclusions,
13 SimpleUI), 43 catalogs and all 120 sealed roots in Lua/LuaJIT. Focused
panel 21 ordinary/25 min/current native cases, retained reference 29 and real
SQLite/index/series/native-input 10/29/55 supplements pass, with no new
exclusion. Private ZIP **c59d6995**, 9,733,861 bytes, manifest **402393c3**,
same API1/exact 2,000 paths and 33/412 counts. Exact source/nine intended
installed paths/held-art/history/redacted-secret checks pass. Public dist is
unchanged **25f988ce**. This receipt changes docs only, not frozen bytes.
All four local features remain unpublished and physical Bigme gates remain.

## 2026-11-10 — reader reference drawer (Aleph-list point 3)

User requests the next point after the two completed local stages. New branch
`feature/reader-pin-drawer-20261110` starts at **3b4fcf22**. Aleph **89419f6f**
remains an idea reference only: no code/assets/dependency imported. Native
KOReader minimum/current sources reviewed for highlight extension, thumbnail
requests/cancellation, xpointer/paging, image viewer and buffer ownership.
Minimum lacks the newer native pinned-page feature; OrbitUI therefore never
writes native pinned_page at either baseline. All existing pin/bookmark/header
and sync owners remain. This is not an upstream import or pin/watch advance.

The explicit reader-only menu/gesture drawer previews pinned pages, text and
bounded local static EPUB image copies. No automatic badge/header insertion,
network, scan, hidden ReaderUI or live-position preview round trip. Only Go
to page invokes normal native link/back/jump. Existing adapter is extended
lazily to avoid a new installed path at the API1 cap. C10 records the per-book
12-reference namespace, 4096-byte UTF-8 excerpts, protected/validated snapshot
slots, 4MP decode/1024px/2MiB limits, native persistence/backup boundaries,
stale callback and window/buffer/wrapper retirement. Reference removal confirms
and updates immediately without touching a bookmark. Native default image
scaling frees the input; explicit false avoids duplicate frees.

Focused/root/native/full/package audits and remaining physical gaps are in
TESTING. No push, merge, public version/tag/release/OTA replacement, actual
device/server installation or watch change. Stable 1.1/public beta.1 and
maintenance branches stay unchanged; all three Aleph-inspired features remain
local and unpublished. Verification receipt follows the frozen candidate.

Frozen **7b16e5d9** includes per-arm callback tokens and replacement drawer/
list/confirmation ownership, so dequeued old timers/controls cannot capture,
close or unlink a replacement. Both full final scripts, 43 catalogs, all 119
sealed roots in both interpreters, 26 ordinary/29 whole-module native reference
cases at minimum/current and retained 10/29/55 native supplements pass. No
new exclusion; 134 Python/four usual skips, 1,235 syntax, 583 Bookshelf/zero
failures/three usual SQLite exclusions, 13 SimpleUI files. Private ZIP
**b8b5c245**, 9,725,063 bytes, manifest **a62883ca**, same API1/exact 2,000 paths
and 33/412 module counts. Exact byte projection/nine changed installed paths,
outgoing held-art and redacted-secret audits pass. Public dist stays
**25f988ce**. This receipt updates docs only, not frozen package bytes; no
publication or installation and no physical acceptance are implied.

## 2026-11-10 — Next in series Home card (Aleph-list point 2)

User requests the next list item after the local tag recommendation feature.
Branch `feature/next-series-home-20261110` starts at **9f2cc4af**; point 1 is
preserved. Reference remains Aleph **89419f6f**, whose README lists Up next in
series among local Home widgets. No Aleph code/assets/dependency are imported.
OrbitUI uses its own Home registry/grid/dashboard adapters and actual native
Bookshelf selection, with optional prepared-record/checkpoint/identity seams.
This is a local feature adaptation, not a source-pin/import/watch advance.

The lazy default-OFF module/card uses safe per-screen library choice and no
automatic placements. Cooperative native prewarm, bounded RO metadata and
yielding progress preparation keep whole-library work off initial rendering.
Preserve stock shelf calls, normal book opener/hold, decimals, current/next
selection and author/profile separation. C10 records finite memory, full scan
before the 400-series output limit, missing metadata/error/empty distinctions,
source/page/lifecycle/generation guards, stale callback isolation and screen
release. SV/EN and focused 3,341-volume/503-series/CBZ/PDF tests accompany it.
No new reading-state index or network writer; native disposable progress/facts
caches remain native. Tests/package receipts and physical gaps are in TESTING.
No merge, push, version/release/OTA replacement, device/server operation or
inspiration-watch change is authorized or performed. Both local features remain
unpublished; public beta.1/stable 1.1 and maintenance branches are untouched.

Frozen **246275a9** adds the existing native fixed-size clip/bounded TextBox
for empty/loading/error cards, so narrow modules cannot paint over the next
row/dock. Both complete scripts, 43 catalogs, all 118 sealed roots in Lua/
LuaJIT, Next's 16 cases, native 10/29/55 supplements and the stock 280-case
repository suite pass, with no new exclusion. Private ZIP **ad515ecb**,
9,712,384 bytes, manifest **a71cfe66**, API1/exact 2,000 paths and same 33/412
helpers/identities. Exact byte projection/nine changed installed paths and
held-art/source/history/redacted-secret gates pass. Public dist remains
**25f988ce**. Receipt changes docs only; physical Bigme layout/lifecycle/timings
remain pending, and no publication/install is implied.

## 2026-11-10 — independent local tag recommendations (not an import)

User approves point 1 from the Aleph inspiration review: similar local books
and series. Branch `feature/local-similar-books-20261110` starts at 2bfe9bee.
Idea reference: [Aleph at 89419f6f](https://github.com/lara-2-ko/aleph.koplugin/tree/89419f6fdb14d160d5139069cc5af3783fe01bca),
whose reviewed similarity flow counts common genres and excludes its current
series. No Aleph source/assets/dependency are copied/imported. OrbitUI instead
implements exact embedded-tag similarity using its existing derived cache and
native tag/series panel ownership. This is not an upstream-baseline advance or
an inspiration-watch activation.

C10 records 200-tag/128-path scoring, source-only explicit archive reads,
cache-only candidates, rank-before-cap, MAX-not-sum series scores, own-series
exclusion across profiles, safe cached-metadata selection, missing coverage,
native lifecycle/SV/EN and no new reading-data/network owner. Tags navigation
remains a shelf preview, never automatic reader opening; Continue reading and
Home layouts stay unchanged. Tests/evidence and physical gaps are in TESTING.
Only existing runtime files, tests and documentation change. The 33 embedded
helpers/412 module identities and API1 runtime path budget remain unchanged;
frozen package verification is required. VERSION, public dist, source pins,
components, artwork/fonts/languages and stable/maintenance/public preview
assets remain untouched. No push/tag/release/device/server operation authorized
or performed in this step.

Frozen implementation **ee3d5cf5** passes both complete Lua/LuaJIT scripts,
43 catalogs and all 117 sealed roots in both interpreters. Native SQLite
index/series/EPUB-input supplements pass 10/29/55. Private development ZIP
**88192bab**, 9,703,716 bytes, manifest **6e755bc2**, API1/exact 2,000 paths;
all bytes and ten changed installed paths match the exact source projection.
No new test exclusion. Source/pins/art/history and redacted Gitleaks pass;
public dist remains **25f988ce**. Receipt changes docs only, not the frozen
artifact. Actual Bigme presentation/timings, real manga coverage and lifecycle
acceptance remain pending; no publication or physical installation is implied.

## 2026-11-09 — 1.2.0-beta.1 release freeze

**Published 06:01:52 UTC**, release **438785778**, source/tag **93d879bf /
v1.2.0-beta.1**, ZIP **25f988ce** / 9,695,479 bytes, manifest **4ff774d9**,
API1/exact 2,000 paths. Both complete frozen scripts/43 catalogs and sealed/
native matrices pass; separate real SQLite suites pass. Exact main/tag CI
**42570125844 / 42570125824** and all four payloads match. Seventeen real older
installers pass offline; sixteen pass anonymous public-HTTPS discovery/upgrade/
restart/rollback/recovery, including stable 1.1, after transient GitHub 504s
clear. Source/history/held-art/secrets and exact draft/public bytes/channels
pass. All 98 old releases/171 tag refs, stable/latest 1.1.0 and both maintenance
branches remain immutable. Runtime is ace1e222; the release's package assertion
also changes 28 → 33 embedded helpers. No actual device/server/catalog operation;
new physical acceptance/timings remain pending. Full receipt in OTA.md. This
following documentation commit does not rebuild or replace frozen assets.

User-requested upstream beta after stable 1.1.0. Freeze ace1e222 runtime;
following changes are VERSION/README/release docs and channel regression only.
Repeat complete suites, sealed/native fixtures, real older installers and
source/history/art/secrets audits before main/tag push. Verify exact four CI
jobs/payloads and draft/public assets/channels; activate only a new prerelease.
Stable/latest 1.1, maintenance branches and all older releases remain immutable.
No device/server/catalog operation. Physical checks and measured Bigme timing
remain pending. Evidence upstream-20261109; receipts follow completed gates.

## 2026-11-09 — reviewed Bookshelf 6.4.1, separate 1.2 preview

After stable 1.1 publication and maintenance/1.1 preservation at 16cae997,
review master c014b133 → 3fe9702d74435ab94133b4beb3d0f1c28dfffb6f:
60 commits, 147 net files. SimpleUI main 4426601f remains current (3.0.3).
Unsquashed subtree import 68f2fcf3 preserves history; 16 conflicted files are
resolved by combining the host's profile/dock/caption/binding/series/ornament/
failure-recovery behavior with upstream changes, not whole-file ours/theirs.
Stable README refresh f53840db is merged separately by 6c623f96. Advance only
the Bookshelf pin; imported provenance, maintenance branches and stable assets
remain unchanged. Adaptations and tests are a separate following commit.

User-facing: sized-cover/shape reuse, lighter metadata and directory work,
visible-page/throttled extraction updates, incremental quiet-time collection,
retained light shelf lists, optional equal-height/same-sized books, spine text
scale, Plain/Spines series-box styles, opt-in series tiles in Covers/List,
Decades/date formatting, safe bounded wallpaper cropping and metadata/UI fixes.
These are upstream additions, not invented OrbitUI features or measured Bigme
speedups. Keep per-section choices, Classic/Minimal policies, cover proportions,
natural spines, count/MAL/title resource ownership and SimpleUI docking.

C01/C02/C04/C08 adaptations: five helpers use exact-source lazy embeds (33
total, 412 canonical identities), keeping API1's identical 2,000 installed
paths. Defer the new competing mtime/size bytecode searcher and destructive
navigation-key split in hosted mode; deferred reader-key writes also flush
through flushPending. Retained list/deal keys include section/root identity;
data generations retire stale lists. Decade sources/restoration are scoped.
New extraction/collector callbacks retire on stop/sleep/close, including late
callbacks. Host defers the new whole-page pixel/row cache and page build-ahead:
native count bounds are not colour-byte budgets and its painted region includes
the host dock. No toggle silently enables it. Thumbnail/list reuse still runs.

C05/C06/C07/C10/C11: no new sync writer, automatic device/server patch, Silverfish
save/placement change or BookOrbit/MAL/Hardcover ownership change. Profile book
size/styles persist independently; Minimal does not enable series tiles.
Plain fronts never decode hidden custom art; bindings retain host tint and
aggregate counts. C stdio cover writes retain atomic sibling rename, checked
writes/closes and old-file recovery; tests inject both Lua and C failures.
Keep publication-file scanning/folder deletion deferred; while scanning is
deferred, do not rewrite its reader version or discard cached no-date facts.
Keep bounded wallpaper output while adopting upstream source cropping. All new
control labels use SV/EN. Preserve every artwork/license/catalog and the held-art
exclusion. Native test fixtures follow reviewed API changes, with no new skips.

Tests/receipts and remaining physical font/touch/rotation/wake/night/large-library
gates are in TESTING. Evidence: test-results/upstream-20261109. Publication is
authorized as a new 1.2 beta, not a replacement of 1.1 or device acceptance.

## 2026-11-09 — stable 1.1 README presentation refresh

User explicitly requests a modestly promotional README that highlights OrbitUI's
own additions, not just the upstream foundations. Replace the accumulated beta
diary with a stable 1.1 landing page: connected Home/library, independent library
sections, Reading dashboard/plugin cards, offline tag/index/smart-chip and Series/
Volumes workflow, alphabet/word suggestions, optional BookOrbit cards/status/tags,
Silverfish companion, Android shortcuts, shelf/ornament/MAL/icon choices and OTA.
Keep original creators prominent and distinguish upstream foundations, optional
external plugins/patches, experimental status import and device-test limits.
Fix stale installation/app-store links and remove obsolete beta-status claims.
Refresh the feature guide's obsolete unreleased labels and document the companion.

Documentation only on a separate worktree based on 4a6cc814 while the 1.2 subtree
merge is unresolved. No runtime/version/pin/art/bootstrap/API1 change, no frozen
release ZIP/tag replacement, no maintenance branch movement. Local Markdown
target/anchor checks and whitespace audit precede the requested main push; the
1.2 branch will incorporate this documentation without replacing stable assets.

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

## 2026-11-08 — 1.1.0-beta.12 preview publication authorized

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

User requests a new beta after viewing the local composition schematic.
Branch release/1.1.0-beta.12-20261108 starts at fa670875; preserve ed456402
runtime. VERSION/README/release docs and preview/draft-selection regression only.
No additional upstream/component/pin/art/bootstrap/API1/data/device/server or
independent catalog operation. Stable/latest/maintenance1.0 and prior published
releases/tags/assets stay immutable; same 28/407 helpers/identities, 2,000 paths.
Both full suites/43 catalogs, frozen sealed/native sandbox/Font/Silverfish,
actual older installers including beta.11, history/art/secrets, exact four
main/tag CI payloads and draft/public bytes/channel checks precede activation.
Physical Bigme/full-plugin acceptance remains pending; schematic previews do
not certify actual text/taps/lifecycle. Evidence preview11-beta12-20261108;
TESTING/OTA contain matching publication receipts above.

## 2026-11-08 — local reading companion composition

Base fdaf02e1; branch fix/silverfish-card-composition-20261108. User requests
right-hand book cover and better use of the beta.11 card's space. Keep creature
full-height left, book cover right, and one centered text stack between them.
Shared name/stage and percentage/statistics rows, normal text contrast and
measured native title height eliminate fragmented columns/unused title lines.
Reuse the measured widget; safely free invalid provisional ones. Compact cards
omit secondary rows without miniature fonts. Name/creature opens Silverfish;
title/cover resumes KOReader. C10 records the deliberate composition change;
all save/progression/plugin ownership and Continue reading/placements remain.
No source/pin/component/art/bootstrap/API1/VERSION/public dist, new runtime path,
push/release/device/server change. Tests/private package and physical limits
are recorded in TESTING; evidence silverfish-composition-20261108. No physical
acceptance claim follows from service fixtures or schematic previews.

Verification: frozen **ed456402**, private ZIP **c34ba77c**, 9,633,509 bytes,
manifest **fbaaa2ad**, API1/exact 2,000 paths. Both complete scripts/43 catalogs
and all 116 sealed roots in Lua/LuaJIT pass. Native minimum/current sandbox/Font
fixtures pass 19 each in both interpreters; input/FFI/frozen Silverfish matrices
pass 24 dashboard / 20 companion / 18 placement cases each. Source/inventory/
held-art/redacted-secret audits pass. The native portrait-cover shape is kept;
no new original-image aspect policy. Public beta.11/dist stays **e204872e**.
No device/server action or publication. Following receipt changes docs only.

## 2026-11-08 — 1.1.0-beta.11 preview publication authorized

Published **2026-11-08 21:32:02 UTC**, release **438533738**, frozen source/tag
**d9b0f54e / v1.1.0-beta.11**, public ZIP **e204872e**, 9,630,353 bytes,
manifest **742cf005**, API1/exact 2,000 paths. Both full scripts/43 catalogs,
sealed/native sandbox/Font/Silverfish/menu/source/history/secrets pass. All four
main/tag CI jobs **42525307604 / 42525329181** pass; all four payloads match
every frozen file. Draft/public assets are exact. Fourteen actual old installers
pass offline; thirteen also pass anonymous public-HTTPS upgrade/restart/code
rollback/recovery, including beta.10, only in temporary installations. All 95
previous releases/165 old tag refs and stable/latest/maintenance1.0 unchanged;
public dist/preview is beta.11. No actual device/plugin install, server or
catalog operation; physical Bigme/full-plugin acceptance remains open. Following
receipt changes docs only.

User requests a new beta after the local fix report explicitly discloses
physical Bigme gaps. Branch release/1.1.0-beta.11-20261108 starts at 6c53fa2e.
Preserve a094bbe9 runtime; VERSION/README/release docs and preview/draft
regression only. No new upstream, component/pin/art/bootstrap/API1, settings,
device/server or catalog operation. Stable/latest/maintenance1.0 and all prior
published tags/assets remain immutable; 28/407 helpers/identities, 2,000 paths.
Both full suites/43 catalogs, frozen sealed/native sandbox/Font/Silverfish,
actual older installers including beta.10, history/artwork/secrets, exact main/
tag CI payloads and verified draft/public bytes/channels precede activation.
No physical Bigme/full-plugin acceptance is inferred. Evidence
test-results/preview11-beta11-20261108; TESTING/OTA receipts follow.

## 2026-11-08 — local beta.10 Silverfish card compatibility/layout fix

Base 2a2108ac; branch fix/silverfish-card-layout. User reports missing cat and
tiny text in the separate reading companion card. Frozen beta.10 reproduces
the unsupported fallback when KOReader's PluginLoader wraps onMostrarTraca
in its normal HandlerSandbox. Accept callable event objects without unwrapping
them; all version/state/species checks and the original event boundary stay.
Full-height cover/book layout, a companion-local header and density/width
typography replace height-driven miniaturization. Compact titles truncate;
tiny/reason allocations remain bounded. C10 is clarified; no other integration
ownership, layout/settings/save migration, Continue reading replacement,
component/upstream/source pin/art/bootstrap/API1/version/public-dist change.
Local fix only: no push/release/device/server action. Evidence and required
full/sealed/native receipts are in TESTING and
test-results/silverfish-card-layout-20261108. Headless native-code/service
fixtures and schematic inspection do not establish physical Bigme acceptance.

Verification: frozen **a094bbe9**, private ZIP **6cec9a44**, 9,628,809 bytes,
manifest **0b130f45**, unchanged API1/exact 2,000 paths. Both full scripts/43
catalogs pass; all 116 root files repeat from the final sealed payload in
Lua/LuaJIT. Minimum/current native sandbox + Font fixtures pass 16 each in
both interpreters; native input/FFI/frozen Silverfish matrices pass 24 dashboard,
17 companion and 18 placement cases each. Exact-source/inventory, new-blob
held-art and redacted-secret audits pass; public beta.10/dist stays 83157ee1.
No real device install or publication. The following receipt is docs only.

## 2026-11-08 — 1.1.0-beta.10 preview publication authorized

Published **2026-11-08 19:28:20 UTC**, release **438466180**, frozen source/tag
**65bad370**, public ZIP **83157ee1**, 9,625,340 bytes, manifest **d09ba311**,
API1/exact 2,000 paths. Both full scripts/43 catalogs, sealed/native/menu/
frozen Silverfish/source/history/secrets pass. All four main/tag CI jobs
**42514809970 / 42514810638** pass; all four payloads match every frozen file.
Downloaded draft/public assets match exactly. Thirteen actual older installers
pass offline; twelve also pass anonymous public-HTTPS upgrade/restart/rollback/
recovery, including beta.9, only in isolated temporary installations.
All 94 older releases/assets and 163 prior tag refs, stable/latest1.0 and
maintenance1.0 unchanged. Public dist/preview is beta.10. Public-HTTPS upgrade
results are recorded in TESTING. No real device/plugin install, server or
independent catalog operation. Physical/full-plugin acceptance remains open;
this following receipt changes docs only.

User requests the next beta after local dashboard feedback and optional
Silverfish implementation/verification reports explicitly disclose physical
Bigme gaps. Branch release/1.1.0-beta.10-20261108 starts at 8b40cb29. Preserve
runtime d971b338; VERSION/README/release docs and preview/draft-selection
regression only. No new upstream/component/pin/art/bootstrap/API1/data/server/
device change, automatic duplicate cleanup or independent catalog publication.
28 helpers/407 identities/2,000 installed paths; beta.9's pure drill-rekey path
is offset by the new card adapter. Existing layouts/duplicates/reading data
remain; low-level independent placement is preserved. Stable/latest1.0 and
maintenance1.0 plus all previous tags/releases/assets are immutable.

Full Lua/LuaJIT/43 catalogs, frozen sealed/native/menu/frozen Silverfish,
actual older installers including beta.9, exact source/history/artwork/secrets,
main/tag CI payload identity and draft/public byte/channel verification must
precede activation. No physical Bigme/full-plugin or live-server acceptance
is inferred; no actual installation. Evidence preview11-beta10-20261108;
TESTING/OTA receipts follow after publication.

## 2026-11-08 — local dashboard card feedback and removal fix

User's Bigme report/photo: source selection saves silently, repeated taps
create many identical placements, Remove leaves its old controls visible
and BookOrbit cards are labelled Unavailable. Branch
fix/dashboard-card-feedback-20261108 starts at cd8c862b and preserves the
previously approved local Silverfish addition. No upstream import, public
push/release, device/server operation or automatic data/layout cleanup.

Own adapter-only picker feedback and checked source membership. Guard repeated
picker selection by account/section/id within the current prefix, including
renames and hidden cards; do not delete existing duplicates or change the
low-level independent-placement/source-reassignment model. Success messages
follow a successful save; failed/full/future layouts get a failure message,
without exposing raw errors. Native network confirmation remains in place.

Remove is one explicit action, deletes only its exact id/hidden/order entry,
notifies and pops the nested card editor to its rebuilt parent list. A direct
card editor rebuilds as Cards and content instead of leaving the window.
Missing entries have no active controls, stale parent rows are safe/disabled,
and a successful old remove cannot delete a new placement reusing the same id.
Menu building/radio inference/back alone never remove anything. Keep original
deferred Home refresh ownership. Native build/display tests exposed that a
general navigation-stop guard would wrongly block edits in child Display
menus; restrict that guard to Remove and retain the existing child actions.

BookOrbit built-in row cards no longer go through optional plugin registry
resolution to derive availability. Read their passive snapshot; empty but
healthy sources and usable offline caches are not Unavailable. Real failures
without cached results retain the warning. No network/provider render on
picker selection or menu paint, no books/plugin saves/sync/server writes.
Twenty SV/EN native menu/navigation cases (presentation/service fixtures)
extend the existing regression suite. TESTING records final verification and
physical limits. Components/pins/assets/bootstrap/VERSION/public beta.9 dist
and 28 helpers/407 identities/2,000 API1 paths remain unchanged.

Verification: frozen **d971b3380f3d1121275f171348dc8b051f021262**; private
ZIP **8de318f3**, 9,622,807 bytes / 28,503,866 expanded, manifest **90068e27**,
exact 2,000 installed paths. Both complete scripts/43 catalogs and all 116
sealed root files pass in Lua/LuaJIT, including all 20 menu cases. Both
minimum/current native input/FFI supplements pass 15 reading-card / 24
dashboard / 18 placement cases. Projected source/inventory/new-blob held-art/
redacted-secret checks pass. Protected components/pins/assets/bootstrap/
VERSION/public beta.9 dist bytes are unchanged (**d171ea5f** public ZIP).
No push/tag/release, actual user-layout cleanup, device or server action.
Physical Bigme feedback/touch/navigation acceptance remains pending. This
following receipt changes docs only.

## 2026-11-08 — local Currently reading + Silverfish card

User approves a separate additional choice, explicitly not replacing Continue
reading. Base eb35fbad; branch feature/silverfish-reading-card-20261108.
Adapter-owned opt-in SimpleUI registry entry orbitui_reading_silverfish shares
the existing native/dashboard picker and kind-qualified placement schema.
No automatic add/migration, component source/pin import, push/publication,
actual device operation or server work. The original hero/currently modules
and Silverfish's own card, save/settings and screensaver behavior are retained.

Own a Brood-inspired bounded card layout with KOReader's actual book cover,
title/author/progress/resume plus read-only active companion name/stage,
sprite and days/books/generation. Reuse already-loaded frozen public 2.0.0
state/species/drawing functions only; no plugin init, save I/O, progression,
global species switch, full-window capture, copied art or external file edit.
Companion taps open its existing UI. Guard exact version/API, state/instance/
species replacement, retired inputs, tiny geometry and sprite paint failures.
Missing/unsupported plugins explain why while leaving the book independent.
Use the existing visible-page minute owner and native cover poll. The latter
passes each module's private build context and preserves (all_done, changed),
including pending/absent covers and provider errors; no extra timer/scanner.

The pure canonical lib/bookshelf_drill_rekey source becomes an exact lazy
embed, offsetting the adapter within the unchanged API1/2,000-path cap:
28 embedded helpers, 407 module identities. Bootstrap, VERSION, component/
pin/artwork bytes and public beta.9/dist unchanged. Tests/limitations and
frozen private package receipt belong in TESTING. No physical Bigme or full
Silverfish certification is implied by boundary/native-renderer tests.

Verification: frozen **043b41ec985b59c7146207de8dfd9be6c1314fa3**, private
ZIP **a0bd23a9**, 9,618,765 bytes / 28,490,313 expanded, manifest **12201352**,
2,000 installed paths. Both full scripts/43 catalogs and all 116 sealed root
files in Lua/LuaJIT pass; minimum/current actual input/FFI supplements pass
15 reading-card / 24 dashboard / 18 placement cases each. Projected committed
source/inventory/new-blob held-art/redacted-secret audits pass. Protected
component/pin/artwork/bootstrap/VERSION/public dist bytes are unchanged.
Public beta.9 ZIP remains **d171ea5f**. This following receipt is docs-only;
no physical, public distribution or server action, and no full-plugin approval.

## 2026-11-08 — 1.1.0-beta.9 preview publication authorized

Published **2026-11-08 16:54:56 UTC**, release **438380489**, frozen tag/source
**3632d18d**, public ZIP **d171ea5f**, 9,609,810 bytes, manifest **75df6d3d**.
Both full scripts/43 catalogs, frozen sealed/native/Silverfish public Home API,
exact-source/inventory/history/held-art/secrets checks pass. All four main/tag
CI jobs **42501824036 / 42501823791** pass; every file in all four payloads
matches. Draft/public assets match exactly. Twelve actual old installers pass
offline; eleven pass real anonymous public-HTTPS upgrade/restart/rollback/
recovery, including beta.8, only in isolated temporary folders. All 93 previous
release records/assets and 161 old tag refs remain unchanged, as do stable/
latest1.0 and maintenance1.0. Preview/dist is beta.9. No actual device/plugin
install, server operation or independent catalog publish. Physical Bigme/full
plugin acceptance remains pending. This following receipt changes docs only.

User requests a new beta after the local report discloses pending physical
Bigme acceptance. Branch release/1.1.0-beta.9-20261108 starts at cfebd307;
preserve runtime f60bcf98 and its tests. VERSION beta.9, release documentation
and preview/draft selection coverage only. No upstream merge, component/pin,
Silverfish archive/save, bootstrap/API1/assets/data or actual device/server
change. Existing edited placements are deliberately preserved, not migrated.
27/407 helpers/identities and 2,000 installed paths remain unchanged.

Both complete interpreters/43 catalogs, frozen sealed roots/native adapters/
exact Silverfish public Home methods, actual older public installers including
beta.8, source/history/held-art/secrets, exact main/tag CI and downloaded draft/
public bytes/channels must pass before activation. Prior tags/releases/assets
and stable/latest/maintenance1.0 stay immutable. No full-plugin or physical
Bigme acceptance is implied, and no independent catalog is published. Evidence
test-results/preview11-beta9-20261108; TESTING/OTA receipts follow.

## 2026-11-08 — local Silverfish default-placement fix

User's beta.8 photos show Silverfish painted over the dock, with Reading
dashboard and Silverfish as sibling Home modules. User approves routing new
Silverfish additions into the dashboard, or onto a new ordinary Home page if
there is insufficient room, without moving existing edited placements. Base
bbbc85d9; branch fix/silverfish-default-placement-20261108. No upstream/pin/
component import, public push/release, device operation or server work.

The official frozen Silverfish v2.0.0 public Home setter always appends its
native traca_cartao to page one. Its default-on registry descriptor can also
append itself through legacy module order. OrbitUI's existing module-store
adapter now hooks the canonical registry/layout APIs: only a new first-page
placement is routed, using stable module:simpleui:traca_cartao in the bounded
dashboard when available, otherwise a new page unless matching live portrait
geometry proves ordinary Home has room. Never build or scan to estimate size.
Inactive, future or full dashboards fail closed to an ordinary new page.
Existing native placements/moves, Custom Screens, card titles/hidden/size/order
and plugin state survive unchanged. New registrations are in-memory opt-in,
without persisting a preference or changing the plugin descriptor itself.

Wrap only the identified plugin instance's public Home toggle so its getter,
repeated add, off and restart recognize the dashboard card and do not duplicate
it. Use native layout methods directly, avoiding Silverfish's legacy fallback
writer after a modern save error; restore the staged OrbitUI card config if
native save throws. This is not a filesystem transaction for partial native
store failures. No full-plugin init, screensaver takeover, pet save access,
archive modification, global require replacement, setting reset or migration.
Bootstrap/API1, 27/407 helpers/identities, 2,000-path budget, VERSION and public
dist remain fixed. TESTING records verification and the pending Bigme gate.

Frozen runtime **f60bcf98**, private ZIP **dfec7d8a**, 9,607,453 bytes /
28,451,771 expanded, manifest **b7bfc82a**, exact 2,000 installed paths. Both
full scripts/43 catalogs and all 115 sealed root files in Lua/LuaJIT pass;
18-case frozen Silverfish public API and both 23-case native input/FFI dashboard
supplements pass. Exact projected source/inventory, unchanged bootstrap/
component/pins/assets/VERSION/public dist, held-art new-blob and redacted
secret checks pass. Only the two executable adapters differ from published
beta.8; remaining payload differences are documentation, including the prior
bbbc85d9 beta.8 OTA receipt. No push/release, real device/plugin install or
server operation. Physical/full-plugin gate remains open. This subsequent
verification receipt changes docs only, not the frozen runtime/package.

## 2026-11-08 — 1.1.0-beta.8 preview publication authorized

Published **2026-11-08 15:06:47 UTC**, release **438317954**, frozen tag/source
**564243a0**, public ZIP **fd4d58e1**, 9,601,664 bytes, manifest **0eff173b**.
Both complete scripts/43 catalogs, sealed roots/native menu and other native
supplements, exact source/history/artwork/secrets/API1/path-count gates pass.
All four main/tag CI jobs **42492684427 / 42492684728** succeed on that source;
every file in all four payloads matches. Draft/public downloaded assets match.
Eleven actual older installers pass offline; ten pass anonymous public-HTTPS
upgrade/restart/rollback/recovery, including beta.7, in isolated temporary
folders. All 92 old release records/assets and 159 old tag refs remain unchanged.
Preview/dist is beta.8; stable/latest1.0 and maintenance1.0 remain unchanged.
No real device/plugin installation or BookOrbit-server operation. Physical
Bigme retesting remains pending. This following receipt changes docs only.

User requests push/new beta after the local regression-fix report and
crash(9).log confirmation of the exact numeric-translator call at module-store
line 98 on beta.7. That log contains no separate fatal shelf-picker traceback;
cached-source direct taps are reproduced by native menu tests. Release branch
starts at d76326f7; preserve executable eab9256f and its tests. VERSION beta.8,
SV/EN release notes and preview/draft selection coverage only; no new upstream,
component/pin/art/bootstrap/API1/cache/data/sync-owner or server/device change.

Full Lua/LuaJIT, 43 catalogs, frozen sealed/native/menu regressions, real older
public installers including beta.7, source/history/held-art/secrets, exact
main/tag CI and downloaded draft/public assets/channels must pass before
publication. Prior tags/releases/assets and stable/latest/maintenance1.0 remain
immutable; 27/407 helpers/identities, 2,000 paths. No actual device/plugin install
or server operation. Physical Bigme retesting remains outstanding. Evidence
test-results/preview11-beta8-20261108; TESTING/OTA receipts follow.

## 2026-11-08 — local beta.7 BookOrbit/module-library menu fix

Base c820a54b, branch fix/dashboard-catalog-menus-20261108, executable eab9256f.
User reports empty sources after successful refresh, a crash when reopening
the populated picker, and a blank module library. In two OrbitUI adapters,
three numeric loop indices named `_` shadowed the translator. Initial empty
sources work, but populated labels throw; native repaint catches the error
and leaves blank chrome, while direct submenu taps can throw uncaught. The
module library throws on its first bundled entry; the same bug affects the
row/carousel chooser. Rename those three indices only, retaining data/APIs.

New test_dashboard_catalog_menus loads complete native SimpleUI settings-window
and engine code, retaining real MenuTable/ListRow/input/navigation/repaint
error handling; only display/font/service boundaries and final frame attachment
are substituted. Eight SV/EN cases reproduce failures against the frozen public
beta.7 payload and pass with the fix. They assert visible rows, no builder
warnings, refresh/dismiss/back/reopen/selection, cached reopening without HTTP,
module details and persisted display choices. The existing store suite now
calls the real bundled adapter directly and requires protected shows to finish;
its cumulative verification assertion is corrected rather than swallowed.

Verification details and physical limits: TESTING; evidence
test-results/dashboard-catalog-menus-20261108. No upstream merge/pin/component,
cache/settings reset, installer/sync policy, asset/bootstrap/API1/version or
public dist change. Private candidate validation is not a release. No push,
device/plugin installation, server call/deployment or new physical acceptance.

## 2026-11-08 — 1.1.0-beta.7 preview publication authorized

Published **2026-11-08 14:21:06 UTC**, release **438291937**, frozen tag/source
**c9366f52**, public ZIP **c5befabd**, 9,597,006 bytes, manifest **eff14dab**.
Both full scripts/43 catalogs, final sealed/native/frozen BookOrbit/exact
Silverfish boundary, source/history/artwork/secret/API1/file-count gates pass.
All four main/tag CI jobs **42488973659 / 42488973545** succeed; all four
payloads match every frozen file. Draft/public downloaded bytes are exact.
Ten actual older installers pass offline, nine public-HTTPS paths also pass,
including beta.6. All 91 older releases/157 tag refs and stable/latest/
maintenance1.0 remain unchanged; public dist is beta.7. No device/server or
independent catalog operation. This following receipt changes docs only.

User requests push and the next beta after the local card report states that
Bigme and live-server acceptance remain pending. Preserve 72190eaa and its
BookOrbit shelf/smartscope cards; no new upstream merge or component source/pin
advance. Change VERSION/release docs/channel assertions only for this release.
SV/EN notes describe exact BookOrbit-linked local-only files, no downloads,
server-evaluated rules, cached-first async visible refresh, per-card redraw,
separate integration switch and native API requirements, with no extras patch
or status/sync writer. Config v3 downgrade preservation and independent settings
backup requirements are explicit. API1/bootstrap/assets unchanged; one adapter/
folder-label embed exchange retains 2,000 paths and 27/407 helpers/identities.

Both full interpreters/catalogs, sealed/native/frozen BookOrbit method tests,
old actual installers, source/history/artwork/secret/package gates precede
main/tag push; exact successful CI and verified draft/public bytes precede
public activation. Stable/latest/maintenance1.0 and all previous release assets/
tag refs remain unchanged. No device/plugin install, server deployment or
independent module catalog publication. Evidence preview11-beta7-20261108;
TESTING/OTA receipts follow. Physical/live gates are not waived or certified.

## 2026-11-08 — local BookOrbit shelf/smartscope dashboard cards

User approves independent BookOrbit source cards with cached-first asynchronous
refresh and only device books. Start edf54516 on
feature/bookorbit-dashboard-rows-20261108. No upstream merge, pin advancement,
push, version/release, device installation or server work authorized here.
The already available native catalog API supplies libraries/collections/
smart-scopes and source-filtered books; the server alone owns smartscope rules.
Use only exact stable BookOrbit file links in its read-only compute map API,
not title guesses or an unscoped Library Sync manifest. Confirm source visibility
before sending a filtered query; fetch all bounded pages (10,000 books/1,000
sources), reject repeats/partial responses and retain previous cache on failure.

An explicit dashboard picker adds independent placements, optionally duplicate
sources, with titles/sizes and cover row/carousel; SV/EN wording and separate
BookOrbit rows toggle retain the existing master and Want to Read policies.
Account/credential SHA256 fingerprint only, no saved credentials or request URLs.
Persist at most 32 owned source snapshots/2 MiB of path text, evicting only this
new feature's older cache rows. Disable does not delete cache. Definite missing
sources keep but suppress old membership. Snapshot paint/build does no client,
directory/manifest/map scan or filesystem sweep; only displayed covers are
existence-checked. IDs/maps/path checks run in native asynchronous subprocesses;
refuse client versions that would silently fall back to blocking HTTP.
Coalesce/serialize queued work; guard policy generation, connection fingerprint,
manager generation, mounted visible observers and suspend. Native read-only map
computation is not adopted/written back. Success TTL 15 minutes; retries back off
one minute and manual refresh bypasses TTL. Per-card subtree redraw/paging retains
other native modules and their timers. No Wi-Fi enable, book downloads, sidecar,
reading status/progress or third-party sync writes.

New v3 config fails closed on beta.6/older instead of losing new card sources;
existing v1/v2 stays unchanged until explicitly adding one. Preserve unsupported
future settings and ordinary Home/Custom layouts. One adapter path is balanced
by exact-source embedding of pure lib/bookshelf_folder_label; 27 embedded helpers,
407 canonical identities and unchanged 2,000-file API1/bootstrap limit. Original
helper bytes, component pins/assets, VERSION and public dist are unchanged.
Validation results and physical/live-server limits are recorded in TESTING.
Evidence: test-results/bookorbit-rows-20261108. No publication in this step.

Final frozen source **8a5af49b**, executable change **2e6024be**; private ZIP
**c3fbacca**, 9,593,528 bytes, manifest **0545b9f4**. Both full scripts/catalogs,
final sealed 113 root files in Lua/LuaJIT, 18 focused cases including frozen
native BookOrbit API/filter methods, both 21-case minimum/current native
input/FFI dashboard supplements, and actual beta.5 native installer/recovery
pass. Exact source/hash/file-count/new-blob/held-artwork checks pass; component
bytes/pins/bootstrap/assets/VERSION and public dist **a198828f** unchanged.
A first-row/fresh-catalog TTL regression is covered; background edits remain
card-scoped and obey the rendered hold preference. No Bigme/live-server
acceptance claim. This subsequent evidence receipt changes only docs.

## 2026-11-08 — 1.1.0-beta.6 preview publication authorized

Published **2026-11-08 12:56:30 UTC**, release **438244122**, immutable tag/source
**26924cc2**. ZIP **a198828f**, 9,580,403 bytes, exact source/API1/2,000 files.
Both complete scripts/43 catalogs, sealed/native/actual Silverfish archive,
old-installer/history/artwork/secrets gates and four main/tag CI jobs
**42482149058 / 42482148698** pass. CI payloads match all frozen files; downloaded
draft/public assets are exact. Nine actual older installers pass offline and
eight pass public-HTTPS upgrade/recovery, including beta.5. All 90 earlier
releases/155 tag refs and stable/latest/maintenance1.0 remain unchanged. Public
dist is beta.6. No source pin/import, independent catalog, device/plugin install
or server operation is added. This following receipt changes docs only.

Separate observation watch **42482149200** flags Kobold history divergence;
GitHub confirms 23 ahead/12 behind reviewed 556dad48, merge base 4f725f22.
Keep its baseline for manual review; no automatic reset/import. This external
history check is not a runtime beta CI failure. Silverfish observation passes.

User requests push and a new beta after being told that the module-library,
dashboard and thumbnail work is local/desktop-tested with Bigme gates open.
Release branch starts at 479c4d84; include all that preserved work plus reviewed
main changes since beta.5 (optional word suggestions and November 7 upstream).
No new upstream merge or pin change: Bookshelf c014b133, SimpleUI 4426601f.
Only VERSION/release docs/channel coverage change for this release. SV/EN notes
state the catalog's first-install-only/manual-update and adapter-only evidence,
third-party full-access/native risk, pending physical gates and no measured
device speed claim. No independent module catalog, device/plugin install or
server deployment is authorized or performed by this publication.
Full/package/sealed/native/old-installer/source/history/artwork/secret gates,
main/tag CI and draft/public-byte/channel/immutability checks precede delivery.
Publish preview only; never rewrite prior releases/tags or stable/latest 1.0.

## 2026-11-08 — local curated module library (no import/publication)

User approves trying a dashboard mini store. Preserve all local dashboard and
thumbnail commits; new feature/module-library-20261108 starts at 82f76b75.
C06/C08 additive prototype: separate executable installer and native paginated
SV/EN module picker entry, first installs only with explicit trust/scope/license/
source disclosure. Exact official Silverfish 2.0.0 asset 959d6179, reviewed commit
d3da0797, 842,889 bytes; no code/art imported into OrbitUI. Desktop adapter badge
is not full-plugin/device certification. No automatic latest update, overwrite,
adoption, enable, removal or saved-data migration. Hidden staging, bounded plain
ZIP/source compilation without execution, checksum and fresh final extraction,
durable inventory intent and new-directory rename for next restart. Existing
manual/legacy/extra-root conflicts are kept; changed files become unverified.

Independent reviewed modules-N JSON catalog supports explicit updates with
rollback/revision/version guards; none is published yet. Existing monitoring
gets local Silverfish adapter/license/source and release-asset observation only;
no watcher can advance pins/install. Two pure unmodified Bookshelf helpers
module_breaker/module_layout move to exact lazy source embeds (26/407), offsetting
two host runtime paths and retaining API1 limit 2,000. No source/component/pin/
asset/bootstrap/VERSION change, no push/release/ADB/server operation. Native
official-archive smoke and deterministic suite pass; final full/package/audit
receipts and physical gates are in TESTING, evidence module-library-20261108.

Final executable **3276a058** passes both full scripts/43 catalogs and all 112
sealed roots under Lua/LuaJIT, 12 store/18 runtime cases, actual official ZIP
without pet initialization, both 21-case native dashboard adapter checks and
Beta 20's real old API1 installer/restart/rollback/recovery. Private ZIP
**ddd93563**, 9,577,127 bytes, exact source and 2,000 installed paths; held-art,
outgoing history/secret checks pass. Public beta.5/dist **2cc94f4f**, stable 1.0
and all devices/services remain unchanged. A beta.5-to-same-version check
correctly refuses an OTA; this archive is development-only, not a beta release.
This following receipt changes documentation only.

## 2026-11-08 — local pluggable dashboard (no import/publication)

User approves the generic installed-module picker proposal. Preserve local
thumbnail candidate/receipt 5e4a3468; feature/dashboard-modules-20261108. Extend
C04/C06/C07/C08/C10 additively: existing public registries, not a Silverfish
fork. No component import, pin, asset, installed runtime path, bootstrap or
version change. No push/release/ADB/server action is authorized here.

Explicit SV/EN +/hold/settings picker adds SimpleUI cards, non-hero-only
Bookshelf micro modules and native action shortcuts. Per-screen stable ids,
bounded v2 config, independent three-row pages, sizes/order/hide/remove and
missing/failing placeholders preserve existing pages, native data, sources,
headings, colours and book actions. Dynamic-instance/hero-only modules stay
in their native editors; plugin-specific logic/data/languages remain external.
Declaring network cards requires confirmation. Reuse the native action creator
and Home navigator; don't write another screen's layout from module settings.

Build only current-page cards and inherit selected data needs. Native clip/tap
translation contains drawing/input; Lua failures are handled without a sandbox
claim. Isolate mounted clock fields, coalesce refresh to its own cell, and guard
widget/page/child generations. Visible minute hooks retire across sleep/park/
cover/page/close; no recurring registry scan, new sync owner or paint-time fetch.
Frozen Silverfish 2.0.0 d3da0797 supplies the first external compatibility checks
through unmodified adapters and actual minimum/current native input/FFI buffers;
pet/font/sprite services remain fixtures, no external code/assets are imported.
Full verification/source/package receipts and physical limitations: TESTING.

Final executable **7c02737e** passes frozen sealed 111 roots under Lua/LuaJIT,
19 ordinary/21 native-Silverfish cases; both complete scripts and 43 catalogs
pass with the existing optional exclusions. A counterfactual against ffa20542
reproduces a timer resurrected after its plugin closed the host; final teardown
guards it. Private ZIP **3a72094e** (9,561,420 bytes) is exact frozen source,
same 2,000 API1 paths/24 helpers/407 identities. Source/history/held-artwork/
secrets pass. No push/release/physical device or server action was performed.

## 2026-11-08 — local exact-size cover reuse maintenance (no import/publication)

User approves investigating Library GUI's metadata/cover reuse ideas. Start
clean at main d1b6754e on performance/library-cache-20261108; both prior main
CI 42421134956 and upstream monitor 42421134933 succeeded. Reference remains
read-only Library GUI acda0adbc3035b91d43ffe674b17409b28f9b781. No upstream code,
engine, artwork, cache format or benchmark numbers are imported. Existing native
metadata batching/lazy records/shared derivations and cover RAM/disk/hero/exact-
size reuse are already present; no speculative duplicate index/cache is added.

The actual thumbnail helper fails a new counterfactual: hitting a recently used
entry does not promote it, so the next arrival evicts it (FIFO despite the LRU
description). Its source field also pins large canonical buffers after their
own native cache drops them. Add independent core reuse with the existing shared
LRU (96 entries/normal 12 MiB; one oversized newest entry stays usable), weak
source identity and explicit geometry/type/stride/inverse/rotation guards.
The component has only two small optional service seams; standalone remains
unchanged. Use the same scaler/arguments, no altered pixels/aspect/crop/quality,
no forced native free/GC. Source drop(fp), contrast/dropMemory, clear and repeated
teardown invalidate only derived copies; native nils/errors/results survive.
External owners win, initialization is lazy, existing adaptive policy applies.

No VERSION/source pin/module-map/helper/asset/bootstrap/API1/runtime-path,
profile/settings/cache migration, reading/status/sync, production server or
device change. Ten root regressions/eleven with actual minimum/current ImageWidget
methods and real grey/RGB/CBB/software buffers exercise native helper, complete
warm-cover renderer, retention, byte limits, failure/retry, stale pixels and
lifetimes. Existing metadata/navigation/cover/policy tests remain. Synthetic
work/reference accounting excludes RSS/UI/disk/device latency; full and sealed
results follow in TESTING. No connected ADB device; actual Bigme opening speed,
memory pressure and visual acceptance remain open. No push/release authorized.
Evidence: test-results/cover-thumbnails-20261108.

Also reproduce a warm external replacement-cover downscale on EVERY rebuild.
Twenty repeated renders now call the same native scaler once instead of twenty
times; actual minimum/current ImageWidget with native buffers confirms the
baseline/fixed call counts and unchanged pixels. Keep the native external-file
stamp, fallback, non-fill geometry and standalone behavior. This is a specific
work reduction, not a claim of twenty-times-faster opening or measured Bigme RAM.

Final executable **20167c74** passes both fresh complete scripts: 134 Python/four
unchanged optional skips, 110 roots, 551 Bookshelf/zero failures/three normal
native SQLite exclusions, 13 SimpleUI files, 1,184 syntax and 43 catalogs.
Sealed roots repeat in Lua/LuaJIT; ten ordinary/eleven actual minimum/current
ImageWidget/native-buffer cases and retained native input/quick-controls/
measured-font alphabet/night supplements pass. Exact old renderer reproduces
20 scales, fixed one 1. Private ZIP **81865063**, 9,548,338 bytes, exact committed
source, same 2,000 API1 paths/24 helpers/407 identities, held-artwork/secret audits
and unchanged assets/bootstrap/pins/metadata/sync pass. This is not a replacement
beta.5 OTA; public dist stays **2cc94f4f**. No push, tag, CI, release, device or
server change. Physical first/warm timings/RSS/visual acceptance remain open.
Earlier preliminary artifacts/logs and final candidate are separate; receipt
docs never rebuild or retag its frozen bytes. Full hashes/limits: TESTING.

## 2026-11-07 — reviewed Bookshelf 6.3.3 / SimpleUI 3.0.3 (merge/main push only)

User explicitly requests upstream; standing authority includes an audited
origin/main push, NOT a version bump/tag/release/OTA or device/server operation.
Start clean at fe284249 on maintenance/upstream-20261107, preserving approved,
previously local word suggestions 8c6e9ec0. Origin/main was e0cad59b.

Review the complete incoming histories and runtime/net diffs: Bookshelf
c014b133d9575525b2576ab76c65586b8ba3fd83, three commits after d47edfcc, six files;
SimpleUI 4426601f6ccf44488d18a8fcee8fbc47c76905eb, seven after 4bf2d2c5, nine
files. No new runtime files/assets/dependencies/licenses/settings migration or
synchronization changes. Exact unsquashed subtree imports are 71894ea3/ac06c803.
The sole textual conflict is POT-only: retain OrbitUI's appended messages and
the new upstream sort entries, not blanket ours/theirs.

C02/C07/C10: adopt real painted native-tab crop bounds for Cover text/icon tap
feedback, preserving scroll-container crop regions, HTML bodies, lazy technical
details and original focus/resource lifecycle. Share popup-kit waitForPanel
with Refresh: wait only for panel submission or native short yield before
rebuild, not a hardware refresh-completion delay. Native facet folders/books
follow chosen file-browser collation; series keep numeric reading order.
Arrangement regains lexical/natural ascending/descending choices. Explicit
sorts retain original entry/metadata identities and native collection callbacks.
Guard window/FM/collection/path/navigation, close the owned popup with its
window and opt it out of hosted NativeSheets conversion. Native own-save table
replacements do not disable later moves/sorts; stale choices cannot write.

The incoming Italian catalog fails msgfmt: missing header terminator plus
50 plural msgstr lines lost their [1] index. Repair only that syntax, retaining
all translated message bytes, source identities and legal notices. All 43
catalogs must pass without any new baseline exemption. Other translation work
is adopted unchanged. Regenerate the popup kit's exact embedded source; keep
24 helpers/407 module identities and the same 2,000 installed paths.

All C01-C11 owners, word suggestions, alphabet visibility, library/Home/Manga/
series/ornaments/night and BookOrbit/Hardcover/MAL/patch seams remain. Preserve
the hosted file-date/folder-delete deferrals, VERSION/public beta.5 ZIP and
stable/latest 1.0. Tests include actual complete modal assembly and native
UIManager repaint/invert boundaries, an exact premerge failure counterfactual,
whole Arrange module/footer/sort callbacks, repeated own-save rebuilds, retired
owners and facet collation/series order, alongside new upstream regressions.
Both full scripts/catalogs/sealed/native/old-installer/source/history/secret and
main CI precede final receipt. No physical Bigme speedup or new acceptance is
inferred. Evidence: test-results/upstream-20261107.

Final executable candidate **99dd847a** also handles native sort-popup dismissal:
cancel/outside Close releases only that popup; reopening works and old buttons
cannot save or clear a newer popup. Root tests update the expected component
version and use the actual PO reader for wrapped headers, without loosening
catalog/runtime checks. Both final complete scripts pass: 134 Python/four
unchanged optional skips, 109 roots, 551 Bookshelf/zero failed/three normal
native SQLite exclusions, 13 SimpleUI files, 1,182 syntax and 43 catalogs.
Sealed roots repeat in Lua/LuaJIT; nine new cases/ten with actual minimum/current
UIManager/native dialog Close and all retained native supplements pass. Eight
older actual local installers pass. Private ZIP **79615586**, 9,542,014 bytes,
same 2,000 API1 paths/24 helpers/407 identities, exact committed source, original
artwork/bootstrap/sync owners and outgoing history/secret audits pass. The final
observation reports zero missing commits for both reviewed tips. Main push is
the authorized delivery; its CI is checked afterward. Public beta.5/dist and
stable/latest 1.0 are unchanged. No new release or physical/device/server/sync
action. Receipt docs do not rebuild or replace the frozen private archive.

## 2026-11-07 — local search word suggestions approved

User confirms beta.5 alphabet visibility and requests the next Library GUI
inspiration-list item. Branch feature/search-word-suggestions-20261107 starts
at public e0cad59b. Independent implementation, no upstream import or pin change.
Read-only reference was Library GUI acda0adbc3035b91d43ffe674b17409b28f9b781;
no engine/assets/code are copied. Existing core search owns vocabulary, native
dialog controls and lifecycle; Bookshelf adds only a passive cached-membership/
text cursor. No new installed files, persistent index or hidden I/O on typing.

Default OFF; toggle/hold-help SV/EN. At most three completions for the final
two-or-more-character word, only at cursor end without selection. Tap fills
query, retains keyboard and does not submit/open a book. Cache-only/incomplete
coverage is explicit; current-source misses fail closed instead of suggesting
from a whole profile. Cap 10,000 candidates/12,000 words/512 bytes per field/
eight authors; process at most eight candidates or 8ms per positive timer and
debounce 180ms. Binary prefix lookup inspects at most 256 candidates. No new
walk/stat/SQL/snapshot/EPUB/cover/provider/network, metadata edits or sync writer.
Close/sleep/rotation/covered/replaced/navigation/cache-generation changes retire
owned work; ordinary Search and Close retain authority. Component/root/native
minimum/current/large-library tests and final package results live in TESTING.
The user's physical confirmation is visibility-only, not whole device QA.

VERSION, sources/bootstrap/API1, assets, public beta.5/dist and stable/latest
1.0 remain unchanged. No GitHub push/tag/release, server or ADB action. This step
does not authorize the later ghosting/reading-filter ideas or a new merge.
Evidence: test-results/search-word-suggestions-20261107.

Final executable source **8c6e9ec0** passes both fresh full scripts: 134 Python/
four unchanged optional skips, 108 roots, 549 Bookshelf/zero failed/three normal
native SQLite exclusions, 13 SimpleUI files, 1,179 syntax and all 43 catalogs.
All 108 sealed roots repeat in Lua/LuaJIT. Fourteen suggestion cases, sixteen
with actual InputDialog/InputText, pass against v2025.08/v2026.03/current in
both interpreters; retained native quick-controls/alphabet supplements pass.
The actual repository regression suite is 271 cases. Private development ZIP
**57c9a4f7** is 9,522,853 bytes/28,187,564 expanded, exact committed source with
the same 2,000 API1 paths/24 helpers/407 identities. Artwork/bootstrap/pins/sync,
held-artwork/outgoing-secret checks pass. Desktop-only synthetic CPU/memory
numbers are in TESTING, not Bigme or end-to-end claims. Public beta.5/dist
2cc94f4f remains unchanged; no push/tag/release/device/server action. Verification
receipt docs do not rebuild or retag the frozen private candidate.

## 2026-11-07 — 1.1.0-beta.5 visibility fix publication approved

User explicitly answers yes to pushing/publishing the next beta once tests
pass. Include the local measured-label fix below, version/docs/preview-order
regression only. No new upstream merge, pin/component/bootstrap/API1/asset/
reading-data/sync-owner or device/server change. Fresh complete/sealed/native/
older-installer/source/history/secret/CI/draft/public/channel gates precede
publication; stable/latest 1.0 and old releases/assets remain immutable.
Physical visible-font/gesture/night/rotation confirmation remains open.
Evidence: test-results/preview11-beta5-20261107.

**Published 2026-11-07 17:17:30 UTC**, release **437717781**, immutable tag
`v1.1.0-beta.5` -> **38cadd99**, ZIP **2cc94f4f** (9,514,172 bytes). Both complete
scripts/43 catalogs, 107 sealed Lua/LuaJIT roots, 26 ordinary/27 raster alphabet
cases, minimum/current native TextWidget/input with real Inter sizing and
SQLite/archive/night supplements pass. Exact old beta.4 fails the new visible-
text assertion; corrected source passes. Eight actual older local installers
pass. Source/manifest/2,000 API1 paths/components/pins/artwork/bootstrap/sync,
held-artwork history and two-commit secret scans pass. Main/tag CI
**42395143967 / 42395143921** pass all four jobs; CI's runtime manifest matches.
Draft/anonymous public assets match, IDs **721356970 / 721356971**. All **89** old
releases and **153** previous tag refs are unchanged. Preview selects beta.5;
stable/latest 1.0 and maintenance/1.0 stay fixed. Public dist matches beta.5;
seven older actual installers pass public-HTTPS scenarios (TESTING). No device/server action
or new physical acceptance. Receipt docs never rebuild/move frozen bytes/tags.

## 2026-11-07 — local alphabet text-visibility correction

User's beta.4 strip accepts gestures but has no visible labels. Reproduce the
symptom without a device: the old point-size estimate and default TextWidget
padding make every label exceed its row, so the painter omits it. The previous
stub hid the problem by reporting height <= 10; existing pixel tests proved
surface contrast/clipping but not visible glyphs. The exact beta.4 archive fails
a new visible-text regression with actual KOReader TextWidget and bundled
Inter's real FreeType sizing measurements. Native shaping/panel output is not
run and the exact user's font/device cause is not physically confirmed.

Minimal adapter-only fix: padding=0 on owned labels, measured regular/bold line
height for stride and cached bounded width/height fitting for strip/selected/
bubble text. Four regressions cover visibility, scaled/narrow labels and no
reallocation on repeated paints. Keep all margins/input/lifecycle/scoped data
behavior, SV/EN, components/pins/assets/API1/bootstrap/settings/sync intact.
Full/native/package receipts: TESTING and test-results/alphabet-visibility-20261107.
No new version, push, release, device/server installation or physical acceptance
is authorized by the bug report alone. Keep public beta.4/dist immutable.

## 2026-11-07 — 1.1.0-beta.4 publication approved

User asks for a new beta after the completed local alphabet-strip work. Prepare
1.1.0-beta.4 from ad210728; no new upstream merge, source pin, component change
or user-device/server action. Existing alphabet work is retained, default OFF,
SV/EN. Update version/docs and preview-channel regression; require fresh full/
sealed/native/old-installer/history/artwork/secret checks, clean exact-source ZIP,
main/tag CI and draft/public byte/channel/immutability gates. Keep stable/latest
1.0 and older tags/assets fixed. Physical letter-strip font/drag/night/rotation/
sleep/reader-return and timing acceptance stays open. Evidence:
test-results/preview11-beta4-20261107.

**Published 2026-11-07 15:33:18 UTC**, release **437660137**, immutable tag
`v1.1.0-beta.4` -> **b65e9098**, ZIP **b5692f54** (9,509,281 bytes). Both full
scripts/43 catalogs pass, 107 sealed Lua/LuaJIT roots, minimum/current input,
22 ordinary/23 raster alphabet cases and native SQLite/archive/night supplements.
Seven actual older local installers pass. Clean source/package projection,
2,000 API1 paths, original assets/components/pins/bootstrap/sync owners, outgoing
held-artwork and six-commit secret scans pass. Main/tag CI
**42386627139 / 42386627270** pass all four jobs; CI's runtime manifest matches.
Draft and anonymous public assets are exact, IDs **721083800 / 721083799**.
All **88** old releases/**151** previous tag refs remain unchanged. Preview
advances to beta.4; stable/latest 1.0 and maintenance/1.0 stay fixed. Public dist
matches beta.4; six older actual installers pass public-HTTPS scenarios, with
receipts in TESTING. No additional upstream merge,
device/server action or new physical acceptance. Receipt-only docs do not
rebuild/move frozen source/tag/assets. Physical letter-strip gates remain open.

## 2026-11-07 — local alphabet-strip implementation (not imported/released)

User approves starting with the alphabet strip from the reviewed Library GUI
ideas. Start clean from public 13087a61 on feature/alphabet-strip-20261107.
Reference main acda0adbc3035b91d43ffe674b17409b28f9b781 was inspected, not merged
or executed. Write independent host logic in existing shelf-sort core/adapter
and its existing canonical UI seam. No component source change, new installed
file, helper embed, source pin, asset, bootstrap or version change.

Optional Alphabet strip / Bokstavslist lives in the footer counter's Sort,
filter & view menu, using the existing versioned per-place prefs (default OFF,
future/unknown data preserved, sibling/profile views independent). It uses the
existing right margin below the hero/chips and above footer/dock, never steals
content width or changes the row planner. A native InputContainer layer catches
only strip gestures; native content/menus keep their input owners. Dragging
coalesces at 60ms, changes only letter feedback, has no producers/covers/EPUBs/
network/settings/reader work and requests native clipped fast strip/bubble
refreshes. Text widgets are bounded and owned by that layer.

Release/tap uses native scoped light producers and sortKeyValue, including
curated/article/series proxies. Keep quick filters and current profile/drill,
module-filled grid visual slots, compacted series and actual spine item cursors.
Never change sort or open ReaderUI. Nonalphabetical, single-page, one-series,
remote/unsupported and two-column lists hide the strip. Å/Ä/Ö stay distinct;
other accents map to their base letter and untransliterated scripts/numbers
use #. Missing letters/read failures retain the shelf and explain the result.
Restore repository flags after errors. No new index or silent background scan;
the explicit jump may still cost a native metadata query.

Retire callbacks on rebuild/page replacement/close/suspend and guard visible
owner, navigation generation and screen dimensions. Suspended/covered/stale
owners cannot navigate or draw; an interrupted bubble is restored on visible
paint/return. Preserve native nil return positions and existing user preferences.
C02/C04/C07/C10 and external sync owners remain. All owned labels/help are
Swedish/English. Targeted standard/native input and raster checks are in TESTING;
full/sealed/package gates remain required. No public/device/server action or
measured Bigme performance claim. Evidence: test-results/alphabet-strip-20261107.

Verification: both full scripts/43 catalogs pass, 134 Python/four existing skips,
107 root/549 unchanged Bookshelf/13 SimpleUI files, 1,178 syntax files; no raised
exceptions. Extend the launch fixture for the new alphabet hook and assert one
registration. Final palette follows native page paint-space luminance rather
than putting white chrome on a manually dark shelf. Renewal on reader/nav
return prevents an untouched old generation from swallowing the first tap.
Frozen **ce918297** repeats all final sealed roots in Lua/LuaJIT, 22 standard/
23 raster alphabet cases, real minimum/current input, native UI/archive/SQLite/
night supplements and six older local native OTA installer scenarios. Private
ZIP **55ca742e** (9,506,144 bytes) keeps exactly 2,000 API1 paths and unchanged
components/pins/artwork/bootstrap/sync owners. Exact source/history/held-artwork/
secret checks pass. Earlier archive evidence stays under initial-e2e. Public
dist remains **dbaa735a** and VERSION is unchanged; the private archive is not
an offered beta.3 replacement. No push/release/tag/device/server action or new
physical acceptance. Receipt docs do not rebuild the frozen private artifact.

## 2026-11-05 — reviewed SimpleUI follow-up and 1.1 beta.3 preparation

User explicitly requests upstream merge and next release. Keep stable 1.0
immutable and publish only the next 1.1 preview after gates. Start clean at
e0763b73 on maintenance/upstream-beta3-20261105; origin/main remains 07c1c09d.
Include approved local Series / Volumes implementation 37f2d3d and its receipt.
Fresh watch: Bookshelf d47edfcc is current; SimpleUI has exactly two commits,
84f0d160 (foreign-menu navpager refresh guard) and 4bf2d2c5 (cover-icon patch
catalog). Review full commits/net diff: two Lua files only, no dependencies,
asset/license removals, data migrations, server or synchronization changes.

Import exact 4bf2d2c5605d4172c5283e224450854d0b72219b with unsquashed subtree
ancestry; no textual conflicts. C02/C06/C07/C09: native chooser/injected menus
retain subtitle/arrows/targeted page paint; unrelated menus keep their own
pagination without scheduling navbar work. OrbitUI's existing canonical/legacy
compatibility shim stays read-only, so upstream's catalog addition cannot
rename/disable any user patch. Refresh the exact lazy embedded catalog source
and SimpleUI pin only; preserve original import provenance and all API1 paths.
Five new regressions execute the actual native navpager function, including
foreign menus, coalesced live chooser paging, injected overlay targeting,
replaced chooser and disabled preferences. Retain runtime shim tests.

VERSION becomes 1.1.0-beta.3 with SV/EN release notes. No device/server action
or new measured speedup. Existing 1.1 date-fork/folder-delete safety deferrals,
Series/Volumes lifecycle and physical acceptance gaps remain. Full exact-source,
sealed/native/old-installer/history/secrets/CI/draft/public/channel gates precede
publication. Evidence: test-results/preview11-beta3-20261105.

**Published 2026-11-05 11:01:37 UTC**, release **435083775**, immutable tag
`v1.1.0-beta.3` -> **cac8233a**, ZIP **dbaa735a** (9,495,686 bytes). Fresh
complete Lua/LuaJIT/catalog gates pass, 106 root/549 native Bookshelf/13 SimpleUI
files, sealed root/native supplements, actual SQLite and six older local OTA
installers. The foreign-menu counterfactual fails before the native fix and
passes afterward. Exact-source/path/artwork/bootstrap/sync/history/secret audits
pass, with 31 outgoing blobs and no raised failure baselines. Main/tag CI
**42014846339 / 42014845959** pass all four jobs. Draft/public frozen assets
**713078387 / 713078393** verify byte-for-byte; all **87** older releases and
**149** old tag refs are unchanged. Actual Beta 9/29/RC2/stable1.0/beta.2
installers pass public HTTPS discovery/download and native activation/recovery/
rollback/snapshot/cleanup checks. Preview advances to beta.3; stable/latest
1.0.0, its source/assets and maintenance/1.0 remain fixed. Final upstream watch
is caught up for both pins. Public dist matches beta.3. This receipt changes
documentation only, not frozen source/tag/assets or device/server state; the
physical gates remain open. Detailed counts/hashes are in TESTING.

## 2026-11-05 — local series-level tag discovery (no import or release)

The user approves Series / Volumes tabs for local manga discovery, preserving
the existing tag search and shelf-preview tap. Branch
feature/tag-series-results-20261105 starts at public 07c1c09d. Neither upstream
pin, VERSION, public ZIP, bootstrap nor sync/server/device state is changed.

The shared offline/online result modal remembers its view per origin library
without narrowing search scope. Manga defaults to Series. Only already checked
volume matches admit a series: AND/OR rules remain per file; the existing
400-volume cap remains disclosed. Group identity includes series, authors and
profile, with separate one-shot and unknown-metadata sections. Show matching
versus locally available volume counts and honest missing-first/order warnings.

Host grouping is ephemeral and cancellation-owned. Prefer already cached BIM
rows; otherwise open a separate read-only text-only SQLite connection using
bound filenames. Process at most eight files/8ms per turn and reserve native
input after visible repaints. The small native tagTextMeta seam preserves
custom/Calibre/BIM priority while disabling EPUB repair/enrichment/cover/progress
reads; cachedTagInfo cannot initiate a batch load or walk. Only visible series
rows request native-owned or borrowed cover thumbnails. The optional modal
initial_tab keeps ordinary pickers' previous default. The tag worker shares
only its ephemeral inventory, not another persistent index.

A series tap first revalidates a matching volume/source and then selects the
first local indexed member in a pinned native series drill on its real profile,
even when that first volume itself lacks the tag. It never opens ReaderUI.
Retain native filters and explicitly fail missing targets; no permanent shelf,
sidecar/progress/history write or remote sync owner is added. All new labels are
SV/EN. Automated verification and remaining physical gates are in TESTING;
evidence belongs to test-results/tag-series-20261105.

Verification: committed source 37f2d3d passes both full scripts, 43 catalogs,
all sealed root suites under Lua/LuaJIT, 20 actual SQLite series cases and 48
native archive/JSON/UIManager tag cases. The native reveal suite passes 12.
No leaks in the local source commit. Development archive SHA 80743ebb, 9,492,169
bytes, retains exactly 2,000 installed paths/API1; VERSION and the public beta.2
ZIP remain unchanged. No push/release/device/server action or new measured
reader performance. Detailed counts and physical gates are in TESTING.

## 2026-11-04 — final wallpaper race; unpublished beta.1 superseded by beta.2

Before publication, one added actual-picker callback test reproduces a pending
page settle overriding a direct choice (expected two writes, got three). Keep
the pushed v1.1.0-beta.1 tag/source `867a1da5` immutable and do NOT publish draft
433577941. Beta.2 only fixes direct-choice timer cancellation/closed-page arming
and updates this regression/release version/docs. No additional upstream import,
asset, setting/default, reading/sync/boot change. Stable 1.0 remains untouched.
The user-approved separate 1.1 preview publication continues with the corrected
candidate after fresh full/sealed/native/package/CI/public gates. Preserve the
initial beta.1 evidence; evidence for beta.2 is `test-results/preview11-beta2-20261104/`.

Candidate `3d908e42` / ZIP `0d033933` (9,482,898 bytes) passes fresh complete
Lua/LuaJIT, 43 catalogs, both sealed roots/native supplements and actual Beta
5/9/29/RC2/stable1.0 local installer scenarios. Same 104 root/549 Bookshelf/13
SimpleUI tests, zero new skips; actual SQLite passes 20/100/seven cases. Source/
2,000-path/API1/helper/artwork/bootstrap/sync checks pass; 217 initial outgoing
blobs exclude held artwork, and Gitleaks passes 60 commits. The added regression
fails on beta.1 and passes after the fix. Delete only verified unpublished draft
433577941, retaining its tag/ZIP/metadata/test evidence; no beta.1 OTA ever went
live. Stable 1.0 bytes/maintenance stay fixed. Main/tag CI and draft/public/
channel/old-release/live installer gates still precede final publication.

**Preview published 2026-11-04 06:38:01 UTC**, release **433586379**,
`v1.1.0-beta.2` -> `3d908e42`, ZIP `0d033933`. Main/tag CI
**41786359176 / 41786359029** pass both jobs each. Draft/public bytes and
assets **708505713/708505714** match the frozen archive. Stable/latest remain
1.0.0, preview advances to beta.2; all 86 older releases and 147 old tag refs
remain unchanged, including beta.1's preserved tag. Actual Beta 9/29/RC2/stable1.0
installers pass public HTTPS discovery/download and all native activation/
restart/rollback/recovery/snapshot/cleanup phases. Fresh upstream watch is caught
up. Public dist is beta.2; stable bytes and maintenance/1.0 are preserved. This
receipt does not rebuild/move frozen source/tag/assets or imply new physical
device/server acceptance. No user-device, real-book remote write or server
deployment occurs.

## 2026-11-04 — reviewed upstream for separate 1.1 preview

After publishing/verifying stable 1.0 and preserving maintenance/1.0 at `2d77cb98`,
execute the user's approved second stage on development/1.1-upstream-20261104.
Fresh 06:04 UTC observation matches reviewed Bookshelf `d47edfcc` / SimpleUI
`633ffbff`, 53/five missing commits. Review complete commit lists, runtime diff,
new modules, additive facts columns, settings/hooks and licenses. Imports
`a6f8ff31` / `ecd3e0e8` preserve unsquashed provenance. Two repository/test conflicts
keep cooperative metadata windows instead of restoring synchronous reads; the
Critter dependency conflict keeps both embedded assets and new shadow styling.

Port upstream's same-session series refresh through bounded SQL windows and
completed fingerprint checks. Keep new facts/cover-colour retention, filtered
folder light-map work, title fitting, wallpaper scaling/previews and book-menu/
publication-year controls. Two explicit safety deferrals: automatic file-date
fork jobs lack hosted lifecycle/Android guards, and folder-delete purges
sidecars before a fallible purge. Disable those new paths only while hosted,
explain deferred date lookup, retain cached/curated/local dates and standalone
fallback. Close/tab/page timers cannot save late wallpaper choices; extreme
scaling allocations are bounded. This is integration review, not blind feature
import or original-reading-data modification.

All C01-C11 owners, profiles/settings, Home/Manga/series/ornaments, local tags,
reader return and external sync/patches remain. New labels/help are SV/EN. Lazy
helpers rise 22 -> 24, canonical identities 405 -> 407 with the SAME 2,000 API-1
installed paths; no asset/language removal or bootstrap limit change. Runtime
version is 1.1.0-beta.1, never a replacement stable 1.0 archive. Tests/CI/package/
old-installer/publication receipts follow; no physical 1.1 acceptance or Bigme
speedup is claimed. No device/server deployment.

Candidate `867a1da5` / ZIP `877ce353` (9,480,927 bytes) passes both full scripts,
43 catalogs, 104 root tests, 549 Bookshelf suites/zero failures/three inherited
SQLite skips, 13 SimpleUI files and 1,175 syntax checks. Both sealed roots/native
supplements and actual Beta 5/9/29/RC2/stable1.0 local installer phases pass.
Actual SQLite adds 20 facts/100 OPDS/seven deck passes. Exact source projection,
all unchanged 2,000 paths, 24 lazy helpers/407 identities, original artwork,
bootstrap and sync owners pass; 206 new blobs exclude held artwork and 58
commits pass Gitleaks. No added skip allowance. Fresh watch is caught up on both
reviewed pins. Keep public dist on stable 1.0 until separate preview publication;
main/tag CI, draft/public hashes, stable/latest isolation and old releases/tags
remain mandatory. Documentation receipts never rebuild/move frozen bytes.

## 2026-11-04 — stable 1.0 promotion; upstream reserved for 1.1

User reports RC2 stable and ready for release, then approves the proposed staged
strategy with "Kör". Publish 1.0.0 with exactly RC2's runtime implementation;
only version/release documentation/channel regression tests change. Keep
Bookshelf `b512cd90`, SimpleUI `fdf83c7d`, bootstrap/API 1, all installed paths,
artwork, settings/sidecars/cache ownership and external sync behavior. General
RC2 user acceptance is not fabricated per-test/device acceptance.

Read-only upstream review observes 53 Bookshelf commits through `d47edfcc` and
five SimpleUI commits through `633ffbff`. Changes include publication-year and
book-menu/wallpaper features, plus facts cache invalidation, render limits,
missing-file extraction, menu refresh, filtered-folder and text-fit fixes. No
demonstrated release-blocking original reading-data loss or security fix is
identified; derived facts invalidation does not delete source sidecars. Keep
these out of accepted 1.0. Review/import afterward into a separate 1.1 preview
cycle, preserving a 1.0 maintenance branch. No optional-server deployment or
device installation is authorized by the release workflow. Results/receipts:
TESTING.md and `test-results/stable1-20261104/`.

Stable candidate `71ba3342` / ZIP `79fec788` (9,444,672 bytes) passes both full
scripts, 43 catalogs, sealed/native supplements and actual Beta 5/9/29/RC1/RC2
local installer scenarios. Identical 2,000 API-1 paths and exact source projection;
all runtime/components/pins/artwork/bootstrap bytes match RC2. Nine new history
blobs exclude held artwork; Gitleaks finds no leaks. Publication still requires
main/tag CI, downloaded draft/public parity, stable/preview selection and
unchanged prior releases/tags. Documentation receipts do not rebuild the source
candidate/tag/archive. General user acceptance is the physical basis; no new
agent-run device/server acceptance is invented.

**Stable published 2026-11-04 06:02:21 UTC**, release **433563970**, tag
`v1.0.0` -> `71ba3342`, ZIP `79fec788`. Main/tag CI
**41782513993 / 41782513892** pass both jobs each. Downloaded draft and public
assets match; stable/preview/latest select 1.0. All 85 previous releases and
143 remote tag refs remain unchanged. The old local-only Bookshelf v1.0 tag is
retained under `upstream/bookshelf/v1.0.0`; it was never a public OrbitUI tag.
Actual Beta 9/29/RC2 native installers pass public-HTTPS discovery/download and
all activation/restart/rollback/recovery/snapshot/cleanup phases. No device or
server touched; frozen package is not rebuilt for this receipt. Preserve the
1.0 maintenance branch before starting the separately approved upstream work.

## 2026-11-02 — RC2 publication authorized after local tag fixes

User requests "Pusha och publicera" after the local fix and its disclosed lack
of physical Bigme testing. Prepare `1.0.0-rc.2` in preview only; stable 1.0 is
not authorized. Start at `8272a042`, retain exact tested tag lifecycle/reveal
implementation (`cca558c4`) and reviewed Bookshelf `b512cd90` / SimpleUI
`fdf83c7d` pins. No additional runtime work, upstream import, cache schema,
default/sync/reading-state, bootstrap, component or artwork changes. Update
existing SV/EN presentation paths and test RC2 discovery/order/draft exclusion.
Feature freeze continues; all physical lifecycle/full-library/reveal and
update/recovery gates remain open. Publication changes neither device nor
server. Exact automated/sealed/native/package/history/secret and main/tag CI,
draft/public bytes, channel/old-release immutability results follow in TESTING
and `test-results/rc2-20261102/`. RC1 and older public assets/tags are immutable.

Candidate `e3aa55c8` / ZIP `783431f0` (9,440,887 bytes) passes both complete
scripts (134 Python/four inherited skips, 103 root files, 542 Bookshelf/zero
failures/three inherited SQLite skips, 13 SimpleUI files), 43 catalogs, sealed
roots/native supplements and Beta 5/9/29/RC1 actual installers. RC1 -> RC2
discovery, extraction/hash, activation/restart/code rollback, interrupted
recovery, external snapshots and cleanup pass. Exact optimized source/inventory,
same 2,000 API-1 paths and unchanged tested-fix runtime/components/pins/artwork/
bootstrap/languages/status-import checks pass. Initial 26 outgoing blobs exclude
held artwork; Gitleaks finds no secrets. Public dist stays original RC1
`dfc2cced` during staging. Audited main/tag push and exact CI/draft/public bytes/
preview-only/old-release checks follow; verification receipts do not rebuild the
candidate. No physical acceptance/device/server action is implied.

**Published 2026-11-02 10:12:48 UTC.** Audited main `e0229482` and exact
candidate tag `v1.0.0-rc.2` -> `e3aa55c8` are pushed atomically. Main/tag CI
**41426196528 / 41426197224** pass both matrix jobs each, including Linux
native OTA. Draft **431307659** assets **701308095 / 701308093** are downloaded
and byte-checked before publishing that same release as preview prerelease,
not stable/latest. Anonymous public ZIP/checksum match `783431f0` / 9,440,887
bytes; public dist now holds those exact RC2 bytes. Preview advances RC1 -> RC2,
stable remains absent. All 84 prior releases and 141 old tag refs, including
RC1, are unchanged. Native actual Beta 9/29/RC1 installers then pass public
HTTPS discovery/download, extraction/hash, activation/restart/code rollback,
interrupted recovery, external snapshots and obsolete-runtime cleanup. No
physical reader installation or server/real-book mutation occurs. Frozen
candidate/tag/assets are not rebuilt/moved for documentation receipts. Feature
freeze and all affected physical acceptance gates remain in force.

## 2026-11-02 — local RC1 tag lifecycle fix and shelf-preview navigation

After the user reports a result modal stuck at 2,090/3,341 following sleep,
synthetic navigation invalidation reproduces the stuck busy state/dead guarded
Close without proving the exact device trigger. The user explicitly requests
the fix and a narrow freeze exception: tag-hit title taps should select/reveal
the book in Bookshelf with its cover/description, not open ReaderUI. Implement
in existing core/adapters only. Visible lifetime owns Close; expired work
releases busy/index ownership, never adopts stale results. Suspend pauses
local search/indexing, keeps completed cache reads, avoids sleeping repaint and
never autoresumes. Changed views explain reopening instead of enabled no-op
start actions; valid views support explicit Refresh/Continue. No cache wipe,
schema/default/sync/pin/bootstrap/component/assets/language removal.

Both local and BookOrbit tag titles now retire search work and reveal the
actual file on its native profile/folder/page, with collapsed-size pagination,
spine target anchoring, explicit non-opening hero/selection and unprofiled
native-folder fallback. Repeated preview must never invoke _previewBook's
second-call opening. Existing long-press details and unrelated search/readers
stay unchanged. Missing/filtered/deleted/stale/hidden/active-reader targets
cannot silently select/read a different book. SV/EN help and regressions cover
the user count, suspend/wake, Stop/Close before/after retirement, cache reuse,
and nine native-method shelf-reveal scenarios. Both full scripts, 43 catalogs
and latest targeted/native SQLite/EPUB/UIManager checks pass; private package
checks follow in TESTING. All affected physical RC gates remain open. This is
local implementation only: no push/publication, VERSION bump, RC2 tag, device
installation, real-book/remote sync write or server action in this request.

Final source `cca558c4` (initial `8d89a04f` plus the eager native-button
construction guard) passes both complete scripts again, 43 catalogs, both
sealed root suites and native SQLite/EPUB/UIManager supplements. 46 local-tag
cases (48 with native), 16 BookOrbit-tag and nine native-method reveal cases;
103 root files / 542 Bookshelf suites / 13 SimpleUI files, zero new failures.
Private ZIP `61b90676` / 9,438,262 bytes passes exact source/manifest/inventory
checks at the identical 2,000 API-1 paths. Components/pins/assets/bootstrap/
VERSION/status-import implementation remain byte-unchanged. Held-artwork/history
and Gitleaks audits pass. Public RC1 ZIP `dfc2cced` and tag `66410c3b` remain
untouched. This same-version ZIP is private verification evidence only; never
replace published RC1 with it. Documentation receipts do not rebuild it, and
device lifecycle/reveal/full-library acceptance remains open. No push/release.

## 2026-11-02 — 1.0.0-rc.1 preparation and feature freeze

User approves moving to RC1 and the proposed feature freeze, and requests the
separate Bookshelf-OS monitoring removal below. Start at clean main `bf59c980`
on `release/1.0.0-rc.1-20261102`. Retain exact Bookshelf `b512cd90` and SimpleUI
`fdf83c7d`; do not merge more upstream features. VERSION `1.0.0-rc.1` is a
prerelease candidate, never stable 1.0. Runtime implementation is unchanged;
the already-reviewed BookOrbit status-reporting fix is now in the candidate.
Add explicit Beta 29 -> RC1 / RC2 / stable ordering, draft exclusion and
preview-only selection tests, without changing OTA/bootstrap behavior.

The freeze permits reviewed fixes, tests/docs and explicitly approved maintenance,
not automatic imports or inspiration features. Existing README/OTA/migration/
TESTING paths describe the scope, SV/EN user notes and exact device exit criteria.
All C01-C11 owners, defaults, settings/reading data, assets/languages, API-1
bootstrap and 2,000 installed paths remain. No connected ADB device, install,
real-book sync mutation or server deployment. Test availability is not physical
sign-off: full large-library indexing, core reading/return/lifecycle, e-ink,
real upgrade/recovery and write-safe integrations stay open. Publication is
asked separately; do not create a public RC/tag without the answer. Exact
automated/sealed/native/package/source/history results follow in TESTING and
`test-results/rc1-20261102/`. Prior public releases must remain immutable.

The user separately answers "Publicera RC1 efter tester": explicit GitHub
preview prerelease authorization, not stable 1.0 or a device/server install.
Candidate `66410c3b` / ZIP `dfc2cced` (9,430,364 bytes) passes both full scripts
(134 Python/four inherited skips, 102 root files, 542 Bookshelf/zero failures/
three inherited skips, 13 SimpleUI files), 43 catalogs, 1,164 syntax files,
405 identities, both sealed roots/native supplements and actual Beta 5/9/28/29
upgrade/restart/rollback/recovery/external-snapshot/cleanup. Exact optimized
source/manifest/2,000-path, unchanged runtime/pins/bootstrap/assets/languages
and five-reference mapping checks pass. Initial 14 outgoing blobs exclude held
artwork; Gitleaks finds no secrets. Monitoring removal `ffd6b56b` is pushed;
runtime CI **41396006527** and Inspiration watch **41396007373** pass. Next:
audited main/tag push and exact-byte draft/public/channel/old-tag/release checks.
Do not rebuild candidate bytes for verification-only documentation receipts.

**Publication completed 2026-11-02 06:05:57 UTC.** Audited main `a7781a9e`
and exact candidate tag `v1.0.0-rc.1` -> `66410c3b` are pushed. Main/tag CI
**41397184439 / 41397184468** pass both matrix jobs. Existing draft
**431117603** is recovered by numeric ID after a draft tag lookup returns 404;
no duplicate creation/replacement. Downloaded draft assets match sealed bytes
before publishing that same release as preview prerelease, not stable/latest.
Anonymous public ZIP/checksum match `dfc2cced` / 9,430,364 bytes; asset IDs
**700697376/700697377**. Preview selects RC1; stable remains absent. All 83
previous releases and 139 old tag refs are unchanged. Native actual Beta
9/28/29 installers then pass discovery/download using the public HTTPS files,
activation/restart/code rollback, interrupted recovery, external snapshots and
obsolete-runtime cleanup. Public dist now matches RC1, not an earlier beta.
Verification receipts do not rebuild or move the immutable candidate/tag/assets.
Feature freeze remains active; all physical acceptance gates stay open. No
device installation, real-book sync mutation or server deployment is performed.

## 2026-11-02 — retire unavailable Bookshelf-OS inspiration source

User asks to remove Bookshelf-OS from monitoring after agreeing to the RC1
direction. Fresh GitHub API returns 404 for `taiminator/Bookshelf-OS`; report
unavailability, not an unproven deletion/private-state diagnosis. Prior
Inspiration watch `41282377404` fails fetching this source. The separately
mentioned Upstream watch failure `41393454748` is a stale-main publication
guard, not Bookshelf-OS. Remove only that one entry from the export-ignored
inspiration manifest; preserve all five other references/pins, generic release
signature support and historical design attribution. Local category-card
settings/quick controls remain unchanged. Eleven offline monitor tests pass,
including one-time dashboard removal without duplicate comments; a fresh
read-only collection of all five retained references succeeds. No code/assets
from any reference are imported or removed. RC version/publication is a
separate step; physical testing is unavailable with the current empty ADB list.

## 2026-11-02 — reviewed Bookshelf module-documentation merge (main push only)

User requests "Merga upstream" from clean `f0769cd9`, including the previously
approved local status-reporting follow-up. Fresh read-only collection at
05:07 UTC finds exactly two missing Bookshelf commits, `c6cb8c1d` and
`b512cd906cc494cc8d32ed6b9bdb582c12fe1078`; SimpleUI `fdf83c7d` has none.
Review of both commits and their full net diff finds only
`micromodules/README.md` changes: first release for module APIs, shelf rendering
surface and the default/exception sizing responsibilities. No runtime code,
new file, dependency, migration, license, asset or native hook changes.
Unsquashed subtree import `1882a227` is clean on
`maintenance/upstream-20261102`; integrated pin advances separately, original
fork provenance stays intact. C01-C11 and all hosted adaptations are retained.

The outgoing maintenance result also includes `e3f2ce14` / `f0769cd9`, the
status-reporting change tested in the preceding entry. No new implementation
is added during this merge. All languages/assets, API-1 limits/bootstrap,
installed paths, reading/settings/sync/patch owners and VERSION/public Beta 29
bytes stay unchanged. Scope is the standing audited main push only: no tag,
release/OTA channel, device installation or server deployment. Evidence and
final local/sealed/native/package/history/secret checks are recorded in TESTING
and `test-results/upstream-20261102/`. Physical reporting-view acceptance and
the actual causes of this device's 469 skips remain open.

Candidate `c2237ca3` / private ZIP `be284f81` (9,423,713 bytes) passes both
full scripts, 43 catalogs, syntax/module identity checks, both sealed roots and
native input/Trapper/span/SQLite/EPUB/UIManager/night/contrast suites. Importer
28-case supplements retain all 1,080 baseline decisions. Native Beta 5/9/27/28
installer scenarios pass upgrade/restart/rollback/recovery/snapshot/cleanup.
Exact source/manifest/path/provenance/artwork checks pass at the old 2,000
API-1 files. Public dist/checksum `60fc00b3` are restored. Initial outgoing
audit covers 17 blobs; Gitleaks reports no leaks in five non-merge commits.
Fresh watch finds no missing commits in either component. No runtime change
versus pre-merge `f0769cd9`, apart from the documented source pin/docs. The
verified result proceeds to the standing main push; no publication/device/
server action or new measured speedup is implied. CI/push receipt follows.

Audited fast-forward `78e67985..cb976654` to `origin/main` completes,
including the earlier status-report implementation. CI **41392861973** passes
both Lua/LuaJIT matrix jobs, complete suites/translations/package and Linux
native OTA verification. Upstream-watch **41392861974** passes. Source/hash/
history/secret and public-dist checks pass again before the push. This receipt
is documentation-only and never rebuilds the candidate archive. No new beta,
tag/OTA channel, device/server action or physical acceptance is implied.

## 2026-11-01 — local reading-status result reporting follow-up

After Beta 29, user reports "0 updated, 469 protected or conflicting" and
approves clearer categories/details. Start at clean `78e67985`, branch
`fix/status-import-report-20261101`. Reporting changes only: keep S.decide's
existing status decisions, canonical fast path and every parent publication
guard. Separate newer-local conflict from same-day/missing/invalid-date
protection, missing file/sidecar, uncertain identity and mid-check changes.
Local-equal and canonical-server-unchanged are separate; neutral/absent server
rows are not conflicts. No new API, remote write, EPUB/catalog work, sidecar
repair or settings migration. Counts persist under the existing account-scoped
key; bounded basename/reason samples exist only in the current session.
Read-only native viewer has SV/EN labels; legacy totals request a new check.

No version/pin/bootstrap/artwork/installed-path changes or upstream merge.
No push, release, server deployment or device installation is requested here.
Beta 29 public assets remain immutable. Automated/package results and physical
acceptance gaps are recorded in TESTING and ignored local evidence under
`test-results/status-report-20261101/`.

Candidate `e3f2ce14` and private ZIP `10568ac9` pass both complete scripts,
all 43 catalogs, 1,164 syntax files, 405 identities, both sealed roots and native
input/Trapper/span/SQLite/EPUB/UIManager/night/contrast supplements. Importer:
26 normal / 28 supplemented tests; 1,080 status/date combinations retain exact
Beta 29 decision/legacy-reason returns. Exact optimized source/manifest checks
pass at the unchanged 2,000 API-1 paths. Only the adapter, owned SV translations
and four documentation files differ in the ZIP. Bootstrap/version/pins/assets/
components and all public Beta 29 dist/checksum bytes stay unchanged. Seven new
blobs exclude held artwork. Verification-only documentation does not rebuild
the private same-version archive. No push/publication/device/server change;
native TextViewer delegation is headless-tested, physical Close/Back/scroll and
the actual causes of this device's 469 skips remain unverified.

## 2026-11-01 — explicit Beta 29 publication request

After the Bookshelf 6.2.0 merge/push and explicit disclosure of outstanding
physical Bigme checks, the user requests "Publicera ny beta". Prepare version
`0.1.0-beta.29` from clean/pushed `86f65e71`. No further upstream import or
implementation: exact Bookshelf `78f582fd`, SimpleUI `fdf83c7d`; existing
runtime and receipt CI **41351394477 / 41351698356** and watch **41351394509**
pass. Only VERSION and SV/EN release/presentation/verification notes change.
All C01-C11 behavior, defaults, 2,000 installed paths, stable bootstrap,
artwork and external reading/sync/patch owners remain. No device/server
change or status-import opt-in. ADB is empty; new visual/timing acceptance
remains open. Use a new immutable prerelease, never replace public Beta 28.
Exact automated/sealed/native OTA/source/history, CI/draft/public/channel
and previous-release immutability results are recorded in TESTING below.

Candidate `98be962a` seals as ZIP `60fc00b3`, 9,414,999 bytes, the same
2,000 API-1 paths. Both complete Lua/LuaJIT scripts, 43 catalogs, sealed roots
and native input/Trapper/span/SQLite/EPUB/night/contrast checks pass. Native
old-installer Beta 5/9/27/28 upgrade/restart/rollback/recovery/snapshot/cleanup
scenarios pass. Optimized source/manifest/path/bootstrap/artwork/history/secret
audits pass; both pins are current. Verification-only documentation never
rebuilds the exact candidate archive. Main/tag CI and draft/public byte checks
remain separate publication gates; no physical acceptance is implied.

Audited main `48234e73` and annotated tag/source `98be962a` are pushed; CI
**41354378033 / 41354377995** passes all four matrix jobs. Draft **430882883**
is downloaded/byte-checked, then published **2026-11-01 21:59:45 UTC** as
`v0.1.0-beta.29`. Anonymous public assets match `60fc00b3`; preview selects 29,
stable remains absent. Public-byte native OTA from Beta 9/27/28 passes upgrade,
restart/rollback/recovery/snapshot/cleanup. All 82 earlier releases and 137 old
tag refs are unchanged. Final source/history/secret audits pass. Receipt-only
documentation does not rebuild the archive. No device/server change; physical
visual/timing acceptance stays open. Runtime defaults and sync owners remain.

## 2026-11-01 — reviewed Bookshelf 6.2.0 merge (main push only)

User requests "Merga upstream" after Beta 28 and the separate server work.
Start at clean `c4e4fbab`, exact Bookshelf pin `0d976875`; review all 23 new
commits through `78f582fd8e4f2612b2d41498e6878af90d30f31e` (6.2.0).
SimpleUI `fdf83c7d` has no missing commits. Unsquashed subtree merge `dc77c11a`
retains ancestry. Conflicts in color/series/spine/widget/catalog/tests combine
new RGB/contrast/footer behavior with existing OrbitUI presentation contracts.

Incoming changes: opt-in cover/ornament/spine contrast and wallpaper contrast/
brightness; Show/Hide/Invisible footer; reduced menu/theme refresh flashing;
slider outside-tap commits/swipe routing; robust dynamic shortcut toggles;
minute hooks for configured shelf modules; current calibre wording/help; tighter
opening-book repaint and stale-wallpaper/menu-owner guards. No new artwork,
fonts, dependencies or removals. Existing Home/Manga/profile, custom series
art/aspect/cache, footer scale/margins, dock, BookOrbit/MAL/patch and sync
ownership remain intact (C01-C11).

Separate hosted adaptations acquire/release the shared TouchMenu hook with
the real host lifecycle; later external wrappers survive and captured released
hooks are inert. Async minute refresh expires on hidden/replaced/closed shelf.
RGB rounding retains software inversion and error-safe nested restoration.
Invisible footer capture includes negative margins and frees/restores on errors.
The upstream all-picker swipe check also covers our custom footer font/margin
dialogs and folder menu; these now use the same outside-swipe routing, while
keeping taps and swipes inside the dialog with its native handler.
Two new helpers are exact-source lazy entries in the existing registry, not
new installed paths (22 entries, 405 identities). New help/search is SV/EN;
image defaults remain unchanged, no raw/disk artwork rewrite.

Verification evidence: `test-results/upstream-bookshelf62-20261101/` (private).
Full Lua/LuaJIT, sealed/native input/raster/contrast/SQLite, exact source/path,
older-installer and outgoing history/secret gates are recorded in TESTING as
they complete. No new beta/tag/OTA/device/server change. Public Beta 28 bytes
are immutable; any same-version development candidate is test-only and public
dist is restored afterwards. Physical Bigme visual/timing checks remain open;
less flashing is an expected benefit, not a measured device benchmark.

Final runtime candidate `b3fd8887`, private ZIP `5ff334e2`, 9,410,973 bytes,
same 2,000 API-1 paths. Both full scripts pass (133 Python/four inherited skips,
102 root files, 542 Bookshelf suites/zero failures/three inherited SQLite skips,
13 SimpleUI files), plus 43 catalogs, both sealed roots and native min/current
input/Trapper/span/SQLite/EPUB/night/contrast checks. Native OTA scenarios from
Beta 5/9/26/27 pass upgrade/restart/rollback/recovery/external-snapshot/cleanup.
Source/manifest/path/bootstrap/artwork/history/secret audits pass; both upstream
pins are current. Public Beta 28 dist is restored byte-for-byte. Full results
and exact hashes are in TESTING. Only a standing verified main push follows;
no beta/tag/OTA release or server/device changes are included.

Audited fast-forward push `c4e4fbab..c5656b02` to `origin/main` completes.
Upstream-watch **41351394509** succeeds. Runtime test/package/native-OTA CI
is recorded at [41351394477](https://github.com/komadorirobin/orbitui.koplugin/actions/runs/41351394477).
The receipt is documentation-only and does not rebuild the private candidate
or alter any public beta asset, source pin or installed reader/server.

## 2026-11-01: separately approved companion status server deployment

User requests publishing and deploying the read-status server extension after
Beta 28, then approves Littex as the modified build name with BookOrbit
attribution. Extras v0.3.0 at `644640a8` publishes 19:52:52 UTC; six CI jobs
pass. The existing installation's legacy-0101 undo source is retained exactly,
with status-only API and Littex/full-source notices added as `819daf51`.
No migration or generic-0132 replacement. Fresh backup restoration verifies
177 exact table fingerprints. Isolated native undo DB tests and status API
acceptance pass; production loopback/public HTTPS acceptance preserves all
12 protected reading/book/migration tables. Deployment is healthy at
19:54:13 UTC; full receipt/source hashes are in Extras VERIFICATION.md.
No reader installation, importer opt-in, physical device acceptance or remote
reading-status/Hardcover test mutation. OrbitUI documentation is updated in
SV/EN; runtime, VERSION, pins, tags and all published Beta 28 bytes stay intact.

## 2026-11-01 — reviewed OPDS publication-year merge / Beta 28 preparation

User explicitly requests upstream merge and subsequent publication. Fresh fetch
finds Bookshelf master `0d976875c47f786c1a6df55591f36fb3153554b6`, two commits
after `c686f5a3`: `220b2e5b` and PR merge `0d976875`. SimpleUI remains
`fdf83c7da73e6fa82c4ad02efa84a0dad3733541`, zero pending commits. Complete
diff is one runtime helper and its existing test file. Unsquashed subtree import
`ceb86a6d` is clean; pin advancement is separate from that import. OPDS catalog
records gain publication year with date-field precedence, unset-date rejection
and edition-merging preservation. No local contract C01-C11 is relaxed.
No new installed file/module, migration, artwork, bootstrap, settings, native
hook, external patch or sync-owner change. Home/Manga/custom behavior stays.

Beta 28 also includes local status-import source `f3aa3ff6`, opt-in OFF, with
the C05 conflict/Undo/atomic/canonical-ack protections intact. Its separate
BookOrbit Extras/API extension stays LOCAL and UNDEPLOYED; this OrbitUI release
does not make an unextended server support status import. ADB has no devices;
fresh physical OPDS/status/timing acceptance remains open. Full/sealed/OTA,
outgoing-history/secret, publication approval and public-byte checks follow.

The user explicitly approves publishing after automated tests despite no fresh
Bigme acceptance. Exact candidate `e9d3e084` seals as ZIP `3fd75c19`, 9,376,824
bytes, unchanged 2,000 paths. Both full suites, all 43 catalogs, sealed root/
native dialog/input/raster/SQLite/status checks and four older-installer OTA
scenarios pass. Source projection, retained security adaptations, full outgoing
held-art and gitleaks audits pass. Read-only watch finds zero missing commits
for both components. Keep the exact tested ZIP across documentation descendants.
CI/draft/public verification remains separate; no device/server deployment.

Audited main push `f0665548` and exact annotated tag `v0.1.0-beta.28` at
`e9d3e084` complete. Main/tag CI **41337249777 / 41337305703** passes all four
matrix jobs. Draft **430776228** is downloaded and byte-verified, then that
same prerelease publishes **2026-11-01 18:38:40 UTC**. Anonymous published
API/ZIP/checksum match `3fd75c19`; preview selects 28, stable remains absent.
All 81 earlier releases and 135 earlier tag refs are unchanged. Native public-
byte OTA from Beta 9/26/27 passes install/restart/rollback/recovery/external
snapshot/cleanup. No public bytes are rebuilt for verification-only notes.
Bigme/Boox OPDS/status acceptance remains open as explicitly approved, with
the importer OFF. Extras `ab47cd2` remains local/unpushed and no server is
deployed. Existing Home/Manga/series/ornament and BookOrbit/MAL/patch behavior
is retained; no measured device performance benefit is claimed for this merge.

## 2026-11-01 — optional BookOrbit status import, local follow-up

User says Kör to the optional deferred status-check proposal, then explicitly
approves a local read-only API extension in BookOrbit Extras. Start at
`27db18a4`; preserve Beta 27 version/dist, artwork, both upstream pins and all
2,000 runtime paths. No push, release, upstream merge or server deployment.
Status checks are off by default, delayed after paint, throttled 15 minutes
and restricted to saved current-account native matches. GET batches of 200,
nonrepairing child reads and parent-only bounded atomic publication preserve
positions/history/rating/review. C05 records canonical acknowledgements to the
existing sync owner, stale/Undo/local-day conflicts and no new remote writer.
Settings and help are SV/EN. Normal navigation refreshes invalidated caches;
there is no forced expensive Manga/Home rebuild. Exact source API extension
targets BookOrbit 3.6.0, requires no migration and composes with existing
undo/tags through the checked helper. It is not deployed or published.
Focused client/native-source, timezone and exact-server tests are described in
TESTING. ADB is disconnected, so physical timing/layout/acceptance remains an
explicit release gate, not a claimed result.
Local runtime `f3aa3ff6`, Extras `ab47cd2`, server implementation `6cb2feb2`.
Private ZIP `6ad7b4b8` preserves the exact 2,000 API-1 paths; source/hash/held-art
and secret checks pass. Public Beta 27 `7f4d19ba` and both upstream pins stay
unchanged. Do not publish this same-version validation archive.

## 2026-11-01 — all-library tag-index manager and Beta 27 preparation

User explicitly approves the separate index manager, followed by push and a new
beta containing all pending OrbitUI work. Start at `7e19c814` on
`fix/beta26-acceptance-20261101`; no extra upstream import or server deployment.
Preserve both pins and the exact 2,000 installed paths. The index manager under
Settings > Bookshelf is passive until an explicit action, scans all configured
EPUBs without the search result cap, and supports cache-aware Update, confirmed
Reread and Pause/Continue after restart. A scalar disposable journal and per-file
run markers retain completed forced reads while revalidating changed inventory.
Do not trust a cursor, erase caches, open books, change sync ownership or turn
standard subjects into BookOrbit tags. All controls/help are SV/EN. Invalidate
derived chip snapshots after indexing and same-stamp explicit rereads. A result
list's full-reread action now opens the global manager; its own 400-hit display
limit remains unchanged. Tests/release/device evidence follow in TESTING.

Clean first implementation `82fbd7e7` passes full/package checks; focused device
inspection finds an irrelevant search strip and a nil-enabled Continue button.
Final `617848a8` removes that strip, returns explicit false and shortens wrapped
help. Rebuild only this unpublished candidate, never Beta 26. Final ZIP
`7f4d19ba` / 9,359,164 bytes keeps all 2,000 paths. Both final full suites,
43 catalogs, sealed native/input/archive/raster and seven real SQLite cases,
source/held-art/secret and local old-installer OTA gates pass. Bigme accepts the
exact final slot with original `6df633e0` rollback; 2,000 hashes pass before/after.
Actual all-profile Update/Pause/Continue after restart, portrait SV layout,
confirmation/Cancel and Home/Quit pass with the real 3,341-file inventory. Never
claim full completion, a full forced reread, repaint stress, chip/UI/English/
Boox or 1.0 acceptance. Reading/sync/history state is restored/verified and the
diagnostic is inactive; keep only disposable index progress and normal caches.
Public push/draft/CI/download/OTA verification follows without rebuilding bytes.

All pending work is pushed to `origin/main` at `fd70572a`; annotated
`v0.1.0-beta.27` points to exact candidate `617848a8`. Main/tag CI
**41322288961 / 41322288865** passes all four jobs. Draft **430677833** and
anonymous published downloads match ZIP `7f4d19ba` and its checksum. The draft's
tag REST lookup initially returns 404; recover the existing draft through its
listed ID instead of creating a duplicate. Publish that same prerelease at
2026-11-01T15:44:00Z. Native anonymous public-byte OTA from Beta 9/26 and the
actual local index candidate passes install/restart/rollback/recovery/external
snapshot/cleanup. Preview selects 27; stable remains absent. All 80 prior
releases and 133 prior tag refs remain immutable. No rebuild for these
verification-only notes, no further import or server deployment. Exact tests,
device preservation and open acceptance limits remain in TESTING.

## 2026-11-01 — smart offline tag chips (local first stage)

User approves the proposed first stage at `b99d32c2`: hold a local EPUB tag to
save a named chip in an existing library, combine literal tags with AND/OR and
choose selected-library/all-local scope. No upstream merge, push/publication,
new beta or device install is inferred. Keep the prior installed candidate and
public Beta 26 untouched. No new installed path, component edit/pin, schema
migration, library root, BookOrbit API, file/tag/reading-data write or sync owner.

Host adapters/core add a guarded draft editor and registered local source. Reuse
native explicit-path sorting/filtering/page/cover/opening and existing Home
pinning. Saved query settings and bounded disposable membership snapshots are
separate. Render reads only saved stat-validated matches; a visible chip schedules
a throttled, incremental cache-only check. Missing/changed EPUBs need explicit
Update, which uses the existing progressive Stop/Refresh modal and retires the
automatic check. One parameterized index pass evaluates up to 16 tags, not one
archive scan per tag. Indexed/400+ labels and help disclose partial membership.
All controls/help are SV/EN; server-only tags remain a separate optional source.
Reader return/shared search, stale owners, scope changes and cancellation have
focused regressions. TESTING records final suite/package evidence and open
physical font/touch/latency/reader acceptance, not a measured device speedup.

Implementation `9bd76331`; sealed private validation ZIP `969b908f`,
9,351,377 bytes. Both complete interpreter suites and final 100-root reruns,
43 catalogs, both sealed focused/retained 11-suite runs (12 chip/30 native EPUB
cases), six sealed actual-SQLite cases and source/hash/path/held-art audits pass.
Same 2,000 installed slots; no public ZIP replacement, version change, device
install or push/release. Physical UI/latency remains open. Documentation-only
descendants preserve the exact tested archive bytes.

## 2026-11-01 — local offline aggregate index and progressive tag results

User approves proceeding after step 1/2; start clean at `56924edc` on the same
acceptance branch. No push/release/import/version/installed-path authorization
is inferred. Host adapter/search/i18n add a lazily opened separate derived
SQLite index, bounded parameterized reads/transactions, stat-checked entries,
durable cancellation successes and an independent fault-generation marker.
Never delete caches, open another feature's database, index remotely, use an
online account, or convert errors into negative cached results. Preserve
existing per-file cache and explicit full-reread behavior. C10 records the
approved offline-only persistence extension, not an online BookOrbit index.

Native search becomes inline-progressive: checked partial matches are explicit,
Stop retains them, Refresh revalidates, and partial opening still checks actual
membership and retires work. Prioritize the clicked local EPUB, never narrow
all-profile scope. Native single-file notices/online BookOrbit remain unchanged.
Both focused interpreter suites and actual KOReader SQLite supplements pass.
Preliminary Bigme native-worker warm 300-path medians 260.1 ->74.4ms (~3.5x),
cache reads 300->1, no archive opens/skips; no enumeration/UI/cold-library claim.
Separate forced rereads are slightly slower with index writes in this experiment.
Full/sealed/physical package gates and final restoration are recorded in TESTING.
Raw configs/evidence stay private in `test-results/tag-index-20261101/`.

First source/ZIP `5148c077` / `01008d9b` passes full/sealed/package gates but
fails actual touch cancellation. All 3,342 local EPUBs are included; the timed
native callback stops honestly at 980 and Refresh reuses successes. Slow Manga
reads plus inline repaint nevertheless keep the 1ms continuation always due in
native handleInput's dirty-task loop, starving actual Stop/Back input. Force-stop
only this test process with no book open/sync paused; do not mark it accepted.
Drain repaint before scheduling the continuation. Unmodified native scheduler
method regression fails old code (three archives before input) and passes the
fix under both interpreters (one then cancellation). Both diagnostics remain
private; corrected sealed/device/normal-exit/restoration evidence follows.

Second local candidate `b9c07cff` / `7631ca9d` drains paint and passes desktop
checks, but fails actual touch again: remaining native/Android frame bookkeeping
can exceed the 1ms gap. It is not accepted; force-stop only this no-book-open,
sync-paused test process, retaining derived data. Reserve 50ms ONLY after visible
updates, leaving no-paint cached batches at 1ms. Strengthen native scheduler
regression with 5ms fixed bookkeeping; it rejects the second source as well.

Final source **`711d507e`**, sealed local ZIP
`6df633e02b10dbad03341e3fd71de94cdac6fb05916b1c5b72a5c7ddaa7c50d5`,
passes fresh full LuaJIT and both final sealed/native root gates (25 tag/five
real SQLite cases); earlier full Lua and 43 catalogs pass. TESTING distinguishes
final sealed Lua from a fresh complete post-window script. Same 2,000 paths
verify before/after; pending=0, known-good `2ac22d61` rollback, public bytes/pins/
bootstrap/assets/version unchanged. Real all-profile query includes 3,342 EPUBs
with the synthetic origin. Actual touch Stop cancels at 1,706 before timeout,
retaining an explicitly partial match. Refresh continues; actual partial tap
retires work and invokes a guard opener WITHOUT reading a document. Normal Home/
Quit passes. Independent index quick_check OK, 1,734 saved rows retained.
Whole-library completion/slow cold Manga/actual reading/panel/rotation/Boox/1.0
stay open. Restore original sync/navigation choices and verify hashes; preserve
only normal patch-check and read-only Hardcover goal-cache refreshes. Existing
history/50-row KOSync queue/BookOrbit state are byte-identical, diagnostics are
inactive, KOReader closed. No push/publication. Verification descendants must
preserve this exact tested archive; do not silently rebuild it.

## 2026-11-01 — offline tag-search cache and scheduling optimization (local)

User approves the staged proposal, beginning with cache reuse and UI-turn
batching before a persistent aggregate index. Branch remains
`fix/beta26-acceptance-20261101`, starting clean at `5ad7d87e`. Only host
integration/search/i18n runtime changes: no component import, pin/bootstrap,
installed path, schema/namespace, asset, version, sync-owner or public ZIP
change. C10 now distinguishes the book-level explicit reread, cache-aware
result-list Refresh and separately confirmed bilingual reread-all. Workers
return an internal cache-hit hint, process up to 32 hits / 8ms per turn, stop
after the first uncached archive attempt, then yield with a positive 1ms timer.
Successful per-file cache entries remain useful after cancellation; errors do
not become empty cached tags. Native progress/current/navigation/scope and
400-result/incomplete/membership protections remain.

Seventeen focused cases, both full Lua/LuaJIT gates and all 43 catalogs pass.
The unchanged long-macOS-TMPDIR fixed-budget fixture limitation is reproduced;
documented TMPDIR=/tmp repeats pass without changing its production code/tests.
Actual Bigme native-worker comparisons alternate the same 300 cached local
EPUBs: median 3734.6 -> 561.9ms (about 6.6x), no archive opens/skips. A separate
30-file forced reread opens every archive on both workers; sequential storage
warmth means it is not a controlled cold-storage speed claim. Enumeration and
modal rendering are excluded. No whole-library completion or 1.0 claim.

Before launch, back up configs and pause both automatic sync owners. No books
are opened; original history/50-row KOSync queue/BookOrbit sync state remain
byte-identical after normal quit. Instrumentation is moved outside patches.
Final source `a936b718` seals to local ZIP
`2ac22d61f6cdd7eeba95e35e7855b7f5479e326d60136bdf6b7bf19e391521d5`.
Both sealed-root interpreter gates and package checks pass. All 2,000 paths are
fully staged/verified before activation and again after normal quit. Bootstrap
accepts pending=0; preceding local acceptance fixes remain rollback and public
26 stays retained/immutable. A temporary isolated two-fixture catalog verifies
the exact candidate's native SV result/Refresh/confirmation-cancel/confirmed
reread/Close routes without opening a book or altering the live repository;
it is not full-library/rotation/hydration acceptance. Diagnostics are inactive.
Original sync flags and lastdir are restored/hash-verified, retaining only the
normal patch-manager check timestamp; existing history/queue/sync state remain
byte-identical. KOReader is normally closed with the local candidate installed.
Independent old-sealed semantic counterfactuals reproduce both cache/timer
regressions; the initially misrouted counterfactual is discarded. More evidence
and limits are in TESTING and private `test-results/tag-performance-20261101/`.
No push, release, upstream merge or aggregate index is performed/authorized by
this first step. Preserve the immutable public Beta 26 archive.

## 2026-11-01 — Beta 26 verified publication

The user's explicit requested sequence is complete: external Undo fix published
first in Ereader and BookOrbit Extras 0.2.1, then reviewed Bookshelf 6.1.1 merge,
audited main/tag push and OrbitUI Beta 26 publication. The exact sealed source
and annotated tag are **`96e10fbf9e7b4703810f87908df39a9da7bc2229`** /
**`v0.1.0-beta.26`**. The release is a public **prerelease**, not a stable OTA.
No prior tag/release bytes are replaced. SimpleUI has no new commits.

Both complete Lua/LuaJIT gates pass: 133 Python tests with four existing
optional skips, 98 root Lua files, 533 Bookshelf suites with zero failures and
three normal native-SQLite exclusions, 13 SimpleUI suites, 1,149 syntax checks
and 403 module identities. All 43 catalogs pass. The new self-sizing picker
regression fails against the prior modal and passes on actual full native
refresh, including portrait/landscape/Bigme-sized room. The first desktop pass
used macOS's long temp prefix, making the upstream fixed 400-byte cache fixture
exceed its budget; both full runs were repeated with the already documented
`TMPDIR=/tmp`. The unchanged focused cache suite passes 27/27. No production
budget/assertion/skip was changed to hide that environment failure.

All-root sealed checks run in both interpreters. Minimum/current unmodified
Trapper/TrapWidget/VerticalSpan and native input/modal owners, real EPUB archive
reading and grey/RGB/CBB/software night/tilted-cover supplements pass. Actual
native installers from Beta 5/9/24 and the previously device-tested local Beta
25 validate full hashing/extraction, missing-module rejection, activation,
restart, code rollback, truncated downloads and retained-data cleanup.

Sealed ZIP SHA-256:
`6800190ab077407f2fa5d42bc276ee52fdcb6ca33b44441a389fe1571f92817d`.
**9,316,969 bytes / 27,516,914 expanded**, unchanged 2,000 API-1 installed files;
manifest SHA-256 `121d3dba65fed25ef35e6687b77e32d5a018574068c3274fe084cb31c6e3b4a9`.
Exact Git-source projection (including only the documented PO transform), old
path equality, bootstrap/assets/module-map/provenance preservation and outgoing
held-bitmap/secret audits pass. All 75 candidate outgoing blobs are checked for
the held image hash; Gitleaks reports no secrets. All resources/languages remain.

Main CI **41290954328** and tag CI **41290954313** pass all four jobs at that
exact source, including packaged native OTA. Upstream watch **41290954329** also
passes. Draft and public asset downloads, sizes and GitHub digest metadata match
the tested ZIP/checksum byte-for-byte. Live anonymous LuaSocket/LuaSec native
upgrades from Beta 9/24 and the actual local Beta 25 also pass. Preview selects
26; stable remains absent. All **79** earlier releases/assets and **131** old
remote tag refs remain unchanged. Evidence is ignored under
`test-results/beta26-20261101/`; no private reader settings/logs are published.

The final merged package has not been installed or newly benchmarked on the
disconnected Bigme. Prior measured first-Manga improvements and physical menu/
app-picker checks remain valid evidence for their earlier exact candidate,
not a new whole-device certification. App-edit persistence, metadata refresh's
extraction/filter result, deep menus/rotation/sleep and broader Boox acceptance
remain open. The explicit publication request supersedes the older publication
pause, not those evidence limits. Existing profiles, fast close, patches and
BookOrbit/Hardcover/MAL owners are retained; no server, cache, settings or reading
history is reset. The external same-cover Undo fix does not revive the earlier
done opening. These verification-only descendants do not rebuild the tagged ZIP.

## 2026-11-01 — requested Bookshelf 6.1.1 merge and Beta 26 publication preparation

User explicitly requests: publish the Undo fix first, merge upstream, then push
and publish the next OrbitUI beta. The external fix is already public in the
Ereader catalogue (`30ded4e`) and BookOrbit Extras 0.2.1 (`4c7e1b2`), with exact
uploaded-byte checks. No BookOrbit server or earlier history is changed.

OrbitUI starts clean at `480dc52b` on `release/upstream-beta25-20261101`.
Bookshelf master advances from `7ff93b9d8fb11194701440bcafd366002745cb01` to
**`c686f5a36af134e778e8e1172be75ead76b08168`**, release **6.1.1**. The complete
two-commit/five-file diff is reviewed: one self-sizing editor-picker height fix,
its three test updates and the component version. Unsquashed subtree merge
**`f27d98fa`** has no conflicts. No SimpleUI commits are pending; retain
`fdf83c7da73e6fa82c4ad02efa84a0dad3733541` and both original fork provenance pins.

Affected contracts: C07/C10 picker layout, with C01–C11 otherwise retained.
Native picker pages ask for their own card area, bounded by screen room below
the editor top, instead of inheriting a short front page. Preserve OrbitUI's
stateless pager cleanup guard, custom category-card presenter, fonts, profile/
chip/menu ownership and bounded work. No runtime/module/path, resource,
bootstrap/API, dependency, preference or data migration is needed. The extra
host test executes actual native refresh at portrait/landscape/Bigme sizes.
The runtime updater test's explicit component version becomes 6.1.1; no
failure exclusion or compatibility check is weakened.

VERSION becomes **0.1.0-beta.26**. Beta 25 was local only; 26 permits the
installed local test build to upgrade without replacing same-version bytes.
This includes all prior local Android-app customization, metadata-safety,
measured first-profile library optimizations, quiet-input forwarding and
single-page category-card fixes. Existing public releases remain immutable.
The user now explicitly authorizes publication despite the recorded remaining
device checks; no claim of complete metadata/app-edit acceptance is made.
ADB currently lists no device. Final tests, exact sealed digest, audits,
draft/public checks and CI results will be recorded after running them.

## 2026-11-01 — measured Bigme library opening and menu pass (local)

Final tested candidate is **`6271a6f296b2b62368f2944d3b1d7699d3efdaf1`**.
ZIP **`443fa966cde4df35ce86126b5dd23d9c3c1e04efe68244b8d080eab7af267c4d`**,
**9,310,576 bytes / 27,499,914 expanded**, unchanged 2,000 installed paths;
manifest `8c0f1c53661ac8b79ce278c94003e344cdfe6414199f030d160c5c8283e107a9`.
Both complete interpreter gates, 43 catalogs, sealed-root/native input/EPUB/
raster, minimum/current full Trapper/TrapWidget/VerticalSpan and actual Beta
5/9/24 native OTA/recovery/rollback/cleanup pass. Exact source, bootstrap,
pins/resources and outgoing secret audits pass. Device hashes all 2,000 files
before activation while KOReader is stopped; final bootstrap pending=0,
b9d423f2 previous retained. One earlier staging attempt overlapped extraction;
no process was launched, the selection was restored, incomplete files retained
outside the runtime area, and the extraction repeated/fully verified before
activation. Do not describe that interrupted inventory as a pass.

Uninstrumented first Manga profile visits: baseline median 15,760 ms (n=3),
optimized 6,175 ms (n=3); old-runtime A/B/A control 14,887 ms. Fresh Library
first matched order 1,669 -> 732 ms (n=1 each). Warm Manga 215 -> 227 ms median
is not a speed gain. Background metadata invalidation still needs 5,902 ms.
See TESTING for sample ranges/exclusions and why later faster UI smoke is not
a comparable benchmark. No cache clearing, resolution loss, RAM or physical
panel-refresh claim. Temporary observers are outside patches before final tests.

Final physical menu review verifies all five category cards, destination pages
and Back; Android app-module hold, retained choices/Settings target, real UTF-8
picker/cancel; Quick Controls settings/status-area entry and Wi-Fi/Battery
Close. No app-list/light/network/debug preference edit. Deep menus, English
device switching, app-edit persistence and metadata-refresh result acceptance
remain open. Ereader Patch Manager input interception and native date/power
wording are recorded as follow-ups, not silently changed external behavior.
Normal OTA cleanup removed 4,253,088 obsolete code bytes, retaining protected
active/rollback versions and host archives. No push, tag, release or OTA change.

A menu-exit test accidentally opened a local book at its cover; reflow reopened
the same file. Reading statistics/history and automatic sync may reflect that
session. The installed undo record is registered/done, so Undo is unavailable;
no manual data reset is attempted. A user question requests direction for a
targeted repair. Keep private titles/paths/settings/identities in ignored
evidence only; do not assert that the opening was undone. Documentation-only
verification descendants do not rebuild the exact candidate above.

Physical menu review of `9ae7cb15` finds a real settings-card fallback:
one-page native pagination returns a stateless VerticalSpan without `free`.
Guard only that provisional pager cleanup; containers still free normally.
Correct the primitive fixtures to match native spans rather than giving every
widget an invented cleanup method. The old call fails the corrected fixture;
SV/EN, rotation/paging/Back and repeated refresh are retained. Optional full
unmodified minimum/current VerticalSpan coverage supplements the actual native
LibraryModal tests. Full suites and final device retest follow this small fix.

The read-only temporary trap observer identifies a second silent DROP worker
in the separate Ereader Patch Manager startup check. Do not modify that plugin
under this OrbitUI task or claim its first-tap issue fixed. OrbitUI's own quiet
worker does physically forward the canceling input; the unrelated topmost
worker can still consume a tap. Remove the observer before comparative tests.

The first sealed performance candidate `7a19786c` (ZIP
`c33b93ab2a86790dc320e03a5a3a848331153abbe8296db8f6cb552a4296ce88`)
passes complete Lua/LuaJIT, all catalogs, sealed/native and exact 2,000-path
source checks. It is physically accepted by bootstrap. Uninstrumented first
Manga opens fall from 15–17 seconds to 6.2 seconds; an A/B/A return to the old
accepted runtime takes 14.9 seconds again. Covers, count and geometry match.
Warm Manga is not measurably improved, and a later metadata-refresh invalidation
still needs a fresh ~5.9-second derivation. Retain those limits in reporting.

The control also exposes a separate first-input bug: automatic silent obsolete
runtime cleanup passes `false` to native Trapper, whose invisible TrapWidget
drops the tap used to cancel its worker. Pass `nil` for quiet work instead:
native invisible-resend mode cancels/reaps the same worker, closes its FD and
forwards the original input once. Visible download cancellation stays modal.
No cleanup validation/deletion policy, bootstrap, IPC or setting changes. The
new regression fails with the old call; full unmodified v2025.08/current native
Trapper and TrapWidget pass Tap/Hold/Swipe/PanRelease and visible-cancel checks
under Lua and LuaJIT. Actual first-input/device verification follows below.

User explicitly starts the proposed overnight ADB performance pass and provides
the new device connection. No upstream merge, push, tag or release is requested.
Start clean at `76876d44` on `performance/bigme-library-20261101`. Existing
accepted shortcut-only Beta 25 code remains the measurement baseline; the
newer app-management build has not yet been staged. Device is charging and
KOReader was stopped, so start normally; do not force-stop a live reader.

Uninstrumented first Manga opens take about 15–17 seconds, most of it metadata
preparation. Warm rebuild loops are roughly 0.2 seconds. Temporary read-only,
fixed-label method/syscall instrumentation shows a 4.8-second counterfactual
grid-label fetch and a second 3.2-second derivation of the same ~2,600 Manga
records for series boxes, including thousands of repeated custom-metadata
sidecar probes. Move the diagnostic patch outside `patches/` before final
comparisons; no permission, system setting or reading-data write is involved.

Host-owned sharing retains at most 4,096 immutable text derivations for 60
seconds and one raw batch identity. Return independent deep copies to existing
per-root maps, preserving scope, native providers, custom metadata and status
ownership. Reset on native invalidation/ready/forget operations; row identity
changes and expiry force a new derivation, failures never populate the pool.
The component producer gets only an optional callback; standalone behavior is
unchanged. Native counterfactual label measurement asks for light records,
skipping recursive folder collage/cover candidates it never paints, and
restores prior transient flags/cursor even when the protected pin catches errors.
No new cache files, runtime paths, bootstrap, source pins, resources, safety
preference, profile layout or synchronization owner changes. Three untranslated
main-menu labels observed on device get Swedish text; English and personal
saved action labels remain unchanged. Eight new regression cases pass both
interpreters; complete/sealed/package/device checks are still in progress.

## 2026-10-31 — user-selected Android apps through module long-press (local)

The user explicitly asks to add/remove personal apps through a long-press on
the module. Start clean at `d1798813` on the existing unpublished Beta 25 fix
branch. No upstream merge, push or public release is requested by this step.
The previous metadata/shortcut candidate remains the last tested device code;
its metadata-result acceptance stays open. ADB currently lists no device, so
do not claim this new app-management code has been installed or tested there.

Keep stable module ID `app_launcher`; translate its title to Android apps /
Android-appar. Reuse the native SimpleUI module hold/release/settings window,
without a global touch hook or changing settings-on-hold. Its new Apps page
has Add app, stable-package app pages for rename, exact named before/after
neighbours and confirmed Remove from module (never uninstall). Live numbered
positions avoid making the user leave an app page to discover its new order.
An empty module remains visible/holdable and tappable for configuration.

SUISettings owns one device-local selection shared by this module's Home/custom
pages. Lazy reads copy/validate in memory; explicit edits alone persist it.
Retain the legacy six choices on already-enabled modules, including custom
pages. The first explicit enable of a new module seeds an empty list instead
of Robin's personal defaults; saved empty remains empty after restart. Preserve
the existing global Settings-destination key, including removing/re-adding its
app shortcut. No account, book data, cache reset or existing layout rewrite.

App discovery is an explicit public MAIN/LAUNCHER PackageManager query only
when Add app opens, with per-item and outer JNI frames, cleared exceptions,
UTF-8 byte conversion, package deduplication and bounded results. No private
activity launch, APK modification, permission grant or shell workaround.
Android filtering/failure has a manual package-name fallback, not invented
results or silent selection. No installed-app inventory in logs or telemetry.
Selected apps are capped at 128; responsive single-row pages avoid overflow
in narrow bento cells, request only visible icons and never persist page turns.

The existing module file holds this component-local implementation to retain
the full 2,000-path API-1 budget. No new module identity/helper file, bootstrap,
asset, upstream pin, external userpatch or synchronization-owner change. All
new labels/help/errors have English source and Swedish catalog entries.
Twenty-one actual full-module/menu/widget/JNI-boundary cases pass Lua/LuaJIT,
covering legacy/fresh/empty/restart, cancel/invalid/stale callbacks, duplicates,
native discovery/exception/frame/UTF-8 handling, max count, paging/narrow widths,
unchanged launch targets and the earlier Developer options choice. Full/sealed/
catalog/package/source/history checks and exact local candidate follow below.

Local candidate **`3e52650b9c9ef20b2a55036a85dcf049e4b2bc1d`** passes initial
and final full runs with both interpreters: 133 Python/four existing optional
skips, 96 root Lua files (21 launcher cases), 533 Bookshelf suites/zero failures/
three normal SQLite exclusions, 13 SimpleUI files, syntax 1,147/map 403, and
all 43 catalogs. All root tests rerun against sealed source, including actual
reduced PO catalogs. Minimum/current native input, native EPUB/libarchive and
Android/non-Android grey/RGB/CBB night/tilted-cover supplements pass. Actual
Beta 5/9/24 native installers pass hash/inventory, missing-module rejection,
activation/restart/rollback, truncated recovery, external snapshots and
interrupted obsolete-code cleanup retaining protected data.

ZIP SHA-256
**`233d7a61cea392b3feb577dca10554d65ce73a5ceb6fdb6c5cff0207f180facc`**;
**9,304,185 bytes**, **27,482,431 expanded**, 2,066 entries and exactly the
same **2,000 installed API-1 paths**. Manifest SHA-256
`68a650aeb731201a4dede001295332d5544bd962a858e4fa2c3f42793ca2676b`.
Every sealed byte matches the exact candidate projection; the earlier metadata
adapter remains the exact one-line store-import fix. Only the documented
launcher/SV catalog/source template component files differ. Bootstrap, core
module map, assets, scripts and upstream pins remain unchanged. Outgoing
held-art history and Gitleaks (four initial unpublished commits) pass; repeat
after the verification-only docs commit. Evidence:
`test-results/beta25-20261031/android-apps/`.

The known device's ADB port refuses one bounded reconnect and no device is
listed. Do not scan, change debugging settings or claim physical acceptance.
Request its current address/port before staging. The new feature stays local;
no device install, push, tag, draft or release. The earlier metadata-result
acceptance remains a separate publication gate. Verification-only descendants
never rebuild/replace this tested archive.

## 2026-10-31 — Android metadata-refresh crash and approved Beta 25

User approves correction, a regression test, physical verification on the
connected Bigme and Beta 25 publication. Start clean at public `60c57efc` on
`fix/android-metadata-beta25-20261031`. No upstream merge is requested.

The first exported Android log contains startup only. Direct, bounded ADB
capture records the failure at 22:37:55 device time: Android cover adapter
line 10 calls missing `nilOrTrue` on the settings editor. It exits before any
metadata extraction. The implementation must require the existing settings
store, not invent an editor API or disable Android safe mode. Existing
preferences, cover preservation and cancel/no-fork policy stay intact.

Correcting the old test fixture reproduces the exact nil-field crash before
the runtime fix. The additional real-loader/store/storage-adapter regression
rejects loading the settings editor and covers unset/on/off/non-Android with
no preference write. Both test files use the sealed candidate's actual adapter
and store when `ORBITUI_TEST_ROOT` is set. Targeted tests pass in Lua/LuaJIT.

VERSION becomes `0.1.0-beta.25`, with SV/EN notes in existing documents. All
2,000 installed API-1 paths, stable bootstrap, resources and upstream pins
remain. No external patch, BookOrbit server or sync-owner change. Stage the
verified candidate separately while KOReader is closed, keep Beta 24 available,
and record physical results separately from headless tests. Full publication
gates, exact candidate/digest and immutable draft/public evidence follow below.
Raw device logs remain ignored under `test-results/metadata-crash-20261031/`;
no personal titles/paths or ADB pairing credentials are committed.

Additional user-approved scope: the SimpleUI Android App Launcher's Settings
icon should open the working Developer options entry on this Bigme. Inspection
finds the original Wireless debugging screen is a private SubSettings fragment
in the same Android Settings package, not a separate app. Android blocks direct
startup of it. The user rejects the normal `.Settings` launcher homepage. The
public `android.settings.APPLICATION_DEVELOPMENT_SETTINGS` action is verified
on-device to reach Developer options, from which Wireless debugging opens
without a Settings crash. No debugging/system/permission toggle is changed.

Keep default behavior for every other device. A minimal documented App Launcher
delta adds one explicit device-local preference and reversible SV/EN module
menu choice; only the Settings intent changes on opt-in. Read it at tap time
so previously built Home widgets do not retain a stale destination. Existing
Settings artwork/label, five other app targets and JNI/fallback launch logic
remain. Real module/menu/widget/JNI-boundary tests cover default/invalid values,
choice/flush/refresh, unchanged apps, page-independent scope and SV/EN help.
Supersede the unpublished metadata-only archive; preserve its separate slot
and known-working Beta 24. Final candidate/device/test evidence follows below.

Final local candidate **`2fdd1e97006208d1c28566096bea9a859e590b9f`** passes
both full interpreter gates: 133 Python/four unchanged optional skips, 96 root
Lua files, 533 Bookshelf suites/zero failures/three normal SQLite exclusions,
13 SimpleUI files, syntax 1,147/map 403, and all 43 catalogs. Fresh sealed-root
tests cover actual module/widget/menu/JNI-boundary callbacks and real SV/EN
catalogs; minimum/current input, native EPUB/libarchive and Android/non-Android
grey/RGB/CBB night/tilted-cover checks pass. Actual Beta 5/9/24 native OTA
upgrade/recovery/rollback/cleanup passes. Exact source/path/bootstrap/pins/assets/
held-art history and Gitleaks checks pass (18 outgoing blobs, two commits).

ZIP SHA-256 **`3115c35d49175230f46b5f96a155bb4296109c227118210b1b3e9daefc485f46`**;
9,293,471 bytes, 27,447,707 expanded, 2,066 entries / unchanged 2,000 installed
API-1 paths. Manifest SHA-256
`d96fbb61d353c196c1a5ea8f73b9c75a1f20e52a43ac166ff20b4a464cf33f37`.
Both uploaded ZIP and all 1,999 inventory hashes match on-device. With KOReader
closed, atomically supersede the never-booted metadata-only candidate, keeping
known-working Beta 24 as previous code. Successful startup clears pending to 0.

Physical shortcut test: tap the actual Settings icon on Home page 2, observe
the public Developer options activity, scroll and tap the Wireless debugging
row (not its switch), and verify the live WirelessDebuggingFragment. No Settings
crash, debugging toggle or permission change. A native one-time userpatch saves
only the approved destination preference; remove that exact verified helper
after success, retaining a recovery copy outside patches. A further KOReader
launch retains the preference without the helper. Other userpatches and app
targets remain untouched.

Physical metadata test: long-press a local EPUB in Bookshelf and tap Refresh
metadata. The parent process survives and the original nil-field crash does
not recur. The selected book drops from the current filtered page; do NOT
claim complete extraction/filter acceptance or the user's original-book result
from absence of a crash alone. The existing `android_safe_mode=false` remains
unchanged, so this is the native/background branch rather than a physical
safe-mode queue acceptance. Ask the user to confirm the original reproduction
before publication. No push, tag, draft or release is performed in this step.
Evidence: ignored `test-results/beta25-20261031/settings-shortcut/`. Raw device
screenshots/logs, books/paths, addresses and credentials are not committed.
Verification-only documents never rebuild the tested candidate ZIP.

## 2026-10-31 — requested Bookshelf 6.1 Beta 24 publication

User explicitly requests "Pusha och publicera etc" after the verified merge.
Start clean at public `bfd9a9d9` on `release/bookshelf61-beta24-20261031`.
The merge's main CI `41239651434` and watch `41239651437` passed; both exact
reviewed pins have zero missing commits. This approval supersedes the earlier
merge-only release boundary, not the external server/device-patch boundary.

Publish the already-reviewed Bookshelf 6.1 and SimpleUI follow-ups, preserving
all host contracts, sources, settings/data, resources and external sync owners.
Only VERSION advances to `0.1.0-beta.24` with English/Swedish notes in existing
runtime documents. No new import, installed path, bootstrap/API limit, artwork,
language or production BookOrbit change. Previous public assets/tags stay
immutable. Full interpreter/catalog/sealed/native-OTA/source/history/secret,
draft/public byte and channel checks precede final handoff. Record results and
exact candidate below; physical Bigme/Boox acceptance remains open.

Beta 24 is public at exact candidate/annotated tag
**`6532b06b8b79b466342e93b7a31c28f49c21e2c4` / `v0.1.0-beta.24`**,
published **2026-10-31 20:51:49 UTC**, prerelease true. Both full interpreters
pass: 133 Python/four unchanged optional skips, all 95 root Lua files, 533
Bookshelf suites/zero failures/three normal SQLite exclusions, 13 SimpleUI,
syntax 1,146/map 403/vocabulary 336 and all 43 catalogs. Fresh sealed all-root
reruns, complete minimum/current input owners, native EPUB/libarchive and
Android/non-Android RGB/grey/CBB/software night/tilted-cover supplements pass.

Actual Beta 5/9/23 native installers pass inventory/hash validation, missing-
module rejection, activation/restart/code rollback, truncated recovery, external
snapshots and interrupted obsolete-code cleanup retaining protected/user data.
Main/tag CI **`41240494963` / `41240495034`** pass all four interpreter/package/
native-OTA jobs at the exact candidate. The draft is resolved by release ID
`430177194`; uploaded assets are downloaded and checked before publication.
Anonymous public API/assets match local bytes and GitHub digests. Live anonymous
LuaSocket/LuaSec application-TLS upgrades from Beta 9/23 pass every recovery
phase. Tests affect temporary installations only, not the user's device.

ZIP SHA-256
**`80b2dee3e057aace19ad9c3102a67db2a14ddda9a397d89dbaf0564462e845fc`**;
**9,288,226 bytes**, **27,431,859 expanded**, 2,066 entries, exactly the same
1,999 manifest records plus manifest / **2,000 installed API-1 paths**.
Every sealed runtime byte equals the exact candidate archive after approved
PO source-comment reduction. Runtime code, pins, module map, bootstrap and
resources are unchanged from the verified merge. History/artwork/Gitleaks
checks pass; repeat the final audit after verification-only docs.

Preview selects Beta 24; stable remains absent. All **78 previous releases/
assets and 129 old tag refs remain unchanged**. Evidence stays ignored in
`test-results/beta24-20261031/`. Verification-only docs never rebuild or replace
the tagged package. No BookOrbit production deployment, external patch install
or physical Bigme/Boox acceptance is implied. Device gaps remain in OTA/TESTING.

## 2026-10-31 — requested Bookshelf 6.1 upstream merge (no release)

User: "Merga upstream. Bookshelf har fått en lite större uppdatering".
Start clean at `0561e2ba` on `maintenance/upstream-bookshelf61-20261031`.
Standing authorization includes pushing the verified merge to origin/main,
not changing VERSION, tags, releases or OTA. Public Beta 23 remains immutable.
Original import provenance and all C01–C11 contracts remain authoritative.

Exact targets: Bookshelf master **`7ff93b9d8fb11194701440bcafd366002745cb01`**,
6.1.0, 255 commits after `ee84a8fe`; SimpleUI main
**`fdf83c7da73e6fa82c4ad02efa84a0dad3733541`**, two commits after `5631ce10`.
Unsquashed subtree imports: `35a1ee07` / `22c2b717`; source pins advance only
to these reviewed revisions. No inspiration baseline is advanced or imported.

Bookshelf replaces many dialogs with a shared popup kit, rounded action cards,
segmented choices, pressed feedback and keyboard focus revealed on first key.
The short shelf editor opens source/view/sort/filter/theme/module/order pages,
with breadcrumbs, staged filter Apply and coalesced live previews. Filters gain
genre AND/NOT and excluded collections; themes sort by name/newest/last use.
Book popup header/cover cache reuse, editable action layout, the Tags edit strip
and opt-in review spoilers are imported. Source catalog/home improvements and
module shelf context/self-sized blocks remain native. SimpleUI fixes unscaled
orig_size in cached bold clones; its added incompatible-patch name does not
override OrbitUI's read-only compatibility policy.

Deliberate host adaptations:

- Port all-cover orientation, per-chip 50–150% cover size, external binding/
  series-box/caption ownership and minimal-preset ornament override onto the
  new page model. Preserve saved pins and unset legacy cover/list behavior;
  visiting settings never silently converts a profile. OPDS stays cover/list.
- Keep profile-scoped shelf settings, footer geometry and long-press sorting;
  retain the new search-only view resolver. BookOrbit EPUB/online sections stay
  in Tags, ahead of native author/series/collection/genre/folder sections, with
  explicit requests, focus, font/scroll geometry and original lifecycle guards.
  Technical details remain lazy and the shared header stays minimal. Port
  folder completion/MAL/plugin actions into option cards, retaining enabled
  state and deferred callbacks, and avoid duplicate native binding controls.
- Adopt separate 96 MiB cover / 24 MiB ornament disk caps, free-space scaling,
  last-use recency and legacy-render orphan preference. Retain our bounded,
  cancellable async maintenance, accurate failed-delete/write accounting and
  exact session ledger; reject upstream's synchronous full sweep/persistent
  tally. Automatic housekeeping stays outside paint and respects owner close.
- Preserve Android safe covers, CBB/night contrast, navigation/fast return,
  external BookOrbit/Hardcover/MAL and hardware patch owners. All new Bookshelf
  msgids have SV/EN host equivalents; search vocabulary regenerates to 336 terms.
- Seven new helpers are exact lazy sources in the existing map (403 canonical
  identities / 20 embedded helpers). Exclude only their extra physical paths
  and developer STYLE.md from export, preserving the API-1 bootstrap and all
  2,000 installed paths, languages, artwork and font resources.

Tests are updated to execute real page models/callbacks and complete native
modal/Tags owners over the existing widget/font boundary, not obsolete button
row shapes. New `test_bookshelf61_merge` covers embedded-source identity, actual
bold clone behavior/default no-hook and new bilingual labels. Native group
tests cover folder completion, optional disabled/deferred plugin actions and
host-owned bindings. macOS long TMPDIR paths made fixed 400-byte upstream cache
fixtures exceed their 85% prune target; run those fixtures under `/tmp`, retaining
all assertions and production budgets. Native theme save now ignores a numeric
failed-require sentinel when probing an optional ornament module.

Final verification/package/history/secret/push evidence is appended after the
gates finish. Physical Bigme/Boox popup/editor/back/close, cache warmth, profile
navigation, day/night, rotation and reader return remain required; no measured
speedup or physical visual acceptance is claimed.

### Final local verification

Runtime candidate `b187170cae56c5da3494b8a34fe902187e696472`, followed by
test-only sealed-loader correction `57945328`, passes both full interpreter
gates: 133 Python tests/four unchanged optional pixel-cache skips, all 95 root
Lua files (including the separately run new merge suite), 533 Bookshelf suites/
zero failures/three normal SQLite exclusions, and all 13 SimpleUI files. The
final folder-action fixture is rerun under both interpreters. Syntax 1,146,
module map 403, vocabulary 336 and all 43 catalogs pass. New Bookshelf POT
msgids are checked against explicit host Swedish equivalents with none missing.

All 95 root files pass again on sealed bytes under both interpreters, including
the complete native Tags/modal owners using the exact embedded popup helper,
not a missing physical helper or logical stub. Minimum/current input owners,
native EPUB/libarchive and Android/non-Android CBB/software RGB/grey night and
tilted-cover supplements pass. Actual Beta 5/9/22 native installers pass full
inventory/hash validation, missing-module rejection, activation/restart/code
rollback, truncated recovery, external snapshots and interrupted obsolete-code
cleanup retaining active/rollback/unknown/modified/user data. Only temporary
test installs are touched.

DEVELOPMENT-ONLY same-version ZIP: **9,285,139 bytes**, **27,421,960 expanded**,
2,066 entries, exactly the same 1,999 manifest records plus manifest / **2,000
API-1 installed paths**. SHA-256
`cc54a4f5f2e47a9eed9111280adaf63d26637a6db98bee202c3db61fb11f40ec`.
All runtime bytes equal the exact candidate archive after only approved PO
source-comment reduction; manifest/checksum/size/source projection agree.
Bootstrap/entry/version/root artwork are unchanged. New helpers are exactly
embedded, not additional installed files. All 1,025 outgoing blobs through the
test-only follow-up exclude the held artwork; Gitleaks finds no leaks. Repeat
the final history/secret audit after verification docs and before push.

Fresh read-only upstream collection at 20:34 UTC reports zero missing commits
for both reviewed pins, no errors/stale manifest; latest stable upstream
releases are Bookshelf 6.1.0 and SimpleUI 3.0.2. Evidence stays ignored under
`test-results/upstream-bookshelf61-20261031/` (full/sealed/native/package/audit/
catalog/monitor logs). Verification/test-only changes do not replace the sealed
development artifact, and no GitHub release/asset/tag is changed. Final main
push/CI result is recorded separately; device acceptance stays open above.

## 2026-10-31 — BookOrbit controls push and Beta 23 publication

The user explicitly approves push/new-beta publication after the status report
identified the remaining local BookOrbit controls. Start clean at `43c627db`
on `release/bookorbit-controls-beta23-20261031` from public `b8619fad`. This
supersedes the preceding local-only publication boundary for this work, not
for a production BookOrbit deployment. No new upstream merge is requested.

Publish the independent integration switches, explicit Local/BookOrbit Want
to Read names, passive settings, honest refresh timestamps and deferred-policy
guards. Keep source IDs, memberships, layouts, caches, external progress sync
and protected undo ownership. Update SV/EN help/README for the now-public exact
official 3.6.0 extras package at `3533480`; its code and legacy database warning
remain separate from an OrbitUI installation. The existing server's earlier
custom undo support was verified read-only; nothing is deployed by this release.

VERSION advances to `0.1.0-beta.23`. Notes use existing OTA.md, retaining every
API-1 runtime path, bootstrap, source pin, asset and language. All prior public
tags/assets remain immutable. Full interpreter/translation, sealed/native OTA,
history/artwork/secret/draft/public-byte gates and exact publication evidence
are appended below when complete. Physical Bigme/Boox acceptance remains open.

Beta 23 is now public at exact candidate/annotated tag
**`51f63ed9f632effadc19c6c7575435032237d457` / `v0.1.0-beta.23`**, published
**2026-10-31 14:48:11 UTC**, prerelease true. Both complete interpreter gates
pass: 133 Python tests/four unchanged optional source-cache skips, all 94 root
Lua files, 487 Bookshelf suites/zero failures/three normal SQLite exclusions,
13 SimpleUI files, module map 396, syntax 1,091 and all 43 catalogs. The 13
BookOrbit control cases and 16 native Tags cases retain source/policy/data
ownership; the new help callback is tested in English and Swedish. Full gates
use the bundled Pillow runtime after the initial Homebrew Python lacked PIL;
no test exception or new skip was added for that environment issue.

All sealed root suites pass under both interpreters. Native EPUB/libarchive,
minimum/current input-dialog owners and Android/non-Android RGB/grey/CBB/
software night/tilted-cover supplements pass. Actual Beta 5/9/22 native
installers pass full extraction/hash validation, missing-module rejection,
activation/restart/code rollback, truncated-download recovery, verified external
snapshots and interrupted obsolete-code cleanup while retaining unknown/
modified/user data. Tests operate only on temporary installs.

Exact ZIP source projection and all 1,999 manifest records plus manifest retain
the same **2,000 installed API-1 paths**, bootstrap, entry points, module map,
source pins and assets. All 33 outgoing blobs exclude the held artwork;
Gitleaks passes all three outgoing commits. Main/tag CI `41211382356` /
`41211383347` pass all four interpreter/package/native-OTA jobs at the exact
candidate. Draft owner downloads and anonymous public downloads match both
local assets and GitHub's digests. The draft was resolved by its exact release
ID after a tag-lookup 404; no duplicate release or tag was created.

ZIP SHA-256
`756a535844d4145c73287312c9b7661e9ddee26c3348fbc13d7593c45e1eb965`;
9,105,906 bytes, 26,750,160 expanded, 2,066 entries. Real anonymous LuaSocket/
LuaSec discovery/download and every native recovery phase pass from Beta 9
and Beta 22 against the published bytes. Preview selects Beta 23; stable stays
absent. All **77 previous releases/assets and 127 old tag refs remain unchanged**.
Ignored evidence: `test-results/beta23-20261031/`. Verification-only follow-up
docs never rebuild/replace these published bytes. No BookOrbit production
deployment or device-patch installation is performed. Physical Bigme/Boox
source-switch, layout/input, refresh, sleep/rotation/reader-return and optional
live tag API acceptance remain open, not inferred from these headless gates.

## 2026-10-31 — optional BookOrbit settings, explicit list sources and extras

User approves the integration settings/documentation/extras proposal and asks
for Want to read [BookOrbit] with a genuine local alternative. Start clean
`b8619fad` on `feature/bookorbit-controls-20261031`; no upstream import/pin change.
The existing local TBR module/KOReader To Be Read collection already supplies
that alternative. Rename display names to Want to read [Local] / Vill läsa
[Lokalt] and Want to read [BookOrbit] / Vill läsa [BookOrbit], never module IDs,
collection keys, memberships, custom headings, profiles, source choices or layouts.
Do not silently convert a disabled server source to an unrelated local list.

Stable Integrations > BookOrbit destination retains five root categories and
SV/EN search/help. Master plus list/manual-status/online-tag flags default to
existing behaviour, affect OrbitUI only and preserve external plugin progress
sync/credentials. Inspection is passive; explicit refresh and the durable last-
success timestamp describe that list request, not every server dependency.
Manual Want/Unread actions are labelled as explicit server status writes.
Disabled cached sources are gated including Bookshelf's persisted fallback.
Home cache invalidation and deferred shelf rebuild preserve position and modal/
reader ownership. Optional component `requestGuard` callbacks gate queued work,
subprocess boundaries and adoption by generation, including off/on. Already-
sent server mutations cannot be unsent. Offline EPUB tags remain independent;
online sessions retire with policy changes. Scoped source-name translation does
not replace global gettext or alter upstream catalogs. C02/C04-C08/C10 retained.

README installation/presentation now identifies actual public Beta 22 and
explicitly marks these newer controls local-only. The GitHub description also
mentions optional BookOrbit lists/tags and local-first tools. No OrbitUI push,
tag, new beta, production server/database change or reader-patch install is
performed by this feature request.

The approved extras distribution is public at
https://github.com/komadorirobin/bookorbit-extras, exact initial commit
`0c8302dab1149c2dc5f7f687a51da787dda5a86d`. Device patch bytes mirror public
Ereader `6c05155c` unchanged; existing Patch Manager source/enablement is not
changed. SV/EN instructions, hashes, exact plugin/source profiles, licenses/
notices, undo reconciliation and separate administrator build/test instructions
are included. Old undo v1 overlay targets BookOrbit 3.2.0 `d1b3fae`; tag API v1
diff targets `ba315c7`, implementation `0cf7db1`. These are DIFFERENT bases,
not a precombined server upgrade. No naive undo-off UI or automatic deployment.
Extras CI `41204384358` succeeds: checksum/notices, native Lua5.1/LuaJIT state,
all three complete BookOrbit plugin profiles, original Hardcover regression
and both exact-base patch-application checks. Directory/new-history Gitleaks
passes. The unchanged local BookOrbit API branch passes 215 fresh targeted
tests and full backend typecheck/ESLint; no branch is pushed to BookOrbit.

Twelve new policy/callback tests and the 16-case real native Tags suite pass
Lua/LuaJIT; all original settings/dashboard/modal/native compatibility suites
are retained. Full interpreter/package/sealed/audit completion is recorded in
the verification note below. Physical Bigme/Boox input/refresh/scroll/fonts,
live tag API, combined server rebase and end-to-end external sync remain open.
VERSION stays public Beta 22; any same-version ZIP is DEVELOPMENT ONLY and
must never replace the published archive or bypass the same-version OTA guard.

Final local candidate **`18a8547ce847c000bbe87ec747f7a0aaacf241be`** passes both
complete interpreter gates: 133 Python tests/four unchanged skips, 94 root Lua
files, 487 Bookshelf suites/zero failures/three normal SQLite exclusions,
13 SimpleUI suites, map 396 and syntax 1,091. The two later callback/deferred-
refresh test additions also pass fresh focused Lua/LuaJIT runs and final sealed
runs; all 12 policy cases and 16 Tags cases are green. All 43 catalogs pass.
Sealed archive reruns pass every root suite in both interpreters, native
minimum/current quick-control owners, real libarchive/JSON EPUBs and Android/
non-Android grey/RGB/CBB/software night/tilted-cover cases. Native OTA with the
existing test-only filesystem adapter passes extraction/hash, missing-module
rejection, activation/restart/code rollback, truncated-download recovery,
external snapshot and interrupted obsolete-runtime cleanup while preserving
unknown/modified/user data. The initial slow shell-fallback harness was stopped
and replaced by that complete native-FS run, not treated as a code test failure.
No installed reader, public archive or real server is used by the fixture.

DEVELOPMENT ZIP SHA-256
`f23cf9ad10fad4943be5376052cf2c1bb174c8dbaaa76db43e96dbf7d1eb5c6e`,
9,102,255 bytes, 26,738,989 expanded, 2,066 entries and the exact same 2,000
installed paths as public Beta 22 (1,999 manifest records plus manifest).
Every manifest byte matches the candidate's reviewed runtime source projection;
bootstrap/entry/map/pins/assets remain unchanged. Outgoing source/history
held-art audit checks all 19 new blobs; new-history Gitleaks passes. Evidence:
`test-results/bookorbit-controls-20261031/` (ignored). Verification-only docs do
not rebuild sealed bytes. Public Beta 22 still has its original digest
`2ed3191e76fda3828757163e3786b770c195bf834af7d509f89ae5e777243013` and publication
time; no OrbitUI push/tag/release, source-pin change or production deployment.
Extras public main/README match local `0c8302d`, with green CI as recorded above.
Physical-device and live API acceptance remain open, not inferred from tests.

## 2026-10-31 — local-first EPUB tags, requested upstream and Beta 22

User approves offline embedded tags, then explicitly requests another upstream
merge, push and a new beta. Continue clean `afd9d8cc` on the existing tag branch;
keep the earlier API feature commits. Publication permission applies to OrbitUI,
not deployment of the separately local BookOrbit API branch.

Host code adds an offline section first in the existing Tags tab. Explicit
Read/Refresh parses EPUB 2/3 `bookorbit:tags` JSON without any BookOrbit plugin,
account, local link or network. Native dc:subject remains a genre; collections
and original author/series/folder pills stay intact. Own non-expanding bounded
XML reads support comments, CDATA, numeric entities and quoted delimiters,
rejecting DTDs/malformed/oversized metadata. Native libarchive closes on every
path, bounds entry count/metadata sizes and extracts nothing to disk. A separate
versioned disposable cache retains successful local tag reads with mtime/ctime/
size identity; no account/server records or negative failure entries.

Tag search reuses native home/profile inventories/scan depth, deduplicates EPUBs,
includes the origin, and reads one archive per UI turn, not while painting or
through a forked document engine. Cancel/retired navigation/scope guards stop
work; unreadable counts and 400-result truncation are explicit. Visible-only
metadata hydration, native result modal and original reader/hold actions remain.
Recheck file/tag membership on opening. All labels/help are English/Swedish.
C02/C04-C10 preserved; the user-approved derived local tag cache deliberately
supersedes C10's earlier no-index restriction. No settings migration, reading
state/metadata/book write, external sync owner, asset/bootstrap/path change.

Eleven new dependency-free local tag cases pass Lua/LuaJIT; an additional real
EPUB/libarchive/JSON supplement passes, including escaped names/path and literal
Unicode/quotes/commas. Existing 15 API/native-Tag cases pass both interpreters.
Full integration, reviewed upstream, release sealing/audits, native older OTA,
CI and exact draft/public-byte evidence are recorded below when completed.
Physical Bigme/Boox acceptance and live optional API deployment remain open.

### Upstream and release preparation

Local-first implementation is committed as `ecce27ee79a27512860ec56c311984a2c84533b5`.
Continue on `release/local-tags-upstream-beta22-20261031`; public origin/main
is still `de51ac9b94f668bfc87aab60e023c0d96db80254`. Fresh read-only collection
at 11:54 UTC fetches both tracked branches: Bookshelf master
`ee84a8fe1621171c00df91c41dee76b9ed07028c`, SimpleUI main
`5631ce1035286803d7586979c75993671ff022cb`. Both have zero missing commits,
zero changed files, no rewrite/error and current pins. Latest stable releases
remain 6.0.4 / 3.0.2. There is nothing new to merge; do not manufacture an import
or change provenance. Snapshot the report in the Beta 22 evidence directory.

VERSION advances to `0.1.0-beta.22`; bilingual notes use existing docs/OTA.md,
not a new installed path at the API-1 ceiling. Keep entry/bootstrap/assets/map,
all 2,000 runtime identities, source pins and every previous release immutable.
Tag/publication only follows full local/sealed/audit/native OTA/CI and draft
byte checks. No BookOrbit server push/deployment is included. Device acceptance
is still open; the release must be a prerelease.

### Beta 22 verified publication

Exact source/package candidate and annotated tag:
`db909dcff807e255d4ba878d99028ee968ba963c` / `v0.1.0-beta.22`. Public GitHub
prerelease published **2026-10-31 12:14:47 UTC**, after explicit user approval.
Both full Lua/LuaJIT gates pass: 133 Python tests/four unchanged optional skips,
all 93 root Lua files, 487 Bookshelf suites/zero failures/three normal SQLite
exclusions, 13 SimpleUI files, map 396, syntax 1,090 and 43 catalogs/zero failures.
All root suites pass again on sealed bytes in both interpreters, including the
11 offline cases and 15 online/native-Tag cases, retained true modal lifecycle,
shared panel/search and minimum/current native input/dialog regressions. The
additional real EPUB/native libarchive/JSON case passes on sealed bytes, as do
native Android/non-Android grey/RGB/CBB/software night/tilted-cover suites.

Main/tag checks `41199505965` / `41199887141` pass all four jobs at the exact
candidate. Existing Node/runner migration annotations remain warnings. Source
and packaged bytes, inventory/manifest/hash/size, old path equality, unchanged
entry/bootstrap/assets/map/pins and outgoing history/held-art/Gitleaks audits
pass. Initial outgoing range has 29 blobs/four commits, no leaks/held bitmap.
Verification-only documentation is audited separately and never rebuilds or
replaces the sealed/public ZIP.

ZIP SHA-256 `2ed3191e76fda3828757163e3786b770c195bf834af7d509f89ae5e777243013`,
**9,089,361 bytes**, **26,698,613 expanded**, 2,066 entries and all 1,999 inventory
records plus manifest / 2,000 installed API-1 paths. Both uploaded draft assets
and anonymous public API/downloads match the candidate byte-for-byte, including
GitHub's digest/size. Actual public Beta 5/9/21 native installers pass extraction,
missing-module rejection, activation/restart/code rollback, truncated-download
recovery, external snapshot/persistent rollback and interrupted obsolete-runtime
cleanup preserving active/previous/unknown/modified/user files. Live anonymous
LuaSocket/LuaSec TLS discovery/download and every native phase pass from Beta
9/21 against the published bytes. Preview selects Beta 22; stable remains absent.
All 76 earlier releases/assets and 125 old remote tag refs remain unchanged.

Evidence: ignored `test-results/beta22-20261031/`. The separate BookOrbit API
worktree stays clean, one local commit ahead of its observed public base, not
pushed or deployed. Offline EPUB tags require no server/plugin/API change.
Physical Bigme/Boox fonts/touch/long-tag layout, scroll/zoom, scan latency,
Cancel/Back, rotation/sleep and native reader return remain open. These native
headless checks do not constitute device acceptance or a measured speed claim.

## 2026-10-31 — approved local BookOrbit tags in the existing Tags tab

User says "Gå vidare med taggarna", specifies on-device books only, then clarifies
that the existing Tags tab is the right place. Do not put these in technical
Book details. Start from clean public Beta-21 verification head `de51ac9b` on
`feature/bookorbit-local-tags-20261031`. User separately approves a small LOCAL
BookOrbit API addition, explicitly without server deployment. No push or new
release is requested for either repository.

An optional structured `orbitui_tag_sections` native seam adds a distinct
BookOrbit section first in the existing Tags tab, retaining author/series/
collections/genres/folder order below, native focus/scroll/zoom and standalone
behavior without the seam. Host code lives in the existing book-panel,
integrations and search files, keeping all 2,000 installed API-1 paths. All
owned labels and help are English/Swedish; user tag names stay literal.

Load/Refresh fetch only the linked book's detail tags on explicit action.
Tag taps search the external plugin's real current-account local maps, not its
bounded private detail cache or a title-based guess. Batches contain up to 200
IDs, exact server-side tag membership is intersected with each batch, local
files are rechecked and at most 400 matches survive with a visible notice.
All library profiles are included. A native paginated modal reads only visible
metadata without covers, filters filenames, supports refresh/close and reuses
the caller's normal reader/hold actions. Native cancelable workers keep requests
off the UI thread; only explicit actions can prompt for Wi-Fi. Stale account,
credential/link/navigation/modal owners cannot deliver results or callbacks.
No automatic fetch, persistent tag index, collection/genre/metadata/file write,
reading-state change, progress sync or new external writer is introduced.

BookOrbit work is isolated from the older undo-opening checkout in
`/Users/robinbolinsson/work/bookorbit-local-tags-20261031`, branch
`feat/koreader-local-tags-20261031`, based on observed public `ba315c7`.
BookOrbit revision: `0cf7db16f1059049820f36dc0fe4022ea52a630b`. Its four targeted
suites pass 215 tests; full server typecheck, full server ESLint and formatting
checks pass under Node 24.19. No database/production calls are made by these
unit/type/static checks. The old undo-opening checkout stays untouched.
The existing KOReader-auth catalog controller exposes a no-store read-only
`tag-matches` GET route. Mandatory 1..200 safe integer IDs and a literal 1..200
character tag are validated without dropping malformed members. Shared types
define `{bookIds: number[]}`. The existing OPDS query owner applies requested
IDs, accessible libraries, present status and content filters before an exact,
parameterized tag membership query, returning only IDs with no per-book detail,
cover, progress or status hydration. No new DB schema, index or dependency is
needed. Existing public plugin client methods suffice; no plugin fork/change.
Require the native account-scoped state manager, not a pre-account-partitioned
plugin whose old match maps could carry book IDs across servers. The host never
calls setAccount or edits the plugin's state. Ambiguous ID/path maps are excluded
rather than guessed; older providers get an update-needed message.

Require both full interpreter gates, all catalogs, sealed source/path/held-art/
history/secret checks and native installer recovery from public Beta 20;
public Beta 21 must reject this same-version development OTA before activation.
Record final local results below. A same-version development ZIP must never
replace published Beta-21 bytes. No physical Bigme/Boox or live deployed API
acceptance is claimed; no server/credentials/account data are accessed in tests.

### Verified local result

Source/package candidate `dd31edcb548684f25798f950241e9e2c86ace64c` passes fresh
complete sequential LuaJIT/Lua gates: 133 Python tests/four unchanged optional
skips, all 92 root Lua files, 487 Bookshelf suites/zero failures/three normal
SQLite exclusions and all 13 SimpleUI files. Module map 396, syntax 1,089 and
all 43 catalogs pass. All 15 tag cases pass under both interpreters, including
actual native Tags construction; the existing 20 UI-refinement/modal-lifecycle
and 13 shared-book-panel cases remain green. Fresh sealed-root invocation
reruns pass in both interpreters, with legacy source-only fixtures backed by
exact source projection. No physical MuPDF/font/touch/e-ink claim is made.

The DEVELOPMENT ONLY same-version ZIP is **9,079,116 bytes**, expanded
**26,664,082**, 2,066 entries and the same 1,999 inventory records plus manifest /
2,000 installed API-1 paths. SHA-256
`2964da2544381dc1127864d8e757425d7692434e24f656d86699c87097d30145`.
Every byte matches the exact candidate archive after approved PO source-comment
reduction. VERSION, pins, entry/bootstrap/map/assets and prior Beta-21 tag remain
unchanged. Initial outgoing 11 source blobs exclude held art; source Gitleaks
passes. Verification-only documentation receives a final full-range audit and
does not rebuild or replace sealed bytes.

Public Beta 20's actual native installer passes full extraction, missing-module
rejection, activation/restart/code rollback, truncated-download recovery,
external snapshot/restart/persistent rollback and interrupted obsolete-runtime
cleanup preserving active/rollback/unknown/modified/user files. The public
Beta-21 installer correctly refuses the same-version package with `No newer
version to install`, before activation; that expected refusal is checked
explicitly. These are temporary macOS native fixtures, not a device update.

BookOrbit's 215 targeted tests, full backend typecheck/ESLint/format checks and
new-history Gitleaks pass. Its old undo-opening checkout remains clean and
untouched. Evidence is in ignored `test-results/bookorbit-tags-20261031/`.
Both repositories remain local and clean; no push/tag/release, server deployment
or live private API/credential call occurs. To test on a real reader, separately
approve deployment of the BookOrbit endpoint and publication/test installation
of OrbitUI, with an account-scoped BookOrbit plugin and matched local books.
Physical SV/EN scrolling/zoom/input/cancel/reader-return acceptance remains open.

## 2026-10-31 — approved Beta 21 headerless book-details fix

User reports a KOReader crash when selecting Bokdetaljer after Beta 20. Local
diagnosis reproduces `attempt to index local 'top' (a nil value)` in the native
`_headedHtmlBody`: the new information tab passed no required header widget.
User explicitly approves fixing, adding actual rendering-path regression and
publishing Beta 21 immediately. Start from clean public `f02f3c74` on
`fix/book-details-beta21-20261031`; no upstream import is requested.

The host-only fix uses the modal's native `_scroller` directly, supplying the
technical HTML, native CSS, screen-scaled per-tab font size, current width/
height and dialog owner. Keep original tabs/actions, page-one swipe-down yield,
native assembly/replacement/close ownership and deferred independent zoom keys.
No user setting/data, metadata, book file, sync behavior, artwork, source pin,
module map, runtime path or bootstrap changes. C02/C05-C10 remain authoritative.

The new regression executes actual ReviewsModal tab switching, active body,
assembly, scroller, font read/write, zoom, resize/rebuild and close/free methods
with primitive widgets stubbed. Sealed Beta 20 fails at the original nil `top`;
the fixed source passes Lua/LuaJIT, including repeat transitions and releasing
every replaced/closed HTML body once. Old tests mocked the headed helper and
did not exercise this contract; this is a genuine coverage correction, not a
claim that the earlier green headless gates established physical rendering.

User additionally proposes clickable BookOrbit tags. Read-only review of the
existing local BookOrbit source confirms separate `tags`/`genres` in detail
responses/cache, tags as namespaced JSON in embedded EPUB metadata (genres
use dc:subject), and no tag filter in the KOReader list-query DTO. Bookshelf's
existing Tags refer to KOReader collections, not server tags. Recommend a
distinct BookOrbit-tags section/chips. User explicitly chooses results from
books on the device only. Current-profile scoping is a proposal, not an extra
approved restriction. Local ID mapping and tag completeness need a separate
design: the bounded detail cache is not a complete local tag index. No tag
feature, remote fetch, account data, BookOrbit code change or new sync is
included in this narrowly approved crash hotfix. No live server is touched.

Prepare Beta 21 with English/Swedish notes in existing OTA.md, preserving all
2,000 installed API-1 paths. Keep every earlier tag/release/asset immutable.
Require fresh full Lua/LuaJIT/catalogue, sealed/native-owner/raster, older native
installer/recovery, exact source/path/history/held-art/secret, CI and draft/public
byte checks. Physical Bigme/Boox detail scrolling/zoom/tab cycling/close/reader
return remains open. Evidence: ignored `test-results/beta21-20261031/`.

### Beta 21 verified publication result

Exact candidate/annotated tag `3116ed1c0fc9558114d9d09c24cfdea457e933df` /
`v0.1.0-beta.21` is pushed to main and published at
https://github.com/komadorirobin/orbitui.koplugin/releases/tag/v0.1.0-beta.21,
**2026-10-31 10:32:57 UTC**, prerelease true, draft false, not stable/latest.
Release preparation changes only VERSION and existing bilingual OTA notes after
implementation `b0d72e94`; user-approved local-only tag scope is recorded above,
not implemented by this release. No upstream pin or other runtime path changes.

Fresh sequential full LuaJIT/Lua gates pass 133 Python tests/four unchanged
optional skips, all 91 root Lua files, 487 Bookshelf suites/zero failures/three
normal SQLite exclusions and all 13 SimpleUI files. Map 396, syntax 1,088 and all
43 catalogs pass. UI refinements now has 20 cases; shared book panel retains 13.
Fresh sealed-root invocation reruns pass in both interpreters; legacy source-
only fixtures remain backed by exact source projection. All 28 quick-control
cases pass with both minimum/current native owners; all 11 night raster cases
and seven tilted-cover cases pass on Android/non-Android CBB/software paths.
Main/tag CI **41192857769 / 41192857730** pass all four jobs, including native
archive/hash OTA. Existing Node/Ubuntu migration warnings are not new failures.

Clean sealed ZIP: **9,069,228 bytes**, expanded **26,628,302**, 2,066 entries,
identical 1,999 manifest records plus manifest / 2,000 installed API-1 paths.
SHA-256 **`b694c19b3da9ced3d2814d0f87a8bd3f36e0100b89d48673c01b64e1d5bfcf94`**.
Every byte matches the exact candidate archive after approved PO source-comment
reduction. Source/manifest/checksum/path parity, unchanged entry/map/bootstrap/
assets and exact upstream pins/Polish catalog pass. All eight initial outgoing
source blobs exclude held art; both initial outgoing commits pass Gitleaks.
Verification-only docs receive the same full-range history/secret audit.

Authenticated draft and anonymous public downloads match sealed bytes and
GitHub digests/sizes, with exact body/tag/candidate and prerelease metadata.
All **75 previous releases/assets** and **123 old remote tag refs** stay intact.
Only annotated Beta 21 refs and the new prerelease/assets are added. Anonymous
application TLS preview selects Beta 21; stable remains absent.

Actual public Beta 5/9/20 installers pass native full-inventory extraction,
missing-module rejection, activation/restart/code rollback, truncation recovery,
external snapshot/restart/persistent rollback and interrupted obsolete-runtime
cleanup retaining active/rollback/unknown/modified/user files. Actual Beta 9/20
also pass anonymous real LuaSocket/LuaSec discovery/download and every native
phase using the published bytes. Reviewed macOS POSIX/TLS helpers are test-only;
only temporary fixture installs are touched, never a physical reader.

Ignored evidence contains full/sealed/native/live runs, catalogs, CI metadata,
exact source/draft/public audits, immutable release/tag snapshots and channel
checks. Verification-only docs do not rebuild or replace the immutable tagged
ZIP. Physical Bigme/Boox detail-tab scrolling, independent zoom, repeated tab
switches, close and reader return still need user acceptance; this is a beta,
not a stable-release or measured-performance claim.

## 2026-10-31 — reviewed upstream and explicitly approved Beta 20

User requests "Merga upstream, den pusha och publicera etc". Start clean from
`82d4104c` on `release/upstream-ui-beta20-20261031`, preserving all previously
approved local night/UI work; public main is `3476ac93`. This is explicit push
and new prerelease authority, superseding the prior local-only release limits.
Read the live issue #1 and fetch both tracked branches. Bookshelf is unchanged
at `ee84a8fe1621171c00df91c41dee76b9ed07028c`. SimpleUI adds exactly:

- `4dec40d90083d73f165531d87b7bfda8202ae587`: Polish 3.0.2 translation update.
- `d88764cd33d010e05a721f52eb7913fbf634d973`: merge of that translation PR.
- `5631ce1035286803d7586979c75993671ff022cb`: match warped Cover Deck buffers
  to the screen for inverted night blits; charge the final raster to the LRU.

Review the complete commit list/net runtime diff, catalogue structure/header
and msgfmt checks. Unsquashed subtree merge `e6694c772036788a4f4fffc7c2cc0cd64c7cdd73`
changes only `module_coverdeck.lua` and `locale/pl.po`, without conflicts.
No dependencies, assets, installed paths, migrations, hooks or source branches
change. Advance only SimpleUI's integrated pin, preserving original provenance.
C04/C07 retain bounds and source/widget ownership; C01-C03/C05-C06/C08-C11
remain unchanged, including Android cover safety, reader return, BookOrbit,
Hardcover, MAL, patches, ornaments and legacy/canonical module identity.

New `test_upstream_20261031` executes the actual tilt/cache/paint section and
real Memory/LRU helpers. Public Beta 19 reproduces the wrong output type. New
code passes six ordinary cases in Lua/LuaJIT plus a real native warp/blitbuffer
case across grey/RGB and CBB/software day/night paths. Preserve earlier private
stretch cloning; conversion frees only its private intermediate, not cached
source covers or rasters still referenced by widgets after eviction. No broader
paint/menu engine or automatic settings change is introduced.

Prepare `0.1.0-beta.20` with bilingual notes in existing OTA.md, not another
installed release-note path. Include the already-reviewed night contrast/corner/
dock fix and all five UI follow-ups. All 2,000 installed API-1 paths, stable
bootstrap/entry points and artwork/fonts/languages remain. Beta 19 and every
older tag/asset must stay untouched. Fresh full interpreters/catalogs, sealed
root/native-owner/raster runs, actual older installers/recovery, source/path/
history/held-art/Gitleaks, main/tag CI and exact draft/public downloads are
required before sign-off. Record final results below without rebuilding sealed
bytes for verification-only docs. Physical Bigme/Boox fonts/touch/keyboard,
night/day/tilted artwork, profiles, quick controls, compact rows, detail panel,
reader return, rotation/sleep and native OTA acceptance remain open; no measured
reader-performance gain is claimed. Evidence: `test-results/beta20-20261031/`.

### Beta 20 verified publication result

Exact candidate/annotated tag `326035753702ca70492097d5a32391dd5023250c` /
`v0.1.0-beta.20` is pushed to main and published at
https://github.com/komadorirobin/orbitui.koplugin/releases/tag/v0.1.0-beta.20,
**2026-10-31 08:20:10 UTC**, prerelease true, draft false, not stable/latest.
Release preparation changes only VERSION and existing bilingual OTA notes after
reviewed implementation `35a7411f`. No extra runtime path or bootstrap change.

Fresh sequential full LuaJIT and Lua gates pass 133 Python tests/four unchanged
optional skips, all 91 root Lua files, 487 Bookshelf suites/zero failures/three
normal SQLite exclusions and all 13 SimpleUI files. Map 396, syntax 1,088 and all
43 catalogs pass. Fresh sealed-root invocation reruns pass in both interpreters;
legacy source-only fixtures remain backed by the exact byte-projection audit.
All 28 quick-control cases pass with both minimum/current native input/dialog
owners, all 11 night raster cases and all seven Cover Deck native warp cases
pass on Android/non-Android CBB/software paths. Main/tag CI **41183802880 /
41183802884** pass all four jobs, including native archive/hash OTA. Existing
Node/Ubuntu runner migration warnings are not new failures. Upstream watch
**41183802881** is green after the integrated pin push.

Clean sealed ZIP: **9,064,965 bytes**, expanded **26,615,748**, 2,066 entries,
identical 1,999 inventory records plus manifest / 2,000 installed API-1 paths.
SHA-256 **`33d9971a6fb8b4771222bd4f4568704fa62134d4f63fd943d806c91c386858d9`**.
Every byte matches the exact candidate archive after only approved PO source-
comment reduction. Source/manifest/checksum/path parity, unchanged entry/map/
bootstrap/assets, preserved local night/UI ancestors and exact upstream Polish
catalogue pass. Sixty outgoing source blobs exclude held art; all nine outgoing
non-merge commits pass Gitleaks. Verification-only docs are re-audited separately.

Both authenticated draft downloads match sealed bytes/GitHub digests/sizes;
both anonymous public downloads match afterward, with exact body/tag/candidate
and prerelease metadata. All **74 previous releases/assets** and **121 previous
remote tag refs** stay unchanged; only annotated Beta 20 refs/release/assets are
added. Anonymous application TLS preview selects Beta 20; stable stays absent.

Actual public Beta 5/9/19 installers pass native full-inventory extraction,
missing-module rejection, activation/restart/code rollback, truncation recovery,
external snapshot/restart/persistent rollback and interrupted obsolete-runtime
cleanup retaining active/rollback/unknown/modified/user files. Actual Beta 9/19
also pass anonymous real LuaSocket/LuaSec discovery/download and every native
phase using the published bytes. Reviewed macOS POSIX/TLS helpers are test-only;
only temporary fixture installs are touched, never a physical reader.

Ignored evidence contains full/sealed/native/live runs, catalogue checks, CI
metadata/watch logs, exact source/draft/public audits, immutable release/tag
snapshots and channel checks. Verification-only docs do not rebuild or replace
the immutable tagged ZIP. Device/night/cover/layout/reader acceptance remains
open as listed above; this is not a measured Bigme/Boox performance gain.

## 2026-10-31 — Published prose ribbon, local UI-reference follow-up

User says "Kör alla", first extending the NON-manga header bookmark to the full
header height, publishing it, then continuing the five reviewed OrbitUI items.
Ereader is clean at public `3cd30288`; commit
`6c05155cb96395b656f85c47b4924523488715a1` is pushed to its main. The straight
body now reaches `header_top_margin + measured text height`, preserving width,
notch, contrast, bookmark state/refresh and thumbnail safety. Manga is untouched.
All 51 header cases pass in both Lua/LuaJIT, diff/secret checks pass, and GitHub
contents confirms exact public blob `7b48586881e5991888ba4c7038a5bf175ca83c48`.
Patch Manager's normal numbered-patch discovery publishes this without a new
manager release; enabled/disabled state is preserved and restart is required.

OrbitUI implementation stays local on `feature/ui-refinements-20261031`, from
`4686cbea`, retaining the approved unpublished night fixes. "Publicera sen" above
applies to the preceding header task, not to an OrbitUI release after the list.
VERSION remains Beta 19 and public bytes/tags stay untouched. No new upstream,
inspiration-watch target, external message, hardware patch or remote sync writer.

Reviewed design references are modern_menu `6aef188c71a60dda2a69c812f6f7e05ba600c285`,
Library GUI `c7e6030082fac4b7bd170379e6eb5fcb618946a0` and KiKome
`b232f18bf00d9efe7bedefbc1b844091c2a39996`. Independent integration code is used,
not their engines, assets, cache formats, move/delete code or global menu/paint
wrappers. Import/source pins stay exactly as before.

1. Shared typo search: native repository optional matcher callbacks preserve its
   source/genre filtering and exact standalone behavior. Host matches exact,
   accent-folded, then bounded UTF-8 word edits/transpositions/prefixes; short
   words stay exact, user opt-out is live. Rank original book records before the
   cap. Resolve the native lower-case helper once, not per compared field.
2. Shelf counter's visible dropdown opens sort/filter/view/counts, native page
   jump and advanced sorting. Read-only local 5% classification; no status write.
   Separate bounded per-profile/chip/drill preferences preserve native defaults,
   unknown schema/fields and other places. Optional compact lists use native
   row/density limits and date tokens. Quick book listings keep scope/filter
   first, slice before cover hydration and retain safe Android/native cover
   owners; whole-list reads are metadata-only. Expire listing caches after a
   change. Native cover-preview pins and bookcase series-block/volume order win.
3. Shared settings get an optional native MenuHost location row/ancestor picker
   at every nested level and navigation cues, preserving native pages/Back/
   checks/holds/close. Native pagination remains the visible-widget owner;
   there is no new all-KOReader menu renderer or global setDirty wrapper.
4. Detail header shows title/author/cover/progress; a lazy escaped read-only
   technical tab before Edit preserves source tabs, native open/close/plugin
   actions and independent zoom. "Read now" is the original callback. No
   extra metadata/history stat work for the simplified header itself.
5. Four fixed opt-in diagnostic labels plus a reproducible synthetic CPU
   benchmark. Reports remain bounded local scalar timings, no book/query/path/
   account/raw-error logging. The 200/2,000/5,000-book benchmark excludes disk
   scan, native images, widgets, paint and e-ink latency. No device speed claim.

All owned wording/help is Swedish/English. Small optional component seams are
documented by C10; all other integration lives in existing core/adapters. No new
installed runtime path, bootstrap/OTA/file-limit change, artwork, font/language
removal, settings migration, book/file/cache deletion or external sync change.
Verification evidence is kept in ignored `test-results/ui-refinements-20261031/`.
Final source review additionally catches light group members that are path-only:
shared queries now prefer their existing `books_meta`, and optional quick-order
queries ask the native producer for the appropriate sort keys without changing
saved priorities. Remaining stubs reuse the light map; date ordering uses native
TokenRecord read-only proxies and unwraps back to the original metadata records.
Regression coverage includes actual native history/mtime resolution, not only
already-enriched fixtures. No whole-list cover decode or data writer is added.

Final implementation/package candidate is
`885b16f6a435e852ba92d5cf069b9a1a415a3b10` (main feature `48ad7930`, then
native metadata/date correction). Fresh sequential LuaJIT and Lua full gates
pass: 133 Python/four unchanged optional skips; all 90 root Lua files; 487
Bookshelf suites/zero failures/three normal SQLite exclusions; 13 SimpleUI files;
396 mapped paths, 1,087 syntax files and all 43 catalogs. Fresh sealed-root
invocation reruns pass in both interpreters; some legacy fixtures remain source-
only, backed by the complete byte-for-byte source-projection audit. Minimum and
current native input/dialog owners pass all 28 quick-control cases under both
interpreters. All 11 native night-raster cases pass on Android/non-Android CBB
and software paths. Actual public Beta 18's native libarchive/SHA installer
passes full inventory extraction, missing-module rejection, activation/restart/
rollback, truncation recovery, external snapshot/persistent rollback and
interrupted obsolete-runtime cleanup retaining user/unknown/modified files.

The development-only same-version ZIP is 9,045,389 bytes / 26,558,864 expanded,
2,066 entries and the identical 1,999 inventory files plus manifest / 2,000
installed API-1 paths. SHA-256
`1300e5237b3802e6dd7b31de2cdb19b6c23525e7c46a400526c6f8562086648d`.
Exact source projection, checksums, unchanged public bootstrap/entry/map/pins,
unchanged assets/SimpleUI since the night correction, 44 outgoing source blobs'
held-art exclusion and Gitleaks pass. Synthetic 5,000-book LuaJIT typo matching
has CPU median 24.126 ms/p90 26.323 ms here; plain Lua median 35.869 ms/p90
50.502 ms. This is synthetic metadata-only Mac CPU, NOT a reader/cover/paint
performance claim. Ignored `verified-*` logs under the evidence directory retain
the exact runs. Verification-only docs do not rebuild or replace that ZIP.
No OrbitUI push, tag, release, live OTA, reference-watch activation or physical
device change occurred; public Beta 19 remains immutable.

Native fonts/touch/keyboard, group presentation, compact lists, scopes/restart,
cover quality, old default layouts, reader return, night/day, rotation and sleep
on Bigme/Boox remain device checks, not established by headless success.

## 2026-10-30: Local Kobold follow-up and separate inspiration monitoring

User approves the search/collection recommendations and explicitly confirms
"Ja, bygg bevakningen också" for selected reference-file monitoring. Local
branch `feature/search-collections-inspiration-watch-20261030` starts from clean
public `71442369`. This is implementation authority, NOT a push/release or
GitHub activation request. VERSION remains Beta 18; imported source pins,
bootstrap/API 1 and public assets stay unchanged.

- Shared search: ten local query/scope pairs in the existing store, Clear,
  paged recent choices, relevance/title/author/series ranking before the cap,
  original grouped/profile/current results and native book callbacks. Explicit
  deleted scopes fail closed; future history schemas survive; old dialog and
  queued navigation callbacks become inert. No new index or account/provider IO.
- Manual local collection contents: a small optional manage-only native seam
  opens the host LibraryModal editor. Member/add/change views use a keyboard-
  reachable view picker rather than crowding the native shared title/tab row.
  Search/clear, title/author sort, staged counts/undo, Save/Cancel and responsive
  row counts retain native paging/focus/close. Save delegates to ReadCollection
  for one collection, preserving unrelated membership and detecting stale or
  missing additions before writing. Restore memory on native write exceptions.
  Favourites and folder-managed collections retain their KOReader owner. No
  remote Hardcover/list writer, metadata or book-file operation is added.
- Inspiration watcher: explicit per-idea path mappings and separate reference
  snapshots for Kobold, Bookshelf-OS, CyberUI, VOS, ProjectTitle and Zen-OS.
  VOS is comparison-only; the others are design references, not vendored code.
  Bookshelf-OS's current source tree exposes README only, so report README and
  release/asset signatures with an explicit manual-code-review warning. Scan
  individual commits/all merge parents and both rename paths, not merely a net
  diff. Filtered irrelevant changes/timestamps/OrbitUI commits do not change
  notification fingerprints. Missing paths, rewritten history, oversized pending
  history and API/fetch failures are explicit; errors never become "zero changes".
  Separate daily report-only GitHub workflow/issue uses current-main checks and
  retry-safe comments. No issue, workflow, merge, tag or release is activated by
  this local work. No reference code is executed or installed.

All owned UI wording has Swedish/English translations. All runtime work uses
existing files; scripts/config/tests/workflow are export-ignored. The only
component change is the optional collection-manager action (12 lines), absent
in standalone/book/bulk modes. Full/sealed verification is recorded below when
completed; tests additionally exercise the complete LibraryModal/PickerCell and
collection-manager owners, not only simplified dialog doubles. They exposed and
fixed native nil-on-clear, title/tab crowding and excessive landscape height.
Native glyph/font/touch/rotation/sleep/reader-underlay acceptance on Boox/Bigme
remains open. No measured speed or memory claim and no installed device change.

### Local verification (not a release)

Source/package candidate `3e01ee0f6c09f5eb0f09b9b48ab6aa716cf9eb35`
passes complete sequential Lua/LuaJIT gates (133 Python tests/four unchanged
optional source-pixel skips, 88 root Lua files, 487 Bookshelf suites/zero failures/
three normal SQLite exclusions, 13 SimpleUI files). Final root tests additionally
pass under both interpreters against sealed bytes after the last UI refinements.
Map stays 396; syntax verifies 1,084 files; all 43 catalogs pass. New coverage
includes ten offline watcher cases, six additional shared-search cases, ten
collection-content cases and one complete native dialog-builder case across
portrait/landscape, Swedish/English and multiple screen sizes. Approximate test
font metrics are not native text-shaping or physical touch acceptance.

Development ZIP: **9,020,942 bytes**, expanded **26,483,282 bytes**, 2,066 entries,
unchanged 1,999 inventory files plus manifest / 2,000 API-1 installed paths.
SHA-256 `c2872382a7f4f71406c24f0cfca0d9cd8eb825f51fba677afb4d8fc5eb1f64dd`.
Exact source projection, checksum/size inventory, path equality and outgoing
18-blob artwork audit pass. Bootstrap, VERSION, source pins, module map, all
SimpleUI files and Bookshelf files except the 12-line optional action are
byte-identical to the previous development package; all artwork/fonts/icons
remain identical. Gitleaks finds no leaks in the sole outgoing implementation
commit. The original public Beta 18 ZIP retains digest
`9205d218043989cbbd89aac90a6b6df8305f3f587c05efa2602f28cdb616ce27`.
This same-version development package must not replace public Beta 18 assets.

Read-only live collection succeeds for all six reference snapshots with no
missing configured paths and zero new matching commits at initial baselining.
Bookshelf-OS's release-only/manual-review warning remains explicit. No issue
publisher or GitHub workflow is run locally. Evidence is in ignored
`test-results/search-collections-watch-20261030/` (full/sealed/native-owner,
live JSON/Markdown, package/audit and secret logs). Verification-only docs do
not rebuild or replace the sealed artifact. No push, tag, release, source import,
OTA activation or physical-device/performance approval is implied.

### Subsequent push authorization

The user now explicitly requests "Pusha", superseding the local-only boundary
for this work. Fresh origin fetch confirms a clean fast-forward from `71442369`
with only the two already-verified feature/verification commits. Include this
authorization documentation, audit all outgoing history again, push main and
check the normal CI plus first separate inspiration-watch run. Workflow issue
creation/reporting is the intended activation; no new upstream import, version,
tag, release or OTA asset upload is authorized. Runtime remains the sealed
`3e01ee0f` candidate, not a replacement for public Beta 18 assets.

## 2026-10-02: Initial OrbitUI import

- Bookshelf fork: `v5.2.2.3`, `2d46b259028ddbebc0159effe6171abb14520868`.
- SimpleUI fork: `2.7.2-beta.5`, `a8bbbdb89dcce9a4b9d86cfa321c8cecce9b030f`.
- Included Bookshelf upstream: `dc96d18848cfc8dfb543b9ae9aec77e65fd00b0a`.
- Included SimpleUI upstream: `ade0df9eca195c2cf8134005025f4b971e681ac0`.
- History imported without squash, in separate subtree commits. Embedding seams
  are described in `UPSTREAM.md`; neither predecessor repository was modified.
- OrbitUI foundation: `08175cb353e7018ebe51f1e999dbccadc4577037`.
- Verification: 39 OrbitUI integration tests; 310 Bookshelf suites passed with
  3 skipped; 13 SimpleUI test files passed, under Lua and LuaJIT. GitHub Actions
  run [37050332399](https://github.com/komadorirobin/orbitui.koplugin/actions/runs/37050332399)
  passed. Seven inherited translation failures remain explicit hash-bound
  exceptions; see `TESTING.md`.
- Device: not yet tested on the Bigme. Manual alpha package only, no OTA release.

## 2026-10-02: Monitoring policy

The user chose automatic monitoring with reviewed merges in the development
conversation, not automatic merges or releases. Exact tracked branches and
already-integrated upstream pins were recorded in `sources.json`. This records
existing ancestry; it does not import any additional upstream code.

The monitor's current counts, commits and releases live in the status issue and
Actions artifacts, not in this log. Changing counts must not create fake merge
entries or repeatedly edit source files.

## 2026-10-03: Public preview and whole-package OTA

The user explicitly requested a release and OTA, and approved making the OrbitUI
repository public. This is a preview release, not device acceptance or an
upstream merge. Both component pins and the original standalone channels remain
unchanged. No automatic release workflow was added.

Contracts C01, C08 and C09 now include a stable bootstrap and versioned runtime
slots. Existing initialization moved to `core/orbitui_plugin.lua`. The common
updater verifies complete packages, selects code on restart and preserves a
previous version without rolling back settings or reading progress. The stable
bootstrap may not be changed by OTA API 1; incompatible changes require a manual
installation. `OTA.md` describes limits and recovery.

Verification includes Lua/LuaJIT suites, package inventory/checksum tests,
native libarchive/SHA smoke tests, interrupted-start recovery and real
LuaSocket/LuaSec HTTPS access. Device UI, restart and suspend/resume on the Bigme
are still unverified. Existing SQLite/slow-geometry skips and translation
exceptions remain; no new exceptions were introduced.

Before changing visibility, all 2,843 reachable commits were scanned with
Gitleaks. Two alerts were reviewed as non-secret upstream source (column-key
constants and the packed pinyin table); the worktree had the same pinyin-table
false positive. No detected credential was published. This scan is not an
absolute guarantee that all possible secret formats can be recognized.

## 2026-10-03: Reviewed Bookshelf and SimpleUI upstream merge

Scope: the user requested "Merga upstream" for OrbitUI. Both tracked branches
were reviewed and merged, without a release or any change to the old forks.

- Bookshelf `master`: `dc96d18848cfc8dfb543b9ae9aec77e65fd00b0a` ->
  `21e005a79900c210067128f674eef745c8a545ef`, 176 previously missing commits.
  Includes v5.3.0 and the fixes through that tip. Unsquashed subtree merge:
  `af71336f4b9d81cf28dac6fe7f39a254137afd59`.
- SimpleUI `main`: `ade0df9eca195c2cf8134005025f4b971e681ac0` ->
  `3444cc9c03756df1b4c7cb1847d56f517116f842`, 21 previously missing commits.
  This is the tracked development branch, not a downgrade to the watcher's
  latest stable label 2.7.1. Unsquashed subtree merge:
  `5d40154e838840ee854d92a60b5c284c831cba3e`.
- Main adaptation commit: `4cda52779ab0a7e8b2eb2dd64c1084394ae0cc45`;
  the following documentation/package-check commit records this review.
  `sources.json` advances only the integrated upstream pins; original fork
  provenance remains unchanged. Module map regenerated: 261 canonical paths.

Review covered contracts C01-C09. Notable incoming changes: Bookshelf themes,
planks, ornament packs, wallpaper management, gesture switches, drilldown filter
retention, reading-goal/stat corrections and scoped page-count scans with
suspend protection. SimpleUI adds per-element font controls, module opacity and
frames, live collection folders, resolved metadata-query caching, night icons,
quick-settings fixes and mounted-cover refresh fixes. No performance improvement
has been measured on the Bigme.

Conflict and integration decisions:

- C01/C06: OrbitUI remains the sole plugin owner. The new SimpleUI checker must
  not auto-disable plugins or rename user patches. OrbitUI reports incompatible
  active UI plugins through its read-only guard instead. KOReader older than
  v2025.08 is rejected before either component initializes, rather than loading
  half of the combined UI. Existing preload-hook priority is unchanged.
- C02/C03/C07: preserve the Home/prose/manga dock, its gesture priority, native
  reader/profile lifecycle, page-number long-press sorting, transparent
  title/footer option, BookOrbit Cover Deck source, dynamic section labels and
  custom-action icon mapping. Bookshelf's gesture switch for the page-number
  hold is named for sorting rather than claiming it cycles styles.
- C04/C07: keep Android-safe extraction/poll policy. After SimpleUI's chrome
  change, book/stat slots now retain both mounted wrapper and module-content
  references. Stats update the content, rebuilds retarget both stats and cover
  polling, and book modules are not updated twice in one refresh. Existing
  light-background/label wrappers remain independent of upstream chrome.
- C05: Hardcover remains link/enrichment-only on the KOReader side; BookOrbit
  is still the intended progress writer. Sync-prompt sequencing and external
  BookOrbit/MAL/Patch Manager integrations were not replaced.
- C08: explicitly defer Bookshelf 5.3's automatic settings/database/cache and
  ornament moves. The path adapter keeps existing flat filenames; three
  status-line keys stay authoritative in `G_reader_settings`. Reads and writes
  therefore remain visible to earlier OrbitUI and external header patches.
  New content folders still work, and ornaments in both old/new folders are
  read without moving the user's files. The two added book-facts highlight
  columns are additive; old queries remain compatible. Do not manually run the
  upstream migration while this adapter is active.
- C09: bootstrap API 1 files, root VERSION, release tags and OTA channel are
  unchanged. New plank/shadow assets are explicitly checked in runtime archives;
  upstream README-only logos/screenshots remain excluded.

Verification: 31 Python tests, 75 OrbitUI integration cases, 343 Bookshelf suites
and all 13 SimpleUI test files pass under Lua and LuaJIT. The three existing
SQLite/slow-geometry suite skips remain, as do the two per-case native font/UI
skips. No new failure waivers. All 41 translation catalogs pass after fixing
redundant plural forms and the Lithuanian rule; the old seven hash-bound
translation exceptions were removed. Updated test doubles follow upstream API
changes, and ornament filesystem tests now support both GNU and BSD stat/touch.

The clean candidate package passes inventory checks and native libarchive/SHA
OTA smoke tests: complete extraction, missing-file rejection, activation,
restart, rollback and truncated-download recovery. This is an unpublished test
package, not a replacement asset for the existing alpha. A fresh watcher check
at 06:34 UTC reports zero missing commits for both tracked branches.

Device acceptance remains outstanding: Home module chrome/fonts/labels, shelf
themes/ornaments, navigation/profile actions, existing settings/link retention,
external patch behavior and suspend/resume need testing on the Bigme B7 Pro.
The merge is **not published to OTA**; a separate release request is required.

## 2026-10-03: OrbitUI 0.1.0-alpha.3 release preparation

The user explicitly requested publication after approving the shared
"Uppdatera OrbitUI" menu labels. This preview includes the reviewed upstream
merge above, not any additional upstream commits. The label adapter and menu
hooks were committed separately in `942ace5e`; the original forks are unchanged.

Contracts C08/C09 retain the exact API 1 bootstrap and whole-package installer.
Root VERSION advances to `0.1.0-alpha.3`, and the About text reflects Bookshelf
5.3.0. Update entries still route to the same OrbitUI updater. Menu regression
tests cover both embedded labels/routing and the standalone label fallback.

Pre-release tests pass under Lua and LuaJIT: 31 Python tests, 80 OrbitUI cases,
343 Bookshelf suites and 13 SimpleUI test files. The existing three suite skips
and two per-case native font/UI skips remain. All 41 translation catalogs pass.
The bootstrap, HTTP transport and OTA installer are byte-for-byte unchanged
from the published alpha.2 tag; package and published-byte checks remain
mandatory release gates.

The user reports successful initial startup/navigation of alpha.2 on the Bigme,
with a subjective impression of faster dock navigation. No timing benchmark,
full device checklist or device OTA/rollback test has been completed. The new
merged version therefore remains an alpha prerelease. Publication requires the
checks and draft-asset verification in `OTA.md`; GitHub's release/tag and Actions
record the final published revision and automated results.

## 2026-10-03: Reviewed Bookshelf 5.3.1 merge

Scope: the user requested "Merga upstream" for OrbitUI after the folder-pager
divider fix. Both tracked branches were checked; only Bookshelf had new commits.
The previous unpublished fix in `3f375ecd` remains intact. The old standalone
forks and their update channels were not modified.

- Bookshelf `master`: `21e005a79900c210067128f674eef745c8a545ef` ->
  `9633b0319cc282ec7bcb85e7b5a400bff328d7da`, 11 previously missing commits.
  Includes v5.3.1 plus its two README follow-ups. Unsquashed subtree merge:
  `2ba033f36f0ba2245dc380bc1b6c23d72d2cda86`.
- OrbitUI adaptation: `7dea52b908b420df0feb599ad013af592ae29198`.
- SimpleUI `main`: unchanged at `3444cc9c03756df1b4c7cb1847d56f517116f842`,
  zero missing commits. Its tracked development version remains 2.7.2-beta.5;
  the watcher's informational stable label 2.7.1 is not a downgrade instruction.
- `sources.json` advances only Bookshelf's integrated upstream pin. Original
  fork provenance, module map (261 paths), root VERSION and OTA channels stay
  unchanged. A fresh read-only check at 15:28 UTC reports zero missing commits
  for both tracked branches.

The review covered the complete commit list and net diff: key/D-pad navigation
for the footer, book-detail tabs, cover grid, shelf editor, resizing and spine
shelves, plus whole-group navigation from book-detail pills. No runtime modules,
dependencies, migrations or assets were added or removed. No synchronization
writer, installer or background network behavior changed.

Conflict resolution and semantic adaptations:

- C02/C07: the one textual conflict was in `_test_swap_footer_region.lua`.
  Retain upstream's realistic outgoing row at `0,0` with `getSize`, and the
  fork's dock case. Production footer refresh geometry now uses the same
  dock-aware anchor as its placement, retaining upstream's focus-ring extension
  and widget offsets. The regression test reproduces the otherwise 120-pixel
  displacement with a 1264 x 1680 viewport and reserved dock.
- C07: the transparent-title/footer option still suppresses the divider in
  folder/list and full-screen module views without removing the hero, chip or
  list panels. All 12 painter regression cases pass after the import.
- C10: forward the new `whole` argument through the Home/shared book-panel
  controller, and retain it in current-shelf search references. Whole groups
  omit only the chip filter; normal groups and folders retain it, profile scope
  is preserved, and the saved shelf filter is not mutated. New integration tests
  failed before these adaptations and pass afterward.
- The new upstream drill-restoration test supplies the fork's profile-scope
  helper and verifies that scope is preserved. New footer tests supply the dock
  helper. These are test-double adaptations, not new failure exceptions.
- C01/C03-C06/C08/C09: shared ownership, reader-opening routes, caches, Hardcover
  link-only behavior, external plugins/patches, settings paths and bootstrap are
  unchanged. No upstream behavior was deliberately dropped.

Verification: Lua and LuaJIT full suites pass with 31 Python tests, 123 OrbitUI
integration cases, 350 Bookshelf suites and all 13 SimpleUI test files. The three
existing suite skips (two native SQLite suites and the opt-in exhaustive geometry
sweep) and two per-case native font/UI skips remain. No new waivers. All 41
translation catalogs pass, LuaJIT verifies 681 Lua files, and `git diff --check`
is clean.

The clean committed candidate ZIP passes inventory/integrity checks: 422 entries
and 392 runtime files. Native libarchive/SHA smoke tests pass full extraction,
missing-module rejection, activation, restart, rollback and truncated-download
recovery. This is a local development package, not a replacement for the already
published alpha.4 ZIP. Do not upload it under that existing release.

Device verification remains outstanding for key focus, footer refreshes above
the dock, transparent folder pagination and whole-group navigation/search from
Home and filtered shelves. `TESTING.md` records those checks. No Bigme performance
or stability improvement has been measured. **Not published to OTA**; publication
and a version bump require a separate request. Existing installation/recovery
instructions and data paths remain applicable.

## 2026-10-03: OrbitUI 0.1.0-alpha.5 release preparation

The user explicitly requested publication of the reviewed merge above. The
release also includes the unpublished transparent folder/full-screen pagination
fix in `3f375ecd`; it does not import additional upstream commits. Bookshelf is
5.3.1 through `9633b031`, and SimpleUI remains at `3444cc9c`.

Root VERSION advances to `0.1.0-alpha.5`. Bootstrap API 1, the bootstrap files,
HTTP transport and installer are byte-for-byte unchanged from alpha.4. Keep this
a prerelease in the existing preview OTA channel, with both ZIP and SHA-256
assets. Never overwrite the previously published alpha.4 package.

Both local Lua/LuaJIT runs pass: 31 Python tests, 123 OrbitUI integration cases,
350 Bookshelf suites and all 13 SimpleUI test files. The three existing suite
skips and two per-case native font/UI skips remain; no new waivers. All 41
translation catalogs pass. Anonymous HTTPS access also passes with the actual
LuaSocket/LuaSec transport in an isolated Linux test environment.

Clean-commit packaging, native archive/hash installation, draft-asset download
verification and anonymous published-release installation remain publication
gates per `OTA.md`. The GitHub release/tag and Actions record the final commit
and results. Device verification remains outstanding as listed in `TESTING.md`
and the alpha.5 release notes; headless OTA testing is not device acceptance.

## 2026-10-03: Per-icon Material weights (unreleased local change)

The user explicitly requested per-icon weight selection and a default of 300.
This intentionally updates C07/C08: unweighted Material selections use 300
instead of 500; icon identities and other icon sources are unchanged. Explicit
200/300/400/500 choices retain their weights through restarts and OTA-slot
rebasing. No settings migration or variable-font rendering is introduced.

The host adapter owns preview state and the weight popup. Bookshelf has only
two additional seams: an optional pre-construction picker hook and forwarding
the current start-menu icon. Preserve these along with all four static SVG
inventories when merging. `ICONS.md` documents identifiers and legacy aliases;
`TESTING.md` records the automated coverage and outstanding device checks.

This is not an upstream import. Baselines, VERSION and the published alpha.8
assets are unchanged. Publication requires a separate request; **not published**.

## 2026-10-03: OrbitUI 0.1.0-alpha.9 release preparation

The user explicitly requested publication of the per-icon weight feature above.
Root VERSION advances to `0.1.0-alpha.9`; all earlier published assets remain
immutable. No upstream commits are imported and neither integrated pin changes.

C07/C08 retain the approved default change to 300 and independent explicit
weights. All four static SVG inventories and the backward-compatible flat aliases
ship in the runtime ZIP. Bootstrap API 1, all three bootstrap files, the HTTP
transport and installer are unchanged from alpha.8. This is a prerelease in the
existing preview OTA channel, not a stable or device-accepted release.

Publication gates are the complete Lua/LuaJIT suites, 41 translation catalogs,
a clean-commit runtime ZIP, native archive/hash installation using the published
alpha.8 installer, downloaded draft-asset verification and anonymous published
release discovery/installation. `docs/releases/0.1.0-alpha.9.md` records the scope
and remaining device gaps; `TESTING.md` retains the Bigme checklist. No changes
to books, reading progress, synchronization ownership or stored preferences are
part of this release.

## 2026-10-04: Cover-facing shelves (unreleased local change)

The user requested that every book face cover-forward in the shelf/spines
display instead of mixing front covers and spines. This is an intentional C07
presentation change, not an upstream import; neither component pin advances.

The OrbitUI UI adapter fixes `_spineFaceOut()` to the native `all` policy for
existing/new Library and Manga shelves. Keep both render and pagination on
`_spinePlanBase` so they agree about the wider covers. The chip editor's optional
`face_out_override` displays All books read-only instead of offering ignored
choices. Preserve both adapter hooks and this small component seam on merges.
No custom renderer, new layout algorithm or settings migration is introduced.
Saved face-out choices remain intact for C08 rollback; grid/list/Auto modes,
book data, sync ownership, shelves and ornaments remain native.

Five focused regression tests cover the policy, shared plan options, no recent
scan, native editor behavior and saved-draft preservation. Full Lua and LuaJIT
suites pass, including 350 Bookshelf suites (0 failed, 3 known skips: two native
SQLite suites and the optional exhaustive geometry sweep). All 41 translation
catalogs pass. A private candidate ZIP passes runtime layout/inventory and ZIP
integrity checks; the published alpha.11 archive remains byte-identical.
Device checks are recorded in `SHARED_UI.md`; physical Bigme rendering has not
been verified. VERSION and the public OTA package are unchanged. Not published.

## 2026-10-04: OrbitUI 0.1.0-alpha.12 release preparation

The user explicitly requested publication of the all-cover shelf change above.
Root VERSION advances to `0.1.0-alpha.12`; earlier published releases remain
immutable. There is no upstream import or pin change. The intentional C07
orientation policy and C08 settings-preservation contract remain as documented.

Publication gates are both full Lua suites, translations, a clean-commit runtime
ZIP, native OTA installation/rollback using the published alpha.11 installer,
downloaded draft-asset verification and anonymous public discovery/installation.
The three bootstrap files, bootstrap API 1 and installer are unchanged. This
release stays in the preview channel; headless checks are not Bigme acceptance.
See `docs/releases/0.1.0-alpha.12.md` for scope and remaining device checks.

## 2026-10-04: Dock-aware bookcase height (unreleased local correction)

After installing alpha.12, the user confirmed the cover-facing style but reported
the lower shelf under the pagination controls and dock. `_collapsedSpineSplit`
still used the full widget height; the grid, list and expanded paths already
subtracted `_simpleUIReservedBottom()`. Its independent footer estimate also
ignored the live shared reservation. Correct both inputs instead of clipping
the books or changing saved density/hero preferences. `_rebuild` now uses the
visible footer reserve rather than only its outer box, so negative top margins
cannot give those pixels back to the rows through gap redistribution.

This repairs C07's viewport boundary without changing C02 navigation, C08
settings, orientation policy, sync ownership or upstream pins. Preserve the
small component geometry fix during future merges. Seven new tests in
`_test_tall_screen.lua` exercise native methods and the rebuild's footer sizing;
five reproduce the old failure in both Lua and LuaJIT. The fixture's two-row
Bigme layout overran by exactly its 160px dock height. The corrected 40-test
suite passes, including 432 viewport combinations. Full Lua and LuaJIT suites
also pass: 350 Bookshelf suites, 0 failures and the same 3 known skips (native
SQLite and opt-in exhaustive geometry). All 41 translation catalogs pass. A
private candidate ZIP passes inventory/layout and archive integrity checks.
Physical rendering still needs the follow-up documented in `SHARED_UI.md`.
Not published; VERSION and the public alpha.12 assets remain unchanged.

## 2026-10-04: Prepare 0.1.0-alpha.13 preview publication

The user explicitly requested publication of the dock-aware bookcase height
correction. Advance the root VERSION and add alpha.13 release notes without
changing upstream pins, the stable bootstrap, API 1 or the installer. Retain
saved row counts, normal hero size, all-cover orientation and reading data.

Release gates: both Lua runtimes, translations, clean-commit packaging and sealed
inventory checks; native OTA from the actual published alpha.12 ZIP, then draft
asset download/checksum verification and both CI jobs. After publishing, verify
anonymous public downloads and live discovery/installation with the alpha.12
installer, including restart, rollback and rejected incomplete packages.
This stays a preview: the reported overlap has headless regression coverage,
but the corrected rendering still needs the user's follow-up device check.
See `docs/releases/0.1.0-alpha.13.md` for scope and update instructions.

## 2026-10-04: Author-matched ornaments and alpha.14 publication preparation

The user requested bundling the prepared Joyce and Woolf busts, placing them
beside the correct authors' books, and publishing the next release. This is an
OrbitUI-only addition under C11, not an upstream import. Component source and
both upstream pins remain unchanged. Root VERSION advances to alpha.14; the
stable bootstrap, API 1 and existing update channels are unchanged.

The runtime adapter seeds the Modernists pack once without replacing existing
files, settings or deleted artwork. It filters author busts out of the ordinary
deck, then wraps native fill hooks to reserve a bust beside each matching run.
Native balancing keeps the pair together. Author metadata is matched exactly
after normalization, including inverted names; folder covers and titles do not
imply authorship. Off/disabled settings are respected. Keep page-boundary resets
and the author-lead empty-row rule together: ordinary row-end ornaments yield
to a book/bust pair so full pagination matches isolated page rendering.

The two images retain their distinct derivative-art licenses and notices:
Joyce CC BY-SA 4.0; Woolf CC BY-NC-SA 4.0 (non-commercial only). They are not
relicensed under the software's AGPL. The earlier manual preview pack is also
matched, with released pieces taking priority to avoid duplicates. Code rollback
does not remove the installed pack; pre-alpha.14 versions need it disabled if
random placement is unwanted.

Both full Lua runtimes pass, including 23 new Lua cases, 41 Python tests (two
new asset checks), and 350 Bookshelf suites with 0 failures and the same three
known native-SQLite/opt-in geometry skips. Author placement includes 27 complete
pagination/page-render combinations. All 41 translation catalogs pass. Release
gates also require a clean-commit sealed package, native OTA from the actual
published alpha.13 ZIP, verified draft downloads, both CI jobs, then anonymous
public discovery/download/installation. Keep this a preview: physical Bigme
rendering and touch checks are outstanding. See `ORNAMENTS.md` and the alpha.14
release notes for controls, recovery and device follow-up.

## 2026-10-04: Eight additional author busts (unreleased)

The user approved the proposed Strindberg, Lem, Dylan Thomas, Thomas Mann,
Dostoevsky, Hamsun, Lispector and Musil ornaments. Add them as a separate Authors
pack under C11, extending exact full-name matching and keeping the existing
placement planner. Independent install markers permit an alpha.14 upgrade
without overwriting edits, restoring deleted artwork or changing enablement.
Preserve that additive migration during future upstream merges.

All eight transparent PNGs retain their generated bytes and provenance. Notices
and exact prompts distinguish reference adaptations from four original portrait
interpretations; the latter do not reproduce restricted commercial/museum busts.
Keep the per-image licenses separate from software licensing, including the
non-commercial restriction on Dostoevsky. The Modernists pack is unchanged.

Both full Lua and LuaJIT suites pass: 22 author-placement tests, 14 seed tests,
43 Python tests and 350 Bookshelf suites with 0 failures and the same three
known SQLite/opt-in geometry skips. The 27 pagination configurations now cover
all ten authors. All eight images render in the desktop artwork preview on
light/dark/patterned backgrounds; its mobile layout has no horizontal overflow.
Physical Bigme shelf scale, touch behavior and author metadata still need the
user's follow-up. A clean-commit sealed runtime ZIP is the final packaging gate.

No component source, upstream pin, VERSION, bootstrap or public OTA change.
Not published. Rollback keeps copied artwork; disable Authors on alpha.14 or
older versions if unrelated-author placement is unwanted. See ORNAMENTS.md.

## 2026-10-04: Include Kafka in the unpublished Authors pack

The user identified Kafka's omission and requested his inclusion. Add an
original AI-assisted light-plaster portrait with retained RGBA/provenance bytes,
exact prompt and attribution. Register `Authors/Franz Kafka.png` for both seeding
and C11 placement; exact `Franz Kafka` and `Kafka, Franz` metadata matches use the
existing planner. Surname-only, family-name and title mentions do not match.
The Authors pack now has nine pieces; with Modernists there are eleven authors.

Authors has not been publicly released, so this completes its existing v1
manifest rather than migrating a deployed pack. No existing artwork, user
settings, upstream pins, component source or VERSION changes. Both full Lua and
LuaJIT suites pass, including 23 author tests, 14 seed tests, 43 Python tests and
350 Bookshelf suites with no failures and the same three known skips. All
eleven authors participate in the 27 pagination combinations. The visual
preview loads all nine Authors images on light/dark backgrounds, with no
mobile horizontal overflow. Validate the clean-commit sealed runtime ZIP as
the final packaging gate before considering this candidate ready for device testing.
Bigme rendering/touch confirmation remains outstanding. Not published.

## 2026-10-04: Alphabetical series blocks on bookcases (unreleased)

The user approved keeping series together while interleaving them with single
books by series name (first volume title as fallback). This deliberately changes
C07's bookcase ordering, not saved sort preferences or grid/list ordering.

Two paths needed correction: folder sections kept filesystem order and only
sorted their own members, while mixed Series-source shapes lacked a title and
therefore sorted after standalone books under the Title key. Install small
optional repository hooks before either window is sliced. The pure policy and
canonical-module adapters live in `core/orbitui_shelf_sort.lua` and
`adapters/orbitui_shelf_sort.lua`; preserve these seams in future imports.

Title/author/series-primary sorts compare entire blocks using native sort keys.
Reverse affects the block alphabet, not ascending volume order. Keep folder
labels, paths and author metadata for navigation and C11 ornaments. Letter
scans use the same scoped folder producer and transient block keys on output
copies; temporary spine flags are restored even after a scan error. Cached
source records/shapes, persisted priorities and reader progress are unchanged.
No new walk, cover hydration or network request is added. Nonalphabetical and
grid/list behavior remains native.

Verification: both full Lua and LuaJIT runs pass, including 214 OrbitUI cases
(13 new sort tests), 43 Python tests, 350 Bookshelf suites and all 13 SimpleUI
test files. Bookshelf has 0 failures and the same three known suite skips
(SQLite and opt-in exhaustive geometry). Tests execute the actual folder
producer and series readout as well as the adapters: Moberg order, different
first-title/series-title, reverse, missing/decimal indices, title fallbacks,
scoped/filtered pagination, warm reads and error-safe letter scans.

No upstream import/pin, VERSION, bootstrap or public OTA change. This remains
unpublished with the author-bust additions. Validate the clean-commit runtime
ZIP before device testing; Bigme layout, book selection, letter jumps and bust
placement still require the checklist in SHARED_UI.md.

## 2026-10-04: Colour Japan ornaments replace stock plants (unreleased)

The user requested bonsai, cats and Japanese shelf decorations instead of the
stock cacti, and confirmed a colour screen. Add five original AI-generated
transparent PNGs in a separate Japan pack: pine bonsai, red maple bonsai,
sleeping calico, maneki-neko and daruma. Retain the exact generated RGBA and
provenance bytes, with prompts, hashes, separate CC BY 4.0 notices (to the extent
applicable) and native placement metadata. These are normal deck ornaments,
not author-bound pieces. C11's eleven author busts and matching stay unchanged.

Extract the existing atomic additive copy code to `core/orbitui_ornament_install.lua`;
Modernists, Authors and Japan keep independent markers. The adapter attempts
Japan separately, so either pack family can fail without breaking the browser
or the other installation. The user-approved C08 exception is a one-time,
reversible switch-off of only byte-identical native cactus.svg/template.svg in
their effective root. Do not delete artwork, overwrite custom same-name files,
change ornament frequency or enable a disabled Japan pack. A new-root custom or
unreadable file must not fall through to a legacy stock file. Persist the defaults
marker only after the settings write succeeds, and never repeat the switch-off
after a user re-enables a plant. Existing off entries and deleted artwork survive.

Both full Lua and LuaJIT runs pass: 227 OrbitUI cases (13 Japan regressions),
46 Python tests, 350 Bookshelf suites with 0 failures and the same three known
SQLite/opt-in geometry skips, and all 13 SimpleUI test files. All 41 translation
catalogs pass. Asset tests cover PNG colour/alpha format, generated-byte hashes,
provenance, notices and the matching preview references/defaults. The packaged
inventory check now requires every file in all three ornament packs.

The individual images and real alpha were inspected. The new desktop preview
could not be browser-rendered because browser control was unavailable; do not
claim a browser or physical-device visual pass. Bigme colour rendering, small
and width-constrained placement, light/dark backgrounds, touch controls and
re-enabling the old plants still need device confirmation. See ORNAMENTS.md and
`docs/japan-ornaments-preview.html`. Validate the clean-commit sealed ZIP as the
final packaging gate. No component source, upstream pins, VERSION, bootstrap or
public OTA changes. Not published; rollback retains user-side art and off settings.

## 2026-10-04: Shuffle ordinary ornaments once per KOReader session

The user approved a fresh random ordinary-ornament order at startup, stable
throughout browsing and normal suspend/resume. This deliberately changes C11's
cross-restart fixed deck order; author binding and frequency remain unchanged.
Use the existing native deck shuffle in the canonical ornament adapter, once
after seeding and the first nonempty catalogue, before list/page signatures
are captured. Empty catalogues defer the attempt; failures log once. Keep the
guard module-local, not per widget or profile. Native manual swaps and shuffles
remain stable until another explicit shuffle or the next process startup.

No component source, bootstrap, upstream pin, asset bytes or enablement changes.
Thirteen new tests exercise native deck/cache/layout code, session lifetime,
insertion, off settings, failure handling, page signatures and author adjacency.
Both complete Lua and LuaJIT logs pass: 240 OrbitUI cases, 46 Python checks,
350 Bookshelf suites (0 failures, the same three SQLite/opt-in geometry skips)
and all 13 SimpleUI test files. All 41 translation catalogs pass. Physical
Bigme checks remain outstanding; see ORNAMENTS.md. The subsequent user request
authorizes publishing this feature together with the accumulated local work.

## 2026-10-04: Prepare alpha.17 after publication interruption

The user explicitly requested publication, then asked to resume after the usage
interruption. Fetching origin found alpha.15 and alpha.16 published meanwhile:
alpha.15 tags the alpha.14 source; alpha.16 changes only VERSION and release
notes. Its downloaded, checksum-verified runtime has the old author-only adapter
and does not contain the additional ornaments or series-sort work named in its
notes. Merge origin's two non-conflicting commits without rewriting history,
published tags or assets, and use a new version, 0.1.0-alpha.17.

This release includes the four accumulated feature commits (additional busts,
Kafka, series blocks, Japan) plus the session shuffle above. Upstream pins,
stable bootstrap files, API 1 and existing component update routing stay intact.
Preserve the independent install markers, attribution/non-commercial notices,
one-time reversible stock-plant setting and session-only deck stability.

Release gates: rerun both full runtimes and translations on the reconciled
release tree, seal the clean-commit runtime package, test native OTA using the
published alpha.16 ZIP, verify downloaded draft assets and both CI jobs, then
publish and test anonymous discovery/download/activation with the old installer.
This remains a prerelease, not a claim of new physical-device acceptance. See
`docs/releases/0.1.0-alpha.17.md` for exact scope and rollback considerations.

## 2026-10-04: Reviewed Bookshelf and SimpleUI upstream merge after alpha.17

The user requested another upstream merge. Start from published alpha.17
(`5bdb66ca107f307c2334e19718215c1dedfd6cf6`) on the dedicated
`maintenance/upstream-2026-10-04` branch. Review all three missing Bookshelf
commits and all five missing SimpleUI commits, including their net diffs and
the current release notes; no branch or source repository changes.

- Bookshelf `master`: `9633b0319cc282ec7bcb85e7b5a400bff328d7da` to
  `74b825bb20aa5560129384910ad414bd2bebad75`; unsquashed subtree merge
  `8d5bcb0f`. Latest tagged release remains 5.3.1. New changes are test-only:
  portable GNU/BSD stat/touch helpers and a memoised row-budget source match.
  The exhaustive geometry sweep now runs by default, not only when opted in.
- SimpleUI `main`: `3444cc9c03756df1b4c7cb1847d56f517116f842` to
  `19874b3b8f02af34d849caee2ee13e7f6b8ecd94`; unsquashed subtree merge
  `ae110441`. Embedded metadata advances to 2.7.5. New runtime behavior covers
  safe Android zlib symbol probing/fallback, pagination callback lifetime and
  immediate streak refresh after spending a freeze.

Bookshelf's six textual conflicts are overlapping local macOS test fixes.
Replace the duplicate inline helpers with upstream's shared statCmd/touchAtCmd;
retain all tests and production code. SimpleUI conflicts are its version and
section-label implementation. Use the 2.7.5 component version, but preserve
OrbitUI's fresh label widgets, per-module styling and background wrappers.
Reintroducing upstream's widget cache would regress freed label text and
callback ownership. Keep the new page-nav screen_id, propagate it into the
primitive label signature, and retain the no-op close-lifecycle hook.

Semantic adaptation (C04/C07): upstream invalidateStreak unconditionally marked
book counts valid. A new regression reproduces false complete/zero counts when
OrbitUI has only partial stats. Require complete, still-valid counts before
carrying them over, without overriding full invalidation or directly reusing
previous-day snapshots. Valid counts still avoid another sidecar scan. Preserve
the upstream live-stats refresh and safe no-op when the provider is not loaded.
The Android loader probes all three inflate symbols inside pcall, tries native
32/64-bit system paths and caches unavailability rather than crashing/retrying
on every book.

Affected contracts: C02/C03 screen lifetime, C04 cache validity, C06 Android and
canonical module compatibility, C07 labels, C09 source provenance. C01/C05/C08/
C10/C11 remain unchanged: single updater/plugin ownership, BookOrbit-only
progress writes, fonts/icons/settings, cover-facing shelves and dock clearance,
series blocks, author matching, Japan seeding and session-stable shuffling.
Upstream's previously reviewed auto-disable behavior remains blocked by the
read-only OrbitUI guard. No new assets, dependencies or runtime module names;
the 261-path module map remains unchanged. Advance only the two upstream_commit
pins; retain the original fork provenance and stable bootstrap/API 1.

Verification: complete Lua/LuaJIT suites after the Bookshelf merge, then both
again after SimpleUI and the adaptation. The final suites contain 253 OrbitUI
cases (13 new focused merge regressions), 46 Python checks, 351 Bookshelf suites
and all 13 SimpleUI test files (four additional cache tests). The two remaining
Bookshelf skips require KOReader's native SQLite runtime; the exhaustive
geometry sweep is no longer skipped. All 41 translation catalogs pass.
Adaptation commit `59b2b920` passes clean-commit sealed packaging: 1249 runtime
files, 1296 archive entries, all 261 module paths and asset/license/recovery
checks. Read-only upstream collection reports zero missing commits for both
components at 18:09 UTC. The candidate ZIP is local only, not a replacement for
the published alpha.17 asset.

No physical-device test performed: verify Android CBZ metadata browsing,
Home/custom-screen pagination after reader return/reopen, freeze display and
unchanged book counts on the Bigme. Automated label tests use widget stubs;
zlib tests simulate missing FFI symbols, not the device's binary libraries.
VERSION remains alpha.17 and published release bytes are untouched. This is
a reviewed merge, **not published to OTA**; publication needs a separate request.

## 2026-10-04: One ordinary ornament per row, with an author-bust exception

The user requested at most one ornament per physical shelf row, then explicitly
exempted author busts while the change was in progress. Final policy: at most
one ordinary decoration, or several correctly matched author busts without an
additional ordinary decoration on that row. This intentionally updates C11;
None, disabled pieces/packs, author aliases, session shuffle, asset seeding and
saved settings remain unchanged. This is not an upstream import or release.

Reserve busts before ordinary row-end dealing, so they have priority without
leaving a hidden row-end width reservation. Several author runs can share a
row. Keep each bust/book pair together if it needs the next row. Use two small,
opt-in Bookshelf seams: the deck's max_per_row/row_count reservation and a fifth
final() result forwarded to balanceRows as row_accept. The predicate uses
prefix counts, allows several busts and rejects extra/mixed ordinary pieces.
Standalone default density and balancing remain unchanged without these hooks.

The regression matrix also exposed a squeeze edge case: releasing a removed
row-end slot after lead measurement allowed an unbudgeted lead decoration when
the book was placed. Keep that slot spent for this row. Update the native
wiring assertion to cover the optional fifth result rather than weakening it.

Ten added OrbitUI cases cover two/three author busts, ordinary gap/end competition,
bare/oversized rows, squeeze safety, optional native defaults, balancing,
book/bust carry-over and real planner wiring. The existing 27 pagination
configurations now compare page-start deck states, row ornaments and balanced
output as well as page boundaries and author adjacency. Both Lua and LuaJIT pass:
263 OrbitUI cases, 46 Python checks, 351 Bookshelf suites (zero failures, the
same two native-SQLite skips), all 13 SimpleUI test files. All 41 translation
catalogs pass. Clean-commit package validation is the final installation gate.

Physical Bigme rendering/touch is not tested. Device checks are recorded in
ORNAMENTS.md; especially inspect rows with several authors and the partly empty
last page, in both orientations. No VERSION, source pin, bootstrap, artwork,
settings schema or public OTA changes. Publication requires a separate request.

## 2026-10-04: Prepare alpha.18 for explicit publication

The user requested publication after the Bento margin correction (`501f57a9`).
Bundle that correction with `447ee60b`'s ordinary-ornament row cap and the
previously reviewed post-alpha.17 upstream merge. No additional fetch-and-merge,
source-pin advancement, stable-bootstrap/API change or settings migration.

Bento Top Margin now sits above each module's complete cell, including the
first module in every column. Top-align columns instead of sharing the first
column's margin and vertically centring their different heights. Gaps join the
cached layout fingerprint so warm pages respect updated values. Full-width
spacing, topbar-off padding, horizontal width allocation and live clock/book
slot ownership remain unchanged. Contract C07 and the device checklist document
the deliberate alignment change; twelve geometry regressions cover it.

Release as 0.1.0-alpha.18, not replacement bytes for alpha.17. Required gates:
both full runtimes, translations, clean-commit sealed package, native OTA using
the published alpha.17 installer, downloaded draft-asset verification, both CI
jobs and anonymous public OTA. Physical Bigme layout/touch testing remains open.
See `docs/releases/0.1.0-alpha.18.md` for scope and recovery.

## 2026-10-05: Gallery wall placement and source-linked information (unreleased)

The user reported that the new frames stand on the plank and requested the
appearance of wall-mounted pictures, while asking for richer information and
its provenance. No upstream merge or new publication was requested.

C11's narrow metadata-upgrade exception corrects untouched alpha.19 lift/info
defaults, using a frozen snapshot from `17b3970c`. Explicit reader positioning,
custom pack fields, deleted records/files, image bytes, themes, and other packs
remain intact. Updates are atomic per file and retry after interruption; the
new marker is separate from the original additive install marker. The stand
height determines the 12% wall gap, without resizing artwork or altering native
layout, pagination, taps or ornament frequency.

All 27 info cards now include measurements and longer Swedish AI-assisted
summaries tied to primary museum sources, labelled as OrbitUI commentary rather
than museum-authored text. Original artwork and texture bytes are unchanged.
Tests cover 10 new migration/native-geometry cases and an alpha.19 metadata/
image-baseline check. Full Lua/LuaJIT suites, original-museum pixel audits and
all 41 translation checks passed; see TESTING.md for coverage and skips.
Physical Bigme wall spacing and scroll/zoom still need
testing. Keep the current published alpha.19 assets intact; publish corrections
only as a new release on a separate explicit request.

## 2026-10-06: Reviewed SimpleUI upstream merge after the gallery correction

The user requested an upstream merge. Read-only collection found Bookshelf
`master` already integrated at `74b825bb20aa5560129384910ad414bd2bebad75`
(latest release 5.3.1) and five missing SimpleUI `main` commits. Start from
`acff89ac` on `maintenance/upstream-2026-10-06`, retaining the unpublished
gallery wall/info correction. No Bookshelf subtree or original-fork changes.

SimpleUI advances from `19874b3b8f02af34d849caee2ee13e7f6b8ecd94` to
`b58dfefb26012e44b5b9c96d61d646466ca53b46`, imported unsquashed in
`42a1c351`. Reviewed the complete five-commit list and net 12-file diff:
`a26d8066` preserves clock visibility on layout saves; `3282e42f` adds a Unicode
lowercase fallback; `6817c91a` unifies start-view access; `b30e9190` reorganizes
the bundled quote catalogue and revises attributions; `b58dfefb` removes duplicate
horizontal module padding and improves quote line breaks. The latest tagged
SimpleUI release remains 2.7.5; no module paths, dependencies or assets are added.

The sole textual conflict is the menu reset's start-view write: use upstream's
`Config.setStartWithHomescreen(false)`, which preserves a different active native
choice. The actual setting key/value and first-run behavior are unchanged.
Accept the live accessor instead of stale cached startup state. Preserve the
OrbitUI guard, which still prevents upstream's previously reviewed automatic
plugin/patch disabling from changing the user's integrations.

Semantic adaptation: a failing regression demonstrated that native layout
load/save shares tables with LuaSettings. Upstream's membership comparison then
sees the already-edited table and misses removals/additions, including after a
first successful save. Copy serializable layout data at both boundaries instead
of restoring unconditional enablement, so hidden clock elements survive reorder
and unrelated saves while actual membership changes still apply. This is a
small component adaptation in a separate commit, not a settings migration.

Affected contracts: C02 live startup choice, C06 older-reader Unicode helpers,
C07 module margins/visibility and quote wrapping, C08 layout snapshot isolation,
C09 tracked history. C01/C03/C04/C05/C10/C11 and their adapters remain intact:
one plugin/updater, normal reader routes, BookOrbit progress ownership, Bento top
margins, shared panels/Home shelves, all-cover bookcases, series ordering,
author-bound busts, ordinary ornament limits/shuffling and gallery v2 migration.
Advance only SimpleUI's upstream_commit; preserve import provenance, all 261
module paths, stable bootstrap/API 1, VERSION and published release bytes.

Both full Lua and LuaJIT runs pass: 307 OrbitUI cases (13 new), 57 Python checks
including museum-source pixel audits, 351 Bookshelf suites (zero failures, the
same two native SQLite skips), and all 13 SimpleUI test files. All 41 translation
catalogs pass. Read-only collection at 04:05 UTC reports zero missing commits
for both components. Adaptation commit `710a38db` passes clean-commit sealed
packaging: 1290 runtime files, 1340 archive entries, all 261 module paths and
asset/license/recovery checks. The candidate is an unpublished development ZIP
with VERSION still alpha.19, not replacement bytes for the published release.
Physical Bigme checks are not performed: layout editing/clock visibility,
custom screens, native startup selection and quote/clock/action-list margins
still need the checklist in TESTING.md. This is not an OTA publication; the
merge and the gallery correction remain local pending a separate request.

## 2026-10-06: Prepare alpha.20 for explicit publication

The user explicitly requested publication after the reviewed merge. Release
`0.1.0-alpha.20` from `2ca9ac8d` plus version/release documentation, including
`acff89ac`'s gallery wall/info correction and the reviewed SimpleUI import
(`42a1c351`) with isolated layout snapshots (`710a38db`). No additional upstream
merge or pin advance. Preserve the stable bootstrap/API 1 and all published
alpha.19 bytes; the new optional gallery ZIP includes the corrected defaults.

Required gates: full Lua/LuaJIT suites and translations on the versioned tree,
clean-commit runtime inventory/checksum, native OTA from the published alpha.19
installer, both CI jobs, downloaded draft-asset verification, and anonymous
discovery/download/install/rollback after publication. Keep this a prerelease:
Bigme wall spacing, native text/layout rendering, touch and device recovery
checks remain outstanding. See `docs/releases/0.1.0-alpha.20.md` for scope and
user-preserving metadata migration/rollback notes.

## 2026-10-06: More wall clearance for gallery frames (unreleased)

The user reports that alpha.20's frames still touch the shelf and requests a
slightly higher position. Its 12% lift was measured from the book-foot line,
not the receding plank surface. Raise the pack defaults to 20%, leaving their
95% scale, image bytes, museum texts, tap-to-zoom and all other packs unchanged.
This is a C11 placement correction, not an upstream import or publication.

A separately marked v3 migration recognizes untouched alpha.20 placements
from a compact frozen baseline at `d224901d`. Preserve reader height/anchor/
size overrides (even zero), custom pack positions, edits and deletions. Direct
alpha.19 upgrades still receive the expanded information and new lift, but an
existing v2 marker prevents replaying the old update. Only an unedited README
is replaced; metadata/marker writes remain atomic and retryable. No component
source, upstream pins, bootstrap/API, VERSION or published release is changed.

The geometry regression exercises native sizing/placement/plank calculations
across 240 combinations, proves the old overlap and requires clearance above
the actual back edge without crossing the upper row. The expanded 15-case
Lua/LuaJIT suite covers fresh/v1/v2 installs and migration failure recovery.
Both full Lua and LuaJIT runs passed: 312 OrbitUI cases, 58 Python checks
(including all museum-source pixel comparisons), 351 Bookshelf suites with two
native SQLite skips, and all 13 SimpleUI test files. All 41 translation checks
pass. Clean-commit packaging remains a separate final gate, not device
acceptance. Physical Bigme confirmation is still required; not published.

## 2026-10-06: Informative author bust captions (unreleased)

The user requests author information, not just sculpture credits, for the busts.
Add Swedish, source-linked life/writing/major-works cards to all eleven bundled
Modernists/Authors busts. Label the original summaries as AI-assisted OrbitUI
text, retain old artwork credits verbatim below them, and keep the complete
cards below the native 4000-byte UTF-8 limit. The build script is offline after
capturing a frozen alpha.20 baseline; no image processing or runtime network.
Native tap-to-zoom and its scrollable info panel already support the content.

C11 gains a narrowly scoped default-caption migration before native listing.
Each pack has its own update marker, separate from initial seeding. Replace
only recognized old info and an unchanged README. Preserve empty/removed/custom
captions, reader overrides, placements, tap settings, enablement, deleted
entries/files/packs and trial packs. Never rewrite PNGs, attribution notices or
prompts. Atomic failures leave the current file intact and unmarked work can
retry without replaying the completed pack or replacing later edits.

Twelve Lua/LuaJIT regressions and three Python asset checks cover this behavior,
source coverage, reproducible text, exact credit retention and byte limits.
Both full Lua/LuaJIT suites pass: 324 OrbitUI cases, 61 Python checks including
museum-source pixel auditing, 351 Bookshelf suites (two native SQLite skips)
and all 13 SimpleUI files. All 41 translation checks pass. Clean-commit sealed
packaging remains the final local gate; it is not device acceptance.
No component source, upstream pin, VERSION, bootstrap/API or public OTA change.
Not published; native Bigme appearance and scrolling still need confirmation.

## 2026-10-06: Replace Kafka with the approved Kielce bronze (unreleased)

The user explicitly selected the Kielce bust after rejecting the commercial
product-photo candidate. Replace only `Authors/Franz Kafka.png`, retaining its
canonical author binding, biography, zoom and colour behaviour. The new bitmap
is a built-in image_gen background-extraction edit of Pawel Ciesla's 2006
CC BY-SA 4.0 photograph of Anna Wierzchowska-Grabiwoda's 2005 bronze. Preserve
the bowler hat, bronze colour and rough modelling, not the old ivory portrait.
Document the AI-assisted edit honestly: it is not a pixel-identical photograph.
Record the photographer/sculptor separately, original URL/hash, exact prompt,
output hash, change notice, ShareAlike terms and the Polish panorama rights
basis/limits. No commercial product photograph or private preview is bundled.

C11 deliberately gains a narrow reviewed image-upgrade exception. A separate
marker and frozen alpha.20/unpublished-biography baseline replace only the
known old image checksum, then recognized caption/default base-offset fields
and byte-identical shared notices. The new image checksum supports retries
after metadata/documentation failure. An additive dedicated license notice
also covers cases where shared pack notices were customized. Custom/deleted
images and records, custom captions, scale/lift/anchor, native reader overrides,
enablement and all other busts remain untouched. The generic author-info
migration skips Kafka, so it cannot give a custom image the new photo credits.
The update runs before first native listing and never hashes artwork again
after its completion marker. No component source or upstream pins changed.

Ten Lua/LuaJIT migration regressions, one additional biography integration
case and four Python asset checks cover upgrade/retry, preservation, corruption,
RGBA/provenance, bronze colour, base alignment and license/source distinctions.
Both full Lua/LuaJIT suites pass: 335 OrbitUI cases, 65 Python checks including
museum-source pixel auditing, 351 Bookshelf suites (two native SQLite skips)
and all 13 SimpleUI files. All 41 translation checks pass. Local sealed package
validation follows a clean commit; no VERSION bump, push, tag or OTA release.
Physical Bigme appearance, zoom/info and installed alpha.20 migration still
require user acceptance. Code rollback retains the copied artwork and credits.

## 2026-10-06: Prepare alpha.21 for explicit publication

The user requests publication after the approved Kafka replacement. Prepare
`0.1.0-alpha.21` from `ffaab470`, including the preceding unreleased gallery
clearance and author-biography commits. No new upstream import, pin changes,
bootstrap/API changes or reading-data migration. Keep it a prerelease until
physical-device acceptance is complete. CI now explicitly installs Pillow for
the mandatory Kafka colour/alpha checks, rather than relying on runner packages.

Publication gates rerun complete Lua/LuaJIT tests, translations and clean-commit
sealed packaging. Test discovery/install/activation/rollback using the actual
published alpha.20 installer, verify downloaded draft assets and both CI jobs,
then publish and verify anonymous API/download/preview OTA. No existing tag's
bytes are replaced. Gallery spacing and Bigme bust appearance/touch remain
device checks. See `docs/releases/0.1.0-alpha.21.md` for scope and rollback limits.

## 2026-10-06: Retire the generated Lispector portrait (unreleased)

The user explicitly requests removing the old Lispector bust while researching
real sculptures for the other authors. C11 gains a narrow deletion exception:
remove the old runtime PNG, current pack metadata/provenance and preview card,
but retain the researched biography source and frozen historical baselines.
The separate Rio preview remains outside this repository and all OTA packages.
Authors now ships eight PNGs (ten busts together with Modernists).

Before native listing, `core/orbitui_lispector_retirement.lua` removes only the
exact published SHA-256 at the canonical Authors filename. Keep custom images,
file/pack symlinks, other packs, metadata, reader settings and notices. Preserve
the author binding for future reader-supplied artwork. The biography builder
and generic migration skip the retired entry. A separate completion marker
avoids recurring hashes; hash/deletion/marker failures retry without resurrecting
the portrait or deleting intervening custom replacements. No seed-marker reset,
upstream changes, new artwork, version bump, push, tag or OTA release.

Both full Lua/LuaJIT runs passed: 346 OrbitUI cases, 351 Bookshelf suites
(two native SQLite skips) and all 13 SimpleUI files. Python checks total 66;
the additional retirement asset check was also rerun separately after the Lua
run. All 41 translation checks pass. Ten retirement regressions cover exact
deletion, preservation, non-regular files, failures/retries and one-time cost;
biography integration covers the missing runtime entry and startup ordering.
The old hash was verified against the published source, and building author
cards does not restore the retired entry. Package validation explicitly rejects
any bundled `Authors/Clarice Lispector.png`. Clean-commit packaging is the final
local check. The physical-device removal and appearance of remaining ornaments
are still user tests. Code rollback does not restore the removed default.

## 2026-10-06: Replace Mann locally and research real sculpture alternatives

The user requests replacing Mann and looking up real busts/statues for the
remaining interpreted authors, explicitly excluding Joyce and Woolf. Integrate
the previously prepared AI-assisted cutout of Gustav Seitz's bronze portrait,
photographed by Pauline Ahrens. Preserve the photograph-derived PNG, canonical
filename, matching and biography; adjust the default base offset for its alpha
margin. The image is not presented as a pixel-identical extraction.

C11 now includes an independent Mann migration, before generic biography
updates. Replace only the old default checksum and recognized captions/default
placement; keep custom/deleted art, records, captions, overrides and linked paths.
Copy the dedicated notice and replace shared notices only on known checksums.
Old/current hashes support interrupted writes/retries; a completed marker avoids
future hashing. The generic updater skips Mann, as it already does Kafka.

The photograph is CC BY 4.0, but the sculpture/adaptation rights review remains
unresolved. AGENTS and the bundled Seitz notice explicitly prohibit public
push/OTA publication until resolved. This is a local integration, not a rights
clearance or public release. No permission requests were sent. No upstream
code/pins, version, settings or other author images changed. Source findings for
Strindberg, Hamsun, Dostoevsky, Dylan Thomas, Lem and Musil are recorded in
`docs/AUTHOR_SCULPTURE_RESEARCH.md`; no additional replacements are made.

Full Lua and LuaJIT suites pass: 359 OrbitUI cases, 351 Bookshelf suites
(two native SQLite skips) and all 13 SimpleUI files. Thirteen new migration
cases and five Python asset checks cover preservation, retry, symlinks, source
hashes, alpha/colour, base alignment, caption provenance and the release hold.
The Python suite has 71 checks; its museum-source pixel audit is rerun separately
with the local source cache. All 41 translation checks pass. Final packaging
uses a clean local commit, with no tag/push/OTA. Physical-device appearance,
zoom/info and migration from an installed old default remain user checks.

## 2026-10-06: Six original-photo sculpture replacements (unreleased)

The user approves the six remaining replacements and specifically selects
Bavaud's Geneva Musil photo instead of the private-use Belvedere candidate.
Integrate hand-masked original photographs of Eldh's Strindberg, Frolich's
Hamsun, Laveretsky's Dostoevsky, de Wet's Dylan Thomas, Kurkowski's Lem and
Bavaud's Musil. Preserve real surfaces, material colours and anatomy; no imagegen
redrawing, colourization or invented plinths. Hamsun remains monochrome.

C11 adds a checksum-guarded batch migration before generic author biographies,
with exact old/current hashes, independent marker, dedicated hash-scoped credits,
recognized caption/placement changes and resumable partial writes. Preserve
custom art, captions, reader overrides, links and deletions. The generic updater
skips all six to avoid assigning photo credits to user replacements. Existing
author matching, shelf placement policy and tap-to-zoom are unchanged.

Record source/mask/output hashes and separate photograph/sculpture terms.
Dostoevsky uses a new BY-SA photograph, not a relicensing of the old NC-derived
PNG. Original source photos stay outside repo/runtime; masks and reproducible
build scripts are checked in. Joyce, Woolf, Kafka and Mann PNG bytes are
unchanged. Mann's existing public-release hold remains; no version bump,
upstream merge/pin change, push, tag or OTA publication.

Full Lua/LuaJIT runs pass 366 OrbitUI cases, 75 Python checks (museum and sculpture
source-pixel audits included), 351 Bookshelf suites (two SQLite suite skips),
all 13 SimpleUI files and 41 translation checks. The six light/dark cutouts were
visually reviewed. Local clean-commit packaging validates the ZIP and manifest;
actual device migration, colour rendering and zoom/info remain user checks.

## 2026-10-06: Add photographic Svevo and Hemingway; research Dazai (unreleased)

The user approves adding Mayer's Svevo and Boada's Hemingway, and suggests
Nakamura's Dazai statue in Ashino Park. Add the first two as `Authors II` using
the existing seed/planner/zoom paths, with their own install marker and exact
full-name aliases. Do not rewrite older packs, reset markers/settings or alter
frozen replacement baselines. C11 records the additive behavior.

Svevo uses Amrei-Marie's CC BY-SA 4.0 photo from Trieste. Hemingway uses Carol M.
Highsmith's Library of Congress 06293 photograph of Cojimar, selected after the
previously suggested 06294 view proved too distant. A documented source crop
retains detail before deterministic masking. Preserve material colour, anatomy
and source pixels; no generative redraw or invented base. Provenance includes
source/mask/output hashes, photo licenses and separate sculpture-rights notes.
Offline Swedish biographies use institutional sources and native tap-to-zoom.

The Ashino Park statue is confirmed as Shinya Nakamura's, unveiled 19 June 2009.
No suitable photo with verified redistribution terms was found. Record the
city/foundry evidence and defer Dazai rather than bundling a stock photo or
inventing a substitute. No image purchase or rights request was sent.

Full Lua/LuaJIT suites pass: 370 OrbitUI cases, 80 Python checks including source
pixel audits, 351 Bookshelf suites (two native SQLite suite skips), all 13
SimpleUI files and 41 translation checks. The new masks were visually reviewed.
New tests cover alias/placement integration, old-pack preservation, partial
installation retry, provenance, native info limits and reproducible builds.
Existing Modernists/Authors image bytes and migrations are unchanged. Package
validation follows from a clean local commit. Device appearance and touch
behavior remain unverified. No upstream change, version bump, push, tag or OTA;
Mann's release hold and the new per-artwork redistribution review notes remain.

## 2026-10-06: Replace Mann with Molgreen's original photograph (unreleased)

The user approves the Wikimedia photograph of Gustav Seitz's Mann bust by
Molgreen (11 April 2024). Replace the local AI-assisted portrait with a reviewed
deterministic alpha cutout of that photograph. Retain the bronze surface, head,
neck, mounting block and thin bronze plinth; mask the background and separate
granite column. No generative reconstruction, retouching or invented anatomy.
Keep the Swedish biography, author binding, canonical filename and native zoom.

C11 advances Mann to an independent v2 marker/baseline, recognizing both previous
stock image hashes and default placements. A completed v1 marker cannot prevent
this upgrade. Preserve custom/deleted/linked artwork, captions, placements and
notices; retry partial writes safely. The frozen v1 baseline stays unchanged.
The new photograph and cutout use CC BY-SA 4.0 with Molgreen/Seitz attribution;
the separate sculpture review basis is documented in the dedicated notice.
This is not blanket rights-holder permission. The old AI-assisted bitmap remains
under its existing release hold, including unpublished Git ancestors. Do not
push those ancestors; preserve local history and prepare a public history without
that bitmap before any later release. No history rewrite is performed here.

Full Lua/LuaJIT runs pass 372 OrbitUI cases, 82 Python checks (including exact
source-photo/mask reproduction), 351 Bookshelf suites (two native SQLite suite
skips), all 13 SimpleUI files and 41 translation checks. Existing font-dependent
cases remain skipped. Fifteen targeted migration cases cover both old images,
the v1 marker, preservation and retries; seven asset checks cover provenance,
pixel identity, credits, placement and unchanged Joyce/Woolf/Kafka. Light/dark
previews were visually reviewed. Clean-commit ZIP/manifest validation is the
final local gate; actual reader appearance, zoom and migration remain untested.
No upstream code/pin changes, version bump, push, tag or OTA publication.

## 2026-10-06: Publish alpha.22 photographic author ornaments

The user explicitly requests publication after approving the Molgreen Mann
replacement. Prepare alpha.22 as a prerelease, not a device-accepted beta.
It includes the seven photographic replacements, additive Svevo/Hemingway pack
and checksum-only retirement of the generated Lispector image described above.
Joyce/Woolf/Kafka, upstream pins and stable bootstrap files remain unchanged.

Preserve all five unpublished commits at local branch
`local/author-artwork-pre-alpha22` (tip `6f0889ec`). The public change is a squash
of their final tree on alpha.21, not a merge of their ancestry. This keeps the
uncleared intermediate Mann bitmap out of GitHub without deleting local work,
rewriting published history or force-pushing. Never publish the archive branch.
The sculpture-image test now compares unchanged old defaults against the public
alpha.21 tag rather than a local-only commit. Frozen migration baselines remain
unchanged and retain their historical provenance records.

Publication gates: complete Lua/LuaJIT suites with external original-photo
audits, translations, clean-commit sealed package, forbidden-blob ancestry check,
actual alpha.21 installer smoke test, downloaded draft checksums, both CI jobs
and anonymous live OTA. Physical Bigme appearance, native touch/zoom and device
migration remain unverified. See the release notes for update/rollback behavior.

## 2026-10-06: Refine Hemingway and Mann bases (local, unpublished)

The user's device photos show Hemingway too small/low and Mann's wide mounting
plate protruding sideways. Retain the existing original photographs and their
rights notices; do not generate anatomy, retouch colours or narrow shoulders.
Mask Mann's wide plate, keep the compact mounting block, use scale 0.85. Crop
Hemingway's real stone support to a level lower edge and use a shorter 1024 x 896
canvas at scale 1.0. Removing transparent headroom increases visible height by
about 67% without creating a taller-than-row transparent widget. Other images,
author matching, biographies and upstream sources/pins remain unchanged.

Extract the existing Mann updater to a shared single-artwork implementation.
Mann v3 and Hemingway v1 have independent markers, frozen exact old/new hashes,
known metadata/default-placement values and checksum-scoped notices. Completed
alpha.22 markers do not block these refinements. Keep custom/deleted/linked
artwork, captions, placement overrides and pack settings. Interrupted updates
retry safely; completed starts do not rehash images. Older published migration
baselines are byte-for-byte unchanged. No version bump, push, tag or OTA release.

Validation: 87 Python checks with external original-photo/museum audits, 389
OrbitUI integration cases on both Lua and LuaJIT, Bookshelf's 351 passing suites
(2 SQLite suites skipped; native-font cases also skipped), all 13 SimpleUI test
files, and 41 translation checks. Light/dark before/after previews reviewed.
Clean-commit runtime ZIP validation is the final local gate. Physical device
appearance and migration still need testing.

## 2026-10-06: Publish alpha.23 bust refinements

The user explicitly requests publication of the reviewed Hemingway/Mann
refinements at `4431a382`. Prepare alpha.23 as a prerelease, not a device-accepted
beta. Bump VERSION and release documentation only; retain upstream pins, stable
bootstrap/API 1, all other artwork, biographies and settings behavior.

Publication gates: both complete Lua/LuaJIT test runs with source-pixel audits,
translations, clean-commit runtime package, held-blob ancestry exclusion, native
OTA from the real alpha.22 installer, draft-asset byte verification, both CI jobs
and anonymous live OTA. Device appearance and migration still need user testing.
Do not publish the local archive branch containing the held earlier Mann bitmap.

## 2026-10-06: Frontal Mann photograph (local, unpublished)

The user prefers the composition of the previous Ahrens/image_gen preview and
approves a fresh mask of its original photograph without generative redrawing.
Use Pauline Ahrens's 2022 frontal photograph, CC BY 4.0, verified against the
Bildhauerei in Berlin source. Retain its head, neck, bronze mounting block and
thin plinth; exclude only the surroundings and granite column. Preserve colour,
camera angle, facial detail and proportions. The new PNG is independently
reproducible from the original photograph and checked-in mask. The held
image_gen bitmap remains excluded from distribution, including Git history.

Contract C11: use a separate Mann v4 marker and frozen alpha.23 baseline.
Recognize all earlier standard images and default metadata, even after v3;
preserve customized/deleted/linked files, native placements and edited captions.
Retain the Swedish author biography, matching and zoom. Only Mann's PNG changes;
all other ornaments and previously published migration baselines remain exact.
Update hash-scoped attribution, source records and the light/dark preview.
No component code, upstream pin, bootstrap, version, push, tag or OTA changes.

Validation is recorded in TESTING.md. The physical reader's colour display,
tap/zoom and real installed-default migration still require device acceptance.

## 2026-10-06: Publish alpha.24 frontal Mann photograph

The user explicitly requests publication after reviewing the non-generative
Ahrens replacement. Prepare alpha.24 as a prerelease, not a device-accepted beta.
Keep upstream pins, the stable bootstrap/API 1, all other artwork and reading
data unchanged. Retain the old AI-assisted bitmap's release hold and keep its
local archive branch unpublished.

Publication gates: full Lua/LuaJIT suites with external source-pixel audits,
translations, a clean-commit sealed runtime package, forbidden-blob ancestry
check, native OTA from the real alpha.23 installer, draft download verification,
CI and anonymous live OTA. Physical reader appearance and migration remain
device checks, separate from the automated release tests.

## 2026-10-06: Publish alpha.25 cover sizing and bottom-bar margins

The user explicitly requests publication of the cover-size setting and the
preceding bottom-bar margin fix. Prepare alpha.25 as a prerelease, not a
device-accepted beta. No upstream merge: retain Bookshelf `74b825bb`, SimpleUI
`b58dfefb`, sources.json, the stable bootstrap/API 1 and all artwork.

Contracts C02/C07: reflow Home after navigation chrome changes, rebuild a shown
Bookshelf dock and defer hidden/warm shelves until return. Ordinary icon/status
refreshes must not trigger a full shelf rebuild. Add a per-chip 50-150% cover-size
control in the physical bookcase style, shared by render and pagination. Preserve
aspect ratio, 100% legacy geometry, ornaments and dock/footer reserves; clear
old back-page boundaries on resizing without moving the current book.

Publication gates: complete Lua/LuaJIT suites, translations, clean-commit runtime
ZIP, held-bitmap ancestry exclusion, native OTA from the actual alpha.24
installer, downloaded draft-asset hashes, CI and anonymous live OTA. Physical
reader appearance, live margin changes and device OTA remain manual checks.
Keep the old Mann bitmap's local archive branch unpublished.

## 2026-10-09: Reviewed SimpleUI upstream merge after alpha.30

The user deferred modularization and requested an upstream merge only. Start
from clean main `93cd76c9ca893ff36aed9ac19920357ef33566f9` on
`maintenance/upstream-2026-10-09`. Bookshelf master remains fully integrated at
`74b825bb20aa5560129384910ad414bd2bebad75`; its subtree is unchanged.

SimpleUI main advances from `b58dfefb26012e44b5b9c96d61d646466ca53b46` to
the reviewed, fixed target `6f34fb76a137c86e30f4eaf7caa290e927803982`.
Import commit `ea116e65` retains the complete unsquashed ancestry. The latest
tagged upstream release remains 2.7.5. The 16 reviewed commits are:

- `b115c645`: wallpaper darken and live lighten control.
- `53e294fa`, `f822ca1a`: independent book-close target and native startup menu.
- `778070a6`, `dfbf718a`, `39d0f2fc`: paginated backdrop and night-mode tint fixes.
- `e36ee29d`: digital clock glyph alignment.
- `c0f16812`: translation catalog refresh.
- `b51d902b`, `e4ed85e1`: independent progress badge sizes and scale accessors.
- `3956c079`: shared section-label/page state.
- `01f50fc1`, `434318f6`: optional titlebar tabs, ordering and search.
- `661b85c8`: unified book-stack naming.
- `9f3ed4fc`: install shared menu hooks only once.
- `6f34fb76`: faster reader return, prefetch, statistics and metadata/cover caches.

Resolve 17 textual conflicts semantically, preserving OrbitUI's startup guard,
Android sync workaround, BookOrbit refresh, fresh section labels, local label
scales, Bento padding and independent layout snapshots. Keep local Swedish
translations while incorporating new strings; fix the imported Chinese plural
entries to match their existing nplurals=1. Rebuild the module map for three new
runtime modules: `sui_section_label`, `sui_tab_strip` and `sui_bim_stamp` (264
canonical modules). Advance only the SimpleUI upstream pin, not fork provenance.

Some conflict resolutions necessarily adapt code in the import commit; the
following compatibility/test/documentation commit isolates the remaining work.
Do not automatically switch existing users to tabs or overwrite native library
layout defaults on first run. Keep classic/custom icons, button-only backdrops,
legacy wallpaper/grid scale accessors, collection stack settings and hidden
statusbar geometry. Preserve top-aligned Bento cells with per-module margins.
New PageState mirrors and initializes from legacy pagination fields. Retain
fresh labels rather than cached widgets that could be freed or retain callbacks.

Regression tests caught the removed `Bottombar.SIDE_M` API used by Bookshelf;
restore it via the new shared geometry, together with the topbar height used by
live dock reflow. Preserve copied layout drafts and initialize membership before
a save without a prior load. Transient SQL/cover-decode failures must retry rather
than populate permanent empty-result caches. Confirmed missing covers still use
the new directory/DB/WAL invalidation. Free injected tab strips on teardown.

Affected contracts: C01 shared hook lifetime, C02 close targets/dock reflow,
C04 bounded caches and transient failure handling, C06 legacy APIs, C07 layout,
icons and margins, C08 nondestructive settings, C09 reviewed history. C03 normal
reader opening, C05 BookOrbit sync ownership, C10 shared panels and C11 ornaments
remain unchanged. VERSION, root bootstrap, artwork and public release bytes are
unchanged. The held Mann bitmap remains excluded; no archive branch is pushed.

Adaptation commit `bf5ea7b2` passes full Lua/LuaJIT, translations and clean-commit
sealed ZIP validation (1661 runtime files, 1714 archive entries, 264 modules).
Detailed counts and unchanged skip reasons are recorded in TESTING.md. Read-only
collection at 05:11 UTC confirms zero missing commits for both upstreams.
The local candidate retains VERSION alpha.30 and never replaces the published
release archive. Device checks remain outstanding:
reader return to each destination, repeated native menu opens, Bento/custom
screens, live dock margin changes, optional tabs/icons and paginated wallpaper
backdrops in day/night mode. Retain the existing rollback installation and
settings; no new destructive migration or modularization is part of this merge.
No push, version bump, tag, release or OTA publication is authorized/performed.

## 2026-10-09: Prepare alpha.31 for explicit publication

The user explicitly requests publication of the reviewed upstream merge at
`451f29d3`. Prepare alpha.31 as a prerelease, not a device-accepted beta. Include
the unsquashed import `ea116e65` and compatibility adaptations `bf5ea7b2` without
following newer upstream revisions. Preserve bootstrap/API 1, all artwork,
existing reading/sync data and the held-bitmap exclusion. Never push the local
artwork archive branch or replace already published release assets.

Publication gates: full Lua/LuaJIT suites, translations, clean-commit sealed
runtime package, outgoing-history/runtime held-bitmap audit, native OTA from
the actual published alpha.30 installer, downloaded draft-asset verification,
both CI jobs and anonymous live OTA. Physical reader checks remain outstanding
as listed in TESTING.md and the release notes. No modularization is included.

## 2026-10-09: Second reviewed SimpleUI upstream merge after alpha.31

Scope: "Merga upstream igen", not publication. Start from clean main
`8af873836a2a12f79bd3015494b735b626dbe943` on
`maintenance/upstream-2026-10-09-2`. Read-only collection at 12:37 UTC reports
Bookshelf master unchanged at `74b825bb20aa5560129384910ad414bd2bebad75`.
SimpleUI main advances from `6f34fb76a137c86e30f4eaf7caa290e927803982` to fixed
review target `f14507afdc2cabd36a2ec20a6c3c5dfe0c98a211` (latest stable 2.7.5).
Unsquashed subtree import: `5e9ec1af52160fab6ee1dd96d70fd279cbef7c06`.
The nine new commits, including two merge commits, are:

- `efdf7998`, `314fd1ec`, `feffaf82`: French translation updates.
- `b29e64b9`: cover-strip/bar backdrop controls and softer cover shadows.
- `5cb66db9`, `6a9627a3`: upstream branch/PR merges.
- `901e948d`: shared generated cover placeholders, cropped Cover Deck sides.
- `2c673888`: default/classic folder and collection book-stack styles.
- `f14507af`: shared radio/alignment menus, lazy submenu construction.

Resolve seven conflicted files: wallpaper keeps both the local button-only
backdrop and the new cover-strip API; Cover Deck uses the shared radio helper
while retaining BookOrbit Want to Read and unsaved native collections; wallpaper
menus retain button opacity alongside the new shared bar controls. Merge PO/POT
catalogs by message identity rather than stale line references: preserve local
Swedish/custom strings and corrected single-plural Chinese entries while adding
upstream messages. Translation validation has no exception or new failure.

Advance only the SimpleUI upstream pin. Regenerate the module map for
`engines/sui_cover_placeholder.lua` (265 canonical paths). Keep the remaining
compatibility adaptations separate from the import. C01/C06: placeholder
teardown restores only the owned upvalue in the captured native function, so
later third-party patches survive. C04: cap shadow masks at 64 size tuples,
free buffers when clearing and avoid arithmetic cache-key collisions.
C07/C08: preserve transparent titlebar/pagination/cover-strip defaults, opt-in
4px shadows, detailed Currently Reading stats and left description alignment.
Explicit user settings still win. Include the new strip-opacity key in native
library backups and appearance presets; no settings migration is required.

The new stack styles and opacity/alignment choices remain available. Native
test doubles gain the new placeholder module's UI dependencies; no assertions
or suites are removed. C02/C03 navigation and reader flow, C05 BookOrbit sync
ownership, C10 shared panels and C11 ornaments are unchanged. Bookshelf code,
artwork, VERSION alpha.31, bootstrap/API 1 and published archives are untouched.
The held Mann bitmap remains excluded and its local archive branch is not pushed.

Full Lua and LuaJIT verification passes 475 OrbitUI cases across 40 files, 351 Bookshelf suites
(two existing SQLite suite skips) and all 13 SimpleUI files. Python runs 91
tests with four existing source-cache audit skips. All 42 catalogs pass. The
clean-commit package check is recorded below before local integration.
Physical-device checks remain outstanding:
placeholder sizing/cropping, default/classic folder stacks, day/night shadows
and opacity, repeated native menu opens and external placeholder patches.
Keep the previous installation for rollback; no OTA or release is published.

Validation: adaptation commit `67f00890` passes clean-commit sealed runtime
packaging: 1663 manifest files, 1716 archive entries and all module, asset,
license and recovery checks. The reviewed SimpleUI target is fully in ancestry;
Bookshelf and all artwork/bootstrap/version files are byte-identical to alpha.31.
The local package still identifies as alpha.31 for development only and must
never replace that published release's assets. No push, tag or version change.

## 2026-10-09: Prepare alpha.32 for explicit publication

The user explicitly requests publication after the reviewed merge at `0c04c08c`.
Prepare alpha.32 as a prerelease, not a device-accepted beta. Include the
unsquashed import `5e9ec1af` and compatibility adaptations `67f00890`, keeping
the exact reviewed upstream pins. Preserve bootstrap/API 1, all artwork,
reading/sync data and the held-bitmap exclusion. Do not push the local artwork
archive branch or replace any previously published release assets.

Publication gates: full Lua/LuaJIT suites, translations, a clean-commit sealed
runtime ZIP, outgoing-history/runtime held-bitmap audit, native OTA from the
published alpha.31 installer, downloaded draft-asset checksums, both CI jobs
and anonymous live OTA. Device-only visual checks remain listed in TESTING.md
and the release notes; there is no modularization or new upstream merge here.

## 2026-10-10: Reviewed Bookshelf 5.4 upstream merge after alpha.32

Scope: "Merga upstream igen" and explain relevant changes, not publication.
Start from clean main `fd61b010c02c7ef7e9226c76f50cd76e3262d38f` on
`maintenance/upstream-2026-10-10`. Read-only collection fixes the review target
to Bookshelf master `a0bc7e37ae8ca444026d980c1820e0cf0f052131`, version 5.4.0:
166 commits / 148 changed files since `74b825bb20aa5560129384910ad414bd2bebad75`.
SimpleUI main remains `f14507afdc2cabd36a2ec20a6c3c5dfe0c98a211`; no import there.
Unsquashed subtree merge: `c9f1bcc5`. Original fork provenance is unchanged.

The full commit range, net diff, changed migrations/dependencies and new native
source API were reviewed. Main additions: layered/editable per-shelf themes and
four-card Theme library; shelf-of-shelves sources; independent group/custom
cover labels; an opening pose for face-out books; native progress-bar styles;
wallpaper blur/cover panels; per-shelf ornament decks/placement; fallback-cover,
font, series-recent-read sorting, search and OPDS fixes. The 3D opening painter
does not replace OrbitUI's custom slipcase painter. The new source API is an
extension point, not a newly implemented BookOrbit integration.

Resolve 13 conflicts individually in README, repository, chip editor, image
source, full-screen modules, ornament deck, settings, shelf row, spine shelf,
widget, POT, grid-label tests and stack-display tests. Retain scoped candidate
caches/Next shelves, hidden metadata alias paths, series boxes/completion,
cover size, dock reserves, incremental Hardcover linking and transparent label/
footer controls. Adopt the native live-apply ordinary-chip editor, including
pending-tab cleanup and flush-on-close/suspend; the old Save/Cancel semantics
are deliberately replaced as part of the requested upstream feature update.
Preserve native one-pixel bare-panel gaps, not the old opaque-footer hairline.

Post-import compatibility adaptations (separate commit):

- C04/C06: scope cover-wrapper memo locals to fit LuaJIT's 200-local limit;
  retain patch detection, one-time probes and invalidation. The custom Next
  shelf resolves the library through the new native HomeDir helper.
- C02/C07/C08: profile themes use `orbitui:<profile>:<chip>` and existing
  `profile_shelf_*` records. Theme menu lookup/activation hooks enumerate fixed
  profiles without creating tabs, preserve visual overrides, and honor deferred
  saves. Same-chip cross-profile activation still rebuilds. Native tabs and
  nested-shelf inheritance remain available; profile roots stay fixed.
- C07/C11: synchronize/shuffle each shelf's deck before its first page signature,
  once per process; prune against native plus profile IDs. Manual changes stay
  stable on revisits and restarts randomize again. All author reservations and
  the one-ordinary-ornament rule remain. Block ornament gestures above the dock
  at the actual pagination boundary. No artwork/asset changes.
- C07: clip new 3D pose columns before raw framebuffer writes, including a
  lifted cover extending above the screen; free its temporary buffer on errors.
- Update source-pattern/test doubles for changed native APIs and menu rows,
  retaining behavioral coverage. Add theme/deck isolation, migration, deferred
  persistence, same-chip navigation, dock hit-boundary and pose-boundary cases.

Advance only the Bookshelf upstream pin; regenerate 277 module-map entries.
C01/C03 normal host/reader ownership, C05 external BookOrbit sync ownership,
C06 read-only compatibility guard, C10 shared services and C11 artwork/license
holds remain. VERSION alpha.32, bootstrap/API 1, SimpleUI and all artwork are
unchanged. No credentials, reading data, external plugins or device files were
touched. Upstream's versioned theme migration is retained and tested natively;
it translates applied-theme/piece choices, not a reset of all preferences.

Validation: adaptation commit `77a347c1` passes both complete Lua and LuaJIT
runs: 485 OrbitUI cases in 41 files, 379 Bookshelf suites (zero failures, two
existing native SQLite suite skips), all 13 SimpleUI files and 91 Python tests
(four existing external source-cache audit skips). Native-font skips remain;
Bookends parity helpers have no adjacent checkout and check no files/regions.
All 42 translation catalogs, 277 module-map paths and 781 Lua syntax checks
pass. No skip or known-failure gate was added by the adaptations. Clean-commit
sealed packaging verifies 1678 manifest files and 1731 archive entries,
including modules/assets/licenses/recovery files. Local development ZIP SHA-256:
`4b132c174575a0be0567f67e602eff7cecf8b71673c68f521edbad0f4c33f57b`.
Never replace published alpha.32 bytes with this unpublished development ZIP.
Both frozen upstream targets are ancestors, with zero missing commits to those
targets; SimpleUI, artwork, VERSION and bootstrap files match the starting tip.

Device checks still required: first launch with the existing
custom look, separate Library/Manga themes and return navigation, ornament
placement/revisits/shuffle, completed boxes, live shelf editor, blur in colour/
night mode and opening poses at screen edges. No measured speedup or physical
Bigme test is claimed. Retain the previous install and a settings backup before
device acceptance; theme storage changes mean a code-only rollback is not an
inverse migration. No push, version bump, tag, release or OTA publication.

## 2026-10-10: Prepare alpha.33 for explicit publication

The user explicitly requests publication after the reviewed merge at `86cc1ee0`.
Prepare alpha.33 as a prerelease, not a device-accepted beta. Include the
unsquashed Bookshelf import `c9f1bcc5` and adaptations `77a347c1`, keeping the
reviewed Bookshelf/SimpleUI pins. Preserve bootstrap/API 1, all artwork and
external BookOrbit sync ownership. Do not push the local artwork archive branch
or replace any previously published release assets.

Publication gates: both full Lua/LuaJIT suites, translations, clean-commit
sealed packaging, outgoing-history/runtime held-bitmap audit, native OTA from
the published alpha.32 installer, downloaded draft checksums, both CI jobs and
anonymous live OTA. Device checks remain outstanding in TESTING.md and release
notes. Native theme migration requires a settings backup for full rollback;
the isolated OTA smoke test validates code rollback, not UI/theme acceptance.

## 2026-10-11: Reviewed Bookshelf 5.4.1 upstream merge after alpha.35

Scope: "Merga upstream igen", not publication. Start from clean main
`f3f48f1ae54cbc6ff36db72ce7b124b4f002ec48` on
`maintenance/upstream-2026-10-11`. Read-only collection at October 10 22:56 UTC
(October 11 locally) fixes Bookshelf master to
`7c4c5da6f0668c8f73ee7a791b0c25f149f72a1d`, release 5.4.1: ten commits and
42 changed files since `a0bc7e37ae8ca444026d980c1820e0cf0f052131`.
SimpleUI main remains `f14507afdc2cabd36a2ec20a6c3c5dfe0c98a211`; no import there.
Unsquashed subtree import: `f7f567e4`. The reviewed commits are:

- `09f418b7`: allow a nested shelf to choose its own theme.
- `54066344`, `d5eafa8e`, `514a123e`, `b1d40006`: per-shelf cover captions,
  compact picker layout, meaningful group-author controls and library-wide groups.
- `fa5b963c`: simplify group captions to Show author below series.
- `eadf7027`, `1319eaa6`, `27c184e8`, `7c4c5da6`: caption terminology,
  font-size dialog naming, translations and release metadata.

Review the full commit list, net code/test/catalog diff and removed group APIs.
There are no new runtime modules, dependencies, artwork or settings migrations.
Resolve three conflicts in the custom-caption editor, shelf widget and POT.
Keep OrbitUI's scoped target/function preview through the editor's new `_open`;
retain `_bookLabelMode` and route `_booksLabelNone` through it. Preserve the
Manga folder-strip policy, above-cover position, card geometry and local
transparent-label strings. Regenerated upstream catalogs retain local additions.

Separate compatibility work suppresses the new native grid-only caption picker
through `Editor.cover_text_external` while embedded. OrbitUI already has one
chip-level menu for grids, physical books and placement; using both would split
preferences between `cover_text*` and `cover_label_*`. Keep the existing local
storage, independent child-chip defaults and profile-qualified IDs; do not
migrate preferences or opt chips into native parent-caption inheritance.
Standalone Bookshelf retains its new picker and inheritance. Tests cover both.
Advance only the Bookshelf upstream pin; keep original fork provenance.

C07 intentionally adopts upstream's library-wide group-caption simplification:
Show author below series replaces None/Author/Custom. An old Custom selection
reads as Author without deleting its stored template, so code rollback retains
the old value. This does not affect individual book captions or OrbitUI's
physical series-box titles/count badges. C07/C08 nested-theme pickers now target
the actual child and can restore parent inheritance without modifying the parent
or either profile's theme. C06 editor callback compatibility is retained.

C01-C05 host/navigation/cache/sync ownership, C09 explicit release policy,
C10 shared services and C11 ornaments remain unchanged. VERSION alpha.35,
bootstrap/API 1, SimpleUI and artwork are byte-identical to the starting tip.
No device files, credentials or reading data are touched. The held Mann bitmap
and its unpublished archive branch remain excluded.

Validation: adaptation commit `c4552ed9` passes both complete Lua and LuaJIT
runs: 508 OrbitUI cases across 42 files, 380 Bookshelf suites (zero failures,
two existing native SQLite suite skips), all 13 SimpleUI files and 91 Python
tests (four existing external artwork-source audit skips). Existing native-font
skips and absent adjacent Bookends parity checkout remain. All 42 translation
catalogs, 277 module-map entries and 786 Lua syntax checks pass. No skip or
known-failure exception was added. The version-identity test is updated to
5.4.1; no behavioral assertion was removed to accept the merge.

The clean-commit sealed package validates 1684 manifest files and 1737 archive
entries, including modules, assets, licenses and recovery documentation. This
unpublished alpha.35 development ZIP has SHA-256
`aa506b5a27c9efb106ccf6adfb6905cff8d72e5a31b6326c7b2142997bc4d7a5`;
it must never replace the published alpha.35 artifact. Read-only collection at
23:02 UTC confirms zero missing commits for both tracked upstream branches.

Device checks remain outstanding: nested theme selection/return to inheritance,
both library profiles, title/author/series/custom captions above and below in
grid/full-screen/bookcase views, and the series-author toggle on native stacks.
Keep the existing installation and settings backup. No push, version bump,
tag, release or OTA publication is part of this merge.

## 2026-10-11: Prepare alpha.36 for explicit publication

The user explicitly requests publication of the reviewed Bookshelf 5.4.1 merge
at `966252a1`. Prepare alpha.36 as a prerelease with no further upstream changes.
Include subtree import `f7f567e4` and compatibility work `c4552ed9`. Preserve
bootstrap/API 1, SimpleUI, artwork, per-chip caption preferences and external
sync ownership. Do not push any local artwork archive branch or replace earlier
published release bytes.

Publication gates: full sequential Lua/LuaJIT suites, translations, clean-commit
sealed packaging, outgoing-history/runtime held-bitmap audit, native OTA from
the published alpha.35 installer, downloaded draft checksums, CI and anonymous
live OTA. These are headless tests, not reader acceptance. Nested themes and
all caption views/placements still need reader checks; retain a settings backup.
Upgrades from before alpha.33 retain the theme-migration rollback caveat.

## 2026-10-12: Reviewed Bookshelf 5.4.3 and SimpleUI upstream merge

Scope: "Merga upstream igen", not publication. Start from clean main
`68a9fa0b83301e6d95f05cc1b58cb3be8e5d1c1e` (published alpha.36) on
`maintenance/upstream-2026-10-12`. Read-only collection at 04:08 UTC freezes:

- Bookshelf master: `7c4c5da6f0668c8f73ee7a791b0c25f149f72a1d` ->
  `ed135103c687a09e0443ec8c3119033adf579b0f`, release 5.4.3, seven commits,
  35 files. Unsquashed subtree import `687e42ab`.
- SimpleUI main: `f14507afdc2cabd36a2ec20a6c3c5dfe0c98a211` ->
  `213a3c70f4e8670394c4ac6db63baaea1660ba3a`, still labelled 2.7.5,
  four commits, 24 files. Unsquashed subtree import `1df2426e`.

Reviewed Bookshelf changes: `4b7ab709` whole-bookcase fetch and wallpaper-only
themes, `822a3742` 5.4.2 release, `6ea5ef0b` fixed hero height across caption
choices, `e3b2c19b` Auto by drill level, `5ae4e248` distinct ornament deals
inside groups, `c8c8fb6e` wallpaper-safe opening-ring erase, `ed135103` 5.4.3.
SimpleUI: `8a63906b` D-pad focus cells, `97301e17` content-aware module
updates, `79b56a7d` in-place clock/status refresh and raster/metadata reuse,
`213a3c70` hide Uncategorized by default with a toggle.

Review includes the net runtime/test/catalog diff, settings and removed APIs.
One new runtime module, `infra/sui_raster_cache.lua`, is added to the generated
map. No dependency, artwork or data migration is introduced. Original fork
provenance remains unchanged; only the reviewed upstream pins advance.

Resolve four Bookshelf and six SimpleUI conflict files individually, retaining
the profile filter, explicit Covers pin, legacy unset Auto, scoped labels,
Manga strips, hidden Recent books, live read status, bounded caches and local
module decorations. Separate compatibility work records these semantic choices:

- C07: explicit Auto adopts Level 1/Level 2 even when the top level is expanded.
  Profile records persist the two keys independently. Unset remains the old
  automatic policy; no settings are rewritten. Remote Spines falls back to
  Covers rather than inadvertently falling through to the local list default.
- C07: hero height uses our `cover_label_*` adapter across native/nested/profile
  shelves, not upstream's separate `cover_text*` preferences. Per-chip text,
  Above placement, all-face-out policy, series boxes and dock reserves remain.
- C04/C06: accept the shared raster LRU but retain a 64-entry bound alongside
  3 MiB, including tiny/zero-byte entries, colour-aware byte counts, tuple
  geometry keys and existing clear/badge APIs. Metadata stays bounded to 256
  rows/five seconds, with short negative probes, cheap progress-only reads,
  prefetched descriptions and immediate live-status refresh. Sidecar reads
  never close/write. New BIM change events also clear stale series metadata.
- C02/C04/C07: live text updates repaint only changed boxes; changed geometry
  rebuilds the appropriate widget. Preserve separate topbar instances per window,
  clock module backgrounds/hold wrappers, and content passed to stats updates.
- C08/C11: wallpaper-only packs may be themes; each drill-in gets a stable seed
  in its existing profile-qualified deck. Native page maps start from the same
  deal as page one. Keep session shuffling, manual choices, ordinary ornament
  limits and author-bound bust rules. Opening selected covers restores wallpaper.

The native Uncategorized default is adopted for SimpleUI metadata browsing;
it neither deletes books nor changes OrbitUI's fiction/manga membership.
C01/C03/C05 host, opening and synchronization ownership remain unchanged;
C09 still requires a separate publication request. VERSION alpha.36,
bootstrap/API 1 and artwork are unchanged. No device files or credentials
are accessed. Held Mann artwork and its archive branch remain unpublished.

Validation: full Lua and LuaJIT runs pass 515 OrbitUI cases across 43 files,
380 Bookshelf suites (zero failures, two existing native SQLite suite skips),
all 13 SimpleUI files and 91 Python tests (four existing external artwork
source-audit skips). Both interpreters also rerun all integration tests and the
native view/row-budget suites after the final profile-versus-native OPDS lookup
guard. Existing native-font skips and absent adjacent Bookends parity checkout
remain. All 42 translation catalogs, 278 module-map paths and 788 Lua syntax
checks pass. No skip or known-failure allowance was added. The new regressions
exercise real Auto/profile persistence, caption ownership, shared raster eviction,
clock refresh/backgrounds, isolated topbars and metadata/status invalidation.
Read-only collection at 04:23 UTC reports zero missing commits for both branches.

Compatibility commit `1e280cda` passes clean-commit sealed packaging: 1686
manifest files and 1739 archive entries, including the new raster module,
assets, licenses and recovery documentation. That unpublished alpha.36
development ZIP has SHA-256
`2ae2106a16ad76e19f63de69a5fa55dc695c6294270142944061affc77745046`.
It must never replace the published alpha.36 release artifact. Both frozen
upstream tips are ancestors; VERSION, bootstrap files and artwork are identical
to the starting tip. The maintenance branch is fast-forwarded into local main
after recording this validation.

Device checks remain outstanding: Auto levels on both profiles and native/
nested shelves; hero consistency with labels above/below/none; drill ornament
revisits and manual shuffle; selected-cover opening over wallpaper; Home clock
ticks, suspend/resume, custom screens and live status changes; colour/night
rasters and metadata browsing's Uncategorized toggle. Keep the prior install
and settings backup. No physical Bigme test or measured speedup is claimed.
No push, version bump, tag, release or OTA publication belongs to this merge.

## 2026-10-12: Prepare alpha.37 for explicit publication

User explicitly requested publication after the reviewed upstream merge at
`527e35aa`. Prepare alpha.37 as a prerelease, without further upstream changes.
The Bookshelf 5.4.3 and SimpleUI October 12 pins above are the release baselines.
Bootstrap/API 1 and artwork remain unchanged. Do not publish the held Mann
bitmap or push the local artwork archive branch.

Release gates: sequential full Lua/LuaJIT tests, translations, clean-commit
sealed packaging, outgoing-history/runtime held-bitmap audit, native OTA
upgrade/rollback using the published alpha.36 installer, downloaded draft-asset
checksums, CI and anonymous live release/OTA verification. Do not overwrite any
existing release's assets. Device acceptance remains open for the cases above;
no measured performance improvement is claimed. Keep the prior installation and
settings backup, including the pre-alpha.33 theme-migration rollback caveat.

## 2026-10-12: Reviewed Bookshelf 5.4.4 follow-up merge

Scope: "Merga upstream igen", not publication. Start from clean main
`a97246c9cb6171bc92f0b67eefdbc21327dc3b7a` (published alpha.37) on
`maintenance/upstream-2026-10-12-followup`. Freeze the two tracked targets:

- Bookshelf master: `ed135103c687a09e0443ec8c3119033adf579b0f` ->
  `2c8bfd8e53b73b24232e674e12ebc6168963aef5`, release 5.4.4, three commits,
  28 files. Unsquashed subtree import `c3a0f5b0`.
- SimpleUI main: `213a3c70f4e8670394c4ac6db63baaea1660ba3a` ->
  `24eb65f77be5d82e27ffe4f44bacd70db9677ed1`, still versioned 2.7.5,
  two commits (including merge), Czech catalogue only. Subtree import `2a9799c5`.

Review covers the full commit list, runtime/test changes, release notes and
catalogue changes. Bookshelf `bbcd3799` adds per-level list density, `70a3c642`
adds Finished/On hold orientation reasons and fixes favourite markers, and
`2c8bfd8e` updates version/catalogues. SimpleUI merges Czech translations
`49b3db31` via `24eb65f7`. No dependency, artwork, removed runtime module or
settings migration. Original fork provenance remains; only integrated pins
advance. No module-map regeneration is needed.

Resolve Bookshelf's three conflict files individually: README keeps the local
unset-style and footer-hold semantics while describing the new levels;
`_chipListValue` keeps the profile-first lookup and adds native level resolution;
the extracted-method gesture fixture retains both profile and level stubs.
The Czech update merges cleanly. Separate compatibility work adds the three new density
keys to the existing profile whitelist and resolves the profile gesture's key
before save. A regression first reproduced lost Level 2 settings, then passes
with independent prose/comics reloads, reads, writes, clears and native-name
isolation. New upstream tests retain their assertions with the profile-method
stub and cover-constructor source locator adapted to the embedded component.

C07 adopts the new list-level controls and top-right favourite mark, preserving
all-face-out books, labels above/below covers, series-box geometry/completion,
ornaments and dock clearance. Standalone Bookshelf retains its new orientation
reasons; they cannot undo OrbitUI's all-face-out override or rewrite preferences.
C08 retains settings paths and unrelated profile fields. C01-C06 and C10-C11
ownership rules remain unchanged. C09 requires separate publication approval.
PR #508 is still open, not merged; do not duplicate its series-box implementation
alongside OrbitUI's adapter. VERSION alpha.37, bootstrap/API 1 and artwork are
unchanged. No device files, reading data or credentials are accessed. The held
Mann bitmap and its unpublished archive branch remain excluded.

At 08:36 UTC, the read-only watcher found two additional SimpleUI commits:
`9503ffc2` Chinese catalogue updates and merge `5bddc5bb`. Review their two-file,
translation-only diff and import exact target
`5bddc5bb7858c2e75a1047b5adfc9c9bbc8e2f1f` in subtree commit `02e72c24`.
Keep the existing single-plural-form corrections in both Chinese catalogues,
while adopting the new translations; all 42 catalogues validate. The final
SimpleUI pin includes this follow-up. Runtime code is unchanged by it.

Compatibility commit `48778414` contains the profile change and seven new
integration cases. The native favourite test's source locator is adjusted to
find the real cover constructor despite OrbitUI's series-box branch; all
favourite-placement assertions remain. Update the existing version/Reading
label assertions to match upstream; do not add failure/skip allowances.

Validation: complete sequential Lua and LuaJIT runs both pass 522 OrbitUI
cases across 44 files, 382 Bookshelf suites (zero failures, two existing native
SQLite suite skips), all 13 SimpleUI files and 91 Python tests (four existing
external artwork-source audit skips). Two native-font case skips and absent
adjacent Bookends parity checkout remain. All 42 translation catalogues, 278
module paths and 791 Lua syntax checks pass. No skip or known-failure allowance
was added. Read-only upstream collection at 08:43 UTC reports zero missing
commits for both tracked branches.

Clean-commit candidate `67436938` passes sealed ZIP validation: 1687 manifest
files and 1740 archive entries, with modules, assets, licenses and recovery docs
verified. Its unpublished alpha.37 development ZIP has SHA-256
`556c40da370786e155d41fe799942ac5badcd97e0b6ebfb54148235474862006`.
It must never replace the published alpha.37 artifact. Both reviewed upstream
tips are ancestors; bootstrap/API, VERSION, shared core/adapters and artwork
are unchanged from the starting tip. Fast-forward the reviewed maintenance
branch into local main after recording these results.

Physical Bigme checks remain: Auto/List on both levels, different row/column
counts in Library and Manga, pinch then back/restart, and favourite heart/star
with read marks and above/below labels in day/night mode. No device test or
measured performance improvement is claimed. Keep the prior installation and
settings backup. No push, version bump, tag, release or OTA publication.

## 2026-10-12: Prepare alpha.38 for explicit publication

User request: "Publicera" after the tested follow-up merge recorded at
`f72ba3cf`. Prepare alpha.38 as a prerelease without further upstream changes.
Keep Bookshelf `2c8bfd8e` / 5.4.4 and SimpleUI `5bddc5bb` / 2.7.5 pinned.
Only VERSION and release documentation change. Stable bootstrap/API 1,
artwork, settings and reading data remain unchanged. The native series-box
PR #508 is not part of this release; OrbitUI's adapter remains the owner.

Release gates: sequential full Lua/LuaJIT tests, translations, clean-commit
sealed packaging, outgoing-history/runtime held-bitmap audit, native OTA
upgrade/rollback using the published alpha.37 installer, downloaded draft-asset
checksums, CI and anonymous live release/OTA verification. Do not overwrite any
existing release's assets. Device acceptance remains open for the cases above;
no measured performance improvement is claimed. Keep the prior installation
and settings backup, including the pre-alpha.33 theme-migration rollback caveat.

## 2026-10-14: Reviewed tracked-branch merge, series-box PR deferred

User: "Da avvaktar vi med det sa lange. Merga upstream igen."
Start from clean published alpha.38 main
`0154a5586eb8dab4dd3f5835dd4fca8dbde1a1b5`, on
`maintenance/upstream-2026-10-14`. Freeze and review these exact targets:

- Bookshelf master: `2c8bfd8e53b73b24232e674e12ebc6168963aef5` ->
  `aeada050f90921b748dcef0ae2f88367bd0e1b69`, 12 commits / 19 changed files.
  Unsquashed subtree import `4a9acfa6`.
- SimpleUI main: `5bddc5bb7858c2e75a1047b5adfc9c9bbc8e2f1f` ->
  `84a9c0e96152c81c9879b484840ad4cd22ab1580`, 16 commits / 84 changed files.
  Unsquashed subtree import `34c09970`.

The read-only watcher captured the targets at 18:43 UTC. Upstream metadata
still says 5.4.4 and 2.7.5 respectively. Bookshelf PR #508 was merged into
`feat/series-boxes` (merge `3a8b2e2a5d6ef7341de10a01197cc84c78490cbc`),
not tracked master. Per the user's deferral, do not import that branch or
replace OrbitUI's series-box adapter. Original fork provenance is unchanged.

Bookshelf adds Favourite first sorting, plugin-registered document formats
(excluding images), format-aware walk caches, extraction guards for formats
that may need network access, and OPDS-PSE stream/resume plus an optional record
action API. Keep the keyed multi-root snapshots, cancellable validation and
post-invalidation generation capture. Skip SimpleUI's shared core-format index
when plugin formats are registered. Scope the extension helpers to avoid the
LuaJIT 200-local limit exposed by the first syntax run; no format is dropped.

SimpleUI adds a persistent finished-book ledger, manual-book/goal controls,
Stats menu, finished visibility modes, per-view series grouping, smarter folder
cover planning, opt-in Flow carousel, shared backdrop/shadow rendering, extracted
ScreenWidget methods and Dutch translations. Resolve individual conflicts across
27 files rather than applying a blanket side. Keep fresh label widgets and
per-module scaling/prefixes, independent Bento gaps, local icon fonts and Classic
titlebar defaults, BookOrbit carousel sources/index callbacks, warm/docked
navigation and refresh token/instance guards. Stats updates still target mounted
content, not decorators, and book modules are not updated twice. The shared
shadow retains collision-free keys and legacy clear/badge APIs. Preserve wallpaper
aliases and zero default backdrop strengths. Unloading uses reset-aware eviction.

Separate compatibility work preserves old fade/grouping/deleted-book/manual-count
keys and explicit flat-library visibility. Migrations v10/v11 honor embedded
deferral and do not overwrite explicit per-view choices. Manual-count migration
is marked inside the ledger so retained legacy values cannot resurrect removed
entries. Finished-file-filter teardown disables its owned gate without erasing
later patch wrappers. Ledger reconciliation is transactional and retryable on
sidecar/stat errors; incomplete counts cannot erase stored totals. Missing/locked
DBs retry even for full stats, without persisting zero activity. No read-only
sidecar probe flushes metadata. No additional BookOrbit/Hardcover writer.

Affected contracts C01-C08 and C10-C11 remain intact; C09 forbids publication
without a separate request. Module map grows from 278 to 289 paths. Update
fixtures for relocated renderers and new directory-cover plans while retaining
behavioral assertions. Keep single-form plural repairs in ja/ko/vi/zh catalogues;
all 43 catalogues validate without new baseline exceptions. The new focused
suite covers real migrations, ledger retry/rollback, wrapper ownership, shared
walk guards, perspective geometry and guarded grayscale/RGB framebuffer writes
under LuaJIT. Full-suite and package validation results follow below.

Validation: complete sequential Lua and LuaJIT runs pass 534 / 535 OrbitUI
cases across 45 files (the extra case exercises actual FFI buffers), 385
Bookshelf suites (zero failures, two existing SQLite suite skips), all 13
SimpleUI files and 91 Python checks (four existing external-artwork audit
skips). Two native-font case skips and the absent adjacent Bookends parity
checkout remain. All 43 catalogues, 289 module paths and 806 Lua syntax checks
pass. No skip or known-failure allowance was added. Read-only collection at
19:02 UTC reports zero missing commits for both tracked branches.

Compatibility commit `05e49ac3` passes clean-source sealed packaging: 1700
manifest files and 1753 archive entries, including all new module paths,
assets, licenses and recovery documentation. The unpublished development ZIP
(still labelled alpha.38) has SHA-256
`fe8a350caa9089f21f372710b6f910c65025bf59657927deca091d02b7c30aa5`.
Never replace the published alpha.38 assets with this development build. The
previous local archive/checksum is preserved under ignored test-results.
Both reviewed upstream tips are ancestors; VERSION, bootstrap/API, adapters
and artwork are unchanged from the starting tip. Fast-forward local main to
the reviewed branch after recording this result; do not push it in this task.

Device checks still required: finished/manual totals through restart and
BookOrbit status edits; hide/show/fade and external file filters; per-view groups;
Flow carousel swipes/zoom/close with colour/night-mode covers; Home clock,
Bento, custom icons, module labels and dock reflow; Favourite first sorting;
optional plugin formats and OPDS-PSE resume with the relevant plugins installed.
No Bigme test or measured speedup is claimed. Keep installation/settings backup:
old keys survive rollback, but new ledger edits are not mirrored to older code.
VERSION, bootstrap/API and artwork are unchanged. No push, tag, release or OTA
publication is part of this task; the held Mann bitmap remains excluded.

## 2026-10-14: Prepare alpha.39 for explicit publication

User request: "Publicera" after the tested merge at `50c04c57`. Prepare a new
alpha.39 prerelease without further upstream imports. Retain Bookshelf
`aeada050` and SimpleUI `84a9c0e9`; PR #508 remains deferred. VERSION and
release documentation change, not runtime logic, bootstrap/API or artwork.
The held Mann bitmap and any history containing it must remain unpublished.

Release gates: full Lua and LuaJIT suites sequentially, translations, sealed
clean-commit packaging, outgoing-history/runtime held-bitmap audit, upgrade and
rollback using the published alpha.38 installer, downloaded draft-asset hash
verification, both CI jobs, and anonymous public discovery/download through
the old installer's OTA path. Never replace an existing release's assets.
Physical Bigme acceptance remains open as documented above. Keep installation
and settings backups: new ledger edits are not mirrored to older code, and
pre-alpha.33 upgrades retain their theme-storage migration caveat.

## 2026-10-16: Reviewed SimpleUI upstream merge

User request: "Merga upstream". Start from clean published alpha.39 main
`a6c399a25db93c0e68daad379ae769808f12e1e0` on
`maintenance/upstream-2026-10-16`. Reviewed exact SimpleUI main
`84a9c0e96152c81c9879b484840ad4cd22ab1580` ->
`36e7430f6379693266d1082ae0b9d88de62cb877`: five commits, 91 changed files.
Unsquashed subtree import `b02528bb`, with individual conflict resolutions in
26 files. Separate adaptations preserve OrbitUI's contracts. Bookshelf master
is already current at `aeada050f90921b748dcef0ae2f88367bd0e1b69`; no new import.
Versions remain upstream 2.7.5 / 5.4.4. PR #508 remains explicitly deferred.

Relevant upstream additions are an optional Tabbed Grid Home/custom-screen
module, optional Reader Book quick-settings layout, draggable sliders, shared
book sources/group cells, centralized book statistics, LRU/memory/menu hooks,
and updated Chinese translations. Import the architecture rather than retaining
duplicate old implementations, but preserve the existing source/UI defaults.

Semantic decisions: keep hidden Recent filtering/restore, bounded root/revision
New Books ranking and BookOrbit file-dialog actions/source isolation. Preserve
per-prefix label sizing, independent Bento gaps, custom icons, Classic menus,
detailed Currently Reading stats, left-aligned descriptions, metadata retry
guards, 300-second no-cover expiry and the raster count/byte caps. Copy old
Currently Reading ordering into unset main/stat orders, keep old settings, and
place the new stats group at the first old statistic position. Explicit new
orders win. New Tabbed Grid and Reader Book layouts do not activate themselves.
The shared menu hooks retain multi-host ownership and later patch wrappers.
Reset cancels GC work rescheduled by cache clears; scratch-buffer failures
cannot leave freed buffers or poison the nesting depth. No new sync writer.

C01-C08/C10 remain preserved; Bookshelf/ornaments/series-box behavior (C11) is
unchanged. C09 still requires separate publication approval. Source provenance
is unchanged, SimpleUI's integrated pin advances, and the generated map adds
17 module paths (289 -> 306). Tests follow moved functions/real new cache helpers
without deleting behavioral assertions. The new 12-case integration file covers
cache ownership/failure recovery, menu hooks, source filtering/ranking, per-tab
settings and selection/height/empty states, stats-order migration and defaults.
Correct Chinese single-plural entries without changing validation exceptions.

Validation: full sequential Lua / LuaJIT suites pass 546 / 547 OrbitUI cases
across 46 files, 385 Bookshelf suites (zero failures, two existing native SQLite
suite skips), all 13 SimpleUI files and 91 Python checks (four existing external
artwork-source skips). Two native-font case skips and the absent adjacent
Bookends parity checkout remain. All 43 catalogues, 306 module paths and 824
Lua syntax checks pass. No new skip or known-failure allowance. Read-only
collection at 19:22 UTC reports zero missing commits on both tracked branches.
Compatibility commit `0066a6c4` passes sealed clean-source packaging: 1718
manifest files and 1771 archive entries, all 306 mapped modules present.
All manifest sizes/hashes and bootstrap/API 1 are verified; the held bitmap
is absent. The unpublished development ZIP, still labelled alpha.39, has SHA-256
`47931e9c3d4e516938fe7426852311402b74b668316a31c83e867c68ddf372a0`.
Never replace the published alpha.39 assets with this development build.
The previous local ZIP/checksum is preserved in ignored
`test-results/upstream-20261016/previous-dist/`. Both reviewed upstream tips
are ancestors. This result-recording commit changes documentation only;
fast-forward local main after recording it, without pushing.

Physical Bigme checks remain: optional Tabbed Grid paging/tab switches, empty
and group sources in Bento/custom screens; existing hidden Recent/BookOrbit
sources; optional Reader Book panel, sliders and stats; colour/night-mode text,
custom icons and patch toggles; Home/Library/Manga navigation and memory across
repeated reader returns. No device acceptance or measured speedup is claimed.
Keep installation/settings backups. Old preference keys survive rollback, but
new grouped-order edits and new module settings are not reflected in old code.
VERSION, bootstrap/API, adapters and artwork are unchanged. No push, version
bump, tag, release or OTA publication is part of this merge.

## 2026-10-16: Reviewed Bookshelf 5.5 merge

User request: merge the newly released Bookshelf 5.5. Start from
clean local main `e3442fd3`, including the earlier unpublished SimpleUI merge,
on `maintenance/bookshelf-5.5-2026-10-16`. Read-only collection at 20:58 UTC
froze Bookshelf master `048ab4bad8993ebc713800d884fc485e54753343`, advancing
from `aeada050f90921b748dcef0ae2f88367bd0e1b69`: 75 commits, 88 upstream files.
This includes `v5.5.0` (`a0224c75a43ced03c013c0a98cf3daa1089d60ee`), published
19:51 UTC, and its README follow-up. SimpleUI remains at reviewed
`36e7430f6379693266d1082ae0b9d88de62cb877`, with no new commits to import.
Unsquashed subtree merge `c6387e77` resolves 12 conflicts individually;
adaptations and regenerated module map are separate from that import.

PR #508 is no longer an unmerged feature branch: its series boxes are part
of this explicitly requested 5.5 master release. Import the native code and
tests, but retain OrbitUI's series-box owner, approved coloured slipcase design,
completion/fade/count badges, member scope and physical labels. The adapter
disables the native preparation pass and the editor hides its redundant switch,
without deleting any stored native choice. Widgets and shadow geometry dispatch
by box identity; standalone Bookshelf still uses the new native implementation.
Profile scope and all-face-out behavior survive the overlapping navigation
changes. Existing ornament/session-deck rules and dock reserves stay intact.

Other imported features: explicit author-photo lookup via Open Library/Wikipedia,
aspect-preserving author cards, page/percentage/printed-count badges, Added or
opened sorting, Recently read micro-module, token/placeholder registration,
temporary nil-count plural guard, page-scan memory limits/crash quarantine,
source-change cache invalidation and offline-aware micro-modules. Keep both
image-library roots and both author-name orders. Photo installation renames the
new file before deleting other extensions, protecting prior images on failure.
Hardcover re-linking preserves enrichment choices from either link store.
The merged redirect tests retain cross-origin credential isolation and add the
same-host default-port HTTP-to-HTTPS exception and response-memory caps.

Compatibility checks found the combined repository exceeding LuaJIT's 200-local
limit: scope the new printed-page constants without changing the API. Infer
reading status for positive unclassified progress, but preserve OrbitUI's
unopened interpretation of imported zero-progress sidecars; explicit reading
at zero stays reading. Native test fixtures now supply existing profile/layout
seams instead of removing assertions. The root runner explicitly enables the
seven slow filesystem/theme suites newly skipped by upstream's default runner.
No new skip/failure allowance. Module map grows from 306 to 315 paths.

C01-C11 remain intact, with the native/embedded box boundary clarified in C07
and image/quarantine preservation documented in C08. VERSION stays alpha.39;
bootstrap/API, artwork and original source provenance are unchanged. This is a
local merge only: no push, version bump, tag, release or OTA change is authorized.

Adaptation candidate `d65badec` passes complete sequential Lua / LuaJIT gates:
548 / 549 OrbitUI cases across 46 files, 394 Bookshelf suites (zero failures,
two existing SQLite suite skips), all 13 SimpleUI files and 91 Python checks
(four existing artwork-source audit skips). Existing native-font case skips
and absent adjacent Bookends parity checkout remain. All 43 translation
catalogues, 315 module paths and 842 LuaJIT syntax checks pass. No new skip or
failure allowance; slow filesystem/theme tests run in both full gates.

Clean-candidate packaging at `d65badec` verifies 1727 manifest files / 1780 ZIP
entries, every file size/hash, exact upstream pins, bootstrap/API 1 and held
bitmap exclusion. ZIP SHA-256:
`19f3d511601e62e704d78a1db53960b12345e6f8aa47c059420092b18c938358`.
The previous local development archive/checksum is retained under ignored
`test-results/bookshelf-5.5-20261016/previous-dist/`; validation logs are in the
parent directory. The new archive still identifies as alpha.39 for local
development only: it must not replace the published alpha.39 asset. Final
result recording is documentation-only; local main is fast-forwarded without
any remote push or publication.

Physical Bigme checks remain: author-photo
single/bulk lookup, Stop/offline/restart, both image-library locations; page and
percentage badges in colour/night mode; same-origin/upgrade OPDS access; page
scan cancellation/quarantine; nested-chip refresh, captions, dock and existing
series-box completion/ornaments. No device acceptance or speedup is claimed.
Keep installation/settings backups; old keys survive rollback, but new 5.5
preferences and downloaded author photos are not backported to older code.

## 2026-10-16: User-approved upstream series-box design trial

User request: preserve the existing OrbitUI box design on a branch and use
AndyHazz's design for testing. Before edits, save clean main `1ae66bd0` as
local `design/orbitui-series-boxes`. That branch retains the old adapter, two
core box modules and all 30 original regression cases. No remote branch is
created or pushed. Main now uses the already reviewed Bookshelf 5.5 renderer;
component source and upstream pins are unchanged by this trial.

C07 deliberately changes the box appearance: native open-topped slipcase,
up to eight exposed member spines, first-cover sticker, printed name/read-total
and individual spine status marks. The old perspective shape, separate badge
and whole-box finished mark/fade are not applied. Lone volumes remain books.
No reading state or display preference is erased. All ordinary books still
face out; per-chip sizing/text, ornaments and dock are unchanged.

The smaller adapter retains all-series enablement in prose/comics and ordinary
physical shelves, suppresses redundant section labels inside series, and makes
letter jumps use native preparation. Profile IDs cannot inherit an unrelated
native single-series tab. Native fetching/counting/planning/restoration replace
the old parallel paths. Read legacy `orbitui_series_files` on a copy; save both
it and `series_box_files` for identifier-only scoped rollback. Native rendering
is not monkey-patched. Package validation requires the native modules instead
of the retired core modules. Fifteen replacement host tests cover these seams,
live completion/reversal and bounded day/night drawing; native box/status
suites cover the upstream implementation. The retired tests stay with their
renderer, rather than being skipped or weakened on main.

Trial implementation `2368cd46` passes complete sequential Lua / LuaJIT runs:
533 / 534 OrbitUI cases across 46 files, 394 Bookshelf suites (zero failures,
two existing SQLite suite skips), all 13 SimpleUI files and 91 Python checks
(four existing artwork-source audit skips). Native-font case skips and absent
adjacent Bookends parity checkout remain. All 43 catalogues, 315 module paths
and 840 LuaJIT syntax checks pass. The host case count is 15 lower because 30
archived renderer cases are replaced by 15 native-integration cases; no new
skip or failure allowance is added. All native box/status suites still run.

Clean-candidate packaging at `2368cd46` verifies 1725 manifest files / 1778 ZIP
entries. Additional archive inspection verifies every size/hash, bootstrap
API 1, native modules present, both retired core modules absent and held-bitmap
exclusion. SHA-256:
`781b5621d4931c94d428db4a8cc2b49463bb3313bbabe0bb71792a85a265098e`.
Validation logs and the previous local ZIP/checksum are retained under ignored
`test-results/upstream-boxes-20261016/`. VERSION remains alpha.39; this is a
local development ZIP, not a replacement for the public alpha.39 release.
Final validation recording is documentation-only.

Device acceptance remains pending: compare two/large-volume boxes,
change the last volume's read status, restart inside a scoped series, letter
jump/back/page, cover sizing, colour/night mode and ornament/dock clearance.
Keep installation/settings backups. To restore the old design after later
work lands, revert this trial's changes rather than rolling back unrelated
upstream merges to the snapshot branch. No version bump, release or OTA change
is requested or performed.

## 2026-10-16: Prepare alpha.40 for explicit publication

User request: "Publicera" after upstream series-box trial `2368cd46` and result
recording `0a8a410c`. Publish a new prerelease with both reviewed October 16
merges and the native slipcase trial. Keep the old design on local branch
`design/orbitui-series-boxes`; do not publish that branch or new upstream
changes. Pins remain Bookshelf `048ab4ba` and SimpleUI `36e7430f`. The version
and documentation change, not runtime code, bootstrap/API or artwork.

Fresh origin/release inspection confirms alpha.39 is the latest published
release and main remains a fast-forward. Initial outgoing-history audit covers
815 objects / 462 blobs (60,952,291 blob bytes); the held bitmap is absent.
Repeat the audit for the final release commit and sealed runtime. Release
gates: full sequential Lua/LuaJIT runs, translations, clean packaging, actual
published alpha.39 installer upgrade/rollback and corrupt-download rejection,
both CI jobs, downloaded draft-asset hash verification, then anonymous live
discovery/download. Device gaps and rollback limitations remain as documented
above. Explicit publication approval does not establish physical acceptance.

Versioned-tree gates pass sequentially: Lua / LuaJIT 533 / 534 OrbitUI cases
across 46 files, 394 Bookshelf suites (zero failures, two existing SQLite suite
skips), all 13 SimpleUI files and 91 Python checks (four existing external
artwork-source audit skips). Native-font skips and absent Bookends parity
checkout remain. All seven slow suites run; all 43 catalogues, 315 module paths
and 840 LuaJIT syntax checks pass. No new skip/failure allowance. The published
alpha.39 runtime and checksum are downloaded and match their GitHub asset
digests, ready for upgrade/rollback testing after clean release packaging.

## 2026-10-17: Preserve cover proportions on upstream slipcases

User request: "Testa detta" after accepting the upstream perspective but
reporting distorted covers on small/large collections. Start from published
alpha.40 `a66719ff`. Keep the native box, spines, completion marks, grouping,
navigation and maximum width; opt into a 70% minimum width and an aspect-true
centered cover sticker. The count moves to the board above the picture and
shrinks to fit; names stay centered on the entire board. Unused picture area
retains the existing board colour. Crop only the native cover tile border and
copy at final resolution, without the old second anisotropic scale.

The `orbitui_ui` wrapper enables the optional `preserve_cover_aspect` policy
and the existing geometry constant. Native standalone defaults are unchanged;
no duplicate renderer or settings migration is added. Scratch buffers are
freed on success and failure. C07 is deliberately refined; upstream pins,
VERSION, bootstrap/API, artwork and reading state are unchanged. The archived
old-design branch remains intact. No publication is requested.

Eight added host tests cover opt-in/standalone boundaries, width limits,
portrait/square/landscape aspect and centered fitting, read-count/name
separation, fallback metadata, large counts at small sizes, scaled borders
and cleanup/retry after cover-paint failure. The original live completion,
night-mode, scoped navigation and gesture cases remain. Complete sequential
Lua / LuaJIT runs pass 541 / 542 OrbitUI cases across 46 files, 394 Bookshelf
suites (zero failures, two existing SQLite skips), all 13 SimpleUI files and
91 Python checks (four existing external artwork-source audit skips). Existing
native-font skips and absent Bookends parity checkout remain. All seven slow
suites run; all 43 translation catalogues, 315 module paths and 840 LuaJIT
syntax checks pass. No new skip or failure allowance. Device appearance still
needs Bigme testing, especially
two-volume and long-series boxes at cover-size extremes in colour/night mode.

Clean candidate `d1b1f74f8ece65064bb8fcece8e152368fe8ec57` is sealed and
validated: 1726 manifest files / 1779 entries, 54,286,450 ZIP bytes and
71,067,945 inventoried bytes. SHA-256:
`40a6391a0f89d69f1dfe119b05c270b627b8f0c2afb0e999848169cd990a67b1`.
Every inventory size/hash matches. Bootstrap/API, VERSION and sources.json
match public alpha.40; the old core renderer and held bitmap are absent.
The preview must not replace the existing public alpha.40 assets. Original
release bytes and validation logs are retained in ignored
`test-results/box-aspect-20261017/`. No push, tag, release or OTA update is made.
The old-design branch still points to `1ae66bd09a1e8b609974a3b1e58d5ab46cba6183`.

## 2026-10-17: Prepare alpha.41 for explicit publication

User request: "Publicera" after the aspect-preserving slipcase implementation
`d1b1f74f` and verification record `8c0e95b6`. Origin/main and the latest public
prerelease remain alpha.40 at `a66719ff`; publish a new version, never replace
its assets. No additional runtime changes or upstream imports are included.
Bookshelf remains at `048ab4ba`, SimpleUI at `36e7430f`; artwork and the stable
bootstrap/API 1 remain unchanged. The old-design branch remains local.

Publication gates: complete sequential Lua/LuaJIT runs on the versioned tree,
translations, a sealed clean-commit package, actual published alpha.40 installer
upgrade/rollback and corrupt-download rejection, outgoing-history/runtime held
artwork audit, both CI jobs, downloaded draft hashes, then anonymous live OTA
discovery/download. Physical Bigme acceptance and performance are not established
by these checks. Earlier rollback limitations and install/settings backups apply.

Versioned-tree gates pass sequentially: Lua / LuaJIT 541 / 542 OrbitUI cases
across 46 files, 394 Bookshelf suites (zero failures, two existing SQLite suite
skips), all 13 SimpleUI files and 91 Python checks (four existing external
artwork-source audit skips). Native-font skips and absent Bookends parity
checkout remain. All seven slow suites run; all 43 translation catalogues,
315 module paths and 840 LuaJIT syntax checks pass. No new skip/failure allowance.
The actual published alpha.40 ZIP and checksum have been downloaded and verified
against their checksums and GitHub asset digests for upgrade/rollback testing.
The initial outgoing-history audit covers 21 objects / 10 blobs / 527,281 blob
bytes and excludes the held bitmap; repeat after the release commit.

## 2026-10-17: Reviewed Bookshelf 5.5.2 and SimpleUI surface merge

User request: "Merga upstream och sammanfatta ändringarna". Start from clean
published alpha.41 `a33eda9cbbdcc8cdee6ed7758069934d640c84ce` on a dedicated
`maintenance/upstream-2026-10-17` branch. Review both tracked branches, not
unmerged feature branches; no publication or version bump is requested.

- Bookshelf master: `048ab4bad8993ebc713800d884fc485e54753343` to
  `c7a9db2ca1c21ef6a38715e74306fe7f514ba807` (eight commits; release 5.5.2),
  unsquashed subtree import `f0b2862d`.
- SimpleUI main: `36e7430f6379693266d1082ae0b9d88de62cb877` to
  `7eb80f9e570e6351c55f501f91e1a29c1442b756` (two commits; still 2.7.5),
  unsquashed subtree import `3ee64740`.

Review includes complete commit lists/net runtime diffs, release metadata,
removed APIs, settings migrations, dependencies and UIManager hooks. Preserve
original fork provenance in sources.json and advance only integrated pins.
The generated map adds `infra/sui_text`.

C07: custom series images now reach the slipcase. Preserve alpha.41's actual
aspect, minimum-width policy, count band and native design. Read actual decoded
dimensions, retain cache ownership, and fall back/retry on missing or unreadable
art. Free owned scratch even on blit failure. Random Book adds explicit direct
opening while retaining preview as default (C03). Include the native software
wallpaper overlay fallback and its tests; no hardware-performance claim.

C02/C06: keep Home under its own main menu and retain the displaced custom
screen for temporary fullscreens. Add a narrow optional destination seam so
Bookshelf/Home/Reader do not inherit a Home-return marker. A generation check
invalidates delayed restores after navigation. Retain legacy bottom-bar and
wallpaper APIs used by the embedded dock and existing patches.

C08: import the new surface model, white/gray tones, frame controls and
Full-width/Floating navbar layout. Preserve transparent titlebar/pagination/
cover-strip/module defaults, separate titlebar-button opacity and legacy
quick-setting button transparency. Keep opacity editable. Migrate by copying
only into unset fields; do not erase old look/style/transparent keys. Preserve
legacy and new fields in presets/backups. C01/C04/C05/C10/C11 ownership, cache,
BookOrbit and ornament contracts are unchanged.

Textual conflicts were resolved individually in the box painter, wallpaper/
backdrop/navbar compatibility, backup/presets and i18n. Keep lazy native gettext
and Swedish fork strings. Single-form Japanese/Korean/Vietnamese catalogue
conflicts keep one plural entry, with no new exceptions. Update test fixtures
for real `sui_text`/KOReader `util.trim` and the new resolved-surface API;
do not stub away the native bottom-bar separator API. No assets are replaced.

Adaptation candidate `157ecc2102bf9dec2f245367e0186ddd262e7f8e` passes complete
sequential Lua / LuaJIT gates: 553 / 554 OrbitUI cases across 47 files, 395
Bookshelf suites (zero failures, two existing SQLite suite skips), all 13
SimpleUI files and 91 Python checks (four existing artwork-source audit skips).
Existing native-font skips and absent adjacent Bookends parity checkout remain.
All seven slow suites run; all 43 translation catalogues, 316 module paths and
843 LuaJIT syntax checks pass. No new skip or failure allowance. The final Lua
rerun also includes the last preset-field compatibility change.

The same clean candidate passes sealed package validation: 1728 inventoried
files / 1781 ZIP entries, 54,302,981 ZIP bytes and 71,119,849 inventoried bytes.
Every file size/hash, exact source pins and imported ancestry are verified.
Bootstrap/API 1 and VERSION are byte-identical to public alpha.41. The old core
box renderer and held Mann bitmap are absent. SHA-256:
`968e211ca946174a109d8fb349b2c5976cc42fe24cfeca85037291d7a675ae42`.
Use the native-size image loader before fitting custom art: the ordinary loader
stretches to the requested rectangle, so a later fit cannot recover its shape.
Regression tests distinguish both APIs. Presets also retain the new cover-strip
tone/frame choices alongside the old opacity and titlebar-button fields.

Physical Bigme checks in TESTING.md remain outstanding. The old renderer archive
branch remains at `1ae66bd09a1e8b609974a3b1e58d5ab46cba6183`. Logs/audits and
the unchanged alpha.41 public ZIP are retained in `test-results/upstream-20261017/`.
This local preview must not replace the public release assets. Final verification
recording is documentation-only; fast-forward local main after recording it.
No push, tag, release, version bump or OTA update is performed.

## 2026-10-17: Prepare alpha.42 for explicit publication

User request: "Publicera" after reviewed imports/adaptations `157ecc21` and
verification record `0bfa9f24`. Origin/main and the latest public release remain
alpha.41 at `a33eda9c`. Publish the reviewed merge as a new prerelease; do not
replace old release assets or include new upstream changes. Pins stay Bookshelf
`c7a9db2c` and SimpleUI `7eb80f9e`. Only VERSION and release documentation change;
stable bootstrap/API 1, runtime code and artwork are unchanged from the merge.
The archived old box design remains local and untouched.

Gates: complete sequential Lua/LuaJIT runs on the versioned tree, translations,
clean sealed packaging, outgoing-history/runtime held-artwork audit, real public
alpha.41 installer upgrade/rollback and corrupt-download rejection, both CI jobs,
downloaded draft-byte checks and anonymous live discovery/download/install.
The existing device-acceptance gaps and settings-backup caveats remain.

## 2026-10-17: Fix light-member box covers and bound image-picker work

User report on public alpha.42: Manga series boxes show placeholders, and
"Set series image" stays unresponsive until KOReader is force-closed.
This is a local follow-up, not another upstream import. Source pins, VERSION,
stable bootstrap/API, artwork, profiles and stored image choices are unchanged.

The slipcase hydrated a private copy of its first member for its colour/aspect,
but gave the original light member to SpineWidget. That record lacks has_cover,
so the actual cover-selection gate renders the placeholder even when a cover
exists. Reuse the hydrated, buffer-free copy for the image and subsequent
fallback resizing. Regression test fails on the original code.

Use a small shared Bookshelf image-picker helper for series/author/group,
folder and book image actions: validate the initial directory, fall back to
an existing home/cwd, use filename sorting and plain entries, and avoid
inherited book-status filtering and eager subfolder counts. Do not create an
image-library directory or rewrite settings just to open the chooser. SimpleUI
series grouping now leaves PathChooser choices alone instead of querying them
as books. The module map includes the new helper. Contracts C02/C04/C07 remain;
native navigation, long-press confirmation and existing save callbacks remain.

The device hang itself still needs confirmation after updating: no device log
was available, so eliminated synchronous work is a concrete risk correction,
not proof of the only cause of the reported lock-up. Test evidence is retained
under test-results/series-image-fix-20261017/. No publication is requested in
this turn; do not replace alpha.42's public assets.

Full sequential Lua/LuaJIT gates pass 561/562 root cases in 48 files,
395 Bookshelf suites, all 13 SimpleUI files and 91 Python checks, with the
same existing SQLite/native-font/external-artwork/Bookends-checkout skips.
All 43 translation catalogues, 317 module paths and 845 syntax files pass.
Real KOReader FileChooser/PathChooser methods with a simulated 500-folder
filesystem reduce initial directory scans from 501 to 1 and preserve native
selection/confirmation/close. This is not a physical Bigme timing measurement.

## 2026-10-17: Larger slipcase artwork and shelf/series book bindings

User approved increasing cover area without skewing proportions, and requested
modern pocket/manga spine choices per shelf and per series. Interpret the manga
format as tankobon. This is a local C07 presentation change, not an upstream
merge or publication. Keep VERSION alpha.42, exact source pins, bootstrap/API,
artwork and the archived box-design branch unchanged. Preserve unpublished
`b3849c5d` (light cover metadata and bounded image picker).

Raise only the host minimum width from 70% to 85% of the existing cover cap.
Compact the exposed heads, retaining paper tops, and move the full read/total
there instead of reserving a separate band inside the front. Suppress member
glyphs in the compact head to prevent overlaps; the aggregate remains complete.
The whole cover, including custom art, is still fitted without anisotropic
scaling or image-pixel cropping. Name and count stay outside the picture.

New OrbitUI-owned Book binding menus on chip hold and series hold offer
Hardcover, Paperback and Manga/tankobon; series overrides win across shelves,
and Follow shelf clears just that override. Qualified profile shelf identities
cannot collide with each other or native tabs. Persist only presentation
choices, copy-on-write, in `orbitui_book_bindings`; no status/metadata/cache
files or existing preferences are rewritten. Hardcovers remain the default.
The native renderer gets small optional resolver/skin seams: flush thin covers,
subtler paper lines, flatter spine shading, and a pale manga jacket with dark
text. Share the skin with rotated/CJK text backgrounds and opening poses.
Keep natural aspect, page-count thickness, sizing and pagination geometry.

The runtime loader previously returned after the first matching adapter;
the spine shelf already belonged to the ornament adapter. Compose all matching
adapters in fixed icon/ornament/UI order after one module load, preserving
userpatch preload priority. A real-loader regression test verifies both hooks.
The older face-out fixture now supplies the settings/tab services used by the
binding resolver; no test is skipped. Tests/logs and physical acceptance gaps
are recorded in TESTING.md. No push, tag, version bump or OTA publication.

Both complete suites pass sequentially: Lua 575 and LuaJIT 576 root cases in
49 files, 395 Bookshelf suites, all 13 SimpleUI files, 91 Python checks, 43
translation catalogues, 317 module paths and 847 syntax files. Existing
SQLite/native-font/external-source/Bookends-checkout skips remain unchanged.
The sealed preview and its audit are local only; do not replace public
alpha.42 assets. Physical-device acceptance remains outstanding.

## 2026-10-17: Prepare alpha.43 for explicit publication

User request: "Publicera" after the light-member cover/image-picker fix
`b3849c5d` and larger slipcase/scoped binding work `5104eff4`. Fresh origin/main
and the latest public release are alpha.42 at `dcb01c50`. Publish both reviewed
commits as a new prerelease, not replacement alpha.42 assets. No additional
upstream import is requested: pins stay Bookshelf `c7a9db2c` and SimpleUI
`7eb80f9e`. This step changes only VERSION and release documentation.
Stable bootstrap/API 1 and artwork remain unchanged. The archived old box
design and held-artwork history stay local and untouched.

Gates: complete sequential Lua/LuaJIT runs, translations, clean sealed package,
outgoing-history/runtime held-artwork audits, real published alpha.42 installer
upgrade/rollback and corrupt-download rejection, both CI jobs, downloaded draft
hashes and anonymous live discovery/download/installation. Device rendering,
binding appearance and the reported chooser hang still require confirmation.

## 2026-10-17: Consistent member thickness and partially filled boxes

User approved the partial-fill proposal with "Kör!" after testing alpha.43.
Start at public `c9a163ff`; this is a local C07 presentation change, not a
merge or publication. VERSION remains alpha.43 and upstream pins remain
Bookshelf `c7a9db2c` / SimpleUI `7eb80f9e`. Bootstrap/API, assets, existing
preferences, reading data and the archived design branch are unchanged.

Keep the larger aspect-true cover and outer width bounds, but stop scaling
all member widths to fill the interior. The host's two small geometry hooks
use the native page-width curve, common row/DPI/shelf-thickness calibration,
and reliable print or fixed-layout counts. Unknown/reflowable render counts
use a neutral fallback. A read-only cached-page seam avoids sidecar scans and
status-mtime invalidation affecting width. Pack a whole left-aligned prefix,
up to eight members, without squeezing, clipping or skipping ahead. Shade the
remaining low interior and adapt its shadow; show `+N` for undrawn members
beside the complete read/total. Membership, order and opening remain unchanged.
Standalone Bookshelf retains its old policy without host hooks.

Tests cover geometry, count provenance, invalid values, different series
lengths, DPI/row/thickness settings, very narrow boxes, status independence,
binding inheritance, colour/night drawing, shadows and count-label separation.
Full gates and remaining device checks are recorded in TESTING.md; evidence
is in `test-results/series-box-fill-20261017/`. No push, tag or release.
Any sealed alpha.43 preview is local only and must not replace public assets.

## 2026-10-17: Prepare alpha.44 for explicit publication

User request: "Publicera" after partial series-box fill `e1ce48bb` and
confirmation of Swedish/English binding-label fallback. Fresh origin/main
and the latest public release are alpha.43 at `c9a163ff`. Publish the reviewed
change as a new prerelease, never replace alpha.43 assets. This step changes
only VERSION and release documentation. Bookshelf `c7a9db2c`, SimpleUI
`7eb80f9e`, bootstrap/API 1, artwork and the archived design remain unchanged.

Gates: complete sequential Lua/LuaJIT runs, translations, clean sealed package,
outgoing-history/runtime held-artwork audits, published alpha.43 installer
upgrade/rollback and corrupt-download rejection, both CI jobs, downloaded draft
hashes and anonymous live discovery/download/installation. Physical Bigme
rendering of partial interiors, thickness and labels still needs confirmation.
Keep evidence in `test-results/alpha44-20261017/`; do not publish the archived
design branch or any held-artwork history.

## 2026-10-18: Kanzenban replaces the Tankobon binding option

User approved with "Kor pa det!" after preferring Paperback and proposing a
taller Kanzenban alternative. Start at public alpha.44 `6671b2ca`. This is a
local C07 change, not a merge or publication; VERSION stays alpha.44 and the
reviewed Bookshelf `c7a9db2c` / SimpleUI `7eb80f9e` pins are unchanged.

Kanzenban / large format shares Paperback's colours and thin soft boards,
with 12% extra height where shelf space allows. A small optional native
planner hook applies host geometry before row packing and slipcase building.
Cover width follows height, respecting row/push/width limits. Page-derived
thickness and partial box filling are unchanged. Per-series overrides still
win across shelves, drills and pinned series. Swedish uses
"Kanzenban / storformat"; every other language uses the English label.
Legacy `tankobon` settings resolve to Paperback without rewriting them, so
existing selections do not unexpectedly grow and rollback retains the old
preference. Paperback, Hardcover and standalone component defaults are intact.

Focused tests cover legacy menus/no writes, translations, warm plan caches,
height/aspect limits across DPI and cover sizes, natural member widths,
native box painting/shadows, and unchanged source records. Full sequential
gates and clean-commit package evidence belong in
`test-results/kanzenban-20261018/`, with results and device gaps in TESTING.md.
No push, tag, release, artwork or bootstrap changes. Any sealed alpha.44
preview is local only and must not replace the public alpha.44 assets.

## 2026-10-18: Cached MAL star rating on physical series boxes

User approved the upper-left front-cover sticker and requested the same star
format as folder cards, not a MAL prefix. Start at local `a8dd8f45` (unpublished
Kanzenban follow-up); this is a C06/C07 adaptation, not a merge or publication.
VERSION stays alpha.44; upstream pins, artwork and bootstrap stay unchanged.

The new OrbitUI adapter wraps the native box painter, then draws the shared
CountBadge inside the fitted cover. Keep read/total and `+N` above, the series
name below, and all geometry, buffers, binding choices and gestures intact.
Too-small images omit the badge instead of clipping text. Reuse the normal
text face and shared font scale/day-night palette. Own and free added text
on updates, reinit and teardown; installation is idempotent.

Inspected myanimelist.koplugin 1.5.2's cached folder hook. Pass the common member
directory and series name, leaving Manga scope and explicit-folder matching
with the external plugin. No new API, credential reads, link changes, metadata
hydration, sidecar access or network operations. Absent/invalid/erroring ratings
are hidden. Query the live cached callback on paints for refreshes/unlinking.

Focused provider/lifecycle tests and real native geometry/paint tests cover
complete series, DPI, aspect ratios, native head/title separation and cached
badge ownership. Full sequential gates and clean-package evidence belong in
`test-results/series-rating-20261018/`, with results/device gaps in TESTING.md.
No push, tag or release; any local alpha.44 ZIP must not replace public assets.

## 2026-10-18: Prepare alpha.45 for explicit publication

User requested "Publicera" after the Kanzenban and cached MAL star-rating
implementations. Include local `a8dd8f45` and `f15f666e`; bump VERSION to
0.1.0-alpha.45 and update release/OTA documentation. Do not import upstream,
change bootstrap/API 1, modify artwork, rewrite preferences or reading data,
publish the preserved box-design branch, or replace any existing release asset.

Re-run sequential full Lua/LuaJIT suites and translation checks, then seal a
clean-commit package and audit the runtime/outgoing history. Check alpha.44's
actual installer offline and against public release bytes, with both CI jobs
and downloaded draft/public hashes verified before declaring publication done.
Store release evidence in `test-results/alpha45-20261018/`. Physical Bigme
Kanzenban height, star-label legibility, night mode and interaction still need
confirmation; publish as a prerelease, not latest stable.

## 2026-10-18: Rounded cutout for the physical box rating

User approved replacing the upper-left MAL badge with an upstream-style rounded
cutout. Start at public alpha.45 `daa16ca1`. This is a C06/C07 presentation
follow-up, not an upstream merge or publication; VERSION and pins stay put.

The native stencil mirrors its right-hand count notch for an optional
host-owned left label. OrbitUI supplies unframed cached star-plus-score text;
the box uses its own name/count ink and rounds both notch transitions, with
the original light sticker edge. Fit after actual first/custom-image sizing,
with no cover scaling, band, box geometry or count/overflow/title movement.
Too-small images omit text and cutout together. Missing/removed scores restore
the cover on repaint; cached refreshes, text sizing and lifecycle remain local.
The standalone no-hook outline and folder-card badges do not change.

Retain the cached MAL provider contract, shared font scaling and explicit text
ownership. No new queries, settings or reading-data writes, artwork changes,
bootstrap changes, pushes, tags or OTA releases. Provider/lifecycle, real native
stencil/paint and custom-image tests are extended. Full sequential test/package
evidence belongs in `test-results/rating-notch-20261018/`; device checks remain
explicit in TESTING.md. Any local alpha.45 package must not replace the public
alpha.45 release asset.

## 2026-10-18: Prepare alpha.46 for explicit publication

User requested "Publicera" after the rounded MAL-notch implementation at
`fdc7958d`. Include that follow-up and bump VERSION to 0.1.0-alpha.46, with
release/OTA documentation. Do not import upstream, modify artwork or bootstrap,
rewrite preferences or reading data, publish the archived box-design branch,
or replace any previously published asset. Bootstrap API stays at 1.

Re-run sequential full Lua/LuaJIT suites and translations on the versioned
tree, build from a clean commit, audit runtime/outgoing history, and exercise
the actual alpha.45 installer's offline upgrade/rollback and recovery. Verify
both CI jobs and downloaded draft hashes before publication, then anonymous
public release discovery/download/install. Evidence belongs in
`test-results/alpha46-20261018/`. Physical Bigme corner/colour/night typography
and interaction acceptance remains outstanding; use a prerelease, not latest
stable. No additional runtime changes are part of this publication step.

## 2026-10-18: Optional series title inside the cover (not published)

User asked for a title at the foot of the series cover with a legible
background so the image can extend to the bottom. Add a per-chip **Series box
title** choice, defaulting to the current below-cover strip. Store the opt-in
in OrbitUI settings with profile-qualified shelf IDs; no metadata or migration.

`orbitui_series_titles` owns menus, translation selection, plan policy, fitted
title text and its lifecycle. A small generic seam in the native box painter
reclaims the strip height, bottom-aligns the proportional image and paints
the host caption before the rounded stencil. Keep the normal inset/light edge,
the MAL notch, counts, spines, box footprint and pagination unchanged. Custom
image refits adapt the title, and tiny covers omit it instead of overlapping.

Tests cover shelf isolation/reload, English/Swedish labels, immediate cache
invalidation, unchanged warm pagination, long/CJK titles, completed series,
custom images, day/night, DPI/aspect ranges and resource ownership. Evidence
belongs in `test-results/series-title-20261018/`. The preview records actual
paint calls but uses placeholder artwork and approximate fonts, not a device.
No upstream import, VERSION bump, push, tag, GitHub release or OTA publication.
Any local alpha.46 package must not replace the existing public alpha.46 asset.

## 2026-10-18: Optional BookOrbit-inspired Home dashboard (not published)

User supplied their SimpleUI Home and an upcoming BookOrbit dashboard as visual
references. Add an opt-in **Reading dashboard** under OrbitUI settings, as a
new first Home page rather than overwriting the existing layout. Reuse existing
reading, statistics, goal, Want to Read and New Books providers. Keep the dock
and book open/hold routes, and preserve the reader's older pages on disable.

The adapter owns native rounded cards, a dark/light hero option, independent
three-cover pagers and bounded responsive geometry. Stats update its tree;
cover completion replaces only its borrowed cover widgets, not text or data.
DPI is applied exactly once to fonts. Native module chrome settings are skipped
because this module draws multiple cards itself. Explicit loader seams register
the module and include its enabled state in BookOrbit's existing auto-refresh
gate. There are no component edits, new sync owners, remote download buttons,
invented summary counts or imported artwork.

Evidence belongs in `test-results/dashboard-20261018/`: sequential Lua/LuaJIT
suites, translations and clean-commit package checks. The optional SVG/PNG
schematic comes from the real widget positions with synthetic cover art and
approximate fonts; it is not a device screenshot. Bigme rendering, touches and
performance remain to be checked. Preserve the previous unpublished title-on-
cover commit. No upstream merge, VERSION bump, push, tag or release; a locally
rebuilt alpha.46 ZIP must never replace the already-public alpha.46 asset.

## 2026-10-18: Two-way dashboard book-row paging (not published)

User requested the tab module's arrow-paging behavior for BookOrbit Want to Read
and New Books in the dashboard. Replace each row's forward-only wrapping arrow
with previous/next controls and a page counter beneath the covers. Keep three
books per page and independent row positions, hide controls for single-page
lists, dim/disable end arrows and clamp saved positions after source changes.
The full-width titles and book open/hold areas remain separate from the controls.

No component edits, data-provider changes, upstream import or release. Focused
tests exercise both directions, independent Home/row state, partial last pages,
disabled arrows, shrinking lists and book actions after paging. Re-run Lua,
LuaJIT and clean-commit package gates; evidence under
`test-results/dashboard-paging-20261018/`. Physical-device touch/render checks
remain pending. Any local alpha.46 ZIP is unpublished and must not overwrite
the existing public release asset.

## 2026-10-18: Prepare 0.1.0-alpha.47 publication

Explicit publication request after `31f5fdfc`. Release the three reviewed local
changes together: `83fc014b` (series titles over covers), `c36c3a47` (optional
Reading dashboard) and `31f5fdfc` (two-way book-row paging). Only VERSION and
release documentation change during preparation. Existing Home layout remains
the default; enabling the new page is a separate user action.

Keep bootstrap/API 1, upstream pins, artwork and external sync ownership
unchanged. Preserve the unpushed `design/orbitui-series-boxes` branch and do not
publish the held artwork or history containing it. Gate publication on full
Lua/LuaJIT and translation checks, a sealed runtime, outgoing-history/asset
audits, the actual alpha.46 installer's upgrade/rollback, green CI and verified
draft/public bytes. Store evidence under `test-results/alpha47-20261018/`.
Publish as a prerelease; physical-device validation remains open. Never replace
the previously published alpha.46 asset. Disable the dashboard before code-only
rollback so the older runtime is not presented with its unsupported page.

## 2026-10-18: Solar Icon Pack v1.1.0 artwork update (not published)

User requested the new icons from pxlflux's Solar Icon Pack. Advance only the
artwork pin from `d4f4799c7a48e8e341163e7b7edb07ddd777614f` to the reviewed
v1.1.0 commit `8182c4e6e89c7e74e02e5fa566774a3441fe299a`. Bookshelf/SimpleUI
baselines, VERSION and runtime settings remain unchanged (C07/C08).

Import all 60 new supplementary motifs in both Colour and Mono, bringing each
catalogue to 220 icons. Retain all 320 previous identities and catalogue rows;
only Instapaper and Z-Library receive revised upstream artwork. Add categories
and search aliases for the new entries. Preserve the original SVG geometry,
palette, strokes and CC BY 4.0 attribution. Do not import or execute upstream's
installer, updater, pack.lua presets or overview images.

Focused asset and picker tests cover the full inventory, checksums, static SVG
allowlist, search, both styles, selection and OTA path rebasing. An independent
rebuild reproduced all 443 generated outputs byte-for-byte. The runtime
candidate's ZIP integrity and all 443 Solar files pass verification. Full Lua
and LuaJIT runs pass: 103 Python tests (four existing source-artwork audit skips),
36 icon tests, 317 module paths, 858 syntax checks, 395 Bookshelf suites (two
existing SQLite-environment skips) and the SimpleUI suites. All 43 translation
checks pass. Logs are in `test-results/solar-v1.1.0-20261018/`; device rendering
and touch checks remain outstanding.

The prior manga publication is still blocked: the candidate is about 76 MiB,
above the installed OTA updater's 64 MiB limit. The sealer correctly rejects it;
no limit is bypassed and no artwork is resized without the pending approval.
Keep the earlier package-safety changes separate. No push, version bump, tag,
GitHub release or OTA publication accompanies this icon update.

## 2026-10-18: Prepare alpha.48 OTA size-limit bridge

User explicitly requested a larger updater limit and publication, then chose
a small OTA intermediate release rather than a one-off manual installation.
Base this bridge on public alpha.47 (`36745592`), isolated from the pending
manga/Solar work. Preserve that work for the later full release; no art is
resized, deleted or imported here. The bridge itself must remain below 64 MiB.

Raise download/extraction budgets to 128/256 MiB. Keep individual files at
32 MiB, the 2,000-file cap, 1 MiB manifest, strict paths, TLS/hash validation,
staging/rollback and unchanged bootstrap/API 1. File downloads get ten minutes
while small in-memory requests retain three minutes and socket blocking stays
at 15 seconds. The packager now rejects payloads outside these limits without
replacing the candidate archive; its test checks agreement with runtime bounds.
The native smoke harness calls the starting runtime's real release selector so
the older 64 MiB discovery failure can no longer escape the upgrade test.

Only updater, packaging/tests, VERSION and release documentation change. Gate
publication on Lua/LuaJIT, translations, a sealed sub-64-MiB runtime, actual
alpha.47 upgrade/rollback, a private larger fixture with alpha.48, outgoing
history/assets, CI and downloaded draft/public bytes. Evidence:
`test-results/alpha48-bridge-20261018/`. Physical-device acceptance remains open.
The larger successor requires the user to install this bridge and restart
before it is published; do not immediately supersede the bridge with it.

The bridge was published from `2c707ec0` as `v0.1.0-alpha.48`, with an unchanged
alpha.47 artwork inventory. Both GitHub CI runs passed, and the downloaded
draft/public ZIPs match the tested 54,356,479-byte runtime. The complete Lua,
LuaJIT and translation gates passed, as did native alpha.47 upgrade/rollback
and an alpha.48-only private 79.5 MB test payload; alpha.47 rejects that larger
payload as expected. The updater changes are merged back into local development
without publishing the pending manga/Solar commits. Do not reuse alpha.48's tag
or assets for that combined tree. Wait for the user to confirm installing the
bridge and restarting KOReader, then prepare a separately versioned successor.

## 2026-10-18: Prepare alpha.49 artwork publication after the OTA bridge

The user confirmed completing the alpha.48 installation and KOReader restart.
Proceed with their pending full-publication request: Manga/Manga II from
`b22e9e35` / `8c96aa84`, Solar Icon Pack v1.1.0 from `eb4ab1d3`, the package
guardrails and alpha.48 updater merged back in `d74d2681`. This is a new
version and asset, never a replacement for the public alpha.48 bridge.

Only VERSION and release documentation change in preparation. Preserve all
fourteen original transparent ornament PNGs, their provenance/notices and all
Solar SVGs. No resizing, new generation, component merge, source-pin change,
settings rewrite or reading-data migration. The separate design branch and
held Mann artwork must remain unpublished, including their history.

Gate the release on complete Lua/LuaJIT and translation suites, a sealed runtime
within alpha.48's bounds, original asset and outgoing-history audits, the actual
public alpha.48 installer's native upgrade/restart/rollback, green CI and exact
downloaded draft/public bytes. Save evidence in `test-results/alpha49-20261018/`.
Publish as a prerelease; physical Bigme rendering/touch checks remain open.
Disable Manga/Manga II before rolling back to a runtime without series matching.

## 2026-10-19: Reviewed Bookshelf 5.5.4 merge

User request: "Merga upstream", without publication. Review both tracked
branches on `maintenance/upstream-bookshelf-5.5.4-20261019`, starting from the
clean published alpha.49 tree (`9271cb33`).

- Bookshelf master: `c7a9db2ca1c21ef6a38715e74306fe7f514ba807` to
  `982375a7f1fe48ccaad4627dad0646af5e0f6651`, 29 previously absent commits,
  including 5.5.3, 5.5.4 and the user's Paperback PR #536.
- SimpleUI main is unchanged at `7eb80f9e570e6351c55f501f91e1a29c1442b756`.
- Unsquashed subtree import: `3efaecee`. Original fork provenance and the
  alternate box-design branch are untouched. Only the Bookshelf integrated
  pin advances; module map adds book binding/module cache and removes the
  obsolete internal gesture-passthrough module.

Reviewed C01-C11, with changes concentrated in C01/C02/C04/C06/C07/C08/C10.
Incoming behavior includes deferred/cached micro-module fitting and statistics,
optional KOReader-rate e-ink flashes, live-host gestures for parked readers,
folder progress/history sorting, shelf-of-shelves counts/random picks, themed
cover/badge colours, Calibre home fallback and About/help/translation updates.
The new count and goal caches are performance caches, not synchronization or
reading-state owners. No claim of measured Bigme acceleration.

Resolve six textual conflicts semantically: retain OrbitUI documentation in a
short note beside the new upstream guide, per-root metadata caches and profile
scope in the repository, host-owned binding/series controls, reader prewarm
controls, binding skins/geometry and box render keys, folder actions and dock
gestures. Native Hardback/Paperback works without host hooks; embedded controls
continue to use `orbitui_book_bindings`, including Kanzenban and legacy read-only
tankobon handling. Keep native and host preferences separate, never show both
controls. Scope statistics-only locals after the added upstream helper pushed
the combined repository over LuaJIT's 200-local limit.

Adaptation and regression commit: `05cb0b83`. Full sequential Lua and LuaJIT
runs passed, including 407 Bookshelf suites and all 13 SimpleUI test files.
Root coverage is 670 Lua / 671 LuaJIT cases in 54 files (the last four Lua dock
cases ran separately after the full run); the added scoped-history assertions
also passed a separate Lua repository run. Python: 103 tests, four unchanged
external-artwork-cache skips. Module map: 318 paths; final LuaJIT syntax: 874
files. Translation checks: all 43 catalogues, no baseline or new failures.
Existing two KOReader-SQLite suite skips, native-font and absent-Bookends
limitations remain; no failure allowances were added.

Clean-source package from `05cb0b83` passed sealing, full ZIP validation and
runtime inventory checks: 1,888 manifest files / 1,943 ZIP entries, 79,647,494
bytes, SHA-256 `a74b434958bd44c76a65989005516f8abed03f5c4b3b3d7ed188ee402533bcdf`.
This is an unpublished development package still carrying alpha.49, NOT a
replacement for the public alpha.49 asset. Rebuild after this documentation
record; any publication must use a new version and the normal release gates.
Evidence lives in `test-results/upstream-20261019/`. Physical Bigme checks remain
open as listed in `TESTING.md`. No version bump, push, tag, GitHub release, CI
dispatch or OTA update was made. Fast-forward local main to the verified branch.

## 2026-10-19: Prepare alpha.50 Bookshelf 5.5.4 publication

The user explicitly requested publication after the verified merge at `82fd72c9`.
Publish that reviewed tree as a new prerelease, never replace alpha.49 assets.
Only VERSION and release documentation change in preparation. Keep the exact
component pins, stable bootstrap/API 1, artwork and unpushed alternate design
branch unchanged. No additional upstream fetch/import or settings migration.

Release gates: full sequential Lua/LuaJIT suites, all translation catalogues,
clean-commit packaging, complete inventory and outgoing-history audits, the
public alpha.49 installer's native upgrade/restart/rollback and truncated-file
recovery, green CI and verified draft/public downloads. Evidence lives in
`test-results/alpha50-20261019/`. Alpha.48 or later is still required for OTA;
the payload exceeds the older 64 MiB bound. Bigme rendering, gestures, cache
timing and opt-in full-refresh acceptance remain to be checked on the device.

## 2026-10-19: Editable Reading dashboard headings (not published)

User approved adding independent names for the dashboard cards. Add
Reading dashboard > Headings in shared and native module settings, with an
editor for each of the nine cards. Store overrides in the existing SimpleUI
store, scoped to the screen prefix. Empty input and Restore default remove
only the selected override; Cancel does not write or refresh. Automatic hero
and goal titles remain dynamic when no override is set. User names are not
translated, and long single-line headings retain the existing width bounds.

Changes stay in OrbitUI core/adapters and tests; no component or source-pin
change. Other Home modules, layouts, book metadata, goals, reading progress,
artwork and bootstrap files remain unchanged. C10 records the ownership and
fallback contract. Test all editors, menu translations, persistence through
module reload, refresh/paging, screen isolation and bounded rendering; evidence
belongs in `test-results/dashboard-headings-20261019/`. No version bump, push,
tag or public OTA change is authorized by this implementation request.

Full sequential Lua/LuaJIT verification passed: 677/678 root cases, including
27 dashboard cases, 407 Bookshelf suites, all 13 SimpleUI files and 103 Python
tests. All 43 translations pass. Existing four artwork-source and two
environment suite skips remain; no new exceptions. Package the clean local
commit for validation only, retaining VERSION alpha.50 without replacing its
public assets. Device keyboard/menu, redraw and native font checks remain open.

## 2026-10-19: Larger dashboard pagination and card swipes (not published)

User requested larger pagination controls and horizontal swipes in the Reading
dashboard's Want to Read / Recently added cards. Increase the scaled pager
height from 32 to 48, button width from 36 to 52, arrow type from 18 to 28 and
counter type from 11 to 16, with dark counters and a smaller bottom inset.
Use the existing card bounds and preserve width-limited portrait cover size;
do not borrow space reserved for the Home footer or bottom dock.

Both arrows and interior card swipes share a clamped callback and independent
session positions. Consume swipes at boundaries and for empty/single-page rows
to avoid accidental Home turns. Rebuild regions with content and discard a
pending book hold when swiping. Use native SimpleUI `onSwipe` delegation rather
than registering an independent gesture range, retaining screen-edge, vertical
and outside-card behavior. No component, pin, layout/settings migration, source
provider, artwork, bootstrap or version changes. The earlier unpublished custom
card headings remain intact.

Add seven dashboard cases, including execution of the native screen-routing
methods, in addition to the existing geometry/book-action/paging/heading tests.
Evidence belongs in `test-results/dashboard-pagination-20261019/`. Validate full
sequential Lua/LuaJIT suites, translations and the clean-commit runtime ZIP.
No push, tag or release requested; physical-device acceptance remains open.

Full sequential Lua/LuaJIT verification passed: 684/685 root cases (34 dashboard
cases), 407 Bookshelf suites, all 13 SimpleUI files and 103 Python tests, plus
all 43 translation catalogues. Existing four artwork-source skips and two
environment suite skips remain unchanged. The generated schematic shows both
larger pagers, without claiming native font or physical touch verification.

## 2026-10-19: Oneshots folder boxes and single-volume series (not published)

User requested one box for Oneshots manga and boxes for named series that so
far have only one local volume. Enable a new optional `include_singletons`
argument to native box preparation from the OrbitUI adapter, including nested
group preparations. Calls without that option retain upstream's lone-book
behavior. Existing grid, series drills, incomplete lists, search and OPDS
exclusions remain.

On the fixed Comics profile's Manga/Serier folder chips and folder drills,
group complete local Oneshots directory membership into a view-only native
box. Scope matching to the chip root, exact folder components and real paths;
include title subfolders and deduplicate without changing source metadata or
folder order. Do not collect other metadata-free directories or widen special
source/filter membership by introducing folder navigation on other chips.

Folder boxes retain kind/path, native folder callbacks and path-only restore;
the folder's live fetch handles additions/deletions. Disable compaction while
inside Oneshots. Extend native box image/callback dispatch minimally for folder
identity, preserving normal series defaults. Suppress representative ornaments
and shared MAL ratings, and do not treat the collection name as a series binding
override. Keep shelf and genuine member binding choices. No component import,
source-pin/version bump, file move, settings write or public release.

C06/C07 document the deliberate follow-up; tests cover both host preparation
and native folder navigation/painter/gestures. Full sequential Lua/LuaJIT,
translations and clean-commit ZIP validation belong in
`test-results/oneshots-boxes-20261019/`. Physical Bigme verification remains
open. The earlier unpublished heading and dashboard-swipe changes are retained.

Both full runtimes passed: 694 Lua / 695 LuaJIT root cases in 54 files,
407 Bookshelf suites (two environment skips), all 13 SimpleUI files and
103 Python tests (four existing external-source skips). All 43 translation
catalogues, 318 module paths and 874 syntax files passed. No new exceptions.

## 2026-10-19: alpha.51 publication preparation

The user explicitly requested publication after the Oneshots/singleton-box
change. Release the three reviewed local commits: independent dashboard card
headings, larger pagination controls with card-local swipes, and folder-backed
Oneshots/single-volume series boxes. Preparation changes only VERSION and
release documentation. Bookshelf stays at `982375a7`, SimpleUI at `7eb80f9e`;
there is no new import, artwork migration, bootstrap change or book-data write.

Run full sequential Lua/LuaJIT, translations and clean-commit packaging; audit
outgoing history and the exact runtime for held artwork/secrets. Verify native
OTA from public alpha.50, both CI refs and downloaded draft/public bytes. Keep
the release a prerelease, preserve the unpushed alternate design branch and
report Bigme rendering/touch acceptance separately. Alpha.48 or later is still
required for OTA of this larger bundle. Evidence belongs in
`test-results/alpha51-20261019/`; earlier rollback caveats remain applicable.

## 2026-10-19: alpha.52 publication preparation

The user explicitly requested publication of the two Manga III ornaments.
Release `8940e7ae`: original image_gen telescope and bungalow, exact series
bindings for Insomniacs After School and Hirayasumi, native zoom/info cards
and an independent additive installer marker. Prior packs, settings, reading
data and upstream pins remain untouched. No third-party bitmap or model was
used as generation input. Original generated bytes and provenance ship together.

Preparation changes only VERSION and release documentation. Run full sequential
Lua/LuaJIT, translation and clean-commit package checks, audit outgoing history
and runtime for held artwork/secrets, verify both CI refs and draft/public
downloads, and test native OTA from public alpha.51 before/after publication.
Preserve the local alternate design branch and keep prerelease status. Alpha.48
or later is still required for OTA; disable Manga III before rolling back to
alpha.51 or earlier, where its images are not known as series-bound pieces.
Physical e-ink checks remain separate. Evidence: `test-results/alpha52-20261019/`.

## 2026-10-22: Bookshelf 5.5.5 and Beta 3 publication preparation

The user explicitly requested merging and publishing before replying about
Bookshelf compatibility. Scope is Bookshelf, from integrated
`982375a7f1fe48ccaad4627dad0646af5e0f6651` to master
`065f25c06d9a8e0607f29cbe632f4b3d44a8bd37`: 15 incoming commits, including
5.5.5 (`2d26fd7f96ee1cc5caccf3960bd70076ca7a763e`) and PR #544's subsequent
Shelf size translator fix. SimpleUI stays at
`7eb80f9e570e6351c55f501f91e1a29c1442b756` (2.7.5).

Import commit `ee10004e` is an unsquashed subtree merge on the dedicated
`maintenance/bookshelf-5.5.5-beta3-20261022` branch. The following adaptation
and release commit records the pin, regressions, Swedish strings and beta.3
documentation separately. No module-map changes (318 canonical paths).

Four conflicts were resolved individually: retain the shared sidecar page-count
resolver and doc_pages/rendered-cache priority while honoring an explicit
disabled stable-page preference; retain lazy widget dependencies with upstream's
variable-width halo glyphs; keep both the new rating painter and completed-group
decoration; retain local title/footer gettext messages in the refreshed template.
No upstream feature is deliberately deferred. Reviewed C01-C11, especially C04
cache/page-count semantics, C05 navigation, C06/C07 shelf scope and rendering,
C08 migration safety and C09 package/update ownership.

Incoming behavior includes opt-in cover star ratings and cached Hardcover
fallback, the refresh-library dispatcher action, read-state folder re-sorting,
base-shelf Back/Folder up guards, taller hero covers, spine-colour cache reset
and stable-page preference handling. Existing dashboard, bindings, MAL badges,
aspect-preserving box covers, profiles and optional ornament packs remain.
No root bootstrap, artwork, SimpleUI code or reading-data migration changes.

Full sequential Lua and LuaJIT runs passed: 823/824 OrbitUI cases in 66 files,
410 Bookshelf suites and all 13 SimpleUI test files. The two Bookshelf SQLite
suite skips, four external-artwork-source skips among 115 Python tests, and
existing native-font/parity limitations are unchanged. All 43 translation
catalogues, module-map checks and 904 LuaJIT syntax checks passed. No new
exceptions. Added regressions cover disabled stable labels with all local count
sources, fresh lazy wide-glyph construction and wrapped Shelf size repainting.

Publication is approved as a prerelease, not device acceptance. The release
gate additionally requires a clean-commit ZIP, audit of outgoing history and
held artwork, native OTA upgrade/restart/rollback from public Beta 2, both CI
refs and verified draft/public download bytes. Evidence belongs in
`test-results/beta3-20261022/`. Physical-reader checks of stars, navigation and
tall cover layout remain outstanding; do not infer them from headless tests.

Internal OTA needs no bridge: bootstrap API 1 is unchanged. Rollback retains
settings and reading data; old code may treat the new rating icon choice as its
default heart. The install guide now identifies Storefront 26.10.20 as containing
PR #5078's embedded-root fix; its external-import device test is still pending.
Preserve the separate unpushed design branch and artwork hold.

## 2026-10-22: SimpleUI dialogs and Beta 4 publication preparation

The user explicitly requested merging the remaining SimpleUI upstream changes,
publishing and drafting (not posting) an English reply about tab compatibility.
SimpleUI main advances from `7eb80f9e570e6351c55f501f91e1a29c1442b756` to
`dd541fc2b384af43287474587622ef68a2fb3185` (still 2.7.5), containing
`58e0ce66`'s dialog refactor and `dd541fc2`'s active-tab frame fit. Bookshelf
stays at `065f25c0` (5.5.5 + PR #544); no fresh Bookshelf import is implied.

Import `732714d6` is an unsquashed subtree merge on
`maintenance/simpleui-dialogs-beta4-20261022`. Nine file conflicts were resolved
individually. New window-step registration keeps navigation-generation guards,
destination-safe displaced-screen handover, ProgressSync and owned menu hooks.
The new soft-park promotion replaces the unused old warm helper and retains
immediate refresh. Window hooks deactivate rather than overwrite third-party
wrappers during teardown. New ActionSheet icon choices retain all OrbitUI icon
sources and both call signatures. Book opening retains bridge preparation;
the Home helper export and extra-row refresh callbacks remain compatible.
Metadata ignore flags coexist with the bounded cache, invalidation and
progress-only/prefetched fast paths; non-Kobo paths avoid provider lookups.
Chinese single-plural translations remain valid.

Separate adaptation work retains the native file-browser book action sheet
(including file operations) while keeping OrbitUI's detail panel on Home.
The panel consumes upstream's navigation-row registry when the old explicit
row-id option is absent. Nine new canonical modules bring the map to 327.
SimpleUI's upstream LICENSE now contains GPL-3.0; the original MIT copyright
and permission notice remains in `LICENSE-MIT-ORIGINAL.txt`. `sources.json`
distinguishes original import licensing from the current component license.

Reviewed C01-C11, especially C02/C05 navigation, C03 book opening, C04 caches,
C06 plugin wrappers and C07 grid/settings. No upstream feature is deliberately
deferred. Tabbed Grid already existed before this merge; only its frame fit
changes here. No bootstrap/API, artwork, settings reset or reading-data migration.

Release gate: sequential full Lua/LuaJIT suites, translations, clean-commit
package audit, outgoing secret/held-artwork checks, native OTA from public
Beta 3 with restart/rollback, both CI refs and exact draft/public bytes.
Evidence: `test-results/beta4-20261022/`. Added tests cover window ordering,
error propagation, later wrappers/stale owners, scheduled navigation, store
memoization, optional virtual paths, file-browser/Home routing, ignored metadata
and whitespace outside the active Tabbed Grid frame. Existing icon and book
panel tests now exercise the new API rather than discard prior assertions.

Full sequential runs passed: 832/833 OrbitUI cases in 67 files under
Lua/LuaJIT, 410 Bookshelf suites and all 13 SimpleUI test files. All 115 Python
tests passed with four unchanged external-source skips. The two native SQLite
suite skips and existing font/parity limitations remain unchanged. All 43
translation catalogues, 327 module paths and 914 LuaJIT syntax checks passed.
Local native archive/SHA OTA from Beta 3 passed upgrade, restart, code rollback,
truncated-download recovery and the external-runtime snapshot path. Package and
outgoing-history audits found no held artwork; Gitleaks found no secrets in
the outgoing commits. Final CI/draft/public verification remains a release gate.

Publication is approved as a prerelease, not physical-device acceptance.
Dialogs, touch/keyboard navigation, suspend/resume and third-party plugin
interactions still need a physical-reader smoke test. Internal OTA requires
no bridge; code rollback retains settings and reading data. Preserve the
unpublished alternate-design branch and the held-artwork exclusion.

## 2026-10-23: Reviewed SimpleUI 3.0 release-ZIP import (not published)

User requested an upstream merge for both components, then explicitly approved
using SimpleUI's official 3.0 release ZIP after the Git/asset discrepancy was
demonstrated. Bookshelf `master` remains
`065f25c06d9a8e0607f29cbe632f4b3d44a8bd37` with zero incoming commits.
SimpleUI `main` and tag `3.0.0` both remain
`dd541fc2b384af43287474587622ef68a2fb3185`, already integrated in Beta 4;
the ZIP contains 93 changed and 142 added paths relative to that Git tree,
and omits 10 Git paths. This is an approved source-import exception, not a
claim that the missing upstream commits have been published.

Artifact: `simpleui.koplugin.zip` from the official `3.0.0` release,
published `2026-10-23T19:19:21Z`, GitHub asset `670136743`, 2,625,011 bytes.
Downloaded SHA-256, also matching GitHub's asset digest:
`033f19775610faca6b9cf2d0f92802fdd0fbfad9ebcdda881a1910884cafcf87`.
Source URL:
https://github.com/doctorhetfield-cmd/simpleui.koplugin/releases/download/3.0.0/simpleui.koplugin.zip

Local source snapshot `3cb364313ee8b2b17f860f67ef330cd6c2f5370b` is parented
to the real published Git baseline. Every runtime asset matches the ZIP;
`fonts/.DS_Store` is excluded. Git-only development documentation is retained,
while the four omitted runtime paths are removed in the source snapshot.
Unsquashed subtree merge `a5d9e76a` imports that snapshot on
`maintenance/simpleui-3-zip-20261023`. Existing context documentation is a
separate preceding commit, `78ac30e9`. Adaptation commit `9248fe71` records the
source manifest, regressions and compatibility work separately.

`sources.json.release_snapshot` records the exact artifact and local source
commit; SimpleUI's `upstream_commit`, original fork provenance and tracked
branch remain unchanged. The watcher validates and reports the snapshot apart
from Git ancestry counts. `UPSTREAM.md` explains how to reconcile it when the
matching Git history arrives. No older fork was modified and no upstream
commit was fabricated or falsely marked integrated.

Incoming features include detailed statistics and charts, live Bento preview
and quick adjustments, accent/secondary colours, bundled Inter/Geist fonts,
Tiny Critter, label/cover-element controls, and new dialogs/native-widget
bridges. The snapshot contains GPL-3.0 code and both fonts' OFL notices.
The original MIT notice stays retained. All new runtime modules and assets are
included; 37 new canonical paths bring the module map to 364.

Reviewed C01-C11. Resolutions and adaptations:

- C02/C03/C05/C06: retain navigation-generation/displacement guards, real book
  opening, the Android progress-jump bridge, BookOrbit Want to Read and external
  patch ownership. New native input and night-mode hooks become inert under
  later third-party wrappers when their last owner tears down. Lua 5.1 helpers
  preserve nil varargs and results; no global table/require/gettext replacement.
- C04: preserve complete/partial statistics cache rules and ledger reconciliation.
  New session/chart/year failures remain retryable, including a nil aggregate
  result, instead of persisting a day's zeros. New data work stays on demand.
- C06/C07/C10: old positional icon-picker signatures coexist with the new options
  and flow pages. Extra Material/Solar/Tabler pickers retain selection, cancel,
  handle replacement and per-icon weight choices. The old Reading Stats path
  forwards to the new module, giving both names one instance. Section labels
  are fresh, normally freed widgets with scoped scales and stable repaint
  signatures; hidden labels can be restored. Chrome refresh targets real content.
- C07/C08: retain exact legacy Bento percentages, stacked columns and independent
  top margins. An explicit width/movement edit opts only that screen into the
  new fixed-span row model; new rows remain top-aligned. Layout drafts and saved
  tables stay separate. Keep the 96dp navbar, transparent control/cover/module
  defaults, detailed Currently Reading defaults and explicit UI font selection.
  v12/v13 badge/folder/caption migrations copy into unset new keys, retain all
  legacy keys for code rollback, honor embedding deferral and retry failures.
- C08/C09/C11: root bootstrap/API 1, VERSION, Bookshelf, existing artwork/add-ons,
  ornament ownership and reading-data paths stay unchanged. About identifies
  the integrated component versions. The new fonts/critter asset directories
  participate in package inventory checks. No publication or OTA change.

Both full sequential Lua/LuaJIT gates and all 43 translation catalogues passed.
Supplemental root runs passed 841/842 cases in 68 files under Lua/LuaJIT. After
the final missing-aggregate regression was added, the complete nine-case
`test_simpleui3` suite passed separately under both runtimes. Python: 117 tests
per full run, with four existing external-source skips. Both runtimes passed
410 Bookshelf suites (zero failures, two environment skips); all 13 original
SimpleUI test files passed. All 364 module paths and 952 LuaJIT syntax files
passed.

Clean committed candidate `9248fe71` packaged successfully: 1,969 inventoried
runtime files plus the manifest (2,034 ZIP entries including directories),
SHA-256 `f99a6889e01a70b8805aeba8a4074c7d00ec3d3e5e7249ee7411b232cd50992e`.
Every packaged file matched its inventory size/hash and `.DS_Store` was absent.
The actual public Beta 3 installer passed native libarchive extraction and
SHA verification, missing-module rejection, activation/restart, code rollback,
truncated-download recovery and the full external-runtime snapshot path with
persistent rollback. These are temporary headless installations, not reader UI
tests or publication. The final documentation-only verification commit is
repackaged separately; its checksum stays with the local artifact/evidence.

A fresh read-only collector at 20:59 UTC reported zero missing Git commits for
both components and explicitly displayed the additional reviewed 3.0 ZIP
snapshot. The official asset digest remained unchanged. No issue was published
or updated by the local collector. The temporary source checkout was removed;
`imports/simpleui-3.0.0-release-zip` retains the source commit, and the exact ZIP
is preserved in the local evidence directory.
The original 13 SimpleUI test files remain enabled, with native fixtures adapted
to the new APIs rather than discarded assertions. Python includes two additional
monitor/provenance tests. The existing four external-source audits and two
Bookshelf KOReader-SQLite environment skips remain; no new exceptions.

Evidence: `test-results/upstream-simpleui3-20261023/`, including the frozen ZIP,
full logs and final package checks. `docs/TESTING.md` records outstanding Bigme
layout/editor, typography, colour/night mode, charts, Critter, dialog/keyboard,
reader return and external-plugin checks. Physical-device acceptance is not
claimed. VERSION stays `0.1.0-beta.4`; a local validation ZIP must never replace
the published Beta 4 asset. Publication, version/tag and OTA require a separate
user request. Preserve the held-artwork exclusion and alternate design branch.

## 2026-10-23: Beta 5 publication request

After the completed SimpleUI 3.0 import and disclosure of the remaining Bigme
tests, the user explicitly requested "Pusha och publicera". Prepare a new
`0.1.0-beta.5` prerelease; never replace Beta 4's assets. This continues the
previously approved public beta line and does not claim new physical-device
acceptance. Preserve the device checklist, old layouts/settings, stable
bootstrap/API 1, Bookshelf, artwork and held-bitmap exclusion.

Only VERSION and release documentation change in this preparation. Release
gates: both full runtimes/translations, clean-commit inventory and all outgoing
Git-object/secret audits, actual public Beta 4 native upgrade/restart/rollback,
main/tag CI, exact draft/public bytes and anonymous live OTA. Evidence belongs
in `test-results/beta5-20261023/`; publication outcomes are recorded separately
after verification. The raw source snapshot remains an unsquashed import;
unrelated alternate-design/held-artwork branches must not be pushed.

### Beta 5 publication verification

Published `v0.1.0-beta.5` from clean commit
`a19a96abce51e46da7175aab829cea6239bee127` at `2026-10-23T21:26:16Z`,
as a prerelease, not a stable release. Main and the annotated tag were pushed
explicitly and atomically; unrelated branches were not pushed. Public release:
https://github.com/komadorirobin/orbitui.koplugin/releases/tag/v0.1.0-beta.5

Both complete sequential Lua/LuaJIT runs passed: all 68 OrbitUI test files,
117 Python tests per run (four existing external-source skips), 410 Bookshelf
suites per run (zero failures, two environment skips), and all 13 original
SimpleUI files. All 43 translation catalogues, 364 module paths and 952 LuaJIT
syntax files passed. No new skip or failure allowance was introduced.

The sealed ZIP contains 1,970 inventoried files plus its manifest, 2,035 entries
including directories, 8,793,504 compressed bytes and 27,137,935 expanded bytes.
SHA-256: `ff36fa56485f725f78cae11ea4023edb95fda3362e90b4f4e05641db03aa9146`.
Every file's inventory size/hash and committed source bytes matched. The public
Beta 4 base matched its GitHub digest. Bootstrap/API, Bookshelf and existing
artwork are byte-identical; only three obsolete SimpleUI SVGs are removed.
All 334 outgoing blobs, including the raw source snapshot's ancestry, were
hashed and excluded the held bitmap. Gitleaks found no outgoing secrets.

Main CI `40026326806` and tag CI `40026326592` both passed their Lua/LuaJIT
jobs; monitoring-only upstream watch `40026326440` also passed. Downloaded
authenticated draft and anonymous public assets exactly matched the sealed ZIP
and checksum, including GitHub's sizes/digests and the target commit.

Native macOS OTA from the actual public Beta 4 passed full archive/SHA checks,
missing-module rejection, activation/restart, code rollback, truncated download
recovery and external-root snapshot/restart/persistent rollback. The first local
live attempt lacked `cjson`, before any discovery/download. A fresh isolated
Debian test with the required native dependencies then passed anonymous GitHub
discovery and real LuaSocket/LuaSec HTTPS download of the published Beta 5 bytes,
followed by all the same upgrade/rollback checks. Its temporary container was
removed; Docker was returned to its initially stopped state. No reader install
was touched. Evidence: `test-results/beta5-20261023/`, particularly
`audit-{local,draft,public}.json`, `ci*.log`, `native-ota-local.log` and
`native-ota-live-linux.log`. The earlier failed environment-only live attempt is
retained separately in `native-ota-live.log`.

Physical Bigme acceptance remains open as documented. This verification-only
documentation follow-up does not replace or regenerate published release bytes.

## 2026-10-25: Reviewed Bookshelf 6.0 and SimpleUI Git reconciliation (unpublished)

User explicitly requested another upstream merge, not publication. Start from
clean public main `254a1182` on `maintenance/upstream-20261025`. Bookshelf master
advances from `065f25c06d9a8e0607f29cbe632f4b3d44a8bd37` to
`fc1103a3de9fd19eea89a53c5f1f1b0e8175682a`: 209 missing commits, including
6.0.0 (`3411d901`) and its follow-ups, net 215 changed paths. SimpleUI main
advances from `dd541fc2b384af43287474587622ef68a2fb3185` to
`40b301f0f5e4466021d00b4e47ac8c09bb65ac8c`: 18 missing commits.

SimpleUI's newly published Git history contains the approved 3.0 ZIP runtime.
Its net difference from source snapshot `3cb36431` is only 25 paths. A standard
unsquashed subtree merge retains actual upstream ancestry; content reconciliation
uses that exact reviewed ZIP snapshot as the three-way baseline, preserving
all local adaptations and all 13 original test files. Two remaining content
conflicts combine the refreshed upstream README with fork information and the
new exposed-screen ghosting refresh with navigation-generation guards. Retire
the active `release_snapshot` manifest field only now; its digest, asset ID,
snapshot and original approval remain in the October 23 log/history. Import
commit: `b9dfc849`. No Git commit is fabricated or relabelled.

Bookshelf import `48438837` resolves nine file conflicts individually, retaining
profile scope in the new shelf-visible `findGroup` option, optional host binding
controls beside card-plank settings, dock/footer geometry and top-panel gesture
exclusions, above-cover labels during in-place lift, the series-box hooks,
aspect-preserving sticker fitting and scratch ownership. Repository helpers stay
scoped/on existing module tables to fit LuaJIT's 200-local limit. Both imports
are separate from the following OrbitUI adaptation/regression/documentation work.

Reviewed C01-C11. Incoming Bookshelf features: grid-editable top/fullscreen
micro-modules and module packs, Shelf/Ornament modules among books, per-card and
panel colours, Highlights, Pin here, shelf copy/move, optional single-group
display, own menu icon, and persistent cover/progress/ornament/wallpaper/plank
caches. SimpleUI adds the shared daily-history ledger, retry-sensitive Insights/
Streak/Heatmap changes, transparent-bar/exposed-screen fixes, translations and
Critter dialogue. No upstream feature is deliberately omitted.

Adaptations preserve current OrbitUI behavior:

- C02/C03/C05/C10: retain generation guards, normal ReaderUI opening, profiles,
  shared panels/search/Home shelves, BookOrbit/KOSync bridge and one intended
  external progress writer. Exposed-screen refresh never reopens a stale route.
- C04/C07: native aspect-true sticker buffers survive widget rebuilds, bounded
  to 12 and freed on eviction/explicit cover-cache reset. Never scale the fitted
  cover again or cache text overlays. Unknown custom-file stamps bypass custom
  caching; missing custom images fall back/retry. Above-cover labels, natural
  member widths, binding/title/MAL seams and bare-module shadows stay intact.
- C06: underlay show/close and per-window paint wrappers preserve nil results
  and errors under Lua 5.1, release only their own owner and leave later plugin
  wrappers in place with retired inner wrappers inert. Failed wallpaper eraser
  allocations free their scratch before retry.
- C07/C08/C11: hosted grid migration retains old size/page fields; Lua/SQLite
  deck migration keeps the main-file rollback snapshot and auxiliary copy.
  Failed commits preserve source/memo and roll back. Existing flat/native paths,
  settings, links, ornaments and reading data stay put. Standalone migration
  defaults are unchanged when host flags are absent.
- C04: missing/busy ledger/page aggregates cannot seal zeros; failed statements
  close, malformed persisted rows rebuild, and full statistics invalidation
  discards stale historical prefixes. Insights preserves both year-range values
  and retries failed year/page queries without caching a zero result.

Both full sequential Lua/LuaJIT runs passed, with 478 Bookshelf suites (zero
failures), 117 Python tests (four existing external source-cache skips), all
original SimpleUI tests, 383 module paths and 1,041 LuaJIT syntax files. All 43
translation catalogues pass. Targeted follow-ups cover the final grid-rollback
and bounded-sticker cases under both interpreters. Test fixtures were updated
for new helper names and cache ownership without dropping original assertions.

The normal Bookshelf runner now excludes three native SQLite suites (the new
deck suite plus the prior facts/OPDS suites). Supplemental LuaJIT runs execute
all three against real macOS SQLite with unmodified pinned KOReader LJSQLite3:
7 deck, 16 facts and 100 OPDS cases pass, including failed transactions and
rollback-copy retention. A real-SQLite SimpleUI ledger check passes daily/year
totals, distinct pages, active days and historical edits after invalidation.
The new failure/retry tests also run with both plain Lua and LuaJIT; underlay
ownership/nil-result tests pass under both. No new failure exception is added.

Clean-commit packaging, complete inventory/held-artwork/history/secret audit and
native archive/SHA smoke remain final gates, recorded in the verification entry.
Evidence: `test-results/upstream-20261025/` (including exact upstream patches,
merge/reconciliation logs, test logs and pinned native-test reference hashes).
Physical Bigme module migration/editor/rotation, pinned/bound ornaments, colours,
Highlights/shared panels, menus/sleep, statistics and external-plugin checks
remain open in `TESTING.md`. VERSION stays `0.1.0-beta.5`; no push/tag/release/OTA
publication is authorized. Never replace the published Beta 5 ZIP. Preserve the
held-artwork exclusion and unrelated alternate-design branch.

### October 25 final verification

Adaptation candidate `3a33fee6ec6b806157caa622038ab9ab1a35c265` passed both
complete sequential gates again after all runtime/test changes: all 69 root
Lua files under Lua and LuaJIT, 117 Python tests per run (four unchanged external
source-cache skips), 478 Bookshelf suites per run (zero failures; three native
SQLite suites separately passed as described above), all 13 original SimpleUI
files, 383 module paths, 1,041 syntax files, and all 43 translation catalogues.
The nine new merge tests, 49 series-box cases and 11 underlay cases are included
in these final runs. Logs: `lua-final.log`, `luajit-final.log` and
`translations-final.log` in the evidence directory. A full native archive/SHA
smoke from the real public Beta 4 ZIP passed all inventory checks, missing-module
rejection, activation/restart, code rollback, truncated-download recovery, and
the external snapshot/restart/persistent-rollback path (`native-ota.log`). No
installed reader was touched. Keeping the old VERSION means this tests packaging
and installer compatibility, not offering a new update to a Beta 5 reader.

Candidate package: 1,990 inventoried files plus manifest, 2,056 ZIP entries,
8,996,740 compressed bytes and 27,840,709 expanded bytes. SHA-256:
`28c122d53fa6c6d973cdb36ace535ee34dd38720d0794854e51a361ea5d7079f`.
Every file matched its committed source and inventory size/hash. There are 20
additive runtime paths and no removed paths relative to the byte-verified public
Beta 5 ZIP. Root bootstrap/API 1, VERSION, existing artwork and fonts are
unchanged. Full imported ancestry, including the former ZIP source and original
forks, is retained. All 864 outgoing blobs were hashed and exclude the held
bitmap; Gitleaks found no secrets in the outgoing commits.

The local read-only collector at 12:30 UTC reported zero missing commits and
current pins for both components, without the reconciled snapshot warning. It
did not update the GitHub issue. The final documentation-only verification commit
is packaged/audited separately; runtime/tool/test bytes remain the candidate's.
No push, public CI run, version/tag, release, OTA publication or physical-reader
acceptance. A future publication needs a new version and OTA from public Beta 5;
never replace Beta 5's existing files. The archive is close to API 1's 2,000-file
limit: only nine slots remain, before adding future release notes/assets.

## 2026-10-25: OrbitUI 0.1.0-beta.6 release preparation and push policy

The user explicitly requested "Pusha och publicera" after the local merge and
disclosure of the remaining Bigme checks. Publish a new Beta 6 prerelease, never
replace Beta 5's assets or infer new physical acceptance. In the same request,
the user gave standing authorization to push each future requested merge after
verification/audits; new releases continue to require a separate explicit request.
`AGENTS.md` and `UPSTREAM.md` retain this distinction and the personalized Swedish
merge-summary preference. Scheduled monitoring still cannot merge or publish.

This release contains the exact already-reviewed Bookshelf `fc1103a3` and
SimpleUI `40b301f0` imports/adaptations above; no additional upstream update.
Only VERSION and release/workflow documentation change. Bootstrap/API 1,
runtime/tool/test bytes, existing assets/fonts, source pins and integration
contracts C01-C11 are unchanged. The new release note uses one more installed
file slot; respect the installed API 1 2,000-file ceiling.

Required final gates: complete sequential Lua/LuaJIT runs and translations,
clean-commit package with exact inventory/source hashes, all outgoing objects
checked for held artwork and secrets, actual public Beta 5 native installer
upgrade/restart/rollback/external snapshots, exact downloaded draft/public bytes,
anonymous API/asset/channel selection and main/tag CI. Evidence belongs in
`test-results/beta6-20261025/`. New Bigme module migration/editor/rotation,
pinning/bound ornaments, series labels/bindings, Highlights, colours/underlay,
statistics and BookOrbit/MAL/Patch Manager checks remain outstanding. Publication
results are appended only after the gates actually complete.

### Beta 6 publication verification

Published `v0.1.0-beta.6` at exact candidate
`7e573fd90a0ed6b352607568e9c3008655c31bdf` on 2026-10-25 at 17:52 UTC, as a
prerelease. `main` was fast-forwarded to the reviewed maintenance candidate and
pushed with only the exact new OrbitUI tag; unrelated local branches and all
earlier releases/assets are retained unchanged. The old standalone forks were
not modified. Final verification documentation is a separate follow-up commit,
not a replacement ZIP for the release tag.

Both full sequential local runs passed: 117 Python tests per run (four existing
external source-cache skips), all 69 root Lua test files, 478 Bookshelf suites
(zero failures; three native SQLite exclusions), all 13 original SimpleUI files,
383 module-map paths, 1,041 LuaJIT syntax files and all 43 translations.
Supplemental real SQLite runs passed 7 deck, 16 facts, 100 OPDS cases and the
SimpleUI ledger checks. Runtime/tool/test bytes remain those of `3a33fee6`;
only the root VERSION and documentation changed for release preparation.

Clean-commit ZIP: 1,991 inventoried files plus manifest, 2,057 entries,
9,001,302 compressed bytes, 27,852,531 expanded bytes. SHA-256:
`abf753248e490d742f03240b19ed4d01e0cb0b60aefe945c6f47fd61f8b01c8b`.
Every file matches committed source and manifest size/hash; all 21 added paths
are additive relative to public Beta 5, with no removed runtime paths. Stable
bootstrap/API 1 and existing artwork/fonts are unchanged. All 876 outgoing blobs
exclude the held bitmap; Gitleaks found no secrets in 188 outgoing commits.
There are only eight installed file slots left under the existing 2,000 limit.

Draft and anonymous public API/download checks verified both exact uploaded
assets, their GitHub digests/sizes and equality with the tested local build.
The actual public Beta 5 installer offered Beta 6 and passed native SHA/libarchive
inventory verification, missing-module rejection, activation/restart, code
rollback, truncated-download recovery and external runtime snapshots/restart/
persistent rollback. Local macOS/Linux and anonymous public-byte Linux runs
passed; the live run used real LuaSocket/LuaSec TLS for release discovery and
downloads. No installed KOReader or user settings were touched.

GitHub checks succeeded for [main run 40218238089](https://github.com/komadorirobin/orbitui.koplugin/actions/runs/40218238089)
and [tag run 40218233505](https://github.com/komadorirobin/orbitui.koplugin/actions/runs/40218233505),
both at `7e573fd9`; upstream watch `40218238155` also passed. Evidence:
`test-results/beta6-20261025/` (`audit-local/draft/public.json`, native OTA logs,
Lua/LuaJIT/translation/SQLite logs, Gitleaks and downloaded draft/public assets).
The focused Bigme module/editor/rotation, pinning/bound ornaments, Highlights,
colours/underlay, statistics and external-plugin checks remain open. Headless
tests and the explicit publication request are not new physical acceptance.

## 2026-10-25: Beta 7 first-run Home fix and release preparation

The user reported a fresh Android Beta 5 installation where Home was unavailable
or KOReader crashed, persisting after a KOReader update and enabling Cover
browser. The supplied logs contain a native destroyed-mutex abort from a process
preceding the logged restart, not a matching Lua traceback. Do not claim that
this identifies or resolves the native crash. Raw device logs are not committed.
The user explicitly requested implementing the proposed fix/diagnostics and
publishing a new release immediately, after the remaining uncertainty was stated.

Confirmed independently in Beta 5/Beta 6: the built-in Home post-open hook uses
`logger.info` without importing logger, only when onboarding is absent/false.
The first-run regression fails on the previous code with a nil-global error;
configured installations skip it. Import logger explicitly. Keep the real Home
facade's shared engine identity, callbacks, host-owned onboarding and optional
cached BookOrbit refresh, rather than rewriting user flags or layouts.

The existing screen-nav module now owns Home load diagnostics and guarded open.
Home action, boot, resume, reader return and reopen use the reporting loader;
full tracebacks are logged and the real first error is shown persistently.
Only newly failed non-table entries for the two owned Home/engine modules are
restored to their previously absent values. LuaJIT's real require sentinel can
be numeric; test real require failures, not only mocked userdata. Never purge
valid tables, pre-existing state or third-party modules. Partial Home cleanup
sets intentional-close before closing, does not erase a later replacement, and
reports even if cleanup/notification fails. Closing the error message cannot
schedule an automatic Home retry. Existing navigation-generation guards remain.

Contracts C01/C02/C06/C07/C08 are preserved; no settings, links, reading data,
libraries, artwork, fonts, bootstrap/API 1 or upstream pins change. No upstream
merge is included. Four existing component files change, plus one excluded test
file; no runtime module path is added. Beta 7 uses a new version/tag/asset, never
replacement bytes for Beta 5/Beta 6. The release note consumes one additional
installed file slot under the existing API 1 limit (seven remain).

All 14 targeted cases pass under Lua/LuaJIT: fresh and configured onboarding,
actual factory/facade and action, optional host setup, callback/table identity,
load/construct/show/hook errors, bounded readable notifications/full traces,
first-cause retention, real retry sentinel cleanup and owner-safe partial close.
Final gates: both full suites, translations, tests against extracted sealed
payload, source/inventory/artwork/history/secret audits, native upgrade/rollback
from actual public Beta 5 and Beta 6, exact downloaded draft/public bytes and
main/tag CI. Evidence: `test-results/beta7-20261025/`. Physical Go Color 7/Bigme
Home and native-crash acceptance remain open. Publication results follow only
after verification actually completes.

### Beta 7 publication verification

Published `v0.1.0-beta.7` at candidate
`31f287e1e6b291d95669b0d466b281e96c365bf3` on 2026-10-25 at 18:34 UTC as a
prerelease. Runtime/test fix is `42021c5e`, release preparation `31f287e1`;
main was fast-forwarded and only the exact new OrbitUI tag pushed. No upstream
pin or old fork changed; Beta 5/Beta 6 tags and assets remain immutable.

Both complete sequential local suites pass: 117 Python tests per run (four
unchanged external-source skips), all 70 root Lua files, all 14 new Home cases,
478 Bookshelf suites (zero failures/three normal native SQLite exclusions), all
13 original SimpleUI test files, 383 module-map paths, 1,042 LuaJIT syntax files,
and 43 translations with zero failures. Native SQLite supplements remain the
unchanged database code's Beta 6 results, not newly repeated Beta 7 runs.
The new first test fails on the prior code with missing global logger; all 14
pass on extracted sealed release bytes under both Lua and LuaJIT.

Package: 1,992 inventoried files plus manifest (seven API 1 slots remain),
2,058 ZIP entries, 9,007,880 compressed bytes and 27,869,078 expanded bytes.
SHA-256 `b463ad3a416f21910a6f7ec69ea66ad6a515ba6108cd77c37a560d70797d5775`.
Every file matches source and manifest size/hash; the only new path is the
Beta 7 release note and no old path is removed. Only the four documented
SimpleUI runtime files change; Bookshelf, assets/fonts, module map, source pins
and stable bootstrap/API 1 are unchanged. All 12 outgoing blobs exclude the
held bitmap; Gitleaks found no leaks in the two outgoing commits.

Draft and anonymous public API/download audits verify both exact assets and
their GitHub digests/sizes against the local build. Actual public Beta 5 and
Beta 6 installers each passed local Linux and live anonymous LuaSocket/LuaSec
discovery of Beta 7, complete native SHA/libarchive inventory checks, rejected
missing modules, activation/restart, code rollback, truncated-download recovery,
and external runtime snapshots/restart/persistent rollback. No installed reader
or live user settings were touched.

CI succeeded for [main run 40221675093](https://github.com/komadorirobin/orbitui.koplugin/actions/runs/40221675093)
and [tag run 40221674987](https://github.com/komadorirobin/orbitui.koplugin/actions/runs/40221674987),
both at `31f287e1`. Evidence: `test-results/beta7-20261025/` (before/after and
packaged Home tests, full suite/translation logs, local/live OTA logs for both
bases, exact draft/public downloads, audits and CI logs). Verification and the
new error-path contract note are documentation-only follow-ups; do not rebuild
or replace the published assets. No claim that the reported native Android
mutex abort is fixed. Physical Home retesting remains required on the affected
Go Color 7; broader Bigme/device acceptance remains open.

## 2026-10-25: Beta 8 screen-engine import fix and release preparation

The user supplied a photo from the affected reader showing
`sui_screen_engine.lua:288: attempt to index global 'Blitbuffer' (a nil value)`.
The displayed slot prefix matches the published Beta 7 ZIP. Read-only source
inspection confirmed the engine initializes a colour at module load and later
uses COLOR_WHITE without importing `ffi/blitbuffer`; Beta 5 also has this defect.
After explaining the test gap and asking to fix/publish Beta 8, the user said
"Ja". This explicitly approves this new hotfix release, not an upstream merge
or any data reset. Physical acceptance is still outstanding and disclosed.

Runtime commit `8641271c` adds exactly one local import to the engine. The new
three-case `test_home_module_load.lua` executes the entire engine, Home facade
and navigation module in isolated environments without ambient Blitbuffer/logger.
The first case fails with the exact photographed error under Lua and LuaJIT
before the import and passes afterward. Home fresh/existing settings, cached
state/callbacks, exports/shared identity and Custom Screen separation are covered.
Native widget construction/rendering and surrounding services remain stubbed.
Beta 7's 14-case extracted-open suite is retained; it did not cover module-level
initialization, which is why that suite missed this defect.

Relevant contracts: C02 navigation, C06 module compatibility, C07/C08 preserved
preferences/data and C09 explicit publication. No contract is relaxed. No
upstream import or pin change, no module-map path change, no font/artwork,
bootstrap/API, library, migration or external-provider change. Existing public
assets/tags remain immutable. The versioned candidate adds only its new release
note to the installed inventory (expected 1,993 files plus manifest, six slots
below API 1's 2,000-file limit). Preserve all existing assets/licenses.

Required gates: both complete Lua/LuaJIT suites, translations, packaged-byte
Home regressions, clean-commit inventory/source equivalence, outgoing held-artwork
and secret audits, actual public Beta 5/Beta 7 native installers against local
and public bytes, draft/public digest checks and main/tag CI. Evidence:
`test-results/beta8-20261025/`. The one-line change fixes the reproduced Lua
load error, not a demonstrated cause of the earlier native Android mutex abort.
Affected Go Color 7 Home retesting and the wider Bigme checklist remain open.

### Beta 8 publication verification

Published `v0.1.0-beta.8` at candidate
`50edce78b4691fc6b14db975c207e98ccdf26958` on
2026-10-25 at 19:00:36 UTC as a prerelease. Both complete local Lua/LuaJIT runs
and all 43 translation checks passed. Each full run covers 117 Python tests
(four unchanged source-cache skips), 71 root Lua test files, 478 Bookshelf
suites (zero failed, three normal native-SQLite exclusions) and all 13 original
SimpleUI test files. Module map 383; LuaJIT syntax 1,043. Beta 6's supplemental
database tests remain the latest; no database code changes in this import-only fix.

The three new whole-module cases fail with the exact line-288 error before the
import and pass afterward in both interpreters. Both these and the existing 14
first-run/error/retry cases also pass against extracted sealed ZIP bytes.
Additional Luacheck inspection of the complete engine, Home and navigation
reports no undeclared globals after explicitly allowing KOReader's intentional
G_reader_settings/G_defaults host globals. Native construction/rendering remains
stubbed; no physical Home or native Android abort acceptance is inferred.

The clean-commit ZIP has 1,993 inventoried files plus manifest (2,059 ZIP entries,
27,881,470 expanded bytes). Every inventory size/hash matches candidate Git.
Only the new Beta 8 release note is added; no Beta 7 path is removed. The engine
diff is exactly one local import; bootstrap/API 1, module map, source pins,
Bookshelf, fonts, artwork, settings/migrations and external integrations remain
unchanged. Six installed API 1 file slots remain. All nine outgoing blobs were
hashed for the held bitmap; absent. Gitleaks scanned two commits: no leaks.

The actual public Beta 5 and Beta 7 native installers each pass local and
anonymous public-byte Linux/LuaSec runs: real TLS release discovery, complete
native SHA/libarchive inventory verification, missing-runtime rejection,
activation/restart/code rollback, truncated-download recovery, complete external
snapshot/native verification, adoption restart and persistent rollback. Each
uses an isolated temporary installation, not a user's reader. Docker was started
only for this validation; its task-owned container is removed and the previously
stopped desktop runtime restored after verification.

Main/tag CI runs `40223707342` and `40223707268` passed for the exact candidate.
Existing Node action runtime and ubuntu-latest migration notices are warnings,
not test failures. Draft and anonymous public ZIP/checksum downloads match the
sealed local build byte for byte, including GitHub's asset digests. ZIP SHA-256:
`ebd0271530e30cb2173ca9e87c974351321b60b7c314ffc38179e3f111b82bca`;
9,012,570 bytes. Previous tags/assets were not changed. All evidence is under
`test-results/beta8-20261025/`. Follow-up verification/contract documentation
does not rebuild or replace the immutable published release. Physical retesting
on the affected Go Color 7 and the wider Bigme acceptance checklist remain open.

## 2026-10-25: Bookshelf navigation and profile setup (local, unpublished)

The user confirms Home works after Beta 8, then reports that a navbar custom
action bound to `open_bookshelf_prose` works on Bigme but only changes the
indicator on a fresh Boox. The code checks `Profiles.get("prose")` and returns
false silently when absent/disabled. Fresh OrbitUI deliberately seeds only the
reader's own home-based section, not Bigme's old prose/comics folders. A section
named Prose has a generated stable ID, not automatically the old `prose` ID.
The old SimpleUI Library default is the file browser, not Bookshelf.

The user explicitly requests Bookshelf as a removable default navbar item, a
simple way to open it without a profile and easy profile/chip targeting. This
authorizes the local implementation, not a release, new upstream import or
device-data rewrite. Branch: `fix/bookshelf-navigation-20261025`; VERSION stays
Beta 8 and published assets/tags remain unchanged. No push/publication was asked
for this feature. The user received the root cause and preservation/default plan.

Host-owned changes only: wrap config defaults/catalogue without touching saved
bars, register generic `orbitui_bookshelf`, distinguish File browser, use the
existing native opener for no fixed profile and the deferred shelf coordinator
for an explicit profile, preserve profile/legacy IDs, and retain specific-tab
indicator priority over the generic button. Fix the old nil==nil tab resolution
ambiguity exposed by an unscoped Bookshelf view. Generic long-press opens the
new shared Bookshelf navigation menu, also accessible from the settings hub.
Saved target uses additive `orbitui_bookshelf_profile`; absent means no forced
profile, not resetting the native last view.

The section editor now offers Add to navigation bar / Use for Bookshelf button,
and the navigation menu exposes destination and Profiles and chips. A full bar
requires the user to choose a replacement; cancellation changes no slots.
Existing bars and explicit removals remain saved. Missing/disabled legacy profile
handlers show a repair/configuration menu; no fabricated profile, unrelated
fallback or settings/data reset. Swedish labels have English fallbacks. Native
component source, source pins, module map, assets/fonts, bootstrap/API, library
data and external sync owners are unchanged. No new runtime path/file is added.

Contracts C02/C06/C07/C08/C09 are preserved and C02 documents the user's new
default/repair expectations. The 12-case focused suite loads complete config/QA
modules with native services stubbed, actual model/profiles/adapters/bridge and
the real deferred coordinator. It covers the photo's legacy action, profile
selection and chips, saved bars and overrides, full-bar replacement, persistent
removal, disabled/missing targets, scoped indicators, simulated reader parking
and superseded requests. Full Lua/LuaJIT, translation and local-package gates
are required. Evidence: `test-results/bookshelf-navigation-20261025/`.
All physical Boox/Bigme navigation/reader-transition checks remain open; the
earlier user-confirmed Home result is not acceptance of this new feature.

### Local navigation verification

Candidate `2366897f58d50518bdd4ce623c0ebd37bca8a13f` is committed locally.
Both complete test gates passed: 117 Python tests/four unchanged external
source-cache skips per run, 478 Bookshelf suites/zero failures/three normal
native-SQLite exclusions, all 13 original SimpleUI files. Module map 383;
LuaJIT syntax 1,044. After final display-label/test refinements, all 72 root
Lua files pass again under both interpreters. Translations: 43, zero failures.
The final 12 navigation cases also pass under both interpreters against the
extracted sealed package, with `ORBITUI_TEST_ROOT` selecting packaged adapters,
model/config/QA/bridge sources. Includes an empty profile inventory as well as
the default home-based section. This is still not a physical KOReader session.

The clean local validation package contains the same 1,993 inventoried files
plus manifest as public Beta 8; no path was added or removed. Every hash/size
matches the candidate Git source. Runtime changes are limited to six existing
host adapters and owned translations. All embedded component files, source
pins, module map, bootstrap/API 1, assets/fonts and VERSION are unchanged.
Six installed file slots remain. All 15 candidate blobs were checked against
the held bitmap; absent. Gitleaks scanned the feature commit without leaks.
Local ZIP SHA-256:
`10fd487498b313add62e47c719f52b2456a069944c8eb9ebd819bf6f56681735`,
9,020,151 bytes. It is a same-version validation ZIP only, not a public update
or install recommendation. Follow-up package-test support and evidence docs
do not change that candidate runtime. Evidence is retained under
`test-results/bookshelf-navigation-20261025/`.

No merge to main, remote push, version bump, tag, public release, OTA publication
or user-device mutation occurred. Publication needs a new explicit request.

## 2026-10-25: Beta 9 navigation release preparation

After the local implementation/verification and explicit disclosure of remaining
device checks, the assistant asked whether to push and publish this as Beta 9.
The user replied "Ja". This authorizes the audited feature push and new Beta 9
prerelease, not changes to existing public assets or an upstream import. Runtime
feature commit `2366897f` and supplementary tests/docs `35fa08fb` are retained.

Keep C01-C11, existing profile IDs and saved bars/settings/data. No component,
source pin, asset/font, module-map path or bootstrap/API change. The release
only adds one installed note (expected 1,994 inventoried files plus manifest,
five remaining API 1 file slots). Do not remove assets/licenses or raise only
the producer's installer limit. VERSION advances to `0.1.0-beta.9` separately
from the feature commits. README, shared controls, OTA and testing docs identify
the upgrade behavior and the explicit enablement needed for saved bars.

Gates: both complete Lua/LuaJIT suites, translations, packaged navigation and
Home regressions, clean-commit source/inventory/hash equivalence, all outgoing
held-artwork/secret checks, exact draft/public downloads and main/tag CI. Exercise
the real public Beta 8 and Beta 5 native installers against local and anonymous
public bytes, including discovery, verification, restart, rollback, missing-module
and truncated-download rejection and external snapshot/adoption/rollback.
Evidence: `test-results/beta9-20261025/`. All new Boox/Bigme navigation, touch,
rotation, parked-reader and dock-indicator device checks remain outstanding.
The earlier user-confirmed Beta 8 Home result is retained, not generalized to
new-flow acceptance or a diagnosis of the native Android mutex abort.

Pre-tag documentation refinement: older immutable releases cannot recognize
`orbitui_bookshelf` and their existing unknown-action pruning can remove that
new button after rollback. Release/OTA notes disclose that an older saved-profile
action may need to be reselected, and recommend backing up navigation choices.
No old public code/assets are changed. This is not a reading-data rollback.

### Beta 9 publication verification

Published `v0.1.0-beta.9` at candidate
`a4bb9acbab883b8510924de19a67f6414ed3df32` on
2026-10-25 at 19:49:26 UTC as a prerelease after the explicit user approval.
Both complete local Lua/LuaJIT gates passed: 117 Python tests/four unchanged
source-cache skips per run, 72 root Lua files, 478 Bookshelf suites/zero failures/
three normal native-SQLite exclusions, all 13 original SimpleUI files. Module
map 383; LuaJIT syntax 1,044; translations 43/zero failures. All 12 navigation,
three whole-engine Home-load and 14 first-run/error/retry cases also pass against
the final extracted release ZIP under both interpreters. Luacheck of all seven
changed runtime files reports zero undeclared globals after explicitly allowing
G_reader_settings. No database/component source changed; Beta 6's recorded
SQLite/ledger supplements remain latest, not newly repeated Beta 9 evidence.

The clean candidate ZIP contains 1,994 inventoried files plus manifest, 2,060
entries and 27,919,804 expanded bytes. Every inventory size/hash matches Git.
Only the new release note is added; no Beta 8 path is removed. Runtime changes
are six existing host adapters and owned translations. Components, source pins,
module map, main entry/bootstrap/API 1, artwork/fonts and existing data paths are
unchanged. Five installed file slots remain. All 31 outgoing blobs exclude the
held bitmap; Gitleaks scanned four outgoing commits without leaks.

Actual public Beta 8 and Beta 5 installers each pass local and anonymous
public-byte Linux/LuaSec runs: real TLS release discovery, complete native
SHA/libarchive inventory verification, missing-runtime rejection, activation,
restart/code rollback, truncated-download recovery, full external runtime
snapshot/native verification, adoption restart and persistent rollback. These
are isolated temporary installations, not user devices. The task-owned Docker
container is removed and the previously stopped desktop runtime restored after
validation, provided no unrelated containers were started meanwhile.

Main/tag CI runs `40227604923` and `40227604800` passed for the exact candidate.
Existing Node action runtime and ubuntu-latest migration annotations are warnings,
not failures. Draft and anonymously downloaded public ZIP/checksum assets match
the sealed local build byte for byte and GitHub's asset digests. ZIP SHA-256:
`3a2c8fab178e01ff99822b8b8a6105bc4d70228f42a2f6fa227a6275403842c9`,
9,025,063 bytes. Previous public tags/assets were not changed. Evidence:
`test-results/beta9-20261025/`. Follow-up verification docs do not rebuild or
replace published assets. The new Bookshelf profile/navigation flow remains
unverified on physical Boox/Bigme devices; the earlier Home confirmation is
retained without claiming native Android mutex-crash resolution. Existing bars
need explicit Bookshelf enablement; code rollback's unknown-action pruning risk
is disclosed in the immutable release/OTA notes.

## 2026-10-25: Reviewed Bookshelf 6.0.2 merge and Beta 10 preparation

The user explicitly requested "Merga upstream, pusha ouch publicera". This
authorizes the reviewed merge, audited push and a new prerelease, not rewriting
any published tag/assets. Start from clean main `97b7948a` on dedicated branch
`maintenance/upstream-late-20261025`. The read-only collector at 22:43 UTC finds
eight incoming Bookshelf commits; issue #1's older 17:48 result lists only five.
Review the exact Git delta, not the older dashboard count. Bookshelf advances
from `fc1103a3de9fd19eea89a53c5f1f1b0e8175682a` to
`5f726c253c5cb4d5a2a2137af52731562e1cb9b7` (6.0.2), net 22 changed paths.
SimpleUI is unchanged at `40b301f0f5e4466021d00b4e47ac8c09bb65ac8c`.

Unsquashed subtree import `0db81b46885f5802414253a912f5a34c0c670a4a` has no
text conflicts. Review overlapping repository/hero/widget/fullscreen paths for
all C01-C11 contracts nonetheless. No upstream feature is omitted. Import the
metadata batch-row invalidation (single/bulk refresh, stale sweep and cover
revert), hero memo invalidation after extraction, clipped colour-shadow fix,
measured status-strip bounds, covered-window tick suppression, editor key focus
and public module book helpers. Preserve all host profile/navigation, shared
detail/ReaderUI, dock, underlay ownership, series/binding/rating/title/ornament,
Home first-run/cold-load, settings/storage and external-owner behavior.

No production adaptation is needed after the import. Update the pinned upstream
SHA and runtime-version test fixture separately; retain all original component
tests. Add four whole-module helper/opener integration cases for live shelf
delivery/deferred fullscreen close, hydrated details, ordinary ReaderUI fallback
and adopted shelf-context ownership. Native rendering/lifecycle is stubbed.
No runtime path is added, so the generated 383-path map remains unchanged.
Original fork provenance/tags, SimpleUI pin, stable bootstrap/API 1, fonts/artwork,
profile/chip IDs, reading data and external sync ownership stay unchanged.

The user has confirmed Home and Beta 9 Bookshelf navigation work on Boox.
The new cover-loading/indexing report is not yet physically retested; upstream's
metadata fix addresses a reproduced stale-row cause, not every missing cover.
No automatic rescan, cache reset or data migration is introduced. Broader device
checks and the earlier unproven native Android abort remain open.

Required release gates: full sequential Lua/LuaJIT and translations, new native
and sealed-byte integration/Home/navigation tests, clean-commit source/inventory
checks, every outgoing Git blob checked for held artwork, Gitleaks, actual public
Beta 9/Beta 5 native OTA upgrade/restart/rollback and external adoption, exact
draft/public assets and main/tag CI. Evidence: `test-results/beta10-20261025/`.
The release note adds one installed path; expect 1,995 inventoried files plus
manifest, four slots below the installed API 1 2,000-file ceiling. Preserve all
assets/licenses and keep existing public releases immutable. Publication results
will be appended only once verified.

### Beta 10 publication verification

Published `v0.1.0-beta.10` at exact candidate
`0a2ea22bcc37c0739351c52e841e17fa8b22cf5c` on
2026-10-25 at 22:58:45 UTC as a prerelease. Import `0db81b46`, separate pin/
integration tests `66fe1b4a` and release preparation `0a2ea22b` are retained.
Main was fast-forwarded and only main plus this exact new OrbitUI tag pushed
atomically; unrelated local branches, old tags/assets and standalone forks
remain unchanged. No production adaptation beyond the reviewed import is needed.

Both complete sequential Lua/LuaJIT gates pass: 117 Python tests per run/four
unchanged source-cache skips, all 73 root Lua files, 482 Bookshelf suites/zero
failed/three normal SQLite exclusions, all 13 original SimpleUI files. Module
map 383, LuaJIT syntax 1,049, translations 43/zero failures. New native suites
cover the incoming regressions. Four whole-module opener/helper, 12 navigation,
three Home cold-load and 14 first-run/error/retry cases also pass on extracted
sealed ZIP bytes under both interpreters. Native services/rendering are stubbed.
Luacheck's global checks pass on eleven changed runtime modules with the explicit
host globals; broader optional style lint still reports unused/shadowing warnings.
Fresh real-SQLite supplements pass 7 deck, 16 facts, 100 OPDS cases and the
SimpleUI daily/year/page/invalidation checks using the pinned KOReader helpers.

The clean-commit ZIP has 1,995 inventoried files plus manifest, 2,061 entries,
27,950,557 expanded bytes and 9,035,141 compressed bytes. Every hash/size matches
candidate source; only the new release note is added, no Beta 9 path removed.
Four installed API 1 file slots remain. Bootstrap/API 1, host/SimpleUI runtime,
module map, fonts/artwork and data paths are unchanged. Bookshelf equals the
reviewed subtree tree; only its upstream pin advances, with original provenance
retained. All 42 outgoing blobs exclude held artwork; Gitleaks finds no secrets
in ten non-merge commits. ZIP SHA-256:
`d461f9afd5a1e122df4bacfa44b4e6595b27a024acc0e43b9bd78739d21cdd43`.

Draft and anonymously downloaded public ZIP/checksum bytes, API asset digests/
sizes and exact target SHA all match. Actual public Beta 9 and Beta 5 installers
each pass local Linux and anonymous public-byte LuaSocket/LuaSec discovery,
native SHA/libarchive inventory verification, missing-module rejection,
activation/restart/code rollback, truncated-download recovery and complete
external runtime snapshot/adoption/restart/persistent rollback. Local macOS
Beta 9 also passes every phase. No installed reader/settings are touched. The
task-owned container is removed; the previously stopped Docker Desktop runtime
is restored after confirming no unrelated containers are running.

Main/tag CI runs `40242459682` and `40242459905` pass for the exact candidate;
monitor `40242459666` also passes, reporting both upstreams current at 22:56 UTC.
Node action-runtime and ubuntu-latest migration annotations are warnings.
Evidence: `test-results/beta10-20261025/`. Follow-up verification docs do not
rebuild/replace immutable release bytes. The user-confirmed Home/navigation
results are retained, but new cover loading/refresh, colour repaint, overlay
minute ticks, module-key/rotation and wider Bigme/external-plugin acceptance
remain open. No automatic index/reset, measured speedup or native Android
mutex-crash diagnosis is inferred.

## 2026-10-26: Reviewed Bookshelf 6.0.3 and SimpleUI follow-ups (not released)

User requested "Merga upstream igen". Standing authorization includes the audited
push to main, not a version/tag/release. Start from clean public `84597df5` on
`maintenance/upstream-20261026`. Collector at 17:37 UTC and issue #1's 17:27
report agree: Bookshelf `5f726c253c5cb4d5a2a2137af52731562e1cb9b7` to
`c37580a1ca5040d2423e45b9bdd429776117f3c1` (6.0.3), five commits/30 changed
paths; SimpleUI `40b301f0f5e4466021d00b4e47ac8c09bb65ac8c` to
`96fcd0f024fd62fe88f6b534b4e856f3c5fd3a81`, three commits/51 paths. Review
all runtime changes, original tests, removed/added paths and refreshed locales;
validate the complete catalogues rather than treating line-reference churn as
new features. Neither import adds a runtime module; the 383-path map is unchanged.

Unsquashed Bookshelf import `c8c0f394` resolves underlay conflicts by combining
sleep-screen clear/rotation detection with OrbitUI's existing owner-safe UI
hooks/window cleanup/nil-result handling. Screen hooks inherit that ownership:
restore only our exact wrappers and leave later wrappers with retired inners
inert. Import the new non-destructive On the shelf switch/loader fix and the
fullscreen-strip respect for disabled swipe-back. Preserve shelf/profile scopes,
dock, bindings, series/rating/title/ornament and external integration seams.

Unsquashed SimpleUI import `eeb5e012` resolves engine/config/layout conflicts
without reinstating shared top margins, widget reuse or automatic percentage
snapping. Keep host-level wallpaper painting behind all chrome, move the
independent titlebar-button opacity into the new submenu, retain preset keys and
old opacity aliases, and preserve Swedish fork strings. Single-form catalogues
keep valid plural forms and known rollback strings; deduplicate active/obsolete
entries mechanically without adding validation exceptions.

Adaptation/tests `dff46bce`: fixed-grid stacking remains opt-in; old layouts keep
their renderer, explicit Free widths activates model 3, saved percentage reads
do not snap, and layout fingerprints include mode/stack. Adopt the one-raster
wallpaper renderer with complete partial-allocation cleanup, five-second failed
decode retry, safe legacy paint facade/show API and copy-only library-opacity
migration. Preserve the old show flag and explicit new opacity precedence.
Later-page stats request flags are set only after successful data reads; retain
the new live DB handoff. Flow side covers counter-invert at paint time without
mutating their shared source. Fast Book Closing is optional/off by default;
existing generation guards, real ReaderUI paths and sync owners remain intact.
All C01-C11 are preserved; no migration of book data/settings paths or artwork.

Six new merge cases load the whole wallpaper module and real Bento packing,
plus focused stats/Flow methods; two extra real page-builder geometry cases and
one native underlay ownership case cover the merge seams. Existing test fixtures
now supply new layout helpers/mode APIs and the renamed raster source, retaining
their assertions. The Bookshelf version fixture advances to 6.0.3. Complete
Lua/LuaJIT, translation, sealed-package/native OTA and outgoing history/artwork/
secret gates follow; exact verification/push results will be appended afterward.
Evidence: `test-results/upstream-20261026/`. VERSION remains Beta 10; no new
release note/tag/assets or public OTA update. A same-version validation package
is not a replacement for the immutable published Beta 10 ZIP. Physical Bigme/
Boox editor/free-width/stack/rotation, wallpaper/night, wake restoration, shelf
modules and optional Fast Book Closing/external-plugin tests remain open.

### Additional SimpleUI picker commit observed during verification

The later collector observes one new SimpleUI commit, `b1580f90b2e17cf03a66c744c323a1df66d77100`,
after the initial target was reviewed. Review all 24 changed paths and include
it separately, conflict-free and unsquashed, in import `65ca534e`. There are now
four incoming SimpleUI commits and 67 net changed paths from `40b301f0`.
The Add Module picker groups Books/Statistics/Shortcuts/Extras/Other, inherits
instance categories and leaves unknown/external host modules reachable in Other.
No module ID, settings, layout or default enablement changes. Focused tests
`0acdd843` verify category lookup/localization and the real picker builder,
external/instance add paths and two-level navigation. Eight new merge cases in
total. Re-run complete sequential gates and validate a fresh exact candidate ZIP;
the earlier initial-target logs/packages are not final-target evidence.
The Swedish compiled-catalog audit confirms no changed surviving translation;
30 retired native labels are retained as obsolete source entries rather than
compiled into the new menu. Original localized fork entries remain available.

### Final October 26 verification and push (no publication)

Clean candidate `706b73419dc16a03f875d4166ba068ab568a30eb` is fast-forwarded
to main and pushed after complete final-target verification. Exact imported
tips are Bookshelf `c37580a1ca5040d2423e45b9bdd429776117f3c1` and SimpleUI
`b1580f90b2e17cf03a66c744c323a1df66d77100`; no later moving tip is implicitly
approved. Both full sequential `scripts/test.sh` runs (Lua and LuaJIT) pass:
117 Python tests/four existing external-source cache skips per run, 74 root
Lua test files, 483 Bookshelf suites/zero failures/three normal SQLite exclusions
and all 13 original SimpleUI files. Module map remains 383; syntax verifies
1,051 Lua files; all 43 translation catalogues pass without baseline exceptions.
Fresh actual-SQLite supplements pass 7 deck, 16 facts, 100 OPDS cases and the
SimpleUI daily/year/page/invalidation ledger. Swedish catalogue comparison
preserves every surviving active fork translation.

Sealed-byte tests under both interpreters pass 12 navigation, three whole-Home
cold-load, 14 first-run/error, four whole-module book-helper, eight new merge and
15 real Bento geometry cases. The native underlay suite passes 16 cases including
clear/rotation wake tracking, nil-result preservation and owner-safe teardown/
reinstallation. These rendering/native service fixtures remain headless.

The clean-source validation ZIP has SHA-256
`119cd716929a3797c0d8cc13ff13ccd74323994ed2a37a433481fede8b80a6e4`,
9,265,056 bytes, 1,995 inventoried files plus manifest, 2,061 ZIP entries and
29,032,084 expanded bytes. Every file hash/size equals committed source; no
installed path is added/removed. Four installed API 1 file slots remain.
Host/core/adapters/bootstrap/assets/fonts/VERSION are unchanged. All 194 outgoing
blobs exclude held artwork; Gitleaks scans 13 non-merge commits without leaks.
Actual public Beta 9's native installer passes local macOS SHA/libarchive
inventory, missing-module rejection, activation/restart/code rollback,
truncated-download recovery and full external snapshot/adoption/restart/
persistent rollback against these candidate bytes. No reader installation,
settings, live release channel or Docker state is changed.

Evidence: `test-results/upstream-20261026/` final `lua-current.log`,
`luajit-current.log`, `translations-current.log`, `sealed-current.log`,
`native-ota-current.log`, `audit-current.json` and `gitleaks-current.log`.
Initial-target logs/packages are historical, not final-candidate evidence.
This same-version validation ZIP is not published or substituted for Beta 10:
VERSION remains `0.1.0-beta.10`; tag `v0.1.0-beta.10` remains at `0a2ea22b`
and public ZIP SHA remains
`d461f9afd5a1e122df4bacfa44b4e6595b27a024acc0e43b9bd78739d21cdd43`.
No version bump, new tag, release note, release assets or live-OTA publication.
Follow-up verification documentation does not rebuild/replace candidate bytes.
Physical Bigme/Boox editor/free-width/stack/rotation, wallpaper/night, wake,
module switches and optional Fast Book Closing/external-plugin checks remain
open. No measured performance gain or native Android crash fix is inferred.

Main CI [40374393514](https://github.com/komadorirobin/orbitui.koplugin/actions/runs/40374393514)
passes both Lua/LuaJIT jobs at candidate `706b7341`, including integration,
translations, packaging and native OTA checks. Node action-runtime and
ubuntu-latest migration annotations are warnings, not failures. This follow-up
changes only PROJECT_CONTEXT, TESTING and MERGE_LOG; runtime and the sealed
validation ZIP stay byte-identical. Audit follow-up outgoing documentation
blobs and Gitleaks before pushing; do not rebuild or publish a release.

## 2026-10-26: Beta 11 shared updater and safe GitHub diagnostics preparation

User sends a photo of the Bookshelf update page labelled OrbitUI, showing
`Installed: v6.0.0`, standalone Stable release/channel/wake/changelog controls
and `core/orbitui_http.lua`'s nested generic HTTP 403 trace. Read-only diagnosis
finds that the updater shim blocks native installers but the native settings
builder still constructs its standalone rows. HTTP discards GitHub's headers/
reason and Trapper stringifies errors. The endpoint returns HTTP 200 from this
host; the photo alone cannot prove the reader's cause. GitHub's primary docs
confirm 403/429 rate-limit signals and retry/reset header semantics.

User explicitly approves both the fix and publication. Start from clean public
`25a2e7ab` on `fix/orbitui-updater-beta11-20261026`; version `0.1.0-beta.11`.
No new upstream review/import/pin is implied. Include the already-reviewed
October 26 Bookshelf `c37580a1` / SimpleUI `b1580f90` integrations. Clarification:
Fast Book Closing exposes the existing internally-disabled Home soft-park as a
saved option; it does not replace Bookshelf's separate hot-return/deferred-close.

Add one two-line component seam: `_updateSubItems` delegates to an optional
updater `menuItems` before native menu construction. Host/root menus share real
OrbitUI version, retained preview/daily choices and existing confirmed recovery.
Hide misleading standalone rows, do not rewrite their settings or re-enable
their installers. The standalone fallback remains test-covered.

HTTP errors carry safe status and bounded timing only, never raw bodies/headers/
signed URLs. Trapper converts them to localized messages and serializable safe
metadata. Confirmed 403/429 limits use the longest valid retry/reset wait (one-day
cap/minimum one minute); failed checks do not poll again within that session's
deadline. Generic 403s explicitly remain unconfirmed rate limits. No bypass,
automatic retry loop, credentials or security relaxation. TLS/CA/hostname,
allowlisted redirects, byte limits and deferred activation remain unchanged.

Five added regression cases extend existing suites: HTTP header/body/error and
language checks, Trapper cooldown expiry/no-activation, hosted/standalone real
menu builders and root checkbox callbacks. Complete sequential gates, native
older/public installers, sealed tests and release audits follow. Evidence:
`test-results/beta11-20261026/`. No runtime module added; module map stays 383.
Only the Beta 11 release note adds an installed path, leaving three API 1 slots.
Physical Boox/Bigme update dialogs and underlying network rejection, reader/
suspend/rotation and upstream editor/wallpaper/module acceptance remain open.
This is an explicitly approved prerelease, not a device-acceptance claim.

### Beta 11 publication and final verification

Publish prerelease `v0.1.0-beta.11` at exact candidate
`0310601522ac97925915438ca424e3e555799c57`, 2026-10-26 18:43:59 UTC, after
explicit user approval. Main and this exact tag are pushed. Both complete
Lua/LuaJIT gates pass 117 Python tests/four unchanged source-cache skips, 74 root
Lua files, 483 Bookshelf suites/zero failures/three normal SQLite exclusions and
all 13 original SimpleUI files. Module map 383; syntax 1,051; translations 43/
zero failures. No exceptions added. All 8 HTTP, 8 update/Trapper, 4 real-menu/
root-dialog, 12 navigation, 3 whole-Home, 14 first-run/error, 4 book-helper,
8 October 26 and 15 real Bento geometry cases also pass on sealed bytes under
both interpreters. Three changed host modules pass undeclared-global lint with
explicit G_reader_settings; this is not a broad style-lint claim. Actual-SQLite
checks from unchanged October 26 data code remain latest, not newly repeated.

Every package file matches clean committed source and manifest hash/size. Only
the Beta 11 note adds an installed path; none is removed. Inventory 1,996 plus
manifest leaves three API 1 slots, 2,062 entries, 29,058,002 expanded bytes.
Bootstrap/API/assets/fonts/artwork/module-map/pins unchanged since reviewed main;
only component change is the optional two-line menu delegation. All 15 outgoing
blobs exclude held artwork; Gitleaks scans one commit with no leaks. ZIP SHA-256
`b9a78e82ffdceaf3b2d0c77da1ec4e7c60319df4eaab60a81dfacd0b68b9b391`,
9,274,291 bytes. Draft and anonymously fetched public ZIP/checksum bytes and API
asset digests/sizes match exactly. Inspect draft ID `424624609` when the draft
by-tag API returns 404; anonymous published by-tag access succeeds.

Actual public Beta 5/9/10 native installers pass local Linux SHA/libarchive
inventory, missing-module rejection, activation/restart/code rollback,
truncated-download recovery and full external snapshot/adoption/restart/
persistent rollback. macOS Beta 9 also passes all phases. Anonymous published-byte
LuaSocket/LuaSec TLS discovery/download and all native phases pass from Beta 9
and Beta 10. These are temporary installations; no reader/settings/data touched.
Main/tag CI [40379763363](https://github.com/komadorirobin/orbitui.koplugin/actions/runs/40379763363)/
[40379764285](https://github.com/komadorirobin/orbitui.koplugin/actions/runs/40379764285)
pass at the exact candidate. Node/runner migration annotations are warnings.
Evidence: `test-results/beta11-20261026/`.

Older tags/assets remain unchanged. Follow-up PROJECT_CONTEXT/TESTING/MERGE_LOG/
UPSTREAM edits record results only, with outgoing held-artwork/secrets audit;
they do not rebuild/replace published bytes. Physical Boox/Bigme update menu,
network cause, editor/free-width/stack/rotation, wallpaper/night, wake, modules
and optional Fast Book Closing/external-plugin acceptance remain open. No bypass,
measured performance gain or native Android crash fix is claimed. An old updater
still receiving 403 must wait/retry or use the complete release ZIP, preserving
hidden version directories/settings; new error UI cannot repair old running code
before installation.

## 2026-10-26: Beta 12 Android-safe local covers preparation

User reports missing and intermittently pixelated Bookshelf covers on the Boox
despite latest KOReader/OrbitUI and repeated metadata indexing, then confirms
Android safe mode is enabled. Read-only diagnosis finds the default safe-mode
gate disables all Bookshelf BIM background work; metadata indexing can leave
known coverless rows and single/bulk refresh deletes old rows/caches before the
blocked rebuild. User explicitly approves the fix and immediate new release.

Start from clean public `70e5a1fd` on `fix/android-covers-beta12-20261026`;
version `0.1.0-beta.12`. No upstream merge/pin advance. Add one host adapter and
minimal optional single/bulk refresh hooks (one/four component lines), plus
host UI wiring and two Swedish messages. Preserve C01-C11, particularly C03/
C04/C06/C08/C09: no ReaderUI lifecycle shortcut or process-wide require/cache
replacement, no progress/settings/sidecar/link/artwork reset, no automatic
network, no legacy installers and unchanged bootstrap/API 1.

Foreground local work is hero-first and one document per turn, capped at 256
queued/attempt entries, cancellable on page/foreground/reader/suspend/close.
Prepare document metadata and an adequately sized original/custom cover before
an SQLite savepoint; insert only missing rows and UPDATE only derived fields.
Retain accurate pages/ignore flags/old cover on absent replacement; rollback on
failure. Native pixel buffers are freed, compressed buffers transfer to the
KOReader SQLite BLOB binder (which frees its pointer) or are freed on failure.
Borrow the matching live document read-only, never reload/close it. Do not use
BIM's subprocess-only extractor: it changes global crengine cache settings and
prewrites a placeholder row. Non-Android/native fallback remains unchanged.
The Bookshelf full-library scanner now explains page-by-page safe extraction
instead of forking while safe mode is enabled. SimpleUI's separate Android
background extraction remains blocked; this is not a new full-library/Home
indexer. New callbacks do not take over external KOReader/plugin scanners.

Primary API review uses official KOReader BookInfo/BookInfoManager/UIManager/
Notification and koreader-base zstd source, saved in ignored evidence. The
cover API honors existing custom covers; original dimensions constrain scaling.
Existing large thumbnails are not downgraded. Native load/scale/SQL failures
leave old data/cache intact, settle only in bounded session memory and remain
retryable. Single and real bulk-refresh branch tests execute the component
seams before any native deletion. Actual-SQLite BLOB commit/failed-row rollback
also pass with KOReader's binding; complete gates and publication follow.

Only adapter + release note add installed paths (two of the three remaining
API 1 slots); do not raise only producer limits, remove resources/licenses or
change old bootstrap to make room. Physical Boox/Bigme cover quality, UI pause/
memory, suspend/rotation, menus/reader return and prior acceptance gaps remain
open. A single synchronous native document load is not cancellable midway;
headless tests do not prove damaged-document/native Android crash containment.
This is an explicitly requested prerelease, not a device-acceptance claim.

### Beta 12 publication and final verification

Publish user-requested prerelease `v0.1.0-beta.12` at exact candidate
`ea8bbaf0296f32c2bfd5a40460e219a3b3f2318f`, 2026-10-26 20:42:10 UTC.
Fast-forward/push main and this exact tag only. Complete local sequential suites
pass 117 Python/four existing external-source skips, 483 Bookshelf/zero failures/
three normal SQLite exclusions and 13 SimpleUI files. All 75 root Lua files are
also rerun against final committed code under Lua/LuaJIT. Exact main/tag CI
[40397510037](https://github.com/komadorirobin/orbitui.koplugin/actions/runs/40397510037)/
[40397510247](https://github.com/komadorirobin/orbitui.koplugin/actions/runs/40397510247)
each pass both complete clean-source test jobs, translations, packaging and
native OTA gates. Node/runner migration annotations remain warnings.

New Android suite: 26 cases under each interpreter, 27 with actual KOReader
SQLite binding, including native BLOB ownership and failed-write savepoint
rollback. Sealed-byte runs repeat these and HTTP/update/menu/navigation/whole-
Home/first-run/book-helper/October 26/Bento regressions under both interpreters.
Module map 383; syntax 1,053; translations 43/zero failures. Three changed host
modules pass undeclared-global lint with explicit G_reader_settings; this is not
a broad style-lint claim. No source-cache or SQLite exclusions are added.

Clean-source inventory audit matches every package file/hash/size to candidate
Git. Only adapter and Beta 12 note add installed paths; none removed. Inventory
1,998 plus manifest leaves one API 1 file slot, with 2,064 ZIP entries and
29,092,889 expanded bytes. Bootstrap/assets/fonts/artwork/pins/module map remain
unchanged. Thirteen outgoing blobs exclude held artwork; Gitleaks scans the
one candidate commit without leaks. ZIP SHA-256
`fe54c593c9b06fc0ba6055c82d6544a2807ee7e96efd9fd158b9c40d41dbafe2`,
9,286,577 bytes. Draft ID `424742800` and anonymous published ZIP/checksum bytes,
asset digests/sizes match exactly. Older public Beta 9/11 assets are reverified;
no older tag/release is modified.

Actual public Beta 5/9/11 native installers pass local Linux SHA/libarchive
inventory, missing-module rejection, activation/restart/code rollback,
truncated-download recovery and external snapshot/adoption/restart/persistent
rollback. Anonymous published-byte LuaSocket/LuaSec TLS discovery/download and
all native phases pass from Beta 9 and Beta 11. Temporary installations only;
no reader settings/data touched. Evidence: `test-results/beta12-20261026/`.

Follow-up PROJECT_CONTEXT/TESTING/MERGE_LOG edits record verification only, with
outgoing held-artwork/secrets audit; do not rebuild/replace published ZIP bytes.
The task-owned Linux container is removed and Docker Desktop returned to its
initial stopped state if no unrelated container has started. Physical Boox/
Bigme cover quality/input latency/native-engine and prior device gaps remain
open. Keep Android safe mode ON and browse affected Bookshelf pages after
restart; do not instruct another cache wipe or full-library scan. No measured
speedup or general native Android crash fix is claimed.

## 2026-10-26: Local bilingual task-oriented settings redesign

User asks for clearer settings, approves all five-area/direct-controls/scope/
context-shortcut/search proposals, explicitly requests SimpleUI ownership for
Home and Swedish plus English throughout the new UI. Implement on
`feature/settings-navigation-20261026` from clean public `9f3f75a0`. This is not
an upstream merge, push or release request. Keep public Beta 12, VERSION and its
assets immutable; retain the one remaining installed API 1 path slot.

Root becomes Settings search + Home (SimpleUI), Bookshelf, Navigation & interface,
Integrations, System & maintenance. Library names/chips no longer crowd the root.
Retain the complete native Advanced controls, sole updater and old dispatcher
aliases. Book search moves under Bookshelf, distinct from settings search.
Scope headers distinguish shared Bookshelf, SimpleUI/Home/custom-screen,
library/shelf and shared-theme edits without changing preference ownership.
Menu-host parent Back preserves native nested Back/close-all, and search Back
restores the query. Newer settings navigation cancels delayed library openers.

Direct region/category visibility delegates to actual native callbacks; no second
store or migration. Existing templates, fonts, ignore choices, profile/chip IDs,
progress, books, links and data stay intact. Category switches reflect the master
line: turning a label on can enable its line but keeps all other category flags.
Top-panel hold offers customization plus the original detail action after the
same gesture/selection guards. Shelf hold retains its actions and renames Edit
to Customize this shelf. Existing themes are edited through the current native
theme menu, fixing the obsolete host call to absent `_backgroundSubItems`.

Static bilingual search indexes the owned descriptors plus 332 native short
Bookshelf phrases, without building native settings, evaluating current values,
opening a reader/provider or contacting a service. Forty-result cap with notice,
label relevance ranking, literal token matching and true UTF-8 byte decoding.
Generated vocabulary remains in the existing adapter; its source checker runs
in the normal gates after future imports. Small component metadata and optional
hero/title/Back seams preserve standalone behavior. Namespace-only Bookshelf
translation fallback keeps native/preload translations ahead of owned SV text;
no global gettext or require replacement. Existing SimpleUI translations stay
untouched. New labels/help, indexed phrases and common dynamic labels are SV/EN;
numeric/format placeholders are checked. No runtime file is added.

Focused native-backed settings/navigation/locale tests pass under Lua/LuaJIT;
complete final suites, translations, sealed-package and audits follow in
`test-results/settings-navigation-20261026/`. C01-C11 preserved, especially
C02/C03/C04/C06/C07/C08/C09/C10. Physical bilingual layout/touch, SimpleUI window
return/custom context, shared themes and reader/suspend/rotation acceptance is
still outstanding. No performance gain or device-acceptance claim. The user's
new cover confirmation applies to already published Beta 12, not this local UI.

### Local settings final verification (not published)

Implementation commit `d905e04c` plus native-ordering fix `ffd3ef34` remain only
on the feature branch. Reviewing official KOReader Menu:init reveals that it
always resets paths, so supplying parent paths in Menu:new options would leave
the Back arrow disabled. Set the parent path/enable the arrow after construction
before first paint. Update the complete MenuHost native-boundary test to emulate
the real reset, not a permissive fake. Parent/nested Back and close-all still
have separate semantics; a closed host cannot trigger a second parent callback.

Complete sequential gates pass 119 Python/four existing source-cache skips,
483 Bookshelf suites/zero failures/three normal SQLite exclusions and all 13
SimpleUI files. Both interpreters rerun all 76 root Lua files on final source.
All 19 new settings cases and retained shared settings/library/Home/navigation/
cover/update cases pass on the sealed ZIP. The native MenuHost/hero-region
supplements rerun under both interpreters after the arrow-ordering fix. Module
map 383; syntax 1,054; translations 43/zero failures; native search vocabulary
332. No new failure exception or skip is introduced.

Every validation ZIP file/hash/size equals clean candidate `ffd3ef34` plus its
manifest. No runtime path is added/removed: 1,998 files plus manifest, 2,064 ZIP
entries, one API 1 slot remaining. Bootstrap/entry/assets/fonts/VERSION/pins/
module map unchanged from public baseline. ZIP SHA-256
`2fc49a0db048e32b34faf2fd568987e12a96df7309148aacc86428d062c5c4f7`,
9,309,755 bytes, expanded 29,170,091. Twenty-three outgoing blobs exclude held
artwork; two source commits pass Gitleaks. Main/origin remain `9f3f75a0`; Beta 12
tag stays `ea8bbaf0` and public ZIP SHA stays `fe54c593c9b06fc0ba6055c82d6544a2807ee7e96efd9fd158b9c40d41dbafe2`.
Evidence: `test-results/settings-navigation-20261026/`.

Follow-up PROJECT_CONTEXT/TESTING/MERGE_LOG records results only and is audited
for secrets/held artwork. Do not rebuild/replace those development bytes or
publish them as a replacement Beta 12: VERSION is unchanged and no new release
was requested. No push, tag/release/OTA, physical install or new Docker session.
Actual SV/EN pagination/title widths, touch/long-press, scope comprehension,
themes, native SimpleUI Back/custom context and reader/sleep/rotation still need
Boox/Bigme acceptance. No measured speed or complete native-crash fix is claimed.

## 2026-10-27: Explicit settings Beta 13 push/publication request

The user explicitly says "Pusha och publicera" after the local settings handoff.
Prepare `release/settings-beta13-20261027` from `4a042fc2`, retaining settings
implementation `d905e04c`, native parent-navigation fix `ffd3ef34` and final
validation docs. Fresh origin/main remains `9f3f75a0`; latest public release is
Beta 12. No upstream import, pin advance or unrelated feature is authorized.

Advance VERSION to `0.1.0-beta.13`, add bilingual release notes, keep stable
bootstrap/API 1 and all previous tags/assets intact. The note consumes the last
installed API 1 slot: 1,999 inventoried files plus manifest equals 2,000. Verify
the exact boundary using actual older native installers, not a producer-only
limit change. No assets/licenses/runtime paths are removed to fit. Repeat full
Lua/LuaJIT/translation, clean committed package, sealed source, history/artwork/
secret, native OTA and CI gates before publishing exact verified draft assets.
Record final outcomes below. Evidence: `test-results/beta13-20261027/`.

Physical SV/EN/touch/Back/theme/reader/rotation/suspend acceptance remains open;
publish as a prerelease, not as proof of physical acceptance. The user's cover
confirmation concerns Beta 12 and is preserved, not extended to other claims.

### Beta 13 publication and final verification

Candidate/tag `f9d3b3a20148c10b204f4815b484252e25d11d37` combines release prep
`a2fe1045` and exact-label note correction `f9d3b3a2` with the three local settings
commits. Fast-forward and atomic main/tag push succeed; no unrelated branch/ref
or upstream pin is pushed/changed. Public prerelease `v0.1.0-beta.13` published
2026-10-27 at 06:04:40 UTC, after exact draft asset verification and green main/
tag CI `40458588212`/`40458587953`. Both jobs run complete Lua/LuaJIT, translation,
package and native OTA gates. Node/runner migration annotations are warnings.

Complete local sequential suites pass 119 Python/four unchanged external-source
skips, all 76 root Lua files, 483 Bookshelf suites/zero failures/three normal
SQLite exclusions and all 13 SimpleUI files. Module map 383; syntax 1,054;
translations 43/zero failures; search vocabulary 332. Nineteen settings cases
and retained shared settings/library/Home/navigation/cover/update regressions
pass on final sealed bytes under both interpreters. Six changed host modules
pass undeclared-global lint. No new failure exception. The sole change during
full gates is release-note wording; final exact-commit CI reruns all gates.

Every ZIP file/hash/size equals clean candidate source and manifest. Only the
new release note adds a path; none removed. Inventory 1,999 plus manifest equals
the existing 2,000-file installed API 1 limit; zero slots remain. Bootstrap,
entry/assets/fonts/pins/module map stay unchanged. Final ZIP SHA-256
`65ce2609b4bf914c298abb2f812c98d0e3ae84fad0863bf7786e1d54ac4a6c63`,
9,314,791 bytes, 29,182,623 expanded bytes, 2,065 entries. All 30 outgoing blobs
exclude held artwork; Gitleaks scans five outgoing commits with no leaks.

Actual immutable public Beta 5/9/12 ZIPs are checked against fresh API digests
and used as native Linux starting installers. All local phases pass: offer,
full native SHA/libarchive extraction at the file limit, missing-module rejection,
activation/restart/code rollback/truncated recovery and complete external
snapshot/restart/persistent rollback. Anonymous public API/ZIP/checksum and
GitHub asset digests match local/draft bytes exactly. Published-byte live TLS
discovery/download and all six native phases pass from Beta 9 and Beta 12.
Beta 12 release metadata/assets remain byte-for-byte unchanged. Evidence:
`test-results/beta13-20261027/`. Do not rebuild/replace published assets for this
follow-up documentation. Audit/push only these verification docs; restore the
task-owned Docker environment to its initially stopped state after tests finish.

No physical reader was changed. SV/EN pagination, touch/hold, native SimpleUI
Back/custom context, theme edits, reader return, rotation and sleep/wake still
need Boox/Bigme checks. Existing user-confirmed Beta 12 covers remain working
evidence for that earlier fix, not acceptance of the new settings. Code rollback
preserves current progress/settings. No new upstream merge or performance claim.

## 2026-10-27: Local native reading-menu fast Bookshelf return

User asks to route KOReader's native file-browser/cabinet reading-menu button
through OrbitUI's fast close and correct shelf profile, then explicitly approves
local implementation. Branch `fix/native-reader-close-20261027` starts from clean
public main `33b13a08`. No upstream import, push, version bump, release or device
installation is requested. Published Beta 13/tag/assets remain immutable; retain
its exact 2,000 installed-file budget by adding no runtime file.

Observed cause: current native ReaderMenu:getDefaultMenuButtons creates the
original onClose/showFileManager callback again inside setUpdateItemTable.
Bookshelf and SimpleUI previously wrote it at init/show time, before that reset.
The shared prepare hook now runs after native table construction and on each
cached opening. Both hosted component writers delegate to one owner; native
component standalone methods remain unchanged. A first-menu regression fails
against public `33b13a08` with the actual native menu, then passes locally.

Keep exact shelf-origin file/profile/chip/page/drilldown; Home/search files use
the shared saved-inventory matcher, no hard-coded prose/comics. Source provenance
records the real path before delegating to the unchanged native launch method.
External hot parking requires completed location prewarm for this exact reader,
file and profile. No positioning/rebuild occurs over a live unrelated reader;
otherwise the existing normal-close/location fallback runs, including rotation
refusal. Native menu over an already parked shelf keeps its real-browser exit.

Default-on `orbitui_reader_menu_return` in the SimpleUI store is the sole new
preference. A searchable checkbox/help is owned SV/EN, under Navigation > Opening
books & returning; turning it off invokes the original construction-time callback.
Unmatched/disabled/deleted sources likewise fall back, not to an unrelated shelf.
Skip only competing destination restoration; CloseDocument, progress/statistics,
sync, normal ReaderUI lifecycle and native invalidations still run. No other
gesture, hardware key, exit/restart or end-of-book policy is replaced. Per-item/
owner/generation/active-reader/consumed guards prevent stale and double taps.
Owner-safe Host.detach restores only its own callback, including older native
menus that retain their item table rather than resetting it.

Focused tests use complete host adapters/shared MenuHooks plus native close/
prewarm methods at explicit native service boundaries. The optional supplement
loads the WHOLE official KOReader ReaderMenu, at current reference
`f0db5fcb3c3e35949a99c8bff3dc36837a3f0fd6` and minimum supported `v2025.08`,
under Lua/LuaJIT. Evidence: `test-results/native-reader-close-20261027/`.
Full gates, sealed package and final audits follow below. C01-C08/C10 remain
preserved; C02's menu-only destination behavior is the expressly approved change.
Physical Boox/Bigme menu/layout/touch/rotation/sleep/reader-profile acceptance is
outstanding. Do not claim a measured speed gain or a new native-crash fix.

### Local native reader-menu final verification

Source candidate `1f2bb837b709e4a9b56e60edefeaef61fd6dcab7` remains local on the
feature/fix branch. Final complete sequential Lua/LuaJIT gates pass 119 Python/
four unchanged external-source skips, all 77 root Lua files, 483 Bookshelf suites/
zero failures/three normal SQLite exclusions and all 13 SimpleUI files. Module
map 383; syntax 1,055; translations 43/zero failures. No new exclusions. A final
scope refinement makes the third `exact_target` `_safeShow` argument opt-in for
ONLY this menu callback; standalone, gesture and end-of-book callers keep their
existing native fast-path contract. Both complete suites run again after that
refinement, without subsequent runtime edits.

Twenty-three targeted cases pass against whole official native ReaderMenu at
current pinned `f0db5fcb3c3e35949a99c8bff3dc36837a3f0fd6` and minimum `v2025.08`,
under both interpreters, including sealed bytes. Coverage includes native first/
cached/rebuilt/copied tables, icon retention, single owner, stale/double taps,
reader/owner identity, teardown, actual path/callback forwarding, source state,
external matching, disabled/unmatched fallback, searchable SV/EN live opt-out,
parked-shelf browser exit, exact prewarm identity and normal rotation/close
fallback. The first actual-menu case fails against public `33b13a08` before the
fix. Root supplements and final suites include all added tests. Native UI,
sorter and document services are still stub boundaries, not physical rendering.
Retained sealed host/settings/library/Home/navigation/panel/Android-cover cases
also pass. Evidence: `test-results/native-reader-close-20261027/`.

Every development ZIP file/hash/size equals the clean committed source and
manifest. No runtime path added/removed: 1,999 inventory plus manifest/all 2,000
API 1 installed slots, 2,065 entries. Entry/bootstrap/VERSION/API/pins/assets/
fonts/module map stay unchanged. SHA-256
`f3aa81c4bf2a36a2e6dcf649318daa6f621edff4411ac0b1a63aadd15208ecee`,
9,322,410 bytes, expanded 29,207,174. All 12 outgoing blobs exclude held artwork;
one source commit passes Gitleaks. Main/origin remain `33b13a08`, public Beta 13
tag remains `f9d3b3a2`, public ZIP remains
`65ce2609b4bf914c298abb2f812c98d0e3ae84fad0863bf7786e1d54ac4a6c63`.

This is a same-version LOCAL validation build: never upload it as replacement
Beta 13 or call it a new OTA. Follow-up verification docs are audited separately
without rebuilding the ZIP. No push, new tag, release, CI run, Docker session,
native OTA publication or installed reader change. Physical Boox/Bigme menu,
profile, progress/sync, layout/touch, rotation and sleep acceptance remain open.

## 2026-10-27 — LOCAL library/chip editor clarity (not released)

User approved the proposed cleanup after the photo of Books under Navigation >
Bookshelf button & destinations > Profiles and chips. Work continues from
`3d9dfad4` on `feature/library-chip-settings-20261027`, retaining both preceding
local reader-menu commits. No upstream import/pin, version, push, tag, release,
OTA replacement or device installation is requested or performed.

Only owned adapters/translations change at runtime. Each chip shows its source
and editable folder, separately from whole-library roots, now collapsed in an
advanced submenu with scope help and explicit replacement confirmation. A chip
folder change preserves siblings and old roots; an external folder requires
consent before appending it to whole-library scope. Stale/invalid chooser results
cannot overwrite a newer chip source. No file operations or settings migration.

Separate Order libraries (inventory level) and Order chips (profile level) keep
the numbered list visible. Select an item, then place before/after a named
neighbour; position/list/boundaries update immediately. Selection itself does not
write settings. Reorder callbacks resolve stable IDs in the latest inventory,
preserving appearance, disabled flags, Home references and navbar bindings.
Library order help explains equal-root matching and that navbar order is separate.
Ambiguous Move up/down rows are removed from these editors. SV/EN labels, help,
confirmations and bounded static search aliases are provided.

C02's editor presentation is deliberately refined with approval; underlying
matching/storage semantics and C01-C11 remain preserved. Targeted coverage:
18 library settings cases under both interpreters, including the real MenuHost,
plus existing 19 settings-navigation and 12 Bookshelf-navigation cases. Full
gates, clean-source package and history/artwork audits are recorded below after
completion. Physical bilingual layout/touch/long paths/multi-page order/Back/
restart/profile/reader-return acceptance remains open. No performance claim.

### Local library/chip editor final verification

Source candidate `5810c567960b23e95361456ea3c2ac086b25fb33` passes the complete
sequential Lua/LuaJIT gates with no runtime edits afterwards: 119 Python/four
unchanged source-cache skips, all 77 root Lua files, 483 Bookshelf suites/zero
failures/three normal SQLite exclusions and all 13 SimpleUI files. Module map
383, syntax 1,055, static search vocabulary 332, translations 43/zero failures.
No new skip or failure allowance. All 18 library settings cases include the real
MenuHost and pass under both interpreters. Sealed-byte regressions also pass for
19 settings/12 navigation cases, all prior 23 reader-menu cases against whole
pinned/minimum native ReaderMenu, host/shared settings/Home/panel/Android covers.
Native UI/font/touch/document services remain stub boundaries, not device tests.

Package/source/manifest audit passes for every file: development-only ZIP SHA-256
`e41141216342ed6d9710a9636c1313630e0c06d2cc997a2fdffe454c6b4250ee`,
9,329,310 bytes; expanded 29,229,702. Same 1,999 inventory paths plus manifest,
all 2,000 installed API 1 slots; 2,065 ZIP entries. No new/removed runtime path,
component change in this task, VERSION/bootstrap/API/pin/asset/font/map change.
No release note added. All 25 outgoing blobs exclude held artwork and all three
local commits pass Gitleaks. Main/origin remain `33b13a08`, public tag remains
`f9d3b3a2`, public Beta 13 ZIP remains
`65ce2609b4bf914c298abb2f812c98d0e3ae84fad0863bf7786e1d54ac4a6c63`.
The preceding `1f2bb837` development ZIP was preserved before the local rebuild.

Evidence: `test-results/library-chip-settings-20261027/`, with the existing
native-reader-menu audit/sealed runners reused against this package. Follow-up
verification documentation is audited separately without rebuilding. This is
NOT a replacement Beta 13 or new OTA. No push/tag/release/CI/upstream import or
installed-reader change. Physical Boox/Bigme bilingual layout, long paths,
multi-page ordering, touch/Back, persistence, Home links and profile/reader return
remain open. Zero new claims of speed, native-crash acceptance or device testing.

## 2026-10-27 — Reviewed SimpleUI merge and Beta 14 preparation

The user explicitly requests merge, push and publication. Start clean from
`7a3c519f` on `maintenance/upstream-beta14-20261027`, retaining local reader-menu
`1f2bb837` and library/chip editor `5810c567` plus their verification docs.
Fresh main/origin are `33b13a08`; Beta 13 and older public assets remain immutable.
BookShelf master has zero incoming commits and stays at exact
`c37580a1ca5040d2423e45b9bdd429776117f3c1` (6.0.3).

SimpleUI main advances from `b1580f90b2e17cf03a66c744c323a1df66d77100` to reviewed
`e5cd6dcb31fa759b9831223d4719f61126367cff`: 12 commits/10 changed paths. Reviewed
all subjects and net runtime diff: Unicode-aware library/collection/asset search
and sorts, buildListRows export for onboarding, cache-error guard and Spanish/
Chinese translations. No dependency/license/asset/runtime path change. Import
`a94b7533` uses unsquashed exact-SHA subtree merge. Chinese PO conflicts are
resolved semantically: preserve six local-only entries per catalog, take updated
translations, remove 50 invalid extra plural forms per single-form catalog.
Both catalogs pass msgfmt; no baseline allowance is increased.

Adaptation `856e28ab` preserves C01-C11, especially C03/C04/C06/C08/C10. Upstream's
automatic deletion of the bookinfo DB/WAL/SHM and reset of shared statements is
deliberately deferred. Known faults return last known text or nil, warn once per
failure episode and retry; unrelated errors retain their original error value.
No automatic DB repair is claimed. All five changed Unicode paths use existing
sui_text with native/utf8proc/ASCII fallback without mutating global util. Actual
official v2025.08 util lacks stringLower, confirming this compatibility need.
The preset export and scoped reader-opening paths are preserved. Ten new cases
include complete provider/preset/search modules, Unicode fallback/matching,
single-pass sort keys, idempotence, varargs, non-destructive errors and retries.

VERSION becomes `0.1.0-beta.14`, published only after complete Lua/LuaJIT/
translation/package/history/artwork/secret/native OTA/CI gates. Installed API 1
has no free slot: notes are added to existing docs/OTA.md and GitHub body, not a
new runtime file. This reviewed plan preserves every old path/asset/license/note,
all bootstrap bytes and installed limits. No source provenance field changes;
only the reviewed SimpleUI integrated pin advances. Code rollback preserves
settings, links and reading data. Physical Boox/Bigme bilingual editor/menu,
reader-profile, covers, rotation/sleep and external integration acceptance is
outstanding; no measured speed or device-crash claim. Final results follow.

### Beta 14 publication and final verification

Exact candidate/tag `575fdb7aead98f94de593e35ecf27772363ebb41` fast-forwards and
atomically pushes main/tag after all local gates. Public prerelease
`v0.1.0-beta.14` published 2026-10-27 13:22:20 UTC after exact draft audit and
green main/tag CI `40510806422`/`40510806468`. Both check jobs run complete suites,
translations, packaging and native OTA. Only runner/Node migration warnings.
Upstream watch `40510806263` passes and reports zero missing commits. SimpleUI
3.0.1 appeared at 13:12:29 UTC during verification: read-only ZIP comparison finds
every supplied source/runtime byte equal to reviewed e5cd6dcb, with only two extra
.DS_Store files. No release-only code or new ZIP-import exception is needed.

Complete sequential Lua/LuaJIT gates pass 119 Python/four unchanged external-source
skips, all 78 root Lua files, 483 Bookshelf suites/zero failures/three normal
SQLite exclusions and 13 SimpleUI files. Map 383; syntax 1,056; translation
validation 43/zero failures; settings vocabulary 332. All ten new upstream cases
and retained reader-menu/editor/settings/Home/panel/navigation/Android-cover
regressions pass on sealed bytes under both interpreters. Eight changed modules
pass undeclared-global lint. The official utf8proc wrapper with native system
casefold ABI passes a real Unicode supplement without util.stringLower; it is
not an exact reader-library build or device test. No new skip/failure allowance.

Every packaged file/hash/size equals clean candidate source and manifest. No
runtime path added/removed; notes use existing docs/OTA.md and the GitHub body.
Same 1,999 inventory plus manifest/all 2,000 installed API 1 slots, 2,065 entries.
Bootstrap/entry/assets/fonts/map and Bookshelf pin stay unchanged. SimpleUI pin
alone advances; original provenance retained. ZIP SHA-256
`01010c252a9abd5842cd0e7e3c539cb9e609fec07358a1196039911f80c30bc0`,
9,363,469 bytes, expanded 29,300,429. All 69 outgoing blobs exclude held artwork;
Gitleaks scans 14 outgoing non-merge commits with no leaks. No unrelated ref is
pushed and no earlier tag/asset is replaced.

Fresh GitHub digests verify actual immutable Beta 5/9/13 starting ZIPs. Their
native Linux installers pass local offer/extraction/full-inventory SHA, missing
module rejection, activation/restart/code rollback/truncated recovery and full
external snapshot/restart/persistent rollback. Exact draft and anonymously
downloaded public ZIP/checksum/API asset digests match the local build. Live
public-byte TLS discovery/download and all six native phases pass from Beta 9
and Beta 13. The first anonymous tag request during publication returned 404;
fresh verification and actual updater discovery succeed. Beta 13 metadata/assets
remain unchanged. Evidence: `test-results/beta14-20261027/`.

Follow-up verification docs do not rebuild/replace public bytes. Task-owned
Docker is stopped and Desktop returned to its initially stopped state. No reader
installation, settings, progress, artwork, links or external sync owner changes.
Physical Boox/Bigme bilingual editor/menu, long paths/paging/touch/Back, reader
profiles, covers, rotation/sleep and server-backed BookOrbit/MAL/Hardcover checks
remain open. No measured speed or native-crash acceptance claim.

## 2026-10-28 — Reviewed Bookshelf/SimpleUI maintenance (no release)

User requests upstream merge; standing authorization includes audited push to
origin/main, not a new version/tag/release/OTA. Start clean at `19cec4de` on
`maintenance/upstream-20261028`. Fetch tracked branches and review exact net
diffs/commit lists. Bookshelf advances c37580a1 to
`d07905ba932e09044827aadf480c188a5d324b96` (6.0.4, seven commits/22 paths),
SimpleUI e5cd6dcb to `22d5a3d2dd7be4651e718eb49027d82f68b3ace7`
(3.0.1 follow-up, sixteen commits/36 paths). No dependency/license change.
Unsquashed exact-SHA subtree imports: `695035f1` and `048174b2`; source provenance
is untouched and only the two reviewed upstream_commit fields advance.

Bookshelf colour fill/border fixes cover picked colours on colour displays;
collection manager now uses shared searchable LibraryModal; modal/editor closes
bound refresh regions; sleep capture happens before timer-driven anti-ghosting.
Conflicts: retain shared renderText/custom badge API with upstream colourBorder,
and retain owner-safe underlay wrapper removal with eager sleep capture.
SimpleUI reduces redundant cover repainting, dithers Home wallpaper, adds optional
page-turn flash, repairs hidden pagination arrows, uses two-column action sheets,
weakens old plugin hook owners and defers file listing until exposed on Home
return. Conflicts combine flash/full-repaint precedence, replace old lazy-refresh
marker with upstream pending-listing while retaining navigation generation, and
accept the corrected TBR comment. Existing native reader fast-return owner and
exact source-profile/prewarm matching survive.

C01-C11 are preserved; especially C02/C03/C04/C06/C07/C08/C09/C10. Compatibility
adaptations retain one-result external cover poll redraws, retry failed group
image widgets, restore chooser instance callbacks and Android inverse state on
errors. New flash label/help is SV/EN and opt-in. Retain Unicode old-reader
fallback, non-destructive cache-fault retry, settings editor, covers safe mode,
bounded extraction and all external sync owners. No settings/data/cache resets.

API 1 has zero spare paths. Twelve new Hazel PNGs remain byte-identical in Git,
but sealed packages losslessly embed them in existing assets.lua; only their new
separate PNG paths are export-ignored. Native renderImageData (confirmed present
in official minimum v2025.08) retains file rendering for every existing/custom
image, pixel scaling/alpha/night-mode and bounded raster ownership. User/source
files override the embedded fallback. No old runtime resource, license, artwork,
font or bootstrap is removed. No module path change/map regeneration needed.
Eleven new regressions exercise these boundaries; generator checks all twelve
PNGs. VERSION remains 0.1.0-beta.14; public Beta 14 ZIP is never replaced.

Adaptation candidate `6902f104` passes full sequential Lua/LuaJIT gates: 119
Python tests/four unchanged source-cache skips, all 79 root Lua files, 487
Bookshelf suites/zero failures/three normal SQLite exclusions and all 13
SimpleUI files. Module map 383; syntax 1,061; static search vocabulary 332;
translations 43/zero failures. No new skip or failure allowance. All eleven
new cases and retained native reader-menu/profile/editor/Home/Android regressions
also pass against sealed bytes under both interpreters. Native menu supplements
load complete pinned/minimum v2025.08 ReaderMenu with native UI services stubbed.

The first package-validator run correctly flagged that it still required each
new separate Hazel path. Its narrow replacement checks all twelve SEALED hex
resources against the tracked original PNG bytes; every other old asset/path
remains mandatory. A corrupted embedded-image ZIP must fail this whole checker.
Package/source/history audit verifies 1,999 inventory files plus manifest,
identical prior runtime file set and unchanged VERSION/bootstrap/assets/fonts/map.
All twelve embedded PNGs match exact reviewed upstream, and no held bitmap is
in the outgoing history. Gitleaks scans 21 incoming non-merge commits without
leaks. The native Linux libarchive/SHA smoke passes offer, complete extraction,
missing-module rejection, activation/restart/code rollback, truncated recovery
and external snapshot/restart/persistent rollback from immutable public Beta 13.
Its OTA implementation is byte-identical to Beta 14's; the same-version
development ZIP is NOT offered or uploaded as a replacement public Beta 14.
Final clean-candidate package hash/audits and push/CI results follow separately.
Evidence: test-results/upstream-20261028/ and its full-suite logs in test-results/.

Physical
Boox/Bigme colour, ghosting, wallpaper, sleep/rotation, repeated reader returns,
touch/Back and server-backed integrations remain outstanding; headless testing
does not demonstrate speed, native document-engine safety or device acceptance.

### October 28 final package and push verification

Exact tested source candidate `eb4f4347e82c874e31293dc0328c8b4f55862f52`
fast-forwards/pushes only main after the complete local gates. GitHub checks
`40684034831` pass both Lua/LuaJIT jobs, translations, packaging and native OTA;
watch `40684034924` passes and its fresh dashboard reports zero missing commits
for both reviewed targets. No PR, tag, release or OTA publication is created.

Clean-candidate development ZIP SHA-256
`55350876950d8653c174f70b71267a73d24e6a601063feab092f3e7f70dcb43e`,
9,374,227 bytes; expanded 29,321,004; 2,066 entries, 1,999 inventory files plus
manifest. Every file/hash/size equals committed source and manifest. Prior
runtime file set, bootstrap/API/VERSION/font/old-artwork/module-map bytes stay
unchanged. All twelve embedded PNGs exactly match reviewed upstream, decode as
32x40 RGBA and pass PNG verification. Corrupted embedded-image ZIPs fail the
whole checker under Lua and LuaJIT. All 125 outgoing blobs exclude held artwork;
Gitleaks scans 22 non-merge commits with no leaks. No new exception/skip.

Final sealed regressions (both interpreters) and all native Linux OTA phases
also pass on these exact bytes. The actual immutable Beta 13 starting installer
has the same OTA implementation as Beta 14, verified byte-for-byte. VERSION is
unchanged, so this development ZIP is never offered/uploaded over public Beta 14.
Public Beta 14 tag stays `575fdb7a`; its release metadata is unchanged and its
saved public ZIP stays
`01010c252a9abd5842cd0e7e3c539cb9e609fec07358a1196039911f80c30bc0`.
Follow-up verification docs do not rebuild/replace the tested development ZIP.
Task-only Docker container is removed and Desktop restored to initially stopped.
No reader installation or user data/settings/cache/link/sync-owner changes.
Physical Boox/Bigme acceptance remains open as above; no measured speed or
native document-engine/device-crash claim.

## 2026-10-28 — Dashboard card colours and approved Beta 15 publication

User approves the colour-dashboard proposal and immediate publication together
with the reviewed October 28 upstreams. Start clean at `eacfa7a7` on
`feature/dashboard-colour-beta15-20261028`; no additional upstream import/pin or
license/dependency/asset/module path change. Bookshelf d07905ba and SimpleUI
22d5a3d2 are already reviewed/imported in the preceding maintenance records.

Independent OrbitUI implementation in existing core/dashboard/view/settings
files adds Off (default), Accents and Tinted cards per Home/Custom Screen.
Stable card IDs own a distinct palette; native black/white text stays readable
on day/night fills, and monochrome/colour-disabled screens use the old route.
Existing dark/light hero, headings, sources, layout and independent row paging
stay intact. Colour-aware fill/border primitives bypass older native frame
chroma loss without global drawing patches. Native night-layout invalidation
re-resolves colours. The optional cover-derived hero reads at most 64 existing
bitmap pixels, with at most 32 weak-keyed derived strings: no decode, I/O,
strong retention, mutation/free, cover or provider work is added to paint.
Pending/missing/replaced covers remain retryable. Cover arrival recolours the
frame, preserving text/action/pager identity and borrowed-cover ownership.
All new controls/help/search are bilingual; unknown future colour values are
not silently rewritten. Main settings search includes colour/tint aliases.

BookOrbit's colour feature 267f53fccd909cc05dbb8edca88b698a439b8a9e is product/
visual inspiration only. No code, palette, icons, pets or artwork are copied.
Its AGPL-plus additional terms were reviewed; this is not a BookOrbit subtree
import or claim of endorsement. Sync/plugin/server responsibilities stay external.
Own RGB-bucket sampler/palette reuse existing OrbitUI native cover/render owners.

VERSION advances to 0.1.0-beta.15 under explicit publication approval; notes stay
in existing OTA.md and the GitHub body because API 1 already has all 2,000 file
slots. No old runtime path/license/artwork/bootstrap/limit is removed or changed.
Public Beta 14 and all earlier tags/assets remain immutable. README download
points to the release list rather than an outdated Beta 10 tag. Contracts
C01-C11 preserved, especially C02/C04/C05/C07/C08/C09/C10. Targeted model/menu/
whole-widget tests and schematics supplement the complete sequential Lua/LuaJIT,
translation/package/history/artwork/secret/native older-installer and public-byte
gates; final results follow. Physical Boox/Bigme colour/contrast/night/ghosting,
touch/Back, DPI, restart/rotation/sleep and actual document-engine acceptance
remain open. Do not infer device performance from stubbed UI/contrast tests.

### Beta 15 publication and final verification

Exact candidate/tag `ee35bf19836906ea81bf74737fc661ec8e4fa178` fast-forwards and
atomically pushes main/tag only after complete local gates. Public prerelease
v0.1.0-beta.15 is published 2026-10-28 15:08:36 UTC after both main/tag checks
`40712349677`/`40712349197` pass both interpreters, translations, packaging and
native OTA. Only runner/Node migration annotations. The draft's tag endpoint
returned 404; authenticated release listing/by-ID found the existing draft
426819687, so there was no duplicate creation. Exact draft assets were downloaded
and audited before publication. Anonymous public metadata/download/digest and
actual old-installer live TLS discovery/download then pass.

Complete sequential final local gates: 119 Python/four unchanged external-source
cache skips, all 80 root Lua files, 487 Bookshelf suites/zero failures/three
normal SQLite exclusions and all 13 SimpleUI files. Map 383, syntax 1,062,
static vocabulary 332, translations 43/zero failures. No new skip/allowance.
All 38 dashboard/15 config/six colour cases, retained settings/Home/panel/Android
covers/navigation/Unicode/cache and 23 native reader-menu cases (whole pinned and
minimum v2025.08 ReaderMenu) pass on sealed bytes under both interpreters.
Tests cover logical day/night contrast, default-off/monochrome/colour-disabled
fallback, independent scopes, unchanged geometry/actions/text/pagers, 64-pixel
read-only sampling, weak ownership, pending/failed bitmap retry and RGB paint.
Native UI/font/document boundaries are stubbed; synthetic SVG/Quick Look previews
are schematic with approximate text, not actual native/device rendering.

Every package file/hash/size equals committed source and exact manifest. No
runtime path added/removed: 1,999 files plus manifest/all 2,000 installed API 1
slots; 2,066 entries. Stable bootstrap/API/limits/fonts/artwork/module map and
both reviewed component trees/pins stay unchanged from preceding maintenance.
ZIP SHA-256 `f2005c95e9d4536661402c424811861c729369ea32313dc3e1c9ce559f593043`,
9,380,788 bytes, expanded 29,340,517. All 149 blobs since public Beta 14 exclude
held artwork; Gitleaks scans 25 non-merge commits without leaks. No old tag or
release asset is changed. Source/manifest and draft/public asset/API digests match.

Fresh GitHub digests verify immutable public Beta 5/9/14 starting ZIPs. Actual
old-installer Linux libarchive/SHA tests pass offer/extraction/full inventory,
missing-module rejection, activation/restart/code rollback, truncated recovery
and external snapshot/restart/persistent rollback from all three. Live actual
published-byte TLS discovery/download and every native phase pass from Beta
9 and 14. Public Beta 14 tag remains 575fdb7a and its metadata/asset identities,
sizes/digests/update timestamps stay unchanged; its ZIP is still
01010c252a9abd5842cd0e7e3c539cb9e609fec07358a1196039911f80c30bc0.

Evidence: test-results/beta15-20261028/. Follow-up verification documentation
does not rebuild/replace published bytes. Task-only Docker container is removed
and Desktop restored to its initially stopped state. No reader install, settings,
progress, links, cache reset, external sync owner or artwork change. Physical
Boox/Bigme colour strength/night/ghosting/touch/Back/DPI/rotation/restart/sleep and
actual document-engine acceptance remains open. This beta does not claim measured
speed, physical display acceptance or newly verified native-crash safety.

## 2026-10-28 — Local translation package-size optimization (not released)

User approves the recommended first size-reduction step after measurement of
public Beta 15: strip developer source-file/line references from packaged PO
catalogs, not languages, functions, artwork or legal information. Work starts
clean at public main `af238167` on `maintenance/slim-translations-20261028`.
No upstream import/pin, component source, runtime path, stable bootstrap, API-1
limit, VERSION, user data/cache or rollback-slot cleanup changes. No push,
new tag or publication is authorized by this implementation request; public
Beta 15 and all earlier releases remain immutable.

`scripts/release-package.py` omits only lines beginning with `#:` (optionally
indented) in the two components' direct `locale/*.po` catalogs. Original
catalogs stay tracked byte-for-byte, along with all languages, legal/translator
comments, flags, headers, plural rules and message bytes. The transform runs
before inventory sizes/SHA-256 and archive checksum generation. No new runtime
file is required at the installed 2,000-path ceiling. Source-parity audits use
this narrow documented projection, never an unconditional PO exception.

Targeted packaging tests pass all seven cases, including all 43 current
catalogs compiling to identical checked, hash-free GNU gettext MO bytes before
and after optimization. Regression fixtures retain CRLF/UTF-8, literal `#:` in
message/context/continuation strings, plural rules, legal and translator text,
fuzzy/format flags and obsolete entries; only source comments disappear. Path
scope/idempotence and ZIP/manifest/checksum byte integrity are verified.
### Local verification and size comparison

Tested, clean committed source/package candidate: `edc2c850389c9df84d2f6644a9fecc78200149c4`.
Complete sequential `scripts/test.sh` under Lua and LuaJIT passes: 122 Python
tests/four unchanged external-source pixel-audit skips, all 80 root Lua files,
487 Bookshelf suites/zero failures/three normal SQLite exclusions and all 13
SimpleUI files. Module map 383 and syntax pass; all 43 source catalogs validate
without exceptions. An initial host invocation selected a Python lacking
Pillow and stopped before Lua; full runs use the established Python 3.12/Pillow
environment instead. No test exemption or source change masks that environment
problem.

The sealed ZIP passes module/assets/licenses/recovery inventory checks. An
independent exact-source audit projects only PO source-reference lines; every
other file equals the clean committed Git archive, every catalog equals its
expected projection, and all manifest sizes/hashes plus the ZIP checksum match.
The same 1,999 inventoried files plus manifest occupy all 2,000 API-1 paths;
2,066 archive entries remain. All bootstrap bytes, assets/fonts and source pins
are unchanged. All 43 original/sealed catalogs compile identically. The actual
component Lua translation loaders additionally agree on 54,517 singular/fallback
and 327,102 plural comparisons per interpreter under both Lua and LuaJIT,
without replacing native gettext. This uses headless native-loader execution,
not physical screen acceptance.

Local optimized package SHA-256:
`5e1bd3241f944477b9753e8bd21858da4750b69ef8f669ff034a76ca4eba4851`.
ZIP: 8,756,519 bytes, compared with immutable public Beta 15's 9,380,788
(624,269 bytes / 6.65% smaller). Expanded contents: 25,554,846 versus 29,340,517
(3,785,671 bytes / 12.90% smaller, including the added documentation).
Source-reference removal itself saves exactly 3,794,410 bytes across 43 files.
The public Beta 15 ZIP retains its original `f2005c95...` digest. Original
catalogs and all languages remain; no source/runtime loader is rewritten.

Actual public Beta 14's older installer also passes the local full-package
native libarchive/SHA smoke on macOS: update offer, full inventory extraction/
hash verification, missing-module rejection, activation/restart/code rollback,
truncated-download recovery and external runtime snapshot/restart/persistent
rollback. This uses the existing headless filesystem scaffolding, not a device
or live published-byte download; no new release exists for live discovery.

Evidence:
`test-results/slim-translations-20261028/` (full interpreter/translation/package
logs, independent `audit.py`/`audit.log`, native OTA log). This test ZIP keeps
VERSION Beta 15 only for local verification; it must never replace the published
Beta 15 asset. A future release needs explicit approval and a new version/build.
Follow-up verification documentation does not rebuild this tested candidate.
No reader installation, settings/progress/cache, retained version or external
sync owner is changed. Physical device acceptance is separate; no speed/RAM
improvement is claimed. Work stays local, without push/tag/release.

## 2026-10-28 — Local safe update-storage collection (not released)

User requests step 3 of the size proposal after the local PO optimization.
Work starts from clean `58b944b7` on `maintenance/update-storage-20261028`;
preceding local packaging work is retained. No upstream import/pin, VERSION,
bootstrap/API-1 or runtime path/limit change, push, tag or release is authorized.
No reader installation or user data is accessed. Public Beta 15 stays immutable.

Previous behavior retained an extra obsolete code snapshot after a healthy boot
until the next in-app update; external snapshots could also accumulate. The new
host-confirmed, deferred quiet Trapper task may collect one strictly older unused
snapshot per start. Verify current and previous packages fully before deleting
any old code. Retain factory/current/previous, pending/equal/newer snapshots,
unknown/modified files/directories, links and unverified data. A recovered/stale/
unconfirmed start cannot collect; corrupt retained code keeps every old version.
Remove the old prepare-time bulk deletion of arbitrary hash-named directories.

Atomic rename to an invalid-bootstrap-slot quarantine, complete preflight,
rechecked state/plain paths/hashes and manifest-last unlink make interruption
resumable. Only byte-identical known remaining files can be removed; unknown or
changed data stops cleanup. Empty final quarantines use rmdir only. Work is
bounded to 128 directory entries/eight candidates/12,000 tree nodes and one
completed snapshot per startup. Busy guards also stop stale rollback callbacks.
Failure/cancellation never fails startup or changes activation/recovery markers;
external/daily checks follow. Actual freed bytes are logged, not inferred from
ZIP size. Factory/current/rollback duplication intentionally remains.

Fifteen collector cases and four new updater-order/guard cases pass under Lua
and LuaJIT. Collector tests use actual production validation and Lua parsing on
an in-memory filesystem; no candidate Lua is executed and no user path is
touched. The native full-package smoke additionally covers real-file interrupted
cleanup and resume after reloading bootstrap/collector state. Complete final
test/package/source-integrity/native results follow below. Physical Boox/Bigme
startup responsiveness, cancellation/power-loss and storage behavior remain
unverified. No RAM/speed benefit or actual device-space saving is claimed.

### Final local verification

Clean implementation/package candidate:
`ff972412078fa798bea4e25e4c1a8ca873394af4`. Complete sequential Lua/LuaJIT
`scripts/test.sh` runs pass 122 Python tests/four unchanged optional source-pixel
skips, 81 root Lua files, 487 Bookshelf suites/zero failures/three normal SQLite
exclusions and all 13 SimpleUI files. Map 383, syntax 1,063; all 43 catalogs
validate without exceptions. Final targeted and sealed-byte runs cover the
collector's last interruption guard and the added full 1,999-file inventory case
(15 collector cases), all 12 updater cases, bootstrap/OTA/external-update/menu/
HTTP suites, under both interpreters. No new skip or failure waiver.

The full sealed package passes inventory/asset/license/recovery checks and an
independent Git-archive/source audit applying only the approved PO projection.
Every manifest hash/size and ZIP checksum agrees, with the same 1,999 inventory
files plus manifest/all 2,000 API-1 paths, 2,066 ZIP entries. Stable bootstrap,
module map, VERSION, pins, component sources and artwork/fonts/assets are
byte-identical to `58b944b7`. Native PO loaders still agree on 54,517 singular/
fallback and 327,102 plural comparisons per interpreter, across all 43 catalogs.
Local test ZIP: 8,763,124 bytes; expanded contents 25,577,967 bytes; SHA-256
`d4ef0c875a7a715a7ac593169412f2edb078526322fba3f6a139bd2e8b0cdc65`.
VERSION stays Beta 15 only for local testing; never replace its public asset.

Actual public Beta 14's installer passes local full-package native libarchive/
SHA discovery, extraction, missing-module rejection, activation/restart/code
rollback, truncated recovery and external snapshot/restart/persistent rollback.
The new sealed collector additionally operates on real files: interruption after
the first obsolete unlink, fresh bootstrap/collector state, manifest-based resume,
retained active/rollback records, and unknown/modified/user-data preservation.
The obsolete fixture is a small synthetic complete API-1 runtime; full 1,999-file
collection is separately covered in memory. The optional test-only filesystem
hook uses a locally compiled POSIX C shim on macOS (native lstat/mkdir/rmdir/
opendir/readdir, strict compiler warnings), rather than the default shell-backed
scaffolding; no dependency or helper is added to the reader package. Existing
native hash/archive sources remain pinned. This is not a device, native KOReader
UI/power-cut or live newly published-byte test. Public Beta 14/15 cached ZIP
digests are rechecked unchanged. No Docker/app state is changed by these tests.

Evidence: `test-results/update-storage-20261028/` (complete logs, collector and
updater targeted logs, `package.log`, independent `audit.log`, `sealed-final.log`,
native older-install/cleanup logs and the native filesystem test source).
Follow-up verification/test-only refinements do not rebuild the tested candidate
ZIP. No actual reader, settings, progress, links, cache, artwork, external writer
or production update channel changes. No user files have been deleted; only
generated obsolete-runtime test fixtures were removed. Work remains local,
without push/tag/release. Physical startup responsiveness/storage/recovery on
Boox/Bigme remains outstanding; this does not certify real device-space savings.

## Template for the next approved merge

Copy this section and replace placeholders only after performing the work.

- User request / scope:
- Component and tracked branch:
- Prior integrated upstream SHA:
- Reviewed target upstream SHA / release:
- OrbitUI merge commit and adaptation commits:
- Affected contracts (C01-C11):
- Conflicts and semantic decisions (including upstream changes deliberately deferred):
- Updated upstream pin and generated module-map changes:
- Tests passed, skipped, known baseline failures and new gaps:
- Device checks performed / still required:
- Release decision and user approval (or explicitly "not published"):
- Recovery considerations and next maintainer notes:
## 2026-10-28 — Local UI/performance follow-up (not released)

The user says "Kör" after the comparative review of CyberUI, VOS, Project:Title,
ZenOS and d1-m4ss's published benchmark. Work is local on
`feature/performance-20261028` from `66b6f1c1`, retaining the unpublished PO
packaging and safe update-storage work. This is not an upstream merge or
authorization to push/publish. VERSION stays Beta 15; its public bytes remain
immutable. No foreign UI code, assets or fonts are copied. Research checkouts
are ignored under `test-results/ui-survey-20261028/`.

Implementation:

- C04: dashboard `M.needs` uses the existing real registry's per-screen dynamic
  API. Only visible statistics/local annual-goal consumers request stats; only
  the local goal requests book-count reconciliation. Ongoing keeps 30 recent
  candidates, hero alone needs one, and a visible native Recent source keeps 30
  independently. Hidden source labels no longer resolve saved shelf references.
  Other enabled modules still contribute their own demands. Existing card
  geometry/actions/ordering/sources and cached/remote goal ownership are retained.
- C02/C04/C06/C07: opt-in Adaptive/Responsive profiles coordinate the two loaded
  cover-cache runtime caps against a shared available-memory/reader policy.
  Native budget writers keep their saved/base values; switching back restores
  them. Unknown readings do not guess memory. Native reference-only eviction
  keeps borrowed images/one oversized newest entry, reports deferred GC pressure
  and does not clear disk caches or rebuild a parked shelf. One deferred 1.5s
  one-shot is generation/owner/suspend guarded, never periodic. Responsive also
  gates wipe animation and speculative next-page/chip warming; mandatory reader
  prewarm, cabinet return/profile/chip/page, safe visible Android extraction,
  source resolution and external progress writers are unchanged. Existing
  behaviour is the default and an unknown future saved mode is retained inertly.
- C04/C06: bounded opt-in local diagnostics record only allowlisted synchronous
  method labels/counts/error counts and the latest 60 durations per operation.
  Nil arguments/results and original error objects survive. CPU fallback is not
  mixed with monotonic elapsed samples. Snapshot/report reads do not force GC or
  fetch metadata/network data. Reports include numeric Lua/OS/cache/queue data,
  not book paths/titles/profile names/credentials/raw errors. View/copy is an
  explicit local user action; no automatic report file/upload. Captured wrappers
  become inert on last-owner teardown and do not overwrite later external hooks.
- Shared settings add one bilingual Speed, memory & diagnostics page and a short
  read-only Home→Bookshelf profile/chips→navigation→reader-return guide. Both
  retain the five task areas and static SV/EN settings search. No reset/migration,
  menu auto-launch, added dependency or new installed runtime path. The only
  component edit is the existing SimpleUI LRU's optional runtime byte-cap setter;
  canonical paths, module map, source pins/bootstrap/assets/reading data remain.

Baseline and limits:

`scripts/benchmark-dashboard-demand.lua` was run before/after on the same local
tree/interpreter. With only hero shown, declared recent candidates fall 30→1;
book rows without statistics stop requesting stats/counts; remote-goal-only and
all-hidden layouts request neither stats/counts nor recent candidates. Local
annual goals and native Recent rows retain their needs. This is a deterministic
DECLARED-DEMAND comparison, not observed provider calls or a device speed/RAM
benchmark. All 512 visibility combinations and the real registry are tested.

No complete runnable KOReader emulator was present. Device/emulator end-to-end
latency, real C-buffer memory pressure, SV/EN touch/layout and Boox/Bigme cover/
reader/rotation/suspend acceptance remain open. Reports measure synchronous
methods only (not settled deferred work/panel latency); close-event timing is
not total book-close latency. Lua heap is not total RAM and retained-cache bytes
exclude live borrowed buffers. The published benchmark has different pins and
views; no comparison or speedup percentage is claimed. Exact final local
verification follows after the sealed package checks.

### Final local verification

Implementation/package candidate: `5def9a06a65c081dd05d8cb9c00e4447ef4f089a`.
Complete sequential Lua/LuaJIT `scripts/test.sh` runs pass 122 Python tests/four
unchanged optional source-pixel skips, 83 root Lua files, 487 Bookshelf suites/
zero failures/three normal SQLite exclusions and all 13 SimpleUI files. Map 383;
LuaJIT syntax 1,066; all 43 catalogs validate without exceptions. All 83 root Lua
files ALSO pass on actual sealed bytes under both interpreters, including 14 new
performance cases, four new demand cases/all 512 visibility combinations, and
the retained Android-cover/Home/reader-menu/lifecycle/OTA/storage suites. No new
skip or failure waiver. Initial harness launches used a Python lacking Pillow
and omitted the optional POSIX-shim library variable; final complete runs use the
existing Python 3.12/Pillow environment and both documented shim variables.

The source/package audit compares every sealed byte to a Git archive of the exact
candidate with only the already-approved PO projection. Manifest sizes/hashes,
archive checksum and the complete path set agree: 1,999 inventory files plus
manifest/all 2,000 API-1 paths, 2,066 ZIP entries. All 13 newly outgoing blobs
exclude held artwork and the implementation commit passes Gitleaks. Stable
bootstrap/entry, VERSION, source pins/map, images/fonts/assets and all component
sources except the documented nine-line SimpleUI LRU extension are unchanged
from `66b6f1c1`. Existing public Beta 14/15 cached asset digests remain unchanged.

Local ZIP: **8,777,692 bytes**, expanded **25,622,138 bytes**; SHA-256
`4b32158c0142556aeba3972db605dc7df1853611c10b6d46b8d427673ad2b8c1`.
This includes the preceding unpublished package-size/storage work, not a new
public version. Compared with that preceding tested ZIP it adds 14,568 compressed
bytes (code, bilingual help and verification docs), no installed file paths,
artwork or dependency. Never replace the published same-version Beta 15 asset.

Actual public Beta 14's older installer passes full-package native libarchive/
SHA extraction, missing-module rejection, activation/restart/code rollback,
truncated recovery and external snapshot/restart/persistent rollback. Native
real-file obsolete-code interruption/reload/resume and active/rollback/unknown/
modified/user-data preservation pass too. These are isolated temporary macOS
fixtures, not an emulator UI or physical device. Native reference files use the
same pinned koreader-base revision as CI; no foreign UI plugin is executed.

Evidence: `test-results/performance-20261028/` (`full-lua.log`, `full-luajit.log`,
before/after demand CSVs, targeted/settings/cover/menu logs, package and complete
sealed/source audit, Gitleaks and native OTA log). Verification-only follow-up
documentation does not rebuild the candidate ZIP. No push, tag, release, public
asset/OTA change or user-device installation occurred. The optional profiles
remain opt-in pending the physical acceptance protocol in TESTING.
## 2026-10-28 — Beta 16 release preparation

The user explicitly requests "Pusha och publicera" after the local performance
work. `release/performance-beta16-20261028` starts clean at `fa17565c`; fresh
GitHub/main is `af23816717586674a4ab82f5968cb6f707ffeb35` and Beta 15 is the
newest public prerelease. Include all six reviewed local performance/PO/storage
commits, without a new upstream import. VERSION becomes `0.1.0-beta.16`.
Release notes reuse OTA/README, keeping all installed paths and stable bootstrap.
Publication is gated on both full interpreters, translations, clean candidate
package/source/history/artwork/secret audit, native older-installer upgrade/
rollback, CI, exact draft-download bytes and anonymous published-byte checks.
Optional profiles remain opt-in; physical device response/memory/display/OTA
UI acceptance remains open and this release remains a prerelease. No public
Beta 15 or older asset/tag may be changed. Final evidence follows below.

### Beta 16 publication and verification

Exact candidate/tag: `5c846730d5fbcaafc805fce9db97f6b57257139d`.
Fast-forward/atomic push updates `origin/main` from `af238167` and adds only
`v0.1.0-beta.16`. Main/tag CI `40750773286`/`40750773783` is green (both
interpreters, translations, package and native archive/SHA OTA). A draft release
for that exact commit receives only ZIP and checksum. Both downloaded draft
assets match local bytes and GitHub's size/digest/state before publication.
Published as a prerelease, not latest/stable, at **2026-10-28 19:09:05 UTC**:
<https://github.com/komadorirobin/orbitui.koplugin/releases/tag/v0.1.0-beta.16>.

Both complete local interpreters pass 122 Python tests/four unchanged optional
source-pixel skips, all 83 root Lua files, 487 Bookshelf suites/zero failures/
three normal SQLite exclusions and all 13 SimpleUI files. Map 383; syntax 1,066;
all 43 catalogs validate. ALL 83 root suites also pass on the sealed package
under Lua and LuaJIT. No new failure waiver. Each manifest byte/hash/size is
compared against a Git archive of the exact candidate with only the reviewed
PO source-reference projection. Bootstrap/API 1, all 2,000 installed paths,
module map, source pins, fonts/artwork/assets stay unchanged. The only component
source change since public main is the documented nine-line optional SimpleUI
LRU runtime-cap setter. All 47 newly outgoing blobs exclude held artwork;
Gitleaks scans seven commits without leaks.

Public package: **8,781,021 bytes**, expanded **25,632,378 bytes**, 2,066 ZIP
entries, 1,999 manifest inventory files plus manifest. SHA-256:
`a9a1b6f6a36376b11091f195f2a0230208898909b483914c4cddd0e80d4aff98`.
Compared with unchanged Beta 15: **6.39% smaller ZIP / 12.64% smaller expanded**.
All languages/messages, licenses, images and fonts remain; real installed
storage savings depend on the device's obsolete code snapshots. No device
speed or memory improvement is measured by this comparison.

Native real-public-Beta-5/9/14/15 installer checks pass: full inventory extraction
with pinned KOReader libarchive/SHA, missing-module rejection, activation/restart/
code rollback, truncated-download recovery and external snapshot/restart/persistent
rollback. Real-file obsolete-code interruption/reload/resume and protection of
active/rollback/unknown/modified/user data pass too. After publication, anonymous
API and both public asset downloads match the reviewed bytes. Actual application
HTTP/TLS discovery and public-byte OTA from Beta 9/15 pass the same native and
recovery scenarios. Preview selects Beta 16; stable remains unchanged (no stable
release). All 70 previous public release records/assets and all earlier remote
tag refs are checked unchanged, excluding mutable download counts.

Test-only JSON/LuaSocket/LuaSec are built under the ignored evidence folder,
not globally installed or shipped; the old Lua-CJSON test source has a local
LuaJIT compatibility guard. The optional native filesystem shim is also confined
to test fixtures. No reader or user data is touched. Evidence:
`test-results/beta16-20261028/` (complete/full/sealed logs, package/source audit,
native and live older-installer logs, CI results, draft/public metadata/downloads,
channel and immutability checks). Follow-up verification docs do not rebuild or
replace the tagged/public ZIP. The prerelease retains open physical Boox/Bigme
UI, native image-pressure, performance, storage/power-cut and updater-dialog
acceptance. Existing behaviour is still default; Adaptive/Responsive remain opt-in.

## 2026-10-29 — Category-card settings start (local, not released)

The user requests "Börja med Inställningsstart med stora, tydliga kategorikort"
after the read-only Bookshelf-OS comparison. Work starts clean at `fe93bb39` on
`feature/settings-start-cards-20261029`. Scope is ONLY the OrbitUI settings start,
not the reader toolbar/font menu, light/Wi-Fi popovers or a global KOReader menu
replacement. No new upstream import, push, VERSION bump, tag or release.

The five existing category IDs gain static localized summaries and existing
Material SVG icons. Home remains Home/Hem (SimpleUI). The existing LibraryModal
provides grid gestures, pagination, key/footer focus, keyboard/close cleanup and
repaint, without global class or private-upvalue modification. Its only source
change is a four-line read-only `gridGap()` accessor, so measured card content
uses its exact initialized grid spacing across later DPI changes. No Bookshelf-OS
implementation, icons, fonts or extra plugin is imported; this is an independent
presentation over OrbitUI's existing menu routes. All runtime paths and source
pins/bootstrap/artwork remain; settings/progress/caches/providers are untouched.

Measured wrapped labels/descriptions and focus-ring space determine card height,
column count and page size. Narrow/large-text configurations use one column;
short screens page. The old complete list is an explicit option and the fallback
for unusable geometry/missing UI. Its Back link and category Back return to cards;
search Cancel from cards returns there and results keep their query Back route.
Opening any newer settings destination closes the old root and invalidates stale
root/search/deferred-library callbacks. Native submenus, scopes, preference writers
and public list-building APIs remain unchanged. No current values, credentials,
provider menus or book queries are needed to render the start.

Eleven targeted tests run the real complete native modal and adapter over stubbed
native widgets/fonts; 36 SV/EN size/scale fixtures per interpreter verify bounds,
page reachability and unclipped proxy text, including Bigme native portrait and
landscape. The first matrix run caught initialized-modal spacing versus later DPI
spacing drift; the read-only accessor fixes it. Existing settings/search/native
checkbox tests remain. Final full/sealed/package verification follows below.
These checks do not establish actual KOReader shaping/e-ink/touch, rotation/sleep
or the underlying Boox/Bigme reader/profile lifecycle; physical acceptance stays
open. Public Beta 16 remains immutable and is not replaced by a development ZIP.

### Final local card-start verification

Implementation/package candidate `8133c7aba6260d5e018564f955e72f7b6e8a0ff5`.
Complete sequential Lua/LuaJIT gates pass 122 Python tests/four unchanged optional
source-pixel skips, 84 root files, 487 Bookshelf suites/zero failures/three normal
SQLite exclusions and all 13 SimpleUI files. Map 383, syntax 1,067, catalogs
43/zero failures. All 84 root suites rerun on final sealed bytes under BOTH
interpreters, including the final eleven start-card/search/touch/key/rotation/
geometry cases and retained settings/native control/deferred-library tests.
No new skip or failure waiver. The final sealed rerun covers the search Cancel
and stale-dialog guard refinements made after the first Lua root-file phase.

Every package byte equals the exact committed Git-archive source after only the
approved PO projection; inventory hashes/sizes/checksum agree. Same 1,999 files
plus manifest/all 2,000 installed API-1 paths, 2,066 ZIP entries. No bootstrap,
VERSION, source pin/map, asset, artwork/font or license change. The four-line
read-only modal grid-gap accessor is the only component source change. All nine
new outgoing blobs exclude held artwork and the source commit passes Gitleaks.
Local ZIP **8,788,882 bytes**, expanded **25,656,913 bytes**, SHA-256
`1c404bb6814103ad523d3b933dbe264ea9a85e6a160f8e65246707bfdc39279f`.
This is 7,861 ZIP bytes above the unchanged public Beta 16, with no new path.

The actual public Beta 15 installer passes local full-package native libarchive/
SHA validation, missing-module rejection, activation/restart/rollback, truncated
recovery and external snapshot/restart/persistent rollback. Real-file obsolete
cleanup interruption/reload/resume retains active/rollback/unknown/modified/user
data. These isolated fixtures use the existing pinned native references/POSIX
shim, not an installed reader or live new release. The cached public Beta 16 ZIP
digest is unchanged. Evidence: `test-results/settings-start-20261029/` (full Lua/
LuaJIT/translation logs, complete sealed rerun, package/source/history audit,
Gitleaks and native OTA log). Verification-only follow-up documentation does not
rebuild the tested ZIP. No push, tag, release, production OTA or reader install;
physical SV/EN shaping/layout/touch/night/rotation/sleep acceptance stays open.

## 2026-10-30 — Reviewed upstream merge and standing main push (no release)

User requests "Merga upstream". Standing authorization includes an audited,
verified fast-forward push to `origin/main`, not a version/tag/release/OTA.
Start clean at `7083c8a120c62e1c950edd4f1135eee42dc0e478` on
`maintenance/upstream-20261030`, retaining the two local category-card commits
`8133c7ab` / `7083c8a1`. Public main is `fe93bb391f7de9bc2d87eb7fb731cc5c9990bee9`.

Reviewed/imported exact branches:

- Bookshelf master `d07905ba932e09044827aadf480c188a5d324b96` →
  `ee84a8fe1621171c00df91c41dee76b9ed07028c`, six commits, four issue-form/workflow
  files only. Unsquashed import `39e28383`; no Bookshelf runtime change. The
  existing read-only LibraryModal grid-gap accessor remains.
- SimpleUI main `22d5a3d2dd7be4651e718eb49027d82f68b3ace7` →
  `257c26d6685ced4fc2e895f98287b5f16f1d4f5e`, all 14 commits / 82 net paths.
  Unsquashed import `f339c492`. Latest published releases remain Bookshelf 6.0.4
  and SimpleUI 3.0.1; branch follow-ups, not new release tags, are reviewed here.

C01-C10 review and semantic decisions (C11 has no native runtime delta):

- Import optional hidden menu items, grid Quick Actions (up to 7×4), six-column
  cover modules, page-turn statistics/odometer, scrollable long action-sheet
  messages, Critter global defaults/quick-panel/games/quotes/voices and platform
  Bluetooth follow-ups. Existing layout/defaults remain. Page turns count
  positive-duration records (including rereads), not unique rendered/book pages.
- Menu hiding protects shared OrbitUI settings and Quick Settings, restores
  native order and cancels snapshots on last-owner release. Snapshots use static
  text/IDs, never evaluate dynamic current-value/provider callbacks. Cabinet
  ownership also updates hidden copied descriptors, retaining exact fast shelf
  return, opt-out, stale guards and teardown. No new reader or sync owner.
- Covered boot listing retains guarded Home failure fallback. Idle work requires
  the same owner/FM/Home/navigation generation, no reader/suspend/exit; folder
  warming is one visible entry per tick, max 64, cancelled on chooser changes.
  CoverFinder's new no-mandatory-text optimization restores the exact previous
  instance callback, dummy and filter even after error. Real device latency and
  RAM benefits are unmeasured.
- Keep Android's Device Bluetooth API before platform fallbacks; unavailable
  Kindle does not appear supported. Preserve native safe-mode Android covers.
  Raw Critter alpha scanning retains pixel/stride ownership and a non-FFI path;
  embedded Hazel still uses native image-data decoding and exact PNG bytes.
- Do NOT activate upstream's patch-disable dialogue/rename implementation.
  Both compatibility module entry points remain read-only in the host, including
  legacy aliases. MAL, BookOrbit, Patch Manager and arbitrary user patches remain.
- The upstream migration-extraction refactor is deliberately deferred: retain
  the existing main-file copy/retry/deferral/first-run implementation, not the
  unadapted replacement's old deletions/default overrides. Add only guarded,
  retryable v14 default copies. Saved per-screen Critter pick/style/source/topics/
  reactions/decor remain effective and editable; global controls supply defaults.
  Prefix-local phrases cannot overwrite another screen's presentation. Panel
  suggestion callbacks validate reader/navigation; root release is idempotent.
- Plural parser imports header/boolean/nested-ternary fixes and additionally
  handles enclosing parentheses used by real Russian/Polish/Czech/Lithuanian
  headers. Existing global gettext remains untouched. 352 Swedish empty/new
  messages are completed, including visible new controls and games. All original
  catalog languages remain; this is not a claim of complete upstream prose
  translation in every locale.

Conflicts: CoverFinder combines callback optimization with exact original-field
restoration; Home boot combines guarded Home loading/full repaint with safe
deferred listing. Main keeps the reviewed migration implementation as above.
Japanese/Korean/Swedish/Vietnamese PO conflicts are reconciled by message identity:
upstream references/new phrases, retained actual translations and correct
single-form plurals. Remove one duplicate Swedish Row entry introduced by the
new action-grid message. No test baseline or failure allowance is expanded.

API-1 compatibility plan: thirteen new Lua source modules stay tracked complete
and export-ignore only their separate installed paths. The existing generated
module registry carries exact source strings in metatable metadata, preserving
the old string-valued path iteration API. Canonical loader compilation is lazy;
real files and userpatch preload win, real parse errors cannot silently fall
back, and legacy aliases share the canonical instance. No source extraction,
eager module execution, old asset/language/license deletion, new installed path,
bootstrap/API/file-limit change or new external dependency. Pin both reviewed
upstream SHAs; regenerate the map from 383 to 396 canonical paths. The sealed
checker verifies all thirteen exact source bytes/identities/syntax, while full
source/manifest and old-path equality audits remain mandatory.

Tests added/extended: 18 October 30 merge cases, runtime loader/patch guard cases,
hidden-cabinet actual shared menu handling, native-window API boundary and prior
finished-gate memoization boundary. Existing category-card, Home, cover, navigation,
settings, series/bindings/ornaments and external-owner suites remain. Supplemental
actual SQLite validates repeated-page turns versus distinct pages and duration.
Final full interpreter/sealed/package/native/history/CI evidence follows below.
Physical Boox/Bigme fonts/touch/D-pad/night/rotation/sleep/reader-profile/cover/
startup and native-image pressure acceptance remains open. No reader install or
user data/settings/credentials/artwork change; public Beta 16 is immutable and
VERSION stays Beta 16 solely for local development validation.

### Final local verification before push

Final source/package candidate: `3b47b194710d0169de7c0325ca5eb3fde1736dcd`.
Implementation `2573a869` is followed by test-only `53df3a9f` (sealed reader must
return one source value, not assert's additional diagnostic argument) and
`3b47b194` (explicit global/Home/quick-panel Critter scope, including its new
regression). The complete final sequential `scripts/test.sh` Lua and LuaJIT runs
pass: 122 Python tests/four unchanged optional source-pixel skips, all 85 root
Lua files, 487 Bookshelf suites/zero failures/three normal SQLite exclusions and
all 13 SimpleUI files. Map 396; LuaJIT syntax 1,081; all 43 catalogs validate.
All 85 root files ALSO pass on the final sealed bytes under both interpreters,
including 18 merge, 24 native-menu and eleven category-card cases. No new failure
waiver. The early harness/API-boundary and source-copy mistakes caught during
development are corrected; the final gate has no remaining failure.

Actual SQLite additionally verifies repeated page turns versus distinct pages
and positive-duration totals. Complete minimum-v2025.08 ReaderMenu plus the
previous pinned official ReaderMenu pass the expanded 24-case actual-menu
supplement. Native UI/font/engine boundaries remain stubbed, not device evidence.

Local development ZIP: **8,943,741 bytes**, expanded **26,251,910 bytes**,
2,066 entries, same 1,999 inventory files plus manifest/all 2,000 API-1 paths.
SHA-256 `2ca3ec818d82e3a14795902e172a8586d84e7e4277087be8aecfe852baf4c0ca`.
Every byte equals the exact candidate Git archive after only the approved PO
reference-comment projection; manifest sizes/hashes and checksum agree. Sealed
module checks verify all thirteen embedded Lua sources against tracked originals.
Bootstrap/entry/VERSION/fonts/icons/artwork and all old installed paths remain.
All 222 newly outgoing candidate blobs exclude held artwork; Gitleaks scans all
25 non-merge commits without leaks. Final documentation/history is re-audited
before push. Public Beta 15/16 cached ZIP digests remain unchanged.

Actual public Beta 15's older installer accepts the final local package with
native pinned KOReader libarchive/SHA: complete inventory extraction, missing-
module rejection, activation/restart/code rollback, truncated recovery, external
snapshot/restart/persistent rollback and interrupted obsolete-code cleanup/resume
with active/rollback/unknown/modified/user data retained. This is an isolated
macOS POSIX-shim fixture, not live discovery of a new release or a physical reader.
No actual user data was removed; only generated obsolete-runtime test fixtures.

Evidence: `test-results/upstream-20261030/` (`final-lua.log`, `final-luajit.log`,
`translations.log`, `sealed.log`, package/source/path/history audit, Gitleaks,
native-menu/SQLite and native OTA logs). Follow-up verification documentation
does not rebuild this ZIP. VERSION/public Beta 16 stays immutable; no tag,
release, production OTA or installed device change is authorized. Physical
acceptance and measured startup/memory gains remain open. Main CI/watch results
are checked after the standing audited push; publication still requires a
separate explicit request.

## 2026-10-30 — local Bookshelf-OS follow-up: shared quick controls

Request: “Gå vidare med nästa högprioriterade grej från Bookshelf-OS-listan ovan”.
Read-only retrieval of this thread's original review identifies small light/
Wi-Fi/battery/time menus as the remaining high-priority item after category
cards. The other ideas (reader settings/font preview, optional reader toolbar,
extra shelf modules) are not included. Work starts clean at public main
`44316d3e98bb53f63c9545eb4b9f123fc763b274` on
`feature/quick-controls-20261030`. No push/publication/version/tag is requested.

Independent implementation in existing `adapters/orbitui_navbar.lua`:

- Small anchored core ButtonDialogs, one instance at a time, share four
  capability-gated destinations, explicit Refresh and native Back/outside/Close.
  Existing SimpleUI Slider/Caption/step-control widgets retain real PowerD
  ranges, warmth conversion and readback; drag refresh stays in the slider
  region, without direct caption painting into another owner's screen buffer.
  Short screens retain native advanced light settings rather than clipped
  added widgets. Native night-mode event and advanced light dialog remain.
- Wi-Fi reads only an already-loaded core manager. Cold require could perform
  automatic restore, so even that is forbidden on opening status. No scanning,
  connect attempt, fabricated network event or optimistic connection claim.
  Android opens system Wi-Fi settings; absent toggle capability never turns
  core's generic `true` shim into a Connected label. Other supported devices
  delegate to the original core toggle prompt/network chooser on explicit tap.
- Battery/time use local status and existing enabled battery-statistics/reading-
  calendar owners. Unknown/unsupported/error values stay unknown/unavailable.
  No reading database query/provider/network work during paint or new poller.
- Status taps default OFF; existing bars/layouts/choices are untouched. A
  searchable Navigation > Quick controls page and addable in-place quick action
  expose the same UI. All owned labels/help/error messages have SV/EN text.
- Home's item key and optional measured item-widget hook preserve native
  label references/in-place refresh, spacing and long presses. Painted owner,
  custom FM corner action, navigation/modal/geometry/sleep checks guard taps.
  Bookshelf's ordinary hero and micro status use native strip geometry; custom
  token layouts are not parsed into guessed icon hit regions. A four-line
  optional seam runs only after user gestures and child controls; full-screen
  tap-to-restore, page dots and job Stop keep priority. Shared detail cards do
  not acquire shelf controls. Reader return/profiles/sync owners remain intact.
- Dialog close, replacement, owner/navigation changes, rotation, sleep and host
  teardown invalidate callbacks. Lifecycle observation does not consume events
  or replace global menu, `require`, gettext, DataStorage or preload priority.

No Bookshelf-OS code/assets/plugins are imported. Source inspiration remains
https://github.com/taiminator/Bookshelf-OS/releases/tag/main (read-only review),
not an additional embedded component or upstream pin. Native API inspection:
official KOReader `v2025.08` ButtonDialog/MovableContainer/InputContainer,
FrontlightWidget, NetworkMgr and battery/statistics plugin sources, retained in
ignored `test-results/quick-controls-20261030/native/`. Added logic lives in an
existing installed path; source pins, bootstrap/API 1, VERSION Beta 16, artwork,
fonts, all locales and all public release/tag assets remain unchanged.

Verification: source/package candidate `493775af38b8fea747b8a173356a3f7fa6207d9a`
(implementation `845459e5`, followed by the stale-tap-before-custom-gesture
guard). Both complete sequential `scripts/test.sh` interpreter gates pass:
122 Python tests/four unchanged optional source-pixel skips, 86 root Lua files,
487 Bookshelf suites/zero failures/three normal SQLite exclusions, and all 13
SimpleUI files. Module map 396, syntax 1,082; all 43 catalogs pass without
baseline/new failures. The final small guard is additionally covered by every
root suite freshly executed on the final sealed candidate under both interpreters.

Twenty-two new cases pass, including actual complete Topbar/Slider/Caption
modules and the native focus rows. Optional whole official ButtonDialog runs
pass with both interpreters at minimum `v2025.08` and observed official master
`801277394b7fdb77da5580459a9827e9d95e95a4`; widget/font/drawing boundaries remain
stubbed. These are not rendered-screen, emulator or actual hardware tests.

Development-only ZIP SHA-256
`3eda2022536d72d188a87c9612634bee362a052d9bb2abbb23b261e4c8ff7aeb`;
8,955,558 bytes, 26,289,148 expanded, 2,066 entries. Every inventory file equals
the clean candidate source after the existing narrow PO-comment projection;
all manifest sizes/hashes pass. Exactly the same 1,999 inventory paths plus
manifest/all 2,000 API-1 installed paths as public Beta 16; bootstrap, assets,
fonts, module registry, VERSION and pins unchanged. The two explicitly recorded
component seams are the only component edits. Compared with the previous local
October 30 build this adds 11,817 ZIP bytes, not another resource bundle.

All 16 outgoing source-candidate blobs exclude the held bitmap; Gitleaks scans
both non-merge commits without leaks. Actual public Beta 15's older installer
passes native libarchive/SHA extraction, complete inventory, missing-module
rejection, activation/restart/code rollback, truncated recovery, external
snapshot/restart/persistent rollback, interrupted obsolete-code cleanup/resume
and retention of active/rollback/unknown/modified/user data. This isolated macOS
POSIX-shim fixture is not public discovery of a new release or a device install.
Only generated obsolete-runtime fixtures are removed by those tests.

Evidence: ignored `test-results/quick-controls-20261030/` (`verified-lua.log`,
`verified-luajit.log`, translations, sealed-final, minimum/current native-dialog
logs, native-ota-final, exact audit and Gitleaks). Follow-up verification docs do
not rebuild this same-version development ZIP. Do not replace the public Beta
16 asset with it. No push, new tag, release, production OTA or device mutation.

No physical reader or actual user data is changed; Boox/Bigme fonts, layout,
touch/D-pad, hardware/system return, day/night underlay and lifecycle acceptance
remain open. Headless results must not be described as measured device gains.

## 2026-10-30 — Beta 17 publication request

User explicitly requests “Då går vu vidare med push och publicering etc” after
being told quick controls are local and need a test release for screenshots.
Start clean at `b83c2175` on `release/quick-controls-beta17-20261030`; public main
is `44316d3e98bb53f63c9545eb4b9f123fc763b274`, public Beta 16 remains unchanged.
Publish the approved quick controls, category cards and already-reviewed October
30 upstream imports. No new import/pin advance or further reader-UI feature.

VERSION advances to `0.1.0-beta.17`; bilingual notes/activation/rollback/device
gaps use existing `docs/OTA.md` and the release body, not a new installed path.
README download/store links select the new explicit prerelease. Status-field
taps default off; saved bars/layouts, profiles/chips, Android covers, fast reader
return and external BookOrbit/MAL/patch ownership remain. Bootstrap/API 1,
assets/fonts/languages and all 2,000 installed paths are retained. Core/adapters/
components runtime is unchanged from the reviewed local implementation.

Versioned test/package/source/history/artwork/secret audits, native older-
installer/recovery checks, exact draft assets and main/tag CI precede publishing.
Anonymous public-byte/channel/native OTA and immutable-old-release checks follow.
Exact candidate/results are recorded after verification; no physical-device
acceptance is implied. All existing public tag/asset bytes remain immutable.

### Beta 17 verified publication result

Candidate/tag `ab2e0bd747bd9ee571ac65722d8af076100a1665` is pushed to main and
published as prerelease `v0.1.0-beta.17` at **2026-10-30 09:38:55 UTC**. Release
ID `428851776`, assets `691614505` (ZIP) and `691614508` (checksum). The draft
was recovered by its existing ID after the by-tag draft read returned 404;
it was not recreated. Both authenticated draft downloads equal the tested
local files and API digests. Publication explicitly keeps `make_latest=false`.

Both complete sequential Lua/LuaJIT gates pass on the versioned tree: 122 Python
tests/four unchanged optional source-pixel skips, all 86 root Lua files, 487
Bookshelf suites/zero failures/three normal SQLite exclusions and all 13 SimpleUI
files. Map 396, syntax 1,082 and 43 catalogs/zero baseline/new failures. Every
root suite also passes on sealed bytes under both interpreters. The complete
current native ButtonDialog supplement passes 22 quick-control cases; the
complete minimum ReaderMenu passes 24 reader-return cases. Prior minimum/current
native module evidence remains applicable because feature runtime is unchanged.

Versioned local and anonymous public ZIP SHA-256:
`8767d8ed569529f8b8bba779140f5e8df894b9169a36d83b7c116caa80cbc4ae`.
8,959,367 ZIP bytes, 26,300,406 expanded, 2,066 entries, 1,999 inventoried files
plus manifest/all 2,000 API-1 paths. Every manifest hash/size equals the clean
candidate source after only the existing PO-comment projection. Same public
Beta 16 installed path set; bootstrap/assets/fonts/languages/pins are retained.
No new runtime file or source change is introduced for publication. All 25
outgoing candidate blobs exclude the held bitmap; Gitleaks scans four non-merge
commits without leaks. Verification-only follow-up docs are audited separately
before push, without rebuilding or replacing this tagged/public ZIP.

Actual public Beta 5/9/15/16 installers pass complete native libarchive/SHA
inventory extraction, missing-module rejection, activation/restart/code rollback,
truncated recovery, external snapshot/restart/persistent rollback and interrupted
obsolete-runtime cleanup/resume with active/rollback/unknown/modified/user data
kept. Isolated macOS POSIX-shim fixtures remove generated obsolete code only;
no installed reader or actual user data is touched.

Main CI `41034381766` and exact-tag CI `41034383748` pass both interpreter jobs,
translation/package and native OTA checks. Existing Node/Ubuntu migration
annotations are warnings, not failed gates. Anonymous API/asset downloads equal
both local files and API digests exactly. Live real LuaSocket/LuaSec application
TLS from actual Beta 9/16 passes public release discovery/download and all native
OTA/recovery phases. This reuses isolated test-only dependencies from Beta 16;
no runtime dependency or global library is installed.

Preview selects Beta 17; stable remains absent/unchanged. Immutable checks cover
all **71 previous public releases/assets** and every previous remote tag ref;
only the new annotated Beta 17 tag/ref and release are added. Old Beta 16's ZIP
SHA remains `a9a1b6f6a36376b11091f195f2a0230208898909b483914c4cddd0e80d4aff98`.

Evidence: ignored `test-results/beta17-20261030/`: full-lua/full-luajit,
translations, sealed, native-beta5/9/15/16, native-current-dialog/reader-menu,
package/source/history and draft/public audits, Gitleaks, main/tag CI JSON/watch,
channel-before/public, live-beta9/16, immutable release/tag snapshots and logs.
Physical SV/EN fonts/touch/focus, light/warmth, Android system return, colour/
night/underlay and reader/rotation/suspend/update acceptance remains open.
The beta is published for that test; no stable/device-performance claim is made.

## 2026-10-30 — Local quick-control device-regression fixes (no publication)

User approves local correction of the two confirmed Beta 17 input/dialog faults,
explicitly leaving push/publication for later. Start clean at `f97d9bd0` on
`fix/quick-controls-input-20261030`. No upstream fetch/import, source-pin advance,
version bump, tag, release or production OTA change is requested or performed.

Device reports expose two interactions omitted by the original boundary tests:
Home's parent-first priority menu zone handles the status tap before its child
cell, and automatic NativeSheets conversion replaces the unanchored ButtonDialog
by an action-sheet wrapper that the exact topmost-dialog guard correctly rejects.
Tabs, Wi-Fi and even Close then silently stop. The expanded regression first
fails with a consumed menu tap on Beta 17; with only that fix it fails again at
the real NativeSheets replacement. Both failures pass after the separate fixes.

Keep C02/C04/C06/C07/C10: a three-line optional `sui_core.beforeGesture` seam
dispatches host chrome before native parent zones. The shared adapter searches
only the currently mounted topbar, at bounded depth, for current painted opted-in
Home/custom-screen cells. Configured FM corner gestures, holds/swipes, blank menu
areas, touch-input disabling and native FM/other-host routing are retained.
Dormant status wrappers read the flag live; toggling no longer invalidates or
rebuilds books/providers. The shared dialogs set documented `sui_native=true`,
retaining real native identity instead of relaxing lifecycle/navigation/modal
guards. Ordinary dialogs still convert to sheets. No new UI strings, artwork,
runtime path, polling/network/provider work, settings migration or hardware API.

The Bigme b7/hibreak lighting report is separate: light fails with OrbitUI
disabled and the user reports no working compatibility-test choice. Supplied
test.log identifies `bigme/hibreak` on MT6877; Generic is selected and the Onyx
test cannot find `android.onyx.hardware.DeviceController`. No guessed sysfs/API
write, root/ADB permission change or hardware-support claim is part of this fix.

Twenty-eight focused cases pass under both interpreters, including whole Core,
Topbar/Slider and actual NativeSheets plus a positive ordinary-sheet conversion.
Optional whole official minimum/current InputContainer/WidgetContainer and
ButtonDialog supplements pass with Lua and LuaJIT. Native fonts, physical touch,
Android/system return and device lifecycle still require retesting on Boox/Bigme.
Both complete sequential `scripts/test.sh` interpreter gates pass: 122 Python
tests/four unchanged optional source-pixel skips, 86 root Lua files, 487 Bookshelf
suites/zero failures/three normal SQLite exclusions, all 13 SimpleUI files,
module map 396 and syntax 1,082. All 43 translation catalogs pass. Focused and
minimum/current native supplements are rerun on the final source; final source/
sealed-package evidence follows. A development ZIP is not approval to replace
the public Beta 17 asset or install on an unattended device.

### Local verified result

Source/package candidate `c1fe57df81d0efb38e3609a4902bb4220b1022ea` is committed
locally. Both complete sequential gates above pass. After the final guard-order
and negative-fixture checks, every one of the 86 root Lua files is freshly rerun
under both interpreters; focused cases remain 28. Whole official minimum/current
InputContainer/WidgetContainer/ButtonDialog supplements pass under both, using
the actual Core priority owner and actual NativeSheets interceptor with an
ordinary-dialog conversion positive control. Native UI fonts, render/touch and
hardware APIs remain test boundaries, not claimed physical acceptance.

Development-only ZIP SHA-256:
`2ccca671a32ac5a74f8f0042bd695892051d2d9b34cbb2c95d356ef7d71ce9c7`.
8,964,450 ZIP bytes, 26,316,699 expanded; 2,066 entries, 1,999 inventory records
plus manifest/all 2,000 API-1 installed paths. Every record hash/size matches the
exact clean candidate source with only the existing PO-comment projection.
The installed path set equals public Beta 17; VERSION, pins, bootstrap, entry
files, module registry and all assets are unchanged. Both interpreters pass all
28 quick-control cases on extracted sealed bytes, also with current native
input/dialog boundaries. This is local verification, not a public OTA build.

The previous local dist files were copied into this run's `previous-dist/`
before packaging; their ZIP still has the immutable public Beta 17 digest
`8767d8ed569529f8b8bba779140f5e8df894b9169a36d83b7c116caa80cbc4ae`.
No public asset/tag is replaced. The exact scope audit permits only the two
chrome adapters, the three-line component seam, the existing regression file
and four existing documents. Held artwork is absent from every changed blob;
Gitleaks reports no leaks in the new source commit. Verification-only follow-up
docs do not rebuild this same-version package; runtime remains exactly c1fe57df.

Evidence: ignored `test-results/quick-controls-input-20261030/`: full-lua/
full-luajit, final-root-lua/luajit, focused and minimum/current native logs,
translations, package, audit.py/audit.json, extracted sealed/sealed-native logs,
previous-dist and Gitleaks. No new dependency, push, tag, release, production OTA
or reader/user-data mutation. Boox/Bigme retesting remains required.

## 2026-10-30 — Beta 18 publication request

After the status audit identified one functional quick-control fix and one
verification commit ahead of public main, the user explicitly requests “Pusha i
alla fall nästa beta”. This authorizes push and publication as a new prerelease,
superseding the earlier local-only restriction. Start clean at `e2f1aa32` on
`release/quick-controls-beta18-20261030`; public main is `f97d9bd0`.

Include reviewed source `c1fe57df` without additional runtime changes: current
painted Home status routing, live opt-in and native quick-dialog identity.
Keep C02/C04/C06/C07/C10 and exact modal/lifecycle ownership. VERSION advances
to `0.1.0-beta.18`; SV/EN notes use existing OTA.md, not a new installed path.
No upstream import/pin advance, bootstrap/API change, artwork/fonts/language
removal, settings/reading-data change or Bigme hardware driver. That optional
driver is already published separately through Ereader and its own repository.

Publication is gated on both complete interpreter suites, translations, a clean
committed sealed package, exact source/path/history/artwork/secret checks,
native older-installer/recovery tests, CI and verified draft downloads. Verify
anonymous public bytes, channel selection and live native OTA after publishing;
all previous releases/tags/assets remain immutable. Physical Boox/Bigme input,
Android system return, light behavior and lifecycle acceptance remains open.

### Beta 18 verified publication result

Candidate/tag `7c0f705783fbbbf34ce07e35d9aefbb1f6b358c5` is pushed to main and
published as prerelease `v0.1.0-beta.18` at **2026-10-30 16:31:24 UTC**. Release
ID `429253357`, assets `692699835` (ZIP) and `692699836` (checksum). Draft and
anonymous public downloads equal the tested local files and GitHub asset digests
exactly. Publication explicitly uses `make_latest=false`; stable remains absent.

Both complete sequential Lua/LuaJIT gates pass: 122 Python/four unchanged optional
source-pixel skips, all 86 root Lua files, 487 Bookshelf suites/zero failures/three
normal SQLite exclusions and 13 SimpleUI files. Map 396, syntax 1,082 and all
43 catalogs pass. The first local invocation stopped on five missing-Pillow
imports; an isolated ignored Python environment supplies Pillow and both full
gates are rerun successfully. No test exclusion or product change masks this.
Every root suite also passes on sealed bytes under both interpreters. All 28
quick-control cases pass with complete official minimum/current native input
and ButtonDialog owners, actual Core/NativeSheets and an ordinary-sheet positive
control. Main/tag CI `41089949928`/`41089950111` are green; existing Node/Ubuntu
migration annotations remain warnings, not failed release gates.

Public/local ZIP SHA-256:
`9205d218043989cbbd89aac90a6b6df8305f3f587c05efa2602f28cdb616ce27`.
8,967,453 ZIP bytes, 26,326,308 expanded; 2,066 entries, 1,999 manifest records
plus manifest/all 2,000 installed API-1 paths. Every record equals the exact
candidate Git archive after only the existing PO-comment projection. Installed
paths equal Beta 17. Runtime matches reviewed `c1fe57df`; assets/fonts/languages,
bootstrap/entry/API and upstream pins are unchanged. All 17 outgoing candidate
blobs exclude held artwork; Gitleaks scans three commits without leaks.

Actual public Beta 5/9/17 installers pass complete native libarchive/SHA
extraction, missing-module rejection, activation/restart/code rollback,
truncated-download recovery, external snapshot/restart/persistent rollback and
interrupted obsolete-runtime cleanup/resume with active/rollback/unknown/
modified/user data retained. Anonymous live LuaSocket/LuaSec application TLS
from Beta 9/17 passes release discovery, download and every native OTA phase.
These isolated filesystem fixtures never touch an installed reader or user data.

Preview selects Beta 18; stable and all **72 previous releases/assets** and every
previous remote tag ref remain unchanged. Prior public Beta 17 digest remains
`8767d8ed569529f8b8bba779140f5e8df894b9169a36d83b7c116caa80cbc4ae`.
Only the new annotated Beta 18 ref/release/assets are added. Evidence is in
ignored `test-results/beta18-20261030/`: complete/full/sealed/native-owner logs,
translations, package/source/history audits, Gitleaks, exact CI metadata/watch,
draft/public metadata/downloads, immutable snapshots, channel and live-OTA logs.
Verification-only docs are audited separately before pushing and do not rebuild
or replace the tagged/public ZIP. Physical Boox/Bigme touch, Android return,
hardware light behavior, rendering, rotation and suspend acceptance remains open.

## 2026-10-30 evening — Reviewed SimpleUI follow-up (merge/push, no release)

User requests "Merga upstream". Start clean at public main `70fc3473` on
`maintenance/upstream-20261030-evening`. Standing approval includes a verified,
audited main push, not a version bump, tag, release or production OTA change.
Public Beta 18 stays immutable. Separate Bigme frontlight and reader-header
userpatches remain externally owned and are not imported into OrbitUI.

Exact review: Bookshelf `ee84a8fe1621171c00df91c41dee76b9ed07028c` is unchanged;
SimpleUI `257c26d6685ced4fc2e895f98287b5f16f1d4f5e` →
`7a605bbc261196fa65609adf26f59c77a4d966a7`, all 18 incoming commits / 18 net
paths. Latest releases are SimpleUI 3.0.2 and Bookshelf 6.0.4. The 3.0.2 release
notes mostly describe code already integrated earlier today; this is the actual
remaining branch delta, not a second import of those features. The penultimate
commit's Home-stat chart is removed in the final incoming commit: retain only
the final Reading Insights implementation. No new dependencies or runtime paths.
Unsquashed subtree merge `6c3b93243c17bb065647a4632c9b7102d9fc5680` is separate
from host adaptations. Preserve original fork provenance in sources.json.

C01-C11 review and decisions:

- New Reading Insights "Books and pages" / "By month" card has an independent
  year picker, monthly finished-book and distinct-book/page/day totals, smooth
  separately scaled lines, RGB-preserving clipped strokes and shared accent
  shading. Month initials are UTF-8-aware. This does not rearrange or add cards
  to the user's dashboard, change annual goals or add a completion/sync writer.
- Fix two new failure sentinels: neither the provider nor the window may retain
  a failed activity read as false for the day/window. Add a successful-empty SQL
  sentinel, validate result rows and require complete finished-ledger reconciliation
  before sealing chart totals. Original finished-book list stays the first return;
  completeness is additive. Preserve partial closed-month reuse, full historical
  invalidation and future-year retry across rollover. No new settings/sidecar writer,
  cache deletion, DB migration or raw connection replacement.
- Adopt the recursive plural parser instead of our superseded text-to-Lua
  ternary workaround (the sole textual conflict). It handles enclosing/nested
  catalogue expressions, C numeric truth, arithmetic and zero plural indices
  without executing expression strings. Preserve native gettext ownership and
  test real Slavic headers plus malformed/executable text rejection.
- Import Custom Screen Dispatcher forwarding and passive-toast Home return.
  Keep our destination/displacement and navigation-generation guards, exact
  reader/profile return, opt-in quick-control input priority and native-dialog
  ownership. No new global require/gettext hooks or user-patch auto-disable.
- Upstream catalog additions retain every previously translated key: Czech
  +1,447, French +981/78 revised, Brazilian/European Portuguese +5 each. All
  existing languages remain. Supply the new monthly UI's Swedish labels/plurals;
  English stays the source fallback. No baseline validation exceptions added.
- Bookshelf series/bindings/ornaments, Android-safe cover extraction, BookOrbit,
  MAL, patch integration, scoped profiles/settings, assets and data paths are
  unchanged. Module map stays 396 and the same thirteen embedded sources; the
  API-1 bootstrap/2,000 installed-path limit stays unchanged.

New regression coverage: twelve focused Lua cases under both interpreters,
plus real SQLite for duplicate page turns across books/days, positive duration,
monthly boundaries and an empty year's sentinel. Cases include same-window DB
retry, incomplete finished ledger, partial/full cache invalidation, future-year
rollover, custom-screen dispatch success/error restoration, passive toast versus
modal/stale navigation, monotone zero-safe lines, RGB clipping and SV/EN labels.
Existing full suites, all catalogs, sealed/native owners and OTA/package/history
audits are required before push; final evidence is appended below.

Physical new Insights chart typography/colour/touch/year-picker, Boox/Bigme
custom actions, rotation and sleep acceptance remain open. No measured startup,
RAM or page-turn improvement is claimed; no installed reader is changed.

### Final local verification before the standing main push

Exact source/package candidate `b4332ea80f11b5b5284c0d5cdb45234546840383`
passes complete sequential `scripts/test.sh` runs under Lua and LuaJIT:
123 Python tests/four unchanged optional source-pixel skips, all 87 root Lua
files, 487 Bookshelf suites/zero failures/three normal SQLite exclusions and
all 13 SimpleUI files. Map 396, LuaJIT syntax 1,083; all 43 catalogs pass with
zero baseline failures or new exceptions. All 87 root files also pass on sealed
bytes under both interpreters, including the twelve new cases. All 28 quick-control
cases pass with whole minimum/current native input/dialog owners on sealed bytes.
The extra real SQLite test verifies actual monthly query semantics and emptiness.

Development-only ZIP: **9,009,542 bytes**, expanded **26,443,516 bytes**,
2,066 ZIP entries, identical 1,999 inventory files plus manifest / 2,000 API-1
installed paths. SHA-256
`1df23443b7539043c9f7a12f3eda652d3385c63fe932758b6580b215508c9bad`.
Every byte equals the exact candidate Git archive after only the approved PO
reference-comment transform; inventory sizes/hashes/checksum agree. Bootstrap,
entry files, VERSION, map, all Bookshelf bytes and all artwork/fonts/icons are
byte-identical to public Beta 18. All 45 newly outgoing blobs exclude held art;
Gitleaks scans all twelve non-merge outgoing commits with no leaks. Final
documentation history is re-audited before push. All 73 public releases/assets
and remote tag refs are unchanged; the preserved public Beta 18 digest is
`9205d218043989cbbd89aac90a6b6df8305f3f587c05efa2602f28cdb616ce27`.

Actual public Beta 17's older installer passes the complete native libarchive/
SHA test with the existing reviewed macOS POSIX test-only filesystem shim:
full inventory extraction, missing-module rejection, activation/restart/code
rollback, truncated download, external snapshot/restart/persistent rollback and
interrupted obsolete-runtime collection/resume with active/rollback/unknown/
modified/user files retained. Only generated test fixtures are changed, never
an installed device. No live public OTA is claimed for this unpublished build.

Evidence: ignored `test-results/upstream-20261030-evening/`, including complete
Lua/LuaJIT, sealed/native-owner, translations, package/audit, Gitleaks,
`native-posix-beta17.log`, immutable release/tag snapshots and the read-only
collector. Fresh collection shows zero missing commits for both tracked tips.
Verification-only docs do not rebuild or replace either this development ZIP
or any public ZIP. Main CI/watch is checked after push; physical acceptance and
measured runtime gains remain open. No version/tag/release/production OTA change.

## 2026-10-30 — explicitly authorized Beta 19 publication

The user requests "Publicera ny beta" after the verified main push. Prepare
`0.1.0-beta.19` from public `493eb05a` on
`release/search-collections-beta19-20261030`. This publishes the already-reviewed
shared-search/collection editor, inspiration monitoring and evening SimpleUI
merge; it does not import more upstream or alter Hardcover/edition behavior.
The current source pins, API-1 bootstrap, all 2,000 installed paths, artwork,
fonts, languages, existing data ownership and integrations remain unchanged.

Bilingual release notes are in OTA.md. Fresh full Lua/LuaJIT, translations,
clean-commit package, sealed suites/native owners, real older installers,
source/path/history/artwork/secret and exact draft/public byte checks are
required. Preserve every existing release/tag/asset; publish only a prerelease
on the preview channel. Physical Boox/Bigme search/collection/Insights, fonts,
touch/keyboard, paging, Save/Cancel, reader return, rotation and sleep acceptance
remain open. Automated gates are not a device or measured performance claim.
Evidence goes in ignored `test-results/beta19-20261030/`; append final results
without rebuilding or replacing the sealed release artifact.

### Beta 19 verified publication result

Exact candidate/annotated tag `89d23c78d5432f35cf14046ab78dc26de85ef13d` /
`v0.1.0-beta.19` is pushed to main and public at
https://github.com/komadorirobin/orbitui.koplugin/releases/tag/v0.1.0-beta.19,
published **2026-10-30 22:40:07 UTC**, prerelease true, draft false, not stable.
The only release-preparation changes are VERSION and existing bilingual release/
context/merge documentation; runtime bytes match reviewed public `493eb05a`.

Fresh sequential complete Lua and LuaJIT gates pass: 133 Python tests/four
unchanged optional source-pixel skips, 88 root Lua files, 487 Bookshelf suites/
zero failures/three normal SQLite exclusions and all 13 SimpleUI files. Map 396,
syntax 1,084 and all 43 catalogs pass. All sealed root suites pass under both
interpreters, plus all 28 quick-control cases with both minimum/current whole
native input/dialog owners. Main/tag CI **41139100244 / 41139100184** pass all
four jobs, translations, packaging and native OTA. Inherited Node/Ubuntu runner
deprecation warnings remain outside this release's scope.

Clean sealed ZIP: **9,024,426 bytes**, expanded **26,493,380 bytes**, 2,066 ZIP
entries, identical 1,999 inventory files plus manifest / 2,000 API-1 paths.
SHA-256 **`86b5ffc63ddbd820a1e335c8a8cb21651683edba1b336785057e9455a71d9e64`**.
Every runtime byte matches the exact candidate Git archive after only approved
PO reference-comment reduction. Inventory/checksum/hash/size agree; bootstrap,
entry files, artwork/fonts/languages/pins and reviewed runtime remain unchanged.
All four outgoing release-preparation blobs exclude held art; Gitleaks finds
no leaks. Verification-only documentation is separately re-audited before push.

Both authenticated draft downloads match sealed bytes and their GitHub digests/
sizes before publication. Both anonymous public downloads match afterward.
The original 73 releases/assets, 119 remote tag refs and public Beta 18 digest
`9205d218043989cbbd89aac90a6b6df8305f3f587c05efa2602f28cdb616ce27`
remain unchanged. Only annotated Beta 19 refs and its prerelease/assets are added.
Anonymous preview selection finds Beta 19; stable remains absent/unchanged.

Actual Beta 5/9/18 installers pass complete native libarchive/SHA extraction,
missing-module rejection, activation/restart/code rollback, truncated recovery,
external snapshot/restart/persistent rollback and interrupted obsolete-runtime
collection/resume retaining active/rollback/unknown/modified/user files. Actual
Beta 9 and 18 also pass anonymous real LuaSocket/LuaSec TLS discovery/download
and all phases using public bytes. The existing reviewed macOS POSIX shim and
isolated TLS dependencies are test-only, with only temporary fixture installs.

Evidence: ignored `test-results/beta19-20261030/`, including full/sealed/native/
live logs, catalogs, CI metadata, exact source/draft/public audits, Gitleaks,
anonymous channel checks and immutable release/tag snapshots. Verification-only
PROJECT_CONTEXT/TESTING/MERGE_LOG changes never rebuild or replace the artifact.
No installed reader, user data, Hardcover/edition behavior, hardware patch or
additional upstream pin is changed. Physical acceptance remains open as listed
above; automated tests are not a Bigme/Boox or measured speedup claim.

## 2026-10-31 — approved local night-mode correction

User reports Beta 19 photos: light wallpaper under inverted white heading/dock
and pagination, bright hero among dark cards, and rectangular corner islands.
After read-only diagnosis the user approves a local fix, not publication.
Branch `fix/night-mode-20261030` starts clean at public `3476ac93`.

The common runtime-only contrast policy lives in existing appearance files:
82% darkening of wallpaper follows Home's frame flag or a shelf's resolved
Light/Dark/Auto look. No saved day/night/theme/opacity choice or source bitmap is
rewritten. Optional host paint seams in both wallpaper modules shade destination
pixels only: full/partial/scratch/legacy paints and blur input before text/panel/
cover painting. Blur cache identities include the tone (both memory and derived
disk keys), so pinned Light/Dark cannot reuse the other tone. Raw wallpaper and
cover caches keep their original ownership; day pixels retain the native path.

The Android CBB ignores inversion for rect fills but native Lua rounded corners
honour it. Guard the entire host RGB rounded fill, not just its outline; restore
the exact inverse flag on exceptions. The existing native outline guard also
respects CBB-off, retaining software-only native inversion. Other platforms and
hardware inversion remain native. Home's day hero preference is retained but
night uses the same dark surface/light ink as neighbouring cards. The shared
dock's night opacity has a 90% runtime floor; resolve its native tone and ink
together, including over pinned Light, without mutating the shared surface or
day preference. Other bars retain their own appearance controls.

New tests cover whole component wallpaper owners and adapter/loader seams,
partial repairs, blur cache identity, saved-value/source preservation and the
dashboard hero across colour modes. An optional real KOReader-base C/Lua raster
supplement reproduces the unguarded corner defect, verifies corrected corner/
centre pixels at four rotations with CBB on/off, RGB/grey brightness and actual
blur/corner restore without changing source pixels. Native dependency pin is
`fe41d7698ad8a6a7caf794d9b601229009a34053`; compiled dependencies and evidence stay
in ignored `test-results/night-mode-20261030/`, never in the runtime package.

VERSION remains `0.1.0-beta.19`; source pins, API-1 bootstrap/all 2,000 installed
paths, artwork/fonts/languages and external BookOrbit/Hardcover/MAL/patch owners
are unchanged. Full interpreter/catalog/sealed/source/history/secret/native-OTA
checks are required before local handoff; record final results below. No GitHub
push, tag, release, installed device or production OTA is changed. Physical
three-view legibility, covers, pinned themes, day/night/day, rotation, reader
return and suspend/resume remain open; no measured speedup is claimed.

### Final local night-mode verification

Exact source/package candidate **`67bbe60c854fabb478dd74aae4da8feb2c1e9f83`**
passes both complete interpreter gates: 133 Python tests/four unchanged optional
source-pixel skips, 89 root Lua files, 487 Bookshelf suites/zero failures/three
normal SQLite exclusions and 13 SimpleUI files. Map 396, syntax 1,085 and all
43 catalogs pass. Fresh final sealed reruns execute all 89 root files under
both interpreters, including the final dock/hero changes; all 28 quick-control
cases pass with complete minimum/current native owners. All eleven native
night cases pass in Android and non-Android modes on sealed bytes: unguarded
negative control, corrected corners at four rotations/CBB on and off, RGB/grey
brightness, unchanged source pixels, real blur and partial restoration.

Development-only same-version ZIP: **9,030,547 bytes**, **26,511,573 expanded**,
2,066 ZIP entries, identical 1,999 manifest records plus manifest / 2,000 API-1
paths. SHA-256
**`d3ff1d7c5717b5a2e0cfa40d8cbfd09f3e6a38e2106432966a9e500b17bbae3f`**.
Every byte equals the exact candidate Git archive after only approved PO
reference-comment reduction; inventory/hash/size/checksum agree. Changes are
restricted to the reviewed seven runtime paths, tests and existing documents.
Bootstrap/entry/version/source pins/artwork/fonts/languages remain unchanged.
All fourteen outgoing implementation blobs exclude held art; Gitleaks reports
no leaks. Verification-only documentation history is re-audited after commit.

Actual public Beta 18's older native installer passes complete libarchive/SHA
inventory, missing-module rejection, activation/restart/code rollback, truncated
recovery, external snapshot/restart/persistent rollback and interrupted obsolete
runtime cleanup retaining active/rollback/unknown/modified/user files. Existing
reviewed macOS POSIX shim and compiled raster dependencies are test-only. No
installed device, external synchronization or production OTA is touched.

Evidence: ignored `test-results/night-mode-20261030/` full/sealed/native raster/
native-Beta-18/catalog/package/audit/Gitleaks logs and pinned native dependencies.
Verification docs do not rebuild this development ZIP. Public Beta 19 remains
immutable at `89d23c78` with digest
`86b5ffc63ddbd820a1e335c8a8cb21651683edba1b336785057e9455a71d9e64`;
the development artifact is NOT a replacement release. No push/tag/release is
authorized or performed. Physical Bigme/Boox three-view contrast, cover colours,
theme choices, day/night/day, reader return, rotation and sleep still need tests.
