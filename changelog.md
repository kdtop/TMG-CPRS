# CPRSChart Changelog

Dated status updates, milestones, compile history, and local checkpoints belong here. Keep [HANDOFF.md](HANDOFF.md) focused on current context and standing instructions. Add new dated entries at the top. See [changelog_older.md](changelog_older.md) for the original handoff notes through August 2026.

Build version: 12/29/2026

## 2026-12-31 — Keep chart tab colors consistent and highlight the tab under the pointer

- Moved Data to the third position, after Dashboard and Cover Sheet. Each tab now has a fixed color identified by its page, so changing the tab order or pane does not shift colors. The custom tab-color controls are hidden in Other Parameters.
- Hovering over an inactive tab brightens it to its full color; the selected tab remains bold. The fixed palette was seen in CPRS; the hover change still needs a Delphi build and runtime check.

## 2026-12-31 — Keep patient selection visible and hide the in-depth lookup controls

- Hid the Specific In-Depth Lookup radio group and prevented startup code from showing it again. Restored the patient-selection form and panel visibility settings after an accidental designer change.
- The user confirmed that patient selection works after rebuilding.

Build version: 12/24/2026

## 2026-12-30 — Link Topics reversibly and show combined topic histories

- Added patient-specific MERGED INTO links with chain resolution, cycle rejection, and CPRS link and unlink actions. The user compiled TMGTOPIC with ZLINK and reports that the feature appears to work in CPRS.
- LIST groups linked topics under the terminal destination. GET1 combines dated entries while returning each entry’s owning topic and entry IEN, so same-date entries remain independently addressable.
- Added an individual-topic view, source-specific table removal, and curated text display for linked topics. Destructive merge remains available for unlinked topics and is guarded when links are involved.
- The Delphi build and detailed edge-case verification remain pending.


## 2026-12-27 — Sort lab results by column

- In the Labs grid, click a sortable column header to cycle through ascending, descending, and the original lab order. An up or down triangle marks the active sort and clears when the original order returns.
- Numeric results sort by value. Each row retains its test identity for graphing, and opening a different collection starts in the original order.
- The user confirmed the sorting behavior in CPRS.

## 2026-12-27 — Show access times for patients opened from alerts

- In the patient selection dialog, the Date/Time list uses the earliest recorded interaction for each patient and day, including chart opens from alerts.
- The server now reads timestamps from the detailed RPC audit. Older entries whose audit detail is unavailable still show the date alone.
- The user confirmed that opening a chart from an alert now produces a time in the Date/Time list.

## 2026-12-27 — Open the linked imaging study from an alert and select one study at a time

- Double-clicking an imaging alert selects only the linked study and scrolls it into view, even when it is far down the list.
- The Imaging tab displays one study at a time. Selecting another study replaces the previous selection, and Select All From Table is unavailable.
- The user confirmed the Imaging changes in CPRS.

Build version: 12/16/2026

## 2026-12-23 — Edit shared history lists from Notes and the Data tab

- Shared table data supports plain lines without keys and repeated names with different values. Batch saves give new entries one timestamp, and the current section lists show all named values tied at the latest timestamp.
- The Data tab renders keyless entries across both columns. List view starts with a 25/75 key-to-value split, and dragging the divider resizes all section tables on the page. The user confirmed the resize works in CPRS.
- Table edits identify the original FileMan value by its IENS. Corrections keep the active row at the same IENS and mark the original text as deleted in value subfile 22730.511. The user confirmed the deleted history in FileMan.
- When the only enabled table item is a section wildcard, the note table editor can save changed keyless rows and named rows. The user confirmed that corrections propagate both from Surgeries in the open note to the Data tab and from the Data tab back to the open note.
- All wildcard table sections display named labels in title case and show keyless lines as plain text. The Family Hx and Surgeries imports use the original numbered table rows to retain repeated names and bare lines. The importer accepts two-character keys and replaces carets with percent signs before filing.

## 2026-12-22 — Highlight Meds rows, focus Patient Task, and hide recurring RPC calls

- Clicking a row in the read-only Meds list highlights that medication in yellow. Selecting another row moves the highlight. Enter and Space also select a focused row.
- **Tools → Quick Notes → Patient Task** gives the note editor keyboard focus after the window opens and the note is ready.
- New Provider Team tables display role labels in title case, such as Gen Surgery. CPRS matches labels without regard to case, and the server continues to use the stored keys for lookup and signed-note filing.
- Right-click an RPC in the Broker Calls viewer's Time, Name, or Tree view and choose **Hide RPC** to hide every call with that name, including new calls. Uncheck **Hiding** to show the calls again. The viewer keeps the choices while its window is open.
- The Broker Calls viewer skips rebuilding the left pane when the visible calls are unchanged and restores the browsing position when possible after a rebuild.
- The Delphi build and live CPRS checks are pending. The Provider Team rendering change requires compiling the server routine `TMGTIUO8` before testing.

## 2026-12-21 — Review, compare, and edit medication lists from the Meds tab

- Added Meds between Orders and Rx History. With no note open for editing, Meds shows a read-only Medication list using the Cover Sheet's configured medication RPC. Clicking an active medication on the Cover Sheet opens Meds.
- While editing an HTML note, Meds shows the draft's Medications and Final Medications tables with Edit links. Grid cards are wider and scroll horizontally when a medication line is too long. Medication rows use tighter spacing.
- Template insertion retries conversion of Medications and Final Medications after pasting into the note editor. The user confirmed both tables now convert on template drop.
- Edits to the initial list update matching entries in linked tables and Final Medications. Final-list edits affect the final table. Edits from a linked table prompt for the destination with a visible selection and an OK button that enables after a choice. The user confirmed the dialog works. Medication edits stay in the draft and use the existing post-signature filing path.
- Deleting from the initial list removes one matching copy per deletion in each linked table and in Final Medications. Final-list deletions use the full former row, including any automatic-add date. The user's retest of a batch with both tagged and untagged rows is pending.
- Clicking a medication row highlights its full-text match in the other table even when the lists are out of alignment. Identical duplicates pair in order. The user confirmed the corrected matching at runtime.
- The server's TABLE LINK REPORT reads the MEDS cross-reference and returns medication link metadata for CPRS. The user confirmed TMGDAT02 compiled.

## 2026-12-20 — Add shared table data editing and persistent Grid/List views

- **Storage.** File 22730.5, **TMG PATIENT DISCRETE TABLE DATA**, holds each patient's keys, section pointers, and value history. RPC writes use the patient DFN as the record IEN. A key is up to 80 characters and points to an allowed section in file 22730.6. Each history entry has an effective date/time, a value of up to 160 characters, and a source in NEW PERSON (#200) or TIU DOCUMENT (#8925). Direct edits use the current time and default to the calling user. TIU entries use the document's reference date and IEN.
- **Server commands.** `DATACMD^TMGDAT02` implements `LIST`, `GET`, `SET`, `ENSURE`, `RENAME KEY`, `RENAME SECTION`, `DELETE`, `DELETE PER DOCUMENT`, `TABLE LINK REPORT`, and `MULTI`. `ENSURE:SOURCE^KEY[@SECTION]^VALUE` avoids adding history when the current shared value already matches. New key names are stored in uppercase, and lookup supports existing mixed-case keys. Value text retains its case. Document-specific deletion uses the `AD` source index and preserves other history.
- **Key aliases.** Key lookup uses **TMG TABLE KEY TAXONOMY** (file 22730.7). A parent record's **KEY NAME** is canonical and its **ALIAS NAMES** multiple supplies alternate names. Alias lookup preserves optional section qualification and is case-insensitive. Specialty forms ending in `-LOGIST` also try the corresponding `-LOGY` key automatically, so individual aliases are not needed for that pattern.
- **Rendering.** Field 13, **DISPLAY TEXT ITEMS**, in table line item subfile 22708.01 permits 160 characters. `{DISCRETE:KEY}` and `{DISCRETE:KEY@SECTION}` render as `Item Print Name -> Value`. The display name may differ from the stored key. An unqualified key must resolve uniquely for the patient, and the section qualifier can distinguish same-named keys. The renderer honors the as-of date and **DISPLAY EMPTY VALUES**. The server recognizes the arrow when reading saved table text.
- **History lookup.** Direct entries and entries from completed or amended notes are visible as shared values. `GET` additionally allows a caller's own unsigned note values. The compiled routine walks the existing `B` date index backward, checking higher entry IENs first when timestamps tie. The live path was checked during the note and table editing workflow.
- **Import and signed-note fallback.** The initial Provider Team and Studies import populated file 22730.5. After signing, `TABLDATA^TMGTIUT5` extracts table rows and calls the discrete write-back in `TMGDAT02`. The fallback uses the last matching table in note order when tables supply different values, skips blank rows, and uses `ENSURE` to avoid duplicating a value already filed. Editing and signing the Atrial Fibrillation `CARDIO ->` row was confirmed to make the new value appear when the table was inserted into a new note. `TEMP^TMGDAT02` provides the test fixtures for TABLE,CAD.
- **RPC registration and Delphi wrappers.** REMOTE PROCEDURE entry 3390 registers `TMG CPRS TABLE DATA CMD` for `DATACMD^TMGDAT02` with an array return type. Its ordered inputs are `TMGDFN`, `TMGDUZ`, `PARAMS`, optional `DATA` (list), and optional `TMGDT` (FileMan as-of date). `CPRS-Chart/rTableData.pas` provides the table data, save, discrete-link metadata, and linked-row update calls. Discrete link metadata is loaded on patient change or refresh and retained for the rest of that patient's session.
- **Table link index and report.** FileMan INDEX entry 995 defines the whole-file MUMPS cross-reference `ATBLCMD` on **DISPLAY TEXT ITEMS** (field 13 of subfile 22708.01). It stores each parsed uppercase command at `^TMG(22708,"ATBLCMD",CMD,tableIEN,itemIEN)`. The live backfill was verified. `TABLE LINK REPORT` walks the `DISCRETE` branch and returns `1^OK` followed by one `TABLE IEN^TABLE NAME^DISPLAY KEY^KEY[@SECTION]` row per linkage. The display key is **ITEM PRINT NAME**. The user compiled and confirmed the direct-mode reply `26^Atrial Fibrillation^CARDIO^CARDIOLOGY`.
- **Data tab.** `fTableData` shows a table for each configured section, with stable section colors, edit links, and optional empty sections. Section edits use the Topics table editor, parse `key:value` rows, and save only changed values through the shared data RPC. The **Grid** and **List** buttons select side-by-side cards or one full-width section per row; the choice persists through `uTMGOptions`. The user confirmed both display modes work.
- **Note editing and propagation.** Viewing a note retains tagged text tables. Entering note edit mode converts eligible tables to HTML and records their identities and source text; saving, including autosave, converts them back to tagged text. Non-table templates are excluded by the table parser. Editing a discrete row in a note saves the shared value immediately and updates matching table rows in that note while excluding the source instance. Push skips tables removed from the note and refreshes note table metadata after deletion. The user confirmed edits across three linked tables synchronized correctly.
- **Formatting preservation.** HTML table conversion removes leading spaces from displayed rows and retains indentation metadata for conversion back to text. Changed rows pushed between tables remain unindented in the formatted editor, avoiding inconsistent spacing during updates.

## 2026-12-20 — Add wildcard Provider Team links and navigate to formatted tables from the Note TOC

- **Wildcard Provider Team integration.** Added `{DISCRETE:*@SECTION}` rendering, wildcard link metadata, in-note row matching, and post-signature arrow-row collection. The Provider Team table (file 22708, IEN 15) now has an active `{DISCRETE:*@PROVIDER_TEAM}` item. Its prior `MISC` / `{PRIOR:!MISC!}` item remains in the table as a disabled row. The user compiled CPRS, created a note, and confirmed the Provider Team table works. A local post-signature parser fixture mapped `Gen Surgery -> Dr. Swift` to `GEN SURGERY@PROVIDER_TEAM`. The user confirmed the signed-note round trip for the wildcard table is complete.
- Updated Note TOC link handling to match decoded navigation URLs, scroll to formatted table wrappers by heading, and fall back to the original bracketed table marker for non-HTML notes. The user reports the table navigation works.

## 2026-12-17 — Skip empty consult prompts and open the next unsigned note after cosigning

