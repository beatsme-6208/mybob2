# S336-S340 Final Batch Report (section 8)

**Batch:** S336-S340, Music School Administration, Markdown-only deliverables
**Run date:** 2026-12-18 | **Build log:** 05_OUTPUT\_BUILDLOG_S336_S340.md
**Result:** 5 modules x 4 documents = 20 files written. No .docx, no diagrams rendered,
no AS/400 connection used (per batch instructions). All documents are Business View v2,
ASCII-only, mermaid blocks + figure placeholders, with "Unable to determine from source
code." wherever the staged source cannot support a claim.

---

## 1. Per-module summary

| S No | Program | Module | Auth type | Top findings |
|---|---|---|---|---|
| S336 | STC591 | Teaching Hours Summary by Course School | No CLP auth gate (menu + object authority) | (1) Batch program STC594JQ and SFC766 Not found; (2) member work-file pattern with MBRGET/ADDMBR/ZAPMBR all Not found; (3) single-screen submit-and-queue design |
| S337 | STC626 | Tchr Hrs Summary by Tchr Sch Bse | No CLP auth gate | (1) **BR-015 DEFECT:** 05/03/2012 school-auth change half-applied -- SCHUAL F-spec + both SGM527 chains commented out, but the OUTCDA tests remain active and OUTCDA is defined nowhere; staged source cannot compile; live behaviour "Unable to determine from source code"; (2) future report months ALLOWED (check disabled 28/10/2003, ERR,9 never shown); (3) batch STC627JQ + multi-course-base SST681 Not found |
| S338 | STC595 | Teachers' Active Class Report | No CLP auth gate | (1) Widest scope of the batch: company/school/course/day/teacher single-or-multi-or-all plus mandatory records-source option 1/2/3; month "not future" check IS active; (2) batch report deliberately renamed STC596 -> STC518JQ (30 Aug 2004) -- documentation trap; (3) multi-company hides teacher field and forces "all teachers" (indicator 27); ICPCMP, WRKDP, STC586, SST846 Not found; SST508 staged as placeholder stub |
| S339 | STC597 | Teacher Master Listing | SGM580 gate: 'SCH', MINLVL 1, PRGNM 'STC597' | (1) Minimal module: 1 input (Teachers Base), no month, no schedule, no work files; (2) job queue option **8228** (not 9322); (3) Cmd02 search returns sub-base/category/sub-category but only the base number is passed to STC502 (search echo is display-only); STC502 Not found |
| S340 | STC651 | Active Teacher Listing | SGM580 gate: 'SCH', MINLVL 1, PRGNM 'STC651' | (1) **BR-009 DEFECT:** scheduled/immediate-with-JOBQ SBMJOB, MSGJOBQ confirmation and direct call all commented out; the single active SBMJOB passes no run date/time, no JOBQ, no JOB name, no confirmation, and a blank 6th parameter (&X1) -- the "Schedule Report" fields are validated but dead; (2) future printing months accepted (CURYM computed, never used); (3) dead artifacts: Cmd02 "Search Base" key has no handler; GMBSE F-spec never used and Not found; STC652JQ Not found |

---

## 2. Deliverable files (bytes)

| S No | Program | Business-Rules-Wiki.md | User-Stories.md | ERD.md | Complete-Functional-Specification.md |
|---|---|---|---|---|---|
| S336 | STC591 | 27,502 | 9,171 | 8,970 | 32,743 |
| S337 | STC626 | 30,679 | 10,106 | 10,482 | 39,422 |
| S338 | STC595 | 32,274 | 9,958 | 12,265 | 40,656 |
| S339 | STC597 | 14,851 | 6,670 | 7,055 | 25,125 |
| S340 | STC651 | 19,918 | 7,753 | 7,211 | 32,713 |

Output folders:
`05_OUTPUT\01_Music_School_Administration\{336_Teaching_Hours_Summary_By_Course_School\STC591, 337_Teacher_Hours_Summary_By_Teacher_School_Base\STC626, 338_Teachers_Active_Class_Report\STC595, 339_Teacher_Master_Listing\STC597, 340_Active_Teacher_Listing\STC651}\`

---

## 3. Per-document durations (from 05_OUTPUT\_BUILDLOG_S336_S340.md)

| Module | Document | START | DONE | Duration |
|---|---|---|---|---|
| STC591 | Business Rules Wiki | 06:57:02 | 07:04:17 | 7m 15s |
| STC591 | User Stories | 07:06:13 | 07:07:11 | 0m 58s |
| STC591 | ERD | 07:07:11 | 07:08:01 | 0m 50s |
| STC591 | FS | 07:08:01 | 07:10:48 | 2m 47s |
| STC626 | Business Rules Wiki | 07:10:49 | 07:14:02 | 3m 13s |
| STC626 | User Stories | 07:14:02 | 07:14:52 | 0m 50s |
| STC626 | ERD | 07:14:52 | 07:15:47 | 0m 55s |
| STC626 | FS | 07:15:47 | 07:19:58 | 4m 11s |
| STC595 | Business Rules Wiki | 07:19:58 | 07:24:59 | 5m 01s |
| STC595 | User Stories | 07:24:59 | 07:25:55 | 0m 56s |
| STC595 | ERD | 07:25:55 | 07:27:16 | 1m 21s |
| STC595 | FS | 07:27:16 | 07:31:42 | 4m 26s |
| STC597 | Business Rules Wiki | 07:31:42 | 07:34:05 | 2m 23s |
| STC597 | User Stories | 07:34:05 | 07:48:08 | 14m 03s (includes an external interruption) |
| STC597 | ERD | 07:48:08 | 07:48:59 | 0m 51s |
| STC597 | FS | 07:48:59 | 07:51:16 | 2m 17s |
| STC651 | Business Rules Wiki | 07:51:16 | 07:54:41 | 3m 25s |
| STC651 | User Stories | 07:54:41 | 07:55:26 | 0m 45s |
| STC651 | ERD | 07:55:26 | 07:56:18 | 0m 52s |
| STC651 | FS | 07:56:18 | 07:58:59 | 2m 41s |

**Batch total:** earliest START 2026-12-18 06:57:02 -> latest DONE 2026-12-18
07:58:59 = **61m 57s elapsed** (20 START/DONE pairs, all present in the log).

---

## 4. Missing sources (Not found in staged source -- documented, never guessed)

Programs:
- Member-management utilities (used by the work-file CLPs): MBRGET, ADDMBR, ZAPMBR
- Batch report programs: STC594JQ (S336), STC627JQ (S337), STC518JQ (S338),
  STC502 (S339), STC652JQ (S340)
- Shared utilities: SFC766 (S336), SST681 (S337), STC586 (S338), SST846 (S338)

Files:
- SCHUAL (S337, F-spec commented out), ICPCMP (S338), WRKDP (S338),
  GMBSE (S340, F-spec declared but never used)

Staged as placeholder stub (source unavailable):
- SST508 (S338 -- README claims SAVED; staged copy is a 3-line stub)

Availability marks used per batch rules: Available / Available (CTLSRC) / Available
(MMSRC) / Not found. CTLSRC shortcuts confirmed: DATE10, DAT507, DATGET, DATCHG,
MENU16, MSGJOBQ, MENUCTL, GETQJ, TBLF03, TBLF04, TBLFLD, GETGST; MMSRC: TBLF03,
TBLF04, TBLFLD, GETGST.

---

*End of S336-S340 Final Batch Report*
*Generated 2026-12-18 from 05_OUTPUT\_BUILDLOG_S336_S340.md and the delivered .md files*
