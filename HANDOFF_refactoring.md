# CPRS Delphi 12 handoff

At session start, check Git status for the files in scope. Use `git -c safe.directory=/mnt/WinPublic/vista/TMGCPRS_v30A_Delphi12 status --short -- <paths>`. Review relevant diffs. Check the latest commit and full status when preparing a snapshot. A requested snapshot means reviewing and committing intentional changes, then pushing `delphi12` to `origin`. Leave `master` alone.

- **RPC refactor** — At the start of each session, read [rpc-refactor-remaining.md](rpc-refactor-remaining.md) for restart guidance, the remaining work, and pending verification. Keep each producer and its callers in the same batch. Keep the inventory current and record completed batches and Delphi build results in the [changelog](changelog.md).
- **Build** — Open [CPRSChart.dproj](CPRS-Chart/CPRSChart.dproj) in the licensed Windows Delphi IDE at `P:\vista\TMGCPRS_v30A_Delphi12`. Use fresh `CPRS-Chart/build_errors.txt` output. If it disagrees with disk, reload the IDE buffers.
- **Pascal** — Preserve encodings, single-byte Broker and file-transfer payloads, manual `FastAssign`/`FastAddStrings` rewrites, and designer event signatures. Use explicit blocks with `then begin`, `do begin`, and `end else begin` on the same line. Leave `__recovery` and installed Delphi sources alone.
- **Source markers** — Append `//kt //codex <date>` to changed lines. Keep removed lines as `//kt //codex original --> <old code>`. For replacement blocks and new routines, use the block or routine markers under **Important Constraints** in the [backup](handoff_backup.md#important-constraints). Keep `fTopics.pas` and `uMumpsData.pas` untagged.
- **VistA** — For server or FileMan work, follow **Environment** and **Important Constraints** in the [backup](handoff_backup.md#environment), including authorization, read-only defaults, and user compilation of changed M routines.

See [plans.md](plans.md) for follow-ups, [changelog.md](changelog.md) for dated updates, and the [original handoff](handoff_backup.md) for prior project details.