- During individual and batch signing, **Link Note To Consult** opens only when the patient has a selectable pending consult. The Notes context menu still opens **Link To Consult** and offers **Show All Consults**.
- After a successful cosignature in Notes, CPRS expands **All other users’ unsigned notes** and opens the first selectable note in the refreshed tree. If no notes remain in that group, CPRS keeps the signed note selected when it is still in the current view.
- Both changes passed source review and whitespace checks. The Windows Delphi build and runtime checks are pending.

## 2026-12-16 — Show changelog details, tidy the chart banner, and put Rx History dates first

- Made the **Help → View Change Log** browser resize with its dialog and anchored **Close** to the bottom right. The server report sorts entries newest first across builds, highlights the entry date, and displays the build version beside it. **Show details** expands the daily bullets in place.
- Added the `TMGCHNG1` importer for FileMan 22760. Sessions on the same date share a description and DETAILS field. Reimporting under the same version updates changed entries and skips identical ones. The wrapper reads the Win32 Debug version from the Delphi project, and `HANDOFF.md` documents the Markdown format and import workflow.
- Rewrote changelog headings to describe the changes, retained older milestones as dated summaries, and archived the original handoff history and Wine investigation in separate files.
- Aligned the upcoming appointment and follow-up report with its dialog so the left edge is visible. Removed the obsolete **Schedule report coming soon** popup from the adjacent banner area.
- Put zero-padded date ranges before medication text in **Rx History → By Name**, using the format `08/19/2013 - 08/19/2014: ...`.
- Hid the Problems tab by commenting out its creation line. The existing form remains available for future restoration, and the Notes drawer's problem-editing commands are disabled while the form is absent.
- Traced **Orders → Write Orders** to the VistA `ORWOR WRITE ORDERS LIST` parameter. The user removed unused shortcuts through parameter editing. The underlying order dialogs remain in file 101.41.
- The user reviewed the changelog report in CPRS. The banner, Rx History, and Problems tab changes still need a Windows Delphi build and runtime check.

Build version: 12/15/2026

## 2026-12-15 — Open dot-phrase results inline, manage Topic diagnosis links, and zoom snapshots

- Dot-phrase searches in HTML notes now open a borderless edit box over the typed prefix. A scrollable list directly below it shows up to five matches at a time. Enter or a click inserts the selected template, and Escape preserves the typed text. The user confirmed the inline picker works. The regular search dialog and the inline picker share the search and insertion code in `uTemplateSearch`.
- Opening **Link Topic Name to ICD Code** alphabetizes its display rows while preserving the shared section order. The user confirmed that the Encounter diagnosis categories still show the correct codes after canceling the linker.
- **Add Diagnosis to Section** in the linker opens the existing diagnosis lookup and adds the selected code to the current section. The section refreshes in place, and linking the code to the topic remains a separate action.
- **Unlink** enables as soon as exactly one checked topic has a linked ICD code. Right-clicking opens the topic link menu while preserving the checkbox state. The user confirmed the fix at runtime.
- Snapshot tabs have the document viewer's three zoom buttons at the left of the bottom panel, ordered **Zoom Out**, **View Normal Size**, and **Zoom In**. Zoom is stored per snapshot. The snapshot zoom controls and the linker's Add Diagnosis button still need a confirmed Windows runtime check.

## 2026-12-15 — Limit foreground encounter saves and report timeouts during Reminder Finish

- Traced the intermittent Reminder Finish hang to the CPRS UI thread waiting in Winsock `recv` for `ORWPCE SAVE`. The captured call used the existing 300-second limit. Replaying the captured parameters through `SAVE^ORWPCE` on VistA completed normally. The user reproduced the hang intermittently outside the IDE the next day. The underlying cause of the missing or delayed reply remains open.
- Foreground `ORWPCE SAVE` now opts into a five-second Broker deadline for the entire reply after the request is sent. Winsock `select` enforces that deadline on the calling thread. These calls send once. A receive timeout raises a recoverable exception and keeps the connection open. The next RPC uses the existing buffer flush, and a reply arriving after that flush can still interfere with the next call.
- The shared Broker reader now collects the full length-prefixed security and application segments, including when TCP splits a segment across reads. Ordinary RPCs retain their existing timeout settings. Added source comments for the timeout and the older byte-oriented `Wire*Pack` helpers.
- Reminder Finish now displays exceptions from the current encounter's PCE save and continues through the rest of the normal Finish path. The user revised the dialog wording. Timeout details identify `ORWPCE SAVE`, the Broker operation, and the Winsock error code and mnemonic. VistA may still complete a save after the client timeout. The Delphi build, live timeout, dialog close, and subsequent RPC still need verification.

## 2026-12-14 — Convert and edit Notes tables, improve Topics push, and streamline alert transitions

- Added manual **Convert tables text->html** and **Convert tables html->text** commands in the formatted Notes editor. Formatted tables have read-only wrappers and Topics-style styling. The reverse command rebuilds tagged text from the visible title and rows. Removing the original Base64 backup attribute eliminated the reported Broker packing error. The user confirmed the revised round trip and reported no further packing error during the test.
- The converter accepts the legacy crossed bold and font tags used for medication highlights, preserves the highlight in the formatted view, and reports the reason for any skipped table. Added spacing below formatted tables and **Edit** and **Delete** links. Edit reuses the Topics table dialog, and Delete removes the selected table from the draft after confirmation. The links and spacing still need a Windows runtime check.
- Topics push now joins dated entries to the composite on the same line while preserving internal paragraph breaks. The table builder skips printed headers supplied as leading VistA rows before writing the note's table header. Synthetic checks covered a mixed set of tables with and without supplied headers. The Delphi build and live push still need verification.
- Moved the patient stopwatch takeover notice to the status bar. The modal notice could suppress the messaging heartbeat until a note-release request expired. The two-session retest is pending.
- Applied the existing patient-loading panel when an alert opens the first chart. The user separately observed a dashboard flash with a chart already open. The debugger showed the transition was called with the dashboard flag off, and a full Delphi rebuild cleared the visible symptom. The cause of the earlier behavior remains undetermined.

## 2026-12-13 — Restore right-click Copy and Paste in the formatted Notes editor

- Restored right-click **Copy** and **Paste** in the formatted Notes editor. Copy uses the current selection. Paste inserts at the caret or replaces the selection and marks the note as modified. The user confirmed both menu commands work.

## 2026-12-11 — Preserve the window width when opening a second pane and fix the splash build

- Opening the right pane sizes it before loading Orders and preserves the main window's width. The user confirmed that opening the pane no longer widens the application.
- Removed the splash preview's click-handler reference to the deleted label. The user confirmed the Windows Delphi build succeeds.

## 2026-12-08 — Open vitals entry directly and skip the dashboard when switching patients from alerts

- Kept the no-patient dashboard refresh timer off during patient switches. The user confirmed that opening an alert for another patient goes directly to the alert without showing the dashboard. **File → Close Patient** continues to show the dashboard.
- Added **Action → Enter Vital Signs** across chart tabs. CPRS prompts for a visit when needed and opens the Vitals Lite entry dialog directly. The user confirmed it works.
- Closing the entry dialog refreshes only the Cover Sheet vitals list. A pending background response cannot overwrite the refreshed values. The user confirmed the refresh works.
- Fixed **V** as the accelerator for **Enter Vital Signs** across tabs. Moved **Verify** to **Y** in Problems and Orders. The user confirmed the new accelerator works.
- The user resolved a stale desktop shortcut icon in a Windows Server session by pointing the shortcut to a fresh local copy of `NewCPRSNotepad.ico`. The rebuilt executable already contained all ten icon sizes.

## 2026-12-07 — Refresh the Notes tree after Quick Notes saves and add a splash preview and new icon

- Saving an Alt+S Patient Task or another Quick Notes entry updates the existing Notes tree. Signed notes appear under **All signed notes** when that view is active. Notes saved without a signature appear under **All unsigned notes**. The update uses the current grouping and sort order and leaves the note being edited selected.
- Added **Show Splash screen** beside **OK** in **Help → About CPRS**. Clicking the preview or pressing Escape returns to the About dialog.
- Added the executable file version and TMG customization version to the main window title. The Win32 Debug build now uses `2026/12/07` as its file description.
- Set `NewCPRSNotepad.ico` as the Win32 and Win64 application icon. The icon contains ten 32-bit sizes from 16×16 to 256×256 and preserves transparency. The user confirmed the result looked good.

## 2026-12-06 — Open templates from dot phrases and improve keyboard navigation in HTML notes

- In the Notes tab and standalone HTML note editor, a period followed by a letter opens the picker on Templates. The first letter seeds the search field, and subsequent keystrokes continue there. Accepting a template replaces the period and first letter with the template text. Cancelling the picker preserves the typed prefix. The user confirmed the dot-phrase workflow.
- Entering document edit mode starts a deferred fetch for the initial template list. The picker and the foreground RPC use the same per-user cache. Template edits invalidate it, and the foreground RPC serves the picker if the prefetch is still pending or failed.
- Tab and Down Arrow now take the picker from the search field to the results. The user confirmed keyboard selection works. Searching and accepting results use the existing drawer trees without opening the panels. The user confirmed Ctrl+/ opens without opening a drawer.
- Plain Tab in editable HTML note text inserts five nonbreaking spaces at the caret. The wrapper handles VCL's `CN_KEYDOWN` before form navigation moves focus. The user confirmed the editor behavior after the Delphi build.
- Ctrl+/ is handled before normal character translation. The click still occurred through the physical Mac keyboard in Firefox and Guacamole, but the Guacamole on-screen keyboard opened the same picker silently. The user deferred further sound investigation until testing at work.
- Discussed a compact borderless dot-phrase picker anchored to the caret. Implementation is deferred. Updated the splash caption to Delphi12 CPRS v0.17.

## 2026-12-06 — Prefetch reminder prompts and reduce redraw flicker

- Added `Async_tCallV` and `Async_sCallV` for VistA deferred RPCs. A shared VCL timer polls submitted handles, fetches completed replies, and clears server-side results. List callbacks receive a private result buffer that is valid for the duration of the callback. The default poll interval is 500 ms.
- Enabled reminder prompt prefetch at 100 ms. It queues selectable checkboxes one level ahead and starts on newly available children as their parent expands. Foreground and deferred requests share a cache marker to avoid duplicate entries. The user confirmed the EKG response matched the synchronous rows and rendered without a second prompt RPC, and confirmed that the Influenza prefetch worked after enabling the test flag.
- Centralized `ORWU DT ['NOW']` in a broker clock helper. It samples the server once, advances the sample locally, and refreshes after a reconnect or detected desktop clock jump. The user reported normal operation during testing.
- Changed the Notes reminder drawer to update the selected reminder's bold state in place when its checkbox changes. Removed the automatic wait cursor from routine calls in both ORNet and the socket broker. The user reported less flicker and a steadier cursor.

## 2026-12-05 — Recover saved Topics entries for new notes and create snapshot and messenger forms on demand

- Push to New Note now offers saved topic entries dated today, even after restarting CPRS. Recovered entries start unchecked. Sync to Current Note continues to use the active note date.
- Topics trims leading and trailing blank table rows before saving and ignores those rows in previously saved tables when loading or pushing them. A blank line between data rows still stops the push and reports its line number. The updated table and saved-entry paths still need Windows runtime verification.
- Removed startup creation of the snapshot tab and messenger dialog. Both already create instances on demand. The messenger now frees its dialog even if loading the recipient list fails.
- The user reported access violations when switching CPRS styles. Startup style calls were temporarily commented out to inspect the native appearance. The darker patient information panel was traced to the follow-up status color, which the user confirmed explained the test patient’s appearance.

## 2026-12-05 — Fix reminder dates, preserve Notes tree width, and reduce tab flicker

- Fixed partial reminder dates in note text by replacing the UTF-8 en dash with an ASCII hyphen for both year-only and month-and-year dates.
- Lightened the reminder dialog background to `clWhiteSmoke` and made its owner-drawn checkboxes fill their full client area with their background color. The user confirmed the checkbox background fix.
- Preserved the Notes tree width by removing the editor resize handler's assignment to the tree pane width. The user confirmed the width now survives a restart. Added a Sign Note button to the edit toolbar, moved Delete Note to the far left, and narrowed the font-name dropdown from 145 to 109 pixels.
- Replaced the splash JPEG with a transparent PNG embedded in the form so the panel background shows through. The user confirmed the splash displays as intended. Updated the splash version to Delphi12 CPRS v0.15.
- Batched redraws during page switches. Labs now loads its default report once on normal first display and queues redraws during report layout changes. The user reported less flicker. The native Most Recent grid now skips the unnecessary blank-page navigation when leaving an HTML report. Retest that transition and measure VistA round trips if the remaining delay persists.
- Reviewed complex reminder-dialog startup and redraw. Further performance work is deferred. The review identified serial TIU calls, repeated scans of dialog records, and full control rebuilds after checkbox or width changes.

