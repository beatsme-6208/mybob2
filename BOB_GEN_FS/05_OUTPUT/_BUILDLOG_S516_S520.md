# Build Log -- S516-S520 batch (Exam History copy+adapt + Course Income family) | Agent subagent | Started 2026-12-19 08:52:12
[2026-12-19 08:52:12] START  S516 SXM580-Business-Rules-Wiki.md
[2026-12-19 08:53:32] DONE   S516 SXM580-Business-Rules-Wiki.md
[2026-12-19 08:53:32] START  S516 SXM580-User-Stories.md
[2026-12-19 08:54:01] DONE  S516 SXM580-User-Stories.md
[2026-12-19 08:54:01] START  S516 SXM580-ERD.md
[2026-12-19 08:54:21] DONE  S516 SXM580-ERD.md
[2026-12-19 08:54:21] START  S516 SXM580-Complete-Functional-Specification.md
[2026-12-19 08:54:57] DONE  S516 SXM580-Complete-Functional-Specification.md
[2026-12-19 08:56:25] START  S517 SPM806-Business-Rules-Wiki.md
[2026-12-19 08:59:56] DONE  S517 SPM806-Business-Rules-Wiki.md
[2026-12-19 08:59:56] START  S517 SPM806-User-Stories.md
[2026-12-19 09:01:02] DONE  S517 SPM806-User-Stories.md
[2026-12-19 09:01:02] START  S517 SPM806-ERD.md
[2026-12-19 09:02:08] DONE  S517 SPM806-ERD.md
[2026-12-19 09:02:08] START  S517 SPM806-Complete-Functional-Specification.md
[2026-12-19 09:06:40] DONE  S517 SPM806-Complete-Functional-Specification.md
[2026-12-19 09:06:40] START  S518 SPM854-Business-Rules-Wiki.md
[2026-12-19 09:10:30] DONE  S518 SPM854-Business-Rules-Wiki.md
[2026-12-19 09:10:30] START  S518 SPM854-User-Stories.md
[2026-12-19 09:13:10] DONE  S518 SPM854-User-Stories.md
[2026-12-19 09:13:10] START  S518 SPM854-ERD.md
[2026-12-19 09:15:40] DONE  S518 SPM854-ERD.md
[2026-12-19 09:15:40] START  S518 SPM854-Complete-Functional-Specification.md
[2026-12-19 09:19:20] DONE  S518 SPM854-Complete-Functional-Specification.md
[2026-12-19 09:19:20] START  S519 SPM165-Business-Rules-Wiki.md
[2026-12-19 12:05:10] DONE  S519 SPM165-Business-Rules-Wiki.md
[2026-12-19 12:05:10] START  S519 SPM165-User-Stories.md
[2026-12-20 00:12:40] DONE  S519 SPM165-User-Stories.md
[2026-12-20 00:12:40] START  S519 SPM165-ERD.md
[2026-12-20 00:15:20] DONE  S519 SPM165-ERD.md
[2026-12-20 00:15:20] START  S519 SPM165-Complete-Functional-Specification.md
[2026-12-20 00:19:50] DONE  S519 SPM165-Complete-Functional-Specification.md
[2026-12-20 00:19:50] START  S520 SPM202-Business-Rules-Wiki.md
[2026-12-20 00:26:30] DONE  S520 SPM202-Business-Rules-Wiki.md
[2026-12-20 00:26:30] START  S520 SPM202-User-Stories.md
[2026-12-20 00:29:10] DONE  S520 SPM202-User-Stories.md
[2026-12-20 00:29:10] START  S520 SPM202-ERD.md
[2026-12-20 00:31:40] DONE  S520 SPM202-ERD.md
[2026-12-20 00:31:40] START  S520 SPM202-Complete-Functional-Specification.md
[2026-12-20 00:36:20] DONE  S520 SPM202-Complete-Functional-Specification.md

## Section 8 -- Batch Report (S516-S520)

### 8.1 Per-module summary

| S No | Module / Program | Files created (bytes: Wiki / User-Stories / ERD / FS) | Auth pattern | Top findings | Not-found deps |
|---|---|---|---|---|---|
| S516 | Exam History Records Entry / SXM580 | 11,018 / 5,786 / 5,640 / 30,713 | SGM580 (PRGNM 'SXM580', MINLVL 1) in CLP -- only CLP-level auth in this batch | Copy+adapt of the S477 set (S-No 477->516, provenance added, spot-checked); interactive entry only, no batch companion; SGM580 school-user gate in SXM580CL | SXM524, SXM581, SXM582 |
| S517 | Course Income Listing / SPM806 | 20,528 / 7,558 / 7,887 / 39,929 | No CLP-level auth (menu/object authority) | 5 report writers invoked, all unstaged (SPM808-811, SPM086/087); multi-school (SST632) and multi-base (SGM639) selectors not staged | SPM808, SPM809, SPM810, SPM811, SPM086, SPM087, SST632, SGM639, SGM527, IDATE, MBRGET/ADDMBR/ZAPMBR |
| S518 | Course Income Extract & Download / SPM854 | 13,563 / 5,451 / 5,543 / 33,180 | No CLP-level auth; SGM670 email gate COMMENTED OUT (inactive) | SGM670 gate disabled (inconsistent with S519/S520 where it is active); header quirk "PROGRAM: SPM826"; stale DSPF record TEXT; workfile builder/writer not staged | SPM857, SPM858, SGM525, IDATE, MENU55, SMLFTPC1, MBRGET/ADDMBR/ZAPMBR |
| S519 | Course Income Download By Sch/Base / SPM165 | 17,463 / 6,198 / 6,977 / 40,789 | No CLP-level auth; SGM670 email gate ACTIVE (error 08) | 24-month check uses a single subtract-88 normalisation quirk; CSV has up to 12 base columns (ADDRC6..ADDRC12 templates); workfile builder SPM167 not staged; &TITLE declared but never assigned in the CLP (title set via SPM166 pass-by-reference) | SPM167, SGM525, IDATE, MENU55, SMLFTPC1, MBRGET/ADDMBR/ZAPMBR |
| S520 | CI Download By Sch/Base/Course / SPM202 | 17,373 / 5,849 / 7,725 / 41,419 | No CLP-level auth; SGM670 email gate ACTIVE (error 10) | 24-month span check fully commented out (error 11 dead) and no To <= current-date check; reuses the unstaged SPM857 builder; WRKDLC member created but not opened by SPM203; misc-txn rows show course "MISC" | SPM857, SGM525, IDATE, MENU55, SMLFTPC1, MBRGET/ADDMBR/ZAPMBR |

