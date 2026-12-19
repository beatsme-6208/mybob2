# Build Log -- Batch S531-S535 (md only)

Batch: S531 Extract TRM Students With Exit Rsn (SST100), S532 Extract Data For YCJ Cnt By Class# (SST200), S533 Act Student Exist/Init Cls DwnLoad (SST985), S534 Term Course Enrolment Download (SST996), S535 School Enrolment Download (3 Yrs) (SEN525).
Output root: 05_OUTPUT\01_Music_School_Administration\
Started: 2026-12-19
[2026-12-19 08:59:24] START  S531 SST100-Business-Rules-Wiki.md
[2026-12-19 09:00:42] DONE   S531 SST100-Business-Rules-Wiki.md
[2026-12-19 09:00:42] START  S531 SST100-User-Stories.md
[2026-12-19 09:01:56] DONE   S531 SST100-User-Stories.md
[2026-12-19 09:01:56] START  S531 SST100-ERD.md
[2026-12-19 09:03:39] DONE   S531 SST100-ERD.md
[2026-12-19 09:03:39] START  S531 SST100-Complete-Functional-Specification.md
[2026-12-19 10:33:34] START  S531 SST100-Business-Rules-Wiki.md
[2026-12-19 10:34:39] DONE   S531 SST100-Complete-Functional-Specification.md
[2026-12-19 10:34:39] START  S532 SST200-Business-Rules-Wiki.md
[2026-12-19 11:02:00] DONE   S532 SST200-Business-Rules-Wiki.md
[2026-12-19 11:02:00] START  S532 SST200-User-Stories.md
[2026-12-19 11:02:53] DONE   S532 SST200-User-Stories.md
[2026-12-19 11:02:53] START  S532 SST200-ERD.md
[2026-12-19 11:04:13] DONE   S532 SST200-ERD.md
[2026-12-19 11:04:13] START  S532 SST200-Complete-Functional-Specification.md
[2026-12-19 17:51:41] START  S532 SST200-Complete-Functional-Specification.md (resume rewrite)
[2026-12-19 18:37:49] DONE   S532 SST200-Complete-Functional-Specification.md
[2026-12-19 20:34:47] START  S533 SST985-Business-Rules-Wiki.md
[2026-12-19 20:36:42] DONE   S533 SST985-Business-Rules-Wiki.md
[2026-12-19 20:36:42] START  S533 SST985-User-Stories.md
[2026-12-19 20:38:32] DONE   S533 SST985-User-Stories.md
[2026-12-19 20:38:32] START  S533 SST985-ERD.md
[2026-12-19 21:04:27] DONE   S533 SST985-ERD.md
[2026-12-19 21:04:27] START  S533 SST985-Complete-Functional-Specification.md
[2026-12-19 21:13:06] DONE   S533 SST985-Complete-Functional-Specification.md
[2026-12-19 21:13:06] START  S534 SST996-Business-Rules-Wiki.md
[2026-12-19 23:33:39] DONE   S534 SST996-Business-Rules-Wiki.md
[2026-12-19 23:33:40] START  S534 SST996-User-Stories.md
[2026-12-19 23:34:17] DONE   S534 SST996-User-Stories.md
[2026-12-19 23:34:17] START  S534 SST996-ERD.md
[2026-12-19 23:35:04] DONE   S534 SST996-ERD.md
[2026-12-19 23:35:04] START  S534 SST996-Complete-Functional-Specification.md
[2026-12-19 23:41:32] DONE   S534 SST996-Complete-Functional-Specification.md
[2026-12-19 23:41:32] START  S535 SEN525-Business-Rules-Wiki.md
[2026-12-19 23:46:28] DONE   S535 SEN525-Business-Rules-Wiki.md
[2026-12-19 23:46:28] START  S535 SEN525-User-Stories.md
[2026-12-19 23:47:14] DONE   S535 SEN525-User-Stories.md
[2026-12-19 23:47:14] START  S535 SEN525-ERD.md
[2026-12-19 23:48:22] DONE   S535 SEN525-ERD.md
[2026-12-19 23:48:22] START  S535 SEN525-Complete-Functional-Specification.md
[2026-12-19 23:53:04] DONE   S535 SEN525-Complete-Functional-Specification.md

---

## Section 8 -- Batch Report (S531-S535)

Generated: 2026-12-19 (batch completed)
Scope: 5 modules x 4 Markdown documents = 20 files. Markdown only (no .docx,
no rendered images). Each FS embeds the FULL Business Rules (section 8), FULL
User Stories (section 9) and FULL ERD (section 9A) -- no summary pointers.

### 8.1 Per-Module Summary

