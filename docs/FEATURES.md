# Using OrbitUI's additions

OrbitUI includes and adapts SimpleUI by doctorhetfield-cmd and Bookshelf by
AndyHazz. Their Home modules, library views, themes, series boxes and ornament
system are the foundation. This guide focuses on OrbitUI's integration and
additional choices; see the [README](../README.md) for installation and credits.

## One Home and library workflow

Open the **OrbitUI** grid tab beside Quick Actions in KOReader’s top menu.
**Home** holds the dashboard, cards and Home wallpaper. **Library** holds
library folders, shelves, covers and themes. **Dock & interface** holds dock
shortcuts and shared appearance. **Search settings** searches across sections.

Use **Dock & interface > Quick controls > Show clock and battery in the top
menu** to hide device status in the Quick Settings tab and the other top-menu
tabs. When space is tight, the footer gives the page controls priority.

Long-press a dock icon to add, replace or remove a shortcut. Choose a library
profile, folder, collection or quick action. **Dock & interface > Edit dock**
lets you change the order. Fresh setups use Home, Library, History and Power.
Existing setups keep their shortcuts, including Manga.

When KOReader loads the BookOrbit plugin, OrbitUI offers to add its catalog to
the dock. Choose **Add to dock** or **No thanks**. If the dock is full, select
the shortcut you want to replace. You can also add BookOrbit later under
**Dock & interface > Edit dock > Add shortcut**. BookOrbit’s galaxy appears
as a purple outline when color rendering is enabled on a color screen and
a black outline in grayscale. Open **About OrbitUI** to view the attribution,
additional terms, license and both SVG sources offline. **Powered by BookOrbit**
links to the original project.

The BookOrbit catalog shows the dock by default, even if you open it without a
BookOrbit shortcut. Tap a destination to switch views. BookOrbit’s Back button
retraces your steps, and **Close BookOrbit** returns to the screen you opened
it from. For a full-screen catalog, turn off **Dock & interface > Edit dock >
Show dock in BookOrbit**. The change applies the next time you open the catalog.

Long-press a book on Home or in shared search to open its details. Reading
status and metadata use the underlying book data.

Long-press a shelf chip and select **Show this shelf on Home** to add a book row
or cover carousel. The row follows that shelf's current membership and filters.
Arrange it with the Home layout editor. Removing the Home module does not delete
the shelf or books. Shared search offers the entire library, a configured section
or the current supported local shelf; remote catalogue search remains separate.

**When tapped** in Reading dashboard card settings picks a registered shortcut,
the card’s default action, or no action. Book covers and pagination keep their
own tap targets. For example, the weekly statistics card can open the calendar.

## Airy book information

The new default overview puts a book's cover, author, reading status, star rating and
available series/language/format facts above its description and offline EPUB
tags. Tap a tag to find local books/series; hold it to make a saved chip or shelf.
The overview shows a localized language name and the available page count.
The overview shows at most two tag rows. **View all tags** opens the
complete existing Tags view, including explicit EPUB refresh, similarity search
and optional BookOrbit tag loading. Already indexed EPUB tags appear from the
validated local cache; opening this page does not read unindexed EPUBs, scan the
library or contact a server.

**Full description**, **Reviews**, **File information**, **Cover** and
the **••• menu** lead to the existing native tabs, including highlights when present
and registered plugin/file actions. The stars open your own review/rating;
the status button opens the native editor. Read/Continue sits beside the cover;
small screens also keep a compact reading button below the scrolling content.
**Overview text size** under Book information page adjusts the preview separately
from the complete Description tab's own zoom. Explicit edit/review/tag/cover shortcuts still
open their requested native view. To keep the classic tabbed default, disable
**Library > Book information page > Use the airy book information page** in
OrbitUI settings. Existing Home/shelf/dock layouts are unchanged.

## Your folders, not someone else's setup

**Library sections** edits names, folders, order and shelves. Add a library section
for comics, textbooks or anything else, or keep one library for everything.
**Setup guide** lets you review folders, launch screen, bottom-bar buttons and
shelf preset before applying them. Existing installations start with Keep existing.
Changing folder references does not move book files. Custom library buttons can
be selected in the guide or **Dock & interface**.

## Reading Goals and Reading Stats

On Home or a custom screen, add **Reading Goals** more than once to show
different goals in different layouts. For example, keep your annual goal in
a compact row and show pages per day and reading days per week as rings.
Enable these last two goals in the module settings. They start hidden.
**Show pace** adds a marker where a goal has a time-based target.

**Reading Stats** can also show goal progress, library counts and the book
you spent the most time reading around this date a year ago. Tap a goal
to edit its target. The two modules share target values. The Reading
dashboard's choice of Local, Hardcover or BookOrbit remains separate.

