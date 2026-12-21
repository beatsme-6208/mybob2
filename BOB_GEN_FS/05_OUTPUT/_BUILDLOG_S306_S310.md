[2026-12-18 07:06:10] START  S306 STC883-Business-Rules-Wiki.md
[2026-12-18 07:16:36] DONE   S306 STC883-Business-Rules-Wiki.md
[2026-12-18 07:16:36] START  S306 STC883-User-Stories.md
[2026-12-18 07:18:47] DONE   S306 STC883-User-Stories.md
[2026-12-18 07:18:47] START  S306 STC883-ERD.md
[2026-12-18 07:21:04] DONE   S306 STC883-ERD.md
[2026-12-18 07:21:04] START  S306 STC883-Complete-Functional-Specification.md
[2026-12-18 07:28:11] DONE   S306 STC883-Complete-Functional-Specification.md
[2026-12-18 07:28:11] START  S307 STC838-Business-Rules-Wiki.md
[2026-12-18 07:29:26] DONE   S306 STC883-ERD.md
[2026-12-18 07:29:26] START  S306 STC883-Complete-Functional-Specification.md
[2026-12-18 07:34:15] DONE   S307 STC838-Business-Rules-Wiki.md
[2026-12-18 07:34:15] START  S307 STC838-User-Stories.md
[2026-12-18 07:35:14] DONE   S307 STC838-User-Stories.md
[2026-12-18 07:35:14] START  S307 STC838-ERD.md
[2026-12-18 08:12:14] START  S306 STC883-Business-Rules-Wiki.md
[2026-12-18 08:14:37] DONE   S306 STC883-Business-Rules-Wiki.md
[2026-12-18 08:14:37] START  S306 STC883-User-Stories.md
[2026-12-18 08:15:04] DONE   S306 STC883-User-Stories.md
[2026-12-18 08:15:04] START  S306 STC883-ERD.md
[2026-12-18 08:15:32] DONE   S306 STC883-ERD.md
[2026-12-18 08:15:32] START  S306 STC883-Complete-Functional-Specification.md
[2026-12-18 08:16:44] DONE   S306 STC883-Complete-Functional-Specification.md
[2026-12-18 08:17:10] START  S307 STC838-ERD.md
[2026-12-18 08:17:33] DONE   S307 STC838-ERD.md
[2026-12-18 08:17:33] START  S307 STC838-Complete-Functional-Specification.md
[2026-12-18 08:18:39] DONE   S307 STC838-Complete-Functional-Specification.md
[2026-12-18 08:18:39] START  S308 STC681-Business-Rules-Wiki.md
[2026-12-18 08:19:57] DONE   S308 STC681-Business-Rules-Wiki.md
[2026-12-18 08:19:57] START  S308 STC681-User-Stories.md
[2026-12-18 08:20:13] DONE   S308 STC681-User-Stories.md
[2026-12-18 08:20:13] START  S308 STC681-ERD.md
[2026-12-18 08:20:31] DONE   S308 STC681-ERD.md
[2026-12-18 08:20:32] START  S308 STC681-Complete-Functional-Specification.md
[2026-12-18 08:21:30] DONE   S308 STC681-Complete-Functional-Specification.md
[2026-12-18 08:21:30] START  S309 STC673-Business-Rules-Wiki.md
[2026-12-18 08:22:55] DONE   S309 STC673-Business-Rules-Wiki.md
[2026-12-18 08:22:55] START  S309 STC673-User-Stories.md
[2026-12-18 08:23:10] DONE   S309 STC673-User-Stories.md
[2026-12-18 08:23:10] START  S309 STC673-ERD.md
[2026-12-18 08:23:28] DONE   S309 STC673-ERD.md
[2026-12-18 08:23:29] START  S309 STC673-Complete-Functional-Specification.md
[2026-12-18 08:46:59] DONE   S309 STC673-Complete-Functional-Specification.md
[2026-12-18 08:46:59] START  S310 STC664-Business-Rules-Wiki.md
[2026-12-18 08:47:30] DONE   S310 STC664-Business-Rules-Wiki.md
[2026-12-18 08:47:30] START  S310 STC664-User-Stories.md
[2026-12-18 08:47:47] DONE   S310 STC664-User-Stories.md
[2026-12-18 08:47:47] START  S310 STC664-ERD.md
[2026-12-18 08:48:04] DONE   S310 STC664-ERD.md
[2026-12-18 08:48:04] START  S310 STC664-Complete-Functional-Specification.md
[2026-12-18 08:49:11] DONE   S310 STC664-Complete-Functional-Specification.md

