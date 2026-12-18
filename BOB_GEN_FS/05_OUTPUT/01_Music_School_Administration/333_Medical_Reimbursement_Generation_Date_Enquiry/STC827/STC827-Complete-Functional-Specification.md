# STC827 -- Medical Reimbursement Gen Date Enq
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

STC827CL/STC827 is the Medical Reimbursement Generation Date Enquiry module for the Yamaha
Music (Asia) AS/400 School Administration System. It is a read-only enquiry over the
Teacher Medical Reimbursement Table (STCMRT), which holds one record per teacher medical
reimbursement generation round.

The user can position the list at a "Start at Generate Month" value, page through the
rounds, and open a detail screen for any round (generation year/month, generation day,
entitlement from/to dates, teaching-hours from/to months, quit-date cutoff, and the last
updated user number/name, date and time). The update user's name is resolved from the
School User Master (SCHUSR).

The program has a dual mode: the CL controller (STC827CL) always calls it with a sentinel
month (999999) for enquiry-only use; when another program calls STC827 directly with a real
month, an additional "X - Select Rec" option appears and selecting a row returns that row's
generation month to the caller. The calling program for the selection mode is not staged in
this batch (Unable to determine from source code).

The module defines no error messages and performs no input validation of the start month;
a start month that matches no record simply produces an empty list.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC827CL | CLP | 14 | BIBASSRC/SCSRC | CL controller -- calls STC827 with sentinel month 999999 |
| STC827 | RPG OPM | 169 | BIBASSRC/SCSRC | Enquiry program (list + detail) |
| STC827FM | DDS DSPF | 164 | BIBASSRC/SCSRC | Display file (SCRN1 control, SCRN2 subfile, SCRN3 overlay, SCRN4 detail) |
| STCMRT | PF | (n/a) | -- | Teacher Medical Reimbursement Table -- definition NOT STAGED |

### 1.2 Scope

This document covers all staged source members for the STC827 family (STC827CL, STC827,
STC827FM). STCMRT.pf was not staged; its fields are evidenced from program and screen
usage (see Section 12 and Appendix A). The sibling maintenance module STC826 (staged in a
separate folder) writes this table; it is outside the call tree of this module.

---

## 2. Program Overview

### 2.1 STC827CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | STC827CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 14 |
| Purpose | Calls STC827 with the fixed sentinel month 999999 (enquiry-only mode) |
| Entry Parameters | None |
| External Calls | STC827 |
| Auth Check | None -- STC827CL does NOT call SGM580 or any school-user authority gate |

### 2.2 STC827 -- Enquiry RPG

| Attribute | Value |
|---|---|
| Program Name | STC827 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 169 |
| Purpose | Read-only enquiry: list STCMRT rounds from a start month, show detail of a round; dual-mode month selection for program callers |
| Entry Parameters | 1 -- XMTPYM (6,0): sentinel 999999 for enquiry mode, or a real month for selection mode |
| Subroutines | NEWOPT (position + load subfile), LDSFLE (load subfile records), DSPDTL (detail screen) |
| Files Accessed | MENUCTL (read -- header), SCHUSR (chain -- user name), STCMRT (read, keyed) |
| External Calls | DAT508 (system date), DAT507 (date format conversion) |
| Indicators | 61 (selection mode), 50 (clear subfile), 51 (show subfile), 55 (end of file / no page), 97 (user not found), 99 (subfile end), KA, LR |

### 2.3 STC827FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC827FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 164 |
| Record Formats | SCRN1 (subfile control, 24x80 DS3), SCRN2 (subfile, KEEP), SCRN3 (overlay), SCRN4 (detail) |
| Screen Titles | 'Medical Reimbursement Generation Dt Enq ' (SCRN1/SCRN4 row 2); ids 'STC827-1' / 'STC827-2' |
| Last Modified | 20170420 (TS stamp in STC827FM) |

---

## 3. Functional Specification

### 3.1 STC827CL -- Launch

| Field | Description |
|---|---|
| Function Name | STC827CL -- Controller |
| Description | Launches the enquiry in enquiry-only mode |
| Trigger | Called from the Teacher menu |
| Inputs | None |
| Processing | 1. DCL &MTPYM *DEC 6 0 VALUE(999999). 2. CALL STC827 PARM(&MTPYM). |
| Outputs | (none -- the RPG runs to completion) |
| Programs Called | STC827 |
| Error Conditions | None handled in the CLP |

### 3.2 STC827 -- Mainline (Mode, Header, Initial Load)

