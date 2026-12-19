# Build Log -- Batch S511-S515 (md only)

[2026-12-19 08:51:04] START  S511 SXM599-Business-Rules-Wiki.md
[2026-12-19 08:55:52] DONE   S511 SXM599-Business-Rules-Wiki.md
[2026-12-19 08:55:52] START  S511 SXM599-User-Stories.md
[2026-12-19 08:57:08] DONE   S511 SXM599-User-Stories.md
[2026-12-19 08:57:08] START  S511 SXM599-ERD.md
[2026-12-19 08:58:48] DONE   S511 SXM599-ERD.md
[2026-12-19 08:58:48] START  S511 SXM599-Complete-Functional-Specification.md
[2026-12-19 09:05:08] DONE   S511 SXM599-Complete-Functional-Specification.md
[2026-12-19 10:29:35] START  S512 SXM590-Business-Rules-Wiki.md
[2026-12-19 10:32:33] DONE   S512 SXM590-Business-Rules-Wiki.md
[2026-12-19 10:32:33] START  S512 SXM590-User-Stories.md
[2026-12-19 10:33:28] DONE   S512 SXM590-User-Stories.md
[2026-12-19 10:33:28] START  S512 SXM590-ERD.md
[2026-12-19 11:00:26] DONE   S512 SXM590-ERD.md
[2026-12-19 11:00:26] START  S512 SXM590-Complete-Functional-Specification.md
[2026-12-19 18:02:38] DONE   S512 SXM590-Complete-Functional-Specification.md
[2026-12-19 20:38:17] START  S513 SFC734-Business-Rules-Wiki.md
[2026-12-19 21:07:58] DONE   S513 SFC734-Business-Rules-Wiki.md
[2026-12-19 21:07:58] START  S513 SFC734-User-Stories.md
[2026-12-19 21:09:40] DONE   S513 SFC734-User-Stories.md
[2026-12-19 21:09:40] START  S513 SFC734-ERD.md
[2026-12-19 21:14:17] DONE   S513 SFC734-ERD.md
[2026-12-19 21:14:17] START  S513 SFC734-Complete-Functional-Specification.md
[2026-12-19 23:40:16] DONE   S513 SFC734-Complete-Functional-Specification.md
[2026-12-19 23:44:45] START  S514 SXM568-Business-Rules-Wiki.md
[2026-12-19 23:49:59] DONE   S514 SXM568-Business-Rules-Wiki.md
[2026-12-19 23:49:59] START  S514 SXM568-User-Stories.md
[2026-12-19 23:50:55] DONE   S514 SXM568-User-Stories.md
[2026-12-19 23:50:55] START  S514 SXM568-ERD.md
[2026-12-19 23:52:46] DONE   S514 SXM568-ERD.md
[2026-12-19 23:52:46] START  S514 SXM568-Complete-Functional-Specification.md
[2026-12-20 00:00:32] DONE   S514 SXM568-Complete-Functional-Specification.md
[2026-12-20 00:10:21] START  S515 SXM683-Business-Rules-Wiki.md
[2026-12-20 00:14:33] DONE   S515 SXM683-Business-Rules-Wiki.md
[2026-12-20 00:14:33] START  S515 SXM683-User-Stories.md
[2026-12-20 00:15:46] DONE   S515 SXM683-User-Stories.md
[2026-12-20 00:15:46] START  S515 SXM683-ERD.md
[2026-12-20 00:19:21] DONE   S515 SXM683-ERD.md
[2026-12-20 00:19:21] START  S515 SXM683-Complete-Functional-Specification.md
[2026-12-20 00:41:48] DONE   S515 SXM683-Complete-Functional-Specification.md

---

## Section 8 -- Batch Report (S511-S515)

Compiled: 2026-12-20 (local machine time). Durations are computed from the
START/DONE lines above.

### 8.1 Per-Module Summary

