# STC907 -- Fixed Pay Incentive Pay Rate Mtd
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | To be rendered separately | Section 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | To be rendered separately | Section 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | To be rendered separately | Section 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 12.10 / 9A.5 |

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
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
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

The Fixed Pay Incentive Pay Rate Maintenance module (STC907) maintains the teacher
incentive rate table used by the fixed-pay payroll calculations. Each rate record defines
an Allowance % that applies to a band of LA (lesson-attendance) teaching hours, effective
from a start month to an end month (0 = open-ended), with a description and full
created/updated audit stamps.

The module presents two screens: a search/entry screen (Effective Month + LA Hours From,
with a search delegate to the rate enquiry program STC906, roll-key paging, add, and a
batch print submission) and a maintenance screen (description, months, hours band, rate,
last-updated audit). It reads, writes and deletes the Fixed Pay Teacher Incentive
Allowance file (STCFIA) directly through the update-enabled logical STCFIAL1.

Save-time integrity is enforced by three layers: field validations (months, hours band,
description), a duplicate-key check, and a full-file clash scan that rejects any record
whose month window AND hours band overlap an existing record (open-ended records treated
as running to 999999; the record being amended is exempt from self-clash when not
past-effective). Field protection is month-driven: past-effective records become
read-only on their identity fields, and past End Months withdraw the Accept key.

Notable: there is NO CL wrapper staged for this module (no application-level
authentication gate), the Allowance % validation is commented out, and the record-in-use
check passes the sibling program's name ('STC904') to DEV500. All three are flagged as
risks.

The program targets the OPM compilation environment on IBM i (AS/400) and uses classic
fixed-format RPG III with command-key driven processing. Modification header dated
10 Sep 2026 (TAYLH).

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| STC907.RPG | Main RPG program (526 lines) | 01_SOURCE_FILE\STC907_Fixed_Pay_Incentive_Pay_Rate_Mtd\STC907.RPG |
| STC907FM.dspf | Display file (SCRN1, SCRN2) | 01_SOURCE_FILE\STC907_Fixed_Pay_Incentive_Pay_Rate_Mtd\STC907FM.DSPF |
| (no CLP) | No controller staged | -- |
| MENUCTL.pf | System Control layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| MENUPRF.pf | Menu/User Profile layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf |
| SCHUSR.pf | School User layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf |

### 1.2 Scope

**In scope:** everything done by STC907 with the staged sources, including startup user
resolution, key validation, search delegation, roll paging, create/amend/delete with
clash scanning, audit stamping, field protection, and the print submission.

**Out of scope:** the internal behaviour of STC906 (documented as module S403), STC902
(print listing, NOT staged -- Not found), and the shared utilities (DAT506/507/508,
SGM525, DEV500, SBMPGM), which are called, not re-documented.

---

## 2. Program Overview

### 2.1 No CL Controller

