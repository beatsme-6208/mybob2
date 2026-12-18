# STC904 -- Teacher Token Rate Maintenance
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location |
|---|---|---|---|
| Fig 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Fig 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Fig 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Fig 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Sections 9A and 12.1 |

---

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

---

## 1. Executive Summary

The Teacher Token Rate Maintenance module (STC904) maintains the Teacher Token Incentive
Pay Rate table. A rate band defines an effective date, an optional end date, a
working-hours range, and a token incentive percentage plus a description. Users browse
bands on SCRN1 (roll keys or Cmd03 search via STC894), add new bands (Cmd09), update
future-dated bands (Cmd07), and submit a batch listing of the whole table (Cmd05 ->
SBMPGM -> STC905).

Bands already in effect (start date on or before the system date) are display-only. New
bands are protected by a duplicate-key check and a full-table date-range x hours-range
clash scan. All saves are audit-stamped with the user number resolved from the User
Profile Access file (MENUPRF).

The module has no CLP wrapper and no application-level authorisation check.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path |
|---|---|---|---|
| STC904.RPG | RPG OPM | 515 | 01_SOURCE_FILE\STC904_Teacher_Token_Rate_Maintenance\STC904.RPG |
| STC904FM.DSPF | DDS display file | 162 | 01_SOURCE_FILE\STC904_Teacher_Token_Rate_Maintenance\STC904FM.DSPF |

No CLP, PRTF, JQ, or LF members are staged for this module.

### 1.2 Scope

In scope: STC904 browse/add/update of token rate bands, validation, clash checking,
audit stamping, search delegation (STC894), and batch print delegation (SBMPGM/STC905).
Out of scope: STC894 and STC905 internals (documented as their own modules S414/S415);
the STCTPX/STCTPXL1UF file definitions (not staged).

---

## 2. Program Overview

### 2.1 STC904.RPG (primary program)

OPM RPG, indicator-driven. Single program with two display screens and three subroutines
(PRINT, INITV, GETREC tag). Main file declarations: STC904FM (WORKSTN), MENUCTL,
MENUPRF, SCHUSR (all read), STCTPXL1UF (keyed, read + add). KLIST KTPXL1 = working
start date + working hours from. Error table ERR,1..ERR,14 at the foot of the source.

### 2.2 STC904FM.DSPF (display file)

Two record formats plus command-key definitions:
- **SCRN1** -- browse screen: system header (CTLCTR), title "Teacher Token Incentive
  Pay Rate-Mtd", date/time display, Effective Date and Working Hrs From input fields,
  error line (60A, red), command help lines (Cmd01/03/05/07/09), roll keys 88/89.
- **SCRN2** -- maintenance screen: Description, Effective Date, End Date, Working Hrs
  From, Working Hrs To, Token %, plus output-only Last Updated By/Date/Time. Field
  attributes switch on the in-effect indicator (61): protected/coloured output-only,
  Cmd07 suppressed, Cmd24 offered.

### 2.3 Controller

None. No CLP member is staged or called; the menu job calls STC904 directly.

---

## 3. Functional Specification

### 3.1 Startup

1. Chain MENUCTL (key 1) to obtain screen header/footer text.
2. Chain MENUPRF by the job's user profile; if found, the profile's user number is
   held for audit stamping (otherwise zero).
3. Obtain the screen system date with century (DAT508), convert DMY -> YMD (DAT507) to
   produce the YMD system date used for comparisons.
4. Initialise all work fields (INITV) and display SCRN1 at the first record.

### 3.2 SCRN1 -- Browse

- Roll-up key: read forward from the first record; on EOF the key fields blank and the
  screen redisplays without a record.
- Roll-down key: position at the highest key, read backward; past the top the key
  fields blank.
- Entered values are converted YMD -> DMY for display.

### 3.3 SCRN1 -- Enter / Cmd07 (load a band)

1. Validate Effective Date: not zero (ERR,1); convert DMY -> YMD; SGM525 format check
   (ERR,2); DAT506 year-range check (utility message).
2. Validate Working Hours From: not zero (ERR,3).
3. If the key pressed was not Cmd07, redisplay SCRN1.
4. Cmd07: chain STCTPXL1UF on the exact key:
   - Locked record (error indicator): invoke DEV500 with program STC904, file STCTPX,
     and warning ERR,4; if the handler returns '1' return to SCRN1, else retry the load.
   - Not found: show ERR,10 ("...does not exist.").
   - Found: copy record fields to work fields; convert dates to DMY; resolve the
     updater name from SCHUSR; set the in-effect flag when start date <= system date.
5. Proceed to SCRN2.

