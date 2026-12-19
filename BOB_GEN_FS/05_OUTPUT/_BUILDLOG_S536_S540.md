[2026-12-19 08:58:29] START  S536 SEN533-Business-Rules-Wiki.md
[2026-12-19 09:01:53] DONE   S536 SEN533-Business-Rules-Wiki.md
[2026-12-19 09:01:53] START  S536 SEN533-User-Stories.md
[2026-12-19 09:03:03] DONE   S536 SEN533-User-Stories.md
[2026-12-19 09:03:03] START  S536 SEN533-ERD.md
[2026-12-19 09:04:19] DONE   S536 SEN533-ERD.md
[2026-12-19 09:04:19] START  S536 SEN533-Complete-Functional-Specification.md
[2026-12-19 11:01:15] DONE   S536 SEN533-Complete-Functional-Specification.md
[2026-12-19 11:03:31] START  S537 SGM632-Business-Rules-Wiki.md

[2026-12-19 20:25:04] START  S537 SGM632-Business-Rules-Wiki.md
[2026-12-19 20:27:13] DONE   S537 SGM632-Business-Rules-Wiki.md
[2026-12-19 20:27:13] START  S537 SGM632-User-Stories.md
[2026-12-19 20:28:11] DONE   S537 SGM632-User-Stories.md
[2026-12-19 20:28:11] START  S537 SGM632-ERD.md
[2026-12-19 20:29:24] DONE   S537 SGM632-ERD.md
[2026-12-19 20:29:24] START  S537 SGM632-Complete-Functional-Specification.md
[2026-12-19 23:41:01] DONE   S537 SGM632-Complete-Functional-Specification.md
[2026-12-20 00:13:50] START  S538 SST643-Business-Rules-Wiki.md
[2026-12-20 00:29:29] DONE   S538 SST643-Business-Rules-Wiki.md
[2026-12-20 00:29:29] START  S538 SST643-User-Stories.md
[2026-12-20 00:30:30] DONE   S538 SST643-User-Stories.md
[2026-12-20 00:30:30] START  S538 SST643-ERD.md
[2026-12-20 00:31:40] DONE   S538 SST643-ERD.md
[2026-12-20 00:31:40] START  S538 SST643-Complete-Functional-Specification.md
[2026-12-20 00:39:49] DONE   S538 SST643-Complete-Functional-Specification.md
[2026-12-20 00:39:49] START  S539 SST644-Business-Rules-Wiki.md
[2026-12-20 01:12:20] DONE   S539 SST644-Business-Rules-Wiki.md
[2026-12-20 01:12:20] START  S539 SST644-User-Stories.md
[2026-12-20 01:13:03] DONE   S539 SST644-User-Stories.md
[2026-12-20 01:13:03] START  S539 SST644-ERD.md
[2026-12-20 01:13:55] DONE   S539 SST644-ERD.md
[2026-12-20 01:13:55] START  S539 SST644-Complete-Functional-Specification.md
[2026-12-20 01:21:14] DONE   S539 SST644-Complete-Functional-Specification.md
[2026-12-20 01:28:17] START  S540 SST720-Business-Rules-Wiki.md
[2026-12-20 01:30:21] DONE   S540 SST720-Business-Rules-Wiki.md
[2026-12-20 01:30:21] START  S540 SST720-User-Stories.md
[2026-12-20 01:31:01] DONE   S540 SST720-User-Stories.md
[2026-12-20 01:31:01] START  S540 SST720-ERD.md
[2026-12-20 01:32:07] DONE   S540 SST720-ERD.md
[2026-12-20 01:32:07] START  S540 SST720-Complete-Functional-Specification.md
[2026-12-20 01:37:55] DONE   S540 SST720-Complete-Functional-Specification.md

---
# SECTION 8 - FINAL BATCH REPORT (S537-S540)
Generated: 2026-12-20 (batch of S537-S540 complete; S536 excluded - belongs to the previous owner, lines 1-8 of this log left untouched)

## 8.1 Deliverables and File Sizes (bytes)