| S No | Module (primary program) | Wiki (bytes) | User Stories (bytes) | ERD (bytes) | FS (bytes) | Auth pattern | Top findings | Not-found dependencies |
|---|---|---|---|---|---|---|---|---|
| S511 | HG Grade Exam Result Notice Letter (SXM599) | 19139 | 7358 | 10045 | 47861 | SGM580 (SCH, MINLVL 1, PRGNM 'SXM599') | HG category gate; batch from SXMSDHL2 (status 'C', YYMM = period); per-line From/To validation; 'X' lines -> SXM605CL batch, 'I' lines -> SXM606 individual print | SXM505, SXM592, SXM593, SXM605CL, SXM606 |
| S512 | Exam Certificates Printing (SXM590) | 17025 | 6338 | 12240 | 50737 | SGM580 (SCH, MINLVL 1, PRGNM 'SXM590') | No category gate; passed-candidate count via SXMSDD + SXMEAP (SXEORS not blank/'F'/'Q'); 'I' -> SXM591, 'X' -> SXM616CL; companion AFPDS 66x80 printer staged | SXM505, SXM591, SXM592, SXM593, SXM616CL |
| S513 | Prt Licencee Cert Collection List (SFC734) | 21610 | 6794 | 15796 | 61137 | SGM580 (SCH, MINLVL 1, PRGNM 'SFC734') | CLP passes 5 by-ref parameters (KEY1 'KA'/'KG'); batch SFC735 prints 18 lines/page with 36-underscore signature line from ERR table row 1; *XM695 result translation commented out (151121/281223) and Result column removed; error 3 (school authorisation) defined but unreachable | MENU16 (job queue); *XM695 (commented-out only) |
| S514 | Examination Fee Table Listing (SXM568) | 21256 | 6568 | 13643 | 61823 | NONE -- no SGM580/GETUSR in SXM568CL (auth gap documented) | WRKDPT temporary-member staging (MBRGET/ADDMBR/OVRDBF/ZAPMBR); 'A'/'I' status filter vs end date and system date (zero end date = 99999999); GST via GETGST (option 7503 + INVDAT date, century inferred); examiner fee hidden (removed 25/02/2016) but still added to the total; WRKDLB override leftover; error 3 dead | MENU16 (job queue); SXM566 (multi-exam) |
| S515 | Exam Payment By Sch/Period/Grade (SXM683) | 34363 | 9347 | 25319 | 97493 | NONE -- no SGM580/GETUSR in SXM683CL (auth gap documented); school scope bounded by MENUPRF/SGM527 authorised schools | Dual selection members (WRKDLC schools, WRKDPT exams) under one MBRGET name; optional scheduled run (SCDDATE/SCDTIME); "all authorised schools" and "all exams" expanded in the batch job; exam period mandatory since 24/06/2016 but no longer filters lines (exam selection does); IN11/IN12 header lines disabled; WRKDPT F-spec input-only although WRITER used; option 9325 job-queue lookup unused; SBMJOB names no JOB() while MSGJOBQ references 'SXM684JQ' | MENU16 (job queue); SXM566 (multi-exam); SXM505 (commented-out only) |

### 8.2 Per-Document Durations

| S No | Document | START | DONE | Duration |
|---|---|---|---|---|
| S511 | SXM599-Business-Rules-Wiki.md | 2026-12-19 08:51:04 | 2026-12-19 08:55:52 | 00:04:48 |
| S511 | SXM599-User-Stories.md | 2026-12-19 08:55:52 | 2026-12-19 08:57:08 | 00:01:16 |
| S511 | SXM599-ERD.md | 2026-12-19 08:57:08 | 2026-12-19 08:58:48 | 00:01:40 |
| S511 | SXM599-Complete-Functional-Specification.md | 2026-12-19 08:58:48 | 2026-12-19 09:05:08 | 00:06:20 |
| S512 | SXM590-Business-Rules-Wiki.md | 2026-12-19 10:29:35 | 2026-12-19 10:32:33 | 00:02:58 |
| S512 | SXM590-User-Stories.md | 2026-12-19 10:32:33 | 2026-12-19 10:33:28 | 00:00:55 |
| S512 | SXM590-ERD.md | 2026-12-19 10:33:28 | 2026-12-19 11:00:26 | 00:26:58 |
| S512 | SXM590-Complete-Functional-Specification.md | 2026-12-19 11:00:26 | 2026-12-19 18:02:38 | 07:02:12 |
| S513 | SFC734-Business-Rules-Wiki.md | 2026-12-19 20:38:17 | 2026-12-19 21:07:58 | 00:29:41 |
| S513 | SFC734-User-Stories.md | 2026-12-19 21:07:58 | 2026-12-19 21:09:40 | 00:01:42 |
| S513 | SFC734-ERD.md | 2026-12-19 21:09:40 | 2026-12-19 21:14:17 | 00:04:37 |
| S513 | SFC734-Complete-Functional-Specification.md | 2026-12-19 21:14:17 | 2026-12-19 23:40:16 | 02:25:59 |
| S514 | SXM568-Business-Rules-Wiki.md | 2026-12-19 23:44:45 | 2026-12-19 23:49:59 | 00:05:14 |
| S514 | SXM568-User-Stories.md | 2026-12-19 23:49:59 | 2026-12-19 23:50:55 | 00:00:56 |
| S514 | SXM568-ERD.md | 2026-12-19 23:50:55 | 2026-12-19 23:52:46 | 00:01:51 |
| S514 | SXM568-Complete-Functional-Specification.md | 2026-12-19 23:52:46 | 2026-12-20 00:00:32 | 00:07:46 |
| S515 | SXM683-Business-Rules-Wiki.md | 2026-12-20 00:10:21 | 2026-12-20 00:14:33 | 00:04:12 |
| S515 | SXM683-User-Stories.md | 2026-12-20 00:14:33 | 2026-12-20 00:15:46 | 00:01:13 |
| S515 | SXM683-ERD.md | 2026-12-20 00:15:46 | 2026-12-20 00:19:21 | 00:03:35 |
| S515 | SXM683-Complete-Functional-Specification.md | 2026-12-20 00:19:21 | 2026-12-20 00:41:48 | 00:22:27 |

