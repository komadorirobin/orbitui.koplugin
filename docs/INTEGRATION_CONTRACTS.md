# Integration contracts

These are project requirements to preserve during reviewed merges, not a claim
that every device behavior has been proven in this alpha. Read alongside
`TESTING.md`. The original component tests use many stubs; a green result is not
equivalent to a successful Android reader session. Keep these IDs stable so
merge notes can name the affected contracts.

## C01: One plugin, one event path

OrbitUI alone owns the combined plugin entry point. Standalone Bookshelf and
SimpleUI must stay disabled while OrbitUI is active. Keep their installed files
and update channels intact for rollback. Fail closed on duplicate installations,
mixed-version loaded modules or failed pre-start backup.

Expose `ui.bookshelf`, `ui.simpleui`, the corresponding PluginLoader instance
aliases and `_simpleui_plugin` where the component supplies it. Children receive
events once in Bookshelf/SimpleUI order. Preserve event arguments, consumption,
and cleanup that cannot erase a newer reader's instance aliases.

Source: `main.lua`, `core/orbitui_plugin.lua`, `core/orbitui_guard.lua`, `core/orbitui_host.lua`,
`core/orbitui_runtime.lua`. Tests: `tests/test_guard.lua`, `test_host.lua`,
`test_entrypoint.lua`, `test_runtime.lua`.

## C02: Navigation and close ownership

A dock press belongs to its original target. Keep the catalog body below its
header and above the dock. Split SimpleUI settings must retain the OrbitUI
dock editor and both wallpaper controls even on the first cold open.