## 2026-12-04 — Display RTF and plain text from both Billable Items report buttons

- Routed both Billable Items report buttons through a shared loader that displays RTF in the rich-edit control and accepts plain-text replies.

## 2026-12-01 — Fix the Template Editor crash when loading reminder dialogs

- Added `inherited Create` to `TORStrings.Create` so Delphi initializes `FDefaultEncoding`. The missing initialization caused `QuickCopy` to call `Encoding.GetString` with a nil encoding when loading reminder dialogs into the combo box.
- The user confirmed in the Windows Delphi debugger that `FDefaultEncoding` was initialized and the original `QuickCopy` path completed without an access violation. The reminder-dialog loader now uses `FastAssign` for the sorted and formatted list.
- Routed four Health Summary lookup routines directly through `tCallV`. Two subitem lookups now use `FastAssign` after applying mixed case, and the ad hoc component picker uses `FastAssign` to populate its combo box.
- Updated the splash screen version to Delphi12 CPRS v0.13.

## 2026-11-30 — Request a locked note from another CPRS session

- Notes offers to request takeover when either the edit authorization check or the document lock attempt reports that another session holds the lock.
- The requesting session broadcasts `NEED NOTE ACCESS` for 30 seconds and polls for a matching `RELEASED NOTE` reply in a progress dialog with a 45-second wait. CPRS rechecks edit permission and acquires the standard VistA lock before opening the editor.
- The user confirmed end-to-end takeover across two desktops using Kevin's and Dee's CPRS sessions after a successful Delphi build.

## 2026-11-29 — Send CPRS messages on a dedicated timer and save and release notes remotely

- Added a dedicated 15-second messaging heartbeat, guarded RPC wrapper, and message dispatcher. The heartbeat skips busy broker ticks independently of the schedule timer.
- Added direct and broadcast note-closure requests with a five-second countdown. CPRS matches the patient and note in edit mode and replies to the requester after saving and unlocking.
- Added the VistA `TMGMSG02` message board and `TEST^TMGMSG02` note-request option. Test broadcasts expire after 30 seconds and are delivered once per client ID.
- The user confirmed that a plain message appeared once and that direct and broadcast note closure worked from the server test.

## 2026-11-29 — Route ORNet calls through a shared guard against nested Broker requests

- Routed `CallV`, `sCallV`, and both `tCallV` overloads through `RunRPC` for shared parameter setup and execution. Preserved shared and direct reply behavior and restore the cursor when a call raises.
- `RunRPC` holds the broker busy flag before parameter and context setup and releases it after result capture and cleanup. A nested call raises a broker error before it changes the active request. The prepared-call entry points share the same `BeginBrokerCall` and `EndBrokerCall` guard.
- Remaining direct Broker integrations are tracked in [rpc-refactor-remaining.md](rpc-refactor-remaining.md). Static checks passed. A Windows Delphi build and runtime verification of the guard are pending.

## 2026-11-29 — Remove the unused Anticoagulation form broker

- Removed the disconnected broker component and retired standalone connection block from the Anticoagulator form. The form continues to run in the CPRS session.

## 2026-11-29 — Use Delphi's PNG support for Notes, Mailbox, image uploads, and print animation

- Switched the Notes, Mailbox, image upload, and print animation units to `Vcl.Imaging.pngimage`. Mailbox rotation now uses `TPngImage`. Removed the legacy PNG unit and debugger search paths from the Delphi 12 CPRS project and cleared the legacy PNG DCUs from the shared output directory. The user confirmed the Windows build succeeded. Runtime checks are pending.

## 2026-11-29 — Consolidate CPRS Vitals sources and remove retired standalone integrations

- Moved the Vitals units and form resources used by CPRS into the root of `TMG_Extra/tmg-vitals` and updated the Delphi project paths. Deleted the unused source and resources along with the nine old subfolders after verifying the flat layout.
- Removed unreferenced RPC, standalone entry, sign-on, and version helpers, the retired ROR Broker code, and conditional branches for the old DLL and monitor hosts. Retained the forms, resources, and event handlers used by CPRS.
- Removed the CASMED serial integration, its entry-form controls and shortcut, and the old CASMED build branches.
- Removed the Vitals About dialog checksum display and its CRC32 unit.
- Removed the Vitals About dialog, its menu item, and its unused imports.
- Removed Vitals executable version metadata reads and the optional build comment in the entry window title.
- Renamed the Vitals RPC error dialog unit and form from `fROR_PCall` to `fGMV_RPCError`.
- Renamed the Vitals date helper unit from `mGMV_MDateTime` to `uGMV_MDateTime`.
- Renamed the Vitals date and time form unit from `frmGMV_DateTime` to `fGMV_DateTime`.
- Removed five unused Vitals DLL entry-point types from `uVitals.pas`.
- Removed the unused Vitals DLL loader and shutdown code. The frame still checks and closes the Mental Health DLL.
- The Windows Delphi 12 Debug Win32 build succeeded. Addressed its three warnings by initializing the RPC log timer and matching the types in both tab-side comparisons. Rebuild and embedded Vitals runtime checks are pending.

## 2026-11-29 — Route embedded Vitals through ORNet and open both forms directly

- Routed embedded Vitals RPCs and hospital-location paging through ORNet. The viewer and encounter form now open the embedded dialogs directly. Removed the Broker bridge from the CPRS project.
- Replaced the Vitals argument adapter with direct ORNet calls and native open-array arguments. The list callers and row and text helpers retain their silent-call and reply handling. Static argument comparison passed.
- Preserved the Vitals parameter encoding and reply handling, including silent calls, empty replies, and save errors. The consolidated Vitals build succeeded. Embedded Vitals runtime checks are pending.

## 2026-11-28 — Integrate the Vitals adapter with shared ORNet Broker calls

- Moved vitals engine replies into local lists while preserving the injected Broker, parameter types, one-based multi-value keys, and RPC error modes. Location paging preserves literal search input. Encounter vitals initializes the bridge before reading its settings and frees the latest-vitals list after rendering.
- Converted Anticoagulation service-connected disabilities to an ORNet destination. Removed shared-result handling from the cover-sheet poll and the placeholder Windows-message RPC handler. Routed the PIV user name and date and time connection check through ORNet accessors. COM automation now snapshots and restores the previous RPC name and parameters as well as its existing saved flags and reply.
- Reviewed and retained the Broker interfaces required by the Vitals and Mental Health DLLs, CCOW, Event Capture, and the form-owned Anticoagulation component.
- Static checks passed for 65 engine RPC argument lists, reply ownership, transport error rows, callers, and whitespace. The user confirmed that the Windows Delphi build compiled successfully. Runtime checks are pending.

## 2026-11-28 — Route Vitals grid, date-range, and detail reports through ORNet

- Converted both CPRS vitals RPCs to ORNet destination lists. Date-range refresh fills the existing grid and chart list directly. The selected-day and selected-vital reports use a local result list.
- Static checks passed for RPC arguments, caller signatures, reply ownership, and whitespace. The user confirmed that the Windows Delphi build compiled successfully. Runtime checks are pending.

## 2026-11-28 — Route Web tab and options lookups through ORNet

- Converted the URL lookup and server INI calls to ORNet. Both availability checks retain their cached results and the URL list is filled directly in the caller's list. The frame's URL lookup remains disabled.
- Server INI calls retain literal arguments, the local INI fallback, and the supplied default for an empty read reply.
- Static checks passed for RPC arguments, result handling, callers, encodings, and whitespace. A fresh Windows Delphi build and runtime checks are pending.

## 2026-11-28 — Send CPRS Messenger requests through ORNet

- Converted the demo, network client, and single-note send routines to ORNet. All three preserve zero-based message subscripts. The demo still sends three arguments, and the client and single-note paths retain the note flag and patient DFN.
- The demo and network client return the first status row, or an empty string for an empty reply. Single-note Save and Send continues without using the status.
- Static checks passed for RPC arguments, caller signatures, direct Broker access, and whitespace. A fresh Windows Delphi build and runtime checks are pending.

## 2026-11-28 — Route image uploads and scanned-note verification through ORNet

- Converted six RPCs in `fUploadImages.pas` to use scalar replies through ORNet. The image metadata keeps its quoted keys and padded long-description subscripts. Verification keeps document IENs as sparse list keys with empty values.
- Preserved the upload sequence through metadata creation, full-size transfer, TIU linking, and thumbnail transfer, and the scan sequence through TIU text save, autosign, and verification. Empty or invalid blank-note replies take the existing failure path and stay out of the verification list.
- Static checks passed for RPC arguments, operation order, reply ownership, and whitespace. A fresh Windows Delphi build and runtime checks are pending.

## 2026-11-28 — Use independent RPC results for patient photos, image lists, and barcodes

- Converted seven RPCs across `fImagePatientPhotoID.pas`, `fImages.pas`, and `uImages.pas` to use caller-owned replies. Note images, addendums, and long descriptions use separate lists during nested calls. Media HTML keeps its one-based request and local fallback.
- Barcode decoding retains zero-based 512-byte Base64 chunks. Encoding keeps the quoted image-type key and reads its status and Base64 rows from the local reply list.
- Static checks passed for RPC arguments, reply ownership, callers, and whitespace. A fresh Windows Delphi build and runtime checks are pending.

## 2026-11-28 — Use independent RPC results for lab entry, prior diagnoses, and PDF uploads

- Converted eight RPCs in `fLabEntry.pas`, `fODTMG1.pas`, and `fLabs.pas` to consume caller-owned replies. The lab picker and panel lists keep their existing row layouts, and lab posting keeps the FileMan error dialog and field-help lookup.
- Lab posting and PDF upload retain zero-based list subscripts. PDF upload keeps 512-byte Base64 chunks and the original argument order. Cancelling the picker exits before file I/O, and the retry loop now catches failures to open the file.
- Static checks passed for RPC names and arguments, result ownership, callers, and whitespace. A fresh Windows Delphi build and runtime checks are pending.

## 2026-11-28 — Route patient document searches and FileMan queries through ORNet

- Converted 18 call sites across the five search units to use the ORNet wrappers, with request helpers in `rTMGRPCs.pas`. The search RPC retains its quoted request key and command field order, including the empty maximum-count field in the FileMan pickers.
- Picker callbacks and record previews consume their own reply lists. Paging retains inline server status rows for errors and no matches, and empty replies no longer cause an out-of-range read in the converted paths.
- Static checks passed for RPC commands, result ownership, updated callers, and whitespace. The user confirmed that the Windows Delphi build compiled successfully with this batch. Runtime smoke tests are pending.

## 2026-11-28 — Use independent RPC results for orders, signing, billing, and e-prescribing

- Converted 21 RPC call sites across 12 units to use caller-owned replies. Billing retains one-based order ID lists, HTML order sets retain the named word-processing subscripts, and both signing dialogs retain the order and formatting of the DEA replies.
- The PIV setup still takes its cryptography identity from the authenticated Broker session. That access is tracked with the Broker integration review.
- Static checks passed for caller signatures, RPC arguments, shared-result reads, and whitespace. The user confirmed that the Windows Delphi build compiled successfully. Runtime checks are pending.

## 2026-11-28 — Keep FileMan and patient administration RPC results independent

- Converted `PostU.pas`, `SubfilesU.pas`, and `fPtDemoEdit.pas` to use caller-owned FileMan replies with helper updates in `rTMGRPCs.pas`. Extended the conversion through patient add, demographic saves, ADT movements, and electronic signature changes in `fESEdit.pas`. Discharge still runs through the ADT Save flow. The signature-change RPC is excluded from RPC history.
- Converted the notes, templates, reminders, and patient record flags batch, including consult linking, task events, combat-veteran details, and custom report settings. Template saves retain per-child error reporting. The flag popup displays the active flag list, linked notes retain reverse chronological order, and the report customization form owns its list.
- Static checks passed across the 12 units in the notes batch, including updated caller signatures, unchanged RPC names, and absence of direct shared-result reads. Runtime checks for both batches are pending.

