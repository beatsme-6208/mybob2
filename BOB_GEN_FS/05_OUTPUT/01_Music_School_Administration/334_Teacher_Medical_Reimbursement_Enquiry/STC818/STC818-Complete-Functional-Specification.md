# STC818 -- Teacher Medical Reimbursement Enq
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Area:** 1 -- Music School Administration | **Module:** Teacher (Medical Reimbursement)
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400
> **Generated:** December 2026

---

## Diagram Files

The following diagrams are provided in this document as Mermaid source blocks plus
placeholders showing exactly where the rendered image should be inserted. Images are to be
created separately.

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 -- Process Flow | `diagrams/fig1_process_flow.jpg` | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | `diagrams/fig2_component_graph.jpg` | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | `diagrams/fig3_call_hierarchy.jpg` | to be rendered separately | Section 19 |
| Figure 4 -- ERD | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 12.3 |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

STC818 is the Teacher Medical Reimbursement Enquiry module for the Yamaha Music (Asia)
AS/400 School Administration System. It is a read-only enquiry over the teacher medical
reimbursement entitlement records: one record per teacher per process month, holding the
entitlement status, the entitlement date range, the average teaching hours (and the month
range they are measured over), the capping amount (and the previous capping amount), the
teacher's current school base and course base, and the record's created date/time.

The user can:
- browse records from a chosen "From Process Yr/Mth" (defaulted at start-up to the latest
  process month on file),
- search a specific teacher (directly by number or via the shared teacher search program
  STC501 on Cmd02),
- filter by entitlement status (blank = all; the "?" hint triggers a default lookup),
- page through the 14-line subfile (13 rows per page), and
- open the detail screen (SCRN4) for any row marked "I".

Two controls distinguish this module:
- **Record-level school-base authority:** every row is checked via SGM527 against the
  logged-in user's school-base authority; rows the user is not authorised for are silently
  skipped (added 15/12/2017; the school base checked was switched to the teacher's current
  base from the teacher master on 09/12/2019).
- **No CLP wrapper is staged.** STC818 is invoked directly by the menu or a job; entry
  authorisation is enforced by the calling menu and IBM i object authority.