| Field | Description |
|---|---|
| Function Name | Mainline |
| Description | Determines the operating mode, reads the header, gets the system date, performs the initial subfile load, then enters the SCRN1 loop |
| Trigger | Called by STC827CL (or another program) |
| Inputs | XMTPYM (in/out: in selection mode, receives the selected month) |
| Processing | 1. SETOF 61; if XMTPYM NE 999999: WMTPYM = XMTPYM and SETON 61 (selection mode). 2. OPEN/CHAIN MENUCTL key=1 for CTLCTR/CTLSCR; CLOSE. 3. CALL DAT508 -> SCDATE (system date with century, for display). 4. EXSR NEWOPT (initial list load). 5. Loop: WRITE SCRN3 (overlay); EXFMT SCRN1; route keys (see 3.3). |
| Files Used | MENUCTL (chain) |
| Programs Called | DAT508 |

### 3.3 STC827 -- SCRN1 Command Key Routing

| Field | Description |
|---|---|
| Function Name | SCRN1 Key Routing |
| Description | Routes processing based on which key was pressed on the subfile control screen |
| Trigger | Each EXFMT SCRN1 return |
| Processing | Cmd01 (KA): GOTO END (exit). Cmd02 (CHANGE): EXSR NEWOPT, GOTO START (re-display with the edited start month). If the subfile is empty (ind 51 off): GOTO START. Otherwise: SETOF 99; READC SCRN2 with 99; loop over subfile lines until 99: if SEL='X': if selection mode (61), XMTPYM = ZMTPYM and GOTO END (return the month to the caller); else clear SEL and UPDAT SCRN2 (marker only, no action). If SEL='I': clear SEL, UPDAT SCRN2, EXSR DSPDTL (detail screen). After processing: GOTO START. |

### 3.4 STC827 Subroutine: NEWOPT

| Field | Description |
|---|---|
| Function Name | NEWOPT |
| Description | Positions the table at the start month and reloads the subfile |
| Trigger | Program start and Cmd02 (Change) |
| Processing | 1. SETLL STCMRT with WMTPYM (indicator 55 set if no match). 2. RRN = 0 (subfile record counter). 3. WRITE SCRN1 (refresh control fields). 4. SETOF 50/51/55 (prepare for load). 5. EXSR LDSFLE. |
| Files Used | STCMRT (SETLL) |

### 3.5 STC827 Subroutine: LDSFLE

| Field | Description |
|---|---|
| Function Name | LDSFLE |
| Description | Loads generation round records from the current file position into the subfile |
| Trigger | From NEWOPT |
| Processing | Loop until end of file (55): copy SMTPYM -> ZMTPYM, SMTPDY -> ZMTPDY; convert SMTESD -> VMTESD (DAT507 YMD to DMY), SMTEED -> VMTEED (DAT507), SMTCTD -> VMTCTD (DAT507), SMTUDT -> VMTUDT (DAT507); copy SMTHSM -> ZMTHSM, SMTHEM -> ZMTHEM, SMTUID -> ZMTUID, SMTUTI -> ZMTUTI, SMTUDT -> ZMTUDT; clear SEL; (MOVEL SMTEML -> ZMTEML is commented out); set 51 (subfile has records); RRN + 1; WRITE SCRN2; READ next record. After the loop: SFSTRT = 1 (subfile position to first line). |
| Files Used | STCMRT (READ) |
| Programs Called | DAT507 (4 conversions per record) |

### 3.6 STC827 Subroutine: DSPDTL

| Field | Description |
|---|---|
| Function Name | DSPDTL |
| Description | Displays the detail screen for the selected round |
| Trigger | SEL='I' processed on SCRN1 |
| Processing | 1. CHAIN SCHUSR with ZMTUID (update user number); if not found (97): blank ZMTUIT (name). 2. Convert ZMTUDT -> VMTUDT (DAT507 YMD to DMY) for display. 3. EXFMT SCRN4 (detail screen). 4. Cmd01 (KA): ENDSR (return to the list loop). |
| Files Used | SCHUSR (chain) |
| Programs Called | DAT507 |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Controller (STC827CL) | Launch in enquiry-only mode | (none) | STC827 invocation | STC827 |
| Screen Controller (STC827 mainline) | Drive SCRN1/SCRN3; route keys; handle X/I markers | User keystrokes, indicators | XMTPYM out (selection mode) | NEWOPT, DSPDTL, MENUCTL |
| List Loader (NEWOPT + LDSFLE) | Position table and load subfile | WMTPYM | Subfile SCRN2 lines | STCMRT, DAT507 |
| Detail Viewer (DSPDTL) | Show round detail with user name | ZMTPYM, ZMTUID, etc. | SCRN4 display | SCHUSR, DAT507 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. **STC827CL** is invoked from the menu. It calls STC827 with the sentinel month 999999
   (enquiry-only mode, indicator 61 stays off).
2. **STC827** chains MENUCTL for the header and gets the system date (DAT508).
3. **NEWOPT** positions STCMRT at the "Start at Generate Month" value (SETLL) and
   **LDSFLE** loads records from that position to end of file into the 15-line subfile
   (converting the four date fields with DAT507).