| Module | Program | BR Wiki | User Stories | ERD | Functional Spec | Total |
|---|---|---|---|---|---|---|
| S537 Enrolment Generate Date Enquiry | SGM632 | 14714 | 5713 | 4830 | 34562 | 59819 |
| S538 Enrolment Student Class Count | SST643 | 23539 | 7962 | 10013 | 59625 | 101139 |
| S539 Age Group Distribution & Dropout | SST644 | 24113 | 8478 | 10615 | 61469 | 104675 |
| S540 Enrolment By Course Unit Book | SST720 | 29251 | 8932 | 15776 | 80315 | 134274 |
| BATCH TOTAL (16 files) | | 91617 | 31085 | 41234 | 235971 | 399907 |

All 16 markdown deliverables exist and are verified on disk (no .docx/.jpg in this batch; mermaid source blocks included inline per markdown-only mandate). FS files embed the full BR wiki (section 8), full User Stories (section 9) and the full ERD content (section 9A) - no pointers.

## 8.2 Per-Module Summary

### S537 - Enrolment Generate Date Enquiry (SGM632)
- Auth pattern: No SGM580/GETUSR in the SGM632C2 controller (menu + object authority only); module is read-only.
- Top findings: shared program SGM632 + screen SGM632FM serves 3 menu entries (SEN500 = this entry, SPM649 = S561, SST979 = SMS); month key 999999 = menu enquiry mode with X-selection returning the generate month/day to the caller; 14-line subfile; default search month changed to list start on 12/04/2024; controller date-utility chain commented out 02/05/2017; the shared folder is documented once for the family and cross-referenced to the S561 package (not duplicated).
- Not-found deps: SGMPTB (generation-date table PF definition - inferred from RPG/DSPF usage).

### S538 - Enrolment Student Class Count (SST643)
- Auth pattern: No SGM580/GETUSR in the staged entry path; batch-side output restriction via SCHUCT (user must be listed, else footers only), SCHCPD base-level access (SUSBSL 'A') and a per-record SGM527 school-authority check.
- Top findings: OPNQRYF on SENENR (month, status ACT, age group blank) ordered school/base/course/level/type; SEN505CL enrolment-count refresh called when the month is the system month or later; 4 reports (180 columns) via SST641; second OPNQRYF without the school key drives the all-school by course/level report SST954 (16/07/2012); SCHUAL lookup commented out 22/02/2012 so the SGM527 check runs per record without the gate; effective population of the prev-month/percentage columns is "Unable to determine from source code." (query key order vs KEYS1 mismatch caveat).
- Not-found deps: SEN505CL, SST954 (+ SST954RP/SST954R2), DAT509; SENENR/SCHUCT/SCHCPD PF definitions.

### S539 - Age Group Distribution & Dropout (SST644)
- Auth pattern: No SGM580/GETUSR in the staged entry path; batch-side restriction identical to S538 (SCHUCT / SCHCPD / per-record SGM527).
- Top findings: SST644CL/SST644/SST644FM are file-verified copies of the SST643* family (Compare-Object: only program names, screen title, change-bar stamps and the MSGJOBQ job name differ); query selection is month + status TRM/TFS/CMP/GRD/COV/TFT/ACT + age group not blank, to an OPNQRYF temporary file (no OVRPRTF - the PRTF carries its own 132-column, unlimited-page setting, text 'Dropout Student Count By Age Group'); no SEN505CL refresh (unlike S538); dropout counts per age group = SFESIO 'O' with status TRM/TFS (change 06058); drop percentages use integer division then multiply by 100; staging anomaly: the MENUPRF (line 13) and SCHCPD (line 16) F-spec lines have their spec character masked in columns 1-6 of the staged copy yet the files are chained at lines 136/197, so the compiled program file list is "Unable to determine from source code."; prev-month re-search population caveat as S538.
- Not-found deps: DAT509; SENENR/SCHUCT/SCHCPD PF definitions (SEN505CL not called from this module).

