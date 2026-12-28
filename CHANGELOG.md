# Changelog

All notable changes to this project are documented in this file.

## [1.8.4] — Drag-out written once, cancel that works

Ported from base v1.7.43.

### Fixed
- Dragging a large entry to a network share no longer extracts it to the Mac first and copies it again: it is extracted into a hidden staging folder beside its destination and renamed into place, so the bar follows the extraction from 0 to 100%. If that folder cannot be written, the old route is used with a copy that reports the bytes it writes.
- Cancel now stops a drag-out while it is working: the copy checks for it between pieces and removes what it wrote, 7-Zip is force-ended if it has not stopped two seconds after Cancel, and the panel reads "Cancelling…" at once. No staging folder is left behind.

## [1.8.3] — Extract panel opens beside the archive

Ported from base v1.7.42.

### Changed
- Extract and Extract All now open their "where to extract" panel in the folder the archive itself is in, instead of wherever the panel was last left, so a plain Return extracts beside the archive. The panel still lets you pick any other folder.

## [1.8.2] — Split archive volumes

Ported from base v1.7.41.

### Added
- Multi-volume archives are recognised by every one of their volumes: `name.7z.001`…`.999`, `name.zip.001`, and the numbered volumes `.r00`–`.r99` (RAR, old style), `.a01`–`.a99` (ARJ) and `.z01`–`.z99` (split ZIP) get their own icon and are offered in "Open With" and the open panel. Settings ▸ File Types has two new entries for them, left out of the recommended set so they are never switched on for you.
- Opening any volume other than the first opens the whole set through the first volume beside it: `name.7z.002` → `name.7z.001`, `name.part2.rar` → `name.part1.rar` (keeping the zero padding), `name.r00` → `name.rar`, `name.a01` → `name.arj`. Selecting several volumes of one set and opening them together opens the archive once.
- The redirect only applies to these naming forms: a bare `name.001` or `video.mkv.001` made by another tool is left alone.

### Note
- macOS tells file types apart by the last extension only, so it offers the app for any file ending in a volume number; the app makes the difference itself when opening.

## [1.8.1] — Steady progress bar

Ported from base v1.7.40.

### Fixed
- The progress bar no longer "dances" while extracting or dragging several entries out. The system progress bar animated on its own clock and trailed behind the percentage; it is replaced by a bar drawn at exactly the figure shown.
- Dragging many entries out no longer opens a new panel per file: the panel knows every dragged item and its size from the start, measures against the whole selection and stays up briefly at 100% before closing.
- Progress updates can no longer move a bar backwards: every bar (extracting, testing, adding, copying, deleting, creating) only moves forward, and copying an entry fills the bar once instead of twice.
- Drag panel redraws are limited to ten per second so dozens of files cannot keep the window from painting.

## [1.8.0] — Keyboard navigation, faster and safer delete

Ported from base v1.7.38 and v1.7.39.

### Added
- The keyboard selection stays in view: the list scrolls to the moved row. Home/End jump to the first/last row (⇧ extends the selection), Page Up/Page Down move by a screenful, and typing letters jumps to the first name that starts with them, like Finder.

### Changed
- Deleting entries rewrites the archive once, from a single UTF-8 list file, instead of once per batch of 400 names, which was slow on network shares. Entry names are matched literally (`-spd`), so a name such as `a*.txt`, `q?.txt` or `@x` can no longer delete look-alike entries or be read as a list file. A name containing a line break still falls back to the command line.