### 3.4 SCRN1 -- Cmd03 (search)

Call STC894 with zeroed date/hours parameters and mode 'M'. A returned zero date means
no selection (redisplay SCRN1); otherwise the returned effective date and hours from are
copied to the work/screen fields and SCRN1 redisplays. The user must press Cmd07 to
load the band.

### 3.5 SCRN1 -- Cmd05 (print)

Call SBMPGM with parameter 'STC905' (batch listing of the full rate table). No
interactive print.

### 3.6 SCRN1 -- Cmd09 (add)

Clear all work fields (INITV), set the create-new flag, open SCRN2.

### 3.7 SCRN2 -- maintenance

- Cmd01: in update mode, unlock the record (UNLCK via the logical) and return to SCRN1.
- Create-new validation (on Cmd07): effective date rules (as 3.3), end date rules
  (optional; valid format ERR,11; year range; > effective date ERR,12; >= system date
  ERR,14), working hours from not zero (ERR,3).
- Common validation (create + update): description not blank (ERR,8); working hours to
  not zero (ERR,5) and >= hours from (ERR,6); token % not zero (ERR,7).
- Create-new clash checks: exact-key duplicate -> ERR,9; full-table overlap scan
  (date range x hours range; zero end date treated as 999999999) -> ERR,13.
- Save: create-new chains the key and, when no existing record is found, writes the
  record with all six audit fields; update mode chains the key and, when the record is
  found, updates description, hours to, end date, rate, and the updated-by trio only.
- In-effect bands (start date <= system date): fields protected, Cmd07 suppressed,
  Cmd24 offered but unhandled by the program.

---

## 4. Logical Application Structure

