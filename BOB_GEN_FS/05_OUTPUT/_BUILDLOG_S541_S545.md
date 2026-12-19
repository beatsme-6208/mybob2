# Build Log S541-S545 (batch of 5)
[2026-12-19 09:00:27] START S541 SST761-Business-Rules-Wiki.md
[2026-12-19 09:03:45] DONE S541 SST761-Business-Rules-Wiki.md
[2026-12-19 09:05:26] START S541 SST761-User-Stories.md
[2026-12-19 10:28:56] DONE S541 SST761-User-Stories.md
[2026-12-19 10:29:02] START S541 SST761-ERD.md
[2026-12-19 10:31:22] DONE S541 SST761-ERD.md
[2026-12-19 10:31:22] START S541 SST761-Complete-Functional-Specification.md
[2026-12-19 20:28:42] START S541 SST761-Business-Rules-Wiki.md (errata: run-at date/time direction)
[2026-12-19 20:28:42] DONE  S541 SST761-Business-Rules-Wiki.md (errata)
[2026-12-19 20:28:43] START S541 SST761-User-Stories.md (errata)
[2026-12-19 20:28:43] DONE  S541 SST761-User-Stories.md (errata)
[2026-12-19 21:03:10] DONE  S541 SST761-Complete-Functional-Specification.md (59282 bytes; full BR/US/ERD embed; errata applied)
[2026-12-19 21:08:17] START S542 SST626-Business-Rules-Wiki.md
[2026-12-19 23:35:00] DONE  S542 SST626-Business-Rules-Wiki.md
[2026-12-19 23:35:00] START S542 SST626-User-Stories.md
[2026-12-19 23:35:42] DONE  S542 SST626-User-Stories.md
[2026-12-19 23:35:42] START S542 SST626-ERD.md
[2026-12-19 23:39:42] DONE  S542 SST626-ERD.md
[2026-12-19 23:39:42] START S542 SST626-Complete-Functional-Specification.md
[2026-12-19 23:48:17] DONE  S542 SST626-Complete-Functional-Specification.md
[2026-12-19 23:50:37] START S543 SST693-Business-Rules-Wiki.md
[2026-12-19 23:54:03] DONE  S543 SST693-Business-Rules-Wiki.md
[2026-12-19 23:54:03] START S543 SST693-User-Stories.md
[2026-12-19 23:54:50] DONE  S543 SST693-User-Stories.md
[2026-12-19 23:54:50] START S543 SST693-ERD.md
[2026-12-19 23:57:31] DONE  S543 SST693-ERD.md
[2026-12-19 23:57:31] START S543 SST693-Complete-Functional-Specification.md
[2026-12-20 00:08:56] DONE  S543 SST693-Complete-Functional-Specification.md
[2026-12-20 00:12:27] START S544 SST912-Business-Rules-Wiki.md
[2026-12-20 00:14:52] DONE  S544 SST912-Business-Rules-Wiki.md
[2026-12-20 00:14:52] START S544 SST912-User-Stories.md
[2026-12-20 00:15:43] DONE  S544 SST912-User-Stories.md
[2026-12-20 00:15:43] START S544 SST912-ERD.md
[2026-12-20 00:17:53] DONE  S544 SST912-ERD.md
[2026-12-20 00:17:53] START S544 SST912-Complete-Functional-Specification.md
[2026-12-20 00:24:52] DONE  S544 SST912-Complete-Functional-Specification.md
[2026-12-20 00:24:52] START S545 SST777-Business-Rules-Wiki.md
[2026-12-20 00:30:26] DONE  S545 SST777-Business-Rules-Wiki.md
[2026-12-20 00:30:26] START S545 SST777-User-Stories.md
[2026-12-20 00:31:12] DONE  S545 SST777-User-Stories.md
[2026-12-20 00:31:12] START S545 SST777-ERD.md
[2026-12-20 00:33:18] DONE  S545 SST777-ERD.md
[2026-12-20 00:33:18] START S545 SST777-Complete-Functional-Specification.md
[2026-12-20 00:40:53] DONE  S545 SST777-Complete-Functional-Specification.md

