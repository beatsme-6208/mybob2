[2026-12-19 09:04:27] START  S506 SXM597-Business-Rules-Wiki.md
[2026-12-19 09:06:12] DONE   S506 SXM597-Business-Rules-Wiki.md
[2026-12-19 09:06:12] START  S506 SXM597-User-Stories.md
[2026-12-19 10:29:39] DONE   S506 SXM597-User-Stories.md
[2026-12-19 10:29:39] START  S506 SXM597-ERD.md
[2026-12-19 10:32:03] DONE   S506 SXM597-ERD.md
[2026-12-19 10:32:03] START  S506 SXM597-Complete-Functional-Specification.md
[2026-12-19 11:01:31] DONE   S506 SXM597-Complete-Functional-Specification.md
[2026-12-19 11:01:32] START  S507 SXM595-Business-Rules-Wiki.md
[2026-12-19 11:02:35] DONE   S507 SXM595-Business-Rules-Wiki.md
[2026-12-19 11:02:35] START  S507 SXM595-User-Stories.md
[2026-12-19 11:03:19] DONE   S507 SXM595-User-Stories.md
[2026-12-19 11:03:19] START  S507 SXM595-ERD.md
[2026-12-19 11:04:13] DONE   S507 SXM595-ERD.md
[2026-12-19 11:04:13] START  S507 SXM595-Complete-Functional-Specification.md
[2026-12-19 17:52:32] DONE   S507 SXM595-Complete-Functional-Specification.md
[2026-12-19 17:52:32] START  S508 SXM623-Business-Rules-Wiki.md
[2026-12-19 17:57:07] DONE   S508 SXM623-Business-Rules-Wiki.md
[2026-12-19 17:57:07] START  S508 SXM623-User-Stories.md
[2026-12-19 17:58:19] DONE   S508 SXM623-User-Stories.md
[2026-12-19 17:58:19] START  S508 SXM623-ERD.md
[2026-12-19 17:59:37] DONE   S508 SXM623-ERD.md
[2026-12-19 17:59:37] START  S508 SXM623-Complete-Functional-Specification.md
[2026-12-19 18:36:51] DONE   S508 SXM623-Complete-Functional-Specification.md
[2026-12-19 18:36:51] START  S509 SXM561-Business-Rules-Wiki.md
[2026-12-19 18:38:57] DONE   S509 SXM561-Business-Rules-Wiki.md
[2026-12-19 18:38:57] START  S509 SXM561-User-Stories.md
[2026-12-19 20:25:05] DONE   S509 SXM561-User-Stories.md
[2026-12-19 20:25:05] START  S509 SXM561-ERD.md
[2026-12-19 20:26:16] DONE   S509 SXM561-ERD.md
[2026-12-19 20:26:16] START  S509 SXM561-Complete-Functional-Specification.md
[2026-12-19 20:30:05] DONE   S509 SXM561-Complete-Functional-Specification.md
[2026-12-19 20:30:05] START  S510 SXM559-Business-Rules-Wiki.md
[2026-12-19 20:35:04] DONE   S510 SXM559-Business-Rules-Wiki.md
[2026-12-19 20:35:04] START  S510 SXM559-User-Stories.md
[2026-12-19 20:35:47] DONE   S510 SXM559-User-Stories.md
[2026-12-19 20:35:47] START  S510 SXM559-ERD.md
[2026-12-19 20:37:52] DONE   S510 SXM559-ERD.md
[2026-12-19 20:37:52] START  S510 SXM559-Complete-Functional-Specification.md
[2026-12-19 21:06:38] DONE   S510 SXM559-Complete-Functional-Specification.md

---

## Section 8 -- Batch Report (S506-S510)

Generated: 2026-12-19 (end of batch)

### 8.1 Per-Module Summary

#### S506 -- Print YMA Lower Grade Exam Notice (SXM597)

| Item | Value |
|---|---|
| Output folder | 05_OUTPUT\01_Music_School_Administration\506_Print_YMA_Lower_Grade_Exam_Notice\SXM597\ |
| Files (bytes) | wiki 7077, user-stories 5766, ERD 5213, FS 19429 (total 37485) |
| Auth | RTVUSRPRF + SGM580 (SCH, PRGNM SXM597), hard stop unless cancel code OK |
| Key findings | No commented-out logic. Category gate LG / LP / AT (ERR7). Batch choice: base 101 passes choice 3, base 100 / 102 / 103 passes choice 2 to SXM596CL. Candidate count is a live count of SXMSDD status S records. |
| Not found deps | SXM505, SXM542, SXM596CL |