## 2026-11-27 — Move more application RPC calls to the shared ORNet wrappers

- Moved routine Broker calls in the audited `r*.pas` application units onto `ORNet` wrappers. Updated producers and callers to pass destination lists or use scalar replies across shared pickers, orders, consults, encounters, notes, discharge summaries, labs, medications, reports, reminders, templates, and other chart features. The audit found no remaining direct calls in those units. Some form callers still needed to move off shared results.
- Extended `ORNet.SetParams` to accept `TParamRecord` arguments and preserve named and sparse list subscripts. Converted `rFileTransferU.pas` to the wrappers while retaining single-byte transfer payloads. Routed new Anticoagulation notes through the shared `rTIU.SetText` backup and paging path with `Suppress = 1`.
- Windows Delphi compiled the shared pickers, TIU note and discharge summary saves, and lab and imaging alerts without errors. The user also confirmed a successful Delphi build through `rFileTransferU.pas`. The later changes in `rTMGRPCs.pas`, `rMisc.pas`, `rReminders.pas`, and `rTIU.pas` and their callers still need runtime verification.

## 2026-11-24 — Prompt to save the active Topics editor before navigating away

- Changed topic selection and Previous/Next navigation to offer to save the active editor before switching, retaining the current topic if saving fails or the user declines. Needs a Delphi build and runtime verification.
- The push button stays enabled. Current-note sync loads saved entries on the note date for every topic, includes them separately in the review dialog, and leaves those saved entries unchecked because they may already be in the note. It avoids duplicate rows for entries already tracked as pending. This needs a Delphi build and runtime verification, including two entries on the same day, reopening a chart, and retrieval failures.
- New-note carry-forward retrieves and includes each pushed topic's linked tables, using selected pending table edits where applicable. The user confirmed the tables appeared in the pushed note. Retrieval failures stop before creating the note; verify that links survive later note parsing.

## 2026-11-24 — Keep the opposite pane visible when moving tabs

- Clear a pane's reference before moving its current form to the opposite pane as a fallback, and avoid hiding a prior form parented to another pane. This addresses the reported blank cover sheet after moving Labs from right to left. Needs a Delphi build and testing in both directions; the Notes tree crash remains under investigation.
- The user confirmed the blank cover-sheet fix works. Restrict Notes to the left pane as a workaround for the crash when moving it between panes; disable its right-click move action and use another right-side fallback. Debugging showed VCL tree restoration falls back to `TTreeNode` because `TORTreeNode` is unregistered, and does not save custom node fields. The user deferred a restoration fix and rebuilt after turning off debug DCUs; runtime verification of the restriction remains.

## 2026-11-23 — Show the start of the Notes encounter information on load

- Scrolled the Notes encounter information to the first line after loading, and positioned the expand button relative to the encounter display when it is shown or the pane is resized. The user built and reported the button positioning worked; the debugger confirmed the scroll command reached the top.
- Investigated garbled 12 × 12 arrow glyphs: the extracted image-list bitmap and assigned glyph retained the original image pixels. A TSpeedButton experiment was reverted because the button was hidden behind the rich edit. The user returned to 16 × 16 icons and reported that they work.

## 2026-11-22 — Filter HTML lab reports by date and refine snapshots and Rx History

- Made the Labs HTML report honor a DateTime report qualifier, showing the date selector and passing its range to the HTML report RPC. The user retained the original unqualified report for older CPRS clients and configured a separate date-qualified record; the new client’s date selection works, while the original report remains usable in the old client.
- Wrapped HTML lab report comments in preformatted text to preserve text-drawn tables, then set the fixed-width notes font to 13 pixels. The user compiled the server routine and confirmed the result works and is readable.
- Added snapshot tab labels to both panes while retaining a single snapshot form. Reloaded its captured HTML after moving between panes and fixed the cover-sheet handoff when moving a snapshot back; the user rebuilt and confirmed the reported problems were resolved.
- Made the Rx History medication tables more compact and added independent text-size controls to their banners. The user confirmed the compact layout and zoom controls work and accepted the revised icon alignment.
- Flattened By Date into a newest-first note list and gave By Date and By Name separate selector controls to avoid rebuilding the tree when switching views. Added medication-row highlighting for a selected By Name note and automatic selection of the first note when a medication-text entry is expanded. These latest selection and highlighting changes need runtime verification.
- Added a project-root `AGENTS.md` instructing new Codex sessions to read `HANDOFF.md`, follow its directives, and acknowledge that they have done so. The splash-screen version was updated to 0.10.

## 2026-11-21 — Preserve the viewing position when editing a note and refine the toolbar

- Preserve the approximate scroll position when switching a note from viewing to editing, and place the HTML editor caret near the visible area. Plain-text notes restore the first visible line. The user compiled and reported that the scroll change works.
- Added note-view toolbar buttons for delete, addendum, edit, additional signers, and sign, using the existing action handlers with selection and document-category checks. Signing remains visible and is checked when clicked. The user supplied the icons and was satisfied with the toolbar.
- Retained the save button and its icon at the right end of the toolbar but hid it because saving applies to an edited document. Fixed the save action to stop when no note is being edited or the save fails.

## 2026-11-20 — Open chart tabs in the opposite pane from their right-click menu

- Added a tab right-click action to open the clicked page in the opposite pane, including snapshots, and registered ordinary pages in both tab controls. Moving an active page selects a fallback on the original side; page switching also restores a hidden or reparented page. The user reported the behavior seems to work as expected after building and trying it.
- The user also reported intermittent crashes while switching panes. The cause and relationship to recent changes are unknown; the user will look for a reproducible pattern before investigation.

## 2026-11-20 — Open independent read-only note snapshots on the opposite side

- Moved the snapshot page into the designer-backed `TMG_Extra/fSnapshotTab.pas` and `.dfm` as `TfrmSnapshotTab`; the Close button is a `TBitBtn` for designer glyph editing. The user built and tried the refactored form and reported that the behavior seems to work as expected.

- Added automatic right-pane closure when the last snapshot is closed, if a snapshot opened the pane and the user did not switch to another right-side page. Switching between snapshots retains the auto-close state. The user reported that the snapshot and pane behavior seems to work as expected.

- Added a persistent "SNAPSHOT - VIEW ONLY" banner and an SVG background watermark. The user found the banner effective but could not see the SVG watermark in the embedded browser.

- Added Open in Separate Tab for the displayed HTML note or editor, creating an independent browser in the pane opposite Notes. Multiple tabs have individual Close buttons. Notes is now available on the right; patient transition handling retains snapshots on canceled changes and clears them for a different patient, patient close, or exit.
- The user confirmed the restored project order compiles, runs, and appears to work as desired. Additional edge-case checks include both pane directions, unsaved editor content, cached images, tab closing, and patient change and CCOW cancellation.

## 2026-11-19 — Capture diagnostic snapshots when Topic sync fails

- Added an optional diagnostic snapshot when current-note Topic matching or insertion fails. It captures the pre-attempt editor HTML, error, note and patient identifiers, selected entries and curated edits, recognized HPI topics, and generated patches before temporary data is released. Dismissing the prompt sends nothing, and a failed sync retains pending changes.
- Added `SaveTopicDiagnostic` in `rTopics` and the `SAVE DIAGNOSTIC` command in `TMGTOPIC`. The client sends ordered, labeled single-byte text sections through the existing Topics RPC; the server writes one uniquely named text file using `ARR2HFS^TMGIOUT3` under `/opt/worldvista/EHR/tmp/topics_diagnostics` and returns its filename. The directory was restricted to its owner. The existing Topics RPC debug global still retains the most recent request and is overwritten by subsequent calls.
- Added a forced diagnostic option using Ctrl-click on Sync. It attempts the normal insertion, then offers to save a snapshot even when insertion succeeds. Guacamole did not deliver Ctrl-click for the user, who instead set `ForceDiagnostic` to `True` in the debugger. The user built CPRS, tested a successful DM-2 insertion, and confirmed that the server wrote the snapshot; the saved file was reviewed and contained the expected pre-attempt note and selected patch. Testing a real failure in the office remains outstanding.
- Fixed a Delphi build error in the diagnostic RPC wrapper by copying `TStrings` input into a `TStringList` before calling `TopicCommand`. The user subsequently compiled successfully. The snapshots do not yet include detailed live DOM matching decisions or post-insertion HTML.

## 2026-11-19 — Restore Imaging selection, add Notes signing, and refine tab order and Topics carry-forward

- Updated Imaging report selection for the renamed report. The user built and confirmed the tab displays studies.
- Swapped the shared Reports/Imaging browser zoom buttons. Routed normal, abnormal, and amended imaging-result alerts and radiology STAT alerts to Imaging using the existing study-selection handler. These changes need runtime verification.
- Added a Notes signing speed button for unsigned-group and Alerted Note document nodes, using the existing signing action and checks. The user confirmed both cases work.
- Moved Rx History after Orders and Topics before Pics; this needs a fresh Delphi build and runtime check.
- Changed Topics new-note carry-forward to prefix selected topics with cached curated text, with selected curated edits taking precedence. Retrieval failures stop before note creation and leave changes pending. Cached table blocks are omitted as in the curated pane; selected table edits are inserted separately. This needs a Delphi build and runtime verification, including downstream note-template parsing.
- Retained the existing uMumpsData generics-unit import change. The Delphi-compatible signature glyph is embedded in the Notes form.

## 2026-11-17 — Add a dedicated Imaging tab that opens directly to local studies

- Added an Imaging tab between Labs and Reports using a second instance of the Reports form. It automatically selects local imaging and hides the report and procedure trees; the existing Imaging report remains available in Reports.
- Moved report buffers, selection, display, and graph state into their form instance and routed printing and single-note actions through the originating form. Imaging lists still load independently on demand; shared caching is deferred.
- The user compiled and confirmed the tab order, expected radiology and scanned TIU studies in both views, patient switching and return, and copying the Imaging selection into a new note when Reports has a different selection. Reports date-range selection, radiology printing, and graphing also worked. Printing from the new tab and side-by-side behavior still need verification.
- Scanned TIU printing from Reports produced “No Exam identified.” Investigation and possible reuse of the Notes printing path are deferred in plans.md. The office does not use remote-site printing.

## 2026-11-17 — Remember the last chart tab and fix the Encounter diagnosis search button

- Changed last-tab tracking so the Dashboard is not recorded as the last chart tab. When the Dashboard is active, chart opening uses the remembered chart tab or the user's configured initial tab if no chart tab is remembered. Patient-control cleanup preserves the remembered tab.
- Fixed the encounter **Search ICD** handler to accept `TButtonControl`: the Search ICD and Add Diagnosis controls are `TBitBtn` instances, which the previous `TButton` check rejected before opening the lookup.
- The user compiled and tested both changes and reported that they worked.

## 2026-11-16–17 — Simplify patient switching, clean up chart state, and reduce transition flashes

- Fixed the patient-selection conditional that could reopen the selector after a dashboard patient was chosen. Refactored patient closing and switching to share a clearing path: stop the old patient's timer and clear the old patient and encounter before assigning a different patient. Canceling the selector leaves the current patient's timer running.
- Added frame and tab-owned cleanup for patient controls, including graphing, and separated cleanup from new-patient initialization. Expanded `TPatient.Clear` to reset additional cached patient fields. A cleanup flag avoids repeating control cleanup during the same transition.
- Adjusted the transition display and tab selection to reduce flashes while preserving the user's initial-tab or last-tab preference. The user compiled and reported that an intermediate version worked; subsequent timer and tab changes need their own build and runtime verification.
- Investigated timer resumption: the user observed the prior time return rounded to whole minutes and accepted that behavior. The previously reported crossed timer-log entries were not investigated or corrected.
- Created and pushed checkpoint `ba4ddfd` on `delphi12`, then copied the compiled project-root `CPRSChart.exe` to `LiveVersion/CPRSChart.exe` and verified that the copies matched.
- Removed the completed patient-switching plan and updated the handoff to record that `uMumpsData` compiles but has not yet had a practical use. Added a deferred plan to capture a diagnostic snapshot after a Topics current-note sync failure, using the established Topics command channel for server communication.

## 2026-11-05 — Fix messenger replies and investigate missing curated Topics text