---
# SECTION 8 - FINAL BATCH REPORT (S541-S545)
Generated: 2026-12-20 (batch complete)

## 8.1 Deliverables and File Sizes (bytes)

| Module | Program | BR Wiki | User Stories | ERD | Functional Spec | Total |
|---|---|---|---|---|---|---|
| S541 Student Cnt By Age/Grp/Lvl/Clss | SST761 | 18728 | 6432 | 12592 | 59282 | 97034 |
| S542 Retention and Dropout Report | SST626 | 24957 | 6782 | 17774 | 70813 | 120326 |
| S543 Retention To Extension Crses | SST693 | 30737 | 7611 | 24116 | 87655 | 150119 |
| S544 Active Student By Sch/Base/Course | SST912 | 19597 | 5418 | 14852 | 55809 | 95676 |
| S545 Retention To Extension By Teacher | SST777 | 28062 | 7422 | 18511 | 73040 | 127035 |
| BATCH TOTAL (20 files) | | 122081 | 33665 | 87845 | 346599 | 590190 |

All 20 markdown deliverables exist and are verified on disk (no .docx/.jpg in this batch; mermaid source blocks included inline per markdown-only mandate).

## 8.2 Per-Module Summary

### S541 - Student Cnt By Age/Grp/Lvl/Clss (SST761)
- Auth type: No SGM580/GETUSR call in the CL wrapper; a per-school authorisation rule (ERR09) exists in the panel but its upstream call is commented out in the staged source.
- Top findings: panel collects report month and multi-selects; batch job SST762JQ announced via MSGJOBQ. ERRATA applied post-build: the run-at date/time checks reject PAST dates/times, not future ones (BR wiki + User Stories corrected in an errata pass at 20:28; FS written with corrected text).
- Not-found deps: MBRGET/ADDMBR/ZAPMBR family; report companion programs of the batch chain where not staged.

### S542 - Retention and Dropout Report (SST626)
- Auth type: Panel entry authorisation gate - users found on SCHUCT are passed to SGM580 (user group SCH, minimum level 9, program name SST626); the reason the panel exits after SGM580 for listed users is undocumented in source.
- Top findings: first-stage extractor SST627/SST627JQ staged only in this module folder; run queue resolved 9328 then 9322; 16-error panel (ERR16 = course unit, ERR15 = school).
- Not-found deps: report programs of the batch chain (not staged); MBRGET/ADDMBR/ZAPMBR.