4. SCRN1 (with the SCRN3 overlay) is displayed.
5. **Cmd01 (End):** the program exits and returns to the menu.
6. **Cmd02 (Change):** the subfile is re-displayed (start month editable); on the next
   submission NEWOPT re-positions and reloads the list.
7. **Roll keys (Cmd03 / Back / Change page):** the subfile is paged (14 lines per page).
8. **SEL='I' on a row:** the marker is cleared and the detail screen (SCRN4) opens. The
   update user's name is resolved from SCHUSR. Cmd01 on the detail screen returns to the
   list.
9. **SEL='X' on a row (selection mode only, indicator 61):** the row's generation month is
   copied to XMTPYM (the program parameter) and the program ends, returning the month to
   the caller. In enquiry mode the "X - Select Rec" prompt is hidden; an "X" is simply
   cleared.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[STC827CL starts] --> B[CALL STC827 with sentinel month 999999]
    B --> C[Mode check: 999999 means enquiry-only, no X option]
    C --> D[Read MENUCTL header, get system date via DAT508]
    D --> E[NEWOPT: SETLL STCMRT at Start at Generate Month]
    E --> F[LDSFLE: load records to end of file into subfile]
    F --> G[Display SCRN1 list with SCRN3 overlay]
    G --> H{Cmd 01 End?}
    H -- Yes --> I[Exit and return to menu]
    H -- No --> J{Cmd 02 Change?}
    J -- Yes --> K[Re-position and reload subfile]
    K --> G
    J -- No --> L{Subfile empty?}
    L -- Yes --> G
    L -- No --> M{Any I marked?}
    M -- Yes --> N[Clear marker, DSPDTL: open detail SCRN4]
    N --> O[CHAIN SCHUSR for update user name]
    O --> P{Cmd 01 on detail?}
    P -- Yes --> G
    P -- No --> P
    M -- No --> Q{Any X marked and selection mode?}
    Q -- Yes --> R[Return selected generation month to caller, end]
    Q -- No --> S[Clear any X marker, re-display]
    S --> G