### S540 - Enrolment By Course Unit Book (SST720)
- Auth pattern: No SGM580/GETUSR in the staged entry path; an ACTIVE on-screen SGM527 school-authority check (error 9 "You are not authorised to access this school.") in CHKSTR for every entered school, plus a per-school SGM527 filter in the all-schools work file walk; the batch side has no user access check.
- Top findings: per-run isolation by work file member (MBRGET name) across WRKDLC/WRKDPT/WRKDBT/WRKDBTL4 with OVRDBF and ZAPMBR cleanup on both cancel and job-end paths; multi-select sub-screens SFC766 (stores, since 30/04/2014, replacing SST632) and SST640 (courses) write the selection work files directly; the SCHUAL gate is commented out (24/02/2012) but the SGM527 call blocks are active (verified byte-level, column 7); the SFLINO <= 5 licensee-store restriction was removed 08/03/2018; no not-future-month check (unlike S538/S539); report window built from numeric day offsets (+0/+14/+27/+30 from day 01) rather than calendar month ends; unit print flag SGURPT 'Y' gate (07/2011); direct-print O-specs removed from SST721 on 26/08/2004 in favour of SST722/SFC767 printing WRKDBT; SFC627 franchisee batch call removed 02/05/2014; reports overridden to 180 columns, 12 CPI, unlimited pages; WRKDBT is shared with the debtor module (text "School Debtor Trx File") with several fields repurposed (book code, student number, class number).
- Not-found deps: SST722, SFC767, SFC766 (report programs and multi-store sub-screen), SST722RP/SST722R2 (PRTF definitions), SFCSTR (licensee store file), WRKDBTL4 (source file definition).

## 8.3 Per-Document Durations (from START/DONE log pairs)

| Module | BR Wiki | User Stories | ERD | Functional Spec | Module wall clock |
|---|---|---|---|---|---|
| S537 | 00:02:09 | 00:00:58 | 00:01:13 | 03:11:37 (spans machine sleep/restart) | 03:15:57 |
| S538 | 00:15:39 | 00:01:01 | 00:01:10 | 00:08:09 | 00:25:59 |
| S539 | 00:32:31 | 00:00:43 | 00:00:52 | 00:07:19 | 00:41:25 |
| S540 | 00:02:04 | 00:00:40 | 00:01:06 | 00:05:48 | 00:09:38 |

Note: line 9 of this log (2026-12-19 11:03:31 START S537) is a stale orphan line left by the previous owner and is excluded from all durations; only paired lines are used.

## 8.4 Batch Totals

- First paired START: 2026-12-19 20:25:04 (S537 BR wiki); last DONE: 2026-12-20 01:37:55 (S540 FS).
- Batch wall clock: 05:12:51, of which the S537 FS interval (03:11:37) includes a machine sleep/restart; effective build time excluding the sleep interval is approximately 02:00.
- 16/16 deliverables written; 2 server restarts occurred mid-batch, after which all disk state was re-verified before continuing.

## 8.5 Missing-Source Summary (batch-wide)

- S537: SGMPTB (PF definition).
- S538: SEN505CL (enrolment count refresh), SST954 + SST954RP/SST954R2 (all-school report program and PRTFs), DAT509 (month name); SENENR/SCHUCT/SCHCPD PF definitions.
- S539: DAT509; SENENR/SCHUCT/SCHCPD PF definitions (same as S538; SEN505CL not called).
- S540: SST722 + SFC767 (report programs) and SST722RP/SST722R2 (PRTF definitions) - printed layouts Unable to determine from source code; SFC766 (multi-store sub-screen, since 30/04/2014); SFCSTR (licensee store file); WRKDBTL4 (source file definition).
- Available and used (staged): the MBRGET/ADDMBR/ADDLFMBR/ZAPMBR work-file utilities (S540 only), SST640 (S540), the shared SGM632 family (S537/S561), and the CTLSRC/staged date-menu-job utilities (DATGET, DATCHG, DATE05, DATE10, DAT505/506/507/508, IDATE, SGM525, SGM527, MENU16, MSGJOBQ, MENUCTL, MENUPRF).
- Staged-copy anomalies documented: masked F-spec characters in SST642.RPG (S539); 5-character change-bar/stamp prefixes in columns 1-5 of staged RPG (all modules) - spec type still in column 6, comment flag in column 7 (verified byte-level).

## 8.6 Batch Status

COMPLETE - all 16 files present and verified on disk; no open items for S537-S540.