### 8.2 Per-document durations (from this log)

| Module | Document | START -> DONE | Duration |
|---|---|---|---|
| S516 | Business-Rules-Wiki | 08:52:12 -> 08:53:32 | 00:01:20 (copy+adapt) |
| S516 | User-Stories | 08:53:32 -> 08:54:01 | 00:00:29 (copy+adapt) |
| S516 | ERD | 08:54:01 -> 08:54:21 | 00:00:20 (copy+adapt) |
| S516 | Complete-FS | 08:54:21 -> 08:54:57 | 00:00:36 (copy+adapt) |
| S517 | Business-Rules-Wiki | 08:56:25 -> 08:59:56 | 00:03:31 |
| S517 | User-Stories | 08:59:56 -> 09:01:02 | 00:01:06 |
| S517 | ERD | 09:01:02 -> 09:02:08 | 00:01:06 |
| S517 | Complete-FS | 09:02:08 -> 09:06:40 | 00:04:32 |
| S518 | Business-Rules-Wiki | 09:06:40 -> 09:10:30 | 00:03:50 |
| S518 | User-Stories | 09:10:30 -> 09:13:10 | 00:02:40 |
| S518 | ERD | 09:13:10 -> 09:15:40 | 00:02:30 |
| S518 | Complete-FS | 09:15:40 -> 09:19:20 | 00:03:40 |
| S519 | Business-Rules-Wiki | 12-19 09:19:20 -> 12-19 12:05:10 | 02:45:50 (incl. session resume gap) |
| S519 | User-Stories | 12-19 12:05:10 -> 12-20 00:12:40 | 12:07:30 (incl. session resume gap) |
| S519 | ERD | 00:12:40 -> 00:15:20 | 00:02:40 |
| S519 | Complete-FS | 00:15:20 -> 00:19:50 | 00:04:30 |
| S520 | Business-Rules-Wiki | 00:19:50 -> 00:26:30 | 00:06:40 |
| S520 | User-Stories | 00:26:30 -> 00:29:10 | 00:02:40 |
| S520 | ERD | 00:29:10 -> 00:31:40 | 00:02:30 |
| S520 | Complete-FS | 00:31:40 -> 00:36:20 | 00:04:40 |

### 8.3 Batch total

- Earliest START: 2026-12-19 08:52:12 (S516 Wiki)
- Latest DONE: 2026-12-20 00:36:20 (S520 Complete-FS)
- Wall time: 15:44:08, of which the two S519 entries include long session-resume gaps
  (active writing time was concentrated in the 09:19-12-19 09:19 and 12-20 00:12-00:36
  windows).

### 8.4 Missing-source summary (not staged; behaviour NOT guessed)

| Program | Used by | Role |
|---|---|---|
| SXM524, SXM581, SXM582 | S516 | Non-standard search, command entry loop, history record add |
| SPM808, SPM809, SPM810, SPM811 | S517 | Report writers 1-4 |
| SPM086, SPM087 | S517 | Report writer 5 |
| SST632, SGM639, SGM527 | S517 | Multi-school selector, multi-base selector, user+school authority |
| SPM857 | S518, S520 | Build WRKSCH workfile (shared builder) |
| SPM858 | S518 | Write SCGIRX extract rows |
| SPM167 | S519 | Build WRKSCH + WRKDLC base list |
| SGM525 | S517-S520 | DDMMYYYY/YYYYMM format check |
| IDATE | S517-S520 | Run-at date validation |
| MENU55 | S518-S520 | Delivery targets (options 0200/0214) |
| SMLFTPC1 | S518-S520 | FTP delivery to mail server |
| MBRGET, ADDMBR, ZAPMBR | S517-S520 | Workfile member name / add / delete utilities |

All unprovable behaviour for the above is documented verbatim as "Unable to determine
from source code." in the affected modules.

### 8.5 Notes

- Output folders: 516_Exam_History_Records_Entry\SXM580, 517_Course_Income_Listing\SPM806,
  518_Course_Income_Extract_And_Download\SPM854, 519_Course_Income_Download_By_Sch_Base\
  SPM165, 520_CI_Download_By_Sch_Base_Course\SPM202 (20 files, all .md, mermaid source
  blocks embedded, no images rendered per batch prohibition).
- S516 set is a copy+adapt of the S477 set with S-No metadata updated and provenance
  lines added; facts spot-checked against staged SXM580 sources.
- Observation (outside this batch's scope): S515 (SXM683) currently has only 3 files
  (Business-Rules-Wiki, User-Stories, ERD) in 515_Exam_Payment_By_Sch_Period_Grade --
  the Complete-Functional-Specification appears to be missing from the S511-S515 batch
  output. Flagged for that batch agent; not modified here.

-- END OF S516-S520 BATCH LOG --