```
STC904 (single OPM RPG program)
  +-- Startup block      : MENUCTL header, MENUPRF user number, DAT508/DAT507 date
  +-- SCR01 loop         : SCRN1 browse + command dispatch
  |     +-- Cmd03        : CALL STC894 (mode M)
  |     +-- Cmd05        : EXSR PRINT -> CALL SBMPGM (STC905)
  |     +-- Cmd07/Enter  : validation -> GETREC load
  |     +-- Cmd09        : create-new -> SCRN2
  +-- SCR02 loop         : SCRN2 maintenance + validation + save
  +-- Subroutines        : PRINT, INITV
  +-- Error table        : ERR,1..ERR,14
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The user opens the module and lands on the browse screen. From there they can roll
through bands, search and pick one (Cmd03), print the table (Cmd05), start a new band
(Cmd09), or load the displayed band (Cmd07). Loading a band chains the keyed logical:
a locked record is offered to the DEV500 handler; a missing band raises ERR,10; an
in-effect band opens display-only. New bands pass duplicate and overlap checks before
being written with full audit stamps; future-dated bands are updated in place (key parts
immutable). Every save returns the user to the browse screen.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open STC904] --> B[Read screen header from MENUCTL]
    B --> C[Resolve user number from MENUPRF]
    C --> D[Get system date via DAT508 and DAT507]
    D --> E[SCRN1 browse: show band by effective date and hours from]
    E --> F{User action}
    F -->|Roll keys| E
    F -->|Cmd03| G[CALL STC894 mode M]
    G --> H{Selection returned}
    H -->|zero| E
    H -->|picked| I[Copy date and hours to screen] --> E
    F -->|Cmd05| J[CALL SBMPGM with STC905] --> E
    F -->|Cmd09| K[Clear fields, set create-new flag] --> M[SCRN2]
    F -->|Enter or Cmd07| L[Validate effective date and hours from on SCRN1]
    L --> N{Chain existing band}
    N -->|locked| O[DEV500 lock handler, retry or return]
    N -->|not found| P[Error: rate does not exist] --> E
    N -->|found| Q{Start date in effect}
    Q -->|yes| R[Display-only SCRN2, Cmd24 offered but unhandled]
    Q -->|no| M
    M --> S{Cmd01}
    S -->|yes| T[Unlock and return to SCRN1]
    S -->|Cmd07| U[Validate all fields]
    U --> V{Create-new mode}
    V -->|yes| W[Clash checks: duplicate key and range overlap]
    W -->|clash| X[Show clash error] --> M
    W -->|clear| Y[WRITE new record with audit fields] --> E
    V -->|update| Z[UPDATE description, hours to, end date, rate, audit] --> E
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Roll direction | key 88 vs 89 | forward READ / backward READP with *HIVAL wrap |
| Load result | chain indicators | locked -> DEV500; not found -> ERR,10; found -> load |
| In-effect flag | start date <= system date and > 0 | display-only SCRN2, Cmd07 suppressed, Cmd24 shown |
| Create vs update | create-new flag | WRITE (full record + create audit) vs UPDATE (partial + update audit) |
| Duplicate check (new only) | exact key exists | ERR,9 |
| Overlap check (new only) | any record overlaps date range AND hours range | ERR,13 |
| End date rules | non-zero end date | must be valid, > start, >= system date |
| Cmd03 return | returned date zero vs non-zero | redisplay vs copy key parts to screen |

---

## 7. State Transitions

Token rate bands move through the following states (no stored status field exists; the
state is derived from dates):

| State | Definition | Actions Available |
|---|---|---|
| Future | start date > system date | full edit (Cmd07), including end date/hours-to/description/rate |
| In effect | start date <= system date | display-only (Cmd24 offered but unhandled) |
| Closed | end date < system date (derived) | display-only via in-effect path; no explicit closed-state logic exists |

A band is created in whichever state its dates imply; there is no explicit status
transition logic in the program.

---

## 8. Business Rules

(Embedded from STC904-Business-Rules-Wiki.md)

### BR-001: No CLP Wrapper -- Direct Call

The module has no controller CLP. The menu job calls STC904 directly; authorisation is
enforced by the calling menu and IBM i object authority. There is no application-level
school-user check (no SGM580 call anywhere in the source).

### BR-002: User Number Resolved from MENUPRF for Audit Stamping Only

At startup the program chains the User Profile Access file (MENUPRF) by the current IBM
i user profile. If a record exists, the user number stored on it is used as the
"updated by / created by" value on saved records. If no record exists, the user number
is zero. This is audit tracking, not an authorisation check.

### BR-003: Browse by Effective Date + Working Hours From, with Wrap-around

SCRN1 browses the token rate table sequentially. The roll-up key reads forward from the
first record; the roll-down key reads backward and wraps to the last record (positioned
at the highest key value) when the top is reached. The band shown is identified by its
effective date and working hours from.

### BR-004: Effective Date Is Mandatory to Load or Save a Band

When the user presses Enter or Cmd07 on SCRN1, the Effective Date must not be zero. On
SCRN2 (new record), the same check applies before any other validation. Failure shows
"Effectective Date must be entered." (source typo preserved).

### BR-005: Effective Date Must Be a Valid Date Within the Allowed Year Range

The Effective Date must pass the shared date-format validity check (valid DDMMYYYY,
SGM525) and the shared year-range check (DAT506, which supplies its own error text).
Both checks run on SCRN1 (before loading) and again on SCRN2 (before save).

### BR-006: Working Hours From Is Mandatory

The Working Hours From value must not be zero. Checked on SCRN1 before the record is
loaded, and again on SCRN2 (also a key part, not editable after creation).

### BR-007: Cmd07 Requires an Existing Band

When Cmd07 is pressed on SCRN1, a band with exactly the entered effective date and
working hours from must exist. Failure: "Teacher Token Incentive rate does not exist."

### BR-008: Locked Records Are Handled by the Shared Lock Handler

If the chain hits a locked record, DEV500 is invoked with program name STC904, file name
STCTPX, and the warning text from the error table. If the handler returns "1", the
program returns to SCRN1; otherwise it retries the load. The warning text is ERR,4
("Determine who is using LMS course id before pressing Cmd 05.") -- inherited from
another module.

### BR-009: In-Effect Bands Are Display-Only

A band whose effective date is on or before the system date (and not zero) is flagged
"in effect". On SCRN2 such a band is shown with all editable fields protected, the
Cmd07 line suppressed, and Cmd24 offered. The program contains no Cmd24 handling.

### BR-010: Only Future-Dated Bands Can Be Updated

Cmd07 on SCRN2 is offered only for bands that are NOT in effect. On Accept, the program
updates only: Description, Working Hours To, End Date, Token %, and the last-updated
audit fields. Effective Date and Working Hours From (key parts) are never changed.

### BR-011: End Date Is Optional, but When Entered Must Be Valid and After Both the Effective Date and the System Date

The End Date may be blank (zero = band still open). If entered, it must pass the
DDMMYYYY format check, the year-range check, be greater than the Effective Date, and not
be earlier than the system date.

### BR-012: Description Is Mandatory

The Description (40 characters) must not be blank, for both new and updated records.

### BR-013: Working Hours To Is Mandatory and Must Be at Least Working Hours From

Working Hours To must not be zero and must be greater than or equal to Working Hours
From.

### BR-014: Token Rate Percentage Is Mandatory

The Token % must not be zero for both new and updated records.

### BR-015: No Duplicate Key for a New Band

When creating a new band, Effective Date + Working Hours From must not already exist
("Teacher Token rate already exist with same start date.").

### BR-016: No Overlapping Band (Date Range x Hours Range Clash Check)

When creating a new band, the program scans every existing record and rejects the new
band if any existing band's date range overlaps the new date range AND the existing
hours range overlaps the new hours range. A zero End Date on an existing record is
treated as ending on 99-99-9999.

### BR-017: Audit Fields Are Stamped on Every Save

New records: created-by/time/date and updated-by/time/date. Updates: updated-by user
number, time, and date only.

### BR-018: Effective Date and Working Hours From Are Immutable Key Parts

Changing a band means changing its hours-to, end date, description, or rate only. No
delete and no re-key function exists in this module.

### BR-019: Cmd05 Submits the Batch Listing via SBMPGM / STC905

Cmd05 calls SBMPGM with program name STC905, which prints the full Teacher Token
Incentive Rate List as a batch job.

### BR-020: Cmd03 Search Returns the Picked Band's Key Parts Only

Cmd03 calls STC894 in mode 'M'; the returned effective date and working hours from are
copied onto SCRN1. The user must then press Cmd07 to load the band.

### BR-021: Last-Updater Name Is Resolved from the School User Master

SCRN2 "Last Updated By" shows the stored user number plus the name from SCHUSR; if the
lookup fails, only the number is shown.

---

## 9. User Stories

(Embedded from STC904-User-Stories.md)

### Epic 1: Browse and Locate Rate Bands

**US-001 | Browse token rate bands with the roll keys**
As a school administration user I want to roll through the existing teacher token rate
bands so that I can review the current incentive rate structure.
Acceptance criteria: SCRN1 opens showing a band's effective date and working hours from;
roll-up reads forward (blank on EOF); roll-down wraps to the last record (blank past the
top); dates shown DD/MM/YYYY.

**US-002 | Search and pick an existing band (Cmd03)**
As a school administration user I want to search by effective date / working hours from
and pick a record so that I can load a known band without typing its key values.
Acceptance criteria: Cmd03 calls STC894 mode 'M'; a pick copies date + hours to SCRN1;
no selection redisplays unchanged; Cmd07 still required to load.

### Epic 2: Maintain Rate Bands

**US-003 | Add a new token rate band (Cmd09)**
As a school administration user I want to define a new token incentive band so that
payroll can apply the correct incentive rate to teacher teaching hours.
Acceptance criteria: Cmd09 clears fields and opens SCRN2 create-new; full validation on
Cmd07 (dates, hours, description, rate); duplicate-key and overlap checks enforced;
audit fields stamped; return to SCRN1.

**US-004 | Update a future-dated band (Cmd07)**
As a school administration user I want to amend a band whose effective date has not
arrived so that I can correct end date, hours-to, description, or percentage.
Acceptance criteria: load with lock handling and existence check; future-dated bands
editable; update changes description, hours to, end date, rate + update audit only;
created audit preserved.

**US-005 | View an in-effect band (display-only)**
As a school administration user I want to inspect a band already in effect so that I can
verify current rates.
Acceptance criteria: fields protected; Cmd07 suppressed; Cmd24 offered but unhandled;
updater name resolved from SCHUSR when possible.

### Epic 3: Reporting

**US-006 | Print the Teacher Token Incentive Rate List (Cmd05)**
As a school administration user I want a printed listing of the whole rate table so that
I have an archival copy.
Acceptance criteria: Cmd05 calls SBMPGM with STC905; batch program prints every record
with all rate fields.

---

## 9A. Embedded ERD (Business View)

(Embedded in full from STC904-ERD.md)

> **Module:** Teacher Token Rate Maintenance (no CLP / STC904)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCTPX, STCTPXL1UF (logical), MENUCTL, MENUPRF, SCHUSR

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Teacher Token Pay Rate band | STCTPX | SCSRC | Effective Date + Working Hours From (this module's KLIST); physical key layout not staged | Central -- browsed, written (new bands), updated (future-dated bands) |
| Token Rate Key View | STCTPXL1UF (logical over STCTPX) | SCSRC | Effective Date + Working Hours From | Keyed read path for browse, existence check, clash scan |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| User Profile Access | MENUPRF | CTLSRC | User Profile (MENPRF) | Maps IBM i user profile to school user number for audit stamping |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM) | Resolves last-updated user number to a name |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_TOKEN_PAY_RATE {
        numeric EffectiveDateKey
        numeric WorkingHoursFromKey
        numeric EndDate
        numeric WorkingHoursTo
        numeric TokenRatePercent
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
    USER_PROFILE_ACCESS {
        string UserProfile PK
        numeric UserNumber
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    TEACHER_TOKEN_PAY_RATE }o--|| USER_PROFILE_ACCESS : "audit stamped by user"
    TEACHER_TOKEN_PAY_RATE }o--|| SCHOOL_USER : "updater name resolved from"
    SYSTEM_CONTROL ||--o{ TEACHER_TOKEN_PAY_RATE : "screen header for"
    TEACHER_TOKEN_PAY_RATE ||--|| TEACHER_TOKEN_PAY_RATE : "keyed view STCTPXL1UF"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Teacher Token Pay Rate band (STCTPX)

Central data store: one record per incentive rate band (date range + hours range +
percentage + description). Read via STCTPXL1UF; written/updated on physical STCTPX.
Neither definition is staged; fields inferred from RPG usage only. Full record layout
and physical key: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Effective Date | STPSDT | Numeric 8,0 | Key part 1 | YYYYMMDD; DD/MM/YYYY on screen |
| Working Hours From | STPFRH | Numeric 5,2 | Key part 2 | Hours band lower bound |
| End Date | STPEDT | Numeric 8,0 | -- | Zero = open; STC894 detail chain includes it in the physical key |
| Working Hours To | STPTOH | Numeric 5,2 | -- | >= hours from |
| Token Rate % | STPRAT | Numeric 5,2 | -- | Not zero |
| Description | STPDSC | Character 40 | -- | Mandatory |
| Created By | STPDCI | Numeric 5,0 | -- | User number from MENUPRF |
| Created Time | STPDCT | Numeric 6,0 | -- | HHMMSS |
| Created Date | STPDCD | Numeric 8,0 | -- | YYYYMMDD |
| Updated By | STPDUI | Numeric 5,0 | -- | Resolved via SCHUSR |
| Updated Time | STPDUT | Numeric 6,0 | -- | HHMMSS |
| Updated Date | STPDUD | Numeric 8,0 | -- | YYYYMMDD |

#### 9A.3.2 System Control (MENUCTL)

Screen header/footer text, chained on key 1. Source: _SUBPROGRAMS\MENUCTL.pf.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer line |

#### 9A.3.3 User Profile Access (MENUPRF)

User profile -> user number mapping for audit stamping. Source: _SUBPROGRAMS\MENUPRF.pf.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | Chained with job user profile |
| Default Menu | MENDEF | Character 6 | -- | Not used |
| Default Job Desc | MENJBD | Character 10 | -- | Not used |
| Override Outq | MENPRQ | Character 10 | -- | Not used |
| Users Override Jobq | MENUJQ | Character 10 | -- | Not used |
| Default G/L Company | MENCMP | Numeric 3,0 | -- | Not used |
| User Number | MENUSR | Numeric 5,0 | -- | Stamped on saves; zero if no record |

#### 9A.3.4 School User Master (SCHUSR)

School user register; name resolution only. Source: _SUBPROGRAMS\SCHUSR.pf.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Chained with updated-by value |
| User Name | SCHNAM | Character 30 | -- | "Last Updated By" name |
| Remaining fields | SCHPAS, SCHCDT, SCHCTI, SCHCID, SCHUDT, SCHUTI, SCHUID | -- | -- | Not used |

### 9A.4 Relationship Descriptions

All relationships are application-enforced only (no database constraints).

| ID | From | To | Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Token Rate band | Key View | STCTPX -> STCTPXL1UF | One-to-one (view) | Confirmed name, layout unconfirmed | Keyed reads via logical on effective date + hours from |
| R-002 | Token Rate band | User Profile Access | STCTPX -> MENUPRF | Many-to-one, audit | Confirmed | User number stamped from the saver's profile record |
| R-003 | Token Rate band | School User Master | STCTPX -> SCHUSR | Many-to-one, read | Confirmed | Updater name resolution |
| R-004 | Token Rate band | System Control | STCTPX -> MENUCTL | n/a | Confirmed | Screen header/footer |
| R-005 | Token Rate band | Token Rate band | STCTPX self | Overlap check | Confirmed | New bands must not overlap existing bands in date AND hours range |

### 9A.5 Key Design Notes

- 2-part lookup key in this module; physical key likely 3-part (end date included) per
  STC894's detail chain -- unconfirmed.
- Zero end date = open band; clash scan treats it as 999999999.
- Key immutability: updates never change effective date or hours from.
- Audit stamping: create trio + update trio on insert; update trio on change.
- Dates stored YYYYMMDD, converted for display via DAT507.
- Clash scan is a full-file read (O(n)).

### 9A.6 Known Gaps and Migration Notes

- STCTPX / STCTPXL1UF definitions not staged -- recover from live system.
- Cmd24 dead key -- intended delete/void behaviour undeterminable.
- No referential integrity on audit references.
- Inherited lock warning text (ERR,4) needs correction.
- Date utilities (DAT508, DAT507, SGM525, DAT506) are deployment dependencies.

---

## 10. Validation Rules

| # | Field / Action | Rule | Error |
|---|---|---|---|
| V1 | Effective Date | Not zero | ERR,1 |
| V2 | Effective Date | Valid DDMMYYYY (SGM525) | ERR,2 |
| V3 | Effective Date | Year range (DAT506) | utility message |
| V4 | Working Hours From | Not zero | ERR,3 |
| V5 | End Date (if entered) | Valid DDMMYYYY | ERR,11 |
| V6 | End Date (if entered) | Year range | utility message |
| V7 | End Date (if entered) | > Effective Date | ERR,12 |
| V8 | End Date (if entered) | >= system date | ERR,14 |
| V9 | Description | Not blank | ERR,8 |
| V10 | Working Hours To | Not zero | ERR,5 |
| V11 | Working Hours To | >= hours from | ERR,6 |
| V12 | Token % | Not zero | ERR,7 |
| V13 | New band | No duplicate key | ERR,9 |
| V14 | New band | No date x hours overlap | ERR,13 |
| V15 | Cmd07 load | Band must exist | ERR,10 |

---

## 11. Business Objects

| Object | Type | Role |
|---|---|---|
| Teacher Token Pay Rate band | Database record (STCTPX) | The maintained entity |
| Rate band | Business concept | Date range + hours range + percentage |
| In-effect band | Derived state | Start date <= system date -> read-only |
| Clash | Business rule outcome | Overlapping date x hours band rejected |
| Audit stamp | Data pattern | User number / time / date on save |

---

## 12. Database Analysis

### 12.1 Teacher Token Pay Rate (STCTPX, read via STCTPXL1UF)

- Opened keyed for read; add capability declared on the logical (STCTPXL1UF ... A).
- Browse: SETOF/READ and SETGT *HIVAL/READP sequential patterns.
- Load/save: CHAIN on effective date + hours from (KLIST KTPXL1).
- Clash scan: SETLL *LOVAL + READ loop over the whole file.
- Write: WRITE to physical STCTPX (new); UPDATE to physical STCTPX (future-dated).
- Field layout: see 9A.3.1 (inferred; definitions not staged).

### 12.2 System Control (MENUCTL)

Chained on key 1 for CTLCTR / CTLSCR. Read-only.

### 12.3 User Profile Access (MENUPRF)

Chained on MENPRF = job user profile; MENUSR read for audit. Read-only.

### 12.4 School User Master (SCHUSR)

Chained on SCHNUM = updated-by user number; SCHNAM read for display. Read-only.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_TOKEN_PAY_RATE {
        numeric EffectiveDateKey
        numeric WorkingHoursFromKey
        numeric EndDate
        numeric WorkingHoursTo
        numeric TokenRatePercent
        string Description
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    USER_PROFILE_ACCESS {
        string UserProfile PK
        numeric UserNumber
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    TEACHER_TOKEN_PAY_RATE }o--|| USER_PROFILE_ACCESS : "audit stamped by user"
    TEACHER_TOKEN_PAY_RATE }o--|| SCHOOL_USER : "updater name resolved from"
    SYSTEM_CONTROL ||--o{ TEACHER_TOKEN_PAY_RATE : "screen header for"
    TEACHER_TOKEN_PAY_RATE ||--|| TEACHER_TOKEN_PAY_RATE : "keyed view STCTPXL1UF"
```