```

---

## 6. Decision Logic

### 6.1 Mode Selection (at entry)

| Condition | Action |
|---|---|
| XMTPYM = 999999 (called by STC827CL) | Indicator 61 stays off -- enquiry-only mode; 'X - Select Rec' prompt hidden |
| XMTPYM <> 999999 (called by another program) | WMTPYM = XMTPYM; indicator 61 on -- selection mode; 'X - Select Rec' prompt shown |

### 6.2 SCRN1 Key Routing

| Condition | Action |
|---|---|
| KA (Cmd01) | GOTO END -- exit the program |
| 02 (Cmd02 Change) | EXSR NEWOPT (re-position + reload), GOTO START |
| Subfile empty (ind 51 off) | GOTO START (no markers to process) |
| SEL='X' and ind 61 on | XMTPYM = ZMTPYM; GOTO END (return month to caller) |
| SEL='X' and ind 61 off | Clear SEL, UPDAT SCRN2 (no other action) |
| SEL='I' | Clear SEL, UPDAT SCRN2, EXSR DSPDTL (detail screen) |

### 6.3 NewOPT / LDSFLE File Positioning

| Condition | Action |
|---|---|
| SETLL STCMRT at WMTPYM fails (no record >= month) | Ind 55 set; subfile loads empty; list displays with no rows (no error message) |
| SETLL succeeds | LDSFLE reads from that record to end of file (ind 55), writing each row to SCRN2 |
| End of file (ind 55) | Load loop ends; SFSTRT = 1 (position at first subfile line) |

### 6.4 DSPDTL Name Lookup

| Condition | Action |
|---|---|
| CHAIN SCHUSR at ZMTUID succeeds | SCHNAM -> ZMTUIT (user name shown) |
| CHAIN fails (ind 97) | ZMTUIT blanked (number, date, time still shown) |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Start | Program entry | Mode set; header read; initial NEWOPT/LDSFLE |
| List displayed (SCRN1) | Key press | Routed per Section 6.2 |
| Re-positioning | Cmd02 | NEWOPT + LDSFLE, back to list displayed |
| Detail displayed (SCRN4) | Cmd01 | Back to list displayed (marker already cleared) |
| Month returned | SEL='X' in selection mode | Program ends with XMTPYM set |
| Exited | Cmd01 (End) | ENDPGM, return to caller/menu |

---

## 8. Business Rules

The full business rules for this module (with rule text and source evidence) are embedded
below from the Business Rules Wiki.

| ID | Rule | Source |
|---|---|---|
| BR-001 | The module is read-only; no STCMRT record is ever created, changed, or deleted | STC827 F-spec (IF E K); UPDAT acts on the subfile only |
| BR-002 | The list is positioned at the first round >= the start generation month | STC827 NEWOPT -- SETLL STCMRT WMTPYM |
| BR-003 | The start month has no format validation; a non-matching month shows an empty list | STC827 -- no ERR array, no WMTPYM checks |
| BR-004 | The list shows all rounds from the start position to the end of the table; subfile is 15 lines / 14 per page | STC827 LDSFLE; STC827FM SFLSIZ(15) SFLPAG(14) |
| BR-005 | Dates are stored as numeric YYYYMMDD and months as YYYYMM; converted for display with DAT507 | STC827 LDSFLE / DSPDTL |
| BR-006 | "I" opens the detail screen and clears the marker | STC827 mainline SEL='I' branch |
| BR-007 | The detail screen shows the update user's name from SCHUSR; blank if not found | STC827 DSPDTL -- CHAIN SCHUSR, N97 blank |
| BR-008 | "X" is active only in selection mode (called with a real month); it returns the row's month and ends | STC827 mainline SEL='X' branch, ind 61 |
| BR-009 | No school-user authority check in the controller | STC827CL -- no SGM580 call |
| BR-010 | Only MENUCTL, SCHUSR and STCMRT are accessed | STC827 F-spec |

---

## 9. User Stories

The full user stories are embedded below from the User Stories document.

### US-001: List the Generation Rounds

**As a** Teacher/HR administration user, **I want to** see a list of all teacher medical
reimbursement generation rounds, **so that** I can check when each round was generated and
what periods it covers.

**Acceptance Criteria:**
- The list shows one row per round: generation year/month, generation day, entitlement
  from/to dates, teaching-hours from/to months, quit-date cutoff, and the update user
  number.
- The list can be paged (14 lines per page).
- End closes the module; no data is changed.

**Business Rules Covered:** BR-001, BR-004, BR-005

### US-002: Position the List at a Month

**As a** Teacher/HR administration user, **I want to** choose a start generation month,
**so that** the list begins at the round I am interested in.

**Acceptance Criteria:**
- Entering a start month and resubmitting re-displays the list from that position.
- A month with no matching round shows an empty list (no error message).
- The Change key re-opens the start month for editing.

**Business Rules Covered:** BR-002, BR-003

### US-003: View the Detail of a Round

**As a** Teacher/HR administration user, **I want to** open the full detail of any
generation round, **so that** I can see the covered periods and when/by whom it was last
updated.

**Acceptance Criteria:**
- Marking a row "I" opens the detail screen with all round values plus the update user
  number and name, and the update date and time.
- If the update user number has no school user record, the name is blank.
- Return on the detail screen goes back to the list with the marker cleared.

**Business Rules Covered:** BR-006, BR-007

### US-004: Let Another Program Pick a Round (internal use)

**As a** calling program, **I want to** present the round list with a "Select Rec" option
and receive the selected round's month back, **so that** dependent processing can target a
specific round.

**Acceptance Criteria:**
- Called with a non-sentinel month: "X - Select Rec" is shown; selecting "X" returns the
  row's month and ends the session.
- Reached from the menu (sentinel month): the option is hidden and "X" has no effect.

**Business Rules Covered:** BR-008

---

## 10. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Start at Generate Month | None implemented | Non-matching month produces an empty list; no error message is shown |

The module defines no error messages (no ERR array).

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Generation Round | One teacher medical reimbursement generation round | SMTPYM, SMTPDY, SMTESD, SMTEED, SMTHSM, SMTHEM, SMTCTD, SMTUID, SMTUTI, SMTUDT | STCMRT | List, detail, month return |
| School User | Update user resolved by number | SCHNUM, SCHNAM | SCHUSR | Detail name lookup |
| System Control | Screen header data | CTLCTR, CTLSCR | MENUCTL | Header/footer |
| Select Marker | Temporary per-row X/I choice | SEL, ZMTPYM | (SCRN2 subfile) | Detail open / month return |

---

## 12. Database Analysis

### 12.1 STCMRT -- Teacher Medical Reimbursement Table (definition NOT staged)

Field evidence is from STC827.RPG / STC827FM.DSPF usage and the SCRN4 labels. The formal
STCMRT.pf definition is not in this batch.

| Business Field Name | Physical Field | Type (as evidenced) | Key | Notes |
|---|---|---|---|---|
| Generation Year/Month | SMTPYM | Numeric 6,0 | Key (SETLL/READ order) | Year/month of the round (YYYYMM) |
| Generation Day | SMTPDY | Numeric 2,0 | -- | Day of the generation run |
| Entitlement From Date | SMTESD | Numeric 8,0 | -- | Stored YYYYMMDD |
| Entitlement To Date | SMTEED | Numeric 8,0 | -- | Stored YYYYMMDD |
| Teaching Hrs From Month | SMTHSM | Numeric 6,0 | -- | Stored YYYYMM |
| Teaching Hrs To Month | SMTHEM | Numeric 6,0 | -- | Stored YYYYMM |
| Quit Date Cutoff | SMTCTD | Numeric 8,0 | -- | Stored YYYYMMDD |
| Last Updated By (User Number) | SMTUID | Numeric 5,0 | -- | Internal user number |
| Last Updated Time | SMTUTI | Numeric 6,0 | -- | Update time |
| Last Updated Date | SMTUDT | Numeric 8,0 | -- | Stored YYYYMMDD |
| (Email) | SMTEML | (Unknown) | -- | Referenced only in commented-out code; Unable to determine from source code whether the live table carries it |

### 12.2 SCHUSR -- School User Master

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Chained from SMTUID |
| User Name | SCHNAM | Character 30 | -- | Shown on the detail screen |
| User Password | SCHPAS | Character 12 | -- | Not used by this module |
| Created Date/Time/By | SCHCDT/SCHCTI/SCHCID | 8,0/6,0/5,0 | -- | Audit; not used |
| Updated Date/Time/By | SCHUDT/SCHUTI/SCHUID | 8,0/6,0/5,0 | -- | Audit; not used |

Source: 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf.

### 12.3 MENUCTL -- System Control File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | -- | Shown at top of SCRN1/SCRN4 |
| Screen Title | CTLSCR | Character 78 | -- | Footer (row 22) |

Accessed by chain on key 1. Read-only. Source: 01_SOURCE_FILE\SGM537_Course_Base_Administration\MENUCTL.pf.

### 12.4 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    MEDICAL_REIMBURSEMENT_GENERATION_ROUND {
        number GenerationYearMonth PK
        number GenerationDay
        date EntitlementFrom
        date EntitlementTo
        number TeachingHrsFromMonth
        number TeachingHrsToMonth
        date QuitDateCutoff
        number LastUpdatedBy
        number LastUpdatedTime
        date LastUpdatedDate
    }
    SCHOOL_USER {
        number UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemName
        string SystemNameCentred
        string ScreenTitle
    }
    MEDICAL_REIMBURSEMENT_GENERATION_ROUND }o--|| SCHOOL_USER : "last updated by"
```