- Fixed outgoing `WM_COPYDATA` replies to use an ANSI buffer and byte count for compatibility with the existing messenger. The user forced a Delphi rebuild and confirmed it works.
- Investigated missing curated topic text. The historical reprocessing populated many caches, including the patient originally reported; a fresh scan still found 267 empty topics, with nine associated candidate documents. Eight processed without reported errors and one was skipped as incomplete; no further topics were populated. Some remaining records may have no eligible source or may be artifacts.
- Moved the reusable `CHKCURAT` and `RECURAT` tools to `TMGTOPIC`. Scans store numbered runs under `^TMG("TMP","CHKCURAT^TMGTOPIC",...)`; reprocessing includes current source notes and dated-entry notes, shows progress, and removes populated topics from the candidate list. Reprocessing may update curated text and associated tables.
- Investigated a deceased patient whose nested bullets produced shortened topic records and text fragments. The user removed two shortened records; this case does not establish the cause of other empty topics.
- Follow-up: verify a normal newly signed note reaches the curated-cache path and updates its source and text. The historical cache gap and any remaining empty topics have not been fully explained.

## 2026-11-04–05 — Edit curated Topics text by date and remove its linked table correctly

- Fixed curated-table removal when a cached table header contains multiple spaces between `--` and the table name. The user rebuilt CPRS and confirmed that the HYPERTENSION table no longer appears in the curated text.
- Added a modal **Edit By Dates** dialog for curated text. It splits plain text at numeric dates without requiring a colon, retains undated text, and displays each section in an editable memo with a checked-by-default checkbox. OK combines the checked sections into a pending curated edit and hides the source-note date; Cancel leaves the text unchanged.
- Disabled both curated edit links while the existing curated editor is active, preventing repeated clicks from replacing an unfinished edit. The user confirmed the editing behavior works.
- Sized each memo using its wrapped line count and font height, with a maximum height and scrolling for longer entries. The user rebuilt CPRS and confirmed the tighter sizing works.

## 2026-11-03 — Edit curated Topics text and review pending changes before syncing to a note

- The curated pane omits the topic-name prefix and embedded tables, displays prior text in italics, and provides an Edit link using the shared topic editor. Saved curated edits are held for the CPRS session, including across patient switches; the source-note date is hidden after editing. The user confirmed curated editing works.
- Sync now asks to save an active editor before proceeding and offers a checked-by-default review of pending entries, curated edits, and tables. Unchecked changes remain pending. Editing a still-pending new entry updates its pending text.
- For a current note, selected curated text replaces the existing topic narrative while preserving the topic title, group metadata, and supported table boundaries. Selected new or edited entries are combined with the replacement; their dates and text remain normal while curated text is italic. A pending curated edit retains an entry pushed separately so a later replacement does not erase it. Curated edits and selected entries/tables can also be pushed to a new note using the existing temporary carry-forward builder.
- Added current-note table replacement and insertion, with checks for duplicate or ambiguous targets and retained pending state on failure. Fixed a COM interface cast that caused an MSHTML runtime crash. The user confirmed the combined curated, entry, and table push worked.
- Adjusted the combined payload so the entry follows curated text on the same line, and added a missing trailing break after a replaced table while preserving existing breaks. These final spacing changes still need a fresh Delphi build and runtime check.

## 2026-11-03 — Mark multisign actions and open supporting notes and tables in Rx History

- Multisign queue items now show a green check for signing and a red X with struck-through text for deletion. The user confirmed the change works.
- Extended `LIST SUMMARY^TMGRX011` to return a `1.5^<TIU IEN>^<note title>^<note FMDT>^<author name>` line for each note supporting a summarized medication entry, deduplicated per note and entry. Updated the `rRxHistory` contract documentation. Medication observations remain first/last appearances, not proof of uninterrupted use.
- Added `LIST 1 TIU:<TIU IEN>` and `ListRxHistoryForNote` to obtain a selected note's incoming and final medication table entries. The server restricts the lookup to the current patient and uses the existing SOURCE DOCUMENT `B` index in file 22733.51; no new index was needed.
- The RxHistory center pane displays the selected note using `LoadDocumentText`; the right pane displays the incoming and final medication lists. Added a standard-color header with the Notes-style zoom buttons. Note labels use `YYYY/MM/DD <title> -- <author>` while retaining the TIU IEN in the tree model.
- By Name groups entries by medication; single clicks toggle medication names and summary entries. By Date reuses the loaded summary, deduplicates notes by TIU IEN, and sorts them newest-first beneath expandable year nodes. Clicking a note in either view loads its text and tables. The user reported the result looks great.
- The date view includes notes represented by summary medication entries. A note whose medication tables contain no summarized entries is not included. The reported Delphi `TWebBrowser.Parent` build error was fixed by assigning through `TWinControl`, and the user rebuilt CPRS.

## 2026-11-02 — Add the Rx History tab with medication and date views

- Added the Rx History chart tab and `fRxHistory` form, with Topics-style resizable, animated side panes and independent saved pane settings. The left pane includes By Name and By Date tabs, a medication tree, and a parsed-text setting; the center and right panes are placeholders for future work.
- Added `rRxHistory` wrappers for the `TMG RPC RXHX CMD` LIST ALL, LIST SUMMARY, and LIST TIU commands. The summary is loaded for the current patient into a local model, refreshed when the parsed-text setting changes, and cleared on patient changes.
- Medication names and UNMATCHED entries appear as tree parents. Their child entries show the medication text and first/last observation dates; observations do not establish continuous medication use. Entries are sorted by first observation date, dates display as `mm/dd/yyyy`, and tree connector lines are hidden. The By Date tab remains a placeholder.
- The user inspected medication summaries during the session. The latest date sorting, date formatting, and connector-line changes still need a fresh Windows Delphi build/runtime check.

## 2026-11-01 — Insert synced Topic entries before tables and improve Topic navigation

- Current-note sync now finds the end of the topic narrative before existing breaks and following tables, and conditionally adds a date label. The user confirmed insertion works in Kevin-style notes.
- Added editor focus for New and Edit, a success confirmation, saved right-pane state, Prev/Next navigation, and session-only blue/green pending/pushed topic indicators. Deleting an entry clears that entry's pending and pushed status.
- Added a temporary **Show only selected** topic sublist and **Show all** button. The user confirmed the sublist works. Removed the overlapping `lblFMDT` afterward; that last change still needs a fresh build/runtime check.
- Documented the deferred reversible topic-linking proposal in `plans.md`. Original topic records and names should be preserved, and the relationship must survive supported rebuilds.

## 2026-11-01 — Fix lab graphs that plotted results in a vertical line

- Fixed lab graph points appearing in a vertical line in the Delphi 12 build. During graph startup, TeeChart's `ZoomPercent` invoked `ChartOnZoom` with a zero-width date range, which CPRS propagated to the graphs despite having calculated the correct dates.
- `ChartOnZoom` now restores the calculated timeframe and exits when a zoom reports an invalid or zero-width horizontal range. The user rebuilt CPRS and confirmed that the lab graph works after the change.

## 2026-10-29 — Sync new Topic entries into the active note

- Completed and runtime-tested the initial Kevin-style active-note Topic sync. The Topics page initializes its first topic selection only on first display, avoiding the topic-loading work when the tab is never opened.
- Corrected DOM topic discovery in `TMGHTML2`: `GetElementsArrayByTagName` now returns every matching element rather than stopping at the first `<U>`. `fNotes.InsertHTMLAtTopicEnds` scopes matches to HPI, supports Kevin list items and Dee's `* ` paragraphs, and inserts directly into the live MSHTML document without reassigning the complete note HTML.
- Sync uses the active note's date while it is being edited, rather than the selected encounter/visit date. New entries and modified existing entries are appended only when their entry date falls on that same calendar date. Modified text is intentionally appended as a new dated segment, not used to replace historical text.
- Corrected terminal-break placement: a topic's existing final `<BR>` is replaced by the entry fragment, so it cannot create a leading newline. When no final `<BR>` exists, the fragment is appended inside the topic container. The fragment itself ends with `<BR><BR>`.
- Resolved the Delphi 12 compile issue caused by attempting to call `insertAdjacentHTML`, which is not declared by the project's imported MSHTML interfaces. The supported `outerHTML` and DOM-child operations implement the same insertion behavior.
- Active-note table synchronization and curated-history carry-forward remain deferred; see `plans.md`.

## 2026-10-27 — Mark pending Topic edits and sync new entries into the live note

- Added client-side pending-note indicators: a Unicode bullet prefixes each Topic name with a pending new-entry, existing-entry, or table change. New-entry saves no longer ask the redundant creation confirmation; overwriting an existing entry still asks for confirmation.
- Added `uHTMLNoteAnalysis.pas` to parse HPI topics and canonical table ranges from the exact HTML source. Its `TJSONObject.ToJSON` result is useful for debugging; the captured failing note recognized both `DM-2` and `HTN`, including valid insertion offsets.
- Replaced the first current-note strategy, which rebuilt and reassigned the whole HTML document, with `TfrmNotes.InsertHTMLAtTopicEnds`. It preflights target topics, uses MSHTML `IHTMLTxtRange.PasteHTML` to insert before the topic's first table or at its end, then restores selection and scroll position. This preserves the live DOM and avoids discarding the document-wide undo history. `SyncFromHTMLDocument` is now only post-insertion embedded-dialog bookkeeping.
- Current-note sync currently inserts only pending **new** entries. An edited existing entry correctly receives the bullet but is stored in `FModifiedTopicEntries`, while the sync implementation reads only `FPendingTopicEntries`; clicking Sync therefore reports that there are no new entries. Existing-entry/date-segment replacement and table replacement remain deferred.
- Changed New Topic Entry to follow the same encounter behavior as starting a note: `Encounter.NeedVisitWVerification` opens the standard CPRS Visit selector when needed, then each new topic entry uses the shared `Encounter.DateTime`. A second entry for the same topic/visit date-time remains correctly disallowed. The source change needs Windows Delphi runtime verification.
- The compiler reports encountered during this work were fixed incrementally (nested `for` loop variable in `fNotes`; Topics cannot access Notes-private `DfltTIULocation`).
- **Open runtime blocker:** despite JSON proving `DM-2` and `HTN` are parsed, `FindTopic` returned nil in testing, followed by a separate DOM “topic was not found in the current note document” failure. The latest source canonicalizes spacing and dash variants for analyzer and DOM topic-name comparisons, but has not yet been rebuilt/retested. If it remains broken, debug the raw model name, JSON name, and DOM `<U>.innerText` at the two lookup sites rather than changing the parser blindly.

## 2026-10-25 — Show curated Topics text and make linked tables easier to scroll and edit

- Added client support for the server `GET CURATED` Topic command.  The Topics center column displays the cached composite topic text in `wbShowCurated`, with an underlined topic-name prefix and source-progress-note provenance at the bottom.  The curated pane can be opened/collapsed with its glyph button; its state persists as `frmTopics.CenterMiddleOpen`.
- The Topics User Data filter now clears when the patient changes, preventing a previous patient's filter from silently hiding the new patient's topics.
- The right-column linked-table browser now places every table in an independent horizontal-scroll container.  Long monospace data lines no longer wrap; each table includes a bottom spacer row to keep its final data line clear of the horizontal scrollbar, and suppresses the unnecessary container vertical scrollbar.
- Moved related-table `Edit` and `Remove` links inline beside the left-aligned table name, where they remain visible without horizontal scrolling.
- The user rebuilt/runtime-tested the curated pane, linked-table scrolling, final-row spacer, and inline table actions successfully.

## 2026-10-15 — Add a MUMPS-style data tree and review ways to push Topics into notes