### 8.3 Module Totals and Batch Total

| S No | Module | First START | Last DONE | Module duration |
|---|---|---|---|---|
| S511 | SXM599 | 2026-12-19 08:51:04 | 2026-12-19 09:05:08 | 00:14:04 |
| S512 | SXM590 | 2026-12-19 10:29:35 | 2026-12-19 18:02:38 | 07:33:03 |
| S513 | SFC734 | 2026-12-19 20:38:17 | 2026-12-19 23:40:16 | 03:01:59 |
| S514 | SXM568 | 2026-12-19 23:44:45 | 2026-12-20 00:00:32 | 00:15:47 |
| S515 | SXM683 | 2026-12-20 00:10:21 | 2026-12-20 00:41:48 | 00:31:27 |

- Sum of module durations: 11:36:20
- Inter-module gaps (not included in module durations): 04:14:24
- Batch wall-clock total (earliest START 2026-12-19 08:51:04 to latest DONE 2026-12-20 00:41:48): 15:50:44
- Notes: S512 FS (07:02:12) and S513 FS (02:25:59) include session-interruption /
  machine-sleep gaps between the START and DONE timestamps; S515 FS (00:22:27)
  was written in four tool calls because a single write exceeded the output
  limit.

### 8.4 Missing-Source Summary

- Not found in the staging mirror (any module): MENU16 (S513/S514/S515 job
  queue selection), SXM566 (S514/S515 multi-exam selection), SXM505 (S511,
  S512; commented-out in S515), SXM591/SXM592/SXM593/SXM605CL/SXM606 (S511,
  S512), SXM616CL (S512), *XM695 (S513, commented-out only).
- All database and work file .pf definitions are not staged in any of the five
  modules; every field/key statement is inferred from RPG usage and marked
  accordingly.
- Shared utilities confirmed staged in 01_SOURCE_FILE\_SUBPROGRAMS and marked
  Available in the documents: SGM580, SGM525, SGM527, DATE10, DAT505, DAT506,
  DAT507, DAT508, DATGET, DATCHG, IDATE, SST508, SST632, TBLF03, TBLF04,
  TBLSTR, MSGJOBQ, GETQJ, GETGST, MBRGET, ADDMBR, ZAPMBR. (MBRGET/ADDMBR/ZAPMBR
  were flagged "library UNKNOWN" in the batch plan but were confirmed staged in
  _SUBPROGRAMS before S514/S515 were written and are marked Available in these
  documents.)
- Menus are not staged: menu-level enforcement of access is "Unable to
  determine from source code" for all five modules.

### 8.5 Cross-Batch Findings

1. Authority gap: S514 (SXM568CL) and S515 (SXM683CL) perform no SGM580/GETUSR
   check, unlike S511-S513 which all call SGM580 (SCH, MINLVL 1).
2. Per-run work-file member pattern (MBRGET + ADDMBR + OVRDBF + ZAPMBR) is
   shared by S514 and S515; S515 extends it to four members (WRKDLC, WRKDPT,
   WRKSRY, WRKSRS) under a single member name, with cleanup performed by the
   batch job rather than the interactive job.
3. Dead and commented-out code is present in every module (unreachable error
   table rows, disabled report header lines, removed columns/branches); all are
   recorded in the Modification/Technical Observations sections of each FS.
4. Batch submission uses the MENU16 option-8228 job-queue pattern in S513/S514/
   S515; S515 adds optional scheduling (SCDDATE/SCDTIME) not present in the
   other four modules.

-- End of section 8 (batch S511-S515) --
