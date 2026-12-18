# SFC818 -- Lic/SAT Teacher Token Rate Mtd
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

The Lic/SAT Teacher Token Rate Mtd module (SFC818) maintains the Licensee/SAT teacher
token incentive pay rate table. It is a line-for-line structural clone of STC904 (S411,
YMS Teacher Token Rate Maintenance) -- verified by direct comparison of the two staged
RPG sources, which differ only in program name, file names (SFCTPX / SFCTPXL1UF vs
STCTPX / STCTPXL1UF), variable prefixes, the search callee (SFC815 vs STC894), the
print callee (SFC819 vs STC905), and the SCRN1 field label ("Start Month" vs "Effective
Date").

A rate band defines an effective date, an optional end date, a working-hours range, and
a token incentive percentage plus description. Users browse bands on SCRN1 (roll keys or
Cmd03 search via SFC815), add new bands (Cmd09), update future-dated bands (Cmd07), and
submit a batch listing (Cmd05 -> SBMPGM -> SFC819). In-effect bands are display-only.
New bands pass a duplicate-key check and a full-table date x hours overlap clash scan.
Saves are audit-stamped with the user number from MENUPRF.

No CLP wrapper; no application-level authorisation check.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path |
|---|---|---|---|
| SFC818.RPG | RPG OPM | 515 | 01_SOURCE_FILE\SFC818_LIC_SAT_Teacher_Token_Rate_Mtd\SFC818.RPG |
| SFC818FM.DSPF | DDS display file | 162 | 01_SOURCE_FILE\SFC818_LIC_SAT_Teacher_Token_Rate_Mtd\SFC818FM.DSPF |

No CLP, PRTF, JQ, or LF members are staged for this module.

### 1.2 Scope

In scope: SFC818 browse/add/update of Licensee/SAT token rate bands, validation, clash
checking, audit stamping, search delegation (SFC815), batch print delegation
(SBMPGM/SFC819). Out of scope: SFC815 and SFC819 internals (modules S417/S418); the
SFCTPX/SFCTPXL1UF file definitions (not staged).

---

## 2. Program Overview

### 2.1 SFC818.RPG (primary program)

OPM RPG, indicator-driven; single program with two screens and subroutines PRINT and
INITV. Files: SFC818FM (WORKSTN), MENUCTL, MENUPRF, SCHUSR (read), SFCTPXL1UF (keyed,
read + add). KLIST KCPXL1 = working start date + working hours from. Error table
ERR,1..ERR,14 (identical text to STC904).

### 2.2 SFC818FM.DSPF (display file)

- **SCRN1** -- browse: system header, title "Licensee Teacher Token Incentive - Mtd",
  date field labelled "Start Month.....:" (bound to the 8-digit effective date -- label
  mismatch, see Technical Observations), Working Hrs From input, error line, command
  help lines (Cmd01/03/05/07/09), roll keys.
- **SCRN2** -- maintenance: Description, Effective Date, End Date, Working Hrs From,
  Working Hrs To, Token %, output-only Last Updated By/Date/Time. In-effect indicator
  protects fields, suppresses Cmd07, offers Cmd24 (unhandled).

### 2.3 Controller

None. The menu job calls SFC818 directly.

---

## 3. Functional Specification

### 3.1 Startup

Chain MENUCTL (key 1) for header/footer; chain MENUPRF by user profile for the audit
user number; obtain the century date (DAT508) and convert to YMD (DAT507); initialise
work fields; display SCRN1.

### 3.2 SCRN1 -- Browse

Roll-up reads forward (blank on EOF); roll-down positions at *HIVAL and reads backward
(blank past the top). Dates converted YMD -> DMY for display.

### 3.3 SCRN1 -- Enter / Cmd07 (load a band)

Validate effective date (not zero ERR,1; SGM525 format ERR,2; DAT506 year range) and
working hours from (not zero ERR,3). Cmd07 chains SFCTPXL1UF on the exact key: locked
-> DEV500 (program SFC818, file SFCTPX, warning ERR,4) with retry; not found -> ERR,10;
found -> load fields, convert dates, resolve updater name (SCHUSR), set in-effect flag
when start date <= system date. Proceed to SCRN2.

### 3.4 SCRN1 -- Cmd03 (search)

Call SFC815 with zeroed parameters and mode 'M'. Non-zero returned date -> copy to work
fields and redisplay; zero -> redisplay unchanged. Cmd07 still required to load.

### 3.5 SCRN1 -- Cmd05 (print)

Call SBMPGM with parameter 'SFC819' (batch listing).

### 3.6 SCRN1 -- Cmd09 (add)

Clear fields (INITV), set create-new flag, open SCRN2.

### 3.7 SCRN2 -- maintenance

Cmd01 (update mode): unlock and return. Create-new validation: effective date rules,
end date rules (optional; ERR,11 format; year range; ERR,12 > start; ERR,14 >= system
date), hours from. Common validation: description (ERR,8), hours to (ERR,5; ERR,6 >=
from), rate (ERR,7). Create-new clash checks: ERR,9 (duplicate key) and ERR,13 (overlap
scan, zero end date = 999999999). Save: create-new chains and writes the full record
with all six audit fields; update chains and updates description, hours to, end date,
rate, and the updated-by trio only. In-effect bands: display-only, Cmd07 suppressed,
Cmd24 offered but unhandled.

---

## 4. Logical Application Structure

```
SFC818 (single OPM RPG program)
  +-- Startup block      : MENUCTL header, MENUPRF user number, DAT508/DAT507 date
  +-- SCR01 loop         : SCRN1 browse + command dispatch
  |     +-- Cmd03        : CALL SFC815 (mode M)
  |     +-- Cmd05        : EXSR PRINT -> CALL SBMPGM (SFC819)
  |     +-- Cmd07/Enter  : validation -> GETREC load
  |     +-- Cmd09        : create-new -> SCRN2
  +-- SCR02 loop         : SCRN2 maintenance + validation + save
  +-- Subroutines        : PRINT, INITV
  +-- Error table        : ERR,1..ERR,14
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

Identical in behaviour to STC904 (see S411 documentation): browse or search to locate a
band; load with Cmd07 (lock/existence/in-effect handling); add new bands with full
validation and clash checks; update only future-dated bands (key parts immutable);
display-only for in-effect bands; batch listing on demand via SFC819.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open SFC818] --> B[Read screen header from MENUCTL]
    B --> C[Resolve user number from MENUPRF]
    C --> D[Get system date via DAT508 and DAT507]
    D --> E[SCRN1 browse: show band by effective date and hours from]
    E --> F{User action}
    F -->|Roll keys| E
    F -->|Cmd03| G[CALL SFC815 mode M]
    G --> H{Selection returned}
    H -->|zero| E
    H -->|picked| I[Copy date and hours to screen] --> E
    F -->|Cmd05| J[CALL SBMPGM with SFC819] --> E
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
| Create vs update | create-new flag | WRITE (full + create audit) vs UPDATE (partial + update audit) |
| Duplicate check (new only) | exact key exists | ERR,9 |
| Overlap check (new only) | any record overlaps date AND hours range | ERR,13 |
| End date rules | non-zero end date | valid, > start, >= system date |
| Cmd03 return | zero vs non-zero date | redisplay vs copy key parts |

---

## 7. State Transitions

| State | Definition | Actions Available |
|---|---|---|
| Future | start date > system date | full edit (Cmd07) |
| In effect | start date <= system date | display-only (Cmd24 offered but unhandled) |
| Closed | end date < system date (derived) | display-only via in-effect path; no explicit closed-state logic |

---

## 8. Business Rules

(Embedded from SFC818-Business-Rules-Wiki.md)

### BR-001: No CLP Wrapper -- Direct Call

No controller CLP; the menu job calls SFC818 directly. Authorisation is enforced by the
calling menu and IBM i object authority. No SGM580 or other authorisation call exists.

### BR-002: User Number Resolved from MENUPRF for Audit Stamping Only

The MENUPRF chain by user profile supplies the user number stamped on saves; zero when
no profile record exists. Audit tracking, not authorisation.

### BR-003: Browse by Effective Date + Working Hours From, with Wrap-around

Sequential browse; roll-down wraps to the highest key; key fields blank at the ends.

### BR-004: Effective Date Is Mandatory to Load or Save a Band

Zero effective date -> "Effectective Date must be entered." (source typo preserved).

### BR-005: Effective Date Must Be a Valid Date Within the Allowed Year Range

SGM525 format check and DAT506 year-range check, on SCRN1 and SCRN2.

### BR-006: Working Hours From Is Mandatory

Not zero on SCRN1 load and SCRN2 save; also a key part.

### BR-007: Cmd07 Requires an Existing Band

Exact-key existence required; otherwise ERR,10.

### BR-008: Locked Records Are Handled by the Shared Lock Handler

DEV500 with program SFC818, file SFCTPX, warning ERR,4; retry loop; '1' aborts.

### BR-009: In-Effect Bands Are Display-Only

Fields protected, Cmd07 suppressed, Cmd24 offered but unhandled.

### BR-010: Only Future-Dated Bands Can Be Updated

Update touches description, hours to, end date, rate + update audit only.

### BR-011: End Date Is Optional, but When Entered Must Be Valid and After Both the Effective Date and the System Date

ERR,11 / year range / ERR,12 / ERR,14.

### BR-012: Description Is Mandatory

ERR,8 when blank.

### BR-013: Working Hours To Is Mandatory and Must Be at Least Working Hours From

ERR,5 / ERR,6.

### BR-014: Token Rate Percentage Is Mandatory

ERR,7 when zero.

### BR-015: No Duplicate Key for a New Band

ERR,9 when the exact key exists.

### BR-016: No Overlapping Band (Date Range x Hours Range Clash Check)

Full-file scan; zero existing end date = 999999999; ERR,13 on clash.

### BR-017: Audit Fields Are Stamped on Every Save

Create: all six. Update: updated trio only.

### BR-018: Effective Date and Working Hours From Are Immutable Key Parts

No delete/re-key function in this module.

### BR-019: Cmd05 Submits the Batch Listing via SBMPGM / SFC819

Batch print of the full Licensee rate table.

### BR-020: Cmd03 Search Returns the Picked Band's Key Parts Only

SFC815 mode 'M'; key parts copied to SCRN1; Cmd07 still required.

### BR-021: Last-Updater Name Is Resolved from the School User Master

SCHUSR name lookup for the updater number.

---

## 9. User Stories

(Embedded from SFC818-User-Stories.md)

### Epic 1: Browse and Locate Rate Bands

**US-001 | Browse licensee teacher token rate bands with the roll keys**
As a school administration user I want to roll through the existing licensee teacher
token rate bands so that I can review the current Licensee/SAT incentive rate structure.
Acceptance criteria: SCRN1 shows effective date (labelled "Start Month") + hours from;
roll-up forward / roll-down wrap with blanks at the ends; DD/MM/YYYY display.

**US-002 | Search and pick an existing band (Cmd03)**
As a school administration user I want to search and pick a record so that I can load a
known band without typing its key values. Acceptance criteria: Cmd03 calls SFC815 mode
'M'; pick copies date + hours; zero return redisplays; Cmd07 still required.

### Epic 2: Maintain Rate Bands

**US-003 | Add a new licensee teacher token rate band (Cmd09)**
As a school administration user I want to define a new token incentive band for
Licensee/SAT teachers so that payroll applies the correct rate. Acceptance criteria:
Cmd09 clears fields; full validation; duplicate + overlap checks; audit stamping; return
to SCRN1.

**US-004 | Update a future-dated band (Cmd07)**
As a school administration user I want to amend a band not yet in effect. Acceptance
criteria: load with lock/existence handling; only future bands editable; update changes
description/hours-to/end-date/rate + update audit; key parts and created audit preserved.

**US-005 | View an in-effect band (display-only)**
As a school administration user I want to inspect a band in effect. Acceptance criteria:
protected fields; Cmd07 suppressed; Cmd24 offered but unhandled; updater name resolved.

### Epic 3: Reporting

**US-006 | Print the Licensee Teacher Token Incentive Rate List (Cmd05)**
As a school administration user I want a printed listing of the licensee rate table.
Acceptance criteria: Cmd05 calls SBMPGM with SFC819; batch prints every record.

---

## 9A. Embedded ERD (Business View)

(Embedded in full from SFC818-ERD.md)

> **Module:** Lic/SAT Teacher Token Rate Mtd (no CLP / SFC818)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SFCTPX, SFCTPXL1UF (logical), MENUCTL, MENUPRF, SCHUSR

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Licensee Teacher Token Pay Rate band | SFCTPX | SCSRC | Effective Date + Working Hours From (this module's KLIST); physical key layout not staged | Central -- browsed, written, updated |
| Licensee Rate Key View | SFCTPXL1UF (logical over SFCTPX) | SCSRC | Effective Date + Working Hours From | Keyed read path |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header/footer text |
| User Profile Access | MENUPRF | CTLSRC | User Profile (MENPRF) | Audit user number source |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM) | Updater name resolution |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LICENSEE_TOKEN_PAY_RATE {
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
    LICENSEE_TOKEN_PAY_RATE }o--|| USER_PROFILE_ACCESS : "audit stamped by user"
    LICENSEE_TOKEN_PAY_RATE }o--|| SCHOOL_USER : "updater name resolved from"
    SYSTEM_CONTROL ||--o{ LICENSEE_TOKEN_PAY_RATE : "screen header for"
    LICENSEE_TOKEN_PAY_RATE ||--|| LICENSEE_TOKEN_PAY_RATE : "keyed view SFCTPXL1UF"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Licensee Teacher Token Pay Rate band (SFCTPX)

Central data store; one record per Licensee/SAT incentive rate band. Read via
SFCTPXL1UF; written/updated on physical SFCTPX. Definitions not staged; fields inferred
from RPG usage. Full layout and physical key: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Effective Date | SFPSDT | Numeric 8,0 | Key part 1 | YYYYMMDD; SCRN1 label "Start Month" mismatch |
| Working Hours From | SFPFRH | Numeric 5,2 | Key part 2 | Hours lower bound |
| End Date | SFPEDT | Numeric 8,0 | -- | Zero = open |
| Working Hours To | SFPTOH | Numeric 5,2 | -- | >= hours from |
| Token Rate % | SFPRAT | Numeric 5,2 | -- | Not zero |
| Description | SFPDSC | Character 40 | -- | Mandatory |
| Created By | SFPDCI | Numeric 5,0 | -- | From MENUPRF |
| Created Time | SFPDCT | Numeric 6,0 | -- | HHMMSS |
| Created Date | SFPDCD | Numeric 8,0 | -- | YYYYMMDD |
| Updated By | SFPDUI | Numeric 5,0 | -- | Via SCHUSR |
| Updated Time | SFPDUT | Numeric 6,0 | -- | HHMMSS |
| Updated Date | SFPDUD | Numeric 8,0 | -- | YYYYMMDD |

#### 9A.3.2 System Control (MENUCTL)

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Not displayed directly |
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer line |

#### 9A.3.3 User Profile Access (MENUPRF)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | Chained with job user profile |
| Default Menu | MENDEF | Character 6 | -- | Not used |
| Default Job Desc | MENJBD | Character 10 | -- | Not used |
| Override Outq | MENPRQ | Character 10 | -- | Not used |
| Users Override Jobq | MENUJQ | Character 10 | -- | Not used |
| Default G/L Company | MENCMP | Numeric 3,0 | -- | Not used |
| User Number | MENUSR | Numeric 5,0 | -- | Stamped on saves |

#### 9A.3.4 School User Master (SCHUSR)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Chained with updated-by |
| User Name | SCHNAM | Character 30 | -- | Display name |
| Remaining fields | SCHPAS, SCHCDT, SCHCTI, SCHCID, SCHUDT, SCHUTI, SCHUID | -- | -- | Not used |

### 9A.4 Relationship Descriptions

| ID | From | To | Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Licensee Rate band | Key View | SFCTPX -> SFCTPXL1UF | One-to-one (view) | Confirmed name, layout unconfirmed | Keyed reads |
| R-002 | Licensee Rate band | User Profile Access | SFCTPX -> MENUPRF | Many-to-one, audit | Confirmed | Audit user number |
| R-003 | Licensee Rate band | School User Master | SFCTPX -> SCHUSR | Many-to-one, read | Confirmed | Updater name |
| R-004 | Licensee Rate band | System Control | SFCTPX -> MENUCTL | n/a | Confirmed | Header/footer |
| R-005 | Licensee Rate band | Licensee Rate band | SFCTPX self | Overlap check | Confirmed | No date x hours overlap for new bands |

### 9A.5 Key Design Notes

- Line-for-line clone of STC904 (S411); independent tables per teacher category.
- 2-part lookup key; overlap check forbids overlapping bands.
- Zero end date = open band (999999999 in clash scan).
- Key immutability; audit stamping create/update trios.
- Runtime date conversion via DAT507.
- SCRN1 label "Start Month" attached to the date field (cosmetic).

### 9A.6 Known Gaps and Migration Notes

- SFCTPX / SFCTPXL1UF not staged.
- Cmd24 dead key.
- No referential integrity.
- Inherited lock warning text.
- Date utility dependencies (DAT508, DAT507, SGM525, DAT506).

---

## 10. Validation Rules

| # | Field / Action | Rule | Error |
|---|---|---|---|
| V1 | Effective Date | Not zero | ERR,1 |
| V2 | Effective Date | Valid DDMMYYYY | ERR,2 |
| V3 | Effective Date | Year range | utility message |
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
| V14 | New band | No overlap | ERR,13 |
| V15 | Cmd07 load | Band must exist | ERR,10 |

---

## 11. Business Objects

| Object | Type | Role |
|---|---|---|
| Licensee Teacher Token Pay Rate band | Database record (SFCTPX) | The maintained entity |
| Rate band | Business concept | Date range + hours range + percentage |
| In-effect band | Derived state | Read-only |
| Clash | Business rule outcome | Overlapping band rejected |
| Audit stamp | Data pattern | User/time/date on save |

---

## 12. Database Analysis

### 12.1 Licensee Teacher Token Pay Rate (SFCTPX, read via SFCTPXL1UF)

- Keyed read + add capability on the logical; browse via SETOF/READ and SETGT *HIVAL/
  READP; load/save via CHAIN on the KLIST; clash scan via SETLL *LOVAL + READ; WRITE /
  UPDATE on physical SFCTPX.
- Field layout: see 9A.3.1 (inferred; definitions not staged).

### 12.2 System Control (MENUCTL)

Chain key 1; CTLCTR / CTLSCR. Read-only.

### 12.3 User Profile Access (MENUPRF)

Chain on user profile; MENUSR read. Read-only.

### 12.4 School User Master (SCHUSR)

Chain on SCHNUM = updated-by; SCHNAM read. Read-only.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LICENSEE_TOKEN_PAY_RATE {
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
    LICENSEE_TOKEN_PAY_RATE }o--|| USER_PROFILE_ACCESS : "audit stamped by user"
    LICENSEE_TOKEN_PAY_RATE }o--|| SCHOOL_USER : "updater name resolved from"
    SYSTEM_CONTROL ||--o{ LICENSEE_TOKEN_PAY_RATE : "screen header for"
    LICENSEE_TOKEN_PAY_RATE ||--|| LICENSEE_TOKEN_PAY_RATE : "keyed view SFCTPXL1UF"
```

---

## 13. Data Flow

1. User profile -> MENUPRF -> user number -> audit fields.
2. System clock -> DAT508 -> DAT507 -> YMD system date -> comparisons + audit dates.
3. Screen input -> DAT507 -> SFCTPX fields.
4. SFCTPX -> DAT507 -> screen display.
5. Updated-by number -> SCHUSR -> name display.
6. Cmd03 -> SFC815 -> key parts -> SCRN1.
7. Cmd05 -> SBMPGM -> SFC819 -> batch listing of SFCTPX.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Browse (Licensee Teacher Token Incentive - Mtd)

| Field | Business Meaning | Input/Output |
|---|---|---|
| System header | Centred system name | Output |
| Date / Time | Screen date and clock | Output |
| "Start Month" field | Effective date (8-digit date despite the label) | Input (key part) |
| Working Hrs From | Hours lower bound | Input (key part) |
| Error line | Validation / lock messages | Output |
| Command lines | Cmd01/03/05/07/09 | Command |

### 14.2 SCRN2 -- Maintenance (Licensee Teacher Token Incentive - Mtd)

| Field | Business Meaning | Input/Output |
|---|---|---|
| Description | 40-char description | Input (mandatory) |
| Effective Date | Start date | Input for new; protected when in effect |
| End Date | End date (blank = open) | Input |
| Working Hrs From | Lower bound | Input for new; protected when in effect |
| Working Hrs To | Upper bound | Input |
| Token % | Percentage | Input |
| Last Updated By / Date / Time | Audit | Output |

---

## 15. Reports

No interactive report. Cmd05 submits SFC819 via SBMPGM (module S418 documentation).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Parameters | Purpose | Availability |
|---|---|---|---|---|
| SFC818 | DAT508 | date field | Screen date with century | Available (staged _SUBPROGRAMS) |
| SFC818 | DAT507 | dates, forms | DMY <-> YMD | Available (CTLSRC) |
| SFC818 | SGM525 | date, flag | DDMMYYYY validity | Available (staged _SUBPROGRAMS) |
| SFC818 | DAT506 | date, flag, message | Year range | Available (staged _SUBPROGRAMS) |
| SFC818 | DEV500 | key, program, file, cmdkey, message | Lock handler | Available (CTLSRC) |
| SFC818 | SFC815 | start date, hours from, mode 'M' | Search / pick | Available (staged SFC815 folder) |
| SFC818 | SBMPGM | 'SFC819' | Batch print submit | Available (CTLSRC) |

### 16.2 Display Files

| File | Formats | Purpose |
|---|---|---|
| SFC818FM | SCRN1, SCRN2 | Browse + maintenance |

---

## 17. Error Handling

- ERR,1..ERR,14 table displayed on the screen error line via indicators 21-26.
- DEV500 lock handler with retry loop.
- No logging or message-queue handling.
- Lock warning text inherited from another module (ERR,4).

---

## 18. Security

- No CLP wrapper; no authorisation call.
- Access = menu configuration + IBM i object authority.
- MENUPRF lookup is audit tracking only.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu job] --> SFC818[SFC818 Lic-SAT Teacher Token Rate Mtd]
    SFC818 --> DAT508[DAT508 date with century]
    SFC818 --> DAT507[DAT507 date conversion]
    SFC818 --> SGM525[SGM525 date validity]
    SFC818 --> DAT506[DAT506 year range]
    SFC818 --> DEV500[DEV500 lock handler]
    SFC818 --> SFC815[SFC815 rate search mode M]
    SFC818 --> SBMPGM[SBMPGM batch submit]
    SBMPGM --> SFC819[SFC819 batch listing]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu job | Calls SFC818 directly (no CLP) |