### S543 - Retention To Extension Crses (SST693)
- Auth type: Same SCHUCT + SGM580 entry gate as S542 (user group SCH, minimum level 9, program name SST693); CL wrapper performs no SGM580/GETUSR call.
- Top findings: reuses SST627 (staged in S542 folder) as first-stage extractor, documented by cross-reference; run queue ref 8228; teacher validated via STCMST + ARR004; up to 3 advancement matches per student; class window built from Commencement Month only; SGMCUA loop commented out (06083); 19-error panel (ERR16 = Teacher # invalid, ERR19 = course unit - numbering differs from S542, not copied across).
- Not-found deps: SST695/SST696/SST697/SST698/SST699 report programs; SST634-SST637, SST629-SST631, SST748; MBRGET/ADDMBR/ZAPMBR. Available: ARR004 (FASRC), SST632/SST633 (staged _SUBPROGRAMS).

### S544 - Active Student By Sch/Base/Course (SST912)
- Auth type: No panel/CL entry gate (menu-level + object authority only); report applies a base-access filter (SCHCPD) for users not on SCHUCT with subscription level other than A.
- Top findings: report population = active enrolment inventory (SENENR) via OPNQRYF query view (month, status ACT, non-negative counts) sorted base/course/level/type/school; working school list populated by SST914 (not staged); per-school column accumulation with 2nd printer file for schools 17-32 (added 16/10/2020); run queue 8228; staged SST913.RPG copy truncated at O-spec header and PRTSCH call sites commented out.
- Not-found deps: SST914, DAT509, MBRGET, ADDMBR, ZAPMBR; SENENR + several master file definitions not staged.

### S545 - Retention To Extension By Teacher (SST777)
- Auth type: No panel/CL entry gate (menu-level + object authority only); the per-user store-access check (SCHUAL + SGM527, 24022) is commented out in the staged panel copy - ERR15 exists with no active code path.
- Top findings: blank = all expansion for school base / course unit / teacher; up to 3 extension matches per retention record (same student, class starting after retention class end, unit in candidate set built from SGMCCV + SGMCU; SGMCUA advance-to source commented out 06083); exit-status filter removed 14/03/2007; 8 working files + 4 logical views per request; 16-error panel (ERR14 defined but no active set point; Cmd06 Search Teacher# has no handler).
- Not-found deps: SST781 (class extraction), SST779 (details report), SST782/SST780 (summary reports) - all printed report content Unable to determine from source code; MBRGET, ADDMBR, ZAPMBR, ADDLFMBR. Available: SST632/SST633 (_SUBPROGRAMS), ARR004 (FASRC).

## 8.3 Per-Document Durations (from START/DONE log pairs)

| Module | BR Wiki | User Stories | ERD | Functional Spec | Module wall clock |
|---|---|---|---|---|---|
| S541 | 00:03:18 (+errata pass ~00:00:01) | 01:23:30 | 00:02:20 | 10:31:48 (includes machine sleep interval) | 12:02:43 (incl. sleep + errata) |
| S542 | 02:26:43 | 00:00:42 | 00:04:00 | 00:08:35 | 02:40:00 |
| S543 | 00:03:26 | 00:00:47 | 00:02:41 | 00:11:25 | 00:18:19 |
| S544 | 00:02:25 | 00:00:51 | 00:02:10 | 00:06:59 | 00:12:25 |
| S545 | 00:05:34 | 00:00:46 | 00:02:06 | 00:07:35 | 00:16:01 |

## 8.4 Batch Totals

- First START: 2026-12-19 09:00:27 (S541 BR wiki); last DONE: 2026-12-20 00:40:53 (S545 FS).
- Batch wall clock: 15:40:26, of which a machine sleep (~2.3 h around 21:00 on 12-19) falls inside the S541 FS interval; effective build time excluding sleep is approximately 13:15.
- 20/20 deliverables written; 2 errata re-writes logged for S541; 1 takeover/resume from a stalled session mid-batch (state verified from this log).

## 8.5 Missing-Source Summary (batch-wide)

- Working-file utilities: MBRGET, ADDMBR, ZAPMBR, ADDLFMBR - Not found (library UNKNOWN per AGENTS.md) - affects all 5 modules.
- Report/extraction companions not staged: S542 report programs; SST695-SST699 + SST634-SST637/629-SST631/SST748 (S543); SST914 + DAT509 (S544); SST781 + SST779/SST780/SST782 (S545 - all three report layouts and the class extraction criteria are Unable to determine from source code).
- Staged-copy defects: SST913.RPG truncated at O-spec header (S544); commented-out code blocks documented per module (SGMCUA 06083 in S543/S545, PRTSCH in S544, store-access 24022 in S545, per-school auth in S541, exit-status filter 14037 in S545).
- Available and used: ARR004 (FASRC), SST632/SST633 (staged _SUBPROGRAMS), CTLSRC date/menu/job utilities (DAT505/506/507/508, IDATE, SGM525, SGM527, DATCHG, DATGET, DATE10, MENU16, MSGJOBQ).

## 8.6 Batch Status

COMPLETE - all 20 files present and verified; no open items.