#### S507 -- Print YMA Higher Grade Exam Notice (SXM595)

| Item | Value |
|---|---|
| Output folder | 05_OUTPUT\01_Music_School_Administration\507_Print_YMA_Higher_Grade_Exam_Notice\SXM595\ |
| Files (bytes) | wiki 7507, user-stories 5794, ERD 5428, FS 20478 (total 39207) |
| Auth | RTVUSRPRF + SGM580 (SCH, PRGNM SXM595), hard stop unless cancel code OK |
| Key findings | Commented-out GRD2 grade check; active control is ERR11 (category must be HG). Exam type ETYPE P Practical / W Written passed to SXM542 / SXM596CL. Extra routes Cmd 04 SXM592 (by candidate) and Cmd 05 SXM593 (by school). Exam search is Cmd 03 here (Cmd 02 on the Lower Grade screen). |
| Not found deps | SXM505, SXM592, SXM593, SXM542, SXM596CL |

#### S508 -- Print Fundamental Exam Notice (SXM623)

| Item | Value |
|---|---|
| Output folder | 05_OUTPUT\01_Music_School_Administration\508_Print_Fundamental_Exam_Notice\SXM623\ |
| Files (bytes) | wiki 8476, user-stories 5878, ERD 7896, FS 25187 (total 47437) |
| Auth | RTVUSRPRF + SGM580 (SCH, PRGNM SXM623), hard stop unless cancel code OK |
| Key findings | Change 09032C: SCHUAL chain and SGM527 call commented out (lines 131-143) but the error-27 OUTCDA check remains -- orphaned control, runtime effect unable to determine from source code. Exam base must be 104 (ERR29). Stages SXMEAPL4 status-S records into WRKEXM; batch SXM618JQ (duplex SXM618IP, overlay SXM596A, DLYJOB 15, DEV583CL email, ZAPMBR cleanup); SXM618 skips applications not scheduled on the exam date. |
| Not found deps | SXM505, SXM596A, DEV583CL |

#### S509 -- Exam Result Analysis Report (SXM561)

| Item | Value |
|---|---|
| Output folder | 05_OUTPUT\01_Music_School_Administration\509_Exam_Result_Analysis_Report\SXM561\ |
| Files (bytes) | wiki 10207, user-stories 5567, ERD 6589, FS 26245 (total 48608) |
| Auth | RTVUSRPRF + SGM580 (SCH, min level 1, PRGNM SXM561) PLUS active SCHUAL school-authorisation check in SXM561 (error 3) -- inconsistent with S508 / S510 where the equivalent chain is commented out |
| Key findings | Report type derivation: neither option 1 (SXM562 by exam grade), BYTCH 2 (SXM569 by teaching teacher), BYENR 3 (SXM573 by examiner), BYALLE 4 (SXM570 all examiners by exam date). Per-job private work-file members (MBRGET + ADDMBR WRKEAN + ADDLFMBR WRKEANL1/2/3 + OVRDBF), ZAPMBR + DLTOVR cleanup. Teacher type 1 YMS STCMST / 0 non-YMS SXMTCH. ERR17 teacher-vs-examiner mutual exclusion. |
| Not found deps | SXM505, STC501, STC621, SXM543CL |

#### S510 -- Print Certificate Collection List (SXM559)

| Item | Value |
|---|---|
| Output folder | 05_OUTPUT\01_Music_School_Administration\510_Print_Certificate_Collection_List\SXM559\ |
| Files (bytes) | wiki 7105, user-stories 4876, ERD 6717, FS 22571 (total 41269) |
| Auth | RTVUSRPRF + SGM580 (SCH, PRGNM SXM559), hard stop unless cancel code OK |
| Key findings | Change 08032C: SCHUAL chain and SGM527 call commented out (lines 148-160) but the error-3 check remains -- orphaned control. Change 281223: SXEORS result calculation and SXE695 call removed from SXM560 ("Remove Result from listing"); result always blank, 15111C block dead. Gating: ERR5 no records, ERR7 no status-C record (results not being updated yet); listing lines require status C + non-blank result + grade match in SGMGRD; certificate number = YY + APP#. |
| Not found deps | SXM505 |

### 8.2 Per-Document Durations (build-log timestamps)