| S No | Module | Program | Files (bytes) | Auth pattern | Job queue | Top findings | Not-found deps |
|---|---|---|---|---|---|---|---|
| S531 | Extract TRM Students With Exit Rsn | SST100 (SST100CL, batch SST101JQ -> SST101/SST102/SST103/SST104) | BR 8024, US 7279, ERD 8822, FS 33890 | No SGM580; SGM527 active (CHKSTR + blank-school expansion) | 9322 | Month From/To range + exit-reason scope; SGM713 multi exit-reason select not staged; one commented-out line disables an SGM527 check (O-07) | SGM713, SST102, SST103, SST104, DEV567/568/584, SMLFTPC1 |
| S532 | Extract Data For YCJ Cnt By Class# | SST200 (SST200CL, batch SST201JQ -> SST201/SST202/SST204) | BR 6993, US 7009, ERD 9172, FS 49236 | No SGM580; SGM527 active (per-school expansion in batch) | 9322 | Single report month (no range, no exit reason); class-overlap month window; schedule enrichment with fallback to first detail; YCJ count by unstaged SST202/SST204 | SST202, SST204, DEV567/568/584, SMLFTPC1 |
| S533 | Act Student Exist/Init Cls DwnLoad | SST985 (SST985CL, batch SST986JQ -> SST987/SST986) | BR 11037, US 7205, ERD 10501, FS 47936 | No SGM580; SGM527 school-authority block COMMENTED OUT (29022) -- existence check only | 9322 | As-At DATE (not month); multi-course-UNIT via SST633; DAT508 screen date; ERR,9/10 "Report month" wording guards the date field (mismatch); ERR,17 course-code chain condition/message inverted as observed; As-At fee + GST (SGMCUF window, GETGST as-at); mid-month proration and SST609 discount commented out; MSGJOBQ PARM missing on scheduled path; SST986 &TITLE/DEV584 params blank | SST987, MBRGET/ADDMBR/ZAPMBR, DEV567/568/584, SMLFTPC1 |
| S534 | Term Course Enrolment Download | SST996 (SST996CL, batch SST998JQ -> SST999/SST998) | BR 9673, US 7396, ERD 8604, FS 44391 | No SGM580; SGM527 active in WRTDTA (blank school -> authorised schools); on-screen SGM527 block commented out (24022) | 8228 | Report month scope; blank school expands to authorised schools, blank course to ALL course codes (SGMCCTL1); per-course-per-school report (base, level, group/individual, peak P/N/S, max/active students, class, actual dates); message file and CSV both exported from WORKF999; title-row wording differs from MSG,1; MSGJOBQ PARM missing on scheduled path | SST999, SST997, MBRGET/ADDMBR/ZAPMBR, DEV567/568/584, SMLFTPC1 |
| S535 | School Enrolment Download (3 Yrs) | SEN525 (SEN525CL, batch SEN525JQ -> SEN527/SEN529/SEN528) | BR 8463, US 6749, ERD 6969, FS 38494 | SGM580 ACTIVE (category SCH, program SEN525, min level 1) + SGM670 email gate on screen | 8228 | Single As-At month; 3-year period derived automatically (From = As-At - 35 months, 301122 month-00 boundary fix); no school/course selection (all schools); future-month gate commented out (301224, ERR,3 unreachable); MBRGET inside the JQ; WORKF999 cleanup commented out (271224 -- member retained); MSGJOBQ PARM missing on scheduled path | SEN527, SEN528, SEN529, DEV567/568/584, SMLFTPC1 |

### 8.2 Per-Document Durations (from START/DONE log lines)

| Module | Document | Start | Done | Duration |
|---|---|---|---|---|
| S531 | BR wiki | 08:59:24 | 09:00:42 | 00:01:18 |
| S531 | User-Stories | 09:00:42 | 09:01:56 | 00:01:14 |
| S531 | ERD | 09:01:56 | 09:03:39 | 00:01:43 |
| S531 | FS | 09:03:39 | 10:34:39 | 01:31:00 |
| S532 | BR wiki | 10:34:39 | 11:02:00 | 00:27:21 |
| S532 | User-Stories | 11:02:00 | 11:02:53 | 00:00:53 |
| S532 | ERD | 11:02:53 | 11:04:13 | 00:01:20 |
| S532 | FS | 11:04:13 (orphan 17:51:41 resume) | 18:37:49 | 07:33:36 (span incl. pause) |
| S533 | BR wiki | 20:34:47 | 20:36:42 | 00:01:55 |
| S533 | User-Stories | 20:36:42 | 20:38:32 | 00:01:50 |
| S533 | ERD | 20:38:32 | 21:04:27 | 00:25:55 |
| S533 | FS | 21:04:27 | 21:13:06 | 00:08:39 |
| S534 | BR wiki | 21:13:06 | 23:33:39 | 02:20:33 |
| S534 | User-Stories | 23:33:40 | 23:34:17 | 00:00:37 |
| S534 | ERD | 23:34:17 | 23:35:04 | 00:00:47 |
| S534 | FS | 23:35:04 | 23:41:32 | 00:06:28 |
| S535 | BR wiki | 23:41:32 | 23:46:28 | 00:04:56 |
| S535 | User-Stories | 23:46:28 | 23:47:14 | 00:00:46 |
| S535 | ERD | 23:47:14 | 23:48:22 | 00:01:08 |
| S535 | FS | 23:48:22 | 23:53:04 | 00:04:42 |