No CLP source is staged for this module. The menu/job calls STC907 directly. There is
consequently no SGM580 school-user gate, no MINLVL check, and no silent-exit behaviour at
entry. The program resolves the signed-on IBM i user profile (from the program's SDS,
positions 254-263) through MENUPRF to obtain the internal user number (INUSR#) used for
audit stamps; a missing profile leaves INUSR# = 0.

### 2.2 STC907 -- Fixed Pay Incentive Pay Rate Mtd RPG

A fixed-format OPM RPG program (526 lines). Main characteristics:

- Opens the work-station display file STC907FM and the database files MENUCTL (input),
  MENUPRF (input, keyed), SCHUSR (input, keyed), and STCFIAL1 (UPDATE, keyed, with add
  capability).
- Defines one KLIST (KFIAL1) over WTFFYM + WTFFRH -- the rate key (Effective Month +
  LA Hours From).
- At startup: chains MENUCTL (screen text), chains MENUPRF on the job user profile, gets
  the current date with century (DAT508), converts to year-month-day numeric (DAT507),
  derives the current system year/month (WSYSYM), initialises screen variables (EXSR
  INITV), and EXFMTs SCRN1.
- Main loop: SCRN1 command routing (Cmd01/03/05/07/09, roll indicators 88/89), key
  validation, record lookup with lock check, then a second loop EXFMTs SCRN2 (maintenance
  with Cmd01/07/24).
- Contains 2 subroutines: PRINT (CALL SBMPGM 'STC902') and INITV (clear screen variables).
- Contains a compile-time error message table with 15 elements; 14 are assigned in active
  code (ERR,7 belongs to the commented-out rate validation).

### 2.3 STC907FM -- Display File

Two record formats (24 rows x 80 columns), ROLLUP(88)/ROLLDOWN(89), MSGLOC(24):

- **SCRN1** ('STC907-1', title "Fixed Pay Teacher Incentive Pay Rate Mtd"): command keys
  Cmd01, Cmd03, Cmd05, Cmd07, Cmd09. Input: Effective Month (row 7, 6-digit zero-edited,
  'YYYY/MM' hint) and LA Hours From (row 10, 5.2 with 2-decimal edit). Output: error
  message (row 20, red). Footer from System Control (row 21). Labels: 'Cmd 01 = Return',
  'Cmd 03 = Search Incentive Rate', 'Cmd 05 = Print', 'Cmd 07 = Accept', 'Cmd 09 = Add
  Rec' (blue).
- **SCRN2** ('STC907-2', same title): conditional command keys -- CF24 shown when N61 and
  N51, CF07 shown when N62, CF01 always. Fields: Description (row 8, 40A, protected when
  61), Effective Month (row 4, protected when N51 i.e. editable only in create mode, pink
  when 61), End Month (row 6, protected when 62, blue when 62), LA Hours From (row 10,
  protected when 61), LA Hours To (row 12, protected when 61), Allowance % (row 14, edit
  '  0.  %', protected when 61). Last Updated By (name+number), Date and Time shown only
  when N51 (rows 17-18). Error message (row 20, red). Labels: 'Cmd 01 = Return',
  'Cmd 07 = Accept' (shown N62), 'Cmd 24 = Delete' (red, row 22 col 65, shown N62N61).

---

## 3. Functional Specification

### 3.1 STC907 -- Startup and User Resolution

1. Chain MENUCTL key 1 for header/footer text.
2. Chain MENUPRF on the job's user profile name; if found, copy MENUSR to the internal
   user number INUSR#. (No access decision is made.)
3. Call DAT508 for the current date with century; convert via DAT507 (DMY->YMD) to the
   system date numeric WSYSDT; derive WSYSYM = WSYSDT / 100.
4. Zero the key fields and run INITV (clear all screen variables).
5. EXFMT SCRN1.

### 3.2 STC907 -- SCRN1 Command Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (Return) | Exit | Ends the program normally. |
| Cmd03 (Search Incentive Rate) | Rate search | Zeroes the search pointers and calls STC906 with (pointer Effective Month, pointer Hours From, mode 'M'). If the returned month is zero (cancel), stay on SCRN1; otherwise copy the returned month/hours into the key fields and re-display SCRN1 (the record is then picked up by the normal Accept flow). |
| Cmd05 (Print) | Print listing | Runs subroutine PRINT: CALL SBMPGM with program name 'STC902'. The listing runs as a batch job. Return to SCRN1. |
| Cmd09 (Add Rec) | New record | Zero the key fields, run INITV, set indicator 51 (create-new), go to SCRN2. |
| Cmd07 (Accept) | Load key | Validate the Effective Month (non-zero, valid date via SGM525, year range via DAT506); on failure show the message and stay. On success fall through to GETREC. |
| Roll-up (88) | Next record | SETLL at the current key, READ forward; if a record is found copy its Effective Month/Hours From into the key; if not, zero the keys. Return to SCRN1. |
| Roll-down (89) | Previous record | READP backward from the current key; at the file start, set the keys to high values and read backward again; if still nothing, zero the keys. Return to SCRN1. |

### 3.3 STC907 -- GETREC (Record Lookup with Lock Check)

After a valid key: chain STCFIAL1 on KFIAL1.

- **Record locked/in use (indicator 98 path):** the program builds a lock-check request --
  program name 'STC904' (NOTE: sibling program's name, see Technical Observations), file
  name 'STCFIA', warning text ERR,4 ("Determine who is using rate rec before pressing Cmd
  05.") -- and calls DEV500. If DEV500 returns CMDKEY '1', go back to SCRN1; otherwise
  retry the chain (GETREC).
- **Record not found (indicator 99):** "Teacher incentive rate does not exist." and stay
  on SCRN1.
- **Record found:** derive protection indicators -- 61 on when STFFYM <= WSYSYM and > 0
  (effective record: key fields read-only); 62 on when STFTYM <= WSYSYM and > 0 (past end
  month). Copy the record into the screen variables (months, description, hours band,
  rate, updated-by), convert the updated date via DAT507 (YMD->DMY), and chain SCHUSR on
  the updated-by number for the name (missing user leaves the name blank). Go to SCRN2.

### 3.4 STC907 -- SCRN2 Maintenance

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 | Return | If not in create mode (N51), unlock STCFIAL1 (UNLCK), then go to SCRN1. |
| Cmd24 (Delete) | Delete record | Handler runs on KYN62N61 (Cmd24 with indicators 62 and 61 off). Re-chain the key; if found, DELETR the record, show ERR,15 ("Incentive rate record deleted successfully."), go to SCRN1. If not found, silent no-op. |
| Cmd07 (Accept) | Save | Validation sequence (below), then create (indicator 51) or amend. |

Save validation sequence (Cmd07):

1. **Create mode (51):** Effective Month must be non-zero (ERR,1), a valid date (ERR,2),
   in year range (DAT506 message).
2. **Create mode or End Month not past (51 or N62):** if End Month non-zero: valid date
   (ERR,11), year range (DAT506 message), greater than Effective Month (ERR,12), later
   than the system month (ERR,14).
3. **Create mode (51):** LA Hours From non-zero (ERR,3); Description non-blank (ERR,8);
   LA Hours To non-zero (ERR,5); Hours To >= Hours From (ERR,6). Rate % validation is
   COMMENTED OUT (ERR,7 never shown).
4. **Create mode:** duplicate-key check -- chain KFIAL1; if found: ERR,9 ("Teacher
   incentive rate already exist with same eff month.").
5. **Create mode or End Month not past:** clash scan -- SETLL at the file start and READ
   every record; for each, treat End Month 0 as 999999, then test month-window overlap
   AND hours-band overlap (both directions plus equality). The only exemption: the
   existing record matches exactly on Effective Month + Hours From + Hours To AND
   indicator 62 is off (the record being amended, not past-effective). Any other overlap:
   ERR,13 ("Teacher incentive rate clashes with existing rec.").
6. **Write:** create (51, key not found): copy all fields, stamp created-trio
   (STFACI/STFACT/STFACD = INUSR#/TTIME/WSYSDT) and updated-trio, WRITE the record, run
   INITV, go to SCRN1. Amend (not create, and not both 61/62 combinations that block):
   copy Description, Hours To, End Month, Rate %, stamp the updated-trio only, UPDAT the
   record, run INITV, go to SCRN1.

---

## 4. Logical Application Structure

```
Menu/job (direct call -- no CL staged)
 |-- STC907            Main program
      |-- SCRN1        Search/entry screen (STC907FM)
      |    |-- Cmd01   Exit
      |    |-- Cmd03   Rate search (STC906, mode 'M')
      |    |-- Cmd05   Print (SBMPGM -> STC902 batch job)
      |    |-- Cmd07   Accept key -> validations -> GETREC -> SCRN2
      |    |-- Cmd09   Add Rec -> SCRN2 (create mode)
      |    |-- 88/89   Roll next/previous record
      |-- SCRN2        Maintenance screen
      |    |-- Cmd01   Return (unlock when not creating)
      |    |-- Cmd07   Save (validations, clash scan, write/update)
      |    |-- Cmd24   Delete (only when 61 and 62 off)
      |-- Identity (audit only)
      |    |-- MENUPRF user profile -> internal user number
      |    |-- SCHUSR  updater name resolution
      |-- Rate data
      |    |-- STCFIAL1 (logical over STCFIA)  read/write/delete
      |-- Utilities
           |-- DAT506  year-range check
           |-- DAT507  date conversion
           |-- DAT508  current date with century
           |-- SGM525  date validity check
           |-- DEV500  record-in-use check
           |-- SBMPGM  batch job submission
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls STC907 directly (no CL, no internal authentication). The program
   resolves the user profile to an internal user number for audit stamps.
2. SCRN1 accepts a key (Effective Month + LA Hours From), a search (Cmd03 -> STC906), an
   add (Cmd09), a print (Cmd05 -> SBMPGM/STC902), or roll-key paging.
3. An accepted key validates the month and looks the record up; a locked record triggers
   the DEV500 warning; a missing record reports "does not exist".
4. SCRN2 shows the record with month-driven field protection. Cmd07 validates months,
   hours band and description, runs the duplicate and clash checks, then writes or
   updates with audit stamps. Cmd24 deletes when permitted.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu calls STC907 directly, no CL gate] --> B[Resolve user profile via MENUPRF for audit only]
    B --> C[SCRN1: Effective Month and LA Hours From]
    C --> D{User action}
    D -- Cmd01 Return --> E[Exit module]
    D -- Cmd03 Search --> F[Call STC906 mode M with key pointers]
    F --> G{Record picked?}
    G -- no --> C
    G -- yes --> H[Copy returned key, redisplay SCRN1] --> C
    D -- Cmd05 Print --> I[SUBMIT STC902 listing via SBMPGM] --> C
    D -- Cmd09 Add Rec --> J[Clear fields, create-new flag] --> K[SCRN2 maintenance screen]
    D -- Cmd07 Accept --> L{Effective Month non-zero, valid, in range?}
    L -- no --> M[Error messages, stay on SCRN1] --> C
    L -- yes --> N{Chain rate key}
    N -- locked --> O[DEV500 warning: determine who is using rate rec]
    O --> P{Continue?}
    P -- abort --> C
    P -- continue --> N
    N -- not found --> Q[Error: rate does not exist] --> C
    N -- found --> R[Set protection indicators 61 and 62 from months] --> K
    D -- Roll keys --> S[Next or previous record, or clear key] --> C
    K --> T{User action on SCRN2}
    T -- Cmd01 Return --> C
    T -- Cmd24 Delete --> U{61 and 62 off and record exists?}
    U -- yes --> V[Delete record, success message] --> C
    U -- no --> C
    T -- Cmd07 Accept --> W{Field validations pass?}
    W -- no --> X[Field-specific errors] --> K
    W -- yes --> Y{Create mode?}
    Y -- yes --> Z{Duplicate key?}
    Z -- yes --> AA[Error: already exist with same eff month] --> K
    Z -- no --> AB{Clash scan: window and band overlap?}
    AB -- yes --> AC[Error: clashes with existing rec] --> K
    AB -- no --> AD[Write record with created and updated audit] --> C
    Y -- no --> AE{Clash scan excluding self}
    AE -- yes --> AC
    AE -- no --> AF[Update End Month, Hours To, Rate, Description, updated audit] --> C
```

---

## 6. Decision Logic

### 6.1 Month-Driven Field Protection

- Indicator 61 ON when the record's Effective Month <= current system month and > 0:
  key fields (Effective Month, Hours From, Hours To) and Description protected; on save
  the amend path still updates Description, End Month, Hours To and Rate (see 6.3).
- Indicator 62 ON when the record's End Month <= current system month and > 0: End Month
  protected; the Accept command key is withdrawn from the display (CF07 conditional on
  N62); the delete handler also requires 62 off.
- Indicator 51 ON only in create mode: hides the Last Updated audit section, makes the
  Effective Month editable, withdraws Delete.

### 6.2 Clash-Scan Overlap Logic

For each existing record (End Month 0 treated as 999999), a clash is reported when the
month windows overlap (in either direction, including the open-ended start case) AND the
hours bands overlap (From/To inclusion or equality in either direction). The exemption
requires ALL of: existing Effective Month = new Effective Month, existing Hours From =
new Hours From, existing Hours To = new Hours To, and indicator 62 off. Otherwise ERR,13.

### 6.3 Create vs Amend Write Paths

- Create (indicator 51, key not found after validations): write all fields + created-trio
  + updated-trio audit; INITV; back to SCRN1.
- Amend (not create): update Description, End Month, Hours To, Rate % + updated-trio
  only; INITV; back to SCRN1. The key fields are never rewritten.
- Delete (Cmd24, 61 and 62 off): DELETR + success message; no audit kept.

### 6.4 Lock-Check Retry

When the chain reports the record locked (indicator 98), DEV500 is called with program
name 'STC904', file name 'STCFIA', and the warning text; CMDKEY '1' aborts to SCRN1, any
other value retries the chain.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Entry blank | No key loaded | Program start; after every return from SCRN2 | Cmd07 with valid key / Cmd03 pick / roll keys |
| Record loaded | SCRN2 shows the record with protection indicators | GETREC success | Cmd01 / Cmd07 / Cmd24 |
| Create mode | SCRN2 with indicator 51, audit hidden | Cmd09 | Cmd07 save / Cmd01 |
| Saved | Record written or updated | Cmd07 success | Return to SCRN1 automatically |
| Deleted | Record removed | Cmd24 success | Return to SCRN1 automatically |
| Program ended | Return to menu | Cmd01 | -- |

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki). Rule text in business language; the
evidence reference identifies the staged source location.

### BR-001: No Application-Level Authentication Gate (No CL Wrapper)

No CLP is staged; the menu/job calls STC907 directly. Protection relies on menu visibility
and IBM i object authority. The program resolves the user profile to an internal user
number (MENUPRF) for audit stamps only.

Source: STC907.RPG lines 9-13 (file specs; no CL staged), lines 30-34 (CHAIN MENUPRF on
QUSER -> INUSR#).

### BR-002: Effective Month Is Required and Must Be a Valid Month in Range

Zero -> ERR,1; invalid date -> ERR,2; out of year range -> DAT506 message. Validated both
on carry-forward and again at save time.

Source: STC907.RPG lines 126-162 and 256-294.

### BR-003: End Month Rules

Optional (0 = open-ended); when entered must be a valid date (ERR,11), in year range,
greater than the Effective Month (ERR,12), and later than the current system month
(ERR,14).

Source: STC907.RPG lines 297-351.

### BR-004: Hours Band Is Required and Ordered

Hours From non-zero (ERR,3); Hours To non-zero (ERR,5); To >= From (ERR,6).

Source: STC907.RPG lines 355-382.

### BR-005: Rate Percentage Is NOT Validated

The validation block is commented out; ERR,7 ("Teacher Incentive rate must be entered.")
is never shown. Any percentage (including 0) saves.

Source: STC907.RPG lines 384-389; message table line 518.

### BR-006: Description Is Required

Blank -> ERR,8.

Source: STC907.RPG lines 363-368.

### BR-007: No Duplicate Key

Create with an existing Effective Month + Hours From -> ERR,9.

Source: STC907.RPG lines 391-398.

### BR-008: No Overlapping Month Window AND Hours Band

Full-file clash scan on create/amend; open-ended records treated as 999999; self-exemption
only on exact key+band match with indicator 62 off. Failure -> ERR,13.

Source: STC907.RPG lines 402-445.

### BR-009: Effective Records Are Read-Only on Their Key Fields

Indicator 61 (Effective Month <= system month) protects the key fields and Description on
the display; indicator 62 (End Month <= system month) protects the End Month and withdraws
the Accept key. The amend write path updates only Description, End Month, Hours To, Rate %
and the updated audit.

Source: STC907.RPG lines 197-210, 469-484; STC907FM.DSPF lines 70-72, 98-153, 166.

### BR-010: Delete Requires a Live, Non-Protected Record

Cmd24 shown when 61 and 51 off; handler runs when 61 and 62 off. Re-chain, DELETR, ERR,15
success message. Missing record: silent no-op.

Source: STC907.RPG lines 244-252; STC907FM.DSPF lines 70, 173.

### BR-011: Record-in-Use Check Before Loading (with a Wrong Program Name)

Locked-record path calls DEV500 with PGMNAM='STC904', FILNAM='STCFIA', warning ERR,4.
CMDKEY '1' aborts; otherwise retries.

Source: STC907.RPG lines 168-188.

### BR-012: Search (Cmd03) Delegates to the Rate Enquiry Program

CALL STC906 with the key pointers and mode 'M'; a non-zero returned month loads the key.

Source: STC907.RPG lines 64-76.

### BR-013: Roll Keys Page Through the Rate File

Indicators 88/89 move forward/backward in key order; ends clear the key.

Source: STC907.RPG lines 93-122.

### BR-014: Print (Cmd05) Submits the Listing Program to Batch

CALL SBMPGM PARM 'STC902'. STC902 source NOT staged (Not found).

Source: STC907.RPG lines 78-82, 491-494.

### BR-015: Audit Stamps Are Written on Save

Create stamps created-trio + updated-trio; amend stamps updated-trio only; the display
resolves the updater name via SCHUSR and converts the date via DAT507.

Source: STC907.RPG lines 219-229, 449-484.

---

## 9. User Stories

Full stories (also in the User Stories document).

### US-001 | Access the Rate Maintenance Module

**As a** payroll administrator, **I want to** open the module from the menu, **so that**
I can keep the incentive rate table up to date. P0.

**Acceptance Criteria:** the program starts directly (no CL, no internal auth check); the
user profile resolves to an internal number for audit only (missing profile -> 0, no
error); SCRN1 opens with empty key fields.

**Business Rules Covered:** BR-001

### US-002 | Search and Page Through Incentive Rate Records

**As a** payroll administrator, **I want to** find rate records by key or page through the
table, **so that** I can review or amend the right rate. P0.

**Acceptance Criteria:** Cmd07 validates the month and loads the record (missing -> "does
not exist"); Cmd03 opens STC906 in selection mode; roll keys page in key order;
past-effective records show protected key fields.

**Business Rules Covered:** BR-002, BR-009, BR-012, BR-013

### US-003 | Add a New Incentive Rate Record

**As a** payroll administrator, **I want to** add a new rate band, **so that** teachers in
that band get the correct incentive percentage. P0.

**Acceptance Criteria:** Cmd09 clears fields and opens SCRN2 in create mode; save runs
month/hours/description validations, duplicate-key check and clash scan; success writes
the record with both audit trios; zero rate still saves (validation commented out).

**Business Rules Covered:** BR-002 to BR-008, BR-015

### US-004 | Amend an Existing Rate Record

**As a** payroll administrator, **I want to** amend a band's end month, upper hours limit
or percentage, **so that** changes take effect without re-creating. P0.

**Acceptance Criteria:** protection indicators derive from the record's months; Cmd07
re-validates and runs the clash scan (self exempt when not past-effective); amend updates
Description, End Month, Hours To, Rate and the updated audit only; locked records trigger
the DEV500 warning (program name 'STC904' quirk).

**Business Rules Covered:** BR-002 to BR-009, BR-011, BR-015

### US-005 | Delete a Rate Record

**As a** payroll administrator, **I want to** delete a record set up in error, **so that**
it stops influencing calculations. P1.

**Acceptance Criteria:** Delete offered only for non-effective records; success message
"Incentive rate record deleted successfully."; missing record: silent no-op; effective or
create-mode records: key not offered.

**Business Rules Covered:** BR-010

### US-006 | Print the Rate Listing

**As a** payroll administrator or Manager, **I want to** produce a printed listing, **so
that** management can review the rates. P2.

**Acceptance Criteria:** Cmd05 submits STC902 via SBMPGM as a batch job; listing contents
Unable to determine from source code (STC902 not staged).

**Business Rules Covered:** BR-014

---

## 9A. Embedded ERD (Business View)

> **Module:** Fixed Pay Incentive Pay Rate Mtd (STC907)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCFIA (via logical STCFIAL1), MENUCTL, MENUPRF, SCHUSR
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

Four database files are accessed by the STC907 module. The central entity is the
**Fixed Pay Teacher Incentive Allowance** record (STCFIA, accessed through the update-
enabled logical STCFIAL1) -- the rate table this module maintains. The remaining files are
read-only support data: screen text, user-profile resolution, and updater-name resolution.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Incentive Rate Record | STCFIA (logical STCFIAL1) | SCSRC | Effective Month + LA Hours From (STFFYM, STFFRH) | Central -- read, written (create/amend) and deleted directly by this module |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| Menu/User Profile | MENUPRF | SCSRC | User Profile (MENPRF) | Maps the IBM i user profile to the internal user number for audit stamps |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM) | Resolves the last-updated user number to a name |

### 9A.2 Entity Definitions

**IMPORTANT:** the STCFIA physical file definition is NOT staged anywhere in
01_SOURCE_FILE. The field list below is INFERRED from RPG field names and usage in
STC907.RPG. Migration must recover the authoritative layout from the live system.

#### 9A.2.1 Incentive Rate Record (STCFIA, via STCFIAL1)

One record per incentive rate band. Read, created, amended and deleted directly by this
module (file opened UPDATE, keyed). Source: layout inferred from STC907.RPG usage.

| Business Field Name | Physical Field | Type (inferred) | Key | Notes |
|---|---|---|---|---|
| Effective Month | STFFYM | Numeric 6,0 (YYYYMM) | Key 1 | The rate's start month |
| LA Hours From | STFFRH | Numeric (5,2 area) | Key 2 | Lower bound of the hours band |
| End Month | STFTYM | Numeric 6,0 (YYYYMM) | -- | 0 = open-ended; clash scan treats 0 as 999999 |
| LA Hours To | STFTOH | Numeric (5,2 area) | -- | Upper bound; must be >= From |
| Allowance Percent | STFRAT | Numeric (5,2 area) | -- | The incentive rate %; NOT validated on save |
| Description | STFDSC | Character 40 | -- | Required on save |
| Created By | STFACI | Numeric 5,0 | -- | Internal user number at create time |
| Created Time | STFACT | Numeric 6,0 | -- | HHMMSS at create time |
| Created Date | STFACD | Numeric 8,0 | -- | YYYYMMDD at create time |
| Updated By | STFAUI | Numeric 5,0 | -- | Internal user number at last update |
| Updated Time | STFAUT | Numeric 6,0 | -- | HHMMSS at last update |
| Updated Date | STFAUD | Numeric 8,0 | -- | YYYYMMDD; displayed as DD/MM/YYYY |

#### 9A.2.2 System Control (MENUCTL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer line |

#### 9A.2.3 Menu/User Profile (MENUPRF)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | The IBM i signed-on profile name |
| User Number | MENUSR | Numeric 5,0 | -- | Copied to the internal user number for audit stamps |
| Default Menu / Job Desc / Outq / Jobq / G/L Company | MENDEF, MENJBD, MENPRQ, MENUJQ, MENCMP | mixed | -- | Not used by STC907 |

#### 9A.2.4 School User Master (SCHUSR)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Matches the Updated By field |
| User Name | SCHNAM | Character 30 | -- | Shown as "Last Updated By" name |
| (Password and audit fields) | SCHPAS, SCHCDT... | mixed | -- | Not used by STC907 |

### 9A.3 Relationship Descriptions

All relationships are **application-enforced only**. There are no database-level foreign
key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Incentive Rate Record | School User Master | STCFIA -> SCHUSR | Many-to-one, read-only | Confirmed | Updated By number resolves to the displayed updater name; missing user leaves the name blank. |
| R-002 | Menu/User Profile | School User Master | MENUPRF -> SCHUSR | Implicit (number equality) | Confirmed | The internal user number from MENUPRF uses the same numbering as SCHUSR; used for audit stamps. |
| R-003 | Incentive Rate Record | Incentive Rate Record | STCFIA -> STCFIA | Self-exclusion (clash scan) | Confirmed | Create/amend scans all records for overlapping month window AND hours band; exact self-match exempt when not past-effective. |
| R-004 | Incentive Rate Record | System Control | STCFIA -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text; read at startup. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Single-table module | STC907 reads and writes exactly one business table (STCFIA); everything else is reference/support data. |
| Month-window semantics | End Month = 0 means open-ended; the clash scan substitutes 999999. |
| Hours-band semantics | Band is [From, To]; overlap tested in both directions plus equality, so touching bands clash. |
| Month-driven protection | Indicator 61 protects key fields on effective records; indicator 62 protects the End Month and withdraws Accept. |
| Audit model | Create stamps both trios; amend stamps only the updated-trio; delete leaves no trace in the file. |
| No authentication | No school-user check; MENUPRF/SCHUSR are identity/audit only. |

### 9A.5 Figure 4 -- ERD

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    INCENTIVE_RATE_RECORD {
        numeric EffectiveMonth PK
        numeric LAHoursFrom PK
        numeric EndMonth
        numeric LAHoursTo
        numeric AllowancePercent
        string Description
        numeric CreatedBy
        numeric CreatedTime
        numeric CreatedDate
        numeric UpdatedBy
        numeric UpdatedTime
        numeric UpdatedDate
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    MENU_USER_PROFILE {
        string UserProfile PK
        numeric UserNumber
    }
    SCHOOL_USER_MASTER {
        numeric UserNumber PK
        string UserName
    }
    INCENTIVE_RATE_RECORD }o--|| SCHOOL_USER_MASTER : "last updated by"
    MENU_USER_PROFILE ||--o| SCHOOL_USER_MASTER : "resolves to"
    SYSTEM_CONTROL ||--o{ INCENTIVE_RATE_RECORD : "screen header for"
```

---

## 10. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | Effective Month | Non-zero | "Effectective Month must be entered." |
| V-002 | Effective Month | Valid date (SGM525) | "Effectective Month is not valid." |
| V-003 | Effective Month | Year range (DAT506) | DAT506 dynamic message |
| V-004 | Rate key | Record exists | "Teacher incentive rate does not exist." |
| V-005 | End Month | Valid date | "End Month is not valid." |
| V-006 | End Month | > Effective Month | "End Month must be greater than Effective Month." |
| V-007 | End Month | > system month | "End month must be greater than system month." |
| V-008 | LA Hours From | Non-zero | "Teaching Hours From must be entered." |
| V-009 | Description | Non-blank | "Description must be entered." |
| V-010 | LA Hours To | Non-zero | "Teaching Hours To must be entered." |
| V-011 | LA Hours To | >= Hours From | "Teaching Hrs To must be greater/equal Teaching Hrs From." |
| V-012 | Allowance % | NOT validated | (never fails -- commented out) |
| V-013 | Key on create | Not duplicate | "Teacher incentive rate already exist with same eff month." |
| V-014 | Whole file | No window+band overlap (self exempt) | "Teacher incentive rate clashes with existing rec." |
| V-015 | Cmd24 | Record still exists | (silent no-op) |
| V-016 | Locked record | DEV500 check | "Determine who is using rate rec before pressing Cmd 05." |

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Rate Key | Effective Month + LA Hours From typed, searched or rolled. | Created on the screen; drives the lookup. |
| Protection Indicators | 61 (effective record) / 62 (past end month) / 51 (create mode). | Derived at load; drive field protection and command availability. |
| Clash Scan | The full-file overlap test result. | Computed at each save attempt. |
| Audit Stamp | Created/updated trios from INUSR#, TTIME, WSYSDT. | Written on save. |
| Lock Request | The DEV500 call with program/file/warning. | Created when the chain reports the record locked. |

---

## 12. Database Analysis

### 12.1 STCFIAL1 / STCFIA -- Fixed Pay Teacher Incentive Allowance

Opened UPDATE, keyed, with add capability. Keyed Effective Month + LA Hours From (KLIST
KFIAL1). All operations (chain, read for the clash scan, write, update, delete) go through
this logical. The physical STCFIA definition is NOT staged; fields inferred from usage
(see 9A.2.1).

### 12.2 MENUCTL -- System Control

Opened input; chained key 1 for header/footer text.

### 12.3 MENUPRF -- Menu/User Profile

Opened input, keyed; chained on the job user profile for the internal user number.

### 12.4 SCHUSR -- School User Master

Opened input, keyed; chained on the Updated By number for the name display.

### 12.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    INCENTIVE_RATE_RECORD {
        numeric EffectiveMonth PK
        numeric LAHoursFrom PK
        numeric EndMonth
        numeric LAHoursTo
        numeric AllowancePercent
        string Description
        numeric UpdatedBy
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    MENU_USER_PROFILE {
        string UserProfile PK
        numeric UserNumber
    }
    SCHOOL_USER_MASTER {
        numeric UserNumber PK
        string UserName
    }
    INCENTIVE_RATE_RECORD }o--|| SCHOOL_USER_MASTER : "last updated by"
    MENU_USER_PROFILE ||--o| SCHOOL_USER_MASTER : "resolves to"
    SYSTEM_CONTROL ||--o{ INCENTIVE_RATE_RECORD : "screen header for"
```

---

## 13. Data Flow

```
Menu/job (direct call)
  |
  v
STC907 startup
  |-- read: MENUPRF   (user profile -> internal user number)
  |-- read: MENUCTL   (screen text)
  |-- call: DAT508 / DAT507  (system date, current YYYYMM)
  v
SCRN1 key entry / search / roll
  |-- call: STC906 (mode 'M')  -- search delegate
  |-- call: SBMPGM -> STC902   -- print (batch job)
  v
GETREC
  |-- read/write/delete: STCFIAL1 (rate record)
  |-- call: DEV500  (lock check when record in use)
  |-- call: DAT507  (updated-date conversion)
  |-- read: SCHUSR  (updater name)
  v
SCRN2 save
  |-- call: DAT507 / SGM525 / DAT506  (date validations)
  |-- scan: STCFIAL1  (full-file clash scan)
  |-- write: STCFIAL1 (create/update/delete)
```

The module holds no intermediate storage; all state is screen variables plus the rate file.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Search/Entry (STC907FM, record format SCRN1, 'STC907-1')

24 x 80 work-station screen.

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,18 | Centred system name | Output (System Control) | System branding |
| 1,71 / 2,71 | Date / Time | Output | Session header |
| 2,18 | Title "Fixed Pay Teacher Incentive Pay Rate Mtd" | Text | Screen purpose |
| 7,28 | Effective Month (6-digit, 'YYYY/MM' hint at col 39) | Input, highlighted | Rate start month |
| 10,28 | LA Hours From (5.2, 2-decimal edit) | Input | Band lower bound |
| 20,11 | Error message (60 chars, red) | Output | Validation failure text |
| 21,2 | Screen footer (System Control) | Output | Standard footer |
| 22,2 / 22,38 / 22,64 | "Cmd 01 = Return" / "Cmd 05 = Print" / "Cmd 09 = Add Rec" (blue) | Labels | Commands |
| 23,2 / 23,38 | "Cmd 03 = Search Incentive Rate" / "Cmd 07 = Accept" | Labels | Search / load key |

### 14.2 SCRN2 -- Maintenance (STC907FM, record format SCRN2, 'STC907-2')

| Position | Item | Business meaning |
|---|---|---|
| 4,29 | Effective Month (pink when 61; editable only when 51) | Rate start month |
| 6,29 | End Month (blue/protected when 62) | Rate end month; 0 = open-ended |
| 8,29 | Description (40A; protected when 61) | Rate description |
| 10,29 | LA Hours From (protected when 61) | Band lower bound |
| 12,29 | LA Hours To (protected when 61) | Band upper bound |
| 14,29 | Allowance % (edit '  0.  %'; protected when 61) | The incentive rate |
| 17-18 | Last Updated By (number+name), Date, Time (hidden when 51) | Audit trail |
| 20,11 | Error message (red) | Validation failure text |
| 22,2 / 22,33 / 22,65 | "Cmd 01 = Return" / "Cmd 07 = Accept" (shown N62) / "Cmd 24 = Delete" (red, shown N62N61) | Commands |

---

## 15. Reports

| Report | Trigger | Delivery | Contents |
|---|---|---|---|
| Incentive rate listing | Cmd05 on SCRN1 | Batch job submitted via SBMPGM to program STC902 | Unable to determine from source code (STC902 not staged) |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| STC906 | STC907 (Cmd03) | Rate search/enquiry in selection mode 'M' | Available (staged in its own module folder) |
| DAT508 | STC907 | Current date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | STC907 | Date format conversion (DMY<->YMD) | Available (CTLSRC, staged in _SUBPROGRAMS) |
| SGM525 | STC907 | Date validity check | Available (staged in _SUBPROGRAMS) |
| DAT506 | STC907 | Year-range check with message | Available (staged in _SUBPROGRAMS) |
| DEV500 | STC907 (GETREC) | Record-in-use (lock) check | Available (staged in _SUBPROGRAMS) |
| SBMPGM | STC907 (PRINT) | Batch job submission | Available (CTLSRC, staged in _SUBPROGRAMS) |
| STC902 | SBMPGM (batch) | Print listing program | **Not found** (not staged anywhere) |

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| STC907FM | SCRN1, SCRN2 | Search/entry screen; rate maintenance screen |

---

## 17. Error Handling

Errors are handled with a compile-time message table (15 elements, 60 characters each). No
errors are raised to the operating system; all failures are shown on screen.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Effectective Month must be entered." | Effective Month zero |
| ERR,2 | "Effectective Month is not valid." | SGM525 date-validity failure |
| ERR,3 | "Teaching Hours From must be entered." | Hours From zero on save |
| ERR,4 | "Determine who is using rate rec before pressing Cmd 05." | Lock-check warning passed to DEV500 |
| ERR,5 | "Teaching Hours To must be entered." | Hours To zero on save |
| ERR,6 | "Teaching Hrs To must be greater/equal Teaching Hrs From." | Band order failure |
| ERR,7 | "Teacher Incentive rate must be entered." | NEVER SHOWN (commented out) |
| ERR,8 | "Description must be entered." | Blank description |
| ERR,9 | "Teacher incentive rate already exist with same eff month." | Duplicate key on create |
| ERR,10 | "Teacher incentive rate does not exist." | Accepted key not found |
| ERR,11 | "End Month is not valid." | End Month date-validity failure |
| ERR,12 | "End Month must be greater than Effective Month." | End Month order failure |
| ERR,13 | "Teacher incentive rate clashes with existing rec." | Clash scan failure |
| ERR,14 | "End month must be greater than system month." | End Month in the past |
| ERR,15 | "Incentive rate record deleted successfully." | Delete success |

Note the source typos: "Effectective" (triple e) in ERR,1/ERR,2.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | NONE staged -- no CL wrapper, no SGM580, no school-user check |
| Protection basis | Calling menu visibility + IBM i object authority to STC907, STC907FM, STCFIA/STCFIAL1 |
| User identity | Resolved from the IBM i user profile via MENUPRF for audit stamps only (no access decision) |
| Field protection | Month-driven indicators 61/62 on effective/past fields |
| Write authority | The program writes/deletes STCFIA directly; IBM i file authority is the only gate |
| Delete | Cmd24, only for non-effective records (61 and 62 off) |
| Failure behaviour | Validation errors shown on screen; no silent exits |

**Risk statement:** because there is no application-level authentication, any user with
menu reach and object authority can alter the incentive rate table. Business owners should
confirm whether this is intended.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu, direct call] --> MAIN[STC907 main program]
    MAIN --> STC906[STC906 rate search, mode M]
    MAIN --> SBMPGM[SBMPGM batch submit]
    SBMPGM --> STC902[STC902 print listing, Not found]
    MAIN --> DAT508[DAT508 current date]
    MAIN --> DAT507[DAT507 date conversion]
    MAIN --> SGM525[SGM525 date validity]
    MAIN --> DAT506[DAT506 year range]
    MAIN --> DEV500[DEV500 lock check]
    MAIN -->|read write delete| STCFIAL1[(STCFIAL1 over STCFIA rate table)]
    MAIN -->|read| MENUCTL[(MENUCTL system control)]
    MAIN -->|read| MENUPRF[(MENUPRF user profile)]
    MAIN -->|read| SCHUSR[(SCHUSR school users)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu (direct call) | 0 |
| 1 | STC907 | 1 |
| 2 | STC906, SBMPGM, DAT506, DAT507, DAT508, SGM525, DEV500 | 2 |
| 3 | STC902 (submitted by SBMPGM; not staged) | 3 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[STC907FM screen file] --> RPG[STC907]
    RPG --> STCFIAL1[STCFIAL1 rate table]
    RPG --> MENUCTL[MENUCTL]
    RPG --> MENUPRF[MENUPRF]
    RPG --> SCHUSR[SCHUSR]
    RPG --> STC906[STC906 search]
    RPG --> SBMPGM[SBMPGM submit]
    SBMPGM --> STC902[STC902 print, Not found]
    RPG --> UTILS[DAT506, DAT507, DAT508, SGM525, DEV500]
```

Dependencies NOT found in staging: STC902 (print listing program). All others available.

---

## 21. Logical Architecture

- **Compilation model:** OPM, fixed-format RPG III. Programs and files are referenced by
  simple name without library qualification.
- **Screen processing:** work-station display file with EXFMT-driven loops and
  command-key routing; two record formats (search/entry + maintenance).
- **Data access:** keyed reads/writes through the update-enabled logical STCFIAL1; the
  clash scan is a full sequential read of the rate file.
- **Error model:** screen-level message table; no message file or job-log errors.
- **Sharing:** date handling (DAT506/507/508), date validity (SGM525), lock checking
  (DEV500), batch submission (SBMPGM) and the search delegate (STC906) are shared across
  the application.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including validation and clash scan |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu to leaf programs |
| 4 | diagrams/fig4_erd.jpg | 12.5 / 9A.5 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Moderate: two screen loops, two subroutines, no transaction handling. The most intricate
  parts are the month/hours overlap logic in the clash scan (lines 405-444) and the
  indicator-driven command availability (61/62/51 across RPG and DSPF).
- Control flow is tag/goto based (SCR01, SCR02, GETREC, END), typical of OPM RPG III.

### 23.2 Notable Patterns

- No CL gate: identity is resolved for audit only (MENUPRF), never for access control.
- Month-window overlap computed with open-ended sentinel substitution (0 -> 999999).
- Full-file clash scan on every save (SETLL *LOVAL + READ loop).
- Best-effort reference resolution (missing SCHUSR user leaves the name blank).

### 23.3 Missing Documentation

- STCFIA / STCFIAL1 physical layouts not staged; field names/types inferred from usage.
- STC902 (print listing) not staged -- Not found.
- The menu option number for this module was not confirmed from source code.

### 23.4 Commented-out / Removed Code and Quirks

- **Lines 384-389 (rate validation):** the "Teacher Incentive rate must be entered."
  check (ERR,7) is commented out; the rate is never validated.
- **Lines 173-174 (lock check):** PGMNAM is set to 'STC904' and FILNAM to 'STCFIA'.
  'STC904' is the Teacher Token Rate Maintenance program -- a probable copy/paste residue
  from the sibling module. The lock warning may attribute the record to the wrong program.
- **Message typos:** "Effectective Month" (triple e) in ERR,1 and ERR,2 (lines 512-513).
- **DSPF label duplication:** on SCRN2 the label 'LA Hours From...' is defined twice
  (lines 128 and 145); the second one sits above the WTFTOH (Hours To) field, while a
  separate 'LA Hours To.....:' label exists at line 167. The visual result depends on
  label positioning; flagged as a cosmetic defect.
- **Sequence-area residue:** several lines carry digits or markers in the sequence area
  (e.g. lines 54, 231-232, 486, 488-497 show 'C' comment markers or residue); per
  fixed-format rules the sequence area is ignored by the compiler, and lines marked 'C*'
  in column 7 are comments. Documented behaviour above reflects the active (non-comment)
  statements only.
- **Cmd03 return handling:** when STC906 returns a picked key, the program copies it and
  redisplays SCRN1 rather than jumping straight to SCRN2 -- the user presses Cmd07 again
  (or the key flows through the normal Accept path) to load the record. Traced at lines
  72-75.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| STCFIA (via STCFIAL1) | Read + Write + Delete (UF, keyed) | **Not found** (layout not staged; program runs against the live file) | Rate table; fields inferred from RPG usage |
| MENUCTL | Read | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |
| MENUPRF | Read (IF, keyed) | Available | Staged in _SUBPROGRAMS\MENUPRF.pf |
| SCHUSR | Read (IF, keyed) | Available | Staged in _SUBPROGRAMS\SCHUSR.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| STC907 | This module | This module |
| STC906 | Rate search/enquiry (mode 'M') | Available (staged in its own module folder) |
| STC902 | Print listing program (batch) | **Not found** |
| DAT506 | Year-range check | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date conversion | Available (CTLSRC, staged in _SUBPROGRAMS) |
| DAT508 | Current date with century | Available (staged in _SUBPROGRAMS) |
| SGM525 | Date validity check | Available (staged in _SUBPROGRAMS) |
| DEV500 | Record-in-use check | Available (staged in _SUBPROGRAMS) |
| SBMPGM | Batch job submission | Available (CTLSRC, staged in _SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC907FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in STC907) | -- |

Any printer file used is inside STC902 (print listing program, Not found).

### A.5 Summary

4 database files (3 available; STCFIA/STCFIAL1 layout NOT staged). 9 called/submitted
programs (8 available; STC902 Not found). 1 display file (staged). No printer files
referenced directly. No CL controller staged.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| STC907.RPG | 526 | 01_SOURCE_FILE\STC907_Fixed_Pay_Incentive_Pay_Rate_Mtd\STC907.RPG |
| STC907FM.dspf | 174 | 01_SOURCE_FILE\STC907_Fixed_Pay_Incentive_Pay_Rate_Mtd\STC907FM.DSPF |
| MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| MENUPRF.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf |
| SCHUSR.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf |

Full text of every file is in the staged source folder; line references in this document
point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 STC907 (8 active external calls)

| CALL target | Purpose | Call sites (lines) | Where staged |
|---|---|---|---|
| DAT508 | Current date with century | 37 | Available (_SUBPROGRAMS) |
| DAT507 | Date conversion | 40 (startup), 134/266/306 (save validations), 222 (audit date) | Available (_SUBPROGRAMS) |
| SGM525 | Date validity | 143 (startup), 275/314 (save validations) | Available (_SUBPROGRAMS) |
| DAT506 | Year range | 153 (startup), 285/325 (save validations) | Available (_SUBPROGRAMS) |
| STC906 | Rate search (Cmd03, mode 'M') | 68 | Available (own module folder) |
| DEV500 | Lock check (GETREC) | 177 | Available (_SUBPROGRAMS) |
| SBMPGM | Print submission (PRINT subroutine) | 492 | Available (_SUBPROGRAMS) |
| STC902 | Print listing (via SBMPGM, batch) | 493 (parameter) | **Not found** |

### D.2 Summary Statistics

- Total CALL sites in STC907: 7 active direct calls (DAT507 called 6 times) plus 1 batch
  submission target (STC902, Not found).
- Total database files opened: 4 (STCFIAL1 update; MENUCTL, MENUPRF, SCHUSR input).
- Total subroutines: 2 (PRINT, INITV).
- Error messages assigned: 14 of 15 declared (ERR,7 commented out).
- No CL controller staged.

---

*End of STC907 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: STC907.RPG, STC907FM.DSPF plus staged reference layouts*
*Document standard: Business View v2 | December 2026*