| Module | Document | Start | Done | Duration |
|---|---|---|---|---|
| S506 | SXM597-Business-Rules-Wiki.md | 09:04:27 | 09:06:12 | 1m 45s |
| S506 | SXM597-User-Stories.md | 09:06:12 | 10:29:39 | 1h 23m 27s (incl. session-restart idle) |
| S506 | SXM597-ERD.md | 10:29:39 | 10:32:03 | 2m 24s |
| S506 | SXM597-Complete-Functional-Specification.md | 10:32:03 | 11:01:31 | 29m 28s |
| S507 | SXM595-Business-Rules-Wiki.md | 11:01:32 | 11:02:35 | 1m 03s |
| S507 | SXM595-User-Stories.md | 11:02:35 | 11:03:19 | 0m 44s |
| S507 | SXM595-ERD.md | 11:03:19 | 11:04:13 | 0m 54s |
| S507 | SXM595-Complete-Functional-Specification.md | 11:04:13 | 17:52:32 | 6h 48m 19s (incl. ECONNRESET idle) |
| S508 | SXM623-Business-Rules-Wiki.md | 17:52:32 | 17:57:07 | 4m 35s |
| S508 | SXM623-User-Stories.md | 17:57:07 | 17:58:19 | 1m 12s |
| S508 | SXM623-ERD.md | 17:58:19 | 17:59:37 | 1m 18s |
| S508 | SXM623-Complete-Functional-Specification.md | 17:59:37 | 18:36:51 | 37m 14s |
| S509 | SXM561-Business-Rules-Wiki.md | 18:36:51 | 18:38:57 | 2m 06s |
| S509 | SXM561-User-Stories.md | 18:38:57 | 20:25:05 | 1h 46m 08s (incl. server-restart idle) |
| S509 | SXM561-ERD.md | 20:25:05 | 20:26:16 | 1m 11s |
| S509 | SXM561-Complete-Functional-Specification.md | 20:26:16 | 20:30:05 | 3m 49s |
| S510 | SXM559-Business-Rules-Wiki.md | 20:30:05 | 20:35:04 | 4m 59s |
| S510 | SXM559-User-Stories.md | 20:35:04 | 20:35:47 | 0m 43s |
| S510 | SXM559-ERD.md | 20:35:47 | 20:37:52 | 2m 05s |
| S510 | SXM559-Complete-Functional-Specification.md | 20:37:52 | 21:06:38 | 28m 46s |

All times 2026-12-19. Three durations include long idle gaps from session
restarts / connection resets (marked); they are not active generation time.

### 8.3 Batch Total

| Item | Value |
|---|---|
| Modules | 5 (S506, S507, S508, S509, S510) |
| Files written | 20 (4 per module) |
| Total content size | 214006 bytes (S506 37485, S507 39207, S508 47437, S509 48608, S510 41269) |
| Wall clock | 2026-12-19 09:04:27 to 21:06:38 = 12h 02m 11s |
| Idle gaps (3 session restarts) | approx. 9h 58m |
| Active generation time | approx. 2h 04m |
| Build log lines | 40 START/DONE pairs + this report |

### 8.4 Missing-Source Summary (Not found after full BIBASSRC search)

| Program | Affected modules | Role |
|---|---|---|
| SXM505 | S506, S507, S508, S509, S510 | exam search (all five screens) |
| SXM542 | S506, S507 | individual exam notice printer |
| SXM596CL | S506, S507 | batch exam notice controller |
| SXM592 | S507 | print notice by candidate number |
| SXM593 | S507 | print notice by school |
| SXM596A | S508 | back-of-page overlay for SXM618IP |
| DEV583CL | S508 | post-print email report |
| STC501 | S509 | YMS teacher search |
| STC621 | S509 | non-YMS teacher search |
| SXM543CL | S509 | examiner search controller |

Available via CTLSRC / MMSRC / staging shortcuts: SGM580, SGM525, DATE10,
DAT506, DAT507, TBLSTR, MENU16, MSGJOBQ, MBRGET, ADDMBR, ZAPMBR, ADDLFMBR,
GETALP, TBLF04. SGM526 and SST510 are staging placeholders only but their
BIBASSRC/SCSRC path is recorded in the placeholder header, so they are
classified Available (placeholder).

Flagged for review (dead / orphaned code):
1. SXM623.RPG (09032C) -- orphaned error-27 OUTCDA check after commented-out
   SCHUAL chain / SGM527 call.
2. SXM559.RPG (08032C) -- orphaned error-3 check after commented-out SCHUAL
   chain / SGM527 call.
3. SXM560.RPG (281223) -- dead 15111C result-printing block after SXEORS
   calculation and SXE695 call removed.
4. SXM561 vs SXM623 / SXM559 -- inconsistent school-authorisation control
   (active in SXM561, commented out in the other two).
