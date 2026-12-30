# CPRSChart Delphi Build Handoff

Last updated: 2026-11-01
Workspace: `P:\vista\TMGCPRS_v30A_Delphi12`
Project: `CPRS-Chart\CPRSChart.dproj`

<!-- Put dated status updates and session history in changelog.md, not HANDOFF.md. -->
Status updates and historical milestones belong in [changelog.md](changelog.md). Keep this handoff focused on current context, standing instructions, and next steps.

## Updating the CPRS Changelog

- Add new entries under the matching `Build version: <version>` line in [changelog.md](changelog.md), newest date first. Start each new build with its own line near the top, such as `Build version: 12/16/2026`. That line applies to the dated headings below it until the next build line. Use UTF-8 Markdown with a heading such as `## 2026-12-04 — Display RTF and plain text from both Billable Items report buttons`. Use an ISO date, spaces around the em dash, and a concise, action-oriented heading that tells a CPRS user what changed. Keep the heading text to 170 characters or fewer.
- Leave a blank line after the heading, then write the details as Markdown bullets, one source line per bullet. Record runtime confirmation and pending verification accurately. Keep detailed handoff notes and Wine experiments in their existing files.
- Separate work sessions can share the same date. `IMPORTLOG^TMGCHNG1` groups their headings and bullets into one FileMan 22760 date entry per CPRS version. It skips identical records and updates changed descriptions and details in place.
- When the user asks to update the changelog, import it after saving the Markdown. With an empty version argument, the wrapper uses the first space-delimited token of the Win32 Debug `FileDescription` from `CPRS-Chart/CPRSChart.dproj`, as `ViewChangeLog` does in `fFrame.pas`. The importer files only the matching build section. To refresh another build, pass the exact version token shown on that section’s build line, including its date format.
- Use the approved direct-mode context and `IMPORTCPRS^TMGCHNG1`, which supplies the repository changelog path. If the M routine changed, ask the user to compile it and wait for confirmation before calling it. Check `RESULT(0)` for success and report the added, updated, and unchanged counts.

```bash
./codex_direct_ydb 'SET DUZ=168 DO DUZ^XUP(DUZ) DO IMPORTCPRS^TMGCHNG1("",.RESULT) ZWRITE RESULT'
```

## Environment

- Delphi 12 compilation must be run from inside the Windows Server session where Delphi is installed and licensed.
- The source tree is in the `vista` directory as `TMGCPRS_v30A_Delphi12`.
- In the Windows Server/Delphi session, the project is normally opened from `P:\vista\TMGCPRS_v30A_Delphi12`.
- From this Codex/Linux workspace, the same tree is mounted at `/mnt/WinPublic/vista/TMGCPRS_v30A_Delphi12`.
- Delphi logs may also refer to `F:\Shares\Public\vista\TMGCPRS_v30A_Delphi12`; treat that as the same source tree unless the user says otherwise.
- For authorized YottaDB/FileMan direct-mode work, use the user's approved FileMan context IEN: `DUZ=168`.
- Use the executable project-root wrapper `./codex_direct_ydb` for authorized direct-mode YottaDB work; it establishes the VistA environment and accepts quoted M commands. Do not use `runAV` for this work.
- `TMGAI001` is the user-maintained direct-mode interface. Its compiled entry points include `DUMPREC`, `LIST`, `DDFLDS`, and `ZWR`; the `fileman` skill documents their read-only use. `DDFLDS` accepts a FileMan file number or name and emits the VPE-style field layout. `ZWR` displays a requested raw global node/subtree; confirm before a top-level global because output can be extensive.

## Current Focus