January 1. When the dock is visible in BookOrbit, size catalog fetches
and list or grid rows to the same space above the dock. The outer widget
still owns the full screen for touch input. Keep this adjustment local to
the catalog instance and preserve smaller native measurements. See
`tests/test_bookorbit_dock.lua` (#12).

December 21. Home, action sheets and the native menu bridge use SimpleUI
focus scopes. Keyboard handling must have one owner. Entering the dock
removes the previous ring and returning restores the menu column. Install
the three menu and dock hooks once across File Manager and Reader, then
release in reverse order. The dashboard reuses live action rectangles.
A removed action must not run while a replacement preview is active.

December 12. The combined SimpleUI patch owner keeps pending rotations
ordered. A screen temporarily moved behind the file manager during a
dispatcher action returns in its original stack order. A folder-navigation
marker expires after the next turn unless its consumer has already cleared
or replaced it. Do not register a second set of standalone patch modules.

Home must honor the priority of active file-manager plugin gestures before
opening its optional quick controls. A plugin that declines the gesture must
allow normal child handling and receive that gesture only once. A modal above
Home retains input ownership. Covered by `tests/test_quick_controls.lua` and
the November 28 emulator check in [Testing](TESTING.md).

November 5 SimpleUI follow-up: only the live file chooser or explicitly
navbar-injected menus may update navbar subtitles/arrows. Foreign menus retain
native pagination without competing bar refreshes. Preserve targeted injected
page-info paint, coalesced live page state and existing hook ownership/teardown.
The upstream cover-icon compatibility catalog remains inert in hosted OrbitUI:
canonical and legacy callers cannot rename/disable patches (C06).

Home belongs to SimpleUI; configured library sections belong to Bookshelf.
Keep the dock's active item, profile roots and current drilldown consistent.
Do not let a generic Show/PathChanged event steal a destination already chosen
by another component. A stale deferred callback must not reopen the previous
book or raise the wrong screen.

The approved Beta 7 Home error path must remain shared across manual Home,
startup, resume and reader return. Preserve the first real load error and full
trace, catch built-in Home factory/first-run-hook failures, and close only its
partial instance without auto-reopen or settings resets. Do not treat failed
LuaJIT require sentinels as screens or purge valid/third-party module state.
Keep the shared engine table and callbacks. Source: `infra/sui_screen_nav.lua`,
`screens/sui_homescreen.lua`, `infra/sui_patches.lua` and `features/sui_quickactions.lua`
under SimpleUI; regressions: `tests/test_home_first_run.lua` and
`tests/test_home_module_load.lua`. The latter must load the entire screen engine
without ambient Blitbuffer/logger; an extracted factory alone misses dependency
failures during module initialization, as the Beta 8 photo/reproduction proved.
This is not a claim of physical Android native-crash acceptance.

User-approved generalisation, stage 1 (October 19, 2026): runtime sections are
stored in `orbitui_libraries` (version 1) in the Bookshelf settings store. Import
the old prose/comics definitions only when profile-specific settings prove that
they were used, not merely because a stock Bookshelf settings file exists. Keep
the old profile and chip IDs, settings keys, themes, binding overrides, Home
references and dispatcher aliases. Never move books or rewrite reading data.
A clean install seeds a local Library from KOReader's chosen home directory;
without one, it offers section creation instead of guessing device paths.

Section names, icons, roots, order and shelves are editable. Folder sources use
the native source-descriptor shape; Bookshelf still owns query/render engines.
Disable sections without deleting their settings. Disabled/stale Home and search
references fail closed; do not silently display the entire library. Dock actions,
search scopes, theme inventories, reader-return matching and Home prewarming
must resolve the same saved inventory. Longest-root matching is deterministic.
Changing a root updates descendant folder sources, not shelf IDs or actual files.

October 27 user-approved editor cleanup (Beta 14): each chip exposes its own source
and, for a folder source, its path. Whole-library roots remain distinct under an
advanced submenu; replacing one explicitly confirms the descendant remapping.
Changing just a chip must not relocate siblings or remove old roots. Choosing
an out-of-root folder asks before appending it to library scope (including search
and reader-return matching). Keep all existing paths/IDs/settings; no file moves.
Library ordering lives at inventory level and must not claim to order navigation
buttons. Chip ordering matches the chip bar left-to-right. Both use a live numbered
list, explicit positions and named before/after neighbours; stable IDs, not stale
indices, identify the selected item and destination. All owned wording/help and
search terms support Swedish and English. No component import/release is implied.

October 25 user-approved navigation improvement (Beta 9): Bookshelf is a
first-class action in unsaved/default bars and the fresh setup guide, without
requiring a prose/comics profile. Saved/custom bars are not automatically changed;
explicit removal persists. Distinguish the file browser from Bookshelf. The
Bookshelf button's optional saved profile and per-section Add to navigation
controls reuse the same inventory, IDs, chip settings and real reader lifecycle.
A full bar requires an explicit replacement choice. Missing/disabled profile
aliases must explain the problem and offer configuration, never silently no-op
or substitute an unrelated library. Source: the library/navbar/setup/UI adapters;
regression: `tests/test_bookshelf_navigation.lua`. No bootstrap or data migration.

The old comics-only presentation choices (folder-label strip and three-row
folder-list cap) are now explicit shelf options. The Oneshots grouping rule is
an optional subfolder-name rule on any folder shelf; migrating the old Manga
and Comics shelves preserves their original choices. The legacy definitions in
the component remain a migration fixture, not OrbitUI's live source of truth.

Source: `core/orbitui_libraries.lua`, `adapters/orbitui_libraries.lua`,
`adapters/orbitui_library_settings.lua`. Regression coverage:
`tests/test_libraries.lua`, `tests/test_library_settings.lua`, shared settings,
search, themes and component navigation suites. Device acceptance still needed:
rename/move a library root, add a dock destination, switch from Home and reader,
then restart and verify existing profile-specific appearance and Home pins.

October 27 user-approved native reading-menu integration (Beta 14):
OrbitUI owns the file-browser/cabinet button through a shared menu prepare step
AFTER KOReader builds/rebuilds its table. Both embedded init-time callback writers
delegate to that owner. This changes only that button, not explicit Home gestures,
hardware keys, exit/restart or end-of-book policy. Default is fast Bookshelf return;
a bilingual opt-out invokes the original construction-time native/userpatch
callback. Native close events, invalidations, reading progress and sync owners
remain intact; skip only competing destination restoration on that fallback.

An exact shelf-launched file keeps its source profile/chip/page/drilldown. Home/
search/external files use the same enabled inventory/longest-root matcher, never
hard-coded prose/comics IDs. Disabled/deleted source profiles and unmatched files
fall back to the original action, not another library. An external location can
hot-park ONLY when prewarm finished for that exact ReaderUI/file/profile; otherwise
let native real-close finish before resolving the location. Do not rebuild a
buried shelf while the live reader owns its screen/document. Rotation refusal
still uses native normal close. Opening the menu over an already parked shelf
keeps its explicit real-file-browser exit. Stale/replaced menu callbacks and
double taps are inert; owner-safe teardown restores only that owner's callback.
Source: `adapters/orbitui_libraries.lua`, `adapters/orbitui_ui.lua`,
`core/orbitui_host.lua` and the optional native Bookshelf return fields/guard.
Regression: `tests/test_reader_menu_return.lua`; execute physical Boox/Bigme
menu/rotation/sleep/reader-profile checks before claiming device acceptance.

Preserve the warm shelf on an ordinary reader return, but drain windows on
exit. Closing a book via gesture, menu or end-of-book dialog must reach the
intended destination without a second menu layer or prolonged input blocking.
These are historical regressions, not merely cosmetic preferences.

SimpleUI's October 17 displaced-screen restoration keeps Home/custom screens
alive beneath their own main menu. Temporary plugin fullscreens may inherit
the displaced screen ID, but Bookshelf, Home and ReaderUI are navigation
destinations with their own return ownership. They must not inherit a Home
restore marker. A navigation-generation guard cancels stale deferred restores,
even if the newer destination closes before the callback runs. Regression
coverage: `tests/test_upstream_20261017.lua` and the `orbitui_ui` patch seam.

Source: `components/bookshelf/main.lua`,
`components/simpleui/sui_bookshelf_bridge.lua`, SimpleUI `infra/sui_patches.lua`
and `engines/sui_screen_engine.lua`.
Bookshelf tests: `_test_close_keeps_shelf.lua`, `_test_close_raise_on_show.lua`,
`_test_onshow_takeover.lua`, `_test_safe_show_takeover.lua`,
`_test_profile_navigation_reuse.lua`. SimpleUI test: `_test_bookshelf_bridge.lua`.

Global navbar geometry changes also refresh Bookshelf's independently embedded dock.
An on-stack shelf (including one beneath settings) reflows immediately; a warm
off-stack shelf defers until its normal return. Preserve the current profile,
chip, folder and reading lifecycle, and never raise a hidden shelf to refresh
chrome. Home/custom-screen content and pagination must reflow to the new
available height after a bottom-margin change, without discarding book caches.
Ordinary icon-only rebuilds (including Wi-Fi changes) must not rebuild shelves.
Edit dock can hide the embedded dock across Bookshelf profiles. The default
is visible. A hidden dock reserves no height or touch area. Bookshelf keeps
its own pagination and Start menu, and Home uses the global navigation setting.
When the shelf alone hides the dock, its Start menu offers the configured dock
for a single choice. Dismissal consumes the tap and preserves the shelf position
and the saved Start menu.
Source: `adapters/orbitui_navbar.lua`, SimpleUI `ScreenWidget:_refreshImmediate`.
Regression coverage: `tests/test_navbar_margin.lua`.

## C03: All book-opening routes

A book opened from Home, Want to Read, Currently Reading, search, quick actions
or a shelf must still follow KOReader's normal reader-opening lifecycle. Keep
ShowingReader/ReaderReady delivery and the real file path intact, so the user's
path-based automatic reading profiles can run. Do not implement a shortcut by
bypassing ReaderUI or by reusing the previous book's profile state.

The Bookshelf UI profile (prose/comics) and a KOReader reading profile (margins,
rendering, etc.) are different concepts. Preserving one does not prove the other.
Source: SimpleUI `engines/sui_screen_engine.lua`, `features/sui_quickactions.lua`,
`features/library/sui_library_search.lua`, `infra/sui_patches.lua` and the bridge.
Device check: open new manga and prose through every route with path-based
auto-execution configured; this still needs real KOReader verification.

## C04: Bounded background work and cache correctness

Bookshelf cache notifications follow the effective invalidation or a changed
book set. Keep the per-second validation limit. A folder warm-up stops on a
page, path, listing or ownership change.

January 1. Visible dashboard statistics set to BookOrbit share one
read-only request through the connected plugin's subprocess API. Do not
wake Wi-Fi or fetch during construction, preview or paint. Retire results
when the view, plugin, connection or policy changes. Keep the compact
minutes and streak cache bound to the account and outside SimpleUI's
backup scope. Date older figures, leave missing values blank and keep
local pages, the reading log and the annual goal independent. Covered by
`test_bookorbit_stats`, `test_dashboard` and `test_dashboard_modules` (#13).

December 18 SimpleUI integration. Persist the last book list separately for
each screen prefix in `simpleui_stale_books_v2`. Recent prefetch must leave
Home's preview intact. Remove a custom screen's entry on deletion and keep
both snapshot generations and recent folder paths out of settings backups.
Invalidate the five-second, 512-entry series cache alongside the bounded
field cache. A progress-only read may omit page counts, so request the full
book data when a visible badge needs pages. An empty module or changed
height requests layout. A failed rebuild leaves the mounted widget intact.

November 10 post-beta.2 upstream: the new raw-cover disk-write queue is capped
at 8 MiB/16 buffers and at most two writes per 30 ms-budgeted step after two
quiet seconds. Oversized/evicted optional disk copies are skipped, not written
synchronously during navigation. Only owned raw copies may be freed; borrowed
render buffers remain owned by the native cache. Cancel removes queue slots,
bytes and timer identity, so drop/requeue cannot accumulate tombstones and a
late canceled callback cannot drain new work. Memory-drop/clear retire the
queue; suspend/exit flush at most that bounded queue. No absolute per-write
latency promise is made. Hosted data-generation notifications may not arm
the deferred whole-page/build-ahead owner; asleep/closed refreshes retire.

December 12 Manga shelf follow-up. A verified walk and metadata map can
carry a static unfiltered folder order across a known path delta. Rebuild
the affected folder sections, including loose groups that can merge or
split, then insert them into the retained ordering. Preserve tree order
for ties. Retire on unknown changes, map replacement or a different walk,
scope, sort or collation. A weak member token may retain an index permutation
only. Always return fresh display records.

Limit only the render window for box-heavy comics views. Keep native
lookahead, cursor and full pagination. Fall back for insufficient lookahead,
group continuations, unsupported poses and mixed content. Cache up to 48
sets of balanced row endings in `orbitui-shelf-rows-v1.json`. Key by the
numeric inputs to the balancer, including per-row space, run boundaries,
ornament occupancy, lead widths and forced breaks. Remeasure the current
items and revalidate the row rules. A new arbitrary acceptance callback
without a matching constraint description must bypass reuse. Bump the
cache version if the packing objective changes.

The Home bridge checks the topmost visible widget and waits five seconds
after input. On the first Home only, an opted-in receiver may use the
first quiet interval (from the one-second poll until five seconds) to
prepare Manga from existing caches. Require the highest resource tier
and stop on the first gesture, key, lost focus or invalidation. A miss,
format change or stale directory must leave scanning to the normal job.
Defer the statistics database to the normal job as well. The two passes
share a cover and record budget. Skip an already completed walk only
when the list, metadata map and epoch still match. Keep speculative
work in the existing cancellable walk.
Skip in responsive mode, on suspend, with a visible reader, without both
64 MiB and 25% available memory, or below 30% battery unless charging.
Use up to 512, 2,048 or 4,096 new light records per job and up to 2, 6 or
16 visible cover lookups, according to headroom. Yield after 64 operations
or 4–8 ms. Reduce the budget on sustained low record throughput. Opening
a local database or compressed snapshot can exceed a slice on its own.
Only use existing caches for speculative metadata, ratings and scaled
covers. Never start a full BIM scan, extract an image, open a document
or refresh a network service from the idle job.

Keep visible cover hints per profile. Resolve a walk index only when the
digest of path, size and mtime matches. Count an overlapping path once.
Restore a top-level spine cursor only with a matching query, item signature
and screen size. Skip partial groups, previews and drill-downs. The live
folder shelf may show a previous nonempty walk when the format set and
root stamp match. Validate subdirectories cooperatively after paint.
The custom metadata gate may borrow a pending listing only after checking
the requested parent's mtime. A missing or changed stamp takes the live
path. For the current book alone, use the native KOReader metadata
lookup if there is no listing for its parent. This lookup must never
populate the parent listing. Other callers still validate their walks
synchronously. An invalidation, newer walk or closed owner supersedes
pending work. A sidecar-only change with
identical ordered file facts keeps the list identity.

On the first visible shelf paint only, a pending SimpleUI collection can
wait one more 1.5-second idle interval. Require at least 256 MiB and 25%
available memory. Never delay a second time before collection or defer
a release at twice the normal collection threshold. Keep teardown and the
normal memory-pressure policy intact.

Fill missing reading statistics only for the same visible hero after
input settles. Recompute time remaining from the live reading position.
On return from a local book update the visible series counter and fade
from the changed member. Retain static folder order across a single
progress or statistics edit. Filtered, read-state-dependent and unknown
changes must continue to use normal refresh. Cover these paths with the
library performance, folder order restart, walk snapshot, shelf sort,
series box and ornament suites.

November 10 approved local series/browse sorting maintenance: prepared series
orders may reuse only native immutable, cover-free shapes, keyed by native
group-array identity (weak token), exact pre-sort filtered shape sequence,
complete priority, repository data generation and native collation signature.
Never key on the blanket Store.generation: cursor/page persistence bumps it
four times each page, and must not defeat warm reuse. Relevant key settings
are in the native signature; source/participation changes retain native shape
and filtered-sequence ownership. Cap four orders/8,192 aggregate member slots/
1,024 shapes and thirty seconds absolute age, rejecting backwards-clock hits.
Return independent key
records; never retain hydrated books/pixels or suppress metadata/progress/scope
invalidation. Dynamic/third-party secondary sorts and missing identity fall back.
The optional third `orderShelfSeries` argument is the native group-array token;
standalone code without this hook remains unchanged. A flat-list query may
prove its explicit native order only for known native flat predicates, never a
registered/fetch owner or flattened group. The host may skip its redundant
sort only with that proof and unchanged metadata, or defer a native flat pass
when the host will perform its required bookcase block sort. Preserve source
filters, scope, numeric volume order, lazy date proxies, missing-metadata repair,
fresh visible-only cover hydration and all original failure/opening behavior.
No new disk cache, settings, background owner or reading/sync writer. Tests:
`test_shelf_sort` and full native `test_library_performance`; physical Bigme
opening/page latency, RSS, letter jumps and suspend/return remain device gates.

November 9 / 1.2 reviewed boundary: retained light-list keys include section,
roots/depth and data generation; Decades source/group restoration uses the same
scope as other local groups. New extraction/collector callbacks must retire on
stop/sleep/close, including callbacks delivered after unschedule. Hosted OrbitUI
defers the new whole-page row/pixel cache and its page build-ahead: a page-count
bound is not a colour-buffer byte bound, and native offscreen output includes
the host dock band. Native source behavior/tests stay available, but no hosted
setting enables this deferred owner. Sized-cover/light metadata improvements
remain active, with the existing exact-source thumbnail LRU and invalidations.
The competing mtime/size bytecode searcher and destructive position.lua split
are also deferred (C01/C08); existing navigation keys remain rollback-readable.

November 8 approved local cover-reuse maintenance: exact-size Bookshelf copies
delegate through small optional renderer seams to the existing shared LRU,
not another source/disk cache. Normal cap 12 MiB/96 entries; retain the newest
oversized image, borrow pixels and report releases through existing Memory.
Source references are weak; current source identity, geometry, stride, type,
rotation and inverse must match. A thumbnail must not pin a canonical image
after the native source cache evicts it. Keep the exact native scaler call,
dimensions, quality, cold decode, custom/contrast/cover ownership and defaults.
Native drop(fp) removes that derived scope; dropMemory/clear reset derived
copies, without replacing native results/errors or disk policy. Repeat teardown/
reattachment resets work, and external thumbnail owners win. No new metadata
index, invalidation suppression, eager worker, settings/reading/sync writer or
installed path. Source/cache/native ImageWidget and real-buffer supplements
remain separate from physical Bigme timing/RSS/image-pressure acceptance.
The warm external replacement-cover path uses the same service only for
fill-mode downscales; retain its native path/mtime/size key, original geometry,
aspect-preserving fallback and standalone behavior. No extra stat or decoding.

November 4 reviewed 1.1 import: upstream's moved-BIM/series fix must retain the
host's cooperative eight-row, blob-free, read-only refresh and visibility/cancel
guards. Track the completed fingerprint, refresh again after later extraction,
and invalidate grouped shelves without starting a blocking whole-table SELECT.
The new publication-date fork queue remains deferred in hosted OrbitUI until an
owned/cancellable/Android-safe path exists. Cached/curated/user dates remain
usable; unavailable file lookup is explicit, never a false empty/completed scan.

November 1 Bookshelf 6.2: image contrast is opt-in, applied once to retained
decoded/scaled copies, not per framebuffer paint. Propagate boosted-copy marks
and never persist boosted pixels as raw disk artwork. Contrast participates in
series/spine/wallpaper cache identity without dropping existing source stamps,
profile or night keys. Shelf-module minute callbacks are only for explicitly
configured visible modules; coalesce synchronous refresh and expire asynchronous
refresh on page/chip replacement, hidden/list/editing/closed shelves. No new
network/sync writer or default Home module. Coverage: test_bookshelf62_merge,
native FFI contrast supplement and retained upstream image/cache/minute suites.

Silent update checks/obsolete-code maintenance must yield to the first user
input, not swallow it. Use native Trapper's nil/invisible-resend mode, preserving
cancel/reap/FD ownership and forwarding exactly once. Visible progress dialogs
retain their modal cancellation behavior; no bootstrap or cleanup safety guard
is bypassed. `test_update_input` optionally loads full native Trapper/TrapWidget
to exercise this boundary on minimum/current KOReader with both interpreters.

November 1 measured Bigme optimization: the optional light-record producer seam
may share immutable text derivations across scopes backed by the same raw BIM
batch. Each scope still checks its own prefix and owns a deep copy, including
nested author/genre/Calibre arrays. Keep the 4,096-entry/60-second bound, reset on
batch or row identity and all native metadata/series/walk/book/Calibre/ready/forget
invalidations; failed derivations must not become cache hits. No persistent
metadata index, new provider/sync writer, cover pointer retention or progress
sharing. A counterfactual grid-label query uses native light records, never
folder-cover collage preparation; restore the prior cursor and both transient
cover flags even on a caught error. Actual visual label/hero geometry and
separate cold/warm tap-to-paint tests remain required. Coverage:
`test_library_performance` plus the retained native label/section/series suites.

October 30 evening monthly Reading Insights activity is lazy, read-only and
derived from positive-duration distinct book/page/day records and the existing
finished ledger, never a second completion/sync owner. Cache only successful,
complete results, including in the window; distinguish an empty SQL year from
missing rows. Failed queries and incomplete reconciliation must retry. Full
invalidation drops historical page caches; partial invalidation may retain
closed months but cannot freeze future years at zero across year rollover.
Preserve original finished-book return values; its additive completeness result
only gates the new chart. Tests: `test_upstream_20261030_evening` and real SQLite
`test_monthly_activity`. No hidden dashboard work or settings/data migration.

October 30: covered boot listings may defer until safe idle/exposure. Idle warm
callbacks require the same live owner, Home/FM, navigation generation and no
reader/suspend/exit; folder work is one entry per tick, max 64, cancelled on
chooser path/page/list changes. Dynamic menu snapshots never evaluate current
values/providers and are cancelled/restored on last-owner release. Page-turn
counts reuse the existing aggregate query, retaining error/retry signaling and
distinct-page statistics. No new network or synchronization writer.

October 28 approved local performance follow-up: dashboard data demand follows
visible per-screen cards and the selected goal owner, retaining native Recent
source candidates independently of hero/ongoing visibility. Other enabled modules
still contribute their own demands. Optional Adaptive/Responsive policies modify
only runtime retained-cover budgets, never saved native limits, source images,
disk caches or parked shelf state. Unknown readings preserve existing budgets;
unset/future modes retain existing behaviour. Eviction uses existing borrowed
reference lifetimes and keeps one oversized newest image usable, without explicit
free/synchronous GC. Existing deferred native GC-pressure accounting remains.
Work is one-shot, deferred, cancellable and owner/generation-safe.
Responsive can suppress wipes and speculative next-page/chip work, not mandatory
reader-return preparation or Android's safe visible extraction. Timing is opt-in,
bounded and payload-free, preserves original nil/results/errors and distinguishes
synchronous method time from screen/deferred latency. Later external hooks win;
last-owner teardown neutralizes policy. Tests: test_dashboard_demand/performance.
Physical Boox/Bigme performance, image pressure and UI acceptance remain required.

October 28: native cover polling may report done/changed to avoid redundant
refreshes, but a legacy/external callback returning only done must still repaint.
Resolved native slots are not decoded again; failed ImageWidget construction
stays pending. Weak shared hook ownership must not retain dropped reader UIs.
Deferred file-manager listing materializes when exposed; temporary per-instance
refresh overrides restore exactly even after errors. These optimizations do not
supersede C02 reader/profile/navigation-generation guards or Android cover safety.
Coverage: test_upstream_20261028 and retained Home/reader/navigation suites.

October 27 SimpleUI import: catch recognized metadata-cache faults and retain
last known text, with one warning per failure episode and a real read on every
later attempt. Never automatically delete the DB/WAL/SHM or reset shared live
connections/statements; upstream's destructive recreation is deferred under C08.
Non-database errors propagate unchanged. Unicode search/sort/filter keys use the
native helper or utf8proc on older supported KOReader, without changing global
util. Headless native-free environments may fall back to ASCII. Tests:
`test_upstream_20261027`; minimum supported KOReader remains v2025.08.

Beta 12's user-approved Android cover fix keeps Android safe mode enabled.
The host adapter may extract local covers/metadata serially in the foreground,
one document per UI turn with a 256-entry queue/attempt bound, cancellation on
navigation/reader/suspend/close, and cooldown-limited retryable failures. It must
not invoke subprocess-only BIM extraction, redirect crengine's global cache,
reload/close an already live reader, or fetch provider-stream formats. Borrow
the matching live document read-only, as Book information does. Prepare native
images before a savepoint-protected derived-row update; retain old rows/covers
on failure and ignore/custom-cover choices always. Never cache a synthetic
upscale as new high-resolution source art or downgrade a larger cached image
to a smaller requested slot. Single/bulk metadata refresh delegates before
native row/cache deletion. Bookshelf's full-library metadata scanner explains
the safe-mode alternative instead of forking. Native fallback and SimpleUI's
independent Android background gate remain unchanged. Coverage:
`test_android_covers` (including optional actual-SQLite supplement). Physical
native-engine/latency/image quality remains unaccepted; a synchronous native
document load cannot be preempted halfway through.

The October 25 SimpleUI daily-history ledger is derived statistics, not a new
reading-data owner. Busy/missing aggregates must not persist zero days/pages;
close failed statements and retry within the same window. Full statistics
invalidation also drops the ledger's disk/memory prefix, including historical
duration edits that leave its row-count/min/max signature unchanged. Insights
retains both ends of its year range. Bounded Bookshelf sticker buffers retain
aspect-true pixels across widget rebuilds, exclude text overlays, and free on
eviction/explicit cover-cache reset. A failed image build remains retryable.
Tests: `test_upstream_20261025`, `test_upstream_series_boxes` and the real-SQLite
supplement in the October 25 evidence directory.

The October 22 Bookshelf 5.5.5 import honors an explicit disabled stable-page
preference in both hydrated metadata and progress-cache reads. Preserve the
fork's doc_pages/rendered-cache precedence and never use stored publisher page
labels when disabled. Ratings on covers/sorts use only cached Hardcover data
when explicitly enabled, never write the user's rating or fetch while painting.
Folder read-state sort invalidation retains scope-qualified keys and leaves
unrelated title/filename caches usable. Cover-cache clearing also invalidates
sampled spine colours, without removing page facts or status. C05/C07 still apply.

Prewarming is idle-only, bounded and cancellable. No poll may live indefinitely
after its owning screen/reader is gone. Reuse shared index/metadata work where
the baseline does, but invalidate it on status, metadata, file or day changes.
An unavailable/busy database must not turn a temporary miss into permanent zero
statistics. Normal shelf rendering must not initiate Hardcover network work.

Streak-only invalidation must not promote partial or disk-stale book counts,
undo a pending full invalidation, or reuse previous-day counts. Preserve valid
same-day counts without another sidecar scan. This adapts SimpleUI 2.7.5's new
freeze invalidation to the partial-cache contract; tests cover both paths.

Source: Bookshelf `lib/bookshelf_book_repository.lua`, `lib/bookshelf_hardcover.lua`,
`main.lua`; SimpleUI `modules/module_stats_provider.lua`,
`features/library/sui_metadata_source.lua` and the bridge.
Tests: Bookshelf `_test_home_prewarm.lua`, `_test_progress_cache_writers.lua`,
`_test_lightmeta_stale_snapshot.lua`, `_test_hardcover.lua`; SimpleUI
`_test_performance_caches.lua`, `_test_new_books_index.lua`, `_test_config_cover_cache.lua`.
Measure warm/cold navigation and memory on the Bigme before claiming a speedup.

The October 12 SimpleUI refresh/cache import keeps live module content separate
from decorated wrappers. Same-size clock/topbar labels update in place; size
changes rebuild with the existing module background and hold wrapper. Each
window owns its own topbar tree and geometry, including the fallback path.
Shared raster masks have a 3 MiB LRU budget and a 64-entry ceiling (also for
zero-byte metrics); the just-built oversized raster survives until a later
request. Preserve collision-free geometry keys and legacy cache-clear/badge
APIs. Metadata rows retain the 256-entry/five-second bound, retryable failures,
progress-only/skip-description paths and immediate live-status invalidation.
Read-only sidecar probes must not close/write handles. No-cover probes expire.
Tests: `test_upstream_20261012`, `test_simpleui_upstream_20261009_followup`,
and native `_test_performance_caches`.

The October 16 shared LRU/memory helpers retain these bounds and retry rules.
New Books ranking is capped at 15 candidates and keyed by the shared index's
root/revision; it must not sort the shared records or cache a root switch away.
Recent demand follows active module sources, not unrelated BookOrbit/TBR grids.
Reset cancels collections scheduled by reset hooks as well as earlier work.
Nested alpha-mask scratch buffers are reused and freed on reset; allocation,
viewport and paint failures must not poison their ownership or nesting depth.
Tests: `test_upstream_20261016` and the native cache/index suites.

## C05: Synchronization has explicit owners

November 1 status import (user-approved local follow-up): the optional status
subswitch defaults OFF, unlike the existing unset-preserves-behavior flags.
Import uses authenticated GET-only `read-statuses v1`, explicit saved native
match IDs in 200-ID batches, no catalog enumeration/index/cover/download work.
Host initialization only schedules after paint. Automatic attempts have a
durable account-scoped 15-minute throttle and never enable Wi-Fi. UI input
cancels the invisible worker and is resent by native Trapper. Account, policy,
link generation, navigation, suspend and native-sync guards gate adoption.
No DocSettings:open in a worker: it can delete corrupt sidecars. Nonrepairing
reads plus parent-only atomic replacement preserve unrelated fields and existing
backups; competing candidates/temp files are protected. At most four changed
sidecars per UI slice. Active/parked files, pending Undo, changed signatures,
newer local days and ambiguous same-day conflicts are skipped. Neutral remote
Unread/WTR never reset a read. Completion dates use the supplied finish date,
not today's date. No progress/history/statistics/rating/review write or event.
The existing BookOrbit state manager acknowledges only imported canonical
status fields to avoid echo as a fresh native completion; no POST/PUT/PATCH or
Hardcover call is introduced. Native sync keeps its own choices and ownership.
Unchanged native canonical statuses require no sidecar I/O and never reverse
unsynced local edits. Visual caches retire without forced Manga/Home rebuilds.
The November 1 reporting follow-up does not loosen any decision/write guard.
Counts distinguish local-equal and canonical-server-unchanged (without reading
local data), missing files/data, protections, newer-local conflicts and neutral/
absent server statuses. Same-day/missing/invalid dates remain protected, not
presented as verified conflicts. Legacy reports request a new check for reasons;
they never invent a split for old skipped totals. Fork workers return bounded
reports; the parent merges counts and at most 50 filename/reason samples. Only
account-scoped counts persist; filenames are session-only, basename-only, length
bounded, and never uploaded. Details use native TextViewer without network,
sidecar/EPUB reads or changes to books/settings/sync ownership.
Tests: `test_bookorbit_status_import`, optional pinned native Sidecar payload
builder, exact-base server DTO/controller/scoped SQL and combined-extras suites.

December 10: **Include books without local reading status** extends this import
when explicitly enabled. The worker checks for an absent summary even if the
native plugin already knows the server status. A saved local status still wins
in that case. Before creating a minimal sidecar or accepting a missing checksum,
the worker and UI process verify the book against its linked partial MD5. The
UI rechecks for competing metadata and creates new files exclusively in a native
KOReader metadata location. Unread and Want to Read never create reading data.

October 31 BookOrbit settings: the OrbitUI master controls only its own list,
manual menu actions and online-tag requests. It never changes the external
plugin's progress sync, credentials, foreign preferences or undo-protection
state. Manual Want/Unread taps remain explicit remote status mutations and
are labelled as such. New flags default to prior behaviour; preserve cache,
module/source IDs, profiles, layouts and local TBR collection/membership.
Captured policy generations gate queued work and late result adoption,
including off/on. An already-sent mutation is not falsely claimed canceled or
rolled back. Disabled shelf snapshots must not leak the saved remote-list
fallback or substitute local TBR. Offline EPUB tags remain independent.
Tests: `test_bookorbit_controls`, `test_bookorbit_tags`, dashboard/settings.

The October 14 finished-book ledger is local statistics state, not a new
external synchronization owner. Read-only reconciliation must not write book
sidecars; completion dates are aligned only on explicit status-change events.
Reconciliation is atomic across the bounded history scan: transient stat or
sidecar failures neither remove known entries nor suppress retries for the day.
Partial counts and unavailable/locked DB activity cannot overwrite the last
valid persisted totals. Full invalidation resets ledger reconciliation too;
streak-only invalidation keeps valid same-day counts. Retain legacy deleted-book
records and manual-count keys for rollback, with an idempotent migration marker
inside the new ledger. The new format-aware Bookshelf walk cannot adopt a
core-only SimpleUI index when plugin formats are present (C04).
Tests: `test_upstream_20261014`, native `_test_performance_caches` and
`_test_walk_snapshot`.

BookOrbit remains an external plugin/service, not an OrbitUI component. In this
user's setup, BookOrbit should remain the intended Hardcover reading-progress
writer. Do not introduce an additional automatic Hardcover completion/status
writer in OrbitUI; duplicate reading dates were a reported regression.

Bookshelf's Hardcover integration supplies linking, edition identity and cached
enrichment/ratings. Preserve incremental linking of unlinked files as distinct
from intentionally relinking the whole library. Do not clear links, editions or
user display choices as a side effect of merging or refreshing metadata.
Bulk linking by embedded edition ID fetches up to 25 editions and their book
details per request. Apply results by edition ID. Omitted rows use the normal
single-book resolver. A rescan of correct links uses only local metadata.

On Android, an accepted remote progress prompt must close before its navigation
callback runs; discard callbacks for a closed/replaced reader. The workaround
is scoped to BookOrbit/KOSync, not a global replacement of ConfirmBox.

Source: Bookshelf `lib/bookshelf_hardcover.lua` (`unlinkedFiles` and link/cache
functions); SimpleUI `infra/sui_progress_sync.lua` and
`integrations/sui_bookorbit_want.lua`.
Tests: Bookshelf `_test_hardcover.lua`, `_test_hardcover_match.lua`,
`_test_bookorbit_want_source.lua`; SimpleUI `_test_progress_sync.lua`,
`_test_bookorbit_want.lua`, `_test_coverdeck_bookorbit.lua`.
Device/server checks: one finished read record, remote position actually moves,
and server-backed Want to Read remains usable. No live credentials in tests.

## C06: External plugin and patch compatibility

[Bookshelf QuickPanel #11](https://github.com/komadorirobin/orbitui.koplugin/issues/11)
is an optional client of the embedded Bookshelf modules. Allow the exact
plugin name `bookshelf_quickpanel` while keeping the standalone UI checks.
The client owns its tab, module list and editor. Keep the 0.1.0 list at
`settings/bookshelf_quickpanel_modules.lua`. Its presence alone does not
indicate an earlier Bookshelf setup. Render the list with the row packer
so all rows remain accessible on one tab. Do not write hero or full-screen
positions, set migration flags or arm the hero crash marker for this tab.
Discard late refreshes after a tab switch, rebuild or close.
See `tests/test_bookshelf_quickpanel.lua`, `test_guard.lua` and
`test_setup_ui.lua`.

December 21. Keep `screens/sui_topbar_registry` available to external
plugins. Providers cannot override built-ins. One provider leaving must
not disable a shared refresh event. Observe that event in the hosted
SimpleUI handler and preserve normal single delivery. Keep saved placement
when a provider is absent. See `tests/test_upstream_20261221.lua`.

November 8 approved local module-library prototype is a separate executable
store, not an extension of data-only ornament permissions. Explicit first
installs only, pinned official archive/source/checksum and scoped desktop adapter
evidence; no certification, automatic/latest upgrade, overwrite/adoption/enable,
data migration or uninstall. Stage outside discoverable .koplugin roots, validate
bounded plain-source/archive paths without executing metadata, then publish one
new directory for next restart. Check legacy and extra lookup-path conflicts.
Keep plugin updater/screensaver/save ownership. Changed managed files become
unverified; do not force a downgrade. JSON catalog updates are explicit, trusted,
separate from OrbitUI runtime, rollback/reuse guarded and initially unpublished.
Remote code is not sandboxed. No startup/paint/network scan or physical-device
claim; UI is SV/EN. Existing observation-only watcher may report Silverfish
adapter/license/release changes but cannot approve or install them. C08 recovery:
durable inventory intent, abandoned owned staging only, preserve all plugin data.
Two pure native helpers become exact-source lazy embeds (26/407) to offset two
host runtime files; unchanged API1 bootstrap/2,000-file limit and source pins.

November 1 Bookshelf 6.2 menu-close refresh is shared by live host owners, not
an unreleased global component-init mutation. Last-owner release restores the
method only while it is our wrapper; a later external wrapper survives with
our captured inner wrapper inert. Preserve native fallback nil arguments/results
and reinstall without duplicate active effects. Standalone Bookshelf retains
its native install path. Coverage: test_bookshelf62_merge and native menu suite.

Bookshelf 6.0's underlay/dirty hooks must not overwrite later plugin wrappers.
Window paint wrappers become inert when released; widget close releases only
the current underlay owner. Preserve nil positions and original errors/results
under Lua 5.1 as well as newer Lua, including restoring closes. New exposed-screen
refreshes retain OrbitUI navigation-generation guards. Coverage: native
`_test_underlay`, `test_simpleui_dialog_merge` and existing navigation suites.

MyAnimeList, Patch Manager, manga-header patches and BookOrbit undo-opening
support are external integrations, not features reimplemented by this import.
Preserve the canonical `lib/bookshelf_*`, `infra/sui_*` and legacy `sui_*`
module identities and package.preload priority. Do not globally replace require,
gettext or DataStorage. External plugins may load helpers before OrbitUI init.

The October 16 central menu hooks acquire each host once and release it once.
They remain installed while another host owns them. Last-owner teardown only
restores methods still equal to our wrappers; later external wrappers survive
with our captured inner functions disabled. Reinstall must not stack effects.
Keep canonical module identity and reset-aware unload when moving hook code.
Tests: `test_upstream_20261016` (including out-of-order teardown/reinstall).

Do not import a future upstream "disable incompatible plugins/patches" feature
without reviewing exactly which local integrations it would disable. A clean
Git merge is insufficient approval to change the user's enabled integrations.

Source: `core/orbitui_runtime.lua`, component i18n/path helpers and the bridge.
Tests: `tests/test_runtime.lua`, component language tests. Device checks: MAL
folder actions/rating badges/completion, manga volume suffix and bookmark ribbon,
patch updates and undo-opening behavior. Their external code/server state must
be inspected separately before changing their contracts.

The approved October 18 box-rating integration uses only the existing
`bookshelf_folder_badge_providers.myanimelist` cached callback (inspected in
myanimelist.koplugin 1.5.2), with the series label and the common parent of its
local member files. The provider still owns Manga scope and explicit-folder
link precedence; do not guess a first member's folder for mixed directories.
Do not fetch ratings, hydrate metadata, read private plugin settings or change
links while painting. Missing/disabled/erroring providers and absent/invalid
scores produce no badge. Read the live callback on repaint so cached refreshes,
relinks and removal do not leave a stale score. No MAL plugin update required.
Folder-backed Oneshots boxes have no shared series rating; never inherit a
representative one's link or average unrelated ratings.
Tests: `test_series_rating`, `test_upstream_series_boxes`.

## C07: Presentation and preferences

December 12. Apply the Home wallpaper scrim once between the tinted
background and the modules, including partial redraws. Bar-only restores
use the bare tinted background. Automatic contrast includes the scrim
and the module fill. Retain the independent title bar button opacity.
Keep `spine_untidy` optional and scoped to the current shelf profile.
Reset obsolete back-page boundaries before a follow operation so it
can record a valid return point. Series sticker shape keys include both
the read count and the cached MAL label dimensions.

November 11 approved airy book-info page: use a white/black native full-page
overview as the default for ordinary local book details, with a reversible
`orbitui_book_overview=false` preference under Bookshelf > Book information page.
Do not rewrite any existing preference on entry. Explicit native edit/tag/
review/highlight/cover requests still go straight to their tabs. Remote/OPDS
details retain their original read-only path. Native cover policy owns the
thumbnail: never consume a shelf record's disposable bb; release only an owned
source once, after its widgets, and retain borrowed source buffers through
rebuild/close. Unknown facts stay absent, title/author/tag labels truncate safely,
and a scrolling body must not cover the navigation or reading controls. Native actual
scrollbar width, cropped feedback, focus scrolling, stale-layout/navigation
guards and suspend/rotation cleanup are required. Selecting a tag reuses the
existing local result navigation; a long press keeps saved chip/shelf workflows.
No new similarity carousel, automatic recommendation scan or background fetch.

November 11 visual correction, approved after comparison with the sketch:
preserve the 132dp cover / 28pt title / 16pt body / 13pt regular pill hierarchy,
quiet profile/back navigation and ellipsis actions, a five-star personal rating
and a facts strip with thin dividers and values above secondary labels. Tapping
the rating selects the native personal review source, not Hardcover reviews.
Read and native status access sit beside the cover. On normal-height screens
the book header stays above the scrolling body; small/dense screens scroll the
header and retain a compact fixed Read button. Focus scrolling tracks the actual
body rows in either layout. Reset native group geometry after measuring and
appending the hero's bottom-aligned actions. Overview preview size is independent
(`orbitui_overview_font_size`, default 16, 12–40, explicit setting); the original
Description tab's saved size remains unchanged. Dark-gray body text is #555,
not KOReader's much lighter COLOR_DARK_GRAY (#888). No recommendation placeholders
are added to the real view. The user reviews a native rendering before any beta.
The following approved visual experiment omits the overview's "About this book"
and "Tags" headings only. Retain section spacing, the small "From EPUB" source
label and the separate BookOrbit source identity; no tag action changes.

November 11 approved the next three layouts. Similar books/series, embedded
tag results and BookOrbit tag results use the opt-in rounded LibraryModal
sheet. Books/volumes and Series remain separate, counts come from the checked
snapshot, full progress/error text and the index action are accessible in
Search details, and Stop/Refresh and Close remain reachable in either tab.
Use already-loaded thumbnail buffers read-only, with a letter tile on a miss.
Results retain their original reveal/hold routing and worker lifecycle.
The dashboard's individual module card editor groups display controls and
module options, retains the provider's own editor, and confirms removing the
exact card before writing. Refresh the dashboard when the card editor closes.
Shared sheet rows draw an unchecked box as an empty light interior with a
dark outline, and a checked box as a dark interior with a light checkmark.
The five settings categories use grouped native link rows with a scope line,
Back and Search settings. Their destinations continue to own the existing
toggles, native controls and preferences.

The approved ordinary book search uses the same opt-in LibraryModal sheet.
The query, library/shelf scope and sort stay above the grouped results. Search
on submission or an explicit change of scope/sort, including any pending text.
Keep the existing matcher, capped-after-ranking results and scope validation.
Book taps open through the original reader callback, holds open book details,
and group taps use the existing shelf drilldown in the selected scope. Search
options retain the native dialog for history, typo tolerance and word
suggestions. Submitting from it updates the same results sheet.

The November 11 editing layouts extend the opt-in sheet to collection contents,
the dashboard's Add module gateway and the EPUB tag index. Collection membership,
local search and pending changes have separate tabs. Use the existing draft for
staging and undo. Validate and write only on Save. The module gateway groups
local modules and BookOrbit sources, then opens the existing category or catalog
with its installer, refresh and back behavior. The index displays progress and
one primary action for the current phase. Keep explicit start, pause and resume,
the saved scope, the force-reread confirmation and the existing suspend/close
ownership. OrbitUI's shelf editor groups Source, Filter, Sort and Appearance
above the existing preview and apply-as-you-edit controls. Available filters and
source-specific actions still depend on the existing shelf type. Move the shelf
commands into a compact actions dialog on short screens.

Shared design direction, not blanket authorization to replace all menus:

| Surface | Direction / next step | Must preserve |
| --- | --- | --- |
| Book overview | Airy cover/title hierarchy, facts, description, visible rounded chips | Native actions, source choices, read/open lifecycle |
| Reader panel and updater | Existing rounded native panels are the baseline | Gesture ownership, cancellation, focus, fixed footer |
| Tag/search results | Ordinary search keeps query, scope and sort above the results. Similarity and tag sheets use compact title/author/series rows and a progress disclosure | Ordinary book open/hold and scoped group drilldown. Tag partial results, Series/Volumes tabs, Stop/Close and shelf reveal |
| Card/module/collection menus | Grouped picker and card settings, collection membership and pending-change tabs | Refresh/back semantics, duplicate guards, staged saves, external callbacks |
| EPUB tag index and shelf editor | Phase-based index controls and separate shelf sections | Persisted index progress, explicit reread, native shelf settings and preview |
| Settings | Grouped category gateways with a scope line and search | Check/radio state, search, holds, scope, existing values |
| Home, shelves and dock | Align only shared chrome after the above is accepted | Personal layouts, covers, ornaments, themes, fonts, aspect ratios |

Use a small hierarchy (title, section, body, secondary metadata), consistent
24/12/8-ish DPI-scaled spacing, light outlines and dark primary actions. Do not
conflate disabled with selected, shrink text to force every feature onto one
screen, or globally skin third-party/native KOReader dialogs. Missing/empty,
loading/partial, failure and destructive-confirmation states need equal care.
Implementation stays in lazy adapters with narrow component seams; centralize
genuinely shared primitives only after a second surface demonstrates the need.
Apply these principles to the approved surfaces above.

November 10 approved updater design: the available/download/verify/cancel/error/
restart views share an independent, lazy native-widget panel in the existing
adapter. Preserve rounded monochrome framing, outlined secondary and genuinely
dark rounded primary buttons (not rectangular `preselect` inversion), SV/EN copy,
bounded plain release notes, version comparison and explicit restart. Short
screens scroll only the body, reserve native scrollbar width and retain visible
actions; expose the cropping owner for native input-feedback clipping. Own/free
at most one bounded backdrop; rotation and close release it. Modal taps must not
open books behind the panel. Queued buttons from an older layout are inert.
No BookOrbit plugin/code/assets dependency is introduced. Desktop raster checks
are not physical Bigme contrast/touch or sleep/rotation acceptance.

November 1 Bookshelf 6.2 retains OrbitUI's night-tone and RGB inverse guards:
raw RGB rounding suppresses inversion only on Android/CBB, never software, and
restores the flag after errors, including nested host wrappers. New footer
Show/Hide/Invisible modes preserve custom scale, positive/negative margins and
dock-dependent reserve. Hidden mode reserves its small reveal area; Invisible
keeps hitboxes and restores every painted pixel, including negative-margin
overflow. Scratch buffers are freed even after paint errors. Existing defaults,
profile settings, series aspect/source ownership and all artwork remain intact.
New labels/help are SV/EN. Native raster/contrast checks do not replace physical
Bigme night/footer/swipe acceptance. Coverage: test_bookshelf62_merge,
test_night_mode and retained footer/nav/series suites.

October 31 approved Android apps customization: keep `app_launcher` stable and
native module hold/settings ownership, including the user's settings-on-hold
policy. SUISettings owns its device-local app selection, shared across this
module's Home/custom pages. Existing enabled modules retain legacy choices;
first explicit enable of a new module starts empty. A saved empty list must
not restore personal defaults. Read/paint/page-turn must never write it or
enumerate Android apps. Explicit Add queries public launcher activities only,
with bounded JNI frames/errors/UTF-8/dedup and manual package fallback. Rename,
named before/after moves and confirmed remove use package identity rather
than stale indices. Removing a shortcut never uninstalls a package or resets
the Settings destination. Extra apps paginate at fitted width; only visible
icons load. All new wording is SV/EN. No server, permission, private-activity
or external-patch owner is introduced. Source: `module_app_launcher`; regression:
`test_android_app_launcher`. Physical picker/paging acceptance remains separate.

October 31 Cover Deck import: final tilted buffers match the native screen type
so inverted blits remain valid in night mode. Preserve source-cover ownership,
private stretch copies, trapezoid geometry, revisions and allocation fallback.
Count the final buffer's real stride/height in the existing byte-bounded LRU;
eviction dereferences entries without freeing a buffer still held by a widget.
Tests: `test_upstream_20261031`, including real grey/RGB/CBB/software painting.

October 31 local night-mode correction: dark Home/shelf wallpaper must provide
readable contrast without changing saved day settings, theme/pinned-look choices,
source images or covers. Shade only the background destination, before panels/
text/images. Full, partial, scratch, legacy facade and blurred backgrounds must
agree; tone participates in the blur cache key, including independently pinned
Light/Dark with an unchanged screen flag. Preserve native image/cache ownership.
Android CBB's flag-ignoring rectangles and flag-aware rounded corners need one
error-safe inverse guard for the whole RGB fill; software-only/non-Android
targets keep their native inversion. Home's optional hero emphasis is day-only,
so every night card uses light text on a dark surface. The shared dock's runtime
opacity is at least 90% at night, independently of pinned shelf Light; resolve
native tone/ink together and retain day opacity and memoized surface ownership.
No global framebuffer/
image patch or settings migration. Tests: `test_night_mode`, dashboard/colour and
native CBB/scrim/blur/rotation checks. Physical legibility/lifecycle remains open.

October 30: grid quick actions/six-column covers/new statistics and panel Critter
are opt-in. Existing rows/layouts and native Android Bluetooth remain usable.
Global Critter controls are defaults; saved screen-specific picks, style, source,
topics, reactions and decorations retain their original scope and editable keys.
Keep v14 copy-only/retry/deferred-marker guards and prior migrations in main;
the upstream migration-extraction refactor is intentionally deferred.

The October 26 upstream free-width/stack editor remains opt-in for existing
OrbitUI layouts. Unset fixed-grid stacking stays off; legacy percentage/stacked
layouts keep their old renderer until explicit width/movement or Free widths
selection. Merely reading a saved percentage must not snap it. Each stacked
module retains its own top margin; preview/render mode and warm-cache keys agree.
Wallpaper uses one owned raster with bounded failed-decode retries, safe partial
allocation cleanup and a legacy paint facade that never owns a freed image.
The library-opacity migration copies into an unset new key, retaining the old
show-in-file-manager flag and preset/backup fields for rollback. Explicit new
opacity wins. Keep the old opacity/show APIs usable. New Fast Book Closing is
off until selected, not an automatic memory/performance migration. Coverage:
`test_upstream_20261026`, `test_simpleui_bento_margins` and native underlay tests.

The user-approved October 23 SimpleUI 3.0 ZIP import preserves existing Bento
percentages and stacked columns. No render-time width snapping or automatic
layout conversion is permitted. Explicit width/movement edits in the new editor
set the screen layout's `bento_model=3`, enabling its fixed-span preview/rows.
Both models retain independent module top gaps and top alignment. The 96dp
embedded navbar, transparent defaults and opt-in UI fonts remain unchanged.
The old Reading Stats module path aliases the new directory module (C06).
The v12/v13 badge/folder/caption migrations copy only into unset new keys,
retain all old keys for rollback and mark completion only after success (C08).
New charts/session caches must retry transient DB failures. Coverage:
`test_simpleui3`, `test_simpleui_bento_margins` and existing integration suites.

Retain the user's independent prose/manga configurations, backgrounds, fonts,
dock and custom Home/Bento layout. "Show section label" must still show labels.
Transparent book-title/page-indicator backgrounds must not also erase the hero
panel or chip bar unless those independent controls are explicitly changed.
Keep hiding accidentally opened books distinct from deleting book files or
resetting all reading data.

October 16's Tabbed Grid is opt-in, scoped by module instance and screen prefix.
Unavailable source tabs remain stored, tab changes reset only their own page
and book-list cache, and the module reserves a stable height across tabs.
Keep hidden-Recent filtering and its restore action in the shared source.
Reader Quick Settings stays Classic until Book is explicitly selected, including
fresh installs. Currently Reading stays detailed/left-aligned by default.
Copy legacy item order into unset main/stat orders only, retaining the old key;
statistics are grouped at their first old position in relative order. New
choices do not overwrite old preferences, nor roll back into them automatically.
Tests: `test_upstream_20261016` and the prior layout/label/cache suites.

Per the user's 2026-10-04 request, the shelf/spines view faces **all books**
cover-forward in **Classic OrbitUI**, including existing prose/manga chips and profile overrides.
`adapters/orbitui_appearance.lua` sets the widget's native face-out policy to `all`;
rendering and pagination must continue to share the native geometry. Ordinary
grid/list/Auto modes and shelf decorations remain unchanged. Retain saved
orientation choices for rollback rather than migrating preferences. The chip
editor's optional `face_out_override` makes its row read-only and report All
books, without changing the draft. Tests: `tests/test_face_out_shelves.lua`.

User-approved standalone stage 4 (2026-10-19) makes that policy selectable.
Existing OrbitUI hosts retain Classic; new hosts (including first-time OrbitUI
over standalone components) default to native Shelf settings. Minimal forces
face-out without boxes or any ornaments. Store the versioned policy separately
from native preferences; never erase per-shelf orientation, box toggles or pack
choices. Profile `series_boxes` must use the qualified style record, not a
same-named native tab. Classic performs the additional once-per-session shuffle;
optional packs are installed separately through Add-ons (C11). Matching/spacing for already-installed
artwork is retained in other decorated presets. No policy switch deletes files.
Guide changes are draft-only until review/confirmation, standalone selection
also confirms, and both preserve Home/wallpaper/icons/accounts/reading state.
Clear prepared spine lists on switching, including parked widgets before their
next fetch/rebuild, so render and pagination use the same new policy. Earlier
all-face-out/all-series descriptions below refer to the Classic preset.
Tests: `test_appearance`, `test_setup_ui`, `test_backup`, the existing face-out,
series-box and ornament suites. Device acceptance remains a separate gate.

Bookshelf 5.4.3 explicit Auto is per drill level: `view_level1` governs the
chip's top level (collapsed or expanded), `view_level2` all its drills.
Defaults are Covers then List. Persist both keys independently in native and
profile-chip records. An unset mode retains OrbitUI's legacy collapsed-covers,
expanded/drilled-list policy; do not silently opt existing shelves into new
level controls. Explicit Covers remains stored, not erased. OPDS cannot use
physical shelves and falls back to Covers, including a drilled Auto choice.

Bookshelf 5.4.4 splits list density only when explicit Auto uses List at both
levels. Preserve `list_rows_l2`, `list_columns_l2` and `list_rows_expanded_l2`
in fixed-profile records as well as native tabs. Level 2 inherits Level 1's
rows/columns until overridden, but never its expanded zoom. Pinch writes and
clears only the visible level's key; non-list geometry and searches keep their
existing keys. Do not leak a namesake native tab into either profile or change
legacy unset/one-list-level behavior. Face-out favourites retain their native
heart/star at the top right; the new Finished/On hold orientation reasons do
not change OrbitUI's all-face-out policy or stored choices. Tests:
`test_upstream_20261012_followup` and native list-density/favourite suites.

The shelf-style picker also exposes `spine_cover_size_pct` (50-150%, default
100%) for each chip, including independent prose/manga profile chips. Only
face-out covers scale: preserve their aspect ratio, the hero, row count,
ornaments and dock/footer reserves. Cap enlargement at the renderer's standing
height above the plank; the shared `_spinePlanBase` must carry the size into
both painting and pagination so wider covers repack rather than overlap.
The reviewed Bookshelf 5.4 merge (2026-10-10) adopts upstream's live-apply
ordinary-chip editor: changes save in memory on selection, deferred/coalesced
preview rebuilds follow, and Close flushes. It no longer offers Save/Cancel.
Profile-chip changes remain immediate. Clearing the size must remove only its
override, preserving other fields. Tests: `tests/test_shelf_cover_size.lua` and
`tests/test_face_out_shelves.lua`.

Cover text is chosen from each chip's long-press menu, not the global Cover
display menu. `cover_label_mode`, `cover_label_custom` and `cover_label_position` live on native tabs
(including nested shelves) or their profile-qualified `profile_shelf_*` record.
The same explicit Title/Author/Series/Custom/None choice drives ordinary and
expanded cover grids and physical shelves, including drills within that chip.
Unconfigured grids retain the legacy global default; unconfigured physical
shelves remain bare. Do not rewrite old settings or automatically enable bands.
Custom editing retains native tokens, debounce, Save/Cancel and a preview scoped
to the original chip/profile; other style edits must survive the save.
The widget's `_bookLabelMode` also drives grid label-strip/cache decisions.
`spineCoverLabel` passes a resolver to face-out covers only, never series boxes,
ornaments or the hero. Default placement stays inside the physical card, above
progress, or below grid covers. The optional `above` placement moves the grid's
existing strip before the book; group text remains unchanged. Physical labels
are separate widgets above the page block, budgeted from existing headroom and,
only if needed, proportional cover downsizing. Page-block, feet and shadow widths
must follow the smaller cover. Never paint outside the row or move the book's foot.
Keep the actual cover-card identity, bounded single-line text, native fade,
status glyphs, opening effects and bitmap ownership; label gestures forward to
that cover. Packing and row height must not change. An undersized row omits the
label instead of overflowing. Placement does not enable text or replace its mode.
The row's optional `label_position` and physical label's `above` builder are
explicit native seams; standalone Bookshelf without these options is unchanged.
The settings row's `book_cover_label` ID and the custom editor's optional scoped
target are explicit upstream seams. Tests: `tests/test_shelf_cover_labels.lua`.

The reviewed 5.4.1 import also has native `cover_text*` settings and a grid-only
caption picker. While embedded, `Editor.cover_text_external` hides that picker
in favour of OrbitUI's existing chip menu. Do not split storage across the two
systems or silently inherit parent captions: native/nested/profile `cover_label_*`
preferences stay independent and unchanged. `_booksLabelNone` must delegate to
the overridable `_bookLabelMode`, not read the native settings directly.
The shared custom editor's `_open` preserves the scoped target and function
preview callback despite the removal of its old group-editing mode.
The 5.4.1 global group-text control intentionally follows upstream: Show author
below series is an on/off switch; a stored Custom group mode reads as Author.
Retain the old custom template on disk for rollback. Book captions, physical
series-box labels and their completion badges are not group-text settings.

The 5.4.3 cross-shelf hero-height reference must query the adapter's scoped
`cover_label_*` modes across native/nested/profile shelves, not `cover_text*`.
Retain the Manga folder-strip exception and the live dock/footer reserve.
Do not change per-chip text placement, series-box captions or stored preferences
to make the new height arithmetic work. Tests: `test_shelf_cover_labels`,
`test_upstream_20261012` and native `_test_list_row_budget`.

Bookshelf 5.4 themes also work on the fixed profiles. Theme/deck identity is
`orbitui:<profile>:<chip>` for a fixed chip, never just `authors`/`latest`, which
both profiles share with native tabs. Keep theme choices in the existing
`profile_shelf_*` records, not synthetic navigation tabs. `themeShelfId` feeds
the theme resolver, planner, manual shuffle and ornament menu. Preserve profile
decks during native pruning and other visual fields during theme edits. Switching
profiles through Other shelves must rebuild even when the restored chip ID is
unchanged. Native tabs and nested shelves retain their own inheritance.
Since the reviewed 5.4.1 import, theme pickers target the actual nested shelf;
choosing its own theme must not modify its parent's or a fixed profile's theme.
Clearing the child's choice restores inheritance and the picker names its parent.
The independent transparent-title/footer override remains global, outside the
new theme parts; theme switching must not reset it. Native one-pixel bare-panel
gaps replace the old dark footer rule, including full-screen modules. Tests:
`tests/test_shelf_themes.lua`, `test_ornament_session.lua`, native
`_test_transparent_labels_footer.lua`. Opening-pose raster columns are clipped
to framebuffer bounds before raw pixel writes; temporary buffers are freed
even after a failed pose (`_test_faceout_pose.lua`).

### Active series-box design: upstream 5.5 trial

The user's subsequent 2026-10-16 request explicitly replaces OrbitUI's box
design with Bookshelf 5.5's native slipcase for testing. The previous design
and its tests are preserved on local branch `design/orbitui-series-boxes` at
`1ae66bd0`; the old two core modules are no longer shipped on main. This is an
approved C07 presentation change, not an upstream pin change or publication.

Native `bookshelf_series_boxes` and `bookshelf_series_box_widget` now own the
grouping, geometry, shadows and painter. OrbitUI keeps boxes enabled on all
eligible physical shelves, including both fixed profiles, without writing
settings or exposing a redundant native on/off switch. Grid/list, remote feeds,
search, opened series and native single-series chips remain unboxed. The
approved October 19 follow-up boxes named series even with one local volume;
the native `prepare` default still flattens singletons when the host opt-in
is absent. Fixed profile IDs must not
inherit an unrelated native tab's source or box preference.

The same follow-up adds folder-backed **Oneshots** boxes only on the fixed
Comics profile's folder chips (Manga/Serier and their folder drills). Match the
exact directory component, case-insensitively, within that chip's root, never
a filename, similar prefix or path outside the root. One box per actual path,
including nested title folders, using only the complete fetched membership.
Deduplicate files, preserve incoming folder order and retain original member
metadata. Do not infer other metadata-free folders to be series or apply this
folder rule on author, latest, TBR, next, search or remote sources.

These boxes keep `kind=folder` and a real path, with a distinct box-cache key.
Native tap/hold, image lookup, bulk selection and persistence use folder
identity, not a fictional series. Opening/restoring the folder fetches current
membership and disables reboxing within it. A one-book Oneshots folder remains
a box at its parent. No representative author/series ornament, series-name
binding override or MAL score may be assigned to the whole collection. Genuine
member series bindings and the shelf's default binding remain available.
Only view records change: never move files, edit metadata or migrate settings.

The open-topped box shows up to eight native member spines above a first-cover
sticker, with its name and full read/total count. Its width follows the native
member-width/name-fit cap. This trial intentionally does not apply our
former whole-box completed mark/fade or manga-style badge. Stored status and
badge/fade preferences remain intact. Keep the all-face-out policy for ordinary
books and opened series, per-chip cover sizing/labels, dock and ornament rules.

The approved 2026-10-17 follow-up preserves the first cover's actual aspect
ratio (portrait, square or landscape), fitting and centering it inside the
front board instead of stretching it. Keep the native box height and maximum
width. The later approved height/binding refinement raises the host minimum
from 70% to 85% of a cover width, still within the native maximum and available
shelf space. `SLIPCASE_COMPACT_HEADS` reduces the exposed member heads and
places the aggregate count there instead of reserving a band inside the front
board. Hide member glyphs in that compact head, avoiding half-visible or
count-obscured status marks; the full read/total still reflects all members.
Leave unused image space as the existing cover-coloured board. The count
shrinks to fit rather than losing digits;
the name stays centered on the whole board, not the narrower sticker. The
ordinary rounded sticker edge remains, but no count notch masks the image.
Crop only the cover widget's `CARD_BORDER` and copy its already fitted image
1:1, with no second anisotropic scale. Free scratch buffers even after paint
errors so the next redraw can retry. `orbitui_ui` enables the new optional
`preserve_cover_aspect` seam; standalone Bookshelf keeps its old default.
This is a small adaptation of the native painter, not a restored second one.

The initial October 18 rating sticker used the folder cards' CountBadge
renderer. The user's subsequent approved follow-up replaces that overlay with
a rounded top-left cutout in the cover, mirroring upstream's count-notch
stencil and its light edge. Keep the normal bold text font, shared badge font
scale and star-plus-two-decimal format, but use the box's name/count ink instead
of the folder-badge background/palette. A small optional `stickerLeftLabel`
hook returns host-owned text; the native painter fits it after image decoding,
without resizing the cover or reserving a new band. This masks only the corner,
not a new anisotropic fit or permanent edit of the artwork.

Keep `+N` and read/total in the head. The shelf's title placement controls
where the series name appears. Rating lookup alone leaves native box/cover geometry unchanged.
Omit both cutout and text if the complete
label plus rounded transitions cannot fit; never clip digits or collide with
another label. Missing/removed ratings restore the original corner on repaint.
Own/free only the added text on replacement, widget reinit and teardown.
Repeated adapter installation must not stack effects or alter tap/hold.
The optional hook is not a native Bookshelf dependency on MAL; standalone
rendering without it and folder-card badges are unchanged. See C06 for provider
ownership. Tests exercise the real stencil, including mirrored edges, fit,
repaint, day/night and custom-image refits.

The approved October 18 title-placement follow-up adds **Series box title**
to each shelf chip's hold menu. `orbitui_series_title_positions` stores only
explicit per-shelf choices, using the same native/nested and profile-qualified
IDs as other chip presentation settings. The November 28 revision defaults to
a single shelf-edge caption (`shelf`) without writing preferences. Existing
`below` (on the box under its artwork) and `overlay` choices retain their
placement, and `both` adds the shelf caption to the on-box strip. Use the same
display-only punctuation cleanup for the box and its caption. Preserve distinct
group headings, book metadata and paths. Keep this independent of individual-book cover
captions, folder cards, bindings and theme changes. Translate the new choices
to Swedish for Swedish locales and otherwise use English.

Pass `series_title_position` through the shared plan options/cache key. The
host geometry wrapper sets optional `title_on_cover` only on box shapes; outer
geometry, member widths, shadows, pagination and counts are unchanged. With
the flag, the native painter no longer reserves the title strip, bottom-aligns
the aspect-fitted image inside the normal inset and calls `paintStickerTitle`
before applying its rounded-edge stencil. The host paints an opaque
board-coloured band with the normal day/night name ink inside that image.
Use at most two bounded lines, re-fit after decoded custom-image dimensions
change, and keep clear of the MAL notch. Omit text on exceptionally tiny images
rather than overrun the cover. No image crop/stretch, source-artwork edit,
network lookup or new image-cache ownership. Own/free only the added title
text on refit, widget reinit and teardown; repeated installation is idempotent.
Standalone Bookshelf retains its prior title placement.

The next approved October 17 refinement stops normalizing member widths to the
box interior. Optional `memberSpineWidth` / `packSpines` hooks use the native
page-to-width curve, row-height/DPI calibration and shelf thickness percentage,
then pack a whole prefix left without stretching, squeezing or skipping books.
Use cached print/stable/calibre/filename counts, explicit filename markers or
fixed-layout PDF/CBZ/CBR/DJVU counts. Unknown and reflowable render/legacy counts
use the same neutral fallback; do not hydrate members or read their sidecars
for width. `cachedPageCount` reads facts without validating reading status, so
a changed status/mtime cannot temporarily discard a known width.
Keep the existing cover/outer-width bounds. Leave one contiguous shaded low
interior to the right and match its shadow silhouette; no phantom full-height
volume slots. At most eight whole members are shown, with `+N` for the hidden
remainder separate from the uncapped read/total. Extremely narrow interiors
may show no member instead of clipping its width. All series membership and
navigation remain complete. Standalone Bookshelf keeps fill-to-width unless
the host installs these hooks. Tests: `test_series_box_fill`,
`test_book_bindings`, and `test_upstream_series_boxes`.

Physical book binding is opt-in per shelf: Hardcover (unchanged default),
Paperback (thin, flush soft covers), or Kanzenban / large format. The approved
October 18 refinement replaces the former pale Manga/tankobon jacket with
Kanzenban: the same cover-derived colours and soft boards as Paperback,
12% taller where room permits. The optional `bindingGeometry` hook applies
before row packing and slipcase geometry, bounded by the actual standing
height (including face-out push) and content width. Grow cover width with its
height, never stretch its aspect or change page-derived member/spine thickness.
Keep partial filling, count labels and silhouette shadows. The styles are
presentation choices, not claims to know printed spine art or trim dimensions.
Legacy `tankobon` settings resolve to Paperback without rewriting preferences;
they must not silently select the taller Kanzenban style. Per-series overrides,
keyed by the same series identity as the native menu, win on every shelf and
in opened/pinned series;
Follow shelf removes only that override. Profile-qualified shelf IDs must not
collide with native or other profile chips. Store choices separately under
`orbitui_book_bindings`, preserving all existing settings and book metadata.
Pass the same choices through page planning and rendering; key both the plan
and spine bitmap cache by them. Face-out top blocks and opening poses must
retain the binding. Apply all matching runtime adapters so ornament spacing
and binding skins coexist. As of the reviewed 5.5.4 import, the standalone
component also offers native Hardback/Paperback settings. Native defaults and
rendering work without host hooks, but embedded OrbitUI retains ownership of
its three styles and saved namespace: hide the native chip binding toggle via
`book_binding_external` and suppress the native series toggle when the host's
`seriesBindingButton` exists. Never show two controls backed by different keys,
silently import native choices, or let native plan options override the host's
profile-qualified preferences. Covered by `test_book_bindings`
and the real-loader composition case in `test_runtime`.

Bookshelf 5.5.2 may use an explicit series image instead of the first cover.
Apply the same aspect-preserving fit to either source, using decoded image
dimensions rather than trusting stale file-size metadata. A missing/undecodable
custom image falls back to the first cover and may retry on a later redraw.
Keep cached source buffers owned by the image cache; free only owned scaled
scratch, including after blit failures. Do not move the count onto the picture.

Compact once before page planning and cache signatures; letter jumps use that
same native preparation. Use native full-group fetching, scoped restoration
and numeric series order. The adapter reads legacy `orbitui_series_files` into
the native `series_box_files` field on a copy, and writes both identifier-only
keys on new saves for rollback. Never widen a restored box to another filter
or profile or erase its old saved navigation. Redundant section badges remain
hidden inside series. Tests: `tests/test_upstream_series_boxes.lua`, native
`_test_series_boxes` / `_test_series_boxes_navigation` and existing status suites.

### Archived series-box design

The following specifies the old design retained on `design/orbitui-series-boxes`,
not the active upstream trial. Restore it deliberately, not during an upstream
merge; keep its original tests with it.

Series in the physical bookshelf are now one front-facing slipcase per series,
per the user's concept-B approval. Group the full filtered light list before
the page cache and planner, never a page-sized slice or an open remote feed.
Metadata-free folders must not be guessed to be series. A box retains its full
member list for native drill/bulk actions; author/genre groups keep their raw
members and a separate compact display list. Count display slots in the footer,
and use the same grouping for letter jumps. Opening a series exposes every
volume to the local planner and must not box it again. Preserve the box's member
scope across native drill restoration using identifiers, never cover buffers.
The first volume supplies the cover. Per the user's open-slipcase revision,
side width grows from 20% of cover width by 5 percentage points per additional
volume, capped at 45% (six or more volumes); the count always
shows the actual membership. Plan and paint share this geometry. Cover sizing,
author busts, plank/dock clearance and other view modes must remain intact.
The box is drawn procedurally, with an inset dark opening and up to six
separate rounded bindings, not an image or buffer per volume. `spineSlots`
reduces the visible binding count when there is too little room for proper
gaps. The adapter supplies native `bookLook`: reuse the first volume's planned
look and sample at most five additional visible members through the native
persistent colour cache, at construction only. Never decode all members or
retain their cover buffers. Missing covers use native stable fallback tones.
No preferences or metadata are migrated.
All procedural sleeve fills use `paintRectRGB32`, not `paintRect` (whose C
fast path discards RGB hue). The case board and rim keep a lighter version of
the cached first-cover colour, which is already luminance-capped for native
spine lettering; do not compound that clamp into a nearly black case. Only
the recessed opening and the contrasting title band are deliberately dark.
Night pre-inversion and native greyscale conversion still apply.
Its top and right side share the same `(side, -depth)` projection: the side's
lower edge recedes just like its upper edge, while the front sits level on the
plank. Preserve wallpaper in the unpainted front-left/rear-right corners;
never flatten these into a rectangular top strip or side foot. Rounded spines,
gaps, end highlights and the outer lip stay inside both rims and share that
projection. Use bounded drawing strips, not per-volume buffers, and make
pagination consume the revised widths while preserving the height budget.
The native `SpineShelf.recessColumns` seam returns one shadow column for an
ordinary book, preserving its existing geometry. The series adapter instead
uses `Boxes.shadowColumns`: joined strips matching both sloping edges and the
actual inset from the row baseline. Both asset and fallback shadow painters
must consume them. In particular, the contact shadow must rise with the rear
foot, not leave a flat rectangular band under the side. Build these bounded
strips only for visible boxes, not per frame or per series member.
The front's slim dark title band shows the series name only, without a volume-count
line. Its top-right read/total badge uses the native `bookshelf_count_badge`
renderer (including badge scale, colours and night-mode recolouring) and counts
only canonical `finished` statuses from `Repo.readProgress`, like manga stacks.
Count the box's deduplicated, scoped membership, never a stale group aggregate
or percent read. Sweep members only when building a visible box, using the
native progress cache/invalidation; no status reads during planning or paint,
and no extra persistent count cache. Keep the badge inside the front face and
clear of the title. If a face is too small to fit it, omit it rather than
overflowing the slot. This does not change other views' badge preferences.
When every member of a nonempty box is finished, add the native completed mark
and the ordinary finished-book fade. `SpineWidget.finishedDecoration` is an
optional, render-only factory: it composes a synthetic finished record with no
filepath/cover, returning the native tickbox/bookmark, its real painted bounds
and the existing fade amount. Preserve `progress_badge_style`, the legacy badge
toggle, badge size/colours/night recolouring, and the independent
`fade_finished_books` / `finished_fade_enabled` choices (recessed fade wins).
Do not use the folder fade preference or the representative volume's status.
Place the mark above the title label; paint the silhouette fade before labels
and the mark, with no double-blended edges or wallpaper/plank wash. Keep the
title's explicit contrasting ink and binding colours safe on night-mode flips
and greyscale screens. Use bounded
strips rather than allocating another cover buffer. Reuse the read-count sweep;
partial/unknown/empty membership has no completed treatment, and a rebuild
after reverting a member's status must remove it. Source book status is never
changed. The helper does not alter ordinary book rendering.
The factory's blank synthetic card MUST have explicit dimensions: KOReader's
`OverlapGroup:init` queries every child's size even with an explicit group
size, while bare `Widget:getSize` returns nil. The completion tests deliberately
model this strict contract so a fully read box cannot reintroduce the crash.
Inside a series drill, or a `single_series` chip with no deeper drill, omit
the redundant black section badges below the planks; retain the series heading
and all individual books. `spineShowSectionBadges` in the series-box adapter
supplies the optional `rowWidget.show_section_badges` render policy. Do not
change planning, section metadata, settings or other views. Recompute it for
each row build, including in-place swaps, so leaving the series restores normal
badges and the deferred overlay cannot retain stale labels. Without the hook,
standalone Bookshelf retains its original badges.
Sources: `core/orbitui_series_boxes.lua`, `core/orbitui_series_box_widget.lua`,
`adapters/orbitui_series_boxes.lua`. Tests: `tests/test_series_boxes.lua`.

### Other presentation contracts

Per the user's 2026-10-04 approval, alphabetical bookcase ordering interleaves
series/folder blocks with standalone books. Use the series name as the block's
title, falling back to its first volume's title; author order uses member author
metadata. Keep volumes in ascending numeric order even when reversing the block
alphabet. Sort before slicing, preserve section labels/paths and member metadata
(including C11 ornament matching), and use the same producer/keys for letter
jumps. This policy applies to title/author/series-primary sorts only; date,
status, filename and manual ordering, and grid/list modes, stay native. Never
rewrite stored priorities. The repository's optional `orderShelfSections` and
`orderShelfSeries` hooks are installed by `adapters/orbitui_shelf_sort.lua` via
the UI adapter; the pure policy is in `core/orbitui_shelf_sort.lua`. Reuse the
native SortEngine and existing light metadata, not new I/O or cached covers.
Tests: `tests/test_shelf_sort.lua`; device cases in `SHARED_UI.md`.

Shelf row sizing must subtract the live SimpleUI dock height before splitting
the remaining viewport. Use the shared visible pagination reserve, not just its
outer box: negative top margins can paint controls above that box. Keep this
consistent in `_collapsedSpineSplit`, `_layoutPrimitives` and `_rebuild`; do not
fix overlap by clipping books or changing stored row counts. Tests: Bookshelf
`_test_tall_screen.lua` and `_test_pagination_footer_reserve.lua`.

Material Symbols is opt-in **per icon**, never a whole-pack preset. This corrects
alpha.6's bulk replacement per the user's startup-crash report and request.
Keep existing Nerd Font and image selections, and do not change KOReader's
global symbols/fallback face. Render Material through the existing image paths,
not a custom text font. Preserve the small generic icon/picker seams documented
in `ICONS.md`, including image-only destinations and live titlebar resizing.
Material weight is a per-icon choice (200/300/400/500), saved only when an icon
is selected. Per the user's explicit request, unweighted Material selections
now default to 300 instead of 500; other icon sources remain unchanged. Changing
a preview weight or cancelling must not write settings or alter another icon.
Solar Outline, Solar Line Duotone and Tabler are additional SVG-only per-icon
sources, not presets. Their native shapes/opacity stay independent of Material
weights. Keep the custom manga adaptations, attribution, lazy catalogues and
OTA-safe SVG identities. No global font changes or automatic icon substitution.
Tests: `tests/test_icons.lua`.

Solar Colour and Solar Mono add all 220 SVGs per style from the separately
pinned pxlflux Solar Icon Pack. Keep these sources distinct from Solar Outline
and Line Duotone. Import artwork and license notices only, never the upstream
installer, `pack.lua` or updater. Preserve colours, strokes, opacity and geometry;
use the native colour-preserving image route for Home quick actions and dock
styles, not a recoloured alpha mask. Selection is per icon with no whole-pack
application or startup setting writes. Preserve whitelisted identities and OTA
rebasing (`solar-colour:pack-library`, `solar-mono:extra-rakuyomi`). The builder
and full source/hash inventory are `scripts/build-solar-pack.py` and
`assets/vector-icons/pxlflux-{source,generated}.json`. Tests also cover all icons,
both styles, categories, search, cancellation, native menu registration and
palette preservation (`tests/test_solar_pack_assets.py`, `tests/test_icons.lua`).
The v1.1.0 artwork update adds 60 supplementary icons per style and refreshes
Instapaper/Z-Library without renaming existing identities or rewriting choices.

The built-in SimpleUI `night_mode` quick action retains full icon contrast in
both day and night mode. The default icon and caption indicate the target mode.
The settings label stays stable. Day Mode defaults to the bundled Solar Colour
sun. Each mode takes its own icon override, and clearing it restores that
mode’s default. A custom action label applies in both modes. Full contrast applies regardless of
the chosen SVG, bitmap or font glyph. `adapters/orbitui_icons.lua` wraps the
canonical `getEntry` and copies the shared dynamic entry before clearing only
its `dim` flag. Keep native toggle execution, real screen state, labels, icon
overrides and other actions' dimming unchanged. This applies to quick settings,
Home quick-action rows/lists and the dock; it writes no settings. Regression
coverage is in `tests/test_icons.lua`.

Source: Bookshelf `lib/bookshelf_settings_store.lua`, `lib/bookshelf_widget.lua`;
SimpleUI `modules/module_recent.lua`, `features/library/sui_recent_hidden.lua`,
`engines/sui_screen_engine.lua` and `infra/sui_store.lua`.
Tests: Bookshelf `_test_transparent_labels_footer.lua`, `_test_background_menu.lua`,
`_test_grid_labels.lua`; SimpleUI `_test_recent_hidden.lua`, `_test_progress_badge.lua`.
Verify Home section labels, long-press actions and retained configuration on device.

Section labels are fresh widget instances, not cached widgets which KOReader
may already have freed. Keep pagination callbacks bound to their own screen
and retain screen identity in the primitive label signature. Upstream 2.7.5's
cache-key fix is represented without restoring its widget cache.
Regression coverage: `tests/test_simpleui_upstream.lua`.

Bento Top Margin is per module, including the first module of each column and
later modules stacked in that column. Align columns to the row's top edge;
do not reintroduce the leading column's shared gap or vertical centring that
moves neighbours when one margin changes. Preserve the extra first-row padding
when the topbar is off, full-width spacing and horizontal centring of narrow
rows. Cached layout fingerprints include gaps as well as widths/order. Labels,
backgrounds and clock/book refresh slots stay attached to their own cells.
No settings migration. Regression coverage: `tests/test_simpleui_bento_margins.lua`.

Layout saves preserve per-item visibility for modules that remain placed,
including a hidden clock face with the date/battery still visible. Apply module
enable/disable and text-style resets only to changed membership, not a reorder
or page move. Keep editor drafts and persisted layout tables separate on both
load and save: LuaSettings retains references, so aliasing silently defeats the
upstream membership comparison after the first edit/save. Home and custom
screens keep independent layouts and refresh targets. Regression coverage:
`tests/test_simpleui_upstream_20261006.lua`.

## C08: Assets, data and recovery

December 26. In hosted Bookshelf 7.0.2, preserve per-book preferences and
poses in their existing settings when the v4 relocation has not run. A
rollback must still find them. On an installation already marked v4,
continue using its database. Apply the same decision to shelf appearance
and per-book access before reading or writing either store.

The November 11 SimpleUI cover-editor import retains the existing native
File Manager cover action in OrbitUI. The standalone component can expose
its new editor. Hosted activation needs a replacement that preserves the
current custom cover on write failure and coordinates with Bookshelf's
cover choice and invalidation paths. The current bookshelf picker and
BookOrbit/Hardcover ownership remain in use. Home invalidates its cover
cache when the existing BookInfoManager path clears the cover columns.

November 10 post-beta.2 upstream: connected SimpleUI collections remain an
explicit user choice. Hosted startup does not automatically synchronize every
stored rule. Both the base metadata query and filtered query must complete
before membership changes; a query failure must not look like an empty result
and remove existing members. Manual/open synchronization respects the native
scan-on-show preference. No migration of existing collections is implied.

November 4: do not expose new folder deletion in hosted OrbitUI while native
cleanup purges sidecars BEFORE fallible folder removal. Move/rename remain.
New publication-date display facts add columns without recreating a database;
local date editing does not rewrite EPUBs, read status or external services.
Keep 1.0 stable/tag/assets separate from 1.1 previews and use exact lazy helper
embeds to preserve old API-1 inventories/bootstrap. Wallpaper page/tab/close
retirement prevents stale settings writes, and extreme fit allocations fall
back safely without rewriting saved preferences or original images.

The October 25 Bookshelf 6.0 migrations are copy-only while hosted: retain the
old main-file ornament-deck snapshot and its auxiliary-store copy when SQLite
imports it. Code rollback can read the old snapshot; it does not undo later
deck/layout edits. New module-grid positions may be added, but keep legacy
size/page fields for old code. Standalone component migration remains native
when the optional host flags are absent. Failed SQLite import/commit preserves
its source and memo, rolls back and remains retryable. Existing flat/native
paths, profile namespaces, custom ornaments, book sidecars and reading data
must not move. Tests: `test_upstream_20261025`, `_test_ornament_decks_db` against
real SQLite, and the existing storage/ornament/profile suites.

Bookshelf 5.5's author-photo lookup is explicit and separate from the bundled
bust ornaments. Bulk discovery keeps existing/manual images; a failed install
must keep prior files in every format. Rename the completed replacement before
removing obsolete extensions. Photo discovery still recognizes both image-library
roots and both author-name orders. The page-count crash quarantine is separate
from reading progress, and its memory limit is applied only in the render child.
The metadata scanner's temporary nil-count plural guard is restored on success
and error; it must not become a permanent global gettext replacement (C06).

SimpleUI visual defaults remain stable across merges: titlebar, pagination and
cover-title strips are transparent over wallpaper unless explicitly configured;
cover shadows remain opt-in at the existing 4px base. Currently Reading retains
detailed stats and left-aligned descriptions by default. New appearance choices
must not rewrite existing settings. The new placeholder hook and bounded shadow
cache follow C01/C04/C06 ownership rules; see the October 9 follow-up tests.

The October 17 surface migration splits old looks into tone/frame/opacity and
old navigation styles into Full-width/Floating. Copy only into unset fields;
retain old look/style/transparent flags for rollback, and respect explicit new
choices. Preserve legacy bar getters/setters and titlebar-button opacity as an
independent field. Quick-setting button opacity must still render and remain
editable. Backup/preset schemas retain old fields as well as the new ones.
Tests: `tests/test_upstream_20261017.lua`, `tests/test_navbar_margin.lua`.

Embedded resources resolve relative to their component, not the outer plugin
root. Preserve fonts, icons, translations, wallpapers and license notices in
runtime archives. Legacy cleanup must never target the retained old installs.

Shared Material assets resolve from the active OrbitUI runtime root. Keep named
icon selections stable across OTA slots; rebase packaged image-only paths.
Keep explicit weights stable too. Legacy unweighted paths/tokens use the current
default (300); retain flat SVG aliases for older path consumers. Package all
four weight variants and never instantiate a variable font on the reader.
Preserve the pinned source/license, static subset and matching SVG inventory
(`ICONS.md`, `tests/test_material_assets.py`, `scripts/check-package.lua`).
The temporary alpha.6 Material recovery patch only masks affected icon reads
in memory. It must not delete or flush settings, restore a whole old snapshot,
replace global `require`, or bypass the user's existing preload interceptors.
See `recovery/README.md` and `tests/test_icon_recovery.lua`.

Keep the existing settings filenames and schemas unless a separately reviewed,
recoverable migration is required. The automatic first-run snapshot is limited
to UI settings and Bookshelf-owned links; it is not a full device backup.
Never overwrite a completed snapshot or erase sidecars/progress to roll back UI.

Beta 1 also recognizes a native-only Bookshelf 5.3+ installation without moving
its files. Select the native layout only when `settings/bookshelf/settings.lua`
or its `.old` exists and neither flat `settings/bookshelf.lua` nor its `.old`
exists. Keep this decision fixed for the session; flat wins if both exist.
Native settings, auxiliary stores, SQLite companions, caches and status-line
keys stay native. Flat installations retain the old global reader-key wrapper.
Backup native top-level Lua files before component startup and detect them as
an existing setup, not fresh onboarding. Preserve all ornament paths. Tests:
`test_bookshelf_storage_native.lua`, `test_bookshelf_storage.lua`,
`test_backup.lua`, `test_setup_ui.lua`. No storage move/import is authorized.

The approved standalone-configuration work adds a host-owned setup guide
(`core/orbitui_setup.lua`, `adapters/orbitui_setup.lua`). Detect fresh versus
existing configuration before component initialization and persist that decision
in the versioned `settings/orbitui/setup.lua`, never in credential/history files.
Existing installations are not automatically reconfigured. Draft edits and
cancellation must not write UI choices; save only on reviewed confirmation.
Keep existing Home pages, scope IDs, book-close target and accounts. Suppress
embedded SimpleUI onboarding and its automatic first-run startup override only
when OrbitUI owns the instance. Reader-first startup defers automatic setup;
teardown invalidates pending UI callbacks. Optional-integration inspection is
local/read-only and must not call providers or expose tokens.
Tests: `test_setup.lua`, `test_setup_ui.lua`, `test_runtime.lua`,
`test_simpleui_upstream_20261009.lua`. Device acceptance remains required.

The 2026-10-04 Japan ornament request permits one narrow, reversible presentation
migration: disable exact copies of the two bundled stock plants after the Japan
pack has installed successfully. Keep the SVG files, all custom drawings, pack
enablement and frequency settings. Use an independent one-time defaults marker;
never repeat the disable after the user re-enables a plant. Failed copies or
settings writes must not commit that marker. See `ORNAMENTS.md` and
`tests/test_japan_ornaments.lua` for legacy-root and interrupted-install cases.

Source: `core/orbitui_backup.lua`, component embedding changes in `UPSTREAM.md`.
Tests: `tests/test_backup.lua`, `test_runtime.lua`, `scripts/check-package.lua`.
Recovery procedure: `MIGRATION.md`.

## C09: Reviewed imports and explicit releases

The January 1 import keeps API 1 module identities across the SimpleUI file
split. Update the embedded source map and archive exclusions together. Retain
the combined plugin entry point, updater and file ownership.

December 26. Bookshelf 7.0.2 adds 16 lazy modules. Keep their source
files export-ignored and available through the generated registry
(549 canonical paths, 173 embedded). The installed API 1 inventory
remains exactly 2,000 files including the manifest.

December 12. Bookshelf 6.9 adds `lib/bookshelf_lean` and
`lib/bookshelf_painted_at` to the canonical lazy registry. Both have
export exclusions to keep the runtime at 2,000 files including the
manifest. Standalone updater fixes in the imported history do not
change OrbitUI's ownership of installation and rollback.

November 15 adds a Turkish Bookshelf catalog. The complete message and
attribution data lives in the existing generated registry, with the usual
source-location comments omitted. If a reader supplies the native catalog
file, it takes precedence. Preserve API 1 and the exact 2,000 installed paths.

November 11 post-beta.3 advances SimpleUI to e6eb04720. The five new
modules use the existing exact-source registry (40 embeds, 419 canonical
identities), preserving API 1 and all 2,000 installed paths. The audited
main push and private package check leave the published preview at beta.3.

November 10 post-beta.2 merge-only advances only the reviewed upstream pins
to Bookshelf f99a5bc4 and SimpleUI a2b677bc. Preserve public beta.2/VERSION,
original bootstrap and the exact 2,000 installed API1 paths: rule-collections
and sort-sheet are exact-source lazy embeds (35 total/414 canonical identities).
Use a private candidate for seal/upgrade checks, then restore public dist bytes.
Standing audited main push is not a new beta, release or device install.

November 10 updater presentation work preserves the original bootstrap/API 1,
2,000 installed paths and public same-labelled package. Optional numeric progress
never changes installer authority: child downloads/prepares, parent verifies its
job and unchanged active selection before activation, then restart is explicit.
Native Trapper owns termination/reaping; canceled, closed or superseded jobs may
not activate even if a late successful result arrives. Quiet startup maintenance
keeps native invisible-resend mode. Each progress channel exclusively creates
its own directory, uses bounded atomic numeric packets and only removes known
plain files in that directory; replaced/unknown entries stay untouched. Missing
progress storage or display errors do not weaken TLS/checksum/inventory/path/
bootstrap checks or invalidate an otherwise safe update. Five-percent/256-KiB
throttling bounds repaints; no invented percentage when total size is unknown.
Approved implementation is local only, not push/release/device-install approval.

OrbitUI confirms a newly activated version once, after its first successful
startup, using the version of the running OrbitUI package. A recovery notice
takes precedence. The hosted SimpleUI component records its own version
silently since OrbitUI loads both components together on restart.

November 1 post-Beta-28 merge-only request retains the public Beta 28 archive,
VERSION and stable bootstrap/API 1. Two new Bookshelf 6.2 helpers are exact-source
lazy entries in the existing registry: 22 embedded entries, 405 canonical module
identities, identical 2,000 installed paths. No assets/languages are removed.
Seal a private development candidate for source/hash/native-installer checks,
then restore public dist bytes. Never publish that same-version test ZIP as a
replacement Beta 28. Standing audited main push is not release authorization.

October 31 Bookshelf 6.1 merge-only retains VERSION/public Beta 23 and the
API-1 bootstrap/path set. Seven new Bookshelf helpers bring the exact-source
lazy embedded registry to 20 entries (403 canonical identities), not seven
new installed files. C01–C11 remain unchanged: new page layouts preserve host
profile/face-out/binding/caption/ornament overrides, BookOrbit Tags and lazy
technical details, folder/plugin actions and reader-return ownership. Visiting
View mode must not migrate unset legacy views. New cache budgets/last-use
recency retain bounded cancellable housekeeping and honest failed-delete
accounting; no synchronous full-directory sweep is permitted during paint.
The new font clone fix does not authorize mutation of incompatible user patches.

October 30 merge-only keeps VERSION/public Beta 16 immutable. Thirteen new Lua
modules are exact source strings in metadata on the existing generated registry,
not extra installed paths. Canonical loader compilation is lazy, real-file and
preload overrides retain priority, aliases share identity, parse errors propagate.
Verify source parity/syntax, sealed all-root tests, unchanged old inventory and
native older-installer upgrade/rollback. Stable bootstrap/API-1 limits stay fixed.

October 28 merge-only maintenance preserves VERSION Beta 14 and all public
tag/asset bytes. API 1 still allows at most 2,000 installed files including the
manifest. New Hazel originals remain tracked unchanged; sealed packages embed
their exact PNG bytes in an existing critter resource rather than add runtime
paths, remove old assets or raise old installer limits. File-based/user overrides
and existing cache/pixel/alpha ownership remain unchanged. The package audit must
check old path-set equality, embedded source-byte parity and unchanged bootstrap.

October 28 user-approved package-size work omits only developer source-location
comments (`#:` lines) from the component `locale/*.po` files when sealing a new
build. Tracked upstream sources and all runtime paths/languages remain intact;
headers, plural rules, messages, flags, legal notices and translator credits are
unchanged. Manifest sizes/hashes describe the optimized bytes. Source-parity
audits must apply this narrow documented transform to PO files, not waive their
integrity checks. Compiled catalog semantics must remain identical. No language
pack split, cache/rollback cleanup, bootstrap change or publication is implied.

The separately approved October 28 storage-cleanup step runs only after the
host confirms healthy startup. A deferred, serialized Trapper worker may
collect at most one strictly older unselected runtime per start, after full
integrity verification of both retained packages. Always keep the factory root,
current and previous selections, pending/equal/newer candidates and unknown or
modified files/directories/links. Require a complete manifest-verified old
runtime before atomically renaming it to `.orbitui-versions/.orbitui-gc-<slot>`.
Keep its manifest until last; resume only when every remaining entry is known
and byte-identical. Recheck activation state and plain paths during deletion;
on uncertainty keep the remainder. No generic recursive delete may collect
arbitrary hash-named slots during preparation. Cleanup must not block startup,
change activation/recovery records or touch settings, caches, reading data,
artwork, standalone installs or external sync owners. Prevent a stale rollback
confirmation from changing selection while the update worker is busy. Preserve
bootstrap API 1 byte-for-byte; no publication is implied by this change.

The monitor can fetch refs and update its one status issue only. It cannot merge,
open merge PRs, advance integrated pins, tag, release or publish OTA. Publishing
to users remains a separate explicitly approved action after reviewed changes.
Both embedded legacy installers remain blocked; OrbitUI OTA must stage and
validate the whole package, not update one component independently. Preserve
the stable bootstrap, deferred activation and previous-version recovery.

The approved 2026-10-19 app-store compatibility work keeps all three bootstrap
files and API 1 unchanged. The active runtime may verify a strictly newer external
root installation after healthy startup, snapshot only its verified inventory and
defer activation to the main process/restart. Never reset the pointer merely
because factory and active versions differ, execute candidate code during copy,
or discard the previous OTA slot. Record an external candidate before activation
to prevent failed-start/manual-rollback loops; explicit Retry is the recovery for
an interrupted marker/pointer write. Beta 1 needs the feature via internal OTA
before it can detect future external overwrites. Tests: `test_external_updates`,
`test_updates` and the full-package native `smoke-ota` scenario. Device acceptance
is separate; this change is not publication approval.

Source: `.github/workflows/upstream-watch.yml`, `scripts/upstream_watch.py`,
`sources.json`, `adapters/orbitui_updates.lua`, `core/orbitui_ota.lua`, `orbitui_bootstrap.lua`.
Tests: `tests/test_upstream_watch.py`, `test_updates.lua`, `test_runtime.lua`,
`test_bootstrap.lua`, `test_ota.lua`, `test_http.lua`, `test_release_package.py`.
Full device acceptance, including the OTA UI, is still outstanding.

Beta 11's hosted component menus must show the running OrbitUI version and its
actual preview/daily/recovery preferences, not standalone component versions,
branch selectors, wake notifications or upstream changelogs. Standalone menu
builders retain their fallback when no host seam is supplied. No component
installer is re-enabled. A GitHub HTTP failure carries only safe status/rate-limit
diagnostics; respect bounded retry/reset hints within the session and never
claim generic 403s are proven rate limits. Trapper must retain those diagnostics
without exposing raw bodies, headers or signed URLs and without activation.
Coverage: `test_update_menus`, `test_updates`, `test_http`.

## C10: Shared panels, search, settings and Home shelves

November 11 overview extends the earlier Tags-only presentation contract:
already indexed local EPUB tags may also appear on the book overview. The
existing Tags tab and all its tools remain reachable, including explicit
BookOrbit loads. Opening either view may call `embeddedTags(file,false,true,true)`
once: this validates one per-file cache against the source stamp and never opens
an archive, updates an index or starts a request. A miss is not a claim that the
EPUB has no tags. Native subjects/genres and BookOrbit tags remain distinct.
Closing to a native tab transfers the original final-close callback once and
keeps the actual shelf/lightweight controller; it must not initialize a second
hidden shelf or lose userpatch/plugin actions. The native Information tab must
be selectable by ID even after the host inserts it among native tabs.

November 10 approved Aleph-list point 5: independent optional Finish forecast
Home module, also selectable through the existing dashboard module registry.
Use stable id `orbitui_finish_forecast`, default OFF, no automatic placement,
Continue reading replacement, status writer, schema/index, account or network.
Keep native recent-context preparation owned by SimpleUI; forecast discovery,
height/preview/build itself must do no sidecar/DB query or document/cover open.
Only a live visible owner schedules preparation after rendering. Preview and
no-owner contexts must never cancel/replace a real placement's job or lease.
Native SUI module settings can refresh Home while the modal stays open. An
explicit Refresh remains idle until its current mounted card is visible;
its instance-only paint wrapper may enqueue one deferred job, never read
metadata/SQL in paint, close/raise a modal or auto-retry paused work. Preserve
the original paint arguments/results and old-widget retirement identity.

Use native findSidecarFile/openSettingsFile, not repairing DocSettings:open,
flush/close or history mutation. Refuse nonplain/symlink/over-512-KiB metadata,
untrusted checksums, a book newer than its sidecar and mismatched DB/sidecar
page counts. Query a private, short-lived read-only SQLite handle; never call
the shared index-creating opener, checkpoint/migrate or write statistics.
Respect Statistics sync guard; 40 ms busy timeout bounds lock waits, not CPU.
Select the latest native book row for its validated 32-hex checksum, use the
native start-time index for a fourteen-complete-calendar-day window and accept
at most 4,096 events. A 4,097th sentinel means no partial prediction. One
bounded synchronous SQLite query is not preemptible; no Bigme timing claim.

Page-speed sample uses only matching total_pages, ten distinct pages and at
least 300 seconds after a 120-second cap per page. Other valid pagination may
contribute capped daily reading time, but never to the page-speed divisor.
Date also requires three active days; divide this book's reading seconds by
all fourteen days, including inactive ones. Exclude partial today/future/old
events and malformed/nonfinite/out-of-range values. Never substitute global
reading time, another book, a fabricated default speed or page units after
reflow. Date is approximate, rounded upward and advanced by local calendar
days at noon (DST safe), not a deadline or completion/status change. No exact
date beyond one year. Explain insufficient/finished/unread/onhold/missing/
pagination/limit/sync/error/changed/paused states and allow explicit Refresh.

Eight in-memory states max, five-minute/day/file/sidecar/DB/WAL invalidation,
no persistent forecast data. Close RO handles on success/error before refresh.
Owned job tokens and leases reject canceled/dequeued/old-widget work; guard
real owner, parked/hidden/modal, current book, Home/dashboard page and navigation
generation before and after reading. Suspend/rotation/teardown/navigation
retire; resume does not automatically retry paused work. Native close/metadata
events invalidate for the next normal build. Fixed native clips/bounded text
prevent tiny cards painting over the dock; Font:getFace scales fonts once.
Host cleanup errors cannot swallow component/Next events or alias cleanup.
No installed-path/identity/API1, component/pin/watch/version/publication change.
Tests: test_finish_forecast, test_host; actual native SQLite with minimum/
current statistics schemas and read-only/query-plan/byte checks is separate
from physical Bigme rendering, latency, permissions/WAL/sync acceptance.

November 10 approved Aleph-list point 4: a compact reader panel in the existing
book-panel adapter, not a replacement config dialog, header or reader. The
initial optional-only entry policy is amended explicitly below.
The reader-only Tools entry and `orbitui_reader_panel` Dispatcher action must
stay lazy on ReaderReady. Tools call only the live native TOC, bookmarks,
full-text-search input, book-info, go-to-page and original ReaderConfig modules, plus the owned
reference drawer; preserve HandlerSandbox callable-table semantics and native
close/focus ownership. Missing tools are disabled; isolate errors without
swallowing component events/alias cleanup. No global menu/class wrapper.

November 10 approved reader-bottom-sheet follow-up: independent native widgets,
bottom anchored, bounded header/position/chapters, readable black selected tabs,
native tool tiles and four prepared book records per page. Preserve the lazy
controller and all guards below; a native ButtonDialog fallback retains safe
functionality if the richer renderer is unavailable. Never silently certify a
fallback as a successful rich render. Only an already-loaded RAM cover-cache
hit may supply a borrowed image: retain its reference, never dispose the
cache's buffer or request an upscale, extraction, decode or new cache/index.
Uncached covers stay placeholders. Body scrolling reserves the native bar's
actual getScrollbarWidth(), including its retained pre-rotation scaling;
fixed tabs/close/footer remain accessible. Revision guards reject old page
buttons; pause updates only its fixed-height status label, not the modal stack.
The optional Library button follows ReaderMenu's native onClose/showFileManager
route only after a live explicit tap. No Home-origin override or global hook.

November 11 approved visual correction restores the accepted sketch's reading
badge, outlined position/segmented tabs/tool tiles, regular divided action rows,
compact paged book rows and icon footer. Keep original Reading settings and the
optional AI action accessible. Coverage/missing-record explanation belongs
behind an explicit information row, not a permanent large warning; its fixed
label must still accept an in-place pause update while another modal is above.
Book/chapter time left is a once-per-sheet in-memory snapshot of the matching
reader/document's enabled native Statistics instance, requiring observed pages
and a finite positive average. Use native getTotalPagesLeft, chapter flow rules
and getTimeForPages/duration preference; never query DB/history, force statistics
initialization, fabricate a default speed or write reading data. Missing data
has honest explanatory copy. Short screens keep book time in the compact header.
This live estimate is distinct from the optional bounded Home Finish forecast;
it neither computes a finish date nor inherits that card's fourteen-day query.

November 10 explicit user amendment: **default-on bottom-gesture entry**, with
an immediate opt-out under Reader panel & X-Ray, replaces the earlier optional-
only entry/default-off suggestion. `orbitui_reader_bottom_panel` defaults on
unless explicitly false; never write the default or alter native activation/
reading preferences. ReaderReady installs only two wrappers on the live
reader's own config instance (onTapShowConfigMenu/onSwipeShowConfigMenu), not
its class or onShowConfigMenu. Keep all native touch-zone IDs, geometry,
overrides and north-only/tap/swipe rules, including extended pan zones. Off
delegates captured native callable handlers with exact arguments/returns;
the next eligible gesture changes immediately without restart. Direct native
keyboard/Dispatcher ShowConfigMenu stays native. The new **Reading settings…**
row below Go to page closes only the owned panel and calls untouched native
onShowConfigMenu, so original margins/fonts/config panels stay reachable with
no recursion. No component or native source import/modification.

Bottom entry stops native selection indication, disables hinting for the owned
modal, emits HandledAsSwipe to stop an in-flight pan and restores hinting once
on close, only for the same reader/document/config/settings. No hint/event is
sent to a replacement reader. Covered/parked/stale/asleep readers cannot open
either menu through captured gesture wrappers. Owned partial work is retired
on failure, with hinting restored before native fallback. Reader replacement,
close and teardown restore original raw/inherited method slots only while
still owned; never clobber a later third-party wrapper. Any captured wrapper
left in another wrapper's chain becomes a native delegate for a still-live
reader and is inert after reader replacement. Rotation keeps native touch-zone
registration and closes the old owned sheet; resume never opens anything.

The optional AI row probes only already-instantiated live reader-owned plugins,
never requires/loads/enables/installs them. The AI namespaced preference
(`orbitui_reader_ai`) is auto (unset/invalid default), xray,
koassistant or off. Auto prefers active standalone X-Ray then KOAssistant;
neither hides the row, forced missing stays disabled without silent fallback.
Changing this choice writes only that preference, with refreshed radio feedback
in Integrations > Reader panel & X-Ray. Standalone X-Ray uses its native
showFullXRayMenu. KOAssistant uses showCacheActionPopup only after checking
the selected book/xray action is enabled and cache_as_xray=true, so a custom
action cannot turn a navigation tap into immediate model execution. Native
provider UI owns viewing, scope/spoiler handling and explicit generation/costs.
Revalidate provider/reader/file before any handed-back explicit execution.
No credential/config migration or shared artifact/schema claims. X-Ray is
explicitly NOT installed on the user's device in this task. API review is not
physical acceptance, nor permission to release/install.

Also reading starts only on an explicit tab/Refresh tap: inspect at most 200
native history entries and show at most twelve other unfinished local books.
Yield after four entries or an 8 ms budget (one native filesystem read is not
preemptible). Exclude current/duplicate/remote/hidden/dim/deleted/complete/
abandoned entries; progress must be finite and strictly between zero and one.
Use native sidecar discovery and `DocSettings.openSettingsFile`, never the
repairing `DocSettings:open`, close/flush, history reload/mutation, whole-library
walk, cover/archive/document open, network or a new index/schema. Refuse
symlinked/nonplain/oversized sidecars (512 KiB); custom title reads are bounded
to 256 KiB (title and author) and otherwise fall back to doc_props/filename. Missing metadata and
bounded coverage are disclosed, not repaired. Tools rendering performs no
history or sidecar reads. No reading-data writer belongs to this panel; the
two explicit namespaced choices above are the only new settings writes.

Before a result opens, recheck live reader/document/settings/navigation,
active window/optional matching confirmation, file stat, history membership,
hidden status and fresh unfinished state. Use **native ReaderUI:showReader**
with the file as its only explicit argument; do not use the Home-oriented
ScreenEngine opener, set a new Bridge return origin, manually close/create a
reader or bypass native ShowingReader/ReaderReady/profile/save/sync ownership.
Retain ask-before-open. Native ConfirmBox calls OK before closing itself;
detach only its matching ownership so it is closed exactly once. Retire only
owned windows/jobs/confirmations, reject replaced/dequeued callbacks and do not
raise new windows over a foreign modal. Covered work pauses in place with
explicit retry; sleep, reader replacement, close, reflow, rotation and Home/
shelf navigation retire it, and resume never reopens. Other than the approved
bottom-gesture default, no default placement, installed file/identity/API1
increase or source pin/watch/version change.
Match native input dispatch by ignoring passive toasts when finding the
foreground reader sheet. A generation change still invalidates old book/tool
actions. A fresh tab or Refresh tap can rebuild only if the same live reader
is directly below the foreground sheet. The owned foreground sheet can close
even with a stale navigation snapshot. Foreign modals still block actions.
Tests: test_reader_panel, test_entrypoint, test_host; optional whole minimum/
current native handlers, dialog/confirmation and doc/central/legacy/custom
light-reader supplements. Stub font/document/render boundaries are not Bigme
touch/keyboard/visual/performance/profile/sync acceptance.

November 10 approved Aleph-list point 3: a lazy, explicit per-book reader
reference drawer in the existing book-panel adapter, not a replacement reader,
header, bookmark manager or globally wrapped image viewer. Native reader menu
and reader-only Dispatcher actions expose it; no floating badge, layout change,
automatic capture/preview or scanning on ReaderReady. Register a uniquely named
native highlight-dialog button per reader, and remove it only if still ours.
Native/foreign pins, annotations, bookmark ribbons and all reading/sync keys
remain untouched. Only an explicit Go to page uses the native link back stack
and rolling/paging jump. Preview requests use the native thumbnail service
(which renders in its own child), never a hidden ReaderUI or a live-position
round trip. Copy cache-owned pixels; cancel only our own batch, reject stale
callbacks and free owned pixels/viewers on close/rotation/reflow/sleep/teardown.
Navigation generations, current reader/document/settings ownership and parked
Home/shelf checks prevent late preview/jump/capture. Resume does not reopen.

Persist only `orbitui_reader_pins` version 1 in native document settings, max
12 entries. Resolve EPUB xpointers again per view; paging references use actual
pages. Digest/engine mismatch or unresolved locations never guess a new page.
Preserve unsupported/malformed stores and existing native flush ownership.
Text excerpts are bounded to 4096 UTF-8-safe bytes. Explicit EPUB image capture
temporarily arms one per-instance long-press wrapper for 30 seconds; normal
native arguments/results, later wrappers and their ownership survive retirement.
Static native decode only; reject over four megapixels, scale with explicit
non-freeing ownership to max 1024 per side and reject snapshots over 2 MiB.
Only allocate unused 1..12 files in plain owned directories under settings/
orbitui/reader-pins; never adopt/overwrite/symlink-traverse an existing image.
Rollback only the new file on failed append; explicit reference removal deletes
only an unshared validated snapshot. No generic directory cleanup/migration.
Include snapshot storage in backup instructions. Native sidecar flushing means
forced kills can leave an unreferenced slot; occupied files remain protected.
Unknown/full stores require user action rather than eviction/reset. No network,
new runtime path/dependency/schema outside the namespaced per-book value or
upstream/watch/version change. SV/EN controls, short-screen native scrolling
fallback, fixed preview bounds and original image night-mode semantics remain.
Tests: test_reader_pins, test_entrypoint, existing host/reader suites; actual
minimum/current native highlight/thumbnail modules are optional supplements.
Physical Bigme touch/render/IPC/rotation/night/reader-return acceptance remains.

November 10 approved Aleph-list point 2: a separate opt-in **Next in series**
Home module, also discoverable through the dashboard's existing SimpleUI
module registry. Registration, enumeration, sizing and preview must not scan
files, open BIM/documents, require a book renderer eagerly, save placements or
replace Continue reading. Use stable id `orbitui_next_series`, default OFF,
independent per-screen native styling and an optional explicit library key.
Missing/disabled sections fail closed, never broaden to all books. No new
installed paths, persistent results/index, external dependency or sync owner.

Only an explicitly placed visible card may defer cooperative folder prewarming.
Share native cached inventories and C10's eight-row/8ms separate RO text
discovery; no document/EPUB repair, bulk cover load or synchronous cold metadata
SELECT on paint. Prepare records and run the actual native
`getNextUnreadInSeries` with optional host records/checkpoints/series identity:
unmodified native callers retain their original inputs and rules. Yield at
eight operations or 8ms between history/progress/volume/group steps; in-memory
native group sorting remains native. Existing repository progress/facts caches
stay their existing owner, never a new reading-data writer. Prioritize a current
volume, then a next local unread volume in a started series. Keep numeric
ordering and exact author/profile identities; no title guessing or merging
homonymous series. Known missing metadata is omitted and disclosed in options.

Cache at most eight screen snapshots, with repository generation plus
profile/root/home/depth identity. Coalesce rebuild ownership without letting an
old free/canceled/already-dequeued callback stop its replacement. Native Home
and dashboard page changes, hidden/covered/freed/parked/sleeping owners, reader
and rotation events retire tasks/RO handles and reject stale taps/holds.
Explicit refresh retries pause/error; waking does not autoresume a canceled
preparation. Finished snapshots retain paths only, not closed screen/context/
cover references. Cap output at 400 series after full native selection and
disclose the cap in options. Missing folders, unknown metadata, failure and a
genuine empty result remain distinct, never a Recent/whole-library fallback.
Normal native cover opening/hold/appearance/paging ownership remains; no
automatic reading-status/network action. Owned labels/help are SV/EN.

November 10 approved local recommendations (Aleph inspiration, independent
OrbitUI code): expose Find similar books and series in the existing offline
EPUB-tags section, not a new Home card or replacement for Continue reading.
Explicit source read only; compare distinct literal embedded tags, up to the
existing 200-tag EPUB limit. Keep saved AND/OR smart rules at 16 tags and online
BookOrbit matching unchanged. No genres/subjects/collections/title guesses,
network/provider, additional index/schema, automatic background job, cover
prefetch, document engine or reading/metadata/file writer.

Reuse current stat/epoch-checked tag-index scores in bound batches of at most
128 paths plus 200 source tags; known zero differs from absent/stale/error.
Fallback reads existing per-file caches only, not unindexed candidate archives.
Missing coverage is disclosed with an explicit existing index-manager action.
Retain 32 cache candidates/8ms turns and positive post-paint input windows.
Scan the whole configured inventory before limiting the ranked view to 400;
do not cut the input off at the ordinary tag-search hit cap.

Reuse bounded passive cached/RO metadata discovery for both Books and Series.
Exclude the source path and its exact trimmed series/sorted-author identity
across profiles, but preserve profile identity for grouping other series.
Series score is MAX of checked matching volume scores, never volume-count sum
or a union pretending tags coexist in one volume. Preserve first local-volume
selection, decimal order and missing-order labels. Unknown source metadata
cannot safely recommend anything; unknown candidate metadata is omitted with
help. Reveal/hold requires checked membership, live stamps for source/candidate,
tag revision, repository data generation, library and native navigation owner.
Valid aggregate hits must remain selectable even if their per-file JSON cache
was pruned. No reader opens on a result tap. Views have independent per-profile
preferences and no automatic changes to existing tag-result preferences.
Close/cancel/navigation/sleep retire owned handles; sleep does not automatically
resume recommendations. All owned labels/help are SV/EN. Desktop/package proof
is not Bigme acceptance or publication authorization.

November 8 reported dashboard card-menu correction: picker additions show
saved success/failure feedback, and BookOrbit sources show checked membership
for this screen. Repeated picker taps cannot create another card for the same
account/section/id; names are not identities. Preserve existing duplicates,
other prefixes and independent low-level placements/source reassignment;
never run automatic cleanup. Network confirmation stays explicit. Remove is
one deliberate action affecting only the exact card/order/hidden entry, with
feedback and return to the updated card list, not another remove submenu.
Builders/radio inference/back never execute removal. Retired successful
callbacks cannot remove a new placement reusing its id; missing entries have
no live controls. Failed saves/full/future formats never report success or
overwrite unsupported layouts. Keep native child-menu edits and deferred Home
refresh. Built-in BookOrbit cards derive availability from passive snapshots,
not optional plugin registries; healthy empty sources and usable offline
caches remain available. No network during paint/selection, book/sync/plugin
save changes or automatic layout migration. Tests: dashboard_catalog_menus,
dashboard_modules, bookorbit_rows and existing dashboard suites; native menu/
navigation fixtures remain distinct from physical Bigme acceptance.

November 7 reviewed 6.3.3/3.0.3 maintenance: a bare native Cover-tab body must be
inside the painted zero-border crop frame; preserve a scroll body's own crop
region and HTML ownership. Both native text repaint and icon inversion need
real bounds, not just a source-shape assertion. Refresh waits for panel
submission (or native short yield) before rebuilding. SimpleUI facet collation
must not alphabetize series volume order. Restored Arrange sort choices retain
native callbacks/record identities and native popup identity under sheet
conversion. Retired/covered/replaced owners cannot save, while table replacements
caused by the editor's own native save must allow subsequent moves/sorts.
No preference/reading-data/sync/renderer migration accompanies these fixes.

November 7 approved word completion is independent host code in shared search,
opt-in/default OFF with SV/EN labels/help. Three native suggestion buttons fill
only the final word, with at least two characters, cursor at end and no active
selection. Preserve preceding text and Unicode spelling; never automatically
submit, open a reader, change scope or record suggestions in search history.
Keep the keyboard and native button fitting/focus/night-mode ownership.

Build a bounded, ephemeral vocabulary from passive warm native membership/text
only. No automatic walk/stat/SQL/snapshot/EPUB/cover/provider/network reads,
metadata writers or new persistent index/installed paths. Current-shelf shape
must include its source/filter/sort/scope exactly; a missing warm shape gives
no suggestions, never another library's vocabulary. Explain cached/incomplete
coverage; completions are not guaranteed matches. Limit each producer turn to
eight candidates or 8ms with positive input windows; debounce typing and bound
prefix candidates. Close, suspend, rotation, hidden/covered/replaced owner,
navigation and native cache/data retirement stop work and stale choices. Do not
disable ordinary Search/Close when suggestions retire. Native minimum/current
dialog/edit/cursor APIs, scoped cache/no-I/O and large-library cases supplement
mock tests; physical fonts/keyboard/rotation/sleep/timing remain device gates.

November 7 approved alphabet navigation is opt-in per existing native view
identity, default OFF, SV/EN. Its InputContainer occupies the existing right
margin below hero/chips and above footer/dock; do not replan/rescale books or
change saved sorting to show it. Nonalphabetical, single-page, opened-series,
remote/unsupported and two-column-list contexts hide it. Native sort keys keep
article/curated/series-block identities and current filter/profile scope;
Å/Ä/Ö remain separate. Untyped scripts/numbers use #, without inventing metadata.
Drag coalesces letter feedback and uses native clipped strip/bubble refreshes:
no list query, cover/EPUB read, new index, network, settings write, shelf rebuild
or book opening. Only explicit tap/release uses native light jump producers,
with module visual-slot mapping and actual variable-spine cursors. Failures/
missing letters keep the shelf and restore repository flags. Retire owned
timers on close/suspend/rebuild and guard visible owner/navigation/dimensions;
covered/retired callbacks cannot draw or navigate. Restore interrupted bubble
on return without overwriting a newer screen. Preserve future/sibling view
preferences and all existing input/reader/sync owners. Owned label padding is
zero; use measured regular/bold text height for spacing and bounded cached
width/height fitting, not point-size estimates or forced clipping. Assert that
letters actually paint, not merely that surfaces/gestures work. Coverage:
test_alphabet_strip, retained shelf-sort/series/navigation/native input/raster
suites. Native-font/Bigme drag/night/rotation/gesture ergonomics remain physical
acceptance, not implied by headless verification.

November 5 approved discovery extension adds **Series / Volumes** tabs to the
same offline/BookOrbit tag-result modal. Group only the volume-level predicate's
checked hits (including unchanged AND/OR semantics and the disclosed 400-volume
cap). Series identity includes the exact trimmed series name, sorted authors
and library profile; one-shots and unknown metadata remain separate visible
sections. Counts distinguish matching volumes from locally indexed available
members, not a remote series' publication/completion total. A volume one
missing from cached metadata or unknown numeric order is explicit.

The Manga-origin default is Series; other origins keep Volumes. Remember only
the explicit view choice per origin library, without narrowing an all-profile
search or rewriting chips. Tab switches neither rescan tags nor reread EPUBs.
Group metadata is ephemeral, sourced from an already warm raw BIM map or a
separate read-only, blob-free, bound-query connection, at most eight files or
8ms per turn. Keep native custom/Calibre/BIM precedence but disable EPUB series
repair and progress/provider/genre/cover derivations. Drain a visible repaint
before the positive input window; Close, Stop, hidden tab, sleep and stale
navigation retire/pause the worker and close its own handles. Only visible
series rows request cover thumbnails and retain native ownership semantics.

One valid matching member admits a series; its first locally indexed available
member may be untagged. A tap retires work and uses the existing guarded shelf
reveal, opening a pinned, profile-scoped native series drill with that member's
cover/description selected, never ReaderUI. Do not invent metadata from folder
names, combine tags across different volumes, merge same-named authors/libraries,
erase reading state or add a persistent index/server extension. Incomplete or
failed grouping cannot claim the correct first volume or navigate as complete.
SV/EN labels and help are host-owned; the native modal's optional initial_tab
must leave other pickers unchanged. Coverage: test_tag_series, test_tag_reveal
and existing local/online/tag-chip/native modal suites. Physical rendering,
touch/sleep and Bigme timing remain separate acceptance checks.

November 2 explicit bug-fix and tag-hit navigation approval during the RC
freeze: a work-generation guard must not disable Close on a still-visible
tag-result/index modal. Retired local work releases busy state, closes/flushes
derived index ownership, and cannot adopt stale results or navigate. Suspend
pauses local search/indexing; no painting while asleep, startup daemon or
automatic resume. Saved successful reads remain reusable. A stale view explains
that it must be reopened, disabling start/reread rather than leaving enabled
no-op actions; its Close stays available. Journal failures stay explicit.

Tapping a LOCAL FILE in either offline EPUB or online BookOrbit tag results
now reveals/selects it on its actual Bookshelf profile/folder/page with its
cover/description, NOT ReaderUI. Revalidate the source/tag/file first and retire
the worker before navigation. Resolve the collapsed destination size; spine
capacity is not a real page boundary, so anchor the actual target. Handle
unprofiled books through the native folder listing without making profiles or
clearing filters. Missing/filtered targets explain failure, never select/open a
different book. Do not use native _previewBook as a pure preview API: repeated
calls can open the reader. Set ephemeral preview/selection explicitly and
rebuild only the visible shelf after its normal owner transition. No reading
status/progress/history/sync, permanent chip/profile creation or settings reset.
Long-press book details and unrelated ordinary search/reader actions retain
their existing behavior. All new help/errors are SV/EN. This supersedes only
the earlier tag-result single-tap reader-opener requirement below. Publication
and real device sleep/reveal acceptance are separate decisions.

November 1 explicit index-manager approval: **Settings > Bookshelf > Tags and
indexing** is a passive SV/EN page until Update, Continue or confirmed Reread.
Its local-only all-configured-library worker shares scan depth, bounded archive/
cache turns and native input windows, but has no tag predicate or 400-match
termination. Ordinary Update reuses valid SQL/per-file entries; Reread starts a
fresh run token and bypasses prior runs. A scalar versioned journal and per-file
same-run markers in the existing independent cache support explicit pause/resume
after restart. Resume rediscovers and stamp-validates inventory, never blindly
skips a saved cursor. Closing/navigation/scope retirement pauses; no startup
daemon/autoresume, document engine, book/reading-state write, sync or cache wipe.
Errors count separately and remain retryable. Journal write failure cannot claim
completion; malformed/future progress needs explicit replacement confirmation.
Start/finish and explicit same-file rereads retire derived chip snapshots, even
for retained stamps. The result-list reread button now opens this global manager
and its confirmation, not another 400-capped search. Match views remain capped
and disclose that limit. New runtime paths/schema migrations are not required.

November 1 approved smart-tag-chip first stage: long-press ONLY an offline EPUB
pill to draft a named chip in an existing enabled library. Rules are versioned,
literal case-sensitive AND/OR sets, 1–16 tags; do not reinterpret genres,
collections or server-only BookOrbit tags. Scope is an explicit selected library
or all local libraries; normal unsaved tag search remains all-profile. Draft,
Cancel and stale/closed/replaced owners write nothing. Save preserves stable
chip/profile IDs, roots, unrelated fields and saved appearance; no file/tag,
reading-data or remote changes. Existing chip rename/order/remove/Home-pin paths
remain native. A standalone virtual library is not part of this stage.

Render only bounded stat-checked derived matches, never full scans/archives or
network work. The visible chip may defer one cache-only index check, throttled
60s and retired on source/navigation/reader transitions. Explicit swipe-down or
settings Update reuses progressive/cancelable search, retiring an automatic
check first. Unknown/changed cache entries remain unknown, not negative hits;
SQL batch parameterization and 128-file/16-tag limits apply to combined rules
in one pass. Store snapshots separately from rules and reading data, under the
existing disposable tag-cache namespace; scope/home/depth identity prevents
cross-library reuse. A 32-snapshot memory bound and 400-hit cap apply. Display
Indexed/Indexed (400+) and explain that Refresh checks missing/changed files;
never present a cached set as a completed current-library index. Native explicit
path producers retain sorting/filtering/visible-only covers and real opening.
Recheck a cached match before opening, without restricting unrelated shared
search openers. Parked-reader shelves remain usable; active-reader work retires.
All owned controls/help are SV/EN. Headless checks are not native-font/device
performance acceptance, and local implementation is not release authorization.

October 31 user-approved local-first extension: a distinct offline EPUB-tags
section comes first in Tags. Explicit Read/Refresh reads EPUB 2/3 namespaced
`bookorbit:tags` JSON; standard dc:subject remains a native genre, not a copied
collection/tag. No BookOrbit plugin, account, ID map, API or connection is needed.
Native bounded libarchive reads always close, reject ambiguous/oversized entries,
and never extract to disk or open a document engine. The bounded non-expanding
XML reader rejects DTD/external entities and malformed data. A separate versioned,
disposable local cache validates mtime/ctime/size and tag values, keeps successful
empty results but never caches transient failures. A book's explicit Read/Refresh
rereads that file. The November 1 approved search optimization makes ordinary
result-list Refresh reuse unchanged entries, while retrying failures and checking
new/changed/deleted files. A separate SV/EN **Reread all EPUB tags** action requires
confirmation before bypassing the cache. Never reinterpret ordinary Refresh as
a forced whole-library reread, or change online BookOrbit matching semantics.
Local search reuses native home/profile path inventories and scan-depth setting,
deduplicates real EPUBs and includes the originating file. Process at most 32
cache hits or 8ms per UI turn (whichever comes first), and at most one uncached
archive attempt per turn. Yield through a positive 1ms timer, not a chain of
already-due tasks. Keep native progress ownership and per-turn current-owner,
navigation, cancellation and library-identity checks. Successful entries survive
cancellation; transient failures do not become negative hits.

The separately approved November 1 follow-up adds the offline-only derived
`cache/bookshelf/orbitui_epub_tag_index_v1.sqlite3`. No new installed module,
settings migration, network/indexing daemon or BIM/reading-data connection.
Open lazily on explicit search, check up to 128 file stamps/membership records
per parameterized SQLite batch, and validate each actual file's mtime/ctime/size
before using a hit. Known empty tag lists are positive entries; errors are not.
Checkpoint up to 32 successfully derived entries per short transaction and on
normal cancellation/retirement. Single-book rereads update existing index rows.
A tiny separately persisted generation marker invalidates old rows after SQL
faults or marker loss; never delete/recreate a faulty database or user cache.
Failures fall back to the ordinary EPUB/tag cache path, not a successful empty
answer. No file may be omitted because it has no index row or online link.

Search uses inline, throttled checked/total progress instead of a blocking
InfoMessage. Drain its pending repaint before scheduling the continuation:
native handleInput repeats its dirty-task/paint cycle, so a repaint that outlasts
that timer must not keep it from polling touch. Reserve a 50ms input window
after a visible update; non-painting cache batches retain 1ms continuations.
Exercise actual native
handleInput/_checkTasks/forceRePaint with slow archives, not only a FIFO fake.
Prioritize the clicked local EPUB but include all profiles/depth.
Expose checked partial matches before completion, with an explicit incomplete
notice. Stop search retains checked matches and durable successes; Refresh
revalidates and continues. Opening/holding a partial match rechecks membership
and retires background work. Source/navigation retirement clears stale results.
Keep single-book read notices native/modal and online BookOrbit behavior intact.
Cancellation/closed/navigation/scope owners retire work; unreadable-file counts
and the 400-hit cap are visible. Recheck membership/file before opening via the
original reader callback. No covers/network/remote metadata or reading-state
writes. All new controls/help remain SV/EN. This deliberately supersedes the
earlier prohibition on a local derived tag cache, not the prohibition on private
BookOrbit cache scraping or new sync ownership. Publication is now explicitly
approved for OrbitUI; the separate BookOrbit API remains local and undeployed.
Tests: `test_local_epub_tags`, `test_bookorbit_tags` and retained shared/native
modal lifecycle suites; real archive supplement is separate from device proof.

October 31 approved BookOrbit tag navigation belongs in the existing Tags tab,
NOT technical Book details. A distinct BookOrbit-tags section never aliases or
edits native genres/collections. Opening/painting stays passive; explicit load,
refresh and tag taps use the external plugin's client and cancelable subprocess.
Use its current-account local match maps, exact tag names, batches of 200 IDs,
real-file checks and the 400-result cap with an explicit notice. Include all
local profiles, not a silently narrowed active profile or server-only books.
No downloaded covers, metadata/file/reading-state writes, extra sync writer,
persistent tag index or private detail-cache scraping. Native Tags focus/zoom/
scroll/close and existing book-open/hold actions remain. Stale modal, navigation,
account, credentials and link-generation callbacks must be inert. Missing/older/
erroring providers, malformed responses and partial failures cannot become a
complete-looking empty or partial result. All owned labels are Swedish/English.
Local API work in BookOrbit is separately approved; deployment/publication is
not. Its read-only KOReader-auth route validates mandatory IDs/tag and preserves
accessible libraries, present status and content filters before exact matching.
Tests: `test_bookorbit_tags`, shared book-panel/search and real modal lifecycle
regressions. Device fonts/touch/keyboard, cancellation, native reader return and
live deployed-server acceptance remain required.

Beta 21 corrects the headerless information tab: use the actual modal's native
scroller, never `_headedHtmlBody` with a nil header. Preserve modal CSS, scaled
per-tab font size, current body dimensions, swipe-down yielding and native
replacement/close resource ownership. Tests execute actual tab/zoom/assembly/
scroller/close methods with primitive widgets stubbed, not the headed helper
replaced by an HTML string passthrough. No tab, metadata or sync migration.

October 31 user-approved refinements: optional native repository match callbacks
let the shared host implement bounded typo/Unicode matching without a second
index. Preserve exact Swedish spelling priority, profile/current membership,
genre choice, ranking before the cap, native records and inert stale callbacks.
Native callers without options retain their original matching rules.

Browse sort/filter/view choices belong only to their profile/chip/drill identity,
not a destructive chip migration. Keep original source filters first and expose
native page jump/advanced sorting plus explicit per-place defaults. A local
5-percent category must never write read status, annotations, files or remote
progress. Retain native cover-preview pins, renderer/density limits, Android-safe
visible covers and bookcase series blocks. Retire stale menu owners; expire only
listing caches after a choice. Future schema/unknown fields/other places survive.

Settings ancestor navigation preserves the native stack, pages, checks, holds
and close ownership; do not globally replace KOReader menus or painting. Book
details remain the same native panel and reader callbacks: technical metadata
moves into an independently zoomable, lazy, read-only tab, with no network fetch.
Original tabs/cover ownership/plugin actions remain. Extra opt-in timing labels
remain scalar-only and bounded; synthetic CPU tests are not device acceptance.

October 30 approved Kobold design follow-up: shared search keeps ten local
query/scope pairs in the existing SimpleUI store, with explicit Clear and no
provider/account/book records in history. Preserve future schemas; deleted
scopes fail closed. Relevance/title/author/series sorting uses cached fields,
does not mutate metadata, and precedes the shared 400-hit cap; existing groups,
current-shelf membership and caller reader/book-panel paths remain. Retired
search windows/pickers and deferred native-navigation callbacks must be inert.

The optional `CollectionManager.orbitui_edit_contents` host seam is available
only in manage mode for custom collections; standalone/book/bulk membership
behavior is unchanged. The host editor uses LibraryModal and native local
ReadCollection: searchable members, Add books, staged Changes/counts, explicit
Save/Cancel, title/author ordering. No speculative all-library scan on paint,
cover extraction, hidden shelf, metadata/file deletion or remote list writer.
Preserve unrelated concurrent membership, detect replaced/deleted collections
and touched-file conflicts, preflight missing additions, and keep a failed draft
open. Roll back in-memory membership on native write exceptions. Favourites and
folder-managed collections retain their native owner. Close/Back discards only
the draft and retires its callbacks. Both English and Swedish labels are required.
Regression: `test_shared_search`, `test_collection_contents`; physical bilingual
native-font/touch/keyboard/paging/rotation/Back and reader-underlay acceptance
remain required. No publication or performance claim accompanies this change.

October 30 approved Bookshelf-OS follow-up: small quick-control dialogs reuse
native widgets/PowerD/core network/statistics owners in the existing chrome
adapter. Status taps default off and saved bars/layouts remain unchanged; an
addable shared action and searchable SV/EN settings entry expose the same UI.
Home preserves custom corner/hold behaviour; Shelf preserves custom gestures,
job Stop/page dots and expanded-return taps. Do not parse custom status tokens
into guessed icon zones or build a hidden shelf. Read local state only when
opening/explicitly refreshing, never cold-load NetworkMgr (which can restore
Wi-Fi), scan/connect while painting, infer Android connectivity from no-toggle
shims, manufacture network events or add a synchronization writer. Use actual
native light ranges/warmth conversions/readback and keep a native fallback when
sliders cannot fit. Owner/navigation/rotation/suspend/close guards invalidate
retired callbacks; popup hardware/status UI does not navigate or close books.
Keep canonical/preload identity and existing global menu hooks untouched.
Tests: `test_quick_controls`, including complete Topbar and optional native
ButtonDialog, plus existing settings/navigation/host/reader/cover tests.
Physical native-font/touch/focus/PowerD/system-return/underlay acceptance remains.

October 30 local device-regression fix: the optional `sui_core.beforeGesture`
seam must route only an enabled, current, painted Home/custom-screen status cell
before Home's full-width priority menu zone. Keep native FM/other host routing,
custom corners, holds/swipes, whitespace menu taps and touch-input disabling.
Cells stay mounted while disabled and read the opt-in at dispatch time; toggling
must not need a restart or invalidate book/provider caches. Quick-control dialogs
use the documented `sui_native` opt-out of automatic NativeSheets conversion:
preserve the actual dialog identity rather than weakening stale/modal/lifecycle
guards to accept unrelated topmost windows. Other dialogs still convert normally.
Tests load the whole Core/NativeSheets and minimum/current native input/dialog
boundaries. The Bigme light failure outside OrbitUI is a separate hardware/API
compatibility investigation, not a claimed fix or reason to add guessed writes.
No upstream import, preference migration, publication or new device acceptance.

October 29 approved category-card settings start: keep the same five stable
category IDs, explicit Home/SimpleUI identity, SV/EN summaries, existing search
and all native submenus/scopes/callbacks. Build static descriptions only, without
opening a shelf, native settings builders, providers or preference writes.
Measured wrapping, responsive columns/paging, touch/keyboard exit and a complete
list fallback must keep every destination accessible. List and category Back
return to cards; search results retain their query; obsolete root/dialog and
deferred-shelf callbacks cannot cover a newer destination. Reuse native modal
chrome/focus/close semantics with a read-only spacing seam, not global menu or
private-upvalue replacement. No third-party plugin or new runtime file. Tests:
`test_settings_start` and existing settings/navigation suites. Physical native
fonts, SV/EN layout/touch, rotation, sleep and reader-underlay acceptance remain.

Home book actions and search results reuse the real Bookshelf detail panel.
Its detail-only controller must not initialize a hidden shelf, claim the live
widget, register shelf timers or replace repository callbacks. Keep registered
file-dialog actions, their close/navigation callbacks and module-specific actions.
Opening the panel reads cached Hardcover data only; C05 still governs all writes.

Home shelf modules persist profile/chip references, not copied file lists. Resolve
current source/filter/sort through Bookshelf. Missing or empty sources must never
fall back to unrelated recent books. New modules get a new Home page, leaving the
existing arrangement intact. Each carousel has its own context/index/settings.
Removing from Home must preserve placements on Custom Screens and book files.

Search uses the repository's metadata and explicit all/prose/comics/current
scopes. Apply current-shelf membership before the result limit. Preserve group
results, the typed query when switching scope, and the caller's reader-opening
path. Remote OPDS catalog search remains separate.

The settings hub delegates to existing component controls and storage. Both
native Tools settings entries use one shared menu key. Keep legacy dispatcher
actions, the advanced SimpleUI window and the single OrbitUI updater available.
No silent settings reset, new sync owner or automatic release accompanies these
UI changes.

October 26 user-approved local redesign: keep five task areas and settings search,
with Home explicitly identified as SimpleUI in Swedish and English. New labels,
help, scopes and search vocabulary must support both languages; user-entered
names remain values, not translation keys. Global Bookshelf settings must never
be presented as profile-specific. Show library/shelf/theme and SimpleUI editing
scopes honestly without changing their storage scope. Direct visibility switches
delegate to the original region/tag callbacks, preserve templates/other choices,
and reflect the labels line's effective visibility. A label switch may enable
its master line, but must keep other category flags and explain this behavior.

Search is static, bounded and local: never index credentials/current values,
invoke a provider/native callback, or mutate settings to build results. Retained
native wording is checked against the generated static vocabulary after imports;
unknown future native controls remain reachable in Advanced. Use stable metadata
IDs, not translated-label or numeric-position matching. Native controls retain
their callbacks; scoped wrappers are shallow copies, not a preference migration.
Back/close-all remain distinct and delayed library openers are cancelled by a
newer settings destination. The optional menu-host Back and SimpleUI title seams
must leave standalone behavior unchanged. Contextual shelf/panel shortcuts keep
the real edit/detail actions and gesture/selection gates. Regression:
`test_settings_navigation`, `test_shared_settings`, `test_settings_i18n` and
`scripts/settings-search.py --check`. Physical bilingual layout/touch/Back and
reader-return acceptance remains outstanding; no release is implied.

Source: `core/orbitui_context.lua`, `orbitui_shelf_query.lua`,
`orbitui_search.lua`, `orbitui_i18n.lua`; adapters `orbitui_ui.lua`,
`orbitui_book_panel.lua`, `orbitui_home_shelves.lua`, `orbitui_settings.lua`.
Tests: `tests/test_shared_book_panel.lua`, `test_shared_home.lua`,
`test_shared_search.lua`, `test_shared_settings.lua`.
See `SHARED_UI.md` for the minimal component seams and device checklist.

The 2026-10-18 **Reading dashboard** is an opt-in external SimpleUI module and
an additive first Home page, never a migration of the user's existing Bento
layout. Disabling it removes only that module and empty generated pages;
later user edits, other Home/Custom Screen pages, wallpaper, fonts and dock
preferences survive. Preserve native open/hold handlers, independent cover-row
pagination, cover-cache ownership and stats/cover refresh slots. Each cover row
has its own previous/next arrows and page counter below the covers, with no
wraparound at either end. Hide controls for a single page, clamp saved positions
when a source shrinks, and never change the Home page when paging a book row.
The enlarged controls sit near each card's bottom without overlapping covers.
Interior horizontal swipes starting anywhere in either cover-row card (including
the heading or pager) use the same clamped paging callback as its arrows. Consume
boundary, empty and single-page swipes too; clear pending holds, never open a book
or fall through to Home paging. Rebuild swipe regions/callbacks with the content.
Expose `onSwipe` for the native screen engine's book-module routing, not an
independent swipe gesture range that bypasses screen-edge priority. Other cards,
vertical/diagonal swipes and screen-edge gestures retain native handling.
Its height reserves the dock-adjusted content bounds, module margin and pager;
font sizes must not double-apply device DPI. It owns its individual card chrome,
so native whole-module background controls must not be offered as if they affected it.

Dashboard card headings have independent, per-screen overrides under the
`orbitui_dashboard_heading_` keys in the existing SimpleUI store. Preserve
user-entered text across language changes, refreshes and cover-row pagination.
Empty input or an explicit reset removes only that card's override, restoring
the translated/dynamic default (including last-opened and remote goal titles).
Do not rename ordinary modules, metadata, remote goals or other screens.
Headings stay single-line and width-bounded without changing cover geometry.

Reuse native recent-book filtering/metadata, the New Books source, the cached
BookOrbit Want to Read list and StatsProvider. Ongoing rows omit the hero,
duplicates, unread, abandoned and finished entries. Use the configured
Hardcover goal when that module is enabled, otherwise the local annual goal;
an unavailable Hardcover goal must not be silently replaced with unrelated local
numbers. The dashboard participates in the existing Want to Read auto-refresh
gate, respecting its opt-out, without introducing a sync writer, network paint
work or a remote-download action. It does not import the future BookOrbit UI.

The user-approved standalone stage 2 (2026-10-19) makes these cards configurable
per Home/Custom Screen prefix. Preserve the original default geometry and old
BookOrbit choice on existing installations; new screens default to local TBR.
Use stable card IDs, a versioned config, separate headings, six reorderable main
blocks and four separately hideable/reorderable statistics within their group.
Hidden blocks leave no holes. The view must rebuild touch/swipe/cover regions
from current geometry, keeping cards and controls inside the dock-safe body.
An entirely hidden dashboard has a settings affordance. Layout restoration is
confirmed and affects only visibility/order, never sources/headings/other pages.

Both cover rows bind read-only to native TBR/new/recent/collection producers or
saved Bookshelf references through `core/orbitui_shelf_query`, including current
scope/filter/sort and flattened series membership. Missing, disabled or deleted
sources fail closed; unsupported schemas are not overwritten. Only the changed
source resets its pager; reordering preserves independent pagination. Hidden
cards do not load their book/goal providers. Extend the existing BookOrbit
auto-refresh gate only for visible BookOrbit-backed rows, without overriding
other modules or the global opt-out. Goal source may explicitly select Local,
Hardcover or BookOrbit. Automatic keeps the Hardcover/local rule above.
BookOrbit reads the installed plugin's account- and server-bound dashboard
cache. A positive target and nonnegative completed count for the current year
remain valid offline across restarts. An unavailable or invalid BookOrbit goal
falls back to Local and the reading log identifies the effective source.

October 28 user-approved card colours are scoped independently under each
screen prefix's orbitui_dashboard_colour key. Off is the default; Accents and
Tinted cards do not alter layout, headings, sources, dark-hero preference or
other SimpleUI/Bookshelf colours. Monochrome/colour-disabled readers retain
the exact greyscale route while preserving the saved choice. Stable IDs own
palette roles after reordering. Night palettes account for native inversion;
text stays native black/white with contrast tested in logical display space.
RGB fills/borders use colour-aware primitives, including older FrameContainer
implementations. Cover arrival recolours only the hero frame: text/actions/
pagers keep their identities. Read at most 64 pixels of an already-borrowed
native cover, cache at most 32 weak-keyed derived strings, retry after a missing
or replaced bitmap, and never decode, mutate, scale, invert, retain strongly,
free, write settings/data or fetch artwork to compute a colour. The native
night-mode layout invalidation rebuilds these palettes too. Own OrbitUI palette
and RGB-bucket code; no BookOrbit implementation/assets are imported.
Tests: test_dashboard_colour, test_dashboard and test_dashboard_config.

Source: `core/orbitui_dashboard.lua`, `adapters/orbitui_dashboard.lua`,
`adapters/orbitui_dashboard_view.lua`, `adapters/orbitui_dashboard_sources.lua`,
`adapters/orbitui_dashboard_settings.lua`, explicit UI loader/settings seams.
Tests: `tests/test_dashboard.lua`, `test_dashboard_config.lua`, `test_shared_settings.lua`; optional schematic
from `tests/dashboard_preview.lua` uses synthetic covers/approximate text, not
real-device output. Check native fonts/touch, offline cache, rotation, night
mode, sleep/resume and book-close updates on the Bigme before device acceptance.

November 8 user-approved pluggable dashboard extends the six original blocks
only after an explicit add. Reuse public SimpleUI and Bookshelf module registries,
not a private Silverfish fork or arbitrary require path from saved data. Native
dynamic-instance and hero-only/shelf-owned editors stay with their existing
owners. Generic shortcuts use registered QA/custom actions and native Home
navigation; creation reuses its existing action editor. No automatic plugin
install, remote sync, screensaver takeover or changed plugin save/settings.
SV/EN picker is reachable through +, hold and dashboard settings. Preserve the
original book-cover holds, independent book-row paging and edge/Home gestures.
Cards have stable kind-qualified ids; per-screen config v2 accepts at most 16
additions with half/full/tall/whole-page sizes. v1 default geometry/data choices
are unchanged; older builds must not discard a v2 layout. Arrange preserves
missing-plugin placements, headings and sources. Removal affects only that card.
Overflow uses independent three-row dashboard pages; content never overpaints
its card. Failures/missing plugins show a removable placeholder. SimpleUI module
options explicitly share native settings, without saving an unrelated layout.
Only visible-page additions build. Selected SimpleUI declarative data needs are
included without enabling a standalone placement. Enumerate only in the picker;
use lazy cached owner lookup during builds, never discovery/network during paint.
Borrow native data; isolate mounted clock fields. Guard widget/page/child callback
generations; coalesce a module refresh into that cell only. Visible minute hooks
and clock hints stop during suspend/park/cover and retire on page/close. Catch
Lua build/paint/input/free failures without claiming to sandbox native/infinite
third-party code. Tests: test_dashboard_modules plus existing dashboard/config/
demand/colour; optional frozen Silverfish/native input/FFI supplement. Bigme
visual/touch/language/night/rotation/sleep/native plugin lifecycle remains open.

November 8 user-approved Silverfish default-placement correction: explicit
new first-page Home additions go into the existing Reading dashboard as its
kind-qualified SimpleUI card, never as a sibling after that full-page module.
Without an active supported dashboard/card slot, use a new Home page unless
matching live ordinary portrait geometry proves room. No builds/scans/network
for placement. Existing native/legacy/custom placements and edited dashboard
cards are not migrated. Fresh Silverfish registrations are in-memory opt-in;
preserve all saved choices. Adapt only the identified plugin instance's public
Home toggle to recognize/add/remove the dashboard card, avoiding duplicates
or a legacy boolean fallback after native save failure. Native layout APIs
still own order, enable deltas and refresh. No plugin fork/archive/save edit,
screensaver takeover, reset or global resolver replacement. Tests:
test_silverfish_placement and optional frozen Silverfish/native-input/FFI
dashboard supplement; full-plugin and physical acceptance remain separate.

November 8 user-approved additional Currently reading + Silverfish module:
keep Continue reading/the native currently module and existing placements
unchanged. The new descriptor orbitui_reading_silverfish defaults off; reuse
the native registry and dashboard's existing kind-qualified opt-in picker.
KOReader owns current file, metadata, cover, progress and resume. Borrow only
already-loaded public Silverfish 2.0.0, 2.0.1 and 2.0.2 APIs/state for the active creature;
fail closed for unreviewed versions, mismatched state/species or missing APIs.
Never initialize the plugin, advance progression, read/write saves, switch
global species, copy artwork, replace plugin files or capture its full UI.
Use its original UI on companion tap. OrbitUI owns the bounded presentation,
localized labels and separate book action; missing companions do not remove
book data. Clip sprite errors locally and retire stale paint/input references.
If the visible sprite bounds exceed either slot dimension, draw at native
size and let the existing bounded container scale it proportionally. Keep
the slot, background and companion tap area unchanged when a pet grows.
Native cover polling preserves (all_done, changed), including a mounted
module's private context, missing/late covers and failed providers. Only
current visible-page modules refresh through the existing minute owner;
no independent background timer. No automatic layout migration or module
installation. Tests: test_silverfish_reading, test_dashboard_modules, existing
placement/dashboard/runtime suites and frozen native input/FFI drawing
supplements. Physical Bigme lifecycle/font/touch/wake/night checks remain open.

November 11 user-approved remaining-time line: request the existing native
current-book stats preparation from standalone or visible dashboard placements.
Use a file-matched snapshot and positive observed average; if no data, omit
the line, never use a fallback pace or open the database from build/paint.
Keep the standard Currently Reading control and user-customized stats order.
Dashboard-hosted SimpleUI module headings honor the same native hide key as
standalone modules, with a direct card-editor toggle and no layout/schema change.
Keep BookOrbit source labels independent and visible.

November 8 beta.10 photo correction: the original plugin's onMostrarTraca
event may be KOReader's callable HandlerSandbox table, not a plain function.
Accept the callable boundary and invoke it unchanged; never unwrap the handler
or relax reviewed-version/state/species checks. Reject missing/non-callable
events on snapshot and stale paint/tap. Card-local typography uses density and
width, never a shallow full-width row's height to miniaturize text. Give cover
and book the full inner height, keep name/stage above the companion only, and
elide compact titles/reasons within their allocation. Tiny allocations remain
bounded/inert. Preserve existing placements and Continue reading. Test the
actual minimum/current PluginLoader sandbox and Font density code, plus real
frozen sprite painting at wide shallow high-DPI geometry; service-boundary and
schematic checks are not physical Bigme/full-plugin acceptance.

November 8 user-requested beta.11 composition supersedes the companion-local
header placement above. Creature uses the left inner height; book cover is on
the right, using the native portrait-cover proportions and vertically centered. Middle text is one
centered stack: name/stage, book title, author, percentage/statistics, progress
bar. Use the already-built native title widget's measured height, reuse that
widget, and retire invalid provisional measurements safely. Never infer wrapping
from byte/character counts or leave unused title-line holes. Keep readable fonts
and normal text contrast; omit author/companion-label rows in compact heights
before sacrificing title/progress or making fonts miniature. Tap creature or
name/stage for Silverfish; title/cover for KOReader. No automatic layout/data
migration, extra metadata reads, plugin saves, background timers or downloads.
Tests add slot containment/nonintersection, centered anchors, measured-height
reuse/fallback, full/half/landscape and real frozen sprite/pixel containment;
physical font/wake/night/touch acceptance remains separate.

## C11: Author-bound ornaments

User-approved change, October 19, 2026: optional data-only add-ons supersede the
automatic pack seeding described in the historical notes below. No preset seeds
artwork. `adapters/orbitui_addons.lua` owns install/update/disable/uninstall and
bridges managed roots through the native optional `acceptFile` seam. The optional
browser `packGroup` seam presents old Manga folders as one pack without changing
their stable identities. Preserve these hooks during subtree merges; standalone
Bookshelf keeps its original behavior when hooks are absent. Dynamic manifest
bindings extend the author/series matches without replacing existing aliases.
`docs/ADDONS.md` defines the independent release channel, preservation rules and
tests. Never erase old folders or reading/theme data to migrate the add-ons.

Information cards are bilingual data carried by each add-on. Preserve the optional
`bookshelf_ornaments.resolveInfo(record)` seam inside native layer resolution:
Swedish locales select `info_sv`; every other language selects `info_en`.
`info_source` must equal `info` before translation is applied, so a reader-edited
caption still wins. Reader-level overrides must not inherit translations from a
lower pack layer. The builder checks source hashes, full translation coverage,
source/licence links and the native 4000-byte caption limit. The frozen legacy
inventory remains unchanged; old local packs gain translations on explicit
add-on installation/update, not through automatic settings rewrites.

User-approved placement choice: each installed logical pack may opt into random
placement, applying across its enabled shelves/themes. Missing/unknown settings
mean matching (the default) without migration writes. Persist the local choice
through independent updates/reinstalls; never take it from remote metadata.
Random pieces, including busts, join the ordinary deck and its one-per-row cap,
balanced spacing, frequency, disabled-state and bare-row rules. Matching author
busts keep priority and the multiple-bust exception. Do not reshuffle or rewrite
saved decks on a mode change; invalidate row/page caches, including parked widgets.
Ordinary boundary pieces must fit alongside their book in both measurement and
placement; shrink/omit oversized pieces as for targeted ornaments. The rules
below about author/series adjacency and excluding bound pieces from the ordinary
deck apply in default matching mode. Tests: `test_addons`, `test_addon_ui`,
`test_author_ornaments`, `test_ornament_spacing`, `test_ornament_session`,
`test_appearance`.

In matching mode, author busts and trial copies never enter the ordinary deck.
Match full author metadata, not filename/title substrings or multi-book folder
representatives. Keep each bust adjacent to its book through fill, page planning
and balancing; disabled shelves, packs and pieces must stay disabled. Native
ordinary ornaments keep their frequency setting and their order within a session.
Author runs reset on page boundaries identically in the pagination and display passes.

The user's subsequent 2026-10-04 request limits each physical shelf row to at
most one ordinary ornament. Their follow-up explicitly exempts author busts:
several can stand together at their matching books, without an additional
ordinary piece on that row. Never move busts to unrelated books or rewrite
user settings. Reserve before filling, apply the same rule in pagination and
display, and constrain balancing as well. A book/bust pair too wide for the
remaining room moves to the next row, not to a detached decorative slot.
Keep ordinary gap/end choices when a slot is free, zero for None, and at most
one ordinary piece on bare rows. Suppressed slots do not consume deck cards.

The user's 2026-10-18 approval adds the Manga miniature pack: Kaneda's motorcycle
for Akira, the Walking Mushroom for Dungeon Meshi / Delicious in Dungeon, and
the mortar for The Apothecary Diaries. Match exact series metadata aliases via
`core/orbitui_manga_ornaments.lua`, including compact series boxes and explicit
series-group members. Never infer a series from a title, author, filename or a
multi-book folder's representative. Exclude these pieces from random dealing
and bare shelves, just like busts, but count them as ordinary decorations:
at most one per row, and author busts keep priority. Reserve before the native
dealer, preserve adjacency during balancing, and reset series runs at the same
page boundaries in pagination and display. Disabled packs/pieces and None stay
disabled. The new pack has its own additive installer marker; it must not reset
older art, placement or theme selections. Zoom uses the native tap/info fields.

The same day's follow-up adds eleven series-bound pieces in the independent
Manga II pack: Natsume, Witch Hat Atelier, Nausicaa, Frieren, Chainsaw Man,
Dandadan, One Piece, Girls' Last Tour, Laid-Back Camp, Orb and Yokohama Kaidashi
Kikou. Keep the separate installer marker so adding this pack cannot overwrite
Manga metadata or resurrect its deleted files. Known Omnibus/Deluxe series
aliases and typographic apostrophes must match without substring inference.
The same adjacency, row limit, author priority, disabled-state and zoom rules
apply to both packs. Captions distinguish thematic still lifes from fan art;
source/provenance notices and unmodified generated PNGs ship with each pack.

The user's 2026-10-19 approval adds Manga III: an original thematic telescope
for Insomniacs After School and a generic bungalow for Hirayasumi. Preserve
all the same matching, row-cap, priority, enablement and zoom contracts. Use
the independent `ornament-manga-iii-v1.installed` marker rather than changing
either earlier pack's marker or defaults. No third-party model/render is used;
captions must not present the generic designs as exact canonical replicas.

For ordinary end ornaments, distribute unused room evenly between the ornament
and its two slot boundaries (shelf end and adjacent book). The optional
`SpineShelf.positionOrnamentX` seam is installed by `adapters/orbitui_ornaments.lua`
and also handles a section's ordinary leading piece. This is paint-time alignment
only: preserve book coordinates, reserved widths, paging, deck order, vertical
placement and the ornament widget's tap/hold area. Never center a leading piece
over a separate left-end piece. Keep author busts and series miniatures adjacent to their books and
honor explicit negative padding/overlap; tight slots retain native placement.
Standalone Bookshelf, middle gaps, bare shelves and the pack editor retain their
native layout. See `core/orbitui_ornament_spacing.lua` and
`tests/test_ornament_spacing.lua` when merging row-rendering changes.

Per the user's 2026-10-04 approval, the ordinary deck now shuffles once per
KOReader process. With the reviewed 5.4 per-shelf decks, this means once per
shelf identity, on its first nonempty `Deck.sync(all, shelf)`, after bundled
seeding. `_ornSig` synchronizes before capturing the first page signature;
listing alone must not create an anonymous shuffled deck. The adapter's guard
belongs to the canonical deck module, not a widget, and uses the qualified
profile ID from C07. Never reshuffle a visited shelf on redraws, reader returns, directory
polls or normal resume. Empty catalogues defer the first shuffle; an exception
logs once and cannot repeatedly stall rendering. Preserve native generation/epoch
updates, cached list identities and manual shuffle/swap behavior for the rest of
the session. Automatic shuffling does not enable disabled pieces/packs or place
author busts randomly. Keep this explicit user-approved exception to upstream's
cross-restart fixed order in future merges. See `tests/test_ornament_session.lua`.

The reviewed 5.4.3 import varies the initial deal and placement seed by drill
identity, without creating another shuffled deck. Both the page-map plan and
page-one renderer must use `_ornFirstState`; revisiting the same author/folder
keeps its deal during the session. Profile deck namespaces, author matching and
the per-row ordinary-piece limit still apply inside drills.

The adapter wraps `bookshelf_ornament_deck.fillHooks`, preserving `avail`, `lead`,
`gaps`, `placed`, `empty_ok`, `squeeze`, `stop`, `final`, state and bare-row behavior.
Native `final()` must continue pinning lead placements and retaining mid-row
book/ornament pairs. Changes to these hooks or the entry's author metadata need
review during future upstream merges. The row cap uses two opt-in component
seams: `fillHooks(env.max_per_row)` exposes `row_count` for a row's author
reservation (one reserved native slot regardless of how many matching busts);
`hooks.final()` may return a fifth row-acceptance callback. `SpineShelf.plan`
forwards it as `opts.row_accept` to `SpineLayout.balanceRows`. Preserve those
optional hooks without imposing OrbitUI's limit on standalone Bookshelf.

Seed assets from the selected OTA runtime once, with attribution and notices.
Never overwrite existing artwork or user-customized placement fields, resurrect deleted packs,
or mark a failed copy complete. An installation error must not crash startup.
The software license must not obscure the separate artwork licenses.
New bundled packs use independent install markers: adding Authors must not
invalidate the Modernists marker or rewrite its user-editable metadata. Name
aliases may cover known transliterations but must still match full names.

The user's 2026-10-06 author-info request adds offline Swedish biographies for
all eleven bundled busts, using the native tap-to-zoom/info panel. Keep the
life/writing/major-works text and its primary-source links distinct from the
artwork credits, which remain verbatim below it. Label the biographies as
AI-assisted OrbitUI summaries, not copied institutional text. Enforce the native
4000-byte UTF-8 info cap. No new UI, image, matching or placement logic is needed.
A caption-only migration compares each existing info field with the frozen
published alpha.20 baseline. Update only exact defaults plus unedited READMEs;
preserve edited/empty/deleted info, native reader overrides, other metadata,
images, notices, deletions and the preview trial pack. Independent per-pack
update markers follow successful atomic writes; failed updates retry without
replacing later edits or replaying a completed pack. Do not reset seed markers.

The subsequent explicit "Ta Kielce-bysten" request permits replacing Kafka's
default image only. Keep its canonical filename, author matching and biography.
Use the licensed Kielce photo adaptation, with bronze colour/hat retained,
separate photographer/sculptor credit and rights basis. Do not present the
AI-assisted cutout as an unmodified photo. A separate checksum-guarded migration
owns Kafka's image, default caption and base-offset change; the generic info
updater skips Kafka to avoid adding new credits to custom artwork. Recognize
old/current image hashes for resumable atomic writes. Preserve edited/deleted
artwork, deleted metadata records, custom captions and placement, reader
overrides, enablement and other busts. Add the dedicated license notice and
update shared notices only on exact old checksums. Never reset seed markers.
Do not hash images again after the independent completion marker is present.

The explicit "Ersatt Mann" request adds a second, independent artwork-aware
migration with the same preservation contract. Use the reviewed Seitz portrait
photo cutout, retain the canonical name and author biography, and update only
the exact old PNG, known captions/default lift and checksum-recognized notices.
Skip linked Authors directories, images, metadata and notices. The generic
biography updater must skip Mann too. Record the photographer's CC BY license
separately from sculpture rights: this local replacement is NOT cleared for
public distribution. Do not push or publish it before the review in
`THOMAS-MANN-SEITZ.txt` is resolved. Joyce, Woolf, Kafka and other images stay
unchanged by that Mann-only change.

The subsequent approval of Molgreen's Wikimedia photo replaces that held
AI-assisted Mann bitmap, not its rights status. Preserve source pixels and
bronze colour via a reviewed alpha mask and proportional scaling. Keep the
CC BY-SA 4.0 photo/adaptation terms separate from the German panorama basis.
Use `mann-photo-v2.json` and an independent v2 marker to recognize both prior
exact PNGs and current PNG for retry, all known captions, both default placement
triples and old notice hashes. A completed v1 marker must not block v2. Keep
the v1 baseline frozen, preserve custom/deleted/linked files and native settings,
and never attach new photo credits to unrelated custom artwork. No other author
bitmap changes. The retired bitmap remains held in local history too; do not
push ancestor commits containing it. Current source licensing does not clear
the retired adaptation. Tests: `test_mann_update.lua`, `test_mann_assets.py`.

The subsequent shelf-photo feedback authorizes a compact Mann base and a more
legible Hemingway, still using original photo pixels without invented anatomy.
Mann v3 excludes the wide mounting plate and adjusts default scale. Hemingway's
level pedestal crop and shorter canvas remove excessive transparent headroom
without stretching shoulders or enlarging the image beyond row height. Keep all
published baselines frozen. Independent Mann v3 / Hemingway v1 markers and
`orbitui_single_ornament_update` retain the same exact-checksum, retry, symlink,
custom-caption/placement and deletion protections. Alpha.22's completed markers
must not block either refinement. Seed Hemingway's dedicated hash-scoped notice
and run its migration after Mann, before the other author migrations. No changes
to upstream layout code or other authors. `test_bust_refinements.py` locks the
published baselines, unchanged authors, geometry and upgrade source hashes;
`test_mann_update.lua` exercises both concrete updater definitions.

The subsequent explicit "Kor, och ersatt de andra" approval authorizes the six
photographic replacements: Strindberg/Eldh, Hamsun/Frolich, Dostoevsky/Laveretsky,
Dylan Thomas/de Wet, Lem/Kurkowski and Musil/Bavaud (Geneva, not Belvedere).
Preserve photographic surfaces and material colours using alpha masks and
proportional resizing, not generative redrawing. The independent
`orbitui_sculpture_updates` migration and `author-sculptures-v1.json` baseline
replace only exact old defaults, known captions and unchanged placement triples.
New hashes support resumed partial batches; copy the hash-scoped dedicated
AUTHOR-SCULPTURES notice, replace shared notices only on recognized old hashes,
and preserve custom/deleted/linked images and metadata. Generic author-info
migration must skip all six too. Run seeding, Kafka, Mann, this batch, Lispector
retirement, then generic biographies. Never reset previous markers.
Source photos stay outside runtime/repo; checked-in masks/provenance reproduce
the images offline. Keep photo licenses separate from sculpture rights; the
Mann release hold remains. Tests: `test_sculpture_updates.lua` and
`test_sculpture_assets.py`, plus seed, biography and package checks.

The subsequent Svevo/Hemingway approval adds `Authors II` with an independent
`ornament-authors-ii-v1.installed` marker. Do not enlarge or reset older pack
markers, rewrite their metadata or change the frozen replacement baselines.
Match Hemingway (including Ernest Miller Hemingway) and Svevo (including his
full Schmitz names) via the same author-bound planner, never surname substrings.
Use Mayer's Trieste bust and Boada's Cojimar bust with deterministic photo masks,
offline Swedish biographies, separate credits and native tap-to-zoom. The
Highsmith source is 06293: its recorded pre-mask crop avoids downsampling the
small sculpture inside the large original. Keep source/mask/PNG hashes and
original pixels reproducible. No Dazai asset is bundled without a suitable
licensed photo of Nakamura's Ashino Park statue. Public redistribution reviews
and Mann's existing release hold remain; no automatic OTA follows this addition.
Tests: `test_author_addition_assets.py`, seed and author-planner regressions.

The user's 2026-10-06 request to remove the old Lispector portrait is a narrow
exception to additive-only artwork installation. Omit its PNG and current pack
metadata/provenance from new runtimes. A separate one-time retirement removes
only the exact published SHA-256 at `Authors/Clarice Lispector.png`; never follow
file/pack symlinks or remove custom replacements, metadata, notices, settings or
other packs. Preserve the author binding for reader-provided images. Skip the
retired entry in generic biography updates/builds, keeping its researched source
and historical migration baselines. Mark only after successful deletion; retries
must preserve later reader edits and completed markers prevent rehashing. No Rio
image is bundled. Do not reset seed markers, restore the old image or alter any
other author's artwork. Test the retirement and inclusion/exclusion in packages.

The subsequent approval of the frontal Ahrens photograph authorizes a new
non-generative mask of that original, not reuse of the held image_gen output.
Retain the original bronze head, neck, block and thin plinth, without changes
to colour, facial detail, proportions or camera angle. The granite column and
surroundings are excluded. Photo/cutout terms are CC BY 4.0, documented separately
from sculpture rights. Mann v4 adds exact alpha.23 defaults to its frozen
baseline; completed v1/v2/v3 markers must not block it. Preserve all earlier
baselines, the biography before artwork credits, other author assets and the
same custom/deleted/linked image and setting protections. No version bump,
release or change to the held bitmap's status is implied by this approval.

The Japan pack uses ordinary native ornament placement, never author binding.
Keep its install and defaults markers independent of the author packs. All
bundled packs share `core/orbitui_ornament_install.lua` for additive atomic copies;
an error installing Japan must not prevent author installation or native listing.
The five colour PNGs must retain their alpha/provenance and separate notices.

The 2026-10-05 Ukiyo-e Gallery request adds a fourth independent pack. Use
native theme discovery, wallpaper/plank selection and zoom/info cards without
changing component code. Seed nested `theme/` files additively too, committing
the marker only after the entire pack arrives. Never auto-select the theme or
rewrite ornament enablement/colours/wallpapers; its frames join the ordinary
session deck before the startup shuffle, not the author-matched pool. Keep
each museum image's CC0 evidence and provenance. Museum works are scaled
proportionally, never cropped, recoloured, mirrored or AI-reinterpreted. The
generated washi/wood materials are separately identified. No third-party paid
ornament-pack assets or text are bundled. Source materials/build tooling stay
out of OTA packages; the runtime needs no network or image-processing tools.

The user's subsequent wall-placement/info correction permits a narrow v2
metadata migration, not a new seed or general overwrite policy. Compare against
frozen alpha.19 defaults: change untouched `lift` (0 to 0.12) and `info` only.
Preserve explicit reader positioning, edited fields and deleted records/files;
never rewrite reader settings or PNGs. Untouched notices/provenance may follow
the new metadata. Commit the independent update marker only after all atomic
writes succeed. Keep museum catalogue facts separate from labelled AI-assisted
Swedish editorial summaries and retain each summary's primary-source URLs.

The user's 2026-10-06 follow-up requests more wall clearance: v3 raises the
default lift to 0.20, measured from the book-foot line, to clear the painted
plank's receding top surface. Use a separate v3 marker and frozen alpha.20
placement baseline to update untouched 0.12 placements even after v2 completed.
Direct alpha.19 upgrades still receive the info correction and the new lift;
an existing v2 marker must prevent replaying that older migration. Preserve
all reader/pack placement overrides, deletions and image bytes as above. Only
the byte-identical alpha.20 README may follow this placement-only correction;
its info cards and provenance are not changed. Test against the painted plank
surface, not merely the book-foot line, including DPI and row-size variations.

Source: `core/orbitui_author_ornaments.lua`, `adapters/orbitui_ornaments.lua`,
`core/orbitui_runtime.lua`, `core/orbitui_japan_ornaments.lua`,
`core/orbitui_ornament_install.lua`, `assets/ornaments/Modernists/`,
`core/orbitui_author_info.lua`, `assets/ornament-updates/author-info-v1.json`,
`core/orbitui_kafka_update.lua`, `assets/ornament-updates/kafka-kielce-v1.json`,
`core/orbitui_lispector_retirement.lua`,
`assets/ornaments/Authors/`, `assets/ornaments/Japan/`,
`core/orbitui_ukiyoe_ornaments.lua`, `core/orbitui_ukiyoe_update.lua`,
`assets/ornaments/Ukiyo-e Gallery/`, `assets/ornament-updates/ukiyoe-gallery-v1.json`,
`assets/ornament-updates/ukiyoe-gallery-v2.json`.
Tests: `tests/test_author_ornaments.lua`, `test_ornament_seed.lua`,
`test_author_info.lua`, `test_author_info_assets.py`,
`test_kafka_update.lua`, `test_kafka_assets.py`,
`test_lispector_retirement.lua`,
`test_japan_ornaments.lua`, `test_ornament_session.lua`, `test_ornament_assets.py`,
`test_ukiyoe_ornaments.lua`, `test_ukiyoe_update.lua`, `test_ukiyoe_assets.py`;
`scripts/check-package.lua` requires all pack files.

## Recording an intentional contract change

Name the contract, explain why the old behavior is no longer required, record
the user's approval and update tests plus the device checklist. Append the
result to `MERGE_LOG.md`. Do not silently delete a contract to make a merge pass.