The module defines a single error message (ERR,1: "Process Yr/Mth must be in YYYYMM
format.") and writes to no file.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC818 | RPG OPM | 402 | BIBASSRC/SCSRC | Enquiry program (list + detail) |
| STC818FM | DDS DSPF | 206 | BIBASSRC/SCSRC | Display file (SCRN1 control, SCRN2 subfile, SCRN3 overlay, SCRN4 detail) |
| STC818CL | CLP | (n/a) | -- | NOT STAGED -- no controller in the batch; STC818 is called directly |
| STCMRE | PF | (n/a) | -- | Entitlement records keyed by process month -- definition NOT STAGED |
| STCMREL4 | PF | (n/a) | -- | Same records keyed by teacher and month -- definition NOT STAGED |

### 1.2 Scope

This document covers all staged source members for the STC818 family (STC818, STC818FM)
and the documented call tree. The entitlement table definitions (STCMRE.pf/STCMREL4.pf)
were not staged; fields are evidenced from program and screen usage (see Section 12 and
Appendix A). STC818 is the read-only counterpart to the STC826/STC827 generation-date
modules and to the batch entitlement run that produces the records.

---

## 2. Program Overview

### 2.1 STC818 -- Enquiry RPG

| Attribute | Value |
|---|---|
| Program Name | STC818 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 402 |
| Purpose | Read-only enquiry: list entitlement records by month/teacher/status, school-base authority filtering, detail screen |
| Entry Parameters | None (no PLIST -- called directly) |
| Subroutines | NEWOPT (position + load), LDSFLE (load page with filters/lookups), INTDAT (reset display fields), DSPDTL (detail screen) |
| Files Accessed | MENUCTL (read), MENUPRF (chain), TBLSTR (chain), SGMBSE (chain), STCMST (chain), STCMRE (read, keyed by month), STCMREL4 (read, keyed by teacher+month, record renamed TCMREL4) |
| External Calls | DAT508, DAT507, STC501, SGM527, ARR004, TBLF03, TBLF04, SGM525, DAT506 |
| Indicators | 21 (process month error), 22 (status field), 50 (clear subfile), 51 (subfile has records), 55 (end of file / no page), 61 (X-select prompt -- never set on), 62, 71 (teacher-keyed file active), 90 (teacher not found), 91 (end of table), 92 (base not found), 97 (user not found), 99 (subfile end), KA, KB, LR |

### 2.2 STC818FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC818FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 206 |
| Record Formats | SCRN1 (subfile control, 24x80 DS3), SCRN2 (subfile, KEEP), SCRN3 (overlay), SCRN4 (detail) |
| Screen Titles | ' Teacher Medical Reimbursement Enquiry  ' (SCRN1/SCRN4 row 2); ids 'STC818-1' / 'STC818-2' |
| Last Modified | 20161209 (TS stamp in STC818FM) |

---

## 3. Functional Specification

### 3.1 STC818 -- Mainline (Initial Setup and Defaults)

| Field | Description |
|---|---|
| Function Name | Mainline |
| Description | Sets page size, reads the header, resolves the user number, gets the system date, finds the latest process month, sets defaults, performs the initial load, then enters the SCRN1 loop |
| Trigger | Program entry (called directly -- no CLP) |
| Inputs | None |
| Processing | 1. SCRNSZ = 13 (page size). 2. OPEN/CHAIN MENUCTL key=1 for CTLCTR/CTLSCR; CLOSE. 3. CHAIN MENUPRF with USERID (15127): if found MENUSR -> INUSR#, else INUSR# = 0. 4. CALL DAT508 -> SCDATE; DAT507 (DMY to YMD) -> WSYSDT; WSYSYM = WSYSDT DIV 100 (system month). 5. WMEPYM = 0; XMEPYM = 0; ZPROYM = *HIVAL; SETGT STCMRE ZPROYM; READP STCMRE (91 on end); if found: WMEPYM = XMEPYM = SMEPYM (latest process month). 6. WMEETS = 'Y'; XMEETS = 'Y'; WTCNUM = 0. 7. EXSR NEWOPT. 8. Loop: WRITE SCRN3; EXFMT SCRN1; clear *IN,21-22 and ERROR; route keys (see 3.2). |
| Files Used | MENUCTL (chain), MENUPRF (chain), STCMRE (SETGT/READP) |
| Programs Called | DAT508, DAT507 |

### 3.2 STC818 -- SCRN1 Command Key Routing

| Field | Description |
|---|---|
| Function Name | SCRN1 Key Routing |
| Description | Routes processing based on which key was pressed on the subfile control screen |
| Trigger | Each EXFMT SCRN1 return |
| Processing | **Cmd01 (KA):** GOTO END (exit). **Cmd02 (KB -- Search Teacher):** XTCNUM = WTCNUM; CALL STC501 PARM(WTCNUM, QTCNUM); if WTCNUM NE XTCNUM: WMEETS = blank (all statuses), SETON 02, EXSR NEWOPT, GOTO START. **Process month (WMEPYM <> 0):** build the month date; SGM525 (ERR,1, ind 21 if invalid); DAT506 (year range, ind 21). If WMEPYM <> XMEPYM: XMEPYM = WMEPYM, SETON 02, NEWOPT, GOTO START. **Status (WMEETS = '?'):** TBLF03('SMEETS', *BLANKS) -> if a value is found and differs from XMEETS: WMEETS = XMEETS = value, SETON 02, NEWOPT, GOTO START. **SFSTRT = SFLLOC.** **Cmd02 subfile key (02 -- Change):** NEWOPT, GOTO START. **Cmd03 (03 -- Rollup):** EXSR LDSFLE, GOTO START. If subfile empty (51 off): GOTO START. Else: SETOF 99; READC SCRN2 with 99; loop to 99: SEL='I' -> EXSR DSPDTL, blank SEL, UPDAT SCRN2; SEL not blank -> blank SEL, UPDAT SCRN2. GOTO START. |
| Programs Called | STC501, SGM525, DAT506, TBLF03, DAT507 |

### 3.3 STC818 Subroutine: NEWOPT

| Field | Description |
|---|---|
| Function Name | NEWOPT |
| Description | Positions the entitlement file and reloads the subfile |
| Trigger | Program start, Cmd02 (search/changed month/status) |
| Processing | 1. KLIST KMREL4 = (WTCNUM, WMEPYM). 2. SETOF 71; if WTCNUM <> 0: SETLL STCMREL4 with KMREL4 (teacher-keyed file, SETON 71); else: SETLL STCMRE with WMEPYM (month-keyed file). 3. RRN = 0; SAVRRN = 0 (50); SETON 50; WRITE SCRN1; SETOF 50/51/55; EXSR LDSFLE. |
| Files Used | STCMRE / STCMREL4 (SETLL) |

### 3.4 STC818 Subroutine: LDSFLE

| Field | Description |
|---|---|
| Function Name | LDSFLE |
| Description | Loads entitlement records from the current file position into the subfile, applying the authority and status filters and resolving teacher names |
| Trigger | From NEWOPT (initial page) and Cmd03 (next page) |
| Processing | Loop (starting at RRN = SAVRRN) reading the active file (STCMREL4 if 71 on, else STCMRE) until end of file (55): 1. If WMEPYM <> 0 and WMEPYM > SMEPYM: skip record (defensive bound). 2. If WMEETS not blank and WMEETS <> SMEETS: skip record (status filter). 3. Copy SMETCH -> YMETCH; chain STCMST on SMETCH (90 if not found): if found -- CALL SGM527 PARM(INUSR#) PARM(STCSTR) PARM(OUTCD1); if OUTCD1 NE 'Y' skip record (no school-base authority, 15127); then CALL ARR004 (STFNAM, STLNAM, STONAM -> TNAME1); YTCNAM = YMENAM = TNAME1. If not found the name stays blank. 4. Copy SMEETS -> YMEETS, SMEAMT -> YMEAMT, SMEPAM -> YMEPAM, SMEPYM -> YMEPYM; convert SMESDT -> VMESDT and SMEEDT -> VMEEDT (DAT507 YMD to DMY); copy YMESDT/YMEEDT; SMEHRS -> YMEHRS; YMESBS = STCSTR (teacher's current school base, 15129 change -- earlier: SMESBS); YMECBS = TCBSE (earlier: SMECBS, commented out, 09129); SMEJDT -> YMEJDT, SMEQDT -> YMEQDT, SMEHSM -> YMEHSM, SMEHEM -> YMEHEM, SMECDT -> YMECDT, SMECTI -> YMECTI. 5. SETON 51; RRN + 1; SCRCTR + 1; SEL blank; WRITE SCRN2; if SCRCTR >= SCRNSZ: GOTO ENDSCR. READER: skip to the next record. ENDSCR: SFSTRT = RRN; SAVRRN = RRN (position for the next page). |
| Files Used | STCMRE / STCMREL4 (READ), STCMST (chain) |
| Programs Called | SGM527, ARR004, DAT507 |

### 3.5 STC818 Subroutine: INTDAT

| Field | Description |
|---|---|
| Function Name | INTDAT |
| Description | Resets all subfile display fields to zero/blank before loading a page |
| Trigger | At the start of LDSFLE |
| Processing | Z-ADD *ZERO / MOVEL *BLANK for YMETCH, YTCNAM, YMENAM, YMEETS, YMEAMT, YMEPYM, VMESDT, VMEEDT, YMESDT, YMEEDT, YMEHRS, YMESBS, YMECBS, YMEJDT, YMEQDT, YMEHSM, YMEHEM, YMECDT, YMECTI. |

### 3.6 STC818 Subroutine: DSPDTL

| Field | Description |
|---|---|
| Function Name | DSPDTL |
| Description | Displays the detail screen for the selected entitlement record |
| Trigger | SEL='I' processed on SCRN1 |
| Processing | 1. Convert YMEJDT -> VMEJDT, YMEQDT -> VMEQDT, YMECDT -> VMECDT (DAT507 YMD to DMY). 2. SETOF 62. 3. TBLF04('SMEETS', YMEETS) -> if OK: TBLDSC -> YMEETT (status description; blank if the lookup errors). 4. CHAIN SGMBSE on YMECBS (92): if not found, YMECBT = SGBBSD (blanked). 5. CHAIN TBLSTR on YMESBS (92): if not found, YMESBT = STRNAM (blanked). 6. EXFMT SCRN4. The subroutine ends after the display (no explicit key handling -- EXFMT returns when the user presses any key, and control returns to the list loop). |
| Files Used | SGMBSE (chain), TBLSTR (chain) |
| Programs Called | DAT507, TBLF04 |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Screen Controller (STC818 mainline) | Drive SCRN1/SCRN3; route keys; validate month; apply status default | User keystrokes, indicators | Screen display, detail invocation | NEWOPT, DSPDTL, MENUCTL, MENUPRF |
| Initialiser (mainline start) | Header, user number, system date, latest month, defaults | (none) | WMEPYM, XMEPYM, WMEETS, XMEETS, INUSR#, SCDATE, WSYSYM | DAT508, DAT507, STCMRE |
| List Loader (NEWOPT + LDSFLE) | Position file; load page with filters and lookups | WTCNUM, WMEPYM, WMEETS | Subfile SCRN2 lines | STCMRE/STCMREL4, STCMST, SGM527, ARR004, DAT507 |
| Field Reset (INTDAT) | Blank display fields | (none) | Zeroed Y-fields | -- |
| Detail Viewer (DSPDTL) | Show detail with resolved names/descriptions | Selected row's Y-fields | SCRN4 display | SGMBSE, TBLSTR, TBLF04, DAT507 |
| Teacher Search (external) | Pick a teacher | WTCNUM | QTCNUM back | STC501 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. **STC818** starts (called directly -- no CLP). It sets the page size (13), chains
   MENUCTL for the header, chains MENUPRF for the internal user number, gets the system
   date (DAT508/DAT507 -> SCDATE/WSYSYM), and finds the latest process month in STCMRE
   (SETGT *HIVAL + READP).
2. Defaults: WMEPYM = XMEPYM = latest month (0 if the table is empty); WMEETS = XMEETS =
   'Y'; WTCNUM = 0.
3. **NEWOPT** positions the file (teacher+month key if a teacher is set, month key
   otherwise) and **LDSFLE** loads the page: for each row it applies the month bound and
   status filters, checks school-base authority via SGM527 (skipping unauthorised rows),
   and resolves the teacher name from STCMST via ARR004.
4. SCRN1 (with the SCRN3 overlay) is displayed.
5. **Cmd01 (Return):** the program exits.
6. **Cmd02 (Search Teacher):** STC501 opens; if the chosen teacher differs, the status
   filter is reset to blank and the list re-positions to that teacher.
7. **Changed From Process Yr/Mth:** validated (ERR,1 if not a valid YYYYMM; DAT506 for the
   year range) and, if changed, the list re-positions at that month.
8. **Status = "?":** the default status value is looked up from the "SMEETS" table
   (TBLF03) and applied if different.
9. **Cmd03 (Roll):** the next page is loaded from the saved file position.
10. **"I" on a row:** DSPDTL opens the detail screen (SCRN4) with the resolved status
    description (TBLF04), course base description (SGMBSE) and school base name (TBLSTR);
    returning to the list clears the marker.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[STC818 starts - no CLP wrapper] --> B[Page size 13; MENUCTL header; MENUPRF user number; DAT508 system date]
    B --> C[SETGT *HIVAL + READP STCMRE: find latest process month]
    C --> D[Defaults: month = latest, status = Y, teacher = 0]
    D --> E[NEWOPT: SETLL active file]
    E --> F[LDSFLE: load page]
    F --> F1[Per row: month bound and status filters]
    F1 --> F2[SGM527 school base authority check - skip if not authorised]
    F2 --> F3[CHAIN STCMST and ARR004 for teacher name]
    F3 --> G[Display SCRN1 list with SCRN3 overlay]
    G --> H{Cmd 01 Return?}
    H -- Yes --> I[Exit]
    H -- No --> J{Cmd 02 Search Teacher?}
    J -- Yes --> K[CALL STC501]
    K --> L{Teacher changed?}
    L -- Yes --> M[Status to all; re-position by teacher and month]
    M --> G
    L -- No --> G
    J -- No --> N{Process month entered?}
    N -- Yes --> O{Valid YYYYMM and year range?}
    O -- No --> P[ERR,1 on SCRN1]
    P --> G
    O -- Yes --> Q{Month changed?}
    Q -- Yes --> R[Re-position at that month]
    R --> G
    Q -- No --> G
    N -- No --> S{Status is ?}
    S -- Yes --> T[TBLF03 default SMEETS lookup; re-position if applied]
    T --> G
    S -- No --> U{Cmd 03 Roll?}
    U -- Yes --> V[LDSFLE next page]
    V --> G
    U -- No --> W{Any I marked?}
    W -- Yes --> X[DSPDTL: SCRN4 detail with TBLF04 / SGMBSE / TBLSTR lookups]
    X --> Y[Return to list; marker cleared]
    Y --> G
    W -- No --> Z[Clear other markers; re-display]
    Z --> G
```

---

## 6. Decision Logic

### 6.1 Start-Up Defaults

| Condition | Action |
|---|---|
| READP STCMRE after SETGT *HIVAL finds a record (not 91) | WMEPYM = XMEPYM = SMEPYM (latest month) |
| End of table (91) | WMEPYM = XMEPYM = 0 (blank) |
| Always | WMEETS = XMEETS = 'Y'; WTCNUM = 0 |

### 6.2 SCRN1 Key Routing

| Condition | Action |
|---|---|
| KA (Cmd01) | GOTO END -- exit |
| KB (Cmd02 Search Teacher) | CALL STC501; if WTCNUM NE XTCNUM: WMEETS blank, SETON 02, NEWOPT, GOTO START |
| WMEPYM <> 0, fails SGM525 | ERR,1 (ind 21) -- re-display |
| WMEPYM <> 0, fails DAT506 | DAT506 message (ind 21) -- re-display |
| WMEPYM <> XMEPYM | XMEPYM = WMEPYM; SETON 02; NEWOPT; GOTO START |
| WMEETS = '?' and TBLF03('SMEETS', blank) returns a value different from XMEETS | WMEETS = XMEETS = value; SETON 02; NEWOPT; GOTO START |
| 02 (subfile Change key) | NEWOPT; GOTO START |
| 03 (subfile Rollup key) | EXSR LDSFLE; GOTO START |
| Subfile empty (51 off) | GOTO START |
| SEL = 'I' | EXSR DSPDTL; blank SEL; UPDAT SCRN2 |
| SEL not blank (any other character) | Blank SEL; UPDAT SCRN2 (no action) |

### 6.3 File Positioning (NEWOPT)

| Condition | Action |
|---|---|
| WTCNUM <> 0 | SETLL STCMREL4 with KLIST (WTCNUM, WMEPYM); indicator 71 on (teacher-keyed file) |
| WTCNUM = 0 | SETLL STCMRE with WMEPYM (month-keyed file) |
| SETLL finds no record | Subfile loads empty; list displays with no rows (no error message) |

### 6.4 Row Filtering and Lookups (LDSFLE)

| Condition | Action |
|---|---|
| WMEPYM <> 0 and WMEPYM > SMEPYM | Skip record (defensive month bound) |
| WMEETS not blank and WMEETS <> SMEETS | Skip record (status filter) |
| CHAIN STCMST on SMETCH fails (90) | Row shown with blank teacher name |
| CHAIN STCMST succeeds but SGM527 returns OUTCD1 NE 'Y' | Skip record (no school-base authority -- silent) |
| CHAIN STCMST succeeds and SGM527 returns 'Y' | Row shown; name built via ARR004 |
| SCRCTR >= SCRNSZ (13 rows) | Stop loading; ENDSCR saves the file position for the next page |

### 6.5 Detail Screen Lookups (DSPDTL)

| Condition | Action |
|---|---|
| TBLF04('SMEETS', YMEETS) OK | Status description -> YMEETT |
| TBLF04 errors | YMEETT blank (status code still shown) |
| CHAIN SGMBSE on YMECBS fails (92) | Course base description (YMECBT) blanked |
| CHAIN TBLSTR on YMESBS fails (92) | School base name (YMESBT) blanked |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Start | Program entry | Defaults set; initial NEWOPT/LDSFLE |
| List displayed (SCRN1) | Key press | Routed per Section 6.2 |
| Re-positioning | Cmd02 / changed month / status default | NEWOPT + LDSFLE, back to list displayed |
| Paging | Cmd03 | LDSFLE from saved position, back to list displayed |
| Detail displayed (SCRN4) | Any key (EXFMT returns) | Back to list displayed (marker cleared) |
| Exited | Cmd01 (Return) | ENDPGM |

---

## 8. Business Rules

The full business rules for this module (with rule text and source evidence) are embedded
below from the Business Rules Wiki.

| ID | Rule | Source |
|---|---|---|
| BR-001 | No CLP wrapper -- STC818 is called directly; entry auth via menu and object authority | No STC818CL staged; no PLIST in STC818 |
| BR-002 | The list defaults to the latest process month and status "Y" | STC818 -- SETGT/READP; WMEETS='Y' |
| BR-003 | The From Process Yr/Mth is validated (YYYYMM + year range) only when non-zero; changing it re-positions the list | STC818 -- SGM525 (ERR,1) / DAT506; SETON 02 + NEWOPT |
| BR-004 | Cmd02 opens STC501 teacher search; a changed teacher resets the status filter to all and re-positions by teacher + month | STC818 -- KB branch |
| BR-005 | Status filter: blank = all; "?" triggers the TBLF03 default lookup for "SMEETS" | STC818 -- WMEETS='?' branch |
| BR-006 | The list shows records from the positioned point in file order, filtered by status; 14-line subfile, 13 per page; Cmd03 pages | STC818 -- NEWOPT/LDSFLE; STC818FM SFLSIZ(14) SFLPAG(13) |
| BR-007 | Per-row SGM527 school-base authority check; unauthorised rows are silently skipped | STC818 -- LDSFLE SGM527 block (15127) |
| BR-008 | Teacher name from STCMST via ARR004; unknown teacher shows a blank name | STC818 -- LDSFLE CHAIN STCMST |
| BR-009 | Detail resolves the status description (TBLF04), school base name (TBLSTR) and course base description (SGMBSE); blanks on lookup failure | STC818 -- DSPDTL |
| BR-010 | The module is read-only | STC818 F-spec (all IF E); UPDAT on subfile only |
| BR-011 | Only "I" has an effect on a row; other characters are cleared | STC818 -- mainline SEL handling |

---

## 9. User Stories

The full user stories are embedded below from the User Stories document.

### US-001: Browse Entitlement Records

**As a** Teacher/HR administration user, **I want to** see a list of entitlement records
from a chosen process month onward, **so that** I can review what was generated for each
teacher and period.

**Acceptance Criteria:**
- The list defaults to the latest process month with status "Y"; rows show month, teacher
  number/name, status, entitlement dates, hours, and capping amount.
- Changing the from-month re-positions the list; an invalid month shows "Process Yr/Mth
  must be in YYYYMM format."
- The list pages forward (13 rows per page); Return closes the module.

**Business Rules Covered:** BR-002, BR-003, BR-006

### US-002: Search a Specific Teacher

**As a** Teacher/HR administration user, **I want to** see the entitlement records of one
teacher, **so that** I can check that teacher's entitlement history.

**Acceptance Criteria:**
- Cmd02 opens the shared teacher search (STC501).
- Picking a teacher re-displays only that teacher's records from the current month, with
  the status filter reset to all.
- Cancelling the search changes nothing.

**Business Rules Covered:** BR-004, BR-006

### US-003: Filter by Entitlement Status

**As a** Teacher/HR administration user, **I want to** show only records with a particular
entitlement status (or all), **so that** I can isolate the teachers I am dealing with.

**Acceptance Criteria:**
- A status character filters the list; blank shows all.
- "?" applies the configured default status (TBLF03 "SMEETS") if one exists.

**Business Rules Covered:** BR-005

### US-004: View the Detail of a Record

**As a** Teacher/HR administration user, **I want to** open the full detail of any
entitlement record, **so that** I can see the complete entitlement outcome.

**Acceptance Criteria:**
- "I" on a row opens the detail screen: teacher number/name, joined/quit dates, status
  code + description, entitlement from/to, average hours + month range, school base
  (number + name), course base (number + description), capping amount, previous capping
  amount, created date/time.
- Missing base records show a blank name; Return goes back to the list with the marker
  cleared; other select characters are cleared without effect.

**Business Rules Covered:** BR-009, BR-010, BR-011

### US-005: Only See Schools I Am Authorised For

**As a** school-based user, **I want** entitlement rows for school bases I cannot access to
be excluded, **so that** I do not see data for other schools.

**Acceptance Criteria:**
- A row whose school base the user is not authorised for (SGM527) is not shown, silently.
- Authorised rows are shown normally.

**Business Rules Covered:** BR-007

---

## 10. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Process month format | WMEPYM <> 0 and fails SGM525 | ERR,1 "Process Yr/Mth must be in YYYYMM format." (ind 21) |
| V-002 | Process month year range | WMEPYM <> 0 and fails DAT506 | Message supplied by the date utility (ind 21) |

Blank (zero) months are allowed (no filter). The teacher number and status fields are not
further validated in the RPG (DDS edit codes apply).

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Entitlement Record | One teacher's entitlement outcome for a process month | SMEPYM, SMETCH, SMEETS, SMEAMT, SMEPAM, SMESDT, SMEEDT, SMEHRS, SMEHSM, SMEHEM, STCSTR, TCBSE, SMEJDT, SMEQDT, SMECDT, SMECTI | STCMRE / STCMREL4 | List, filters, detail |
| Teacher | Teacher master record | STCNUM, STFNAM, STLNAM, STONAM, STJDAT, STQDAT, STCSTR, STCBSE | STCMST | Name resolution |
| School Base | School base register | STRNUM, STRNAM | TBLSTR | Detail name |
| Course Base | Course base register | SGBNUM, SGBBSD | SGMBSE | Detail description |
| User Profile | Logged-in user's internal number | MENPRF, MENUSR | MENUPRF | Authority check parameter |
| Select Marker | Temporary per-row "I" choice | SEL | (SCRN2 subfile) | Detail open |

---

## 12. Database Analysis

### 12.1 STCMRE / STCMREL4 -- Teacher Medical Reimbursement Entitlement Records (definitions NOT staged)

Field evidence is from STC818.RPG / STC818FM.DSPF usage. STCMRE is keyed by process month;
STCMREL4 carries the same records keyed by teacher number and process month (record name
remapped to TCMREL4 in the F-spec).

| Business Field Name | Physical Field | Type (as evidenced) | Key | Notes |
|---|---|---|---|---|
| Process Year/Month | SMEPYM | Numeric 6,0 | Key (STCMRE); 2nd key field (STCMREL4) | YYYYMM |
| Teacher Number | SMETCH | Numeric 5,0 | 1st key field (STCMREL4) | 5-digit teacher number |
| Entitlement Status | SMEETS | Character 1 | -- | e.g. "Y"; screen filter |
| Capping Amount | SMEAMT | Numeric 5,2 | -- | Current period |
| Previous Capping Amount | SMEPAM | Numeric 5,2 | -- | Previous period |
| Entitlement From Date | SMESDT | Numeric 8,0 | -- | Stored YYYYMMDD |
| Entitlement To Date | SMEEDT | Numeric 8,0 | -- | Stored YYYYMMDD |
| Average Teaching Hours | SMEHRS | Numeric 2,0 | -- | Over the measured period |
| Teaching Hrs From Month | SMEHSM | Numeric 6,0 | -- | Stored YYYYMM |
| Teaching Hrs To Month | SMEHEM | Numeric 6,0 | -- | Stored YYYYMM |
| Teacher School Base | STCSTR | Numeric 3,0 | -- | Teacher's current school base (from teacher master); used for the authority check |
| Teacher Course Base | TCBSE | Numeric 3,0 | -- | 091219 change; earlier SMECBS path commented out |
| Teacher Joined Date | SMEJDT | Numeric 8,0 | -- | Stored YYYYMMDD |
| Teacher Quit Date | SMEQDT | Numeric 8,0 | -- | Stored YYYYMMDD |
| Created Date | SMECDT | Numeric 8,0 | -- | Stored YYYYMMDD |
| Created Time | SMECTI | Numeric 6,0 | -- | HHMMSS |

### 12.2 STCMST -- Teacher Master

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | PK | Chained from SMETCH |
| First Name (Surname) | STFNAM | Character 12 | -- | Name build input |
| Middle or Last Name | STLNAM | Character 16 | -- | Name build input |
| Last or Maiden Name | STONAM | Character 16 | -- | Name build input |
| Joined Date | STJDAT | Numeric 8,0 | -- | (not used by this module) |
| Quit Date | STQDAT | Numeric 8,0 | -- | (not used by this module) |
| School Base | STCSTR | Numeric 3,0 | -- | Teacher's current school base |
| Course Base | STCBSE | Numeric 3,0 | -- | Teacher's current course base |

Source: 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf.

### 12.3 TBLSTR -- School Base Table (MMS Store Table)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Base Number | STRNUM | Numeric 3,0 | PK | Chained from YMESBS (record's STCSTR) |
| School Base Name | STRNAM | Character 30 | -- | Shown on the detail screen; blank if no match |

Source: 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf (full definition has many more fields; only
the key and name are used here).

### 12.4 SGMBSE -- Course Base Master

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Base Number | SGBNUM | Numeric 3,0 | PK (composite: SGBNUM, SGBSBS, SGBCAT, SGBSCT) | Chained from YMECBS (record's TCBSE) |
| Course Base Description | SGBBSD | Character 40 | -- | Shown on the detail screen; blank if no match |

Source: 01_SOURCE_FILE\SGM537_Course_Base_Administration\SGMBSE.pf.

### 12.5 MENUPRF -- User Profile

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | IBM i user profile id |
| Internal User Number | MENUSR | Numeric 5,0 | -- | First parameter of the SGM527 check; zero if not found (added 15127) |

Source: 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf.

### 12.6 MENUCTL -- System Control File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | -- | Top of SCRN1/SCRN4 |
| Screen Title | CTLSCR | Character 78 | -- | Footer (rows 21-22) |

Accessed by chain on key 1. Read-only. Source: 01_SOURCE_FILE\SGM537_Course_Base_Administration\MENUCTL.pf.

### 12.7 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MEDICAL_REIMBURSEMENT_ENTITLEMENT {
        number ProcessYearMonth
        number TeacherNumber
        string EntitlementStatus
        decimal CappingAmount
        decimal PreviousCappingAmount
        date EntitlementFrom
        date EntitlementTo
        number AverageTeachingHours
        number TeachingHrsFromMonth
        number TeachingHrsToMonth
        number TeacherSchoolBase
        number TeacherCourseBase
        date TeacherJoinedDate
        date TeacherQuitDate
        date CreatedDate
        number CreatedTime
    }
    TEACHER {
        number TeacherNumber PK
        string FirstName
        string MiddleName
        string LastName
        date JoinedDate
        date QuitDate
        number SchoolBase
        number CourseBase
    }
    SCHOOL_BASE {
        number BaseNumber PK
        string BaseName
    }
    COURSE_BASE {
        number BaseNumber PK
        string BaseDescription
    }
    TEACHER_MEDICAL_REIMBURSEMENT_ENTITLEMENT }o--|| TEACHER : "entitlement of"
    TEACHER_MEDICAL_REIMBURSEMENT_ENTITLEMENT }o--|| SCHOOL_BASE : "teacher school base"
    TEACHER_MEDICAL_REIMBURSEMENT_ENTITLEMENT }o--|| COURSE_BASE : "teacher course base"
    TEACHER }o--|| SCHOOL_BASE : "based at"
    TEACHER }o--|| COURSE_BASE : "based at"
```

---

## 13. Data Flow

### 13.1 Enquiry Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Entry | (none) | MENUCTL chain; MENUPRF chain; DAT508/DAT507; SETGT/READP STCMRE | Header; INUSR#; SCDATE/WSYSYM; latest month |
| Position | WTCNUM, WMEPYM | NEWOPT SETLL (STCMREL4 or STCMRE) | File position |
| Load page | File position | LDSFLE: filters, SGM527 check, STCMST chain + ARR004, DAT507 | Subfile SCRN2 rows |
| Detail | Selected row's Y-fields | DAT507; TBLF04; CHAIN SGMBSE; CHAIN TBLSTR | SCRN4 fields |
| Teacher search | WTCNUM | STC501 | QTCNUM -> re-position |
| Status default | WMEETS='?' | TBLF03('SMEETS', blank) | Applied default value |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Subfile Control (STC818FM, record format: SCRN1, SFLCTL(SCRN2))

**Screen identifier:** 'STC818-1' (row 1, col 3, WHITE)
**Title:** ' Teacher Medical Reimbursement Enquiry  ' (row 2, col 20, Reverse Image WHITE)
**Screen size:** 24 rows x 80 columns, DS3 | Subfile: 14 lines, 13 per page, KEEP, OVERLAY, BLINK

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 3 | 'STC818-1' | Literal | Program identifier |
| 1 | 20 | CTLCTR (40A) | Output | System name centred (Reverse Image); REFFLD to MENUCTL |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8Y,0) | Output | System date, EDTWRD '  /  /    ', YELLOW |
| 2 | 20 | ' Teacher Medical Reimbursement Enquiry  ' | Literal | Title, Reverse Image |
| 2 | 65 | 'Time:' | Literal | WHITE |
| 2 | 71 | TIME | Output | Current time, YELLOW |
| 4 | 3 | 'Start From Teacher#....:' | Literal | WHITE |
| 4 | 28 | WTCNUM (5Y,0) | Input/Output | Teacher number, EDTCDE(4), underlined TEAL |
| 4 | 37 | 'From Process Yr/Mth....:' | Literal | WHITE |
| 4 | 62 | WMEPYM (6Y,0) | Input/Output | From month (YYYYMM), EDTWRD '    /  ', underlined TEAL; indicator 21: RI+PC |
| 5 | 3 | 'Sel Entitlement Status.:' | Literal | WHITE |
| 5 | 28 | WMEETS (1A) | Input/Output | Status filter (blank = all); indicator 22: RI+PC |
| 5 | 30 | '?' | Literal | BLUE hint |
| 5 | 33 | '(Blank for all)' | Literal | -- |
| 6 | 2 | '  Process Teacher                 - <------- Entitlement -----> Avg Capping' | Literal | Column group header |
| 7 | 2 | 'X Yr/Mth  Number/Name             - Status Start Date End Date  Hrs Amount' | Literal | Column header, underlined |
| 8-21 | (subfile) | SCRN2 lines | Subfile | 13 rows per page (SFLRCDNBR via SFSTRT) |

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Return (exit the program) |
| CF02 | KB | Search Teacher (STC501) |
| CF02 (subfile Change) | 02 | Re-display/reload the subfile (re-position) |
| CF03 (subfile Rollup) | 03 / 55 | Load the next page |
| Subfile keys | 50/51/55 | SFLCLR (50), SFLDSP (50 off, 51 on), no page (55) |

### 14.2 SCRN2 -- Subfile (STC818FM, record format: SCRN2, SFL)

| Column | Field | Type | Notes |
|---|---|---|---|
| 2 | SEL (1A) | Input (CHECK) | "I" = view detail; other characters cleared; underlined |
| 4 | YMEPYM (6Y,0) | Output | Process Yr/Month, EDTWRD '    /  ', BLUE |
| 12 | YMETCH (5Y,0) | Output | Teacher number, EDTCDE(Z), YELLOW |
| 18 | YTCNAM (27A) | Output | Teacher name |
| 46 | YMEETS (1A) | Output | Entitlement status, PINK |
| 48 | VMESDT (8Y,0) | Output | Entitlement start (DD/MM/YYYY), EDTWRD '  /  /    ', BLUE |
| 59 | VMEEDT (8Y,0) | Output | Entitlement end (DD/MM/YYYY), RED |
| 70 | YMEHRS (2Y,0) | Output | Average teaching hours, EDTCDE(3) |
| 74 | YMEAMT (5Y,2) | Output | Capping amount, EDTCDE(4 $), BLUE |
| (hidden) | YMESDT, YMEEDT, YMESBS, YMECBS, YMEJDT, YMEQDT, YMEHSM, YMEHEM, YMENAM, YMEPAM, YMECDT, YMECTI | Hidden | Carried to the detail screen |

### 14.3 SCRN3 -- Overlay (STC818FM, record format: SCRN3)

| Row | Column | Field/Label | Notes |
|---|---|---|---|
| 21 | 11 | ERROR (60A) | Error message, RED |
| 22 | 2 | CTLSCR (78A) | Footer title; REFFLD to MENUCTL |
| 23 | 2 | 'Cmd 01 = Return' | WHITE |
| 23 | 32 | 'Sel:  I - View Details' | BLUE |
| 23 | 63 | 'Roll Keys to Page' | WHITE |
| 24 | 2 | 'Cmd 02 = Search Teacher' | PINK |
| 24 | 32 | '      X - Select Rec' | BLUE -- shown only under indicator 61 (never set on in this program; inert -- see Section 23) |

### 14.4 SCRN4 -- Detail (STC818FM, record format: SCRN4)

**Screen identifier:** 'STC818-2' (row 1, col 3, WHITE)
**Title:** ' Teacher Medical Reimbursement Enquiry  ' (row 2, col 18, Reverse Image WHITE)

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 3 | 'STC818-2' | Literal | Program identifier |
| 1 | 18 | CTLCTR (40A) | Output | System name centred (Reverse Image); REFFLD to MENUCTL |
| 1 | 65 | 'Date:' / 1,71 SCDATE | Output | System date, YELLOW |
| 2 | 18 | Title | Literal | Reverse Image |
| 2 | 65 | 'Time:' / 2,71 TIME | Output | Current time, YELLOW |
| 21 | 2 | CTLSCR (78A) | Output | Footer, underlined |
| 4 | 6 | 'Teacher Number.....:' | Label | Value: YMETCH (col 27, EDTCDE(4), PINK) and YMENAM (col 33, YELLOW) |
| 5 | 6 | 'Teacher Joined Date:' | Label | Value: VMEJDT (col 27, EDTWRD '  /  /    ', GREEN) |
| 5 | 41 | 'Teacher Quit Date..:' | Label | Value: VMEQDT (col 62, RED) |
| 6 | 6 | 'Teacher School Base:' | Label | Values: YMESBS (col 27, EDTCDE(4), BLUE) and YMESBT (col 32, TEAL) |
| 7 | 6 | 'Teacher Course Base:' | Label | Values: YMECBS (col 27, YELLOW) and YMECBT (col 32, GREEN) |
| 9 | 6 | 'Entitlement Status.:' | Label | Values: YMEETS (row 9, col 27, RED) and YMEETT description (col 32, BLUE) |
| 10 | 6 | 'Entitlement From...:' | Label | Values: VMESDT (col 27) and VMEEDT (col 44), 'To' at col 40 |
| 12 | 6 | 'Avg Teaching Hours.:' | Label | Value: YMEHRS (col 27, EDTCDE(3), PINK); period YMEHSM (col 32) / YMEHEM (col 44), 'To' at col 40, EDTWRD '    /  ' |
| 14 | 6 | 'Capping Amount.....:' | Label | Value: YMEAMT (col 27, EDTCDE(3 $), PINK) |
| 15 | 6 | 'Prev Capping Amount:' | Label | Value: YMEPAM (col 27, EDTCDE(3 $), BLUE) |
| 18 | 6 | 'Created Date/Time..:' | Label | Values: VMECDT (col 27, EDTWRD '  /  /    ', BLUE) and YMECTI (col 38, EDTWRD '  :  :  ', RED) |
| 22 | 2 | 'Cmd 01 = Return' | Literal | WHITE |

#### SCRN4 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | (any key) | EXFMT SCRN4 returns to the list loop |

> **Note:** The RPG DSPDTL subroutine ends after EXFMT SCRN4; the detail screen returns to
> the list on any key press (EXFMT semantics). The "Cmd 01 = Return" prompt is therefore a
> general "press a key to return" prompt.

---

## 15. Reports

This module produces no reports. It is a screen-only enquiry.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Available |
|---|---|---|---|
| DAT508 | STC818 (mainline) | System date with century for display | Available (staged) |
| DAT507 | STC818 (mainline, LDSFLE, DSPDTL) | Date format conversion YMD to DMY | Available (CTLSRC) |
| STC501 | STC818 (Cmd02) | Teacher search | Available (staged) |
| SGM527 | STC818 (LDSFLE, per row) | School-base authority check | Available (staged) |
| ARR004 | STC818 (LDSFLE) | Build the teacher display name | Available (staged) |
| TBLF03 | STC818 (status default) | Look up default value of table "SMEETS" | Available (staged / MMSRC) |
| TBLF04 | STC818 (DSPDTL) | Resolve status code to description | Available (staged / MMSRC) |
| SGM525 | STC818 (month validation) | Validate a DD/MM/YYYY date | Available (staged) |
| DAT506 | STC818 (month validation) | Validate a date's year range | Available (staged) |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| STC818FM | STC818 | Main display file (SCRN1 control, SCRN2 subfile, SCRN3 overlay, SCRN4 detail) |

### 16.3 Callers

| Caller | Status |
|---|---|
| (Menu or job -- no CLP staged) | Not found (not staged). STC818 has no parameter list and is invoked directly; the exact entry point is Unable to determine from source code. |

---

## 17. Error Handling

| ID | Error Message | Condition | Display Location |
|---|---|---|---|
| ERR,1 | "Process Yr/Mth must be in YYYYMM format." | From Process Yr/Mth (non-zero) fails SGM525 | SCRN3 row 21 (red), process month field highlighted (ind 21) |

Error messages are stored in a compile-time array (ERR, 5 elements, 60 characters each);
ERR,2-5 are declared but blank/unused. The DAT506 year-range failure displays the message
supplied by the utility in the same error field. All other conditions (empty list, hidden
rows, missing lookups) produce no error -- they result in an empty list, omitted rows, or
blank fields.

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | No CLP staged; no SGM580 call in the RPG | Access is enforced by the calling menu and IBM i object authority |
| Record-level access | SGM527 school-base authority check per row (INUSR# + record's STCSTR) | Unauthorised rows are silently skipped (BR-007); added 15/12/2017 |
| User number source | MENUPRF chain on the IBM i user id (added 15/12/2017) | Zero if the user is not in MENUPRF |
| Record locking | None | All file access is read-only inquiry |
| Write protection | Structural | Every file is opened inquiry-only (IF E) |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    RPG[STC818] --> D508[DAT508]
    RPG --> D507[DAT507]
    RPG --> S501[STC501]
    RPG --> S527[SGM527]
    RPG --> A004[ARR004]
    RPG --> T03[TBLF03]
    RPG --> T04[TBLF04]
    RPG --> S525[SGM525]
    RPG --> D506[DAT506]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| STC818 | DAT508 | System date with century | Mainline start |
| STC818 | DAT507 | Date conversion | Mainline (screen date), LDSFLE (entitlement dates), DSPDTL (join/quit/created dates) |
| STC818 | STC501 | Teacher search | Cmd02 |
| STC818 | SGM527 | School-base authority check | LDSFLE, per displayed row |
| STC818 | ARR004 | Teacher name build | LDSFLE, when the teacher master chain succeeds |
| STC818 | TBLF03 | Default status lookup | When WMEETS = '?' |
| STC818 | TBLF04 | Status description | DSPDTL |
| STC818 | SGM525 | Validate process month | When WMEPYM <> 0 |
| STC818 | DAT506 | Validate process month year range | When WMEPYM <> 0 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC818[STC818 RPG - no CLP staged] --> STC818FM[STC818FM DSPF]
    STC818 --> STCMRE[STCMRE PF - definition not staged]
    STC818 --> STCMREL4[STCMREL4 PF - definition not staged]
    STC818 --> STCMST[STCMST PF]
    STC818 --> TBLSTR[TBLSTR PF]
    STC818 --> SGMBSE[SGMBSE PF]
    STC818 --> MENUCTL[MENUCTL PF]
    STC818 --> MENUPRF[MENUPRF PF]
    STC818 --> S527[SGM527]
    STC818 --> S501[STC501]
    STC818 --> A004[ARR004]
    STC818 --> T03[TBLF03]
    STC818 --> T04[TBLF04]
    STC818 --> DUTILS[DAT507 DAT508 SGM525 DAT506]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| STC818 | RPG OPM | Enquiry program | Available |
| STC818FM | DSPF | Display file | Available |
| STC818CL | CLP | Controller | Not found (not staged) |
| STCMRE | PF | Entitlement records (month key) | Available (definition not staged) |
| STCMREL4 | PF | Entitlement records (teacher key) | Available (definition not staged) |
| STCMST | PF | Teacher Master | Available |
| TBLSTR | PF | School Base table | Available |
| SGMBSE | PF | Course Base Master | Available |
| MENUCTL / MENUPRF | PF | Screen header / user number | Available |
| SGM527, STC501, ARR004, TBLF03, TBLF04 | RPG | Shared utilities | Available (staged / MMSRC) |
| DAT507, DAT508, SGM525, DAT506 | RPG | Date utilities / validation | Available |

---

## 21. Logical Architecture

STC818 is a single OPM RPG enquiry program with a subfile:

**No controller tier:** No CLP is staged; the program is called directly by the menu or a
job. Entry authorisation is therefore the responsibility of the menu and object authority.

**Screen tier (monolithic OPM RPG):** STC818 contains the subfile list (SCRN1/SCRN2), the
overlay (SCRN3) and the detail screen (SCRN4). Logic is split into four subroutines:
NEWOPT (dual-file positioning), LDSFLE (paged load with authority/status filters and name
lookups), INTDAT (field reset) and DSPDTL (detail with reference lookups).

**Security tier (embedded):** The SGM527 school-base check runs per row inside LDSFLE,
making row visibility data-dependent. The user number comes from MENUPRF.

**Shared Utilities:** STC501 (teacher search), ARR004 (name build), TBLF03/TBLF04 (shared
table lookups), and the date utilities (DAT507, DAT508, SGM525, DAT506).

**Data Architecture:** One subject dataset exposed through two keyed files (STCMRE by
month, STCMREL4 by teacher+month) plus four reference files (STCMST, TBLSTR, SGMBSE,
MENUCTL/MENUPRF). No writes.

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 | Main process flow |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.7 | Entity relationship diagram |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| Total RPG source lines | 402 |
| CLP source lines | 0 (no CLP staged) |
| Subroutines (RPG) | 4 (NEWOPT, LDSFLE, INTDAT, DSPDTL) |
| External program calls (RPG) | 9 (DAT508, DAT507, STC501, SGM527, ARR004, TBLF03, TBLF04, SGM525, DAT506) |
| Files accessed (RPG) | 7 (MENUCTL, MENUPRF, TBLSTR, SGMBSE, STCMST, STCMRE, STCMREL4) |
| Indicators used | 21, 22, 50, 51, 55, 61, 62, 71, 90, 91, 92, 97, 99, KA, KB, LR |
| Error messages (defined) | 1 (of 5 declared slots) |
| Screen formats | 4 (SCRN1, SCRN2, SCRN3, SCRN4) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| No CLP wrapper | STC818 has no parameter list and is invoked directly. Any production wrapper/menu entry was not staged. |
| Dual-keyed subject file | The same entitlement data is read through STCMRE (month key) or STCMREL4 (teacher+month key); NEWOPT switches files (indicator 71). STCMREL4's record name is remapped (KRENAME TCMREL4). |
| Per-row authority check | SGM527 is called inside the load loop for every row; this is a data-level access control, not an entry gate. Unauthorised rows vanish silently. |
| Evolution of the checked base | 151217 added the authority check (school base then from the record); 091219 changed the checked/displayed school base to the teacher's current base from the teacher master (STCSTR) and the course base to TCBSE (the old SMECBS/SMESBS paths are commented out at lines 303-304). |
| Inert "X" prompt | SCRN3 defines 'X - Select Rec' under indicator 61, but STC818 never sets 61 on; the prompt is never shown, and an "X" entered is cleared without action. |
| Computed-but-unused system month | WSYSYM (current month) is computed at start-up but no validation compares the entered month against it; a future month is accepted. |
| Defensive month bound in LDSFLE | The "WMEPYM > SMEPYM" skip is defensive: after SETLL at WMEPYM, subsequent records already have SMEPYM >= WMEPYM in file order. |
| DETAIL screen return | DSPDTL ends after EXFMT SCRN4; any key returns to the list (the "Cmd 01 = Return" prompt is a general return prompt). |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| STC818CL / menu entry | Not staged. Entry path and any pre-call logic Unknown. |
| STCMRE.pf / STCMREL4.pf | Not staged. Fields evidenced from program/screen usage. |
| SGM527 behaviour details | Staged (_SUBPROGRAMS); the check is evidenced by its call signature (user number, school base, status flag) and comments. |
| STC501 behaviour | Staged (_SUBPROGRAMS) with its own display file; treated as the shared teacher search. |

### 23.4 Commented-out / removed code

| Location | Detail |
|---|---|
| STC818.RPG lines 264-273 | The 15127 modification moved the SGM527 authority check from before reading the teacher master to after (comment: "Move from check before read teacher master to after read"); the pre-check version is preserved as commented lines. |
| STC818.RPG line 268 | `PARM SMESBS OUTNM2` (09129) is commented out and replaced by `PARM STCSTR OUTNM2` (15129) -- the checked school base switched from the record's stored base to the teacher's current base. |
| STC818.RPG lines 303-304 | `Z-ADDSMESBS YMESBS` (09129) and `Z-ADDSMECBS YMECBS` are commented out; replaced by `Z-ADDSTCSTR YMESBS` and `Z-ADDSTCBSE YMECBS`. |
| STC818FM SCRN3 | The 'X - Select Rec' prompt (indicator 61) is defined but never activated by the program. |
| STC818.RPG F-spec | MENUPRF and its INUSR# logic are marked 15127 (added with the authority check); the QPROG/QPARMS/QJOBN system fields in the header are marked 15127 but only USERID (254-263) is actually used. |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| STCMRE | BIBASSRC/SCSRC | PF | Entitlement records (month key) | Available (definition not staged) |
| STCMREL4 | BIBASSRC/SCSRC | PF | Entitlement records (teacher key) | Available (definition not staged) |
| STCMST | BIBASSRC | PF | Teacher Master (names, joined/quit dates) | Available |
| TBLSTR | BIBASSRC/MMSRC | PF | School Base table (base name) | Available (MMSRC) |
| SGMBSE | BIBASSRC/SCSRC | PF | Course Base Master (description) | Available |
| MENUCTL | BIBASSRC/CTLSRC | PF | System Control (screen header) | Available (CTLSRC) |
| MENUPRF | BIBASSRC | PF | User Profile (internal user number) | Available |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| STC818 | BIBASSRC/SCSRC | RPG OPM | Enquiry program | Available |
| STC818CL | Unknown | CLP | Controller | Not found (not staged) |
| STC501 | BIBASSRC (staged) | RPG | Teacher search | Available (staged) |
| SGM527 | BIBASSRC (staged) | RPG | School-base authority check | Available (staged) |
| ARR004 | BIBASSRC (staged) | RPG | Name build | Available (staged) |
| TBLF03 | BIBASSRC/MMSRC | RPG | Shared table value lookup | Available (MMSRC) |
| TBLF04 | BIBASSRC/MMSRC | RPG | Shared table description lookup | Available (MMSRC) |
| DAT508 | BIBASSRC (staged) | RPG | System date with century | Available (staged) |
| DAT507 | BIBASSRC/CTLSRC | RPG | Date format conversion | Available (CTLSRC) |
| SGM525 | BIBASSRC (staged) | RPG | Date validation | Available (staged) |
| DAT506 | BIBASSRC (staged) | RPG | Year range validation | Available (staged) |

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| STC818FM | BIBASSRC/SCSRC | STC818 | Available |
| STC501FM | BIBASSRC (staged) | STC501 | Available (staged) |

### A.4 Printer Files

| File | Library | Program | Status |
|---|---|---|---|
| (None) | -- | -- | This module produces no print output |

### A.5 Summary

| Category | Available | Missing | Total |
|---|---|---|---|
| Database Files | 7 | 0 (2 definitions not staged: STCMRE, STCMREL4) | 7 |
| Programs | 10 | 1 (STC818CL) | 11 |
| Display Files | 2 | 0 | 2 |
| Printer Files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| Member | Type | Lines | Last Modified | Author | Notes |
|---|---|---|---|---|---|
| STC818 | RPG OPM | 402 | 08 Dec 2016 (mods 151217, 091219) | TAYLH | Enquiry (list + detail); authority check 151217; base change 091219 |
| STC818FM | DDS DSPF | 206 | 20161209 | TAYLH | SCRN1/SCRN2/SCRN3/SCRN4 |
| STC818CL | CLP | n/a | -- | -- | NOT STAGED |
| STCMRE / STCMREL4 | PF | n/a | -- | -- | Definitions NOT STAGED |

Full text is in the staged source folder: 01_SOURCE_FILE\STC818_Teacher_Medical_Reimbursement_Enquiry\

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 1.0 | December 2026 | Initial generation from local staged source files in STC818_Teacher_Medical_Reimbursement_Enquiry\ |

---

## Appendix D: Program Call Matrix

### D.1 STC818 (9 external calls)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Mainline | DAT508 | SCDATE | System date with century |
| Mainline | DAT507 | SCDATE, 'DMY', 'YMD', WSYSDT | Screen date to YMD |
| Cmd02 | STC501 | WTCNUM (in/out), QTCNUM | Teacher search |
| Month check | SGM525 | ZDMY, ERRFDT | Validate month date |
| Month check | DAT506 | ZDMY, ERRFDT, ERROR | Validate month year range |
| Status default | TBLF03 | 'SMEETS' (TBLNAM), *BLANKS (TBLVAL) -> TBLVAL | Default status lookup |
| LDSFLE (per row) | SGM527 | INUSR#, STCSTR, OUTCD1 | School-base authority check |
| LDSFLE (per row) | ARR004 | STFNAM, STLNAM, STONAM -> TNAME1 | Teacher name build |
| LDSFLE (per row) | DAT507 | SMESDT/SMEEDT, 'YMD', 'DMY', VMESDT/VMEEDT | List date conversion |
| DSPDTL | DAT507 | YMEJDT/YMEQDT/YMECDT, 'YMD', 'DMY', V... | Detail date conversion |
| DSPDTL | TBLF04 | 'SMEETS', YMEETS -> TBLDSC, TBLYN | Status description |

### D.2 Summary Statistics

| Metric | Value |
|---|---|
| Total programs in call tree | 10 (STC818, DAT508, DAT507, STC501, SGM527, ARR004, TBLF03, TBLF04, SGM525, DAT506) + 1 unknown caller/CLP |
| Programs available | 10 of 10 (CLP not found) |
| Total database files (evidenced) | 7 (STCMRE, STCMREL4, STCMST, TBLSTR, SGMBSE, MENUCTL, MENUPRF) |
| Total display files | 1 own (STC818FM) + 1 shared (STC501FM) |

---

*End of STC818 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC818_Teacher_Medical_Reimbursement_Enquiry\*
*No CLP wrapper was staged -- STC818 is called directly; entry authorisation is enforced by the calling menu and IBM i object authority.*
*STCMRE.pf / STCMREL4.pf were NOT staged -- entitlement field evidence is from program usage; Unable to determine from source code where noted.*
*Document standard: Business View v2 | December 2026*