- Added `TMG_Extra\uMumpsData.pas` and registered it in the Delphi project. `TMumpsDataObject` is a wrapper around `TJSONObject`, rather than a subclass, because Delphi 12 seals `TJSONObject`. It models the MUMPS ability for a node to have both a value and descendants by using the reserved JSON key `$value`.
- Added uniform default-property value access such as `Data[['patient', 'name']] := 'SMITH,JOHN'`; root values use `Data[[]]`. Empty subscripts remain intentionally unsupported for this disk-oriented use. The companion project-root [examples.txt](examples.txt) documents value access and JSON output.
- Added M-style tree operations: `Order` with numeric-before-string collation, `DataStatus` returning `$DATA`-compatible `0`, `1`, `10`, or `11`, `Kill` for a node and descendants, and deep `Merge`. The merge source is now expressed as a node reference, e.g. `Destination.Merge(['patient'], Source.Node(['contact']))`, rather than passing a separate source path. `Node([])` selects a source object's root. This unit is explicitly exempt from normal Delphi source markers for its initial creation.
- Reviewed `TESTSUM^TMGTIUP1` and its parse path. The text/HTML parsing portions of `TMGTIUP2`/`TMGTIUP3` are portable in principle, but direct VistA/FileMan/global lookups, table refresh, and thread-history logic are not. Decided not to fork that parser yet. The current Topics note-push design needs further consideration: a possible server-authoritative parser/edit-plan RPC would return a source hash and narrow patch operations for CPRS to apply locally, preventing an unsafe whole-document replacement. Any offset contract must be tested against raw HTML source representation, including `&nbsp;`, literal NBSP, and Unicode outside the BMP.
- No Delphi build was run here; the user must compile in the licensed Windows IDE and save fresh output to `CPRS-Chart\build_errors.txt` if errors occur.

## 2026-10-11 — Save related Topic tables independently and plan note synchronization

- Added `SET TABLE DATA` to `TMGTOPIC` and the `rTopics.SetTopicTableData` wrapper. A completed Topics table edit now persists a full replacement table-data record in file 22729 without requiring a TIU document: it finds/updates the patient-table cache record, clears its `.03` TIU DOCUMENT pointer, sets `.05` DATE WITHOUT DOCUMENT to `NOW`, and replaces the field `1` word-processing text. FileMan external (`E`) writes correctly prefix pointer IENs with a backtick.
- Updated `GETLASTTEXT^TMGTIUO5` so an unlinked cache record obtains its date from `.05`; linked records retain their TIU document date/provenance behavior. The existing AS-OF path continues to bypass the cache and falls back to the most recent qualifying signed TIU note.
- The user compiled both M routines and runtime-tested the completed persistence path: editing a table, restarting CPRS, and reloading the Topics view showed the saved edit.
- `TTopicDataTable.Changed` is now set only after a successful table-data save, preserving pending changed-table state in the Topics model for a later note push.
- Reviewed both sanitized active-editor fixtures. `killthis.txt` uses table text near `<LI>` boundaries, while Dr. Dee's `killthis_DT.txt` uses `<P>` topic boundaries. Replaced the deferred macro/carry-forward-block proposal with [plans.md](plans.md): an explicit CPRS-only batch push scans exact canonical table headers, updates every valid duplicate occurrence, and respects blank-line, LI, and P boundaries. It leaves unmatched or malformed occurrences pending and requires no new server macro/RPC.

## 2026-10-11 — Add direct YottaDB inspection and fix parsing of carried-forward Topic text

