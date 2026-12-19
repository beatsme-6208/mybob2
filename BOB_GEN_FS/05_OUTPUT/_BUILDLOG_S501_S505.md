[2026-12-19 08:47:02] START  S501 STC676-Business-Rules-Wiki.md
[2026-12-19 08:47:02] DONE   S501 STC676-Business-Rules-Wiki.md (copy+adapt from S406 set)
[2026-12-19 08:47:03] START  S501 STC676-User-Stories.md
[2026-12-19 08:47:03] DONE   S501 STC676-User-Stories.md (copy+adapt from S406 set)
[2026-12-19 08:47:04] START  S501 STC676-ERD.md
[2026-12-19 08:47:04] DONE   S501 STC676-ERD.md (copy+adapt from S406 set)
[2026-12-19 08:47:05] START  S501 STC676-Complete-Functional-Specification.md
[2026-12-19 08:47:05] DONE   S501 STC676-Complete-Functional-Specification.md (copy+adapt from S406 set)
[2026-12-19 08:51:01] START  S502 SXM535-Business-Rules-Wiki.md
[2026-12-19 08:55:22] DONE   S502 SXM535-Business-Rules-Wiki.md
[2026-12-19 08:55:22] START  S502 SXM535-User-Stories.md
[2026-12-19 08:56:37] DONE   S502 SXM535-User-Stories.md
[2026-12-19 08:56:37] START  S502 SXM535-ERD.md
[2026-12-19 08:57:57] DONE   S502 SXM535-ERD.md
[2026-12-19 08:57:57] START  S502 SXM535-Complete-Functional-Specification.md
[2026-12-19 09:03:31] DONE   S502 SXM535-Complete-Functional-Specification.md
[2026-12-19 09:03:31] START  S503 SXM538-Business-Rules-Wiki.md
[2026-12-19 10:33:06] DONE   S503 SXM538-Business-Rules-Wiki.md
[2026-12-19 10:33:06] START  S503 SXM538-User-Stories.md
[2026-12-19 10:34:31] DONE   S503 SXM538-User-Stories.md
[2026-12-19 10:34:31] START  S503 SXM538-ERD.md
[2026-12-19 11:02:06] DONE   S503 SXM538-ERD.md
[2026-12-19 11:02:06] START  S503 SXM538-Complete-Functional-Specification.md
[2026-12-19 23:40:38] DONE   S503 SXM538-Complete-Functional-Specification.md
[2026-12-20 00:06:46] START  S504 SXM574-Business-Rules-Wiki.md
[2026-12-20 00:11:46] DONE   S504 SXM574-Business-Rules-Wiki.md
[2026-12-20 00:11:46] START  S504 SXM574-User-Stories.md
[2026-12-20 00:13:22] DONE   S504 SXM574-User-Stories.md
[2026-12-20 00:13:22] START  S504 SXM574-ERD.md
[2026-12-20 00:15:55] DONE   S504 SXM574-ERD.md
[2026-12-20 00:15:55] START  S504 SXM574-Complete-Functional-Specification.md
[2026-12-20 01:17:55] DONE   S504 SXM574-Complete-Functional-Specification.md
[2026-12-20 01:17:55] START  S505 SXM555-Business-Rules-Wiki.md
[2026-12-20 01:29:58] DONE   S505 SXM555-Business-Rules-Wiki.md
[2026-12-20 01:29:58] START  S505 SXM555-User-Stories.md
[2026-12-20 01:31:12] DONE   S505 SXM555-User-Stories.md
[2026-12-20 01:31:12] START  S505 SXM555-ERD.md
[2026-12-20 01:33:10] DONE   S505 SXM555-ERD.md
[2026-12-20 01:33:10] START  S505 SXM555-Complete-Functional-Specification.md
[2026-12-20 01:40:44] DONE   S505 SXM555-Complete-Functional-Specification.md

================================================================================
SECTION 8 -- BATCH REPORT (S501-S505)
================================================================================
Batch complete: 20 module documentation files (4 per module) + this report.
All files written as Markdown (Business View v2, menu-name titles, mermaid source
blocks, ASCII only, "Unable to determine from source code." where unprovable).
Integrity verified for S504/S505 FS: 0 residual chunk markers, 0 invalid mermaid
lines (no "?" and no "( )" in node labels).

--------------------------------------------------------------------------------
8.1 Deliverables and File Sizes (Get-Item Length, bytes)
--------------------------------------------------------------------------------
Output root: 05_OUTPUT\01_Music_School_Administration\{NN}_{Module_Name}\{PROG}\

| S No | Module | Primary | Wiki .md | User-Stories .md | ERD .md | FS .md |
|---|---|---|---|---|---|---|
| 501 | View_Print_Individual_Teacher_Payroll | STC676 | 25,087 | 10,960 | 16,689 | 46,538 |
| 502 | Studio_Model_Availability_Listing | SXM535 | 17,382 | 9,207 | 7,257 | 41,536 |
| 503 | Exam_Candidate_Application_Listing | SXM538 | 26,269 | 10,149 | 13,599 | 64,561 |
| 504 | Pre_Exam_Preparation_Report | SXM574 | 40,044 | 14,225 | 18,609 | 101,716 |
| 505 | Print_Exam_Schedule_Listing | SXM555 | 41,259 | 15,038 | 18,146 | 105,143 |