---

## 13. Data Flow

### 13.1 Enquiry Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Entry | XMTPYM (parameter) | Mode check (999999 sentinel) | Mode (ind 61) and WMTPYM |
| Header | IBM i job | MENUCTL chain; DAT508 | CTLCTR, CTLSCR, SCDATE |
| Load | WMTPYM | SETLL STCMRT; LDSFLE reads to EOF; DAT507 conversions | Subfile SCRN2 rows |
| Detail | ZMTPYM, ZMTUID, ZMTUDT | CHAIN SCHUSR; DAT507 | SCRN4 fields incl. ZMTUIT |
| Return (selection mode) | ZMTPYM of selected row | SEL='X' handling | XMTPYM out to caller |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Subfile Control (STC827FM, record format: SCRN1, SFLCTL(SCRN2))

**Screen identifier:** 'STC827-1' (row 1, col 3, WHITE)
**Title:** 'Medical Reimbursement Generation Dt Enq ' (row 2, col 18, Reverse Image WHITE)
**Screen size:** 24 rows x 80 columns, DS3 | Subfile: 15 lines, 14 per page, KEEP, OVERLAY, BLINK

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 3 | 'STC827-1' | Literal | Program identifier |
| 1 | 18 | CTLCTR (40A) | Output | System name centred (Reverse Image); REFFLD to MENUCTL |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8Y,0) | Output | System date, EDTWRD '  /  /    ', YELLOW |
| 2 | 18 | 'Medical Reimbursement Generation Dt Enq ' | Literal | Title, Reverse Image |
| 2 | 65 | 'Time:' | Literal | WHITE |
| 2 | 71 | TIME | Output | Current time, YELLOW |
| 4 | 3 | 'Start at Generate Month:' | Literal | WHITE |
| 4 | 30 | WMTPYM (6Y,0) | Input/Output | Start month (YYYYMM), EDTCDE(4); underline, TEAL |
| 4 | 38 | '(YYYYMM)' | Literal | WHITE |
| 6 | 3 | '    Generate     <--- Entitlement --->   Teaching Hours    Tchr Quit - Updated' | Literal | Column group header, underlined |
| 7 | 3 | 'Sel Month    Day Start Date  End Date    Start/End Month   Cutoff Dt - By' | Literal | Column header, underlined |
| 8-22 | (subfile) | SCRN2 lines | Subfile | 14 lines per page (SFLRCDNBR via SFSTRT) |

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | End (exit the program) |
| CF02 | 02 | Change -- re-display subfile so the start month can be edited |
| CF03 (Rollup) | 55 | Page down |
| Subfile keys | 50/51/55 | SFLCLR (50), SFLDSP (50 off, 51 on), no page (55) |