- The user confirmed the pane handoff fix: moving Labs no longer hides the cover sheet in the opposite pane. Notes is restricted to the left pane pending verification of this workaround. Moving Notes between panes reproduced a tree restoration crash: VCL reparenting destroys the tree handle, and unregistered `TORTreeNode` is restored as `TTreeNode`; VCL streaming also omits its `StringData`, `Caption`, and `Tag`. A complete restoration fix remains deferred by the user.
- **Open in Separate Tab** uses the designer-backed `TfrmSnapshotTab` in `CPRS-Chart/TMG_Extra/fSnapshotTab.pas` and `.dfm`; the user built and tried the separate form. Its Close button is `btnCloseSnapshot` (a `TBitBtn`). The implementation captures the displayed HTML note or live HTML editor into an independent read-only browser on the opposite side. Multiple snapshot tabs have Close buttons and patient-transition cleanup; Notes is restricted to the left pane because moving its tree between panes triggers a VCL node-restoration failure. The user confirmed it compiles, runs, and appears to work as desired after restoring the project-unit order. The user found the banner effective but could not see the SVG background watermark. The right pane now auto-closes with the last snapshot only when snapshots originally opened it and no other right-side page was selected; the user reports the behavior seems to work as expected. Additional edge-case verification is listed in [plans.md](plans.md).
- Topics navigation offers to save active editor text before changing topics. The push button remains enabled; current-note sync offers same-day saved entries separately, initially unchecked. New-note push retrieves linked tables for selected topics; the user confirmed the tables appeared in the note. Verify save failure, same-day entries and duplicates, linked-table selection and failures, and later note parsing. See [changelog.md](changelog.md) and [plans.md](plans.md).
- Today's new tab order (Rx History after Orders; Topics before Pics), shared Reports/Imaging zoom-button order, and imaging-result alert routing to Imaging need a fresh build and runtime check. The renamed Imaging report selection fix and the Notes sign button for unsigned and Alerted Note entries were compiled and confirmed by the user.


- Current curated Topic display and related-table ergonomics are complete and
  user runtime-tested.  `rTopics.GetCuratedTopic` obtains the cached composite
  text for `fTopics.wbShowCurated`; the pane state persists under
  `frmTopics.CenterMiddleOpen`.  The right-browser linked tables use separate
  horizontal-scroll containers, no per-table vertical scrollbar, a bottom
  spacer row, and inline left-aligned Edit/Remove links.  Preserve this IE
  compatible HTML structure when revisiting `BuildTopicDataHTML`.
