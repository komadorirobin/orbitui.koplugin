# Ornament add-ons

The executable **Module library** prototype is separate from these data-only
ornament packs; see [below](#executable-module-library-local-11-development).

## Executable module library (local 1.1 development)

Included in the 1.1.0-beta.6 preview; no device installation by this work.
Hold Reading dashboard → Add module… → Get more modules… (or use +).
Open Silverfish → Information and test scope before choosing Install plugin.
After restarting KOReader, enable the plugin through KOReader's native manager
if needed and add its existing SimpleUI or Bookshelf card in the picker.

**Svenska:** Håll inne Läsöversikt → Lägg till modul… → Hämta fler moduler…
(eller använd +). Läs **Information och testomfattning** före installation.
Starta om KOReader, aktivera vid behov pluginet i den vanliga pluginhanteraren
och välj sedan dess kort i modulväljaren. Märket **Adaptertestad på dator**
är varken en säkerhetscertifiering eller ett test av hela pluginet på Bigme.
Först stöds bara nyinstallation; uppdatering och avinstallation görs manuellt.
Inget befintligt plugin skrivs över och inga sparfiler ändras av katalogen.
Silverfishs eget gränssnitt är på engelska, portugisiska och spanska.

The bundled first entry is upstream Silverfish 2.0.1, commit 056e8321ff400a8b4b942e2a79db5a87bb020ce7,
asset silverfish-v2.0.1.zip (1,297,024 bytes), SHA-256
1f1baa1ca8c9131373e80d0142e3aef873b301cf7356b88b4ae43cc188812920.
Download comes directly from the author's GitHub release; OrbitUI redistributes
no pet code or artwork. Preserve all six archive-level documentation/license
files inside the installed plugin's orbitui-catalog-docs directory; plugin
contents themselves stay byte-for-byte unchanged. Code is GPL-3.0, characters,
art and writing CC BY-NC-SA 4.0, fonts/data have their own included notices.
Noncommercial artwork terms are not a blanket commercial-use permission.

**Litterär klocka / Literary Clock** is an optional full-width card. Open
**Get more modules…**, install the upstream 0.1.1 preview, then restart KOReader
and add **Literary Clock** from the Reading dashboard’s **Shelf modules**.
The package is from readinpixels, commit `588ef5c2a81299ca27bdd719d52bfe6de52a408f`.
The 454,183-byte ZIP has SHA-256
`725b22fd6ed038c5b313a121db1ae820243dc0d6fdce13bc172c6323b4cfed21`.
Quotes and the plugin’s settings are in English. The card works offline.
The catalog links to the upstream [credits and licence notice](https://github.com/readinpixels/literary-clock/blob/v0.1.1/NOTICE.md).
The code is AGPL-3.0 and the quote collection is offered under CC BY-NC-SA 2.5.

Test evidence is scoped to the two existing dashboard adapters at the recorded
OrbitUI revision/native widget fixtures, not all plugin features, user patches,
KOReader versions or physical devices. See TESTING. No badge certifies absence
of malicious code/native crashes. Plugins run with KOReader's file/network
access, may own startup/screensaver behavior and are **not sandboxed**. HTTPS
and pinned SHA-256 check artifact integrity against our reviewed catalog, not
publisher trust or future runtime safety. The catalog publisher is trusted to
select executable code; it is not an open marketplace or arbitrary-URL loader.

The executable store (core/adapters orbitui_module_store) has its own JSON
registry under settings/orbitui/module-store and hidden, nondiscoverable
staging under the destination plugins directory. Ornament extension/URL rules
are unchanged. No downloaded Lua is required/dofiled during verification;
source compilation alone checks syntax. Plain files only, exact expected
plugin root, no links/traversal/case-duplicate paths/nested .koplugin/native
binaries, bounded entry/file/total bytes. Only explicit first installs publish
a new .koplugin directory by rename after a durable inventory intent; KOReader
already completed discovery and loads it only on restart. Cancelled work stays
inactive; a later install cleans only owned abandoned staging. Existing plugin
directories (including legacy traca.koplugin or extra search-path duplicates),
disabled preferences and plugin-owned settings are never overwritten/adopted.

Installed hashes are checked only when the catalog opens or explicitly refreshes;
no startup/paint/background whole-plugin scan. Another updater's modified files
show **version unverified**, with no forced downgrade/reinstall. Updating,
rollback and removal are deliberately manual in this first prototype. To recover
from a bad third-party plugin, disable it in KOReader's native plugin manager;
if KOReader will not start, move only that plugin's directory outside all plugin
search paths while KOReader is stopped. Back up the plugin's own data before
manual version changes: code rollback does not roll back its data migrations.
Silverfish owns settings/traca.lua and its screensaver choices; this installer
neither backs up nor resets those. No automatic uninstaller purges save files.

**Independent catalogs:** Check reviewed catalog explicitly looks for published
non-prerelease modules-N releases on komadorirobin/orbitui.koplugin, with exact
module-catalog.json asset URL and matching increasing revision. There is no
separate catalog published yet; the bundled entries remain available, and the
UI says so. Catalog API/schema is 1, max 32 entries. Same revision changes,
version reuse with different bytes and per-plugin downgrade (even after an
entry was removed) are rejected. This channel never selects a plugin's latest
release. Catalog publication requires review and separate authorization; no
CI release action is added. The existing observation-only inspiration workflow
now has a local Silverfish adapter/source/license mapping and release-asset
watch. Pushing later activates that observation, not an install/update or
automatic compatibility approval. Remote catalog entries still require tests
and explicit user install consent. Bilingual owned labels and disclosures are
kept separate from upstream plugin translations. Each catalog entry must include
English and Swedish description, license and saved-data disclosures, including
entries delivered independently of OrbitUI.

## Ornament manager

OrbitUI's installer no longer contains ornament artwork. Fresh installations do
not seed ornaments, including the upstream template/cactus. Existing folders,
reader overrides, placement keys and theme selections are not removed.

## Reader workflow

Open **OrbitUI settings > Add-ons > Ornament add-ons**, or **Add ornaments** in
the ornament browser. Choose **Check ornament updates**, open a pack, preview it,
then install/update. Downloads use verified HTTPS, whole-ZIP and per-file SHA-256
checks, a bounded data-only format and inactive staging. Cancelling a download
does not activate its partially downloaded files. No account is required.

A new pack starts disabled. **Use in current theme** enables it and adds its
pieces through Bookshelf's native theme switches. Shelves sharing that theme
share its ornament choices; this does not create an independent per-chip theme.
Existing local packs retain their activation choices during adoption. **Disable
pack** temporarily suppresses it in all shelf pools without changing those choices.
**Credits and licenses** displays the downloaded pack's attribution notices.

Installed packs also offer **Placement > Match books (default) / Random**.
Matching keeps busts beside their authors and manga ornaments beside their series;
pieces without a binding remain ordinary mixed decorations. Random ignores those
bindings and uses the normal shuffled deck, including on unrelated/bare shelves.
The choice applies to this logical pack wherever it is enabled, across themes and
shelves. It neither enables the pack nor changes theme selections or saved deck
order. Paging does not reshuffle; Classic retains its once-per-session shuffle.
Random busts count as ordinary ornaments (at most one per row); multiple matching
busts may still share a row. Matching busts retain priority over ordinary pieces.
Narrow rows shrink/omit an oversized piece rather than overlap its book.
Choices survive restart, independent updates and reinstallation. Missing settings
mean matching without writing a migration. Existing unmanaged folders retain
matching until explicitly installed/adopted through the add-on manager.

Information cards use Swedish for KOReader's Swedish locale and English for all
other languages. Translations travel with the add-on, not the plugin. Existing
local installations receive them when installing/updating their ornament pack.
Source and licence links are identical in both versions. Reader-written captions
keep precedence in either language; untranslated third-party packs keep their own
captions. Raw attribution documents retain their original language.

Manga is one visible pack, with one independent version. `Manga II/...` and
`Manga III/...` remain compatibility paths for already-installed artwork, not
separate future products. The browser groups all three into the **Manga** chip.
Add future pieces under `Manga/`; do not introduce Manga IV, V, etc.

## Preservation and recovery

State lives under `settings/orbitui/addons`, outside the plugin/runtime slots.
`installed.json` atomically selects immutable version directories. Update work is
performed in a cancellable subprocess; only the main process activates a
verified, prepared directory, provided the registry revision has not changed.
Unknown registry schemas fail closed, without erasing the file or native artwork.

The frozen `assets/addons/legacy-v1.json` inventory identifies the previously
bundled artwork. During explicit installation, unchanged legacy copies are
overlaid, but their native files are not deleted. Modified native files keep
priority. Missing old images in existing pack folders remain missing. The exact
old relative paths keep existing on/off, per-reader metadata and manual deck
references valid. This is deliberately conservative for partial old installs.

Managed updates preserve edited images, added files and deleted images. Pack
metadata is merged field-by-field against the previous official defaults; local
edits/deletions win, while untouched values receive updated descriptions/defaults.
Native reader-level `ornaments.json` remains untouched. New verified `bindings`
data can add author/series aliases without an OrbitUI code release.

Uninstall removes unchanged downloaded files, retaining modified files and the
registry tombstone. Old native folders are retained for safety but recognized
unmodified copies stay masked. Custom files remain available. This intentionally
does not promise to reclaim disk space occupied by the pre-add-on installation.
After successful updates, obsolete inactive snapshots are reclaimed. An
interrupted download may leave inactive staging until the next installation attempt.

## Maintainer workflow

The first catalog is **ornaments-1**, paired with **0.1.0-alpha.54**. Older plugin
versions cannot understand this add-on channel. The bundled catalog contains
descriptions only: **Check ornament updates** retrieves verified download details
from the published release. Publishing remains an explicit maintainer action.

Beta 2 and later discover releases in
[`komadorirobin/orbitui-addons`](https://github.com/komadorirobin/orbitui-addons).
The initial `ornaments-1` mirror has identical ZIP/preview bytes, pack IDs,
versions and compatibility folders; only catalog URLs differ. Existing installed
packs, enablement, placement and user edits are not reset or reinstalled on refresh.
The old `orbitui.koplugin` release stays available unchanged for alpha.54 through
beta.1, cached catalogs and rollback. Those clients need a plugin update to find
future add-on releases in the new repository.

Both exact repository URL prefixes remain allowed. An unavailable or empty new
channel can fall back to the legacy channel; a malformed new catalog cannot.
Catalog and pack downgrade/immutable-version checks still apply, so a fallback
cannot overwrite a newer cached catalog. Future ornament releases belong only
in the add-on repository, preventing app stores from confusing them with code.

1. Add/update source artwork, attribution, information and default metadata under
   `assets/ornaments/<folder>/`. Keep stable paths for existing images.
   Update `addons/ornament-translations.json` too: each information card has
   `en`, `sv` and the original caption's UTF-8 SHA-256 (`source_sha256`). A source
   change requires translation review; missing, stale or oversized translations
   block the build. One language must retain the original caption verbatim.
   The builder emits flat `info_en`, `info_sv` and `info_source` strings alongside
   the unchanged native `info`. The latter snapshot prevents translations from
   hiding an edited caption, including after three-way update merges.
2. Increase only that pack's integer `version` in `addons/packs.json`. Optional
   `bindings` map image paths to `{kind, id, names}`. `kind` is `author` or `series`;
   series IDs start with `series:`. Aliases are literal data, never Lua/actions.
3. Build using `python3 scripts/build-ornament-addons.py --revision N --previous
   /path/to/previous/ornaments-catalog.json --output dist/ornaments-N`. Omit
   `--previous` for the first release. Revisions must increase; unchanged pack
   versions must have identical ZIP bytes and keep their immutable download URL.
4. Review rights/credits, run tests and the native smoke test, then publish only
   with explicit approval. Use the tag **ornaments-N** in **orbitui-addons** with
   `ornaments-catalog.json`, new ZIPs, previews and `SHA256SUMS` as release assets.
   Retain referenced assets from previous releases. Never overwrite a released
   pack version. Mark these releases as prereleases and never as GitHub's Latest
   (`make_latest: false`). Never publish new add-on releases in the plugin repo.
   These non-semver tags are ignored by the OrbitUI code updater.

No plugin VERSION bump or new OrbitUI ZIP is needed for subsequent ornament
updates. The catalog is refreshed only on request, with its last verified copy
available offline. It currently discovers catalogs among the latest 100 GitHub
releases of the separate add-on repository, not among frequent plugin releases.

`--baseline` is for the initial frozen migration inventory only, not for artwork
updates. It refuses to replace an existing inventory with different content.
Do not alter the artwork release hold in AGENTS.md; the builder rejects its hash.

## Verification before release

Run `sh scripts/test.sh`, `LUA=luajit sh scripts/test.sh`, translation and runtime
archive checks. `scripts/smoke-addons.lua` exercises actual libarchive/SHA-256/JSON
installation, preservation, cleanup and uninstall on Linux with the pinned
KOReader reference FFI modules. It uses local ZIPs by default; append `--live`
to fetch the published catalog and install through actual LuaSocket/LuaSec HTTPS.
An optional fourth argument selects the pack build directory. The smoke test
installs legacy-URL packs before refreshing the migrated catalog and updating.

Continue beta device testing: fresh install with no artwork; existing
reader adoption; cancelled/offline download; Manga update; custom image and
deleted-image preservation; restart; enabled/disabled themed shelves; preview,
credits, zoom and native browser controls. Verify that native artwork remains
available if add-on state is unreadable. Headless tests do not prove touch UI or
device-specific rendering. Beta 1 was explicitly approved after the maintainer's
existing-install and ornament-menu tests; that is not a full device matrix.
Also switch each pack between matching and random, return to both active and
parked shelves, page forward/back and restart. Confirm off switches and theme
choices stay unchanged, all old Manga folders follow the same setting, and the
choice survives a pack update. Test narrow rows and cancelling the placement menu.
