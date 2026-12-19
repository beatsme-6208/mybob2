# Build Log -- S561-S565 (md only)
[2026-12-19 09:00:27] START  S561 SGM632-Business-Rules-Wiki.md
[2026-12-19 09:02:28] DONE   S561 SGM632-Business-Rules-Wiki.md
[2026-12-19 09:02:29] START  S561 SGM632-User-Stories.md
[2026-12-19 09:03:37] DONE   S561 SGM632-User-Stories.md
[2026-12-19 09:03:37] START  S561 SGM632-ERD.md
[2026-12-19 09:04:44] DONE   S561 SGM632-ERD.md
[2026-12-19 09:04:45] START  S561 SGM632-Complete-Functional-Specification.md
[2026-12-19 10:34:19] DONE   S561 SGM632-Complete-Functional-Specification.md
[2026-12-19 10:34:19] START  S562 SGM609-Business-Rules-Wiki.md
[2026-12-19 11:01:39] DONE   S562 SGM609-Business-Rules-Wiki.md
[2026-12-19 11:01:39] START  S562 SGM609-User-Stories.md
[2026-12-19 11:02:26] DONE   S562 SGM609-User-Stories.md
[2026-12-19 11:02:26] START  S562 SGM609-ERD.md
[2026-12-19 11:03:05] DONE   S562 SGM609-ERD.md
[2026-12-19 11:03:05] START  S562 SGM609-Complete-Functional-Specification.md
[2026-12-19 17:52:38] DONE   S562 SGM609-Complete-Functional-Specification.md
[2026-12-19 17:52:38] START  S563 SGM585-Business-Rules-Wiki.md
[2026-12-19 17:57:14] DONE   S563 SGM585-Business-Rules-Wiki.md
[2026-12-19 17:57:15] START  S563 SGM585-User-Stories.md
[2026-12-19 17:58:14] DONE   S563 SGM585-User-Stories.md
[2026-12-19 17:58:14] START  S563 SGM585-ERD.md
[2026-12-19 17:59:13] DONE   S563 SGM585-ERD.md
[2026-12-19 17:59:13] START  S563 SGM585-Complete-Functional-Specification.md
[2026-12-19 18:35:23] DONE   S563 SGM585-Complete-Functional-Specification.md
[2026-12-19 18:35:23] START  S564 SPM227-Business-Rules-Wiki.md
[2026-12-19 18:38:14] DONE   S564 SPM227-Business-Rules-Wiki.md
[2026-12-19 18:38:14] START  S564 SPM227-User-Stories.md
[2026-12-19 20:25:13] DONE   S564 SPM227-User-Stories.md
[2026-12-19 20:25:13] START  S564 SPM227-ERD.md
[2026-12-19 20:26:51] DONE   S564 SPM227-ERD.md
[2026-12-19 20:26:51] START  S564 SPM227-Complete-Functional-Specification.md
[2026-12-19 20:35:12] DONE   S564 SPM227-Complete-Functional-Specification.md
[2026-12-19 20:35:12] START  S565 SXM517-Business-Rules-Wiki.md
[2026-12-19 20:38:31] DONE   S565 SXM517-Business-Rules-Wiki.md
[2026-12-19 20:38:32] START  S565 SXM517-User-Stories.md
[2026-12-19 21:03:06] DONE   S565 SXM517-User-Stories.md
[2026-12-19 21:03:06] START  S565 SXM517-ERD.md
[2026-12-19 21:04:58] DONE   S565 SXM517-ERD.md
[2026-12-19 21:04:58] START  S565 SXM517-Complete-Functional-Specification.md
[2026-12-19 21:14:32] DONE   S565 SXM517-Complete-Functional-Specification.md

---

## 8. Batch Report -- S561-S565

### 8.1 Per-Module Deliverables

