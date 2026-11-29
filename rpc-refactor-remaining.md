# Remaining direct Broker conversions

## Restart guide

See [HANDOFF.md](HANDOFF.md) for project instructions. The goal is to move routine application RPCs onto the wrappers in [ORNet.pas](CPRS-Lib/ORNet.pas) and have callers consume their own results. This consolidates broker access ahead of future busy checking. The wrappers still use the shared broker synchronously.

- Use `rg -ni` for the routine name and RPC name. Read the active implementation and all callers, including UI callbacks and any code that reads broker results after the routine returns. Search by name because the inventory line numbers can drift.
- Use `tCallV(Dest, RPC, Args)` for lists. Pass an existing caller-owned `TStrings` when it can receive the response directly. For parsing, allocate a local `BrokerResults: TStringList`, read from it, and free it in `finally`. When a function returns the shared broker list, give it a `Dest: TStrings` parameter and update the declaration, implementation, and all callers together. See `rCore.SubSetOfProviders` and `rConsults.GetDefaultReasonForRequest`.
- Use `sCallV(RPC, Args)` when the caller needs just row zero and an empty string is the right response to zero rows. Use `CallV` when no caller consumes the result. Implement existing error-handling TODOs using the RPC's own status format. See `rLetters.GetLetterList` for a `-1^message` status row.
- Preserve the RPC name, argument order and types, list subscripts, result transformations, and empty-result behavior. Pass a `TStrings` argument for ordinary sequential lists. For named or sparse subscripts, use a local `TParamRecord` from `TRPCB`, set `PType`, populate `Mult`, pass it in the argument array, and free it in `finally`. See `rTemplates.UpdateTIURec`. Verify parameter gaps and literal versus reference values against `SetParams` before converting manual broker setup.
- Finish and verify one related group at a time. Follow the Pascal edit markers in `HANDOFF.md`, check callers and whitespace, then remove completed entries here. Record completed batches and build results in the [changelog](changelog.md). If a case needs coordinated changes or a new pattern, leave it in the inventory with a short explanation and continue. Paged writes and byte-oriented transfers are examples.

## Inventory scope

The inventory covers active units reachable through the [CPRSChart project](CPRS-Chart/CPRSChart.dproj) and its [program file](CPRS-Chart/CPRSChart.dpr), including wrapper calls whose callers still read shared Broker results. Archived forms, recovery files, unrelated demo projects, and other sources outside the dependency graph are excluded. Conditional Broker and DLL paths are marked for review in the Windows build configuration.

`CPRS-Lib/ORNet.pas` owns the wrapper implementation. The reachable Broker package sources in `BDK50`, including `Trpcb.pas`, `CCOWRPCBroker.pas`, `Loginfrm.pas`, `SelDiv.pas`, and `VCEdit.pas`, implement transport, login, context, or verification services. Review those only as part of Broker infrastructure work.

Use routine names for searches. The user confirmed the Windows Delphi build passed for the vitals batches. Runtime verification is pending.

## Remaining access to the shared RPCBrokerV

`ORNet` owns the shared Broker and currently declares `RPCBrokerV` in its public interface. Keeping `ORNet` in a unit's `uses` clause will still work if the variable moves into `ORNet`'s implementation and the public wrappers stay available. For example, `fNotes.pas` uses `CallV`, `sCallV`, and `tCallV`. Its old references to the variable are in comments. The following CPRS callers still need attention before the variable can become private.

| Unit | Current access and rationale |
| --- | --- |
| [`fFrame.pas`](CPRS-Chart/fFrame.pas) | `FormCreate` assigns the CCOW contextor, shows the Broker's connection error in the login retry dialog, restores the CPRS context after the Event Capture authorization check, and reads the server name for the caption. `UpdateECSParameter` and `ValidECSUser` use the authenticated session's connection and user information and perform a quiet Event Capture context check. `ExpandCommand` supplies the server and port for external tool macros. The Event Capture launcher calls `GetAppHandle(RPCBrokerV)` and passes the resulting handle string to the external process. `ctxContextorCommitted` and `CheckForDifferentUser` query CCOW user state in builds with CCOW enabled. `ORNet` could perform these operations internally and return the needed values, including the Event Capture handle string. |
| [`uTMGVitalsBridge.pas`](CPRS-Chart/TMG_Extra/uTMGVitalsBridge.pas) | `TMG_VitalsViewDLG`, `TMG_VitalsEnterDLG`, and `TMG_LatestVitalsList` give the Vitals adapter the shared Broker so it can use the logged-in CPRS session. `InitVitalsBroker` sets the Broker's parameter and result clear flags. The latest-vitals path saves and restores those flags. The view restores the CPRS context on exit. See the possible CPRS-only conversion below. |
| [`fMHTest.pas`](CPRS-Chart/fMHTest.pas) | `SaveMHTest`, `RemoveMHTest`, and `TfrmMHTest.CallMHDLL` pass the actual Broker instance to the Mental Health DLL and restore the CPRS context afterward. An internal adapter could supply the instance and restore context while preserving the existing DLL entry point signatures. |
| [`uEventHooks.pas`](CPRS-Chart/uEventHooks.pas) | `TCPRSBroker.CallRPC` applies the COM caller's RPC version, parameters, and clear flags, captures its results, and restores the CPRS Broker state. The empty-name path clears results. `DebugMode`, `Port`, `Server`, and `Initialize` also read Broker properties for the automation interface. An `ORNet` operation could own the state save and restore while preserving how the COM interface behaves. |