---

## 13. Data Flow

1. IBM i user profile -> MENUPRF chain -> user number -> audit fields on save.
2. System clock -> DAT508 (century date) -> DAT507 (DMY->YMD) -> YMD system date ->
   in-effect comparisons and audit dates.
3. Screen input (DMY date, hours) -> DAT507 (DMY->YMD) -> STCTPX record fields.
4. STCTPX record -> DAT507 (YMD->DMY) -> screen display fields.
5. Updated-by user number -> SCHUSR chain -> updater name -> SCRN2 display.
6. Cmd03: zeroed key params -> STC894 -> returned effective date + hours from ->
   SCRN1 work fields.
7. Cmd05: program name 'STC905' -> SBMPGM -> batch job -> STC905 prints STCTPX.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Browse (Teacher Token Incentive Pay Rate-Mtd)

| Field | Business Meaning | Input/Output |
|---|---|---|
| System header (CTLCTR) | Centred system name | Output |
| Date / Time | Screen date (with century) and clock | Output |
| Effective Date | Band start date, DD/MM/YYYY | Input (key part) |
| Working Hrs From | Hours band lower bound (nn.nnn) | Input (key part) |
| Error line | Validation / lock messages | Output (red) |
| Command lines | Cmd01 return, Cmd03 search, Cmd05 print, Cmd07 accept, Cmd09 add | Command |
| Roll keys 88/89 | Browse navigation | Command |

