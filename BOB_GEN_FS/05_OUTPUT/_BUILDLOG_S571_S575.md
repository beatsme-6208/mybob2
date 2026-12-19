[2026-12-19 08:54:05] START  S571 SGM507-Business-Rules-Wiki.md
[2026-12-19 08:56:10] DONE   S571 SGM507-Business-Rules-Wiki.md
[2026-12-19 08:56:22] START  S571 SGM507-User-Stories.md
[2026-12-19 08:57:26] DONE   S571 SGM507-User-Stories.md
[2026-12-19 08:57:26] START  S571 SGM507-ERD.md
[2026-12-19 08:58:56] DONE   S571 SGM507-ERD.md
[2026-12-19 08:58:56] START  S571 SGM507-Complete-Functional-Specification.md
[2026-12-19 09:02:45] DONE   S571 SGM507-Complete-Functional-Specification.md
[2026-12-19 09:02:45] START  S572 SGM551-Business-Rules-Wiki.md
[2026-12-19 09:06:25] DONE   S572 SGM551-Business-Rules-Wiki.md
[2026-12-19 09:06:25] START  S572 SGM551-User-Stories.md
[2026-12-19 10:29:50] DONE   S572 SGM551-User-Stories.md
[2026-12-19 10:29:50] START  S572 SGM551-ERD.md
[2026-12-19 10:32:12] DONE   S572 SGM551-ERD.md
[2026-12-19 10:32:12] START  S572 SGM551-Complete-Functional-Specification.md
[2026-12-19 16:16:26] DONE   S572 SGM551-Complete-Functional-Specification.md
[2026-12-19 16:16:26] START  S573 SGM588-Business-Rules-Wiki.md
[2026-12-19 17:46:21] DONE   S573 SGM588-Business-Rules-Wiki.md
[2026-12-19 17:46:21] START  S573 SGM588-User-Stories.md
[2026-12-19 17:47:19] DONE   S573 SGM588-User-Stories.md
[2026-12-19 17:47:19] START  S573 SGM588-ERD.md
[2026-12-19 17:49:45] DONE   S573 SGM588-ERD.md
[2026-12-19 17:49:45] START  S573 SGM588-Complete-Functional-Specification.md
[2026-12-20 00:39:21] DONE   S573 SGM588-Complete-Functional-Specification.md
[2026-12-20 00:39:21] START  S574 SGM593-Business-Rules-Wiki.md
[2026-12-20 00:41:46] DONE   S574 SGM593-Business-Rules-Wiki.md
[2026-12-20 00:41:46] START  S574 SGM593-User-Stories.md
[2026-12-20 01:08:58] DONE   S574 SGM593-User-Stories.md
[2026-12-20 01:08:58] START  S574 SGM593-ERD.md
[2026-12-20 01:11:31] DONE   S574 SGM593-ERD.md
[2026-12-20 01:11:31] START  S574 SGM593-Complete-Functional-Specification.md
[2026-12-20 01:19:24] DONE   S574 SGM593-Complete-Functional-Specification.md
[2026-12-20 01:19:25] START  S575 SGM583-Business-Rules-Wiki.md
[2026-12-20 01:38:34] DONE   S575 SGM583-Business-Rules-Wiki.md
[2026-12-20 01:38:34] START  S575 SGM583-User-Stories.md
[2026-12-20 01:39:26] DONE   S575 SGM583-User-Stories.md
[2026-12-20 01:39:26] START  S575 SGM583-ERD.md
[2026-12-20 01:39:57] DONE   S575 SGM583-ERD.md
[2026-12-20 01:39:57] START  S575 SGM583-Complete-Functional-Specification.md
[2026-12-20 01:44:05] DONE   S575 SGM583-Complete-Functional-Specification.md
---

## Section 8 -- Final Report (batch S571-S575)

Batch: S501_S600 documentation build, modules S571-S575 (Music School Administration
enquiry modules). 20/20 documents complete. Markdown only (no docx/jpg/mermaid.ink);
Mermaid source blocks embedded in each document.

### 8.1 Modules Completed