### Fixed
- Key handling is no longer switched off while a read-only or leftover text view (such as the Inspector's selectable fields) holds focus.

### Internal
- Source comments and the changelog are in English only; the unar source notes are a plain `.txt`.

## [1.7.3] — Drag-out progress window no longer stays above other apps

Ported from base v1.7.37.

### Fixed
- The progress window shown while dragging an entry out to Finder used the floating window level, so it stayed on top of every application, even after switching to another one. It now uses a normal level and is a child of the archive window it belongs to: centred over it, just above it, and not above other apps.

## [1.7.2] — Delete progress, copy to network shares that refuse metadata

Ported from base v1.7.35 and v1.7.36.

### Added
- Deleting entries from an archive (and Tools ▸ Remove macOS Junk Files) shows a progress panel with percentage and current file. It has no Cancel button: stopping 7-Zip's archive rewrite midway could damage the archive.

### Fixed
- Dragging a file out to a network share that refuses extended attributes (a Samba share such as a Batocera or NAS) no longer leaves an empty 0-byte file. If the move fails, the contents are copied on their own, keeping the modification date and download marker where the destination allows, and nothing is left behind when it still fails.

### Internal
- Deleting uses 7-Zip's streamed output so progress can be read; the macOS Test-framework tests for the new code were written with XCTest.

## [1.7.1] — Recognised file types, matching icons

Ported from base v1.7.34.

### Fixed
- Files of the formats 7ZIP4MAC declares itself (SquashFS, WIM, VHD/VHDX, VMDK, VDI, QCOW, ext, RPM, DEB, CHM, LZH, ARJ and the other disk images and archives macOS has no built-in type for) showed the generic "unknown" icon and were not offered the app in "Open With" until associated by hand. Their type declarations did not descend from `public.data`, so macOS treated each file as an anonymous type. They now do, and their document types list the filename extensions. After updating, open the app once; if Finder still shows the old icon, run `killall Finder` or restart the Mac. A format you had forced to open with the app can be set again in Settings ▸ File Types.

### Changed
- The icons of the filesystem and virtual-disk formats (APFS, ext, FAT, HFS, NTFS, QCOW, SquashFS, UDF, VDI, VHD, VHDX, VMDK) match the rest of the app's file icons, and are smaller.

### Added
- `.a` (static libraries, which are `ar` archives) is recognised as an AR archive.

## [1.7.0] — Passwords off the command line, unpack-bomb guard, macOS junk removal

Ported from base v1.7.31–v1.7.33.

### Security
- Passwords no longer travel on the engine's command line, where any user of the Mac could read them with `ps`: 7-Zip receives them through a pseudo-terminal for create, open, list, test, extract, rename and delete. A password a terminal cannot carry (over 1,000 bytes, or containing a line break) keeps the old form.
- The RAR fallback (`lsar`/`unar`) receives the password on standard input via a new `-password-stdin` option. These are modified builds of XADMaster 1.10.7 for x86_64; patches, build script, upstream versions and checksums are in `ThirdParty/unar/` and next to the binaries in the bundle.
- Opening a single-stream archive (`.gz`, `.bz2`, `.xz`…) stops when its unpacked content would use up the free disk space (a decompression bomb), instead of filling the disk.

### Added
- Tools ▸ Remove macOS Junk Files… removes `__MACOSX`, `._*`, `.DS_Store` and similar clutter from the open archive, after confirmation.

### Fixed
- Names that merely start with `__` (`__init__.py`, `__tests__`) are no longer hidden while browsing; only dotfiles and `__MACOSX` are.
- Deleting many entries runs in batches, and a delete that fails partway reloads the archive to show what is really in it.

### Internal
- Removed a duplicated destination check in Move.

## [1.6.0] — Several archives open at once

### Added
- Opening another archive (double-click in Finder, Open Archive…, Open Recent) no longer replaces the one already showing: each archive gets its own window, with its own state, selection and "New Archive" flow. Built with AppKit-owned windows instead of `WindowGroup`, whose open-file routing is unreliable on macOS 13. The main window still shows the first archive; an empty window is reused before a new one is created.
- The File menu (Close Archive, Extract All…, New Archive…) acts on the window you are working in.

### Fixed
- Opening a Finder file no longer risks being handled twice: `AppDelegate` is the single entry point (the redundant `.onOpenURL` was removed).
- Closing a window now releases its archive and scratch files.

## [1.5.2] — Keep the download marker on extracted files, validate copy/move destinations

Ported from base v1.7.30 (`22e6004`).

### Security
- Extracting with 7-Zip now carries the archive's `com.apple.quarantine` marker onto the extracted files, so Gatekeeper still checks an app unpacked from a downloaded archive (Extract, drag-out, and archives unwrapped from .gz/.bz2/.xz). Files already in the destination are left untouched.
- Copy and Move refuse a destination path that is absolute or has a `..` component.
- The Shortcuts Compress action ignores directory parts in the archive name.

### Internal
- Removed unused code (icon-name table, `remainingBytes`, `giB`); one shared `trimmingTrailingSlash` helper.

## [1.5.1] — Fallback for damaged multi-part RAR sets (Intel)

### Added
- Multi-part RAR sets (`name.partNN.rar`) with a 0-byte or missing volume can now be opened, listed, extracted and tested. 7-Zip refuses the whole set; a bundled fallback (`lsar`/`unar` from The Unarchiver, LGPL-2.1-or-later) reads each volume on its own, so everything outside the damaged volumes stays usable. Used only for damaged sets; healthy archives still go through 7-Zip. The two tools are built from source (XADMaster v1.10.8) for x86_64, macOS 13+, unmodified.
- A partial extraction now says everything else was extracted, and tells a write failure at the destination apart from damaged archive data. The fallback's integrity test lists each damaged file with its reason.

### Changed
- SECURITY.md contact address.

## [1.5.0] — Test progress, password reveal, steadier drag-out progress

Ported from base v1.7.29 (`cb86280`).

### Added
- Integrity test shows live progress (percentage, current file, speed, time remaining) with a Cancel button; only one test runs at a time and cancelling really stops 7zz.
- Password prompt has a show/hide button. When the archive is already loaded (only contents encrypted), entering the password no longer re-reads the whole archive.
- A multi-part archive with an empty (0-byte) volume now reports which parts are empty instead of "unsupported format".

### Fixed
- Drag-out progress panel: each dragged item keeps its own counters (the bar no longer jumps between items), at most two items extract at once, and speed/remaining use a recent window.

### Not ported
- Fallback engine for damaged multi-part RAR sets (`lsar`/`unar` are Apple Silicon–only binaries), its symlink-containment logic, and the drag-out "move" phase (INTEL's move is an instant rename).

## [1.4.9] — Progress bars for Add, Copy, and drag-out

### Added

- **Add and Copy now show real progress.** Both silently discarded the
  engine's progress callback before — for a large file there was no
  indication anything was happening at all. Both now drive the same
  `ProgressPanelView` Extract already uses, with a real percentage/speed/ETA
  and a working Cancel. Copy's panel also names which of its two phases
  (extracting the entry to a scratch folder, then compressing it back into
  the archive) is currently running — its extract phase can finish in a
  couple of seconds while the following compress phase takes far longer, so
  without a phase label the brief extract phase could read as if the panel
  "skipped straight to compressing".
- **Drag-out to Finder now shows a floating progress panel** for the
  duration of the extraction feeding the drag — previously silent for large
  files. Ported and adapted from the base's `MultiItemDragTrigger`/
  `DragProgressPanel` to this fork's own AppKit drag implementation
  (`EntryDragTrigger.swift`, a from-scratch `NSFilePromiseProvider` +
  `NSDraggingSource` built for macOS 13, where the base's SwiftUI `Button` +
  `.onDrag` approach isn't reliable). Dragging multiple selected entries at
  once shares a single steady panel instead of flashing one per item.
  Rewritten using `ObservableObject`/`@Published` rather than the base's
  `@Observable` macro, which needs macOS 14 at runtime.

Ported from base commits `1340c5f` (Add/Copy progress) and `b9d2727`/
`f3ae188`/`5d12dce`/`6403699` (drag-out panel; final consolidated state, not
each incremental commit — the middle two were mid-flight design iterations
on the same feature). Not ported: `moveWithProgress`'s cross-volume
incremental-copy progress reporting (a polish detail for external
drives/network shares) — this fork's version reports real progress for the
extraction phase, which is the dominant cost in the common same-volume case.

46/46 SevenZipKit tests pass. Verified on real hardware: no crashes;
confirmed the progress panel appears and updates for both Add/Copy and
drag-out-to-Finder with large real files.

## [1.4.8] — Fix nested-entry drag/copy, symlink escape, .app extraction

### Fixed

- **Regression fix: dragging/copying a nested entry pulled its whole folder
  chain.** The path-traversal fix in the previous release located the
  extracted item by assuming it landed directly inside the scratch/staging
  directory. For an entry nested inside the archive (e.g.
  `docs/reports/file.pdf`), 7-Zip preserves that structure on extraction, so
  the fix was actually returning the top-level ancestor folder (`docs`)
  instead of the file — dragging out or copying such an entry recreated its
  whole ancestor folder chain at the destination instead of just the item
  itself. `DragOut.locateExtractedItem` now descends through the real
  directories 7-Zip wrote, one level per path component of the entry's
  name, still without ever building a path by concatenating the untrusted
  string. `ArchiveViewModel.copyEntry` now shares this same helper. Verified
  with a real 4-level-deep nested entry.
- **Security: reveal-target path traversal.** Extraction's "reveal in
  Finder" target (what Finder is told to select after extracting) built its
  non-flattened paths straight from untrusted entry names — a crafted
  `../../etc/passwd` entry could point Finder's post-extraction selection
  outside the destination folder. Low impact (only a Finder-selection URL,
  never read/written/moved), but now sanitized the same way as the actual
  extraction path.
- **Security: symlinks that escape extraction.** Drag-out (and Quick Look,
  which reads through the same extraction) now refuses an extracted item
  that's a symlink whose target resolves outside the scratch directory it
  was extracted into. 7-Zip already blocks most such targets itself, but
  this closes the same gap in depth: a symlink entry named to look
  innocuous, pointing at e.g. `~/.ssh/id_rsa`, would otherwise have its
  target's real content silently rendered by Quick Look.
- **`.app` bundle extraction and drag.** Extracting or dragging out any
  entry containing a symlink chained through another symlink — the normal
  shape of a macOS `.app` bundle's nested `.framework` dependencies —
  failed outright: 7-Zip reports its own zip-slip defense (refusing to
  recreate just those specific links) as a fatal error, even though
  everything else extracts fine. Now treated as a partial success instead
  of throwing. Also: dragging a folder named `*.app`/`*.bundle`/`*.framework`
  now declares its real package UTI instead of a generic folder type —
  Finder was silently refusing the drop entirely for these.
- Tightened the "dangerous link" detection (above) to anchor on 7-Zip's own
  fixed error-message prefix instead of a bare substring match, since the
  rest of that line is the archive's own (untrusted) entry name/target.

### Not ported

- The base's fix for a double-window flash on cold-launch open
  (`AppDelegate`/`ArchiveWindowRoot` scaffold-window tracking) doesn't apply
  here: that's a `WindowGroup`-specific failure mode, and this fork uses a
  single `Window` scene, which never spawns a scaffold window for an "open
  this file" request in the first place.
- Pure dedup/cleanup refactors (`SevenZipRunner`'s shared process setup,
  `SevenZipBridge`'s `throwIfFatal`/`ProcessResult.diagnosticMessage`
  helpers) were skipped — no functional change, and higher risk to port
  faithfully than the benefit justifies.

Ported from base commits `f390f22`, `48c7c31`, `93e18ed`, `51520c2`
(security-relevant and bug-fix parts only). 46/46 SevenZipKit tests pass.
Verified on real hardware: no crashes, confirmed the nested-entry fix
against a real 4-level-deep archive entry.

## [1.4.7] — Security fixes, selection navigation, UI polish

### Fixed

- **Security: path-traversal in drag-out and in-archive Copy.** `DragOut.extract`
  (drag an entry out to Finder) and `ArchiveViewModel.copyEntry` (in-archive
  Copy) rebuilt the extracted item's filesystem path from an untrusted entry
  name read out of the opened archive. A crafted entry name like
  `../../../../Users/me/.ssh/id_rsa` made that path resolve outside the
  scratch directory to a real file on disk, which the drag/copy then *moved* —
  silently relocating or exfiltrating an arbitrary file just by dragging an
  entry out or duplicating it within the archive. Both now discover the real
  extracted item via `contentsOfDirectory(at:)`, the same safe pattern
  `ArchiveService`'s tar-unwrap already used, instead of trusting the name.
- **Security: path-traversal in Shortcuts intents.** `CompressFilesIntent`
  and `ExtractArchiveIntent` built file paths directly from
  Shortcuts-supplied `IntentFile.filename`, with the same traversal risk as
  above — a crafted Shortcut could write outside the scratch directory. Now
  sanitized with `lastPathComponent` before use.
- **Arrow-key navigation in the file list:** Up/Down move the selection one
  row at a time (Shift extends a contiguous range), Right enters the
  selected folder, Left goes up a level — matching Finder/Explorer.
  Cmd-Shift-Up/Down extends the selection to the first/last row (Finder's
  own shortcut). Fixed a bug where repeated Shift-arrow presses re-selected
  just the same two rows instead of growing the range, and another where
  Cmd-clicking a row to add it to an existing selection got wiped out by a
  later Shift/Cmd-Shift range extension. The ".." parent-link row is now
  excluded from all keyboard-driven selection.
- **Tiny click area on short row names** (".." to go up in particular): the
  whole row is now clickable, not just the drawn icon+text.
- **".." now acts on a single click** instead of requiring a double-click,
  matching how it reads visually (a lone back-arrow control, not a row you
  select-then-activate).
- **Toolbar icon flicker:** disabled toolbar icons no longer intermittently
  flash full-brightness "enabled" artwork — the dimmed look is now baked
  into a static bitmap instead of relying on `NSToolbarItem`'s own dynamic
  (and unreliable) disabled-state rendering. Toolbar icons enlarged
  (pointSize 19) per feedback. Fixed a smaller race in the toolbar host
  view that could briefly apply a stale action snapshot.

### Not ported

- The base's "icon flicker on hover" fix (pre-resizing `NSWorkspace`
  file-type icons to 16×16 at cache time) reproducibly **crashed the app**
  on this target — confirmed via crash log (`objc_exception_throw` deep
  inside `-[NSImage drawInRect:...]`) with both the legacy
  `lockFocus()`/`unlockFocus()` approach and the modern
  `NSImage(size:flipped:drawingHandler:)` alternative. Reverted to caching
  the unmodified icon (pre-fix behavior) — the hover flicker is cosmetic,
  not worth risking a crash to fix. The dead-code cleanup and file-existence
  dedup refactors from the same base commits were skipped as low-value,
  higher-risk-to-port-faithfully changes with no functional benefit.

Ported from base commits `1fe56fe`, `fb6778a`, `6b2579f`, `8be0427`,
`0cd0f50`, `63a8c54`, `7a4a042`, `716179c`, `efa9b99` (final consolidated
state of each touched file, not each incremental commit). 46/46 SevenZipKit
tests pass. Verified on real hardware: no crashes across repeated opens of
a small `.zip`, a `.zip` with 500 entries, and a 2.7 GB `.iso` with 1,810
entries.

## [1.4.6] — Fix .tar.bz2/.tar.gz/.tar.xz showing empty, argument injection fix

### Fixed

- **`.tar.bz2`/`.tar.gz`/`.tar.xz` no longer show empty on open.** bzip2/gzip/xz
  are single-stream compressors with no entry list of their own — 7-Zip
  reported zero (or, for gzip, exactly one unopenable) entries for the
  compressed stream itself, instead of the real `.tar` contents inside it.
  Opening the archive now transparently extracts that stream to a staging
  directory and lists whatever comes out, recursing if that's itself another
  single-stream layer. `Archive` gains `effectiveURL` (what list/extract/test
  actually read from) and `stagingDirectory` (cleaned up on close/reopen),
  while the file the user opened stays `url` for display. Extract and Test
  now read from `effectiveURL`; Delete/Move are disabled for these archives
  (nothing sensible to write back into). Quick Look and drag-to-Finder are
  adapted for this fork's single-window architecture: `effectiveArchiveURL`
  is read directly from the one `ArchiveViewModel` at the call site, rather
  than through the base's multi-window `OpenArchiveWindowRegistry` (which
  this fork has no use for). Ported from base commits `34472f8` and `36802d8`.
  This is a real cost, not a regression: opening one of these archives now
  needs to decompress the whole stream first (proportional to its size)
  instead of failing instantly with an empty listing — the same trade-off
  the base made.
- **Argument injection via entry names starting with `-`:** an archive entry
  named e.g. `-weird.txt` could be misread by `7zz` as a flag instead of a
  file name. Every command that appends user/archive-controlled paths
  (extract/test/delete/rename/compress) now inserts `--` (end-of-options
  marker) first.
- **`AutomationService.compress`** (Shortcuts/AppleScript) no longer silently
  falls back to `.7z` for an unrecognized destination extension — it now
  throws a clear error, matching the fix already applied to the in-app
  Add/Copy path.

Ported from base commit `f5dd085` (security-relevant parts only — the dead
code cleanup/refactor parts of that commit were skipped as non-functional).
Verified: 46/46 SevenZipKit tests pass; confirmed programmatically that a
real `.tar.gz` and `.tar.bz2` now list their true contents (6 entries)
instead of 1; verified on real hardware that Delete/Move show a clear
message instead of crashing on an unwrapped archive.

## [1.4.5] — Comprehensive Help menu

### Added

- **Help ▸ 7ZIP4MAC Help** now opens a full help window with a searchable
  sidebar of 10 topics (What it does, Keyboard Shortcuts, Opening/Browsing,
  Extracting, Creating, Editing, Passwords, Testing, Toolbar, Settings),
  replacing the old single-alert summary. Search filters topics and their
  content in real time, matching the Finder-style help experience. Ported
  from base commits `874ed9e` and `1675947` (`HelpTopic.swift` for content,
  `HelpView.swift` for the searchable `NavigationSplitView` UI, plus a new
  `Window("7ZIP4MAC Help", id: "help")` scene).
- Adapted `ContentUnavailableView` (macOS 14+) usages to this project's own
  `CompatUnavailableView`, keeping the Help window compatible with macOS 13.

## [1.4.4] — Security and stability fixes

### Fixed

- **Quick Look array bounds checking:** prevent out-of-bounds crash when
  `QLPreviewPanel` calls `previewItemAt(index:)` with a concurrent selection
  change that narrows the item list. Now returns `nil` safely if the index is
  out of bounds.
- **Drag staging sweep race condition:** increase the stale-folder age threshold
  from 1 hour to 24 hours. A short threshold caused drags to be interrupted and
  orphaned folders deleted on app restart if they were still in progress or
  buffering (Finder doesn't signal completion). 24 hours is safe for the
  intended use (cleanup of old staging data).
- **Archive path validation:** reject paths containing null bytes (`\0`). While
  7-Zip output should never produce them, malformed or corrupted archives could,
  and allowing them could cause unexpected behavior downstream.

## [1.4.3] — Toolbar customization, Benchmark Close button

### Added

- **Toolbar customization:** right-click the toolbar to open "Customize Toolbar…" and
  reorder/hide buttons; the layout is persisted per window. Symbol images are cached
  to avoid rebuilding them on every render (selection change, folder nav, extraction
  progress tick). Persisted from `NSToolbarDelegate`'s real add/remove notifications
  only, not on every state change — this prevents one window's stale order from
  stomping another window's fresh reorder when two windows are open simultaneously.
  Implemented via a hand-built `NSToolbar` bridge (in `SevenZip4MACToolbar.swift`)
  instead of SwiftUI's `.toolbar(id:)`, which crashes on macOS 13 when a second
  window opens. Ported from base commits `f237a5b` and `ab94c6e` (toolbar
  customization via AppKit, code-review fixes for multi-window safety + image
  caching).
- **Close button in Benchmark results:** after running a benchmark and seeing the
  results, a "Close" button now appears to the right of "Run Again", allowing you
  to close the Benchmark window without using the window chrome close button.
  Ported from base commit `badd750` (adapted to use `NSApp.keyWindow?.close()`
  instead of `dismissWindow(id:)`, which is macOS 14+ only).

## [1.4.2] — Quick Look toggle/refresh, GNU tar display fix

### Fixed

- **Quick Look now toggles like Finder's:** pressing Space or ⌘Y while the
  panel is already open now closes it, instead of only ever reopening it.
  Clicking a different row while the panel is open refreshes the preview in
  place (previously the preview only updated when explicitly reopened).
  Deselecting everything, or narrowing the selection down to only folders,
  now closes the panel automatically instead of leaving a stale preview on
  screen. Ported from base commit `4a81b2e` (the toggle/refresh logic only —
  see below for what wasn't ported).
- **GNU tar archives no longer hide their top-level contents.** GNU tar
  prefixes every path with `./` and lists the archive root as a bare `.`;
  left as-is, that `.` became the first path component everywhere, which the
  hidden-file filter (anything starting with `.`) then hid — wiping out the
  entire top level of the file list for any `.tar` made with GNU tar. Fixed
  in `SevenZipKit`'s listing parser, which is shared, dependency-free code —
  ported directly from base commit `b4d4835` with no adaptation needed.
  Covered by a new unit test.

### Not ported: toolbar customization (would have introduced a crash)

Base commit `4a81b2e` also added `.toolbar(id:)` / `CustomizableToolbarContent`
support (right-click the toolbar → "Customize Toolbar…", with the layout
remembered). This fork initially ported it too, but the base's very next
commit (`af58846`) reverted it after finding a reproducible AppKit crash
(`EXC_BREAKPOINT` inside `NSToolbar`'s `_insertNewItemWithItemIdentifier:`)
that fires whenever a **second window** is created while a customizable
toolbar identifier is in use — exactly the situation this fork already has
with its separate Benchmark window (Tools ▸ Benchmark). The port was pulled
before publishing, matching the base's own revert. Verified on real Intel
hardware: opening the Benchmark window while an archive is open no longer
carries this risk, since the toolbar was never made customizable here.

## [1.4.1] — Fix silent name-collision bug in in-archive Rename/Move/Copy

### Fixed

- Renaming, moving, or copying an entry within an archive to a path that
  already existed there was accepted silently: the 7-Zip CLI's `rn` doesn't
  check for this itself, so it created a second entry under the same
  name instead of erroring — data still on disk, but orphaned under a name
  nothing lists as available (whichever entry 7-Zip happens to read first
  "wins"). `copyEntry` had the same gap in the other direction: it silently
  overwrote the existing entry rather than confirming first. Both now check
  for the collision up front and show "An item named "…" already exists
  here." instead of touching anything. Verified on real Intel hardware.
- Ported from base commit `08a4bbd` (the duplicate-name-collision part only —
  that commit's cross-archive drag and Rename-on-conflict UI depend on
  multi-window support, which this fork doesn't have; see below).

### Architectural note: Why this fork doesn't have multi-window

Multi-window support, cross-archive drag-and-drop, and the Rename-on-conflict dialog (base commits `7c72505` and `08a4bbd`) are **intentionally not ported**. This fork deliberately uses a single `Window` (not `WindowGroup`) with one shared `ArchiveViewModel`.

**Reason:** macOS 13 (Ventura) has a well-documented bug where `WindowGroup(for: URL?.self)` silently breaks `.onOpenURL` routing when the app is already running and the user double-clicks a file in Finder to open a second archive. The URL event is dropped (the window doesn't open) or a duplicate scaffold window briefly appears and is torn down.

**Evidence:** Confirmed via Apple Developer Forums (threads 727369, 750916, 730232) — this is not hypothetical or a single reporter's issue, but a macOS 13-specific SwiftUI routing bug with no Apple-published fix. Every developer who hit this on Ventura was forced to abandon `.onOpenURL` and implement `NSApplicationDelegate.application(_:open:)` manually (which is what this fork does via `AppDelegate.onOpenFiles`).

**Why porting multi-window would be risky here:** Adopting `WindowGroup(for: URL?.self)` on macOS 13 would rebuild the architecture on top of known-broken machinery, with zero documented evidence that anyone has successfully used that exact pattern on Ventura while avoiding the bug. The benefit of multi-window is nullified if the bug manifests during Finder file-open.

**For users on macOS 14+:** The upstream [7ZIP4MAC](https://github.com/jensyleo/7ZIP4MAC) has multi-window and targets later macOS where this bug is absent or fixed. This fork (7ZIP4MAC-INTEL) is purpose-built for Intel Macs + older macOS — single-window, proven-stable architecture, documented workaround for a real Ventura bug.

See the project memory file `windowgroup_macos13_decision.md` for full research details.

## [1.4.0] — Sync with base version: add Quick Look documentation

### Added

- Documented Quick Look preview for local builds. The feature was already
  present in the code but undocumented: developers can now compile
  7ZIP4MAC-INTEL locally with Quick Look support by adding their Apple ID to
  Xcode and updating the build script. Public releases remain main-app-only
  (no Quick Look bundled).

### Updated

- README: clarified that multi-item drag-out works (both `v1.3.3` and the base
  v1.4.0 support this — v1.3.3 fixed it via the AppKit `EntryDragTrigger`
  overlay; the base already had it). Noted that double-clicking an entry
  that's already part of a selection must be done on a solo entry first.
- Synced documentation with upstream [7ZIP4MAC](https://github.com/jensyleo/7ZIP4MAC)
  base version; macOS 13-specific notes and Intel-specific differences
  preserved.

## [1.3.3] — Fix Finder drag-out on macOS 13 (single and multi-item)

### Fixed

- Drag-out to Finder was fundamentally broken on this fork's macOS 13 target
  even before the v1.3.0 multi-item feature — SwiftUI's `Button` + `.onDrag`
  gesture recognizers conflict on this OS version, with `Button`'s press
  gesture almost always winning, so the drag gesture never started (reported:
  "it won't let me drag to Finder like the Apple Silicon version").
  Replaced `Button`/`.onDrag` as the interaction surface for every row with a
  custom AppKit-level trigger (`EntryDragTrigger`): an `NSViewRepresentable`
  overlay that disambiguates click vs. drag in `mouseDown` by tracking pointer
  movement against a threshold, then either runs the existing single-click /
  double-click handling or starts a real `NSDraggingSession` backed by
  `NSFilePromiseProvider` (the same mechanism used for multi-item drag
  upstream on Apple Silicon). Verified on real Intel hardware: click,
  ⌘-click, ⇧-click, and double-click selection/activation all still work, and
  both single- and multi-item drag-out to Finder now work.

## [1.3.2] — Revert multi-item drag-out (broke all drag-out on macOS 13)

### Fixed

- The v1.3.0 multi-item drag-out feature (`MultiItemDragTrigger`, a custom
  AppKit `NSFilePromiseProvider` + manual mouse-tracking overlay) broke
  drag-out to Finder entirely on macOS 13 — not just multi-selection, a
  single-item drag no longer started at all. Reported directly: "it won't
  let me drag to Finder like the Apple Silicon version."
  Reverted `FileListView.swift`/`DragOut.swift` to the pre-1.3.0 single-item
  `.onDrag` implementation (byte-identical, diffed against the last known-good
  commit) and deleted `MultiItemDragTrigger.swift`. Multi-item drag-out is a
  known limitation again (documented in the README) rather than a broken
  feature — revisiting it needs a macOS-13-specific approach, verified live
  on real hardware rather than guessed at from a sandbox that can't reliably
  simulate AppKit drag gestures.

## [1.3.1] — Fix file associations not taking effect on real Finder double-click

### Fixed

- Associating a format in Settings ▸ File Types looked successful (no
  error), but double-clicking a file of that type in Finder kept opening
  the previous default app (e.g. Archive Utility silently decompressing a
  `.zip` in place, with no visible window). `NSWorkspace.setDefaultApplication`
  only updates LaunchServices' Editor/Shell role bindings, never the "All"
  role a real Finder double-click consults. Now also calls
  `LSSetDefaultRoleHandlerForContentType(_:.all:_:)`. Verified end-to-end
  with a real double-click in Finder, before and after. Applied to
  `restoreOriginals()` too, so uninstalling correctly hands back the "All"
  role.
- **Confirmed this is a macOS-version behavior gap, not a code difference
  between forks**: diffed `FileAssociationService.swift` directly against
  the upstream Apple Silicon
  [7ZIP4MAC](https://github.com/jensyleo/7ZIP4MAC) — byte-identical, only
  calls `NSWorkspace`, no `LSSetDefaultRoleHandlerForContentType` — and
  that fork does not exhibit this bug on its newer macOS deployment
  target. `NSWorkspace.setDefaultApplication` apparently propagates to
  LaunchServices' "All" role on newer macOS but not on macOS 13, this
  fork's target. The extra call is specific to this fork and should stay
  even if a future upstream diff doesn't have it.

## [1.3.0] — Real multi-item drag-out + ⌘A (Select All)

### Added

- `⌘A` now selects every entry in the current folder (wired via the same
  `NSEvent` local monitor pattern already used for Space/Return/Delete,
  since `Table` swallows key events before SwiftUI's `.onKeyPress` sees them).
- Dragging out several selected entries to Finder now delivers every one as
  a loose file, matching a single-entry drag — no wrapper folder. `Table`
  has no built-in way to bundle a multi-selection into one drag session
  (unlike `List`), so this is handled by a small AppKit layer
  (`MultiItemDragTrigger`, `NSFilePromiseProvider`) that only engages for
  rows already part of a multi-selection; single-entry drag is untouched.

### Known limitation

- Double-clicking an entry that's already part of a larger selection isn't
  a supported gesture — click it alone first, then double-click normally.

## [1.2.2] — Fix cold-launch file-open race (Intel-fork-specific)

### Fixed

- Opening a file from Finder while 7ZIP4MAC wasn't already running could
  silently fail to load it: AppKit's `application(_:open:)` delegate
  callback can fire before SwiftUI's `.onAppear` has wired up the handler,
  a race introduced when the main scene changed from `WindowGroup` to a
  single `Window` (v1.1.0's duplicate-window fix, since `Window` doesn't
  reliably route `.onOpenURL` on macOS 13). `AppDelegate` now buffers
  incoming URLs until a handler is set, then flushes them immediately.
  Verified with 5 consecutive cold launches (previously intermittent).

This fix has no counterpart in the upstream Apple Silicon
[7ZIP4MAC](https://github.com/jensyleo/7ZIP4MAC) — it doesn't use a single
`Window` scene, so this race doesn't exist there.

## [1.2.1] — Extraction completion dialog reports the overwrite policy

### Fixed

- The "Extraction Complete" dialog now always appears (even if the
  completion-dialog setting is off) whenever the overwrite policy isn't
  Overwrite, and its message states exactly what happened: which existing
  files were left untouched (Skip), or that the newly extracted file was
  renamed instead (Rename Extracted File). The underlying extraction was
  already correct; the dialog just never surfaced it.

### Documented

- README: overwrite policy, "Associate Recommended Files…" button,
  multi-file Quick Look, and a known limitation — dragging more than one
  selected entry to Finder only carries a single file (`SwiftUI.Table` has
  no built-in multi-item drag bundling, unlike `List`). Left for a future
  version.

## [1.2.0] — Overwrite policy + multi-file Quick Look

### Added

- Extraction overwrite policy is now configurable (Settings ▸ General):
  Overwrite, Skip, or Rename Extracted File.
- Quick Look (Space) now previews every selected file, not just the first,
  with the standard arrow-through-items navigation.
- README: added a Roadmap section (Sparkle auto-update, Spotlight indexing,
  Finder Sync extension — deferred, not active work).

## [1.1.0] — Initial Intel port

### Added

- Intel (x86_64) build of 7ZIP4MAC, forked from the Apple Silicon
  [7ZIP4MAC](https://github.com/jensyleo/7ZIP4MAC) project. `ARCHS`/`VALID_ARCHS`
  pinned to `x86_64` — this is not a universal binary.
- `CompatUnavailableView`, a macOS 13-compatible stand-in for SwiftUI's
  `ContentUnavailableView` (macOS 14+ only).
- Hand-rolled trailing inspector panel (`HStack` + `Divider`) replacing the
  macOS 14+ `.inspector(isPresented:content:)` modifier, including explicit
  window-resize logic so the panel actually gets room to render.
- Single-window app scene (`Window`, not `WindowGroup`): opening a file from
  Finder while the app is already running routes to the existing window
  instead of spawning a duplicate.
- `NSApplicationDelegate`-based file-open bridge (`application(_:open:)`),
  needed because a single `Window` scene doesn't reliably deliver
  `.onOpenURL` document-open events on macOS 13's SwiftUI runtime.
- Uninstaller now restores each associated file format to its original
  default handler (`AppSettings.originalHandlerPaths`,
  `FileAssociationService.restoreOriginals`) instead of leaving the
  assignment dangling on a deleted app.
- "Associate Recommended Files…" button and a one-time first-launch nudge to
  Settings ▸ File Types.

### Changed

- Deployment target: macOS 13.0 (down from the Apple Silicon fork's macOS 26).
- Swift language mode: 5.0 (down from Swift 6.0 / strict concurrency).
- `@Observable`-macro view models (`ArchiveViewModel`, `CompressionViewModel`,
  `BenchmarkViewModel`, `AppSettings`, `ProfileStore`, `RecentsStore`) ported
  to `ObservableObject` + `@Published`, matching macOS 13's SwiftUI runtime.
- App entry point's top-level state containers switched to `@StateObject`
  (were incorrectly `@State`, which doesn't subscribe to `objectWillChange`).
- Test suite ported from Swift Testing to XCTest for broader toolchain
  compatibility.

### Fixed

- Inspector panel not rendering: the window never grew to accommodate it,
  so it was silently clipped instead of appearing.
- File-type associations not actually registering with LaunchServices:
  toggles in Settings ▸ File Types showed "on" by default, which was
  mistaken for "already associated," even though nothing had been submitted
  to `NSWorkspace.setDefaultApplication` yet.