Note: the S531 FS has an orphan pre-existing START line (10:33:34, no matching
DONE) from an earlier interrupted attempt; the duration above uses the original
START (09:03:39) to the DONE (10:34:39). The S532 FS duration spans a session
pause (resume rewrite START at 17:51:41). Durations are wall-clock from the
log, not pure write time.

### 8.3 Batch Total

- Earliest START: 2026-12-19 08:59:24 (S531 BR wiki)
- Latest DONE: 2026-12-19 23:53:04 (S535 FS)
- Batch wall-clock total: 14:53:40 (including session pauses)

### 8.4 Missing-Source Summary

Programs referenced by the batch but not found in any searched source library
(BIBASSRC SCSRC/CTLSRC/MMSRC and staged 01_SOURCE_FILE):

| Program | Modules | Role |
|---|---|---|
| SGM713 | S531 | Multi exit-reason selection |
| SST102 / SST103 / SST104 | S531 | Batch report building (filter, summary, body) |
| SST202 / SST204 | S532 | YCJ count scan and report body build |
| SST987 | S533 | Student-active list build (batch) |
| SST999 / SST997 | S534 | Course build list (batch); multi-course-code selection |
| SEN527 / SEN529 / SEN528 | S535 | Enrolment build (x2) and report writer (batch) |
| DEV567 / DEV568 / DEV584 | all | Output path / email setup |
| SMLFTPC1 | all | FTP file transfer to email server |
| MBRGET / ADDMBR / ZAPMBR | S533, S534 | Work-file member management (marked Not found per batch convention; S535 ADDLFMBR-family marked Available per prior docs) |

All such items are documented in the affected files as "Unable to determine
from source code" where their behaviour affects the specification.

### 8.5 Conventions Applied

- Title = menu name (screen title from source, e.g. "Act Student Cls &
  Initial Cls Download", "New Term Course Enrolement Download" [spelling as in
  source], "School Enrolment Download ( 3 Years )").
- ASCII only; no Unicode arrows/em dashes/box-drawing in document text.
- Mermaid source blocks embedded in .md (flowchart TD for process flow;
  erDiagram with UPPER_SNAKE business entities); no `?` or `( )` in node
  labels; no mermaid.ink rendering performed.
- Unprovable behaviour always stated as "Unable to determine from source
  code."
- FS written last per module; its sections 8/9/9A are FULL copies (never
  summary pointers).
- Output path: 05_OUTPUT\01_Music_School_Administration\{NN}_{Name}\{PROG}\
  {PROG}-{Business-Rules-Wiki|User-Stories|ERD|Complete-Functional-
  Specification}.md

### 8.6 File Inventory (20 files, all present)

| # | File | Bytes |
|---|---|---|
| 1 | 531_...SST100\SST100-Business-Rules-Wiki.md | 8024 |
| 2 | 531_...SST100\SST100-User-Stories.md | 7279 |
| 3 | 531_...SST100\SST100-ERD.md | 8822 |
| 4 | 531_...SST100\SST100-Complete-Functional-Specification.md | 33890 |
| 5 | 532_...SST200\SST200-Business-Rules-Wiki.md | 6993 |
| 6 | 532_...SST200\SST200-User-Stories.md | 7009 |
| 7 | 532_...SST200\SST200-ERD.md | 9172 |
| 8 | 532_...SST200\SST200-Complete-Functional-Specification.md | 49236 |
| 9 | 533_...SST985\SST985-Business-Rules-Wiki.md | 11037 |
| 10 | 533_...SST985\SST985-User-Stories.md | 7205 |
| 11 | 533_...SST985\SST985-ERD.md | 10501 |
| 12 | 533_...SST985\SST985-Complete-Functional-Specification.md | 47936 |
| 13 | 534_...SST996\SST996-Business-Rules-Wiki.md | 9673 |
| 14 | 534_...SST996\SST996-User-Stories.md | 7396 |
| 15 | 534_...SST996\SST996-ERD.md | 8604 |
| 16 | 534_...SST996\SST996-Complete-Functional-Specification.md | 44391 |
| 17 | 535_...SEN525\SEN525-Business-Rules-Wiki.md | 8463 |
| 18 | 535_...SEN525\SEN525-User-Stories.md | 6749 |
| 19 | 535_...SEN525\SEN525-ERD.md | 6969 |
| 20 | 535_...SEN525\SEN525-Complete-Functional-Specification.md | 38494 |

END OF BATCH REPORT