### 14.2 SCRN2 -- Maintenance (Teacher Token Incentive Pay Rate-Mtd)

| Field | Business Meaning | Input/Output |
|---|---|---|
| Description | 40-char band description | Input (mandatory) |
| Effective Date | Band start date | Input for new; protected when in effect |
| End Date | Band end date (blank = open) | Input |
| Working Hrs From | Hours lower bound | Input for new; protected when in effect |
| Working Hrs To | Hours upper bound | Input |
| Token % | Incentive percentage | Input |
| Last Updated By | User number + resolved name | Output |
| Last Updated Date / Time | Audit stamp | Output |
| Cmd01 / Cmd07 / Cmd24 | Return / accept / (unhandled) | Command |

---

## 15. Reports

No interactive report. Cmd05 submits STC905 via SBMPGM; STC905 prints the full Teacher
Token Incentive Rate List (see S415 module documentation for the listing layout).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Parameters | Purpose | Availability |
|---|---|---|---|---|
| STC904 | DAT508 | SCDATE | Screen date with century | Available (staged _SUBPROGRAMS) |
| STC904 | DAT507 | date, in/out form, out date | DMY <-> YMD conversion | Available (CTLSRC) |
| STC904 | SGM525 | date, flag | DDMMYYYY validity | Available (staged _SUBPROGRAMS) |
| STC904 | DAT506 | date, flag, message | Year-range validity | Available (staged _SUBPROGRAMS) |
| STC904 | DEV500 | key, program, file, cmdkey, message | Record-lock handler | Available (CTLSRC) |
| STC904 | STC894 | start date, hours from, mode 'M' | Rate search / pick | Available (staged S414 folder) |
| STC904 | SBMPGM | 'STC905' | Batch print submission | Available (CTLSRC) |