| S No | Module (program) | Wiki (bytes) | User Stories (bytes) | ERD (bytes) | FS (bytes) | Auth pattern | Top findings | Not-found deps |
|---|---|---|---|---|---|---|---|---|
| S561 | Pymt Statement Generation Date Enq (SGM632 via SGM632CL) | 12681 | 6680 | 5614 | 32644 | None in CLP (no SGM580, no GETUSR); menu + IBM i object authority | 14044 change defaults search month to 0; 020517 CLP date chain commented out (999999 fixed); SST979 title branch commented out (blank title); page size 14; X returns month/day only in menu mode | SGMPTB (PF def); SPM649, SEN500, SST979 (name references only) |
| S562 | Admin Charge Generation Date Enq (SGM609 via SGM609CL) | 9702 | 5488 | 4689 | 26560 | None in CLP (no SGM580, no GETUSR); menu + IBM i object authority | Sentinel 999999 menu mode; caller-mode indicator 61 changes DSPF attributes only (hard disable not provable); start month resolves to 0 (13062 change; header comment stale) | SGMACT (PF def) |
| S563 | Teacher Payroll/Royalty Dates Enquiry (SGM585 via SGM585CL) | 9950 | 6142 | 5545 | 29683 | SGM580 group SCH, MINLVL 1, PRGNM SGM585 | CLP passes current system YM (12062 change); SGMTRD.pf staged; per-line SCHUSR teacher name lookup; X selection ends with no return value; RPG header comment stale | None |
| S564 | GIRO eDDA Confirmed A/C Enquiry (SPM227 via SPM227CL) | 15892 | 8045 | 10014 | 45503 | None in CLP (no SGM580, no GETUSR); menu + IBM i object authority; user-school default via MENUPRF/SCHUALL1 | Default key mode 3 (Waiting List Class School at user's school); status filter default E (TBLF04/SWGSTS); S selection calls SST604 (29032 change); X returns student/type/batch only in caller mode; Cmd04/Cmd05/roll handlers commented out; page size 11 | SSTWGHL1, SSTWGHL2, SSTWGD (PF defs); SPM775 (commented-out call) |
| S565 | Examination Fee Enquiry (SXM517 via SXM517CL) | 11453 | 4923 | 7875 | 41715 | SGM580 group SCH, MINLVL 1, PRGNM SXM517 (in CLP) | Fee shown = sum of 4 fee components + GST (OPTIONS 7503 + INVDAT + GETGST) only when record GST flag N/blank (Y/A inclusive); status filter default A (091215); rollup re-runs positioning routine (reloads from top, flagged as quirk); education user number passed but unused in staged RPG; page size 14 | SGMEXF, SGMGRDL1 (PF defs) |

### 8.2 Per-Document Durations (from START/DONE log entries above)

| Module | Business Rules Wiki | User Stories | ERD | Complete FS |
|---|---|---|---|---|
| S561 (SGM632) | 00:02:01 | 00:01:08 | 00:01:07 | 01:29:34 |
| S562 (SGM609) | 00:27:20 | 00:00:47 | 00:00:39 | 06:49:33 (spans session interruptions) |
| S563 (SGM585) | 00:04:36 | 00:00:59 | 00:00:59 | 00:36:10 |
| S564 (SPM227) | 00:02:51 | 01:46:59 (spans a session interruption) | 00:01:38 | 00:08:21 |
| S565 (SXM517) | 00:03:19 | 00:24:34 | 00:01:52 | 00:09:34 |

### 8.3 Batch Totals

- Batch wall-clock total: 2026-12-19 09:00:27 to 2026-12-19 21:14:32 = 12:14:05
  (includes session interruptions; active writing time is considerably less).
- Documents written: 20 (5 modules x 4 files each).
- Total bytes: S561 57619; S562 46439; S563 51320; S564 79454; S565 65966; batch total 300798.

### 8.4 Missing-Source Summary (across S561-S565)

Not found (definitions not staged; usage confirmed in RPG):
- SGMPTB (S561), SGMACT (S562), SSTWGHL1 / SSTWGHL2 / SSTWGD (S564),
  SGMEXF / SGMGRDL1 (S565).
Name references only (no call in staged source): SPM649, SEN500, SST979 (S561).
Commented-out call (target not staged): SPM775 (S564).
No module is blocked by a missing dependency; all findings are documented
from the staged source, with unprovable items marked
"Unable to determine from source code." or equivalent in the documents.