- Topic metadata migration is in progress. `PARSESCT2^TMGTIUP1` emits `TOPIC META` for every parsed topic, including a group list and all table names; `FILE1B^TMGTIUT5` synchronizes groups without creating a thread entry when there is no current-visit text.  Curated-cache acceptance separately controls ASSOCIATED TABLES synchronization, so an older note cannot replace a newer curated source's table links. `GROUP=A,B,...` replaces only the existing `GROUP=` token in topic User Data; other space-delimited tokens remain intact. `FIXALL2^TMGTOPIC` invokes metadata-only `FIXALL`, which resumes from `^TMG("TMP","FIXALL^TMGTOPIC",DFN)`.
- Dr. Dee thread parsing repair is complete and spot-checked after rebuilding all notes whose provider is Dr. Dee (`PROVIEN=83`). `HASPREDT^TMGTIUP3` now handles topic names longer than 30 characters by seeking the truncated FileMan B-index key and confirming the full name in the topic `.01` field. This lets `EXTRACTHREAD` reject a Dee carried-forward paragraph with no current-note date rather than filing it as a thread. Preserve Kevin (`PROVIEN=168`) behavior: an undated paragraph remains valid for a genuinely new topic.
- `FIXALL2` is running correctly but is not yet complete. It is safe to resume because `FIXALL` skips patients already recorded in its resume store. Preserve the user's correction for child-only `QUIET(TIUIEN)` entries: test `$DATA(QUIET(TIUIEN))`, then display it with `ZWR QUIET(TIUIEN,*)` rather than reading a possibly undefined scalar value. Recompile changed M routines before resuming because YottaDB executes their `.o` objects.
- Current Topics table work: `SET TABLE DATA` persists an independently edited table in file 22729 (using `.05` DATE WITHOUT DOCUMENT); `GETLASTTEXT^TMGTIUO5` can return that cache when there is no linked TIU document. The user compiled both changed M routines and runtime-confirmed that an edited table remains present after restarting CPRS. The FileMan `E`-flag rule for pointer values (leading backtick) is essential here.
- Current-note Topic sync is implemented and runtime-tested for Kevin-style `<LI>` topics, including insertion before the blank-line separator ahead of a table. `uHTMLNoteAnalysis` recognizes topic styles and `fNotes.InsertHTMLAtTopicEnds` modifies the live MSHTML DOM and attempts to preserve selection and scroll position. It finds all `<U>` elements, limits matches to HPI, and recognizes Dee's `* ` paragraph style; Dee-style runtime verification remains useful.
- New topic entries created while editing a note use the active note date rather than the selected visit; modified entries are selected for sync when their entry date matches the active note date. Pending new entries are collected without an additional same-date filter. Existing edits are appended as text, not used to replace historical text. Selected table changes can be synchronized to the active note; verify insertion and replacement edge cases when revisiting this path.
- The DOM insertion routine searches for the end of the visible topic narrative before its table or terminal breaks, preserving existing separator breaks rather than adding a second pair. It falls back to the earlier topic-end behavior when the text anchor cannot be found. Date-prefix detection examines visible text, including dates split by HTML markup. The user confirmed the result works for Kevin-style notes; verify Dee-style and edge cases when convenient.
- `GLOBAL_HTMLTemplateDialogsMgr.SyncFromHTMLDocument` remains post-insertion embedded-dialog bookkeeping. Pending topics have a blue text bullet; successfully pushed entries have a session-only green bullet, unless another change remains pending. Deleting a topic entry removes its own pending/pushed status. The right pane open/closed state is saved, New/Edit focus the editor, successful current-note sync displays confirmation, and Prev/Next navigate visible topics. The user confirmed the temporary **Show only selected** topic sublist works; **Show all** restores the list, and patient changes clear the sublist. `lblFMDT` was removed after that verification and still needs a fresh build/runtime check.
- `CPRS-Chart\TMG_Extra\uMumpsData.pas` is a newly added JSON-backed MUMPS-tree wrapper; `TJSONObject` cannot be inherited because Delphi 12 seals it. It uses reserved `$value` keys for nodes having both a value and descendants. Public operations now include default value access (`Data[['a', 'b']]`), `Order`, `DataStatus` (M `$DATA` values), `Kill`, `Node`, and deep `Merge`, e.g. `Destination.Merge(['patient'], Source.Node(['contact']))`. See project-root [examples.txt](examples.txt). This new unit is exempt from the normal `//kt` / `//codex` source-marker convention per the user's instruction. It compiles successfully in the Windows IDE; it has not yet had a practical use.
- Completed Topics/UI milestones, the historical thread rebuild, report aggregation, note-performance work, and the PNG transparency repair are recorded in [changelog.md](changelog.md), not here.

## Build and Verification

- Compilation must run in the licensed Windows Delphi IDE. The installed edition reports: `This version of the product does not support command line compiling.`
- For a new compile failure, the user saves fresh IDE output to `CPRS-Chart\build_errors.txt`; inspect it and fix the reported blockers incrementally. Do not treat an older log as an active failure.
- If compiler output disagrees with disk contents, suspect stale Delphi editor buffers and have the IDE reload them.

## Important Constraints