## Reading log

Tap **Reading streak / Lässvit** in the dashboard. **Log** shows seven days of
reading time and pages, current and best streaks, and recently read books.
Tap a day in the chart or the twelve-week **Calendar** to see its books, pages
and reading time. **Goal** displays the existing KOReader or cached Hardcover
goal configured for that dashboard. The log uses the same local KOReader
reading statistics as the dashboard. A configured card shortcut takes precedence
over the default tap. Hold the card to open reading-statistics settings when
hold-to-open settings is enabled.

## Optional BookOrbit integrations

Open **Integrations > BookOrbit / Integrationer > BookOrbit** for the master
switch and separate list, manual status-action and online-tag switches. Unset
switches preserve existing behaviour. Disabling them keeps caches, library
profiles, module/source IDs, custom headings, layout and local TBR membership.
It never turns off the external BookOrbit plugin's own reading-progress sync.
Queued requests retire; an already-sent server write cannot be unsent, but its
late response cannot overwrite OrbitUI's cache after a policy change.

For **Reading today**, **This week** and **Reading streak**, choose
**Statistics source → BookOrbit** separately on each dashboard card.
Visible cards share a background read when connected. With no connection,
older figures show the date or time they cover. A dash means no saved
value is available. Signing out or disabling the integration restores
KOReader figures without changing the saved choice. **Pages today** and
the Reading log always use local statistics.

**BookOrbit achievements / BookOrbit-prestationer** is an optional Home
module under Statistics. It uses the account already connected in the BookOrbit
plugin. The card shows recent awards. In 1.5.0-beta.2 it also shows the
closest visible milestone with measurable progress and how much is left.
The Home card and catalogue use the Lucide symbol selected by BookOrbit and
the medal shape and colour for its rarity. Unearned medals are grey. A ring
shows progress toward the next goal. Hidden achievements use a question mark.
The artwork is included in OrbitUI and works with cached results offline.
When the module replaces another dashboard card, the available width and
height determine how many medals fit. Narrow cards use a list. A wider card
can show three medals across and up to three rows. Recent awards appear first,
with a place reserved for the next milestone when both fit. A connection
that supplies only the two-item summary uses the available space for those items.
For goals with an unknown unit, the card shows the current count and target.
Tap it to browse All, Earned,
or Remaining and open a badge's description, award date, or available progress.
The module fetches in the background while visible and uses saved results
offline. Use **Refresh** in the browser to update the list.

The connected BookOrbit plugin provides the summary with counts, the latest
earned badge and the next goal. For the full catalogue on BookOrbit 3.8.0 or
later, create a read-only key under **Settings > You > API keys** in BookOrbit.
Use the same BookOrbit account as the KOReader plugin. Paste the key via
**API key…** in the achievements browser or **Integrations > BookOrbit**.
OrbitUI reads the full list through BookOrbit's standard API and stores the
key in a separate file on this device for that plugin connection.

**Want to read [Local] / Vill läsa [Lokalt]** is the existing local To Be Read
module, backed by KOReader's `To Be Read` collection. **Want to read [BookOrbit]
/ Vill läsa [BookOrbit]** is the separate server list matched to local files.
Add either or both using **Home > Layout & modules**, or select the
source in the Reading dashboard. Disabling the online list never substitutes
the local one. No automatic layout, membership or collection-name migration.

Automatic Home refresh uses the existing preference; explicit **Refresh from
BookOrbit now / Uppdatera från BookOrbit nu** shows whether that request
succeeded. The timestamp is the last successful saved list, not a connection
test or proof of optional server support. Opening settings/Tags never requests
the network. Manual Add/Remove actions do change BookOrbit's read status on an
explicit tap; that is distinct from automatic progress sync.