| S No | Module | Program (Controller) | BR Wiki (bytes) | User Stories (bytes) | ERD (bytes) | FS (bytes) | Auth pattern | Top findings | Not-found dependencies (definitions not staged) |
|---|---|---|---|---|---|---|---|---|---|
| S571 | Course Code Enquiry | SGM507 (SGM507CL) | 13,756 | 6,754 | 7,950 | 29,673 | None (no SGM580 check) | Fully active module: 14-line course master subfile; Jan-2013 change filters to active (status 'A') courses only and renames code/number fields; X-select returns short name + course number; controller discards the returned values. | SGMCCTL1, SGMBSE, MENUCTL |
| S572 | Course Unit Enquiry | SGM551 (SGM551CL) | 17,682 | 7,193 | 12,827 | 38,478 | None (no SGM580 check) | Interactive logic (search entry, key toggle, paging, X-select, detail screen) commented out in the current source: module displays a single 10-line page ordered by unit short name, exit only via Cmd 01; sentinel unit number 999999 puts the module in enquiry-only mode; 4-key search design + detail screen fully documented for migration. | SGMCCU, SGMCCUL1, SGMCCUL2, SGMCCTJ1, SGMCCA, SGMCCT, SCHUSR, MENUCTL |
| S573 | Course Unit Conversion Enquiry | SGM588 (SGM588CL) | 15,593 | 6,099 | 8,635 | 31,782 | SGM580 school-user gate (caller 'SCH', min level 1, program 'SGM588') | Only module in the batch with an authorisation gate; Change/Roll handlers commented out so the list is a single un-paged 15-line pass from the start position; second read-only mode exists for a maintenance caller whose identity is Unable to determine from source code. | SGMCCU, SGMCCUL1, SGMCCV, MENUCTL |
| S574 | Subject Master Enquiry | SGM593 (SGM593CL) | 19,667 | 9,066 | 8,222 | 36,049 | None (no SGM580 check) | Key-indicator loop inside TOGGLE disabled: search-key indicators never set, so neither SETLL nor the page-load loop runs and the screen shows the header only (Cmd 01 exit); 25/10/13 'I' flag adds enquiry-only mode with the X-select return path inside the disabled selection block; orphan active line 130 in that block; KEY01/KEY02 description arrays never initialised; program header documents the keys with the wrong (course-unit) field names. | SGMSUB, SGMSUBL1, MENUCTL |
| S575 | Age Group Enquiry | SGM583 (SGM583CL) | 16,942 | 9,295 | 6,796 | 40,244 | None (no SGM580 check) | 12/06/12 "only enquiry" change only partially staged: the "if 999" test and its indicator switch are disabled while the rest is active, so the sentinel 999 always becomes the start code (silent SETLL miss, empty initial list) and, under a strict reading, X-select can return a code even from the menu path; unlike the siblings the 02/03 handlers are active (re-search and paging work); stray unused label "READER" (line 127); controller carries no header comment at all. | SGMAGE, MENUCTL |

### 8.2 Per-Document Durations (from this build log)