### 14.2 SCRN2 -- Subfile (STC827FM, record format: SCRN2, SFL)

| Column | Field | Type | Notes |
|---|---|---|---|
| 4 | SEL (1A) | Input (CHECK) | "X" = select (selection mode only), "I" = view detail; underlined |
| 7 | ZMTPYM (6Y,0) | Output | Generation Yr/Month, EDTWRD '    /  ', YELLOW |
| 16 | ZMTPDY (2S,0) | Output | Generation Day, WHITE |
| 20 | VMTESD (8,0) | Output | Entitlement From (DD/MM/YYYY), EDTWRD '  /  /    ', PINK |
| 31 | VMTEED (8,0) | Output | Entitlement To (DD/MM/YYYY), PINK |
| 44 | ZMTHSM (6,0) | Output | Teaching Hrs From (YYYY/MM), EDTWRD '    /  ', GREEN |
| 52 | ZMTHEM (6,0) | Output | Teaching Hrs To (YYYY/MM), GREEN |
| 62 | VMTCTD (8Y,0) | Output | Quit Date Cutoff (DD/MM/YYYY), BLUE |
| 75 | ZMTUID (5,0) | Output | Last Updated By (user number), WHITE |
| (hidden) | ZMTUTI (6Y,0), ZMTUDT (8Y,0) | Hidden | Carried to the detail screen; ZMTEML (80A, commented out) |

### 14.3 SCRN3 -- Overlay (STC827FM, record format: SCRN3)

| Row | Column | Field/Label | Notes |
|---|---|---|---|
| 22 | 2 | CTLSCR (78A) | Footer title; REFFLD to MENUCTL |
| 23 | 2 | 'Cmd 01 = End' | WHITE |
| 23 | 32 | 'I - View Detail' | GREEN |
| 23 | 63 | 'Roll Keys to Page' | WHITE |
| 24 | 32 | 'X - Select Rec' | GREEN -- shown only under indicator 61 (selection mode) |

### 14.4 SCRN4 -- Detail (STC827FM, record format: SCRN4)

**Screen identifier:** 'STC827-2' (row 1, col 3, WHITE)
**Title:** 'Medical Reimbursement Generation Dt Enq ' (row 2, col 18, Reverse Image WHITE)

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 3 | 'STC827-2' | Literal | Program identifier |
| 1 | 18 | CTLCTR (40A) | Output | System name centred (Reverse Image) |
| 1 | 65 | 'Date:' / 1,71 SCDATE | Output | System date, YELLOW |
| 2 | 65 | 'Time:' / 2,71 TIME | Output | Current time, YELLOW |
| 5 | 8 | 'Generation Yr/Mth.:' | Label | Value: ZMTPYM (row 5, col 29, EDTWRD '    /  ', PINK) |
| 6 | 8 | 'Generation Day....:' | Label | Value: ZMTPDY (row 6, col 29, EDTCDE(Z), RED) |
| 8 | 8 | 'Entitlement From..:' | Label | Values: VMTESD (col 29) and VMTEED (col 45), 'To' at col 41, YELLOW |
| 10 | 8 | 'Teaching Hrs From.:' | Label | Values: ZMTHSM (col 29) and ZMTHEM (col 45), 'To' at col 41, BLUE |
| 12 | 8 | 'Quit Date Cutoff..:' | Label | Value: VMTCTD (col 29), GREEN |
| 14-15 | 1 | 'To Email Address :' / WMTEML | Commented out | Not active; the email input is not displayed |
| 18 | 8 | 'Last Updated By..:' | Label | Values: ZMTUID (col 28, EDTCDE(Z), PINK) and ZMTUIT name (col 40, BLUE) |
| 19 | 8 | 'Last Updated Date:' | Label | Values: VMTUDT (col 28, EDTWRD '  /  /    ') and ZMTUTI (col 40, EDTWRD '  :  :  '), BLUE |
| 22 | 2 | CTLSCR (78A) | Output | Screen footer |
| 23 | 2 | 'Cmd 01 = Return' | Literal | WHITE |

#### SCRN4 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Return to the list |

---

## 15. Reports

This module produces no reports. It is a screen-only enquiry.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Available |
|---|---|---|---|
| STC827 | STC827CL | Enquiry program | Available |
| DAT508 | STC827 (mainline) | System date with century for display | Available (staged) |
| DAT507 | STC827 (LDSFLE, DSPDTL) | Date format conversion YMD to DMY | Available (CTLSRC) |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| STC827FM | STC827 | Main display file (SCRN1 control, SCRN2 subfile, SCRN3 overlay, SCRN4 detail) |

