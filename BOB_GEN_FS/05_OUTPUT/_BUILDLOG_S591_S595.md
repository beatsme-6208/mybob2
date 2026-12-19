# Build Log -- S591-S595 Documentation Batch (md only)
[2026-12-19 08:57:34] START  S591 SST572-Business-Rules-Wiki.md
[2026-12-19 10:33:34] DONE S591 SST572-Business-Rules-Wiki.md
[2026-12-19 10:33:34] START  S591 SST572-User-Stories.md
[2026-12-19 10:34:58] DONE S591 SST572-User-Stories.md
[2026-12-19 10:34:58] START  S591 SST572-ERD.md
[2026-12-19 11:01:37] DONE S591 SST572-ERD.md
[2026-12-19 11:01:37] START  S591 SST572-Complete-Functional-Specification.md
[2026-12-19 17:54:23] DONE S591 SST572-Complete-Functional-Specification.md
[2026-12-19 17:54:23] START  S592 SST580-Business-Rules-Wiki.md
[2026-12-19 17:58:56] DONE S592 SST580-Business-Rules-Wiki.md
[2026-12-19 17:58:56] START  S592 SST580-User-Stories.md
[2026-12-19 18:00:08] DONE S592 SST580-User-Stories.md
[2026-12-19 18:00:08] START  S592 SST580-ERD.md
[2026-12-19 18:01:32] DONE S592 SST580-ERD.md
[2026-12-19 18:01:32] START  S592 SST580-Complete-Functional-Specification.md
[2026-12-19 18:35:48] DONE S592 SST580-Complete-Functional-Specification.md
[2026-12-19 18:35:48] START  S593 SST902-Business-Rules-Wiki.md
[2026-12-19 18:37:10] DONE S593 SST902-Business-Rules-Wiki.md
[2026-12-19 18:37:10] START  S593 SST902-User-Stories.md
[2026-12-19 18:37:58] DONE S593 SST902-User-Stories.md
[2026-12-19 18:37:58] START  S593 SST902-ERD.md
[2026-12-19 20:24:11] DONE S593 SST902-ERD.md
[2026-12-19 20:24:11] START  S593 SST902-Complete-Functional-Specification.md
[2026-12-19 20:30:05] DONE S593 SST902-Complete-Functional-Specification.md
[2026-12-19 20:30:05] START  S594 SST582-Business-Rules-Wiki.md
[2026-12-19 20:35:13] DONE S594 SST582-Business-Rules-Wiki.md
[2026-12-19 20:35:13] START  S594 SST582-User-Stories.md
[2026-12-19 20:36:10] DONE S594 SST582-User-Stories.md
[2026-12-19 20:36:10] START  S594 SST582-ERD.md
[2026-12-19 20:38:06] DONE S594 SST582-ERD.md
[2026-12-19 20:38:07] START  S594 SST582-Complete-Functional-Specification.md
[2026-12-19 21:07:34] DONE S594 SST582-Complete-Functional-Specification.md
[2026-12-19 21:07:34] START  S595 SST864-Business-Rules-Wiki.md
[2026-12-19 21:10:17] DONE S595 SST864-Business-Rules-Wiki.md
[2026-12-19 21:10:17] START  S595 SST864-User-Stories.md
[2026-12-19 21:11:02] DONE S595 SST864-User-Stories.md
[2026-12-19 21:11:02] START  S595 SST864-ERD.md
[2026-12-19 21:13:06] DONE S595 SST864-ERD.md
[2026-12-19 21:13:06] START  S595 SST864-Complete-Functional-Specification.md
[2026-12-19 23:34:51] DONE S595 SST864-Complete-Functional-Specification.md

---

## 8. Batch Report -- S591-S595 (md only)

Completed: 2026-12-19 (local time). 5 modules x 4 Markdown deliverables = 20
files. No .docx, no images, no web rendering, no AS/400 access.

### 8.1 Per-Module Summary

| S No | Module | BR Wiki (bytes) | User Stories (bytes) | ERD (bytes) | FS (bytes) | Auth pattern |
|---|---|---|---|---|---|---|
| S591 | To Inform Urgent Matters - By Cls (SST572) | 15278 | 6621 | 7295 | 28173 | SGM580 'SCH' lvl 1 (CLP) + SGM527 school check |
| S592 | To Inform Urgent Matters By Tchr# (SST580) | 16641 | 6376 | 7836 | 28578 | SGM580 'SCH' lvl 1 (CLP) + SGM527 school check |
| S593 | SMS Store Maintenance (SST902) | 10345 | 4483 | 3680 | 18736 | No CLP staged; no auth call in source -- menu + object authority only |
| S594 | To Inform Lesson Delay By Sch/Course (SST582) | 14813 | 6169 | 6169 | 25583 | SGM580 'SCH' lvl 1 (CLP) + SGM527 school check |
| S595 | School SMS Enquiry (SST864) | 13921 | 4356 | 4933 | 22181 | Bare CL wrapper (no auth call); in-program SCHUALL1 school scoping (290212) |

### 8.2 Top Findings per Module

- **S591 SST572:** Template #33 hard-coded; student-own then household
  (F/M/G) phone cascade with '+65' + CHKMBL rule; age-limit filter exists
  only as commented code (16074C); future-start students now included
  (180420); per-run WRKLBL/WRKFIL staged to SST951.