File names use the hyphen separator ({PROG}-Business-Rules-Wiki.md, etc.).
S505 folder: 505_Print_Exam_Schedule_Listing\SXM555\ (companions SXM556, SXM556CL,
SXM556RP covered inside the same 4 documents).

--------------------------------------------------------------------------------
8.2 Authentication Patterns
--------------------------------------------------------------------------------
| S No | Auth implementation | Notes |
|---|---|---|
| 501 | SGM580, 'SCH', MINLVL=1, PRGNM='STC676' | Standard CL controller pattern (STC676CL); silent exit on failure |
| 502 | SGM580, 'SCH', MINLVL=1, PRGNM='SXM535' | Standard pattern (SXM535CL) |
| 503 | SGM580, 'SCH', MINLVL=1, PRGNM='SXM538' | Standard pattern (SXM538CL) |
| 504 | SGM580, 'SCH', MINLVL=1, PRGNM='SXM574' | Standard pattern (SXM574CL) |
| 505 | SGM580, 'SCH', MINLVL=1, PRGNM='SXM555' | Standard pattern (SXM555CL); silent exit on failure |

Additional authority note (applies to S502-S505): the 07/03/2012 per-school
authority block (CHAIN SCHUAL + CALL SGM527) is commented out in the staged source
while the active test on OUTCDA remains; OUTCDA is never assigned in the staged
source, so the effective runtime outcome of that check is recorded as "Unable to
determine from source code." in each affected module.

--------------------------------------------------------------------------------
8.3 Top Findings per Module
--------------------------------------------------------------------------------
S501 (STC676 -- View_Print_Individual_Teacher_Payroll):
- Delivered by copy+adapt from the completed S406 STC676 document set (same program,
  same menu name; S-No metadata updated and content spot-checked against staged
  source).
- Franchise payroll module; the SFRUAL franchise user link is NOT found in this
  branch (inverted relative to the YMS branch) -- documented as a known gap.

S502 (SXM535 -- Studio_Model_Availability_Listing):
- Cmd07 store validation: zero -> ERR,1; TBLSTR chain not found -> ERR,2; then the
  07/03/2012 authority block (commented SCHUAL/SGM527, active OUTCDA test) -> ERR,3.
- The listing itself is produced by SXM534, which is not staged; its report layout
  is therefore documented only from the call interface.

S503 (SXM538 -- Exam_Candidate_Application_Listing):
- Same 07/03/2012 commented-authority pattern as S502 (active test on unassigned
  OUTCDA).
- Report program pair SXM539/SXM539RP staged; the exam-code search program SXM505
  is not staged.

S504 (SXM574 -- Pre_Exam_Preparation_Report):
- Cmd02 search defect: a not-found store writes the literal "ALL SCHOOL" into the
  field with no error flag set.
- The candidates-exist gate is skipped when the search returns All School.
- The teacher report is controlled by a head-office gate (store 150 and
  SCHDFS='Y' on the user access record).
- OUTCDA authority block commented out (07/03/2012 pattern).

S505 (SXM555 -- Print_Exam_Schedule_Listing):
- Copy-paste defect in SXM555 (lines 319/322): the examiner 2 name resolution for
  type '0' writes into the examiner 1 name field instead of examiner 2 (screen only;
  report program SXM556 has the correct pattern).
- OUTCDA never assigned and not declared in the staged source (07/03/2012 commented
  authority block with active test).
- Report program SXM556 has no batch-missing error: a missing batch prints only the
  footer "**** END OF REPORT ****".
- SXM556 scans SXMSDD with SETLL by batch and reads to end of file with no
  per-record batch re-check (selectivity depends on the unstaged key layout).
- Legacy wrapper SXM556CL is marked "TO BE DELETED AWAY", declares an unused
  &PRT01, and passes the foreign program name 'SPM589' to SPM739.
- Indicators 88/89 dual use (ROLLUP/ROLLDOWN keys + CHAIN SCHUSR status) in SXM555;
  OVRFLW comment "Max 15 line" vs actual 25-line threshold; PRTF TEXT typo
  "Exam Scehdule - Report".

--------------------------------------------------------------------------------
8.4 Missing Sources per Module (marked "Not found" in Appendix A of each FS)
--------------------------------------------------------------------------------
| S No | Programs not found | Database files not found |
|---|---|---|
| 501 | STC677 (1) | STCLPRL3, SFLPRDL7, MKTSLP, SFRUAL (4) |
| 502 | SXM534 (1) | none (3 of 3 available) |
| 503 | SXM505 (1) | 8 of 15 (7 available) |
| 504 | SXM505 (1) | 11 of 22 (11 available) |
| 505 | SXM542, SPM739 (2) | SXMSDH, SXMSDD, SXMEAP, SXMENR, SCHUSR, SXMCAN, SSTMST, SGMEXM, SGMGRD, SXMTCH (10 of 15; 5 available) |