================================================================
FINAL REPORT -- BATCH S306-S310 (per S301_S350_DOC_BUILD_INSTRUCTIONS.md section 8)
Generated: 
2026-12-18 08:49:32
================================================================

PER-MODULE SUMMARY (20 files, all Markdown, Business View v2, mermaid placeholder diagrams):

S306 | STC883 | Comm. Teacher Deployment Hours Maintenance | Auth: SGM580 SCH MINLVL=1 | Files: BR-Wiki 29152B, UserStories 11162B, ERD 11453B, FS 33204B
  Findings: 934L OPM RPG; community (non-contract) teachers only via STCCNT exclusion; peak type DERIVED from SGMOPN/SGMOPD; STCTDH update w/ auto-lock; clash check via STCTDHL4; facility handling commented out (lines 87/331/419).
  Not found deps: SGM525, DAT506, DAT508, TIM501.

S307 | STC838 | Teacher Deployment Hrs Mtd (EDU) / Fixed Pay | Auth: SGM580 SCH MINLVL=1 | Files: BR-Wiki 33668B (pre-existing, verified + availability marks corrected), UserStories 10480B (pre-existing, verified), ERD 9098B, FS 30750B
  Findings: find-one-record workflow on shared STCTDH type 1; school-or-licensee location polymorphism (TBLSTR/SFCSTR); peak type KEYED by user (unlike STC883); DEV500 locked-record prompt; no clash check; controller passes 6 dead parameters.
  Not found deps: SGM525, DAT506, DAT508.

S308 | STC681 | Teacher General Comments Entry | Auth: SGM580 SCH MINLVL=1 | Files: BR-Wiki 8723B, UserStories 4992B, ERD 7282B, FS 24956B
  Findings: read-only list/dispatcher over shared comment file SGMCOM (class STCMST, type 1); mutations delegated to STC682, detail to STC683, print to STC684CL; creator names via MENUPRL2; staged RPG capture truncated (317L, ends inside ERR table, no D-specs).
  Not found deps: STC682, STC683, STC684CL, DAT508.

S309 | STC673 | Extract Teacher Info & 6 Mths Tching Avg | Auth: SGM580 SCH MINLVL=1 | Files: BR-Wiki 10894B, UserStories 5165B, ERD 7280B, FS 30628B
  Findings: submit-from-screen batch pair; per-run multi-member work files WRKDPT/WRKDLC (MBRGET/ADDMBR/OVRDBF, ZAPMBR on cancel); multi-select via SST632/SST681; job queue via MENU16 option 9322; submits STC674JQ; 24076 change replaced blank flag A->N; SCHUAL definition commented out (authority-check state ambiguous).
  Not found deps: STC674JQ, SST681, IDATE, DAT506, DAT508, SGM525, MBRGET, ADDMBR, ZAPMBR.

S310 | STC664 | Extract 6/12 Months Teaching Hours | Auth: NONE in staged controller (flagged) | Files: BR-Wiki 11197B, UserStories 5261B, ERD 7362B, FS 30970B
  Findings: sibling of STC673 (same work files, same queue pick); Option 1=6mo/2=12mo added by stamp 281112; submits STC665JQ; STC664CL has NO RTVUSRPRF/SGM580 call -- AGENTS.md note about PRGNM=SWS556 does NOT match staged source, flagged for live re-read.
  Not found deps: STC665JQ, SST681, IDATE, DAT506, DAT508, SGM525, MBRGET, ADDMBR, ZAPMBR.

BATCH TOTALS:
  Earliest START: 2026-12-18 07:06:10 | Latest DONE: 2026-12-18 08:49:11
  (log contains a prior-session block 07:06-08:17 re-running S306/S307 docs; effective current-session writes 08:12-08:49)
  Total deliverables: 20 Markdown files (~365 KB). No .docx, no rendered images, no mermaid.ink -- per instructions.

MISSING SOURCES LIST (documented as Not found / Known Gaps):
  S306: SGM525, DAT506, DAT508, TIM501
  S307: SGM525, DAT506, DAT508
  S308: STC682, STC683, STC684CL, DAT508 (+ truncated STC681.RPG capture)
  S309: STC674JQ, SST681, IDATE, DAT506, DAT508, SGM525, MBRGET, ADDMBR, ZAPMBR
  S310: STC665JQ, SST681, IDATE, DAT506, DAT508, SGM525, MBRGET, ADDMBR, ZAPMBR (+ truncated STC664.RPG ERR table)
  Shared: all STC*/SFC* physical-file DDS not staged locally (field meanings derived from program usage).
================================================================