- **S592 SST580:** Largest program of the batch (1060L); teacher + course +
  date-range selection; audited-weekday exclusion via INVCAL -> WRKAUD
  (business policy undocumented in source); dual normal / on-demand
  (20072) listing path; 20-entry error table.
- **S593 SST902:** No-CLP module (stated per rule 10.4); CRUD over MKTSTE
  type 'S'; value-based before/after audit via CHG001 ('*END' closer);
  DEV500 lock warning/retry; ERR,8 text references a "Cmd 05" that does not
  exist on the staged screens (stale DDS text); these records feed GETPHN in
  S591/S592.
- **S594 SST582:** School+course variant with template #43 and no user text
  entry; different send program SST895 (vs SST951); WRKFIL second part
  written blank (contact block embedded in first text part); two
  error-index reuses found: missing template raises ERR,1 text, final
  no-selection check raises ERR,9 text.
- **S595 SST864:** Read-only two-level enquiry (MKTSMH batches + MKTSMD
  detail matching); bare CL wrapper with no auth call; SGM527 authority path
  commented out (16050C) and replaced by SCHUALL1 chain (290212); ERR,3 /
  ERR,10 inactive; mobile# column (YMDTEL) declared but never populated;
  student/payer type filter '1' = source 'C' only, '0' = not 'C' (26092).

### 8.3 Not-Found Dependencies (per module)

| Module | Not found (called programs / file definitions) |
|---|---|
| S591 | SST862, SST951, SGM602, CHKMBL (programs); all business file definitions (TBLSTR, SGMCLS/SGMCLJ/SGMCLJL1/SGMCCU, SSTMSX/SSTMST/SSTHHYL1, SSTMTML2, MKTSMT, MKTSTE, OPTIONS/OPTIONE, WRK* definitions) |
| S592 | SST862, SST951, SGM507, CHKMBL (programs); all business file definitions incl. INVCAL, STCMST, SGMC*, SGMCL*, SGMCLML1, SSTMTFL1, WRK* incl. WRKAUD |
| S593 | SST903 (program); TBLSTR, MKTSTE definitions, CHG001 log file |
| S594 | SST862, SST895, SGM526, SGM507, CHKMBL (programs); all business file definitions |
| S595 | SST865 (program); MENUPRF, SCHUALL1, TBLSTR, MKTSMH(L2), MKTSMD definitions; STTYPE / SMHSTS table contents |

Staged-and-confirmed utilities used: SGM580 (CTLSRC), DATE10, DAT507, DAT506,
DAT512, SGM525 (CTLSRC/_SUBPROGRAMS), MENUCTL (CTLSRC), TBLF03/TBLF04
(MMSRC), DEV500 (CTLSRC), CHG001, SGM527, SGM526, STC501, SST508, SST509,
SST604, SGM601, SGM663 (_SUBPROGRAMS). MBRGET/ADDMBR/ADDLFMBR/ZAPMBR have
staged copies but the source library is unconfirmed -- marked Not found per
the dependency availability rule.

### 8.4 Per-Document Durations (from START/DONE lines above)

| Module | Doc | Duration |
|---|---|---|
| S591 | Business-Rules-Wiki | 01:36:00 (spans session gap) |
| S591 | User-Stories | 00:01:24 |
| S591 | ERD | 00:26:39 |
| S591 | Complete-FS | 06:52:46 (spans connection-error gap) |
| S592 | Business-Rules-Wiki | 00:04:33 |
| S592 | User-Stories | 00:01:12 |
| S592 | ERD | 00:01:24 |
| S592 | Complete-FS | 00:34:16 |
| S593 | Business-Rules-Wiki | 00:01:22 |
| S593 | User-Stories | 00:00:48 |
| S593 | ERD | 01:46:13 (spans server-restart gap) |
| S593 | Complete-FS | 00:05:54 |
| S594 | Business-Rules-Wiki | 00:05:08 |
| S594 | User-Stories | 00:00:57 |
| S594 | ERD | 00:01:56 |
| S594 | Complete-FS | 00:29:27 |
| S595 | Business-Rules-Wiki | 00:02:43 |
| S595 | User-Stories | 00:00:45 |
| S595 | ERD | 00:02:04 |
| S595 | Complete-FS | 02:21:45 (spans inter-turn gap) |

Note: several intervals include session interruptions (connection reset,
server restart, watchdog/turn boundaries); they reflect wall-clock START to
DONE, not continuous authoring time.

### 8.5 Batch Totals and Missing-Source Summary

- First START: 2026-12-19 08:57:34; last DONE: 2026-12-19 23:34:51.
- Batch wall-clock total: 14:37:17 (including interruptions).
- 20/20 files written; all 4 documents per module present in the correct
  order (BR wiki, User Stories, ERD, Complete FS last with full embedded
  BR/US/ERD content).
- Missing source affecting the batch: 11 called programs not staged
  (SST862, SST865, SST895, SST951, SST903, SGM507, SGM526, SGM602, CHKMBL,
  plus the CHG001 log file destination) and all business physical-file
  definitions for the SMS family (MKTSMH/SMH*, MKTSMD, SSTMTML2, SGMCL*,
  SGMC*, SSTHHYL1, SCHUALL1, MENUPRF, WRK* work files). Where behaviour
  depended on unstaged source, the documents state "Unable to determine
  from source code."

*End of build log S591-S595.*