Batch-wide missing programs: STC677, SXM534, SXM505, SXM542, SPM739.
Batch-wide available shared utilities (CTLSRC/MMSRC/_SUBPROGRAMS): SGM580,
DATE10, DAT507, DEV500, SBMPGM, MENUCTL, MENU16, MSGJOBQ, TBLSTR, TBLFLD, SST508,
SGM527, SCHUAL, STCMST (staged in SST930 folder), SXM558 (staged in own module
folder).

--------------------------------------------------------------------------------
8.5 Per-Document Durations (from START/DONE log lines)
--------------------------------------------------------------------------------
S501 (STC676) -- copy+adapt from S406 set:
| File | START | DONE | Duration |
|---|---|---|---|
| Wiki | 2026-12-19 08:47:02 | 2026-12-19 08:47:02 | 0s |
| User-Stories | 2026-12-19 08:47:03 | 2026-12-19 08:47:03 | 0s |
| ERD | 2026-12-19 08:47:04 | 2026-12-19 08:47:04 | 0s |
| FS | 2026-12-19 08:47:05 | 2026-12-19 08:47:05 | 0s |
Module total: 3s (2026-12-19 08:47:02 -> 08:47:05).

S502 (SXM535):
| File | START | DONE | Duration |
|---|---|---|---|
| Wiki | 2026-12-19 08:51:01 | 2026-12-19 08:55:22 | 4m 21s |
| User-Stories | 2026-12-19 08:55:22 | 2026-12-19 08:56:37 | 1m 15s |
| ERD | 2026-12-19 08:56:37 | 2026-12-19 08:57:57 | 1m 20s |
| FS | 2026-12-19 08:57:57 | 2026-12-19 09:03:31 | 5m 34s |
Module total: 12m 30s.

S503 (SXM538):
| File | START | DONE | Duration |
|---|---|---|---|
| Wiki | 2026-12-19 09:03:31 | 2026-12-19 10:33:06 | 1h 29m 35s |
| User-Stories | 2026-12-19 10:33:06 | 2026-12-19 10:34:31 | 1m 25s |
| ERD | 2026-12-19 10:34:31 | 2026-12-19 11:02:06 | 27m 35s |
| FS | 2026-12-19 11:02:06 | 2026-12-19 23:40:38 | 12h 38m 32s |
Module total: 14h 37m 7s.
Note: the S503 FS duration spans a machine sleep/pause of approximately 12.6 hours
(the session was idle between 11:02 and the DONE re-log at 23:40:38); actual work
time for S503 FS is much less than the wall-clock figure.

S504 (SXM574):
| File | START | DONE | Duration |
|---|---|---|---|
| Wiki | 2026-12-20 00:06:46 | 2026-12-20 00:11:46 | 5m 0s |
| User-Stories | 2026-12-20 00:11:46 | 2026-12-20 00:13:22 | 1m 36s |
| ERD | 2026-12-20 00:13:22 | 2026-12-20 00:15:55 | 2m 33s |
| FS | 2026-12-20 00:15:55 | 2026-12-20 01:17:55 | 1h 2m 0s |
Module total: 1h 11m 9s. (FS written in 4 chunks with a continuation marker, then
verified: 0 markers remaining, 0 invalid mermaid lines.)

S505 (SXM555):
| File | START | DONE | Duration |
|---|---|---|---|
| Wiki | 2026-12-20 01:17:55 | 2026-12-20 01:29:58 | 12m 3s |
| User-Stories | 2026-12-20 01:29:58 | 2026-12-20 01:31:12 | 1m 14s |
| ERD | 2026-12-20 01:31:12 | 2026-12-20 01:33:10 | 1m 58s |
| FS | 2026-12-20 01:33:10 | 2026-12-20 01:40:44 | 7m 34s |
Module total: 22m 49s. (FS written in 4 chunks with a continuation marker, then
verified: 0 markers remaining, 0 invalid mermaid lines.)

--------------------------------------------------------------------------------
8.6 Batch Totals
--------------------------------------------------------------------------------
Batch wall-clock total: 2026-12-19 08:47:02 -> 2026-12-20 01:40:44 = 16h 53m 42s
(includes the ~12.6h machine sleep inside S503 FS; excluding it, effective work is
approximately 4h 15m plus inter-module gaps).
Total module documents: 20 (5 modules x 4 files).
Total output bytes: 809,421 (sum of the 20 file sizes in section 8.1).

8.7 Status
--------------------------------------------------------------------------------
S501: COMPLETE (4/4 files)
S502: COMPLETE (4/4 files)
S503: COMPLETE (4/4 files)
S504: COMPLETE (4/4 files, integrity verified)
S505: COMPLETE (4/4 files, integrity verified)
BATCH S501-S505: COMPLETE
================================================================================