### 16.2 Display Files

| File | Formats | Purpose |
|---|---|---|
| STC904FM | SCRN1, SCRN2 | Browse + maintenance screens |

---

## 17. Error Handling

- All field-validation errors use the ERR,1..ERR,14 table, displayed on the screen error
  line (SCRN1: row 20 col 11; SCRN2: row 20 col 11) via indicators 21-26.
- Record-lock handling: DEV500 interactive handler with retry loop; handler return '1'
  aborts the load.
- No error logging, no job-log writes, no message-queue handling in this program.
- The lock warning text (ERR,4) is inherited from another module (see Technical
  Observations).

---

## 18. Security

- No CLP wrapper; no SGM580 or other authorisation call.
- Authorisation = calling menu configuration + IBM i object authority to STC904,
  STC904FM, STCTPX (via logical), MENUCTL, MENUPRF, SCHUSR, and the called utilities.
- MENUPRF lookup is audit tracking only; a user without a profile record still gains
  access (audit user number = 0).

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu job] --> STC904[STC904 Teacher Token Rate Maintenance]
    STC904 --> DAT508[DAT508 date with century]
    STC904 --> DAT507[DAT507 date conversion]
    STC904 --> SGM525[SGM525 date validity]
    STC904 --> DAT506[DAT506 year range]
    STC904 --> DEV500[DEV500 lock handler]
    STC904 --> STC894[STC894 rate search mode M]
    STC904 --> SBMPGM[SBMPGM batch submit]
    SBMPGM --> STC905[STC905 batch listing]
    STC905 --> DATE10[DATE10 date utility]
    STC905 --> DAT507B[DAT507 date conversion]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu job | Calls STC904 directly (no CLP) |