In **Tags / Taggar**, EPUB tags remain offline regardless of these switches.
The online section is hidden when its feature/master switch is off. Online
exact tag matching requires the separate compatible server API addition.
[BookOrbit Extras](https://github.com/komadorirobin/bookorbit-extras) documents
the composable exact official 3.6.0 source package and the legacy artifacts
separately, with SV/EN installation, licenses and test limitations. Never put
the old compiled 3.2.0 overlay on a newer server; old custom databases need a
separately reviewed upgrade. OrbitUI neither installs device patches
nor deploys a server, and never offers a naive off toggle for protected undo state.

**Svenska:** De två Vill läsa-källorna är separata. Lokalt kräver inget konto;
BookOrbit visar matchade filer från serverns lista. Huvudbrytaren stänger bara
av OrbitUIs funktioner, inte BookOrbits egen progressionssynk. EPUB-taggar finns
kvar offline. Serverpatchar är frivilliga, versionsbundna och installeras av
administratören separat. Hantera skyddade öppningar innan ångra-stöd tas bort.

### BookOrbit reading status

Under **Integrations → BookOrbit → Import reading status from BookOrbit…**,
enable **Automatic reading-status import** and **Include books without local
reading status** to include linked volumes you have never opened in KOReader.
Choose **Update reading status now** to check immediately. Home and Bookshelf
also check up to once every 15 minutes while online.

OrbitUI verifies the local file identity before creating KOReader reading data.
A volume marked Read or Skimmed in BookOrbit gets a local Finished status
and the server's finish date when available. Unread and Want to Read are skipped.
**Status check details…** shows why individual books were skipped.

## Finish forecast (1.2)

The locally revised reader bottom panel also shows approximate book/chapter
**time left** using the open book's already-loaded native Reading statistics
and preferred duration format. Without observed reading data it explains that
more statistics are needed, rather than inventing a speed. This adds no query
on opening the panel. It is separate from the optional Home forecast below:
the panel estimates a reading duration, not a calendar finish date.

Add **Finish forecast / Läsprognos** through Home's Books module picker, or
**Cards and content > Add card > Home modules (SimpleUI)** in the Reading
dashboard. It is optional and initially off, not a replacement for Continue
reading. The card follows the current/recent local book and shows approximate
reading time left, a possible finish date and the daily pace used.

The estimate uses that book's KOReader Reading statistics for the last fourteen
complete calendar days. Days without reading count too; today's partial day
and time spent on other books do not inflate the pace. A date requires at
least ten distinct pages/five capped reading minutes with the current page
count, plus three active days. Old pagination may contribute daily reading
time, but not page speed after a font/margin change. Individual page-time
samples are capped at two minutes. These are estimates, not deadlines; habits,
rereading and content difficulty can change the outcome. No date is fabricated
when data is insufficient, pagination mismatches or the horizon exceeds a year.

Enable KOReader's **Reading statistics** to keep collecting data. No BookOrbit
account or server is needed, and this card never marks a book finished or writes
statistics. Preparation starts after the card renders, not while browsing its
picker. Only one book's recent event window is queried, up to 4,096 events;
larger windows show a limit message instead of a partial prediction. The module
does not scan the library, open documents/covers or contact a network. Existing
SimpleUI context preparation remains unchanged. Memory-only results expire
after five minutes, on day/data changes or native reader/metadata events.

Long-press for **Refresh forecast / Uppdatera prognosen** and an explanation.
Close settings to let a requested refresh prepare the visible card; the module
does not automatically close a menu or read statistics behind it.
Sleep, rotation, covering dialogs and navigation retire pending work; resume
does not restart paused preparation automatically. Refresh after a Statistics
sync or when retrying an error. Unknown/unreadable data is not repaired/reset.
Home/dashboard layouts and native profiles/bookmarks/sync remain untouched.
Available in OrbitUI 1.2. Estimates depend on sufficient matching local
statistics; an insufficient-data message is not a failed prediction.

**Svenska:** Lägg till Läsprognos som en egen modul eller ett kort. Den visar
ungefär när just den här boken kan bli utläst, utifrån dess egen registrerade
läsning under två hela veckor. Saknas underlag får du ett tydligt besked i
stället för ett påhittat datum. Funktionen är lokal, valfri och ändrar inte
lässtatus. Långtryck för att uppdatera prognosen eller läsa hur den räknas.

## Reader bottom panel and optional X-Ray (1.2)

In an open book, the normal bottom-menu tap/upward swipe now opens OrbitUI's
reader panel by default, respecting KOReader's existing tap/swipe activation
preference. **Reading settings… / Läsinställningar…**, below **Go to page**,
opens KOReader's untouched original menu for margins, fonts and other reading
adjustments. Under **OrbitUI settings > Integrations > Reader panel & X-Ray**,
turn off **Use OrbitUI as the bottom menu** to restore the native bottom entry
immediately, with no restart or preference reset. The default is enabled without
writing a setting; an explicit off is preserved.

**Tools > Reader panel / Verktyg > Läsarpanel** and the reader gesture action
**OrbitUI: reader panel / OrbitUI: läsarpanel** remain available in either mode.
Normal top menus, header, other gestures and direct native ShowConfigMenu
keyboard/Dispatcher actions are unchanged. The native config dialog and its
reading settings are not replaced or reimplemented.
The bottom-anchored native sheet has the current title/author, reading position,
chapter and a clearly selected **This book / Den här boken** tab. It gives shortcuts to the native table of contents, bookmarks,
in-book search, book information, go-to-page dialog and the reference drawer.
Unavailable tools are disabled; the original native menus remain accessible.

**Also reading / Pågående böcker** shows up to twelve other unfinished local
books from the latest 200 history entries, four per page, with title, author and
saved percentage. Covers use only images already in OrbitUI's RAM cache; an
uncached book gets a placeholder, not an extraction task.
This is a recent-reading list, not a scan of every book or a server list.
Preparation starts only when you open that tab, in small yielding batches;
no covers/documents are opened and no progress is changed just to build it.
Unavailable reading data is reported instead of repaired. Sleep, rotation,
reader changes and close retire the work; a covering dialog pauses preparation
and **Refresh / Uppdatera** retries explicitly. Nothing opens automatically.

Tap a book to resume through KOReader's normal book-opening lifecycle. The
native ask-before-open preference is respected, and file/status changes are
rechecked first. Native reading profiles, return origin, save and external
BookOrbit/Hardcover sync keep their existing owners. This adds no new sync
service, reading-state database or automatic startup work. The Library shortcut
uses KOReader's native reader-to-file-manager route. See TESTING for the exact
Bigme checks and limits; other devices and standalone X-Ray remain separate
acceptance cases.

Under **OrbitUI settings > Integrations > Reader panel & X-Ray**, choose
**Automatic (X-Ray first)**, **X-Ray**, **KOAssistant** or **Hide**. The default
is Automatic without writing a new preference: an active reader-owned
[standalone X-Ray](https://github.com/ultimatejimmy/xray.koplugin) instance takes
priority, otherwise an active [KOAssistant](https://github.com/zeeyado/koassistant.koplugin)
instance provides its own X-Ray chooser. With neither, no shortcut is shown.
A forced unavailable provider stays disabled instead of silently switching.
OrbitUI does not install, enable or load either plugin, copy credentials or
generate AI data on panel opening. Each provider owns its native menus, cached
artifacts, spoiler rules and explicit generation/update actions. Generation
may incur the provider's normal costs; this is not free AI or shared data.

**Svenska:** OrbitUIs panel är nu standard vid öppning av bottenmenyn i en bok.
**Läsinställningar…** öppnar KOReaders vanliga meny med marginaler, typsnitt och
övriga läsinställningar. Stäng av **Använd OrbitUI som bottenmeny** under
**Integrationer > Läsarpanel och X-Ray** för att återgå till originalet direkt.
Övriga menyer och inställningar behålls. Pågående böcker
visar nyligen lästa, ännu inte avslutade lokala filer och återupptar dem på
vanligt sätt. Listan förbereds först när du väljer fliken; inget nätverk eller
helbiblioteksindex behövs. Gamla eller saknade läsuppgifter skrivs inte om.
Under **OrbitUIs inställningar > Integrationer > Läsarpanel och X-Ray** kan du
välja **Automatiskt (X-Ray först)**, **X-Ray**, **KOAssistant** eller **Dölj**.
Ingen plugin installeras eller aktiveras av detta. KOAssistant öppnar sin egen
X-Ray-väljare; AI-generering sker bara via pluginets egna uttryckliga åtgärder.

## Pinned reading references (1.2)

In an open book, use **Tools > Pinned references / Verktyg > Fästa referenser**.
**Pin current page / Fäst aktuell sida** saves a reference separately from
bookmarks. Selected text has a **Pin reference / Fäst referens** action too.
Choose up to six text selection shortcuts under **OrbitUI → Integrations →
Reader panel & X-Ray → Customize text selection menu**. Tap one of the six
positions to change its action. Choose an action already on the first page to
swap its position. For actions from installed plugins, select text and open
**More… → Customize text selection menu**. This includes buttons such as
**Hardcover quote** and KOAssistant quick actions offered for that book.
KOAssistant shortcuts follow the chosen action when its menu order changes.
**More…** opens the other actions for the selection.

In 1.5.0-beta.1, **FingerTips text selection** in the same settings
menu is on by default on touchscreens. It shows the line above your finger
while you drag. After you lift your finger, drag either handle to refine the
selection. Your six shortcuts are on the first page. With a book open, choose
**Show or hide selection actions** to hide buttons or change their order under
**More…**. OrbitUI also recognizes an enabled standalone copy of FingerTips
and uses the same saved preferences.

**Use FingerTips menu** is on by default. Turn it off from Home or from an
open book to keep the lifted text while dragging and go directly to the full
highlight menu on release, including actions from other plugins. Turn it on
again to use your saved shortcuts. Standalone FingerTips supports this choice
from version 0.2.0.

Hold **Bookmarks** in the reader panel to choose a color for the current page
bookmark. New page bookmarks use the last selected color. **Colored bookmarks**
filters the list by color and jumps using the native bookmark navigation.
With a saved KOAssistant X-Ray, the panel can display the installed coverage
and open KOAssistant’s own **Mentions** view with its spoiler controls.
Open the right-hand drawer to preview a page or read an excerpt, move between
references, open their list, expand/zoom, or remove one with confirmation.
Only **Go to page / Gå till sidan** moves the book; it uses KOReader's normal
back stack so you can return. No new badge covers your header or manga ribbon.
Two reader gesture actions are available: **OrbitUI: pinned references** and
**OrbitUI: pin current page**. Nothing is pinned just by opening a book.

For an EPUB image, choose **Pin an EPUB image… / Fäst en EPUB-bild…**, close the
message, then long-press the image within 30 seconds. This one explicit capture
saves a local static copy, up to 1024 pixels per side/2 MiB. It accepts decoded
images up to four megapixels; unsupported images can instead be referenced by
pinning their page. Subsequent long-presses use ordinary native image viewing.
PDF/CBZ pages are supported through page references, not embedded-image capture.
The first version has a twelve-reference limit per book and no automatic pins,
network sync, export, cross-book drawer or floating badge. Page preview uses
KOReader's thumbnail service; unavailable previews remain distinct from a
valid location, and EPUB xpointers are resolved again after reflow.

References are stored under `orbitui_reader_pins` in the book's normal sidecar.
Image copies live under `settings/orbitui/reader-pins/`; include that folder as
well as sidecars in backups. Removing a reference never removes a bookmark or
book; removing an image reference also removes its unshared owned snapshot.
Missing/unknown-format data is preserved rather than reset. Pin changes follow
KOReader's ordinary save/close lifecycle; force-killing before a save can lose
the newest reference. Sleep, rotation and reader close retire previews/capture;
waking does not reopen a drawer. Existing Continue reading/layouts remain
unchanged. Scoped Bigme fixture checks are recorded in TESTING, not a claim of
universal PDF/CBZ/device acceptance.

**Svenska:** Fästa referenser ligger separat från bokmärken. Förhandsvisning
flyttar inte läspositionen; det gör bara Gå till sidan. Fäst en sida eller ett
textutdrag, eller välj bildkommandot före ett långtryck för att spara en lokal
bildkopia. Bokmärken, header-patch och vanlig bildvisning behåller sina ägare.
Säkerhetskopiera både sidofilerna och mappen med bildkopior. Funktionen ingår i
1.2-förhandsversionen; se testanteckningarna för provade fall och begränsningar.

## Series check

Open **Libraries & shelves → your library → Series check**. You can also
assign **Series check** as a quick action. It uses the current shelf's
library or lets you choose a library. The check runs on demand. Back or
Cancel stops it.

- A gap is a missing whole number between two positive whole volumes in
  the same primary series by the same author. Open it to see the volumes
  on either side. Volume zero and decimal specials are valid.
- Repeated numbers can be different editions. Compare the filenames
  before changing anything.
- Review missing or invalid series fields, conflicts with explicit volume
  markers in filenames, and possible spelling variants. Names differing
  only in case, spaces or punctuation stay separate until you edit them.
- When signed in to BookOrbit with the integration enabled, you can also
  see volumes with no match in its local file links. The check works
  offline. It never uploads, deletes, merges or links books.

Tap a file to see its path. In **Book information**, hold **Series** or
**Series index** to edit it in KOReader. Go back and choose **Check again**
to refresh the report. The check shares Bookshelf's local library folders,
scan depth and metadata. Files without a series or a volume marker are
listed separately so standalone books don't count as errors.

## New since last visit

Long-press a Reading dashboard card and choose **Replace module… →
Home modules (SimpleUI) → New since last visit**. You can also add it
from Home's Books module picker. Select the library in the module menu.
OrbitUI starts with Manga when available, otherwise the first enabled library.

The first visit records the numbered volumes already on your device.
Later visits show newly added, unread volumes in series you have started.
Enable **Include series I haven't started** to see new series too.
Tap a cover to open its series box. On the dashboard, tap the heading
with the count to see the full list when only a few covers fit.

The card compares series, author and volume number. A renamed file or
another edition of an existing volume won't count twice. The comparison
updates after a complete scan appears on screen. Previews and interrupted
scans leave it alone. Use **Refresh new volumes** to check again. Clearing
the cache or changing the library folders or scan depth starts a new baseline.

## Smart manga shelf

Open **Libraries & shelves → your library → Add shelf → Smart manga shelf**.
Choose a filter and name the shelf. Long-press its tab and choose
**Series filter** to change it later. You can add several filtered shelves.

- **Still to read** includes unstarted series, reading in progress and
  series with another volume ready.
- **In progress** shows series with an active volume.
- **Next volume available** shows series with a completed volume and
  an unread one on the device, with no active or paused volume.
- **Paused series** includes paused or abandoned volumes when no volume
  is in progress.
- **Caught up** means every volume on this device is finished. More may
  exist elsewhere.
- **Not started** shows series with no reading activity.

Both features are optional and work offline. They use local series metadata
and reading status. Finishing one edition counts for that volume, and all
editions stay accessible in the box. Viewing a box leaves reading status alone.

## Next in series

Add **Next in series / Nästa i serien** from Home's Books module picker, or
through **Cards and content > Add card > Home modules (SimpleUI)** in the
Reading dashboard. It is optional and initially off; it never replaces
Continue reading or changes the existing Home layout automatically.

The card uses Bookshelf's native next-volume selection: prefer a volume in
progress; otherwise choose the next unread local volume after the latest
completed one, in a series already started. Unstarted and fully completed
series are not random recommendations. Decimal volume numbers retain their
normal order. The card keeps different authors' and libraries' series separate.
Tap a cover to read through the normal KOReader opener; hold it for the usual
configured cover action, including book details. BookOrbit/Hardcover continue
to own their existing sync hooks, not this card.

Long-press the module for **Library** (all libraries or one configured section),
**Refresh next volumes**, row/column controls and ordinary cover styling.
This uses indexed series metadata and local reading status, not the tag index,
an account or a server. Missing cached metadata is reported in the module's
options. A placeholder explains missing folders, empty results or an error;
none of those states fall back to unrelated recent books.

Preparation runs after the initial render: cooperative folder prewarming,
bounded read-only text metadata, and the native selection in small yielding
progress batches. Completed results are reused in memory; only visible covers
are rendered. Sleep, hiding, navigation, rotation and removal retire the work;
paused preparation needs explicit Refresh. Closing a module releases its screen
references. Library/status invalidation or explicit Refresh prepares a new
snapshot. Results are limited to 400 series after native ranking, not 400
input volumes. The card writes only its explicit library/style preferences;
it never marks a book read, moves files or adds a second progress database.

## Local similar books and series

In a local EPUB's **Tags / Taggar** tab, choose **Find similar books and
series… / Hitta liknande böcker och serier…**. Recommendations use exact
embedded EPUB tags across your configured libraries, ranked by the number of
distinct shared tags. The current book and its series are excluded. No AI,
BookOrbit account, server extension or network connection is required.

Switch between **Series / Serier** and **Books / Böcker** without rescanning
tags. Manga/comics starts on Series. A series uses its best matching volume's
score, not the sum of its volumes, so a long series does not win merely by
having more volumes. Same-named series by different authors remain distinct.
Tapping selects the book on its shelf; a series selects its first locally
available volume, which need not carry the matching tag. Nothing starts reading
automatically.

Other books use only current indexed tags. Missing/stale tags and unavailable
cached series metadata are disclosed, not guessed from genres or titles. Use
**Update tag index… / Uppdatera taggindex…** for fuller coverage; existing
library metadata must also be indexed for safe series identification. The
source EPUB may be read on your explicit request. Only the best 400 results
are displayed after ranking/grouping; the scan is not cut off at 400 volumes.
Stop/Close remain usable, and sleep does not automatically restart the work.

## Optional Reading dashboard

Under **Reading dashboard**, enable the extra first Home page. It does not
replace your existing pages. **Cards and content** controls visible cards,
their order and book-row sources; **Headings** renames its nine card headings.
The dark continue-reading card can be disabled separately.

In **Cards and content → Straight cover row**, choose a maximum of one to five
books and show percentages or titles under the covers. Four with percentages
is the default. **See all** above the covers opens the ongoing books in local
reading history, including older entries beyond the Home preview.

Use local To Be Read, New Books, recent history, a KOReader collection, a saved
shelf, or cached BookOrbit Want to Read for the two book rows. Each row pages
independently with arrows or a left/right swipe inside the card. Swiping outside
those cards changes Home pages; configured screen-edge gestures retain priority.
Unavailable sources show an empty/unavailable state, not unrelated books.

Goals can use the local annual goal or the optional Hardcover integration.
BookOrbit and Hardcover remain optional; this dashboard is not a remote-book
download client. Other SimpleUI Home modules and Custom Screens remain available.

### Plugin cards and Module library (included in 1.1)

Tap **+** in the dashboard, long-press a non-book area, or open **Home
→ Reading dashboard → Cards and content → Add module…**. The picker groups
**Home modules (SimpleUI)**, **Shelf modules (Bookshelf)** and **Action shortcuts**.
It enumerates the existing public registries without preview-rendering cards or
adding a download/install system. Declared network cards ask before being added.

Install and enable [Silverfish](https://github.com/theusmaoliveiras/silverfish.koplugin)
separately and restart KOReader. Its existing Home card or adaptive Bookshelf
card can then be selected; tapping opens Silverfish itself. OrbitUI neither
copies its creature engine/assets nor changes its save or screensaver settings.
Desktop checks use Silverfish 2.0.0, 2.0.1 and 2.0.2. The Android emulator also covers 2.0.2. Physical device acceptance is pending.
Its own language support remains the plugin's, not an OrbitUI translation.

Long-press a card’s heading or background to open its usual settings. Choose
**Replace module…** to pick another module for that space. **BookOrbit
achievements** is on the first screen of the picker. If it already appears
elsewhere on the dashboard, you can confirm a move to the selected card. This works
for built-in cards such as **This week** and for added modules. Long-press the
replacement and choose **Replace module… → Restore This week** to bring the original back.
The replacement uses the space of the card you picked. Book grids show more
covers as the card grows. A compact clock shows its first visible item, short
quotes keep their attribution when space permits, and shortcuts use their action
icons. Modules with a fixed layout fit proportionally into the card. Their
buttons and book covers remain tappable.
Long-press an added card to change its visibility
or remove it. Freely placed cards also offer half-width, full-width, tall and
whole-page sizes. **Arrange cards** moves it among the built-in blocks;
statistics remain one group. Up to 16 added cards use at most three rows per
dashboard page. Dashboard page arrows are separate from Home and book-row arrows.
Holding a book cover that offers book actions opens its usual book details. The
**•••** actions menu also offers **Replace module…** when settings on
long-press are enabled.
Missing/broken modules retain a configurable placeholder. Removal deletes only
the placement, never the plugin, its data or the ordinary Home module settings.
SimpleUI module settings are explicitly shared with that screen's ordinary
module. Dynamic-instance modules and Bookshelf-only action/shelf/ornament cards
stay in their native layout editors; use an action shortcut to launch a plugin
without a compatible card. **Create shortcut…** reuses SimpleUI's existing
action/Dispatcher/plugin-action editor and native Home navigation.

Only the current page's added cards are built. Refreshes are coalesced and replace
only the requesting card; no new whole-library scan or independent sync writer.
Minute hooks run only while visible, stop during suspend and are retired on
page changes/close. Lua errors are contained, but arbitrary third-party code is
not sandboxed or protected against native crashes/infinite loops. Oversized
content is clipped rather than painted over other cards; choose a larger size.
Existing layouts need no migration. Adding a card opts that screen into config
v2, or v3 for BookOrbit sources. Replacing a built-in card uses v4. Older builds
that do not understand the layout leave its saved settings intact.

**Svenska:** Tryck på **+**, håll inne en yta utan bokomslag eller gå till
**Hem (SimpleUI) → Läsöversikt → Kort och innehåll → Lägg till modul…**. Välj
**Hem-moduler (SimpleUI)**, **Hyllmoduler (Bookshelf)** eller **Åtgärdsgenvägar**.
Håll inne rubriken eller bakgrunden på ett kort, välj kategori och tryck på
modulen du vill ha där. Den får samma plats och storlek. Om du bytt ut
**Denna vecka** kan du hålla inne ersättaren och välja **Återställ Denna vecka**.
Ett långtryck på själva bokomslaget öppnar bokmenyn.
Installera Silverfish separat eller via **Hämta fler moduler…** och starta om KOReader.
Håll inne ett tillagt kort och välj **Kortinställningar** för att anpassa det. Välj **Hel
sida** om innehållet beskärs. Borttagning av ett kort avinstallerar inte pluginet
och raderar inte dess data. Äldre OrbitUI-versioner kan inte redigera den nya
kortlayouten, men ska inte skriva över den.

The **Get more modules… / Hämta fler moduler…** prototype offers a separate
executable-plugin catalog with Silverfish 2.0.2 and Literary Clock 0.1.1.
Literary Clock is an offline, full-width Shelf module with English quotes.
The catalog records the verification scope for each pinned release.
No automatic installation, latest-version chasing, overwrite, enable, downgrade,
uninstall or save migration. Explicit consent, SHA-256, bounded plain-file ZIP
extraction, source compilation without execution, isolated staging and one
new-directory rename precede restart. Check catalog shows no publication yet;
a reviewed JSON catalog can later ship independently through modules-N releases.
Existing/legacy conflicts remain manual. Another updater's changed files show
unverified; status is refreshed on catalog open/explicit refresh, not Home paint.
Own UI is SV/EN; Silverfish itself remains available in English, Portuguese and Spanish.
See ADDONS for trust limits, licenses, data and manual recovery.

### Currently reading + Silverfish (included in 1.1)

Add the separate **Currently reading + Silverfish / Läser just nu + Silverfish**
module through the Home module picker or the Reading dashboard's **Add module…**
picker. It leaves Continue reading and existing placements unchanged. The active
companion sits on the left, reading information in the middle and the book cover
on the right. Companion/name taps open Silverfish; the title/cover resume the book.
Install and enable the reviewed public Silverfish 2.0.0, 2.0.1 or 2.0.2 separately and restart.
OrbitUI uses checked public APIs, not a fork or copied artwork, and never advances
the creature or changes its save. Missing/unsupported APIs show a reason instead.

The Silverfish card shows approximate time left when KOReader has reading
statistics for that book. On the ordinary **Currently Reading** module, choose
**Items > Statistics > Time remaining**. To hide only a SimpleUI module's
heading, use **Appearance > Show section label**, or **Show card heading** in
its Reading dashboard card editor. This does not hide the card itself.

## Shelf and series presentation

**Appearance > Shelf preset** offers three policies:

- **Shelf settings:** follow each shelf's native face-out/series-box choices.
- **Classic OrbitUI:** face-out covers and compact eligible series, including
  single-volume series and configured grouped folders, with session ornament shuffle.
- **Minimal bookshelf:** face-out books, no series compaction and no ornaments.

Presets do not reset Home, wallpapers, icons or saved per-shelf preferences.
Long-press a shelf chip for its editor and presentation controls, including
**Cover text**, **Book binding** and **Series box title**. **Cover size** is in
the editor's physical-shelf style controls. Caption content and placement are independent per shelf;
above-cover labels also work in the physical bookcase. Series box titles appear
on the shelf edge under each box by default. The shelf's **Series box title**
menu can also put the name on the box under its cover, on the cover itself,
or both on the box and on the shelf edge.

Bindings include **Hardcover**, **Paperback** and **Kanzenban / large format**.
Long-press a series box to override the shelf's binding just for that series.
These are generated visual treatments, not real spine artwork or changed book
metadata. Series covers retain their proportions; spines keep natural widths
rather than stretching to fill the box. Up to eight are drawn, with `+N` for
additional local volumes and a separate read/total count.

Classic's manga/comics folder shelves can box an **Oneshots** directory, including
its nested title folders, without inventing series metadata. Linked manga can
show a cached MyAnimeList community rating in a compact star/corner label; that
integration requires its separate provider. It is not a personal rating.

## Wallpaper

The alphabet strip is transparent by default. Open **Sort, filter & view**
from the shelf's page counter and enable **Solid background for alphabet
strip** for a white background on light shelves or black on dark shelves.
The choice is saved per view.

**Soften wallpaper** is available in both the SimpleUI wallpaper display menu
and the Bookshelf wallpaper menu. It applies the same amount of lightening to
both views, even when you choose separate pictures. The default is 50%, and
the **Lighten** setting in SimpleUI supplies the shared amount. The checkbox
keeps that amount available when you switch the effect off.

## Optional ornaments and icons

Use **Add-ons > Ornament add-ons > Check ornament updates** to browse the six
optional packs: Manga, Japan, Ukiyo-e Gallery, Modernists, Authors and Authors II.
Preview a pack, install it and select **Use in current theme**. New packs start
disabled. Future artwork updates do not require a new OrbitUI release.

**Placement > Match books (default)** puts linked author and manga pieces beside
their matching books. **Random** uses the ordinary shuffled pool. Unbound
decorations are mixed in either mode. Ordinary ornaments are limited to one per
row, while multiple matching author busts may share a row. Information cards
have Swedish and English text; tap supported ornaments to view them enlarged.
Custom captions take priority. [Preservation, licenses and removal](ADDONS.md).

The shared icon pickers add Material Symbols Rounded, Solar and Tabler choices,
including pxlflux's Solar Colour/Mono artwork. These select individual icons,
not a mandatory whole-theme replacement. [Picker instructions and credits](ICONS.md).

## Updates and compatibility

Use **Uppdatera OrbitUI** for the whole plugin: stable for 1.1 releases, or opt
into preview for the next beta cycle. Both embedded component menus lead there. Original standalone
repositories and their update channels are unchanged. Add-on updates use their
separate menu. [OTA and recovery](OTA.md).

OrbitUI preserves integration hooks and legacy action names where supported,
but arbitrary SimpleUI/Bookshelf user patches can still conflict. Report problems
to OrbitUI first and keep a full backup. For implementation details and historical
behavior, see [shared surfaces](SHARED_UI.md) and the [integration contracts](INTEGRATION_CONTRACTS.md).