- Added the project-root `codex_direct_ydb` wrapper for authorized YottaDB direct-mode calls. It establishes the VistA environment and submits quoted M commands directly to YottaDB; this replaces use of `runAV` for Codex’s read-only inspection tasks. The standing authorized FileMan user context is `DUZ=168` (Kevin).
- The user added `TMGAI001` direct-mode entry points and compiled them successfully. The interface supports record dumps (`DUMPREC`), noninteractive FileMan candidate lists (`LIST`), VPE-format data-dictionary displays (`DDFLDS`), and raw-global displays (`ZWR`). `DDFLDS` accepts either a FileMan number or name, resolving names through the FILE file (#1). A `fileman` skill now documents the read-only workflow, including the warning that a top-level global `ZWR` can be very large and slow.
- Traced repeated FMDT topic entries to Dr. Dee’s carried-forward text. `EXTRACTHREAD^TMGTIUP3` correctly found no current-document-date separator for a representative repeat, but `HASPREDT` failed to find the existing long topic name because a FileMan B-index key is limited to 30 characters.
- Updated `HASPREDT^TMGTIUP3` to use the first 30 characters for the B-index search when necessary, then verify the full topic name against field `.01`. This retains the intended provider distinction: Dr. Dee (`PROVIEN=83`) rejects undated carried-forward text when the topic has a prior thread; Kevin (`PROVIEN=168`) retains an undated paragraph for a legitimately new topic.
- The user compiled `TMGTIUP3`, rebuilt every Dr. Dee-provider note, and reports spot checks now look correct.

## 2026-10-09 — Add a related-table editor and plan how to carry changes into a new note

- Added a local-only related-table editor to the Topics right column. Each displayed table header now supplies **Edit** and **Remove** links. Edit is intercepted by the browser host and opens the new `TfrmTopicTableEdit` modal form, which uses a `TMemo` with bottom-panel `bkOK` / `bkCancel` bit buttons. An accepted edit updates only the in-memory `FTopicDataTables` model and redraws the right column; it does not call the server or alter a TIU note.
- Registered `fTopicTableEdit.pas` / `.dfm` in the project. The new editor decodes source table HTML entities for readable editing, then encodes each edited line before returning it to the local model. This keeps display/editing of characters such as `<` and apostrophes correct without changing the cached source format.
- Corrected `uHTMLTools.HTMLDecode` to recognize `&apos;` and valid hexadecimal numeric entities (`&#x...;`) in addition to decimal numeric entities. This resolved the malformed display of apostrophes from `&apos;` and broadens entity round-trip coverage.
- Reviewed `TABLDATA^TMGTIUT5`, `GETLASTTEXT^TMGTIUO5`, and the post-signature table path. Decided not to make cache records independently writable and not to relax `GETLASTTEXT`'s required TIU-note linkage: doing so would break source/provenance assumptions and let direct cache values influence broad table consumers.
- Agreed on a future design, recorded in `plans.md`: stage Topics drafts, explicitly push them into one managed `[CARRY FORWARD TOPICS]` note block through the existing Notes macro round trip, then rely on normal signing/post-signature parsing. The Push operation, pending-payload RPC/macro, and conversion of direct topic-text persistence remain deferred pending a defined payload grammar and historical-edit/delete policy.
- The user compiled and runtime-tested the new editor/entity changes in the licensed Windows Delphi IDE and reports the behavior works as intended.

## 2026-10-05 — Jump to specific dates in HTML lab reports

- Enhanced `GETRPTDT^TMGRPCL1`, behind `TMG CPRS LAB HTML DATE REPORT`, with a descending left-side Lab Dates index. The report retains standard fragment links for compatibility with legacy production CPRS.
- Added the development `fLabs` handler that intercepts only `#lab-date-...` navigation for a document carrying the private `tmg-lab-html-date-report` marker. It uses `IHTMLElement.scrollIntoView`, allowing the index and the right-side report pane to behave like Topics without affecting other Lab browser reports.
- Runtime comparison with the working Topics HTML found the actual layout failure: `CAPTION^TMGRPCL1` emitted an unmatched `</DIV>` even though its opening `DIV` was commented out. That prematurely closed `.lab-content`, which caused the dates pane to cover results and disappear after navigation. Removed the unmatched close; the report now works correctly.
- Normalized the affected emitted Lab HTML tags to lowercase. `TMGRPCL1.o` was recompiled successfully after the final server change. The user rebuilt development CPRS and verified the completed behavior. Legacy production CPRS displays the report correctly; its date clicks remain inert by design until that client receives the scoped handler.

## 2026-10-04 — Migrate Topic metadata separately from dated thread entries

- Added the metadata-only topic migration path. `PARSESCT2^TMGTIUP1` emits `TOPIC META` for every parsed topic, regardless of whether it has current-visit thread text; it scans all numeric parsed text nodes, so tables are not assumed to occupy node 3. Group values and every table name are included in that metadata.
- `FILE1B^TMGTIUT5` synchronizes metadata without creating a thread-file entry when current-visit text is absent. Group metadata is stored in topic User Data as `GROUP=A,B,...`; a new value replaces only an existing `GROUP=` token, retaining other space-delimited User Data. Table links continue to reflect the newest parsed note.
- `FIXALL(OPTION)` now supports option flags, and `FIXALL2` invokes it with thread writes disabled. `FIXALL` itself maintains the resumable per-patient store `^TMG("TMP","FIXALL^TMGTOPIC",DFN)`. Its shared note scan uses `SUMNOTE^TMGTIUP1`, not a direct parser call.
- The user found and corrected the metadata-run error display for a `QUIET(TIUIEN)` node that has descendants but no scalar value: use `ZWR QUIET(TIUIEN,*)` after `$DATA(...)`, rather than reading `QUIET(TIUIEN)` directly. The user reports `FIXALL2` is now working correctly; the long-running migration is still in progress.
- Updated the parser documentation for `SUMNOTE`/`PARSESCT2`, reviewed redundant `TMGTOPIC` maintenance code, and marked retained compatibility entry points explicitly as legacy. The duplicate-thread repair was also corrected to use the topic-name piece rather than the Last Used piece.
- Reviewed the Notes macro path for future Topic-to-note insertion. `TMG CPRS GET MACRO LIST` supplies the context-menu list; `TMG CPRS MACRO RESOLVE` sends the active note text to the selected macro and returns replacement editor text.
- Consolidated `HANDOFF.md`: completed Topics history, the completed PNG transparency repair, Reports multi-select HTML aggregation, and note-performance work are no longer presented as active work.

## 2026-10-01 — Add zoom controls to the Reports browser

- Moved the Reports `WebBrowser1` behind form-owned `pnlWebHolder` / `pnlWebTop` controls with Zoom In, Normal, and Zoom Out buttons. `SetDisplayToHTMLvsText` now owns the holder visibility and z-order: HTML mode shows and raises the holder, while text mode hides it. The browser's own visibility remains the existing HTML-mode guard.
- Added `TWebBrowser` optical zoom through `ExecWB(OLECMDID_OPTICAL_ZOOM, ...)`, with Notes-consistent 20% increments, 10–1000% bounds, and a 100% normal-zoom reset.
- The user compiled and runtime-confirmed the Reports browser holder and zoom toolbar work.

## 2026-10-01 — Rebuild Topics from signed notes and synchronize related table links

- Extended `PARSESCT2^TMGTIUP1` so each parsed thread carries its associated related-data tables as `ARRAY(TIUIEN,"THREAD",topicIndex,"TABLE",tableIndex)=<table name>^<IEN22708>`. The file 22708 lookup correctly uses the `TMG TABLE - ` prefix.
- Updated `FILE1B^TMGTIUT5` to synchronize each topic's table links with the current parsed list: new links are added, links absent from the current note are removed, and unchanged links are retained. `OPTION("REMOVE OLD")=1` additionally removes a dated topic entry for the current TIU document when that topic is no longer represented in the parsed array.
- Reworked current-visit thread extraction in `TMGTIUP2`/`TMGTIUP3`. It is provider-aware for KT/DT conventions, treats an event-date separator as the last valid note-date separator (including DT's legacy no-colon form only in valid separator positions), and does not turn carried-forward DT text into a current-visit entry. The prior `EXTRACTHREAD0` remains as the fallback.
- Added `REBUILD1PT`, `TEST1REBUILD`, and resumable `REBUILDALL` in `TMGTOPIC`. The all-patient run records each completed patient in `^TMG("TMP","REBUILDALL^TMGTOPIC",DFN)`, skips prior completions, and shows one progress line per patient. `REBUILD1PT` uses the TIU date cross-reference to set its note-progress maximum and updates every tenth note.
- Corrected a malformed-HTML hang encountered during rebuilding. `PROCESS^TMGHTM2` only escapes raw `<--` as `&lt;--` after its existing HTML detection succeeds, and `parseElement^TMGEWD02` now stops and reports an unterminated tag at end of input instead of looping forever. The affected note rebuilt successfully.
- Corrected `REBUILDALL`'s `??` elapsed/estimated-time display: reverse `$ORDER` on the `^DPT` root can return a string cross-reference and therefore yielded a numeric maximum of zero. The maximum now comes from `^DPT("@")`; the requested `USRABORT` handling was removed.
- The user confirmed `REBUILD1PT` progress works and the complete all-patient topic rebuild finished successfully. Temporary M compilation checks passed for the final `TMGTOPIC` update; prior routine changes were also compiled by the user.

## 2026-09-30 — Verify Topic editing and add a Delete action for related tables

- The user reports that Topics has been working well. Marked the remaining historical client-verification notes complete: GET1/Edit reload and save normalization, direct Last Used selection, multi-select merge, chronological GET1 ordering, and rename.
- Added a client-side deletion flow for persisted related-data tables. Each right-column table header now has a Delete link; it confirms removal, calls `SET TOPIC LINKED TABLES` with `@<IEN22708>`, removes the successful deletion from `FTopicDataTables`, and refreshes the column. The user compiled and runtime-confirmed the flow works.

## 2026-09-29 — Save linked Topic tables and prompt before discarding an edit on patient change

- The user added the `ASSOCIATED TABLES` multiple (subfile `22719.212`, pointer field `.01` to file `22708`) under each topic. Added server command `SET TOPIC LINKED TABLES`, accepting a topic sub-IEN followed by file 22708 IENs; an `@<IEN>` removes an association. The command uses FileMan, is idempotent for additions, and removes duplicate matching child entries if present.
- `LIST TABLES` now returns `<table name>^<IEN22708>`. `GET TABLES AS DATA` deliberately continues to accept table names, e.g. `GET TABLES AS DATA:CHF`, because its existing table-generation implementation is name-based.
- `GET1` now emits saved associated tables directly after its topic `0^...` record as `0.5^<IEN22708>;<table name>` records. The client supports both one table per record and packed `0.5` records containing multiple caret-separated table references.
- Added `rTopics.SetTopicLinkedTables`. The Topics picker retains the file 22708 IEN only to persist the association, then continues to retrieve the display data by its selected table name. After a topic is selected, `fTopics` reloads all `0.5` table references through the existing line-oriented table RPC and renders them through `FTopicDataTables`; table-link deletion remains deferred.
- The user compiled the updated `TMGTOPIC` routine and rebuilt/tested CPRS. Adding CHF, navigating to another topic, and returning to CHF correctly reloads its related table.
- Topics now participates in the normal pre-patient-change `AllowContextChangeAll` poll. Its `AllowContextChange` override asks whether to discard an active Topic entry edit before changing patients; declining blocks the change. The existing `ClearPatient` / `TfrmTopics.ClearPtData` cleanup path remains in place. The user runtime-tested this prompt successfully.
- TMG does not use CPRS Billing Aware/CIDC functionality. `UBACore.rpcSetBillingAwareSwitch` now unconditionally forces `BILLING_AWARE` off after its normal and Debug-mode checks, suppressing the Service Connection/Related Disabilities panel and related treatment-factor grid in Review/Sign Changes.

## 2026-09-28 — Add a searchable picker for Topics related-data tables

- Reviewed the new `GET TABLES AS DATA` command in `/opt/worldvista/EHR/p/TMGTOPIC.m`. It returns each requested table as a `1^<table>` group followed by separate `2^<line>` records, avoiding the long embedded-linefeed text returned by the TIU boilerplate RPC. The user corrected the `GETTABLX` call and confirmed table data is available in numeric array nodes; an empty group is the intended no-data result.
- Added `rTopics.ListTopicTables` and `GetTopicTablesAsData`, then added the current-topic `FTopicDataTables` model in `fTopics`. Add retrieves the server list, obtains a selected table's line-oriented data, retains existing model tables, and re-renders the full right column as compact HTML tables with blue headers. Raw returned line HTML is inserted into cells so existing formatting tags take effect. The model is session-only until table associations are persisted later.
- The initial dynamically built picker form compiled but failed at runtime with `Resource TfrmTopicTablePicker not found`. Moved it to new `TMG_Extra\fTopicTablePicker.pas` / `.dfm`, registered the form in `CPRSChart.dpr` and `.dproj`, and updated `fTopics` to use it. The user compiled and confirmed the picker/search/table display flow works.
- The picker filter now performs case-insensitive AND matching over space/tab-delimited words; `a fib` matches ATRIAL FIBRILLATION. A server/Broker trace confirmed `ATRIAL FIBRILLATION^123` was delivered. The client had excluded tables already present in `FTopicDataTables`, which made such a table unsearchable; that exclusion was removed, and a repeated selection now refreshes the existing table rather than creating a duplicate.
- The user removed the right-header panel/label from the Topics DFM; matching stale source references were removed. Related-data row separators and alternating shading were removed, with smaller cell padding/line height to resemble single-spaced note text.
- Final untested picker tweak: tables containing `INLINE` are excluded, and `lbTables.OnClick` enables the OK button for a mouse-selected row. Verify this next session.

## 2026-09-27 — Normalize multiline Topic text in GET1 replies to fix editor reloads

- Confirmed the Edit reload failure was not in `TWebBrowser`: the Broker split embedded CR/LF characters within a returned `2^<WP text>` record into separate `TStringList` items. For the traced FMDT `3150709.150928`, the continuation fragments containing the opening HTML/body, paragraph, and closing HTML did not begin with `2^`; `EditCurrentTopicEntry` therefore correctly stopped after the initial DOCTYPE fragment.
- Updated server-side `GET1` in `/opt/worldvista/EHR/p/TMGTOPIC.m`. Each Word-Processing node is now normalized for CRLF, LFCR, or bare CR and emitted as one or more individual `2^` result lines, including intentional blank lines. Therefore no returned RPC array item contains an embedded line break.
- Removed the provisional client-side reconstruction; `rTopics.Get1Topic` again passes the Broker's result list directly through. Compile the M routine and runtime-test the traced entry, then verify Edit/Cancel/Save preserves all body content and does not reintroduce a saved visible DOCTYPE prefix.
- Added a client-side save guard in `rTopics.Set1TopicEntryText`: after `SplitHTMLToArray`, every prepared item is explicitly split on CRLF, LFCR, bare CR, or bare LF. The code verifies no resulting item contains CR or LF before it can send the `SET 1 TOPIC ENTRY TEXT` RPC.
- Neither the revised M routine nor the revised Delphi client has been compiled or runtime-tested. First verify the GET1 RPC log emits only `2^`-prefixed text items (including blank items), then edit and save the traced entry unchanged; re-fetch it and use `ZWR` to verify every stored WP node is free of embedded CR/LF.

## 2026-09-25 — Add commands to edit and delete Topics and trace the editor reload failure

- Added the requested server commands in `/opt/worldvista/EHR/p/TMGTOPIC.m`: `DEL TOPIC`, `DEL 1 TOPIC ENTRY`, and `SET 1 TOPIC ENTRY TEXT`. The user compiled and code-reviewed the M routine successfully. `rTopics.pas` supplies the matching client wrappers.
- Expanded `fTopics` with entry Delete/Edit links, a right-click Delete Topic action, confirmation dialogs, model/display refreshes, a sticky center-page title header, and a Save/Cancel browser-editor flow. The form now shows a friendly entry date in `lblFMDT` while retaining the raw FMDT internally for the save RPC. Delete/entry action handling uses the existing IE-compatible `about:` pattern.
- Corrected the left-panel stored width relationship: the closed width is kept at least 50 pixels below the open width, including repair/persistence of crossed saved values.
- The user saved the Topics form in the IDE while it was open. This preserved the user's `btnCancel` appearance/layout but replaced newer disk code with the editor buffer; the missing edit/save code was reapplied while preserving that form layout. When resuming, reload disk files in the IDE before saving/compiling if buffers are stale.
- The user rebuilt and confirmed action-link spacing. Final unverified client changes hide the topic-level `Hidden: Y` metadata, normalize `%5E` to `^` in IE link callback URLs, add a Last Used fallback selection/load path, and change `Set1TopicEntryText` to split the browser body fragment without `WrapHTML`. The latter prevents new saves from adding a visible DOCTYPE prefix; re-saving an existing affected entry will remove its saved prefix.
- **Open blocker:** Edit still does not load the expected full text. The user traced `TfrmTopics.EditCurrentTopicEntry`: `FCurrentTopicEntries.Text` contained the complete displayed text, but `EntryText.Text` immediately before `WBLoadHTML` contained only the initial DOCTYPE plus CRLF. The server raw data for the tested topic (subentry 17; FMDT `3150709.150928`) has five populated WP lines, not one: opening DOCTYPE/HTML/body, three content lines, and closing body/HTML. Next session must trace each returned GET1 `2^` record and every iteration of the entry-collection loop before changing the editor/browser.

## 2026-09-24 — Merge and rename Topics while keeping entries in chronological order

- Completed server-side MERGE2TOPICS in /opt/worldvista/EHR/p/TMGTOPIC.m. It now reads through FileMan, creates a new destination 22719.211 entry for every source dated entry (including same-FMDT entries), separately copies WP text, merges topic User Data, makes the destination visible, and deletes the source topic only after all copies succeed. The user reported this merge workflow worked at runtime.
- Updated server GET1 to walk the DATETIME "B" cross-reference by FileMan date and then subentry IEN. Topic entries now return chronologically after merges, while duplicate FMDTs retain both entries.
- Added the RENAME topic command (RENAME:<topic-sub-IEN>^<new-name>) in TMGTOPIC.m; it validates inputs and files 22719.21,.01 through FileMan. The M routine now uses LF line endings, as appropriate for its Linux location.
- Added rTopics.RenameTopic and a single-topic Rename topic ListView context action in fTopics.pas. Right-clicking an unselected row first selects/focuses it; the dialog validates the name, calls the RPC, updates the retained model/list/current-topic heading, and re-sorts.
- The new Delphi client rename code and the earlier merge UI changes still need a fresh licensed Delphi IDE build and runtime test. Test rename after both an existing selection and a direct right-click, plus a post-merge GET1 result with older FMDTs and duplicate FMDTs.

## 2026-09-23 — Save Topics list preferences and add controls to hide or merge multiple topics

- Completed the requested `frmTopics` formatting pass: every `if`, `else`, `for ... do`, and `while ... do` now uses explicit `begin`/`end` blocks, with alternatives formatted as `end else begin`. Removed the prior `//kt`/`//codex` markers from `fTopics.pas`; treat it as an intentionally clean, untagged source file.
- Added persistence for Show Hidden, Topic-list column widths, and ordered multi-key sort settings. Show Hidden controls both the Hidden column and whether hidden topics are displayed. Rebuilding after a change retains the active topic when still visible and clears the center browser when it is no longer visible.
- Added multi-select support and contextual hiding. With Show Hidden off, right-clicking a topic offers Hide Topic or Hide Selected Topics. With Hidden displayed, clicking the Hidden cell applies that target state to every selected row. Hidden values are normalized to `YES` rather than the server's alternate `Y` spelling.
- Added a 200 ms debounced User Data filter. It splits the text on spaces, performs a case-insensitive AND search over User Data words, and includes a clear button. User Data cell clicks open an editor; a multi-edit is allowed only when all selected values match. The earlier single-row save bug was corrected.
- Improved layout/navigation: the left-pane auto-collapse now requires the mouse to travel 100 pixels right of its splitter; the center vertical splitter persists; and loading a topic scrolls the middle browser to its most recent dated entry.
- Added a multi-select `Merge Topics` context-menu workflow. A modal dialog lists selected topics and requires the user to choose the destination; a second OK/Cancel confirmation warns that the operation cannot be undone. It saves pending topic changes, calls the two-string merge RPC for one source or the `TStringList` overload for multiple sources, and refreshes the list after success. The multi-source `rTopics.MergeTopics` declaration was corrected to match its existing implementation (`TStringList` sources followed by the destination string).
- The user reported the preceding Topics refinements working well. The final merge implementation has not yet been compiled or runtime-tested in the Delphi IDE; begin the next session with that verification.

## 2026-09-22 — Save Topic changes in batches and support multi-column sorting

- Replaced the string-list change queue with typed, owning generic dictionaries: `TTopicChanges` is keyed by topic property ID, and each `TTopicChange` can own dated-entry changes keyed by raw FileMan date. This makes topic-level and dated-entry Hidden/User Data updates explicit and compiler-checked.
- Completed `rTopics.SaveTopicChanges` / `SetTopicMult` for the `SET TOPIC MULTI` RPC. The batch serializer emits `IEN`, optional topic-level `HIDDEN`/`USER DATA`, and optional dated-entry `FMDT`, `HIDDEN`, and `USER DATA` records. The user corrected two server-side M implementation bugs, and confirmed end-to-end saving works.
- Added per-dated-entry Hide/Show links to the IE-hosted topic HTML. A hidden entry retains its header and displays `(Hidden...)` in place of text. A toggle updates the retained raw topic-entry data, queues the dated-entry change, rebuilds the HTML, and saves it through the same debounced batch RPC path. The implementation avoids HTML5 and JavaScript for `TWebBrowser`/IE compatibility.
- Expanded `frmTopics` ListView sorting from one key to an ordered list of keys. Normal header clicks replace the sort with one primary key and reverse a sole key on repeat; Ctrl+click adds a secondary/tertiary key or reverses an active key. Sort captions now identify both priority and direction (`1▲`, `2▼`, etc.), and all active sort columns receive the cream highlight.
- User runtime-tested the Hide/Show behavior, RPC saving, and multi-key sort behavior successfully. A new local Git snapshot follows this documentation update.

## 2026-09-21 — Toggle Topic visibility in the list and queue edits for saving

- `lvTopics` now uses a Topics-local `TopicListItemAt` helper backed by `LVM_SUBITEMHITTEST` (`ListView_SubItemHitTest`). It returns both the row and report-subitem index, including horizontally scrolled columns, without changing `TCaptionListView.GetItemAt` or shared list-view behavior.
- The list view's existing `WindowProc` filter uses that helper before the native list view can select a row. A click in the Hidden column toggles the live `TTopicListItemData.Hidden` value between `YES` and blank. Clicks in Last Used or User Data do not select a row; Topic-column clicks retain normal topic selection/loading.
- The first `LVM_SUBITEMHITTEST` compile attempt passed a value where Delphi 12 expected `PLVHitTestInfo`; it was corrected to pass `@HitTest`. The user rebuilt and confirmed the click behavior works as expected.
- Added `TTopicChange` / `TTopicChanges` in `rTopics.pas`. The change list is keyed by topic property ID and records independent `HiddenChanged` and `UserDataChanged` flags plus their current values, so repeated edits coalesce into one topic change.
- Added the form-owned `FTopicChanges` queue and `timSaveTopicChanges` (2 seconds). A Hidden edit updates the topic model, queues its change, and restarts the timer. Patient clearing or form destruction stops the timer and clears/frees queued data.
- Added `SaveTopicChanges(Changes: TTopicChanges)` as an intentional RPC template in `rTopics.pas`. It currently returns an error saying RPC saving is not implemented, so the timer retains queued edits rather than falsely treating them as saved. The new debounce/save work has not yet received a fresh Delphi IDE build or runtime test.

## 2026-09-18 — Save Topics pane sizes, defer list loading, and show sort direction

- Extended `TMG_Extra\fTopics.pas` / `.dfm` to persist adjustable pane widths with `uTMGOptions.WriteInteger`: left/right open and closed widths use `frmTopics.LeftPaneOpenSize`, `LeftPaneClosedSize`, `RightPaneOpenSize`, and `RightPaneClosedSize`.
- Added three-frame, 25 ms pane animations. The left pane opens on hover, waits 500 ms after the cursor leaves before collapsing, and collapses immediately after a click in the center or right pane. The right pane uses an explicit splitter-handle toggle only; it does not react to hover.
- Added initialization/repositioning for the right splitter handle so it is located correctly on the first form display, as well as during resize and animated movement.
- Deferred `RefreshTopicList` until the Topics page is first displayed rather than loading data when the form is created. Topic-list records are retained in a local `FTopicListModel` owned by the form, with the visual list referencing that model.
- Added list sorting feedback: the selected header receives a leading Unicode up/down triangle and custom drawing marks the selected list column cream while the other columns remain white. The arrow was moved before the caption after it could be hidden by a narrow column.
- Added hidden `TBitBtn` fallback copies for the original left/right splitter controls. Added a bottom-of-left-splitter pin control that freezes left-pane hover/click automatic behavior and displays blue pin-up when inactive or red pin-down when active.
- Added `ImageList1` usage for the visible left/right handles and pin control, with 32x32 images and runtime 36x36 button sizing. The form was rebuilt/tested repeatedly while refining the icon setup.
- **Deferred issue:** imported PNGs retain 32-bit alpha in the serialized image-list data, but their transparent areas paint black at runtime. The problem persisted after testing `TBitBtn`, then native `TButton` image-list rendering, and `DrawingStyle = dsTransparent`. The current visible controls are `TButton`s; the legacy bitmap `TBitBtn` fallbacks remain hidden. See `HANDOFF.md` before resuming this work; likely next approaches are `TVirtualImageList`/`TImageCollection` or a custom alpha-aware renderer.

## 2026-09-17 — Fix insertion of notification text and template drops in single notes

- Diagnosed the `TfrmSingleNote.Initialize` notification-text crash: `TMGHTML2.InsertTextAtCaret` still dereferenced the removed EmbeddedED `FCaret` interface. The current `THtmlObj` class is based directly on `TWebBrowser`, and no active code initializes that legacy interface.
- Replaced `InsertTextAtCaret` with the active `IHTMLTxtRange` path: retrieve the selected range, assign its plain-text `text` property, collapse it to the end, and select it. The removed `FCaret` declarations/statements remain as `//kt //codex original --> ...` comments.
- Replaced `MoveCaretToPos`'s legacy `IDisplayPointer`/`FCaret` path with `IHTMLTxtRange.moveToPoint(ScreenPos.X, ScreenPos.Y)` followed by `select`, preserving template drag/drop caret positioning without reviving EmbeddedED.
- Found that generated notification text still did not appear because `CreateSingleNote` enabled `HtmlEditor.Editable` only after `Initialize` returned. Moved that enablement into `TfrmSingleNote.Initialize`, immediately after `InsertNewNote` loads the document and before caret placement/text insertion; the prior outer assignment is retained as an original-code comment.
- No fresh Delphi IDE compile or runtime verification has been recorded for these changes. Rebuild in the licensed Windows Delphi IDE, then verify: (1) Lab and Report `NotifyOK` text appears in the new note, and (2) HTML template drag/drop inserts at the drop location.

## 2026-09-14 — Add a Topics tab that loads the selected patient's topic list

- Added `CT_TOPICS` and a `Topics` chart tab. It follows the Pop. Health tab's frame lifecycle, is available on either tab side like Labs/Reports, and is owned/freed with the other frame pages.
- Added `TMG_Extra\fTopics.pas` / `.dfm` with three columns. The left column includes `lvTopics: TCaptionListView`, automatic hover open/collapse, and a timed splitter-handle button. The center and right columns retain their initial placeholder browser controls for later topic-entry and related-data work.
- Added `rTopics.pas`, registered it in the DPR/DPROJ, and used its `TopicList` RPC wrapper to load `lvTopics` from `TMG RPC THREAD/TOPIC CMD`.
- `RefreshTopicList` displays Topic, Hidden, and User Data. Each list item's private data object retains the returned topic sub-IEN/property ID for later selection/edit operations.
- `TfrmFrame.ClearPatient` clears Topics data, and `SetupPatient` calls `RefreshTopicList` after `ProcessPatientChangeEventHook`, once the selected patient context is valid. The form does not query Topics during creation.
- User compiled and ran the completed state successfully. The local 2026-09-14 interval snapshot captures this state.

## 2026-09-08 — Show reminder health factors in the encounter before note signature

- Traced reminder-dialog health-factor persistence through `TPCEData.Save` and `ORWPCE SAVE`.
- The reminder dialog already requested `ForceForegroundSave = true`, and the RPC wrapper already accepted and transmitted it, but `TPCEData.Save` discarded the parameter when calling the wrapper.
- Forwarded the parameter to `SavePCEData`, allowing reminder PCE data—including health factors—to complete server-side before the Encounter dialog reloads the note encounter.
- User verified the fix works before signature.

## 2026-09-08 — Remove experimental note components and simplify addendum creation

- Removed the unused note-component creation workflow, its menus/buttons, template parser, quick-console `ADD COMPONENT` command, component tree behavior, and its project units/forms.
- Normal addendum creation is now self-contained and cannot send the component-triggering `1701` field. `LoadDocumentText` again makes the standard one-argument call; `VIEW;A` is no longer used.
- Template insertion now leaves any legacy component markup as ordinary literal text, as requested.
- Replaced `uNoteComponents.IndexOfPiece` in `fProbAutoAdd` with a local generic piece-search helper so its unrelated problem/topic lookup continues to work.
- Requires a fresh Delphi IDE build and targeted runtime check; command-line compilation is unavailable in this environment.

## 2026-09-08 — Restore note selection on reload and preserve it during signing

- Updated `fNotes.LoadNotes` to accept a preferred note IEN and optional activation, restoring the requested note before document activation. If it is absent from the returned list, the display stays blank with an explanation.
- Signature paths preserve the note IEN, suppress intermediate tree-selection callbacks, and no longer fall back to the first tree node.
- Renamed `FindPieceNode` parameter `StartNode` to `AfterNode` in both copies of `ORCtrls.pas`, documenting its exclusive behavior and whole-tree search with `nil`. Updated 65 whole-tree callers; reminder iteration and parent-based searches retain their behavior.
- User reported that the selection/search changes work well and made substantial formatting/comment cleanup in `fNotes.pas`. Moved 54 `begin` statements onto their preceding `then` lines; at the user's one-time request, removed the tags added solely for that formatting pass.
- Updated `ReloadNotes` to preserve an `Int64` editing IEN, defer view activation when resuming editing, synchronize the selected note model, and call `AutoEditCurrent` directly. User reviewed and accepted the result; no separate compile/runtime result was recorded for this final adjustment.
- Created local checkpoint `db7fb43`, "Checkpoint Delphi 12 work and note selection reload improvements": 183 changed files, including accumulated source/form/project changes and two project icons. Working tree was clean immediately afterward; nothing was pushed.
- Moved historical status material out of `HANDOFF.md` into this file.

## 2026-08-25 — Clean up the chart banner and fix Dashboard tab selection

- Removed stray banner text and unused zoom buttons. Cleared duplicate demographics text behind the patient name.
- Added guards so chart navigation and patient context changes work when optional tabs are absent.
- Fixed the Dashboard selection highlight snapping to Cover Sheet when the right pane was closed. The user confirmed the fix at runtime.

## 2026-08-24 — List scanned radiology documents alongside traditional Imaging studies

- Updated the local Imaging report to list scanned TIU radiology documents alongside traditional radiology studies. Scanned documents appear with their TIU title and a **Scanned Doc** status.
- Selecting a scanned document loads it through the existing TIU HTML and embedded-image display path. This work covered single selection, with runtime verification still pending at this point.

## 2026-08-22 — Display HTML and plain-text reports in the appropriate viewer

- Reports now detects HTML in selected Imaging, Nutrition, Procedures, and Surgery reports and switches between the browser and the plain-text display.
- Centralized the separator used when appending multiple plain-text reports. Windows build and runtime verification were still pending at this point.

## 2026-08-18 — Replace the hidden Notes list and speed up document-tree loading

- Replaced the hidden Notes list control with the `TRecStrList` record model. Reminders and image tools now obtain the selected note through accessors. The user confirmed the build and reported a successful brief runtime check.
- Indexed parent-to-child relationships once during tree construction, deferred parsing node data until it was needed, and throttled progress updates. The user measured about 5 seconds to load the same patient's 1,000 notes, down from about 37 seconds in the old CPRS.
- Restored single-byte image transfer handling to fix corrupted downloads.

## 2026-08-18 — Fix Reports startup and improve field parsing

- Fixed default report restoration and an out-of-bounds Imaging icon assignment. Saved reports now restore by stable ID when available. The user reported that the Reports regression appeared resolved after rebuilding.
- Fixed field mapping in `TDataStr` and cached field lookups and text spans to reduce repeated parsing and allocations.

## 2026-08-13 — Simplify the HTML editor around the built-in WebBrowser

- Made `THtmlObj` inherit directly from `TWebBrowser` and moved the editor behavior it still needed into `TMGHTML2.pas`. Removed the old EmbeddedED source from the active tree and retained the MSHTML event support.

## 2026-07-31 — Fix Delphi 12 startup and preserve single-byte RPC traffic

- Fixed a startup OLE registry error by loading the embedded CPRSChart type library directly. Explicit registration and unregistration remained available.
- Updated the local RPC Broker to accept Delphi 12 string arguments while keeping parameter and socket traffic single-byte.
- Addressed Delphi 12 compatibility issues in browser events, form loading, and older package references. The user reported a successful IDE build after the Broker fixes.

## 2026-07-09 — Build CPRSChart successfully in the Delphi 12 IDE

- Recorded a successful CPRSChart build in the Delphi 12 IDE. Runtime startup issues surfaced during subsequent testing.