### 16.3 Callers (evidenced)

| Caller | Mode | Status |
|---|---|---|
| STC827CL | Enquiry-only (sentinel 999999) | Available (staged) |
| (Unknown program) | Selection mode (real month) | Not found (not staged) |

---

## 17. Error Handling

This module defines no error messages. STC827 has no ERR array and the CLP handles no
error conditions.

| Situation | Behaviour |
|---|---|
| Start month matches no record | Empty subfile displayed; no message |
| Update user number not in SCHUSR | Name field shown blank on the detail screen |
| Subfile empty (no records from start position) | List displays with no rows and no marker prompts acted on |

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | No SGM580 call in STC827CL | Access is enforced by the calling menu and IBM i object authority |
| Access level | Not enforced in this module | See BR-009 |
| Record locking | None | All file access is read-only inquiry |
| Write protection | Structural | STCMRT is opened inquiry-only (IF E) by this program |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CLP[STC827CL] --> RPG[STC827]
    RPG --> D508[DAT508]
    RPG --> D507[DAT507]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| STC827CL | STC827 | Enquiry program (sentinel month 999999) | Program entry |
| STC827 | DAT508 | System date with century | Mainline start |
| STC827 | DAT507 | Date conversion (4 per list row; 1 per detail view) | LDSFLE and DSPDTL |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC827CL[STC827CL CLP] --> STC827[STC827 RPG]
    STC827 --> STC827FM[STC827FM DSPF]
    STC827 --> STCMRT[STCMRT PF - definition not staged]
    STC827 --> SCHUSR[SCHUSR PF]
    STC827 --> MENUCTL[MENUCTL PF]
    STC827 --> D507[DAT507]
    STC827 --> D508[DAT508]
    STC826[STC826 maintenance - sibling module, staged] -.writes.-> STCMRT