| 1 | SFC818 | This module |
| 2 | DAT508, DAT507, SGM525, DAT506, DEV500, SFC815, SBMPGM | Utilities + search + batch submit |
| 3 | SFC819 (via SBMPGM batch job) | Licensee rate listing print |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SFC818R[SFC818.RPG] --> DSPF[SFC818FM.DSPF]
    SFC818R --> PF1[SFCTPX via SFCTPXL1UF]
    SFC818R --> PF2[MENUCTL]
    SFC818R --> PF3[MENUPRF]
    SFC818R --> PF4[SCHUSR]
    SFC818R --> U1[DAT508 / DAT507 / SGM525 / DAT506]
    SFC818R --> U2[DEV500]
    SFC818R --> P1[SFC815 search]
    SFC818R --> P2[SBMPGM -> SFC819 print]
```

---

## 21. Logical Architecture

Single-program OPM RPG architecture, identical in shape to STC904: one interactive
program owns both screens, validation, and file access for the Licensee rate table;
search and printing are delegated. No ILE, no SQL.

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

- 515-line OPM RPG clone of STC904; nested indicator-guarded DO groups; six error
  indicators multiplexed across two screens.

### 23.2 Notable Patterns

- MENUPRF-as-audit pattern; DEV500 retry loop; zero end date = 999999999 in clash scan;
  full-file overlap scan per save.
- Program-level duplication: SFC818 vs STC904 maintenance burden (two sources to change
  for any behavioural fix).

### 23.3 Missing Documentation

- SFCTPX / SFCTPXL1UF definitions not staged.
- Menu option number not confirmed.
- Intended Cmd24 behaviour undocumented and unimplemented.

### 23.4 Commented-out / removed code

- No commented-out code blocks (column 7 '-') found in SFC818.RPG.
- Stale comment "CMD 05" on the Cmd03 (KC) block -- copy/paste artefact in the comment
  column only (inherited from STC904).
- SCRN1 label "Start Month.....:" is attached to the 8-digit effective date field
  (label/field mismatch inherited into the clone).
- ERR,4 lock warning text inherited from an unrelated module (LMS course id).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Availability |
|---|---|---|
| SFCTPX | PF (Licensee Teacher Token Pay Table) | Not found (not staged) |
| SFCTPXL1UF | LF (keyed view over SFCTPX) | Not found (not staged) |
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
| SFC815 | Available (staged SFC815_LIC_SAT_Teacher_Token_Pay_Rate_Enq) |
| SBMPGM | Available (CTLSRC) |
| SFC819 | Available (staged SFC819_Print_New_Fee_Req_Payment_OS_List_LIC_SAT) |

### A.3 Display Files

| File | Availability |
|---|---|
| SFC818FM | Available (staged locally) |

### A.4 Printer Files

None used directly (printing delegated to SFC819).

### A.5 Summary

- 5 database files (2 not staged), 8 called programs (all available), 1 display file.
- No CLP wrapper; no authorisation program called.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SFC818.RPG | 515 | 01_SOURCE_FILE\SFC818_LIC_SAT_Teacher_Token_Rate_Mtd\SFC818.RPG |
| SFC818FM.DSPF | 162 | 01_SOURCE_FILE\SFC818_LIC_SAT_Teacher_Token_Rate_Mtd\SFC818FM.DSPF |

Full text in the staged source folder above.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 1.0 | December 2026 | Initial analysis |
| 2.0 | December 2026 | Business View v2 document standard; md-only batch S401-S450 |

---

## Appendix D: Program Call Matrix

### D.1 SFC818.RPG

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DAT508 | Screen date with century | _SUBPROGRAMS\DAT508.rpg |
| DAT507 | DMY <-> YMD conversion | _SUBPROGRAMS\DAT507.rpg |
| SGM525 | DDMMYYYY validity | _SUBPROGRAMS\SGM525.rpg |
| DAT506 | Year-range validity | _SUBPROGRAMS\DAT506.rpg |
| DEV500 | Record-lock handler | _SUBPROGRAMS\DEV500.rpg |
| SFC815 | Cmd03 search (mode 'M') | SFC815_LIC_SAT_Teacher_Token_Pay_Rate_Enq\ |
| SBMPGM | Cmd05 batch submit ('SFC819') | Not staged (Available, CTLSRC) |

---

*End of SFC818 Complete Functional Specification -- Business View v2.0*