### Possible CPRS-only Vitals conversion

Most in-process Vitals calls already pass through [`uGMV_Engine.CallRPC`](CPRS-Chart/TMG_Extra/tmg-vitals/VitalsUtils/uGMV_Engine.pas), which uses [`fROR_PCall.CallRemoteProc`](CPRS-Chart/TMG_Extra/tmg-vitals/ROR/fROR_PCall.pas) and the injected Broker's `lstCall`. The injected Broker and the DLL and standalone-oriented branches let different hosts supply their own session. The in-process bridge uses the same `OR CPRS GUI CHART` context as the rest of CPRS.

A moderate refactor could route the common engine path through `ORNet.tCallV`, convert `SubSetOfFile` separately for hospital-location paging, and remove the shared Broker setup from the bridge. The bridge would still open the dialogs and pass patient and encounter data. Preserve literal and reference parameters, one-based list keys, and the Vitals handling of silent calls, empty replies, and save errors. Hospital-location paging always sends the search text as a literal. Test opening the view and encounter entry, paging locations, saving a measurement, and handling a rejected save in Windows Delphi before treating the change as complete.

### Related declarations and other projects

- [`uVitals.pas`](CPRS-Chart/Vitals/uVitals.pas) declares legacy Vitals DLL procedure types with a parameter named `RPCBrokerV`. That parameter name does not refer to the shared variable. Preserve the DLL signatures while they are in use.
- [`fAnticoagulator.pas`](CPRS-Chart/TMG_Extra/AnticoagMgmtTool/fAnticoagulator.pas) declares a separate form-owned `RPCBrokerV` component in its DFM. The old startup error handling that references it is commented out.
- [`DedicatedImageUploader.dpr`](CPRS-Chart/TMG_Extra/DedicatedImageUploader.dpr) uses [`fDedicatedImageUploaderMain.pas`](CPRS-Chart/TMG_Extra/fDedicatedImageUploaderMain.pas), which still reads the shared Broker for login retries and context setup. Check that project if it is still built with the same `ORNet`.

## Remaining verification

- Smoke-test the vitals adapter and Broker integration batch, including opening the vitals view and direct encounter entry on a fresh session, forward and reverse location paging, saving measurements, and the latest vitals refresh. Check valid, empty, and error replies, including an entry transport failure. Verify the CPRS context when returning from the vitals view and from Mental Health.
- Exercise the cover-sheet timer with and without interactive reminders, Anticoagulation service-connected disabilities, PIV user linking, and connected and disconnected date and time controls. Test COM automation with both settings of the clear flags and confirm that the previous RPC name, parameters, and results are restored. Exercise Event Capture and CCOW in configurations that enable them.
- Smoke-test the CPRS vitals grid and memo, including preset and custom date ranges, grid and chart refresh, and the detail reports for a selected day and for a selected vital over the visible chart range. Include a date range with no measurements.
- Build the web tab and options batch in Windows Delphi. Verify startup, server option reads and writes, the local INI fallback, and default handling for an empty server reply. The frame currently exits before the URL lookup. Exercise the URL helper directly if validating available, unavailable, and empty replies.
- Build the messenger batch in Windows Delphi. Smoke-test the demo and client dialogs, follow-up and lab-order messages, and the single-note Save and Send path. Check multiline messages, the note flag and patient DFN, and success, error, and empty replies.
- Build the image upload and verification batch in Windows Delphi. Smoke-test manual uploads with and without TIU links, long descriptions, full-size and thumbnail transfers, and scanned-note creation, autosign, and verification. Check empty or error replies during patient lookup, blank-note creation, image linking, and autosign.
- Build the patient photo, image list, and barcode batch in Windows Delphi. Smoke-test patients with and without photos, media HTML and its fallback, notes with addendum images and long descriptions, and barcode creation and decoding with multi-chunk images and error replies.
- Build the lab entry and PDF upload batch in Windows Delphi. Smoke-test lab picker paging, panel components, specimen defaults, successful and failed lab posts with field help, prior diagnosis ordering and filtering, and PDF uploads including cancellation and file-open errors.
- The patient document search and FileMan query batch compiled successfully in Windows Delphi. Smoke-test search launch, status polling, forward and reverse picker paging, clear-on-close, empty and error replies, and record and note previews.
- Smoke-test the earlier conversions in `rTMGRPCs.pas`, `rMisc.pas`, `rReminders.pas`, `rTIU.pas`, and their callers, including the FileMan, patient administration, and notes batches.
- The Orders, signing, billing, and e-prescribing batch compiled successfully in Windows Delphi. Smoke-test treatment-factor replies and copay flags, non-VA medication selection, HTML order sets including multiline values, schedule messages, original-order lookup, both digital signing paths, PIV linking, and eRx order, alert, and pullback flows.
- Test new-record IEN mapping, the first subrecord in the tree, demographic reads and saves, FileMan errors, patient add and duplicate handling, ADT movements including discharge, and electronic signature changes.
- Test per-child template save errors, flag popups and linked notes, reminder lists and reports, and report settings across repeated opens.
- Verify that new Anticoagulation notes use the shared `rTIU.SetText` backup and paging with `Suppress = 1`.