```

| Component | Type | Role | Availability |
|---|---|---|---|
| STC827CL | CLP | Controller | Available |
| STC827 | RPG OPM | Enquiry program | Available |
| STC827FM | DSPF | Display file | Available |
| STCMRT | PF | Teacher Medical Reimbursement Table | Available (definition not staged) |
| SCHUSR | PF | School User Master | Available |
| MENUCTL | PF | System Control | Available |
| DAT507 | RPG | Date conversion | Available (CTLSRC) |
| DAT508 | RPG | System date with century | Available (staged) |
| STC826 | RPG OPM | Sibling maintenance module (writes STCMRT) | Available (staged, separate folder) |

---

## 21. Logical Architecture

STC827CL/STC827 is a standard single-screen-file enquiry with a subfile:

**Tier 1 -- Controller (CLP):** STC827CL is minimal; it passes the sentinel month 999999 to
select enquiry-only mode. No validation or business logic lives in the CLP.

**Tier 2 -- Enquiry Program (OPM RPG):** STC827 contains the subfile list (SCRN1/SCRN2),
the overlay (SCRN3), and the detail screen (SCRN4). Logic is split into three subroutines:
NEWOPT (position + load), LDSFLE (load loop with date conversions), DSPDTL (detail with
name lookup). The dual-mode parameter (sentinel vs real month) is the program's only
external behaviour variation.

**Shared Utilities:** DAT507 (date conversion) and DAT508 (system date) are shared
programs called dynamically.

**Data Architecture:** Single subject file (STCMRT, one row per round) plus two reference
files (SCHUSR, MENUCTL). No writes.

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 | Main process flow |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.4 | Entity relationship diagram |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| Total RPG source lines | 169 |
| CLP source lines | 14 |
| Subroutines (RPG) | 3 (NEWOPT, LDSFLE, DSPDTL) |
| External program calls (RPG) | 2 (DAT508, DAT507) |
| Files accessed (RPG) | 3 (MENUCTL, SCHUSR, STCMRT) |
| Indicators used | 50, 51, 55, 61, 97, 99, KA, LR |
| Error messages (defined) | 0 (no ERR array) |
| Screen formats | 4 (SCRN1, SCRN2, SCRN3, SCRN4) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| No in-module auth | STC827CL does not call SGM580. Access relies on the menu and object authority. |
| Sentinel-mode parameter | The 999999 month value switches between enquiry-only (menu) and month-return (program caller) modes; the mechanism is implicit and documented only by a source comment. |
| No validation at all | Neither the start month nor any other input is validated; the module cannot raise an application error. |
| Subfile load to EOF | LDSFLE reads to end of file with no 15-record limit check; the DDS subfile (SFLSIZ 15 / SFLPAG 14) governs display. Adequate for a small monthly table; untested for larger growth. |
| Read-only by construction | STCMRT is opened IF E (inquiry); the only UPDATE statements target the in-memory subfile (SEL markers). |
| Commented-out email field | LDSFLE contains a commented `MOVEL SMTEML ZMTEML` and SCRN4 contains a commented 'To Email Address' input (WMTEML); the email capability was removed or never finished. |
| Misleading CLP comment | STC827CL header notes say "Payment statement generate date" -- a comment carried over from another module; the actual purpose is the medical reimbursement generation date enquiry. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| STCMRT.pf | The table definition is not staged. Fields are evidenced from program/screen usage; the SMTEML field's presence is unconfirmed. |
| Selection-mode caller | The program that calls STC827 with a real month is not staged. |
| MENUCTL / SCHUSR | Shared files; staged (MENUCTL in SGM537 folder, SCHUSR in _SUBPROGRAMS). |
| STC826 (writer) | Staged as a sibling folder; documented in its own module, not part of this call tree. |

### 23.4 Commented-out / removed code

| Location | Detail |
|---|---|
| STC827.RPG line 37 | `START TAG` is commented out (the loop tag reference remains in the logic). |
| STC827.RPG line 139 | `MOVEL SMTEML ZMTEML` is commented out (email field not copied). |
| STC827FM SCRN4 rows 14-15 | 'To Email Address :' label and WMTEML input are commented out (email input not displayed). |
| STC827FM SCRN2 | ZMTEML (80A) hidden field line is commented out. |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| STCMRT | BIBASSRC/SCSRC | PF | Teacher Medical Reimbursement Table (subject of the enquiry) | Available (definition not staged) |
| SCHUSR | BIBASSRC | PF | School User Master (update user name) | Available |
| MENUCTL | BIBASSRC/CTLSRC | PF | System Control (screen header) | Available (CTLSRC) |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| STC827CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| STC827 | BIBASSRC/SCSRC | RPG OPM | Enquiry program | Available |
| DAT508 | BIBASSRC (staged) | RPG | System date with century | Available (staged) |
| DAT507 | BIBASSRC/CTLSRC | RPG | Date format conversion | Available (CTLSRC) |
| (Selection-mode caller) | Unknown | -- | Calls STC827 with a real month | Not found (not staged) |

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| STC827FM | BIBASSRC/SCSRC | STC827 | Available |

### A.4 Printer Files

| File | Library | Program | Status |
|---|---|---|---|
| (None) | -- | -- | This module produces no print output |

### A.5 Summary

| Category | Available | Missing | Total |
|---|---|---|---|
| Database Files | 3 | 0 (1 definition not staged: STCMRT) | 3 |
| Programs | 4 | 1 (selection-mode caller, unknown) | 5 |
| Display Files | 1 | 0 | 1 |
| Printer Files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| Member | Type | Lines | Last Modified | Author | Notes |
|---|---|---|---|---|---|
| STC827CL | CLP | 14 | 20 Apr 2017 | Janice Tay | Controller; passes sentinel 999999 |
| STC827 | RPG OPM | 169 | 20 Apr 2017 | Janice Tay | Enquiry (list + detail) |
| STC827FM | DDS DSPF | 164 | 20170420 | TAYLH | SCRN1/SCRN2/SCRN3/SCRN4 |
| STCMRT | PF | n/a | -- | -- | Definition NOT STAGED |

Full text is in the staged source folder: 01_SOURCE_FILE\STC827_Medical_Reimbursement_Gen_Date_Enquiry\

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 1.0 | December 2026 | Initial generation from local staged source files in STC827_Medical_Reimbursement_Gen_Date_Enquiry\ |

---

## Appendix D: Program Call Matrix

### D.1 STC827CL (1 called program)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | STC827 | &MTPYM (999999) | Enquiry-only mode |

### D.2 STC827 (2 external calls)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Mainline | DAT508 | SCDATE | System date with century for display |
| LDSFLE (per row) | DAT507 | SMTESD/SMTEED/SMTCTD/SMTUDT, 'YMD', 'DMY' | Convert list dates to DD/MM/YYYY |
| DSPDTL | DAT507 | ZMTUDT, 'YMD', 'DMY', VMTUDT | Convert detail date to DD/MM/YYYY |

### D.3 Summary Statistics

| Metric | Value |
|---|---|
| Total programs in call tree | 4 (STC827CL, STC827, DAT508, DAT507) + 1 unknown caller |
| Programs available | 4 of 4 (unknown caller not found) |
| Total database files (evidenced) | 3 (STCMRT, SCHUSR, MENUCTL) |
| Total display files | 1 (STC827FM) |

---

*End of STC827 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC827_Medical_Reimbursement_Gen_Date_Enquiry\*
*STCMRT.pf was NOT staged -- table field evidence is from program usage; Unable to determine from source code where noted.*
*Document standard: Business View v2 | December 2026*