| 1 | STC904 | This module |
| 2 | DAT508, DAT507, SGM525, DAT506, DEV500, STC894, SBMPGM | Utilities + search + batch submit |
| 3 | STC905 (via SBMPGM batch job) | Rate listing print |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC904R[STC904.RPG] --> DSPF[STC904FM.DSPF]
    STC904R --> PF1[STCTPX via STCTPXL1UF]
    STC904R --> PF2[MENUCTL]
    STC904R --> PF3[MENUPRF]
    STC904R --> PF4[SCHUSR]
    STC904R --> U1[DAT508 / DAT507 / SGM525 / DAT506]
    STC904R --> U2[DEV500]
    STC904R --> P1[STC894 search]
    STC904R --> P2[SBMPGM -> STC905 print]
```

---

## 21. Logical Architecture

Single-program OPM RPG architecture: one interactive program owns both screens, all
validation, and all file access for the rate table. Delegation is used for search
(STC894) and printing (SBMPGM/STC905). No service programs, no ILE, no SQL. Date and
lock behaviour is externalised to shared utilities.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1_process_flow.jpg | Process flow | Section 5.2, BR wiki section 5 |
| fig2_component_graph.jpg | Component dependency | Section 20 |
| fig3_call_hierarchy.jpg | Call hierarchy | Section 19 |
| fig4_erd.jpg | ERD | Sections 9A.2, 12.1 |

---

## 23. Technical Observations

### 23.1 Code Complexity

- 515-line OPM RPG with deeply nested indicator-guarded DO groups (create-new vs
  update save paths; overlap scan loop).
- Six on-screen error indicators (21-26) multiplexed across two screens with different
  meanings per screen.

### 23.2 Notable Patterns

- MENUPRF-as-audit-user-number pattern (not authorisation).
- DEV500 lock-handler retry loop with program/file name parameters.
- Zero end date treated as 999999999 inside the clash scan only.
- Full-file overlap scan on every new-band save.

### 23.3 Missing Documentation

- STCTPX / STCTPXL1UF definitions not staged -- key layout inferred only.
- Menu option number not confirmed from source.
- Intended Cmd24 behaviour undocumented and unimplemented.

### 23.4 Commented-out / removed code

- No commented-out code blocks (column 7 '-') were found in STC904.RPG.
- The SCRN1 Cmd03 block carries a stale comment "CMD 05" (copy/paste artefact in the
  comment column only; the code tests KC correctly).
- ERR,4 message text ("Determine who is using LMS course id before pressing Cmd 05.")
  is inherited from an unrelated module and is used as this module's lock warning.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Availability |
|---|---|---|
| STCTPX | PF (Teacher Token Pay Table) | Not found (not staged) |
| STCTPXL1UF | LF (keyed view over STCTPX) | Not found (not staged) |
| MENUCTL | PF | Available (CTLSRC) |
| MENUPRF | PF | Available (CTLSRC) |
| SCHUSR | PF | Available (SCSRC, staged _SUBPROGRAMS) |

### A.2 Programs

| Program | Availability |
|---|---|
| DAT508 | Available (staged _SUBPROGRAMS) |
| DAT507 | Available (CTLSRC) |
| SGM525 | Available (staged _SUBPROGRAMS) |
| DAT506 | Available (staged _SUBPROGRAMS) |
| DEV500 | Available (CTLSRC) |
| STC894 | Available (staged S414 folder) |
| SBMPGM | Available (CTLSRC) |
| STC905 | Available (staged S415 folder) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC904FM | Available (staged locally) |

### A.4 Printer Files

None used directly by STC904 (printing delegated to STC905, which uses STC905RP).

### A.5 Summary

- 5 database files (2 not staged), 8 called programs (all available), 1 display file,
  0 printer files.
- No CLP wrapper; no authorisation program called.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC904.RPG | 515 | 01_SOURCE_FILE\STC904_Teacher_Token_Rate_Maintenance\STC904.RPG |
| STC904FM.DSPF | 162 | 01_SOURCE_FILE\STC904_Teacher_Token_Rate_Maintenance\STC904FM.DSPF |

Full text in the staged source folder above.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 1.0 | December 2026 | Initial analysis |
| 2.0 | December 2026 | Business View v2 document standard; md-only batch S401-S450 |

---

## Appendix D: Program Call Matrix

### D.1 STC904.RPG

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DAT508 | Screen date with century | _SUBPROGRAMS\DAT508.rpg |
| DAT507 | DMY <-> YMD conversion (multiple call sites) | _SUBPROGRAMS\DAT507.rpg |
| SGM525 | DDMMYYYY validity | _SUBPROGRAMS\SGM525.rpg |
| DAT506 | Year-range validity | _SUBPROGRAMS\DAT506.rpg |
| DEV500 | Record-lock handler | _SUBPROGRAMS\DEV500.rpg |
| STC894 | Cmd03 search (mode 'M') | STC894_YMS_Teacher_Token_Pay_Rate_Enq\STC894.rpg |
| SBMPGM | Cmd05 batch submit ('STC905') | Not staged (Available, CTLSRC) |

---

*End of STC904 Complete Functional Specification -- Business View v2.0*