| Module | Document | START | DONE | Duration |
|---|---|---|---|---|
| S571 | SGM507-Business-Rules-Wiki.md | 2026-12-19 08:54:05 | 2026-12-19 08:56:10 | 00:02:05 |
| S571 | SGM507-User-Stories.md | 2026-12-19 08:56:22 | 2026-12-19 08:57:26 | 00:01:04 |
| S571 | SGM507-ERD.md | 2026-12-19 08:57:26 | 2026-12-19 08:58:56 | 00:01:30 |
| S571 | SGM507-Complete-Functional-Specification.md | 2026-12-19 08:58:56 | 2026-12-19 09:02:45 | 00:03:49 |
| S572 | SGM551-Business-Rules-Wiki.md | 2026-12-19 09:02:45 | 2026-12-19 09:06:25 | 00:03:40 |
| S572 | SGM551-User-Stories.md | 2026-12-19 09:06:25 | 2026-12-19 10:29:50 | 01:23:25 |
| S572 | SGM551-ERD.md | 2026-12-19 10:29:50 | 2026-12-19 10:32:12 | 00:02:22 |
| S572 | SGM551-Complete-Functional-Specification.md | 2026-12-19 10:32:12 | 2026-12-19 16:16:26 | 05:44:14 |
| S573 | SGM588-Business-Rules-Wiki.md | 2026-12-19 16:16:26 | 2026-12-19 17:46:21 | 01:29:55 |
| S573 | SGM588-User-Stories.md | 2026-12-19 17:46:21 | 2026-12-19 17:47:19 | 00:00:58 |
| S573 | SGM588-ERD.md | 2026-12-19 17:47:19 | 2026-12-19 17:49:45 | 00:02:26 |
| S573 | SGM588-Complete-Functional-Specification.md | 2026-12-19 17:49:45 | 2026-12-20 00:39:21 | 06:49:36 |
| S574 | SGM593-Business-Rules-Wiki.md | 2026-12-20 00:39:21 | 2026-12-20 00:41:46 | 00:02:25 |
| S574 | SGM593-User-Stories.md | 2026-12-20 00:41:46 | 2026-12-20 01:08:58 | 00:27:12 |
| S574 | SGM593-ERD.md | 2026-12-20 01:08:58 | 2026-12-20 01:11:31 | 00:02:33 |
| S574 | SGM593-Complete-Functional-Specification.md | 2026-12-20 01:11:31 | 2026-12-20 01:19:24 | 00:07:53 |
| S575 | SGM583-Business-Rules-Wiki.md | 2026-12-20 01:19:25 | 2026-12-20 01:38:34 | 00:19:09 |
| S575 | SGM583-User-Stories.md | 2026-12-20 01:38:34 | 2026-12-20 01:39:26 | 00:00:52 |
| S575 | SGM583-ERD.md | 2026-12-20 01:39:26 | 2026-12-20 01:39:57 | 00:00:31 |
| S575 | SGM583-Complete-Functional-Specification.md | 2026-12-20 01:39:57 | 2026-12-20 01:44:05 | 00:04:08 |

Notes: S572 FS (05:44:14), S573 BR wiki (01:29:55) and S573 FS (06:49:36) durations
include session interruptions. The S573 FS START was written in flight when the
server restarted; the file was verified complete on disk (contains "## 9A") and marked
DONE on restart. The S575 BR wiki duration includes the server-restart interruption
plus the post-restart verification and accuracy pass.

### 8.3 Batch Totals

| Measure | Value |
|---|---|
| Earliest START | 2026-12-19 08:54:05 (S571 BR wiki) |
| Latest DONE | 2026-12-20 01:44:05 (S575 FS) |
| Batch wall time | 16h 50m 00s |
| Sum of per-document durations | 16h 49m 47s |
| Documents | 20 of 20 (5 modules x 4: Business Rules Wiki, User Stories, ERD, Complete Functional Specification) |

### 8.4 Missing Source Summary

- All 15 module source files (3 per module: CLP, RPG, DSPF) are staged under
  01_SOURCE_FILE\ and were fully analysed. No required program source is missing from
  staging; no behaviour was guessed.
- Database file definitions are NOT staged and are marked "Not found (definition not
  staged; usage confirmed)" in each FS Appendix A; field details beyond program usage
  are documented as "Unable to determine from source code":
  - S571: SGMCCTL1, SGMBSE, MENUCTL
  - S572: SGMCCU, SGMCCUL1, SGMCCUL2, SGMCCTJ1, SGMCCA, SGMCCT, SCHUSR, MENUCTL
  - S573: SGMCCU, SGMCCUL1, SGMCCV, MENUCTL
  - S574: SGMSUB, SGMSUBL1, MENUCTL
  - S575: SGMAGE, MENUCTL
- External program references are all available per batch rules: DATE10 (CTLSRC),
  DAT507 (CTLSRC), TBLF04 (MMSRC), SGM580 (staged in _SUBPROGRAMS). No "Not found"
  program dependencies in this batch.

### 8.5 Verification

- Every FS contains "## 9A" with the full embedded ERD (verified on disk for S573 and
  S575; S571/S572 verified at completion in the prior session).
- All 20 files present under 05_OUTPUT\01_Music_School_Administration\57{1,2,3,4,5}_*\<PROG>\.
- Build log START/DONE pairs: 20 START lines and 20 DONE lines, in order.