- Do not edit files under `D:\Embarcadero\...`. Those paths are installed Delphi/package sources and should only be read for comparison or copied from intentionally.
- Keep edits in this workspace: `P:\vista\TMGCPRS_v30A_Delphi12`.
- The active topic server routine is /opt/worldvista/EHR/p/TMGTOPIC.m. Edit it only when the user explicitly requests server work; keep it LF-terminated because it is a Linux M source file.
- After editing `TMGTOPIC.m`, Codex may compile it through the project wrapper with `./codex_direct_ydb 'ZLINK "TMGTOPIC"'`. Check for compiler errors before calling changed entry points. For other M routines, ask the user to compile and wait for confirmation.
- For FileMan FDA writes made with the external-input `E` flag, pass pointer IENs in external form with a leading backtick (for example, `` `74592 ``); do not pass a bare internal IEN. Non-pointer external values such as `NOW` remain appropriate.
- Native VistA M routines under `/opt/worldvista/EHR/r/` are read-only: they may be inspected for behavior and RPC contracts, but must not be modified. The user may explicitly authorize an edit there under special circumstances.
- Never run `MUPIP RUNDOWN` or any database-maintenance, repair, or manipulation command. Do not invoke live M routines/RPCs for testing when they could write or otherwise mutate database globals; keep database work read-only unless the user explicitly directs a specific database operation.
- Never create, modify, disable, or delete database data or records without the user's explicit permission for that specific operation. Tool or command escalation approval is not database authorization. Before a permitted write, state the exact target record and fields in user-facing commentary, and show the direct-mode M write command itself; do not hide database writes inside a script.
- The RPCBroker talks to a server expecting single-byte character strings. Be careful around Broker/RPC payload paths; do not casually convert wire data to Unicode/multibyte behavior.
- Windows filesystem/API path fixes may use `string`/`PChar`; byte-oriented RPC/file-transfer payloads should stay `AnsiString`/`AnsiChar` unless deliberately changed.
- Leave Delphi `__recovery` folders alone and ignore them unless the user explicitly asks to clean them.
- Many Delphi source files are ANSI encoded. `apply_patch` may fail on them with invalid UTF-8; use encoding-preserving PowerShell edits only when necessary.
- The git tree was intentionally baselined locally on 2026-07-24. In this Linux-mounted workspace, plain `git ...` may fail with a dubious ownership error. Prefer `git -c safe.directory=/mnt/WinPublic/vista/TMGCPRS_v30A_Delphi12 ...` for status/log commands. Do not assume the tree is clean; the user may have several days of local changes that are not yet committed.
- For future Delphi/Pascal source edits, append `//kt //codex <date>` at the end of every modified source line, e.g. `//kt //codex 7/30/26`.
- When commenting out a complete prior code block and replacing it, precede the old commented block with `//kt //codex <date> -- prior code below --`; mark the first and last lines of the new block with `//kt //codex <date> -- begin mod --` and `//kt //codex <date> -- end mod --` instead of tagging every line in that block.
- If adding an entirely new Delphi/Pascal function or procedure, do not tag every line inside it. Instead, put `//kt //codex added entire function <date>` or `//kt //codex added entire procedure <date>` on the line immediately below the declaration.
- For future Delphi/Pascal source edits, when removing a line, leave the old line in place as a comment using this pattern: `//kt //codex original --> <old code>`.
- Use compact explicit-block Pascal formatting for all control flow. Every `if`, `else`, `for ... do`, and `while ... do` body must have `begin`/`end`, including a one-statement body. Put the opening keyword on the control-flow line, such as `if Condition then begin` and `for Index := 0 to Count - 1 do begin`. Write alternatives as `end else begin`, with all three keywords on the same line.

## Git Workflow

This is a copied Delphi 12 porting tree. The production/source tree exists elsewhere. Its GitHub remote is `git@github.com:kdtop/TMG-CPRS.git`; this port uses the `delphi12` branch, which tracks `origin/delphi12`. The older compiler version remains on GitHub `master`; do not move `master` as part of Delphi 12 checkpoint work.

Check live Git status and log for the latest checkpoint rather than assuming the tree is clean. Earlier checkpoints and dated status are in [changelog.md](changelog.md).

Important Git workflow:

1. Before a new work session, run `git -c safe.directory=/mnt/WinPublic/vista/TMGCPRS_v30A_Delphi12 status --short`.
2. Review the current modified/untracked files before assuming anything is accidental.
3. A Git snapshot request always means a full snapshot of the CPRS repository. Review the branch and upstream, then use `git add -A` from the repository root to include all tracked changes, deletions, and unignored new files, including changes outside the current task. Honor Git ignore rules. Commit the snapshot locally and push `delphi12` to GitHub. Preserve `master`.
4. Expect normal future edits to show as `M`/modified until they are committed; do not assume a dirty tree means a bad state.
5. Do not use `git reset --hard` or revert broad generated-file changes unless the user explicitly asks.
6. For commits made outside a requested snapshot, do not assume they have been pushed; local commits remain local until `git push`.

## Editing and Compatibility Notes

- Preserve existing file encodings and byte-oriented Broker/image-transfer behavior. Avoid broad Unicode or encoding rewrites.
- `convert_ansi_to_utf8.sh` converts Windows-1252 Delphi source to UTF-8 and creates `.bak` backups. Use cautiously; conversion can expose character-set compatibility issues.
- Never repeat the broad automated unused-local cleanup that damaged Pascal declaration blocks. Work in small, manually reviewed scopes.
- In Delphi class declarations, put all fields before any method or property in the same visibility section. Before adding a procedure or function, find the last field in that section and add the method below it. Check the entire section for fields after the new declaration. This prevents Delphi's "Field definition not allowed after methods or properties" compiler error.
- Preserve the user's manual `FastAssign`/`FastAddStrings` rewrites and designer-generated event signatures; read current code before changing them.
- Do not reintroduce Delphi `[Ref]` on public string helpers casually; it previously caused runtime instability.
- `THtmlObj` now descends from `TWebBrowser`; the active EmbeddedED implementation has been removed. Historical references do not establish a current dependency.
- Prefer `then begin` on one line in `fNotes.pas`. The user's tag-removal exception applied only to the completed formatting pass; normal change-marker conventions remain in effect.
- `TMG_Extra\fTopics.pas` is also a user-designated clean, untagged source file. Do not reintroduce `//kt`/`//codex` markers there unless the user specifically requests them.
- If an earlier Codex change lacks its marker, add it when revisiting that line.

## Next Session Start

1. Read the current source and inspect Git status before editing.
2. The current-note Topic sync is a good baseline. If revisiting it, test Dee's `* ` paragraph style, a topic without a terminal `<BR>`, and date/separator handling. Existing edits are appended rather than replaced; inspect the separate handling of new and edited entry dates before changing it.
3. Let the current metadata migration finish. If it must be restarted, re-read live `TMGTIUP1.m`, `TMGTIUT5.m`, and `TMGTOPIC.m`; compile their `.o` files; then use the `FIXALL` resume store to continue and validate groups/tables on representative KST and MDT notes.
4. Verify the latest cached-curated-text carry-forward change and downstream note parsing; see [plans.md](plans.md). Preserve pending state on failures and do not add a server macro action.
5. `TMumpsDataObject` compiles successfully but has not yet had a practical use; validate its behavior when it is first needed.
6. Reversible topic linking is deferred by the user; the motivation, design considerations, and rebuild concerns are in [plans.md](plans.md). Follow the user's current request and consult [changelog.md](changelog.md) for completed history.

## HTMLEdit Streamlining Idea

The HTMLEdit area is now a smaller post-cut stack centered on a local wrapper plus a few supporting units:

- Main local wrapper: `CPRS-Chart\TMG_Extra\HTMLEdit\TMGHTML2.pas`
- `THtmlObj` is currently declared as `class(TWebBrowser)`.
- The merged `//kt //codex From EmbeddedED` section inside `TMGHTML2.pas` is the main place where inherited `EmbeddedED` behavior was inlined.
- Supporting current units include `MSHTMLEvents.pas`, `uHTMLDlgObjs.pas`, and `uHTMLTemplateFields.pas`.
- The best orientation docs for this area are `docs\EMBEDDEDED_CUT_PLAN.md` and `docs\EMBEDDEDED_DEPENDENCY_MAP.md`.

CPRS still mostly depends on `THtmlObj` as an abstraction. Common call sites use:

- creation: `THtmlObj.Create(...)`
- text/html load/save: `Text`, `Clear`
- edit state: `KeyStruck`
- selection/caret: `SelText`, `InsertHTMLAtCaret`, `MoveCaretToPos`
- simple formatting/edit commands: `ToggleBold`, `ToggleItalic`, colors, paste, send keys
- DOM helpers: `GetElementById`, class/tag searches, style/script helpers
