# SXM659 -- Examiner Fee Rate Maintenance
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.1 and Section 9A |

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

The Examiner Fee Rate Maintenance module (S493) lets authorised School Users maintain
the examiner fee rates held per exam grade. The controller (SXM659CL) performs a School
User (SGM580) authentication check with minimum access level 1 before launching the
programme. From a search screen the user locates an existing fee-rate record (grade
code + fee start date, with search helpers: the Examiner Fee Rate search screen SXM657
in maintenance mode, the Exam Grade search screen SXM508, and roll-key stepping), then
changes it (Cmd07 Accept), adds a new one (Cmd09), or deletes a future-dated one
(Cmd24). All saves are validated (grade existence, date validity via SGM525, end-date
ordering, fee type against business table SXFTYP, non-zero amount, and Add-mode
date-range clash protection) and audit-stamped with the signed-on user's number (from
MENUPRF), the system date, and the system time.

The central file (SXMERF) and the grade master (SGMGRD) are not staged.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SXM659CL.CLP | 01_SOURCE_FILE\SXM659_Examiner_Fee_Rate_Maintenance\ | Controller (auth + launch) |
| SXM659.RPG | same folder | Main program |
| SXM659FM.DSPF | same folder | Display file (SCRN1/SCRN2) |

### 1.2 Scope

In scope: authentication gate, search/entry screen, maintenance detail screen, add /
change / delete of fee-rate records, validation, audit stamping, search integrations
(SXM657, SXM508). Out of scope: full SXMERF/SGMGRD layouts (not staged), the internal
behaviour of the called search programs (documented in their own modules).

---

## 2. Program Overview

### 2.1 SXM659CL (Controller, CLP)

Retrieves the user profile (RTVUSRPRF), calls SGM580 with 'SCH', the user profile,
MINLVL=1, the internal user number, the user level, PRGNM='SXM659', the cancel code,
school number, and special level. If the returned cancel code is not 'OK', the program
ends. Otherwise SXM659 is called (no parameters).

### 2.2 SXM659 (RPG)

Program header: created/modified 02 Nov 2015 TAYLH; change line 280716 "Update date -
sys date" (the save-time audit date switched to the system date). OPM RPG with a
workstation file (SXM659FM), a 20-element error-message array, one subroutine
(GETERF), and a key list FEEKEY (Grade Number + Effective Date). Opens MENUCTL,
MENUPRF, SGMGRD (record format renamed EXMGRD), SGMGRDL1 (declared; no operation
visible), SCHUSR -- all input -- and SXMERF for update (add/change/delete).

### 2.3 SXM659FM (Display File)

Two record formats: SCRN1 (search / entry screen: grade code, resolved grade number,
grade description, rate start date; keys Cmd01/03/04/07/09; ROLLUP/ROLLDOWN keys
bound to indicators 88/89) and SCRN2 (fee rate maintenance detail: grade, start/end
dates, amount, type with description, create/update audit lines shown only in change
mode; keys Cmd01/07/24).

---

## 3. Functional Specification

### 3.1 Authentication Gate

SXM659CL retrieves the IBM i user profile and calls SGM580 (School User authority
check) with program name 'SXM659' and minimum level 1. A non-'OK' result ends the
program silently.

### 3.2 Startup

SXM659 chains the signed-on profile in MENUPRF to obtain the internal user number
(0 when not found); reads the screen header/footer from MENUCTL; retrieves the current
system date with century via DAT508 and converts it to YYYYMMDD (system date) via
DAT507; sets mode indicators (Add=13, allow-delete=14, allow-change=15 all on
initially); and opens SCRN1 with cleared search fields.

### 3.3 Search Screen (SCRN1)

- **Enter / Cmd07:** validates grade code (proceeding to SCRN2 requires Cmd07, the Accept key) (not blank; exists in SGMGRD -- fills number and
  description), start date (not blank; valid date via SGM525), then requires the
  fee-rate record (grade + start date) to exist. On success the record is loaded
  (GETERF) and SCRN2 opens in change mode. Any failure shows its error and redisplays
  SCRN1.
- **Cmd03 (Srch Examiner Fee):** calls SXM657 with grade 0, date 0, flag 'M'. A
  returned grade number opens SCRN2 on that record; a zero return redisplays SCRN1.
- **Cmd04 (Srch Exam Grade):** calls SXM508; a returned grade name that exists in
  SGMGRD fills the code, description, and numeric grade number.
- **Cmd09 (Add):** clears all fields and audit displays, sets Add mode, opens a blank
  SCRN2.
- **Roll up / Roll down (indicators 88/89):** step to the previous/next fee-rate
  record in file order (wrapping at boundaries), reposition SCRN1 on that record's
  grade and start date.
- **Cmd01:** end the program.

### 3.4 Maintenance Detail Screen (SCRN2)

Shows grade code (protected in change mode), start and end dates, fee amount, fee type
with description ('?' inserts the first valid SXFTYP value via TBLF03), and -- in
change mode -- Create By (user name)/Date/Time and Update By/Date/Time lines.

- **Cmd07 (Accept):** re-validates everything (grade, dates, SGM525 date checks, end
  >= start, Add-mode clash scan, type via TBLF04, non-zero amount), then chains FEEKEY:
  found -> UPDATE; not found -> WRITE (new). Audit: user number from MENUPRF, system
  date, system time. Then clears fields and returns to SCRN1.
- **Cmd24 (Delete):** active only in change mode for future-dated records; chains
  FEEKEY and deletes when the stored effective date is after today; returns to SCRN1.
- **Cmd01:** back to SCRN1.

### 3.5 Record Loading Subroutine (GETERF)

Chains FEEKEY. When found: Add mode off; allow-delete on only when the effective date
is after today; allow-change on when the record is future-dated or its end date is
after today or open (0); loads amount, type (+ description via TBLF04), dates
(converted to DD/MM/YYYY), and audit fields (user numbers resolved to names via
SCHUSR). Fills grade name/description from SGMGRD (cleared when the grade is missing).

---

## 4. Logical Application Structure

Single-program module with two screens and one subroutine:

- Mainline: command dispatch on SCRN1 (Enter validation, Cmd01/03/04/09, roll keys
  88/89) and on SCRN2 (Enter validation + save, Cmd01/07/24).
- GETERF: record load, mode-indicator computation, description/audit resolution.
- External calls: SXM657 (fee search), SXM508 (grade search), SGM525 (date format),
  TBLF03/TBLF04 (SXFTYP table), DAT507/DAT508 (dates).

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. SXM659CL performs the SGM580 School User check (minimum level 1); on failure the
   program ends silently.
2. SCRN1 is the search/entry screen: type a grade code and fee start date and press Cmd07 (Accept) to change an existing record, use Cmd03/Cmd04/roll keys to find one, or press
   Cmd09 to add.
3. SCRN2 shows the record with audit trail; Cmd07 validates and saves (update or add
   with full audit stamp), Cmd24 deletes future-dated records, Cmd01 returns.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Examiner Fee Rate Maintenance] --> B{SGM580 School User check, minimum level 1, program SXM659}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM659 called, SCRN1 search screen opens]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd03 fee search --> G[SXM657 maintenance mode pick or cancel] --> E
    E -- Cmd04 grade search --> H[SXM508 grade pick fills code, name, number] --> E
    E -- Roll up or down --> I[Step to adjacent fee rate record, reposition] --> E
    E -- Cmd09 Add --> J[Clear all fields, open blank SCRN2 in add mode]
    E -- Cmd07 Accept with grade and start date --> K{Grade exists and record exists?}
    K -- no --> L[Error: grade not exist or record not exist] --> E
    K -- yes --> M[Load record, open SCRN2 in change mode]
    J --> N{User action on SCRN2}
    M --> N
    N -- Cmd01 --> D
    N -- Cmd24 Delete --> O{Effective date after today?}
    O -- yes --> P[Delete record, return to SCRN1]
    O -- no --> D
    N -- Cmd07 Accept --> Q[Validate grade, dates, type, amount, clash check in add mode]
    Q -- any failure --> R[Show error message, stay on SCRN2] --> N
    Q -- valid --> S[Update existing or Write new record with audit stamp]
    S --> T[Clear fields, return to SCRN1] --> E
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Auth gate | SGM580 cancel code = 'OK' | Launch SXM659, else end silently |
| Cmd07 on SCRN1 | Record for grade + start date exists | Load and open SCRN2 (change), else ERR,3 |
| Save path | FEEKEY chain result | Found -> UPDATE; not found -> WRITE (new) |
| Delete eligibility | Stored effective date > system date | DELETE, else no-op |
| Allow-change indicator | Record future-dated OR end date > today OR end date = 0 | End date field editable |
| Add-mode clash scan | Add mode on | Scan grade's records: open-ended -> ERR,11; range clash -> ERR,12 |
| Type help | Type field = '?' | TBLF03 inserts first SXFTYP value |
| Roll wrap | End of file (roll up) / start of file (roll down) | Restart from first / last record |

---

## 7. State Transitions

Fee-rate records move through states driven by their dates (module actions in
brackets):

- **Future** (effective date > today): [change] amounts/dates; [delete] via Cmd24.
- **Active** (effective date <= today, end date >= today or open): [change] amount and
  type; end date protected; [no delete].
- **Closed** (end date in the past): view-only in this module (end date and delete
  protected).

Screen states: SCRN1 (search/entry) <-> SCRN2 (change mode / add mode).

---

## 8. Business Rules

### BR-001: School User Authentication Required

Only registered School Users with access level 1 or higher can open this module. The
controller retrieves the IBM i user profile and calls SGM580 with the program name
'SXM659' and minimum level 1 before launching SXM659. If the check fails, the program
ends silently.

Source: SXM659CL.CLP lines 12, 19-22 (RTVUSRPRF, CALL SGM580 'SCH', MINLVL=1,
PRGNM='SXM659', IF &CANCOD *NE 'OK' GOTO END).

### BR-002: Signed-on User Number Stamped on Every Write

At startup the program looks up the signed-on user profile in the Menu User Profile
file; when found, the user number is taken from that record and used as the Created By
/ Updated By value on every save. When the profile is not found, the user number
defaults to 0.

Source: SXM659.RPG lines 35-37 (QUSER CHAIN MENUPRF 97; N97 Z-ADDMENUSR INUSR# 50;
97 Z-ADD0 INUSR#), lines 435, 447, 450.

### BR-003: Adding a Fee Rate Requires Cmd09; Enter on the Search Screen Changes an Existing Record

Proceeding from the search screen (SCRN1) with Cmd07 (Accept) requires the fee-rate record for the
entered grade + start date to already exist; if it does not, the program shows
"Examiner Fee Record not exist, please check." and reloads the screen. A new fee rate
can only be started with Cmd09 (Add), which clears the grade, dates, amount, type, and
all audit fields and opens the blank detail screen.

Source: SXM659.RPG lines 223-235, lines 110-130.

### BR-004: Exam Grade Code Validation

The Exam Grade Code must not be blank ("Exam Grade Code must not be blank."), and it
must exist in the Exam Grade Master ("Exam Grade Code is not exist, please check.").
When found, the numeric grade number and grade description are filled in from the
master.

Source: SXM659.RPG lines 176-195, lines 265-282.

### BR-005: Fee Start Date Must Not Be Blank and Must Be a Valid Date

The fee-rate start date must not be blank. The date is then format-checked by SGM525
(valid DD/MM/YYYY, including leap-year day counts); an invalid date is rejected. On the
search screen the rejection message is "Fee Record already exist, <ADD> is not allow,
please check." (message/condition mismatch in source, see Section 23.4); on the detail
screen it is "Invalid Date key in, please check."

Source: SXM659.RPG lines 197-213, lines 284-299; _SUBPROGRAMS\SGM525.rpg.

### BR-006: End Date Optional; If Given It Must Be Valid and Not Before the Start Date

The fee end date may be blank (stored as 0 = open-ended). If entered, it is
format-checked by SGM525 and must not be earlier than the fee start date ("End Date
must be later than Start Date, please check."). A former validation that required the
end date to be the current or a future date was commented out of the source in 2016
(message ERR,9 is no longer triggered).

Source: SXM659.RPG lines 309-345 (commented-out block lines 332-336, "22016C***").

### BR-007: Date-Range Clash Protection When Adding

In Add mode the program scans every fee-rate record of the same grade. An add is
rejected when an existing record for the grade is open-ended ("Active Examiner Fee
Rate record exist.") or when the new start/end date range clashes with an existing
record's range ("New Examiner Fee Rate record clash with existing rec."). An open-ended
end date (0) is treated as 99999999. Change mode does not run the clash scan in the
staged source.

Source: SXM659.RPG lines 347-375.

### BR-008: Fee Type Must Be a Valid Entry of Business Table SXFTYP

The Fee Rate Type must not be blank. The user may type '?' to have the first valid type
value of business table SXFTYP inserted (TBLF03), and the typed value is then checked
against the table via TBLF04; an unknown type is rejected ("Type is not valid."). The
matching type description is shown beside the field.

Source: SXM659.RPG lines 377-412.

### BR-009: Examiner Fee Amount Must Not Be Zero

The Examiner Fee Rate amount must not be zero ("Examiner Fee Amount must not be zero,
please check.").

Source: SXM659.RPG lines 414-419.

### BR-010: Save Writes or Updates With Full Audit Stamp

On Cmd07 (Accept) the program chains the record on grade + effective date: when the
record exists it is UPDATED (fee amount, type, end date, updated-by/date/time); when it
does not exist it is WRITTEN as a new record (all fields plus created-by/date/time and
updated-by/date/time). The audit date is the current system date, the audit time is the
current system time, and the audit user is the signed-on user number from BR-002.
(Modification of 28 Jul 2016: the update date is stamped with the system date.) After a
successful save the screen fields are cleared and the program returns to the search
screen.

Source: SXM659.RPG lines 423-464 (change tag "28076C": Z-ADDWSYSDT SXFUDT replaces the
commented-out Z-ADDOTDATE line).

### BR-011: Delete Only for Future-Dated Records via Cmd24

Cmd24 (Delete) is only active in change mode and only when the loaded record's
effective date is after today. The program chains the record and, when its stored
effective date is greater than the current system date, deletes it; otherwise nothing
is deleted. After the attempt the program returns to the search screen.

Source: SXM659.RPG lines 253-263, lines 471-484.

### BR-012: Field Protection Reflects Record Status

The detail screen protects fields according to mode and record status: in change mode
the Exam Grade Code cannot be re-keyed (Add mode only); the End Date is protected unless
the record is future-dated or still open/active; Delete (Cmd24) is only offered when
the record is future-dated. Records effective today or earlier and closed can be viewed
but not deleted, and their end date cannot be changed.

Source: SXM659.RPG lines 52, 112, 471-484; SXM659FM.DSPF lines 131-160, 178.

### BR-013: Search Helpers -- Fee Search and Grade Search

Cmd03 calls the Examiner Fee Rate Enquiry program (SXM657) in maintenance mode (flag
'M'), which returns the picked grade number and fee-rate effective date; when nothing
is picked the search screen is simply re-displayed. Cmd04 calls the Exam Grade Enquiry
program (SXM508); when a grade name is returned and exists in the Exam Grade Master,
the description and numeric grade number are filled in.

Source: SXM659.RPG lines 67-94, lines 96-107.

### BR-014: Roll Keys Step Through Fee-Rate Records

The Roll up / Roll down keys move the search screen to the previous / next fee-rate
record in file order, wrapping to the end / beginning of the file at the boundaries.
The screen is repositioned on that record's grade (with name/description from the Exam
Grade Master) and start date.

Source: SXM659.RPG lines 132-152, lines 154-173; SXM659FM.DSPF lines 9-10.

### BR-015: Date Display Conversion

Dates are stored as YYYYMMDD numerics and displayed as DD/MM/YYYY; all conversions run
through the shared date utility DAT507 (and DAT508 for the current system date with
century shown at the top of each screen).

Source: SXM659.RPG lines 41-50, 85-90, 145-150, 215-221, 301-328, 506-536.

---

## 9. User Stories

### US-001 | Secure Access to the Examiner Fee Rate Maintenance

**As a** Examination Administration user, **I want to** have my School User registration
verified before the maintenance screen opens, **so that** only authorised users can
change examiner fee data.

Acceptance criteria:
- Given I select the menu option, when the system runs SXM659CL, then the controller
  retrieves my user profile and calls SGM580 with program name 'SXM659' and minimum
  access level 1.
- Given my registration passes (result 'OK'), then SXM659 is called and SCRN1 opens.
- Given my registration fails, then the program ends silently with no screen shown.
- Given the access level: hardcoded at 1 in the controller.

**Business Rules Covered:** BR-001

### US-002 | Locate an Existing Fee Rate

**As a** Examination Administration user, **I want to** find the fee-rate record I want
to work on using several helpers, **so that** I can reach it without knowing exact file
keys.

Acceptance criteria:
- Given I type a grade code and start date and press Cmd07 (Accept): grade validated (not blank,
  exists), date validated, record must exist; on success SCRN2 opens in change mode.
- Given Cmd03: SXM657 (maintenance mode) opens; a pick returns grade number + effective
  date and opens SCRN2; cancel returns to SCRN1.
- Given Cmd04: SXM508 opens; a grade pick fills name, description, and number.
- Given Roll up / Roll down: SCRN1 steps to the adjacent fee-rate record (wrapping).

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-013, BR-014

### US-003 | Change an Existing Fee Rate

**As a** Examination Administration user, **I want to** change the fee amount, end
date, or type of an existing fee rate, **so that** examiner fees stay current.

Acceptance criteria:
- Given change mode: grade code protected; end date protected unless the record is
  future-dated or still open/active.
- Given Cmd07: re-validation runs, then the record is UPDATED.
- Given the save succeeds: audit stamped with my user number, system date, system time;
  fields clear and return to SCRN1.
- Given any validation fails: error shown, nothing saved.

**Business Rules Covered:** BR-002, BR-004, BR-005, BR-006, BR-008, BR-009, BR-010, BR-012

### US-004 | Add a New Fee Rate with Clash Protection

**As a** Examination Administration user, **I want to** start a new fee rate for a
grade with protection against overlaps, **so that** a grade never carries two
conflicting active fee rates.

Acceptance criteria:
- Given Cmd09: all fields cleared; SCRN2 opens in Add mode with the grade code
  enterable.
- Given Cmd07: grade, dates, end-date ordering, type ('?' help from SXFTYP), and
  non-zero amount validated.
- Given Add mode: open-ended existing record -> "Active Examiner Fee Rate record
  exist."; range clash -> "New Examiner Fee Rate record clash with existing rec."
  (open end date treated as 99999999).
- Given the save succeeds: new record written with full audit stamps; return to SCRN1.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-005, BR-006, BR-007, BR-008, BR-009, BR-010

### US-005 | Delete a Future-Dated Fee Rate

**As a** Examination Administration user, **I want to** delete a fee rate that has not
started yet, **so that** wrongly keyed future rates do not affect payment.

Acceptance criteria:
- Given a future-dated record: Cmd24 is offered.
- Given Cmd24: the record is deleted (stored effective date > today) and SCRN1
  reopens.
- Given a record effective today or earlier: delete is inactive; nothing is deleted.

**Business Rules Covered:** BR-011, BR-012

---

## 9A. Embedded ERD (Business View)

> **Module:** Examiner Fee Rate Maintenance (SXM659CL / SXM659)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMERF, SGMGRD, SGMGRDL1, SCHUSR, MENUCTL, MENUPRF
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

### 9A.1 Entity Overview

Six database files are accessed by the SXM659 module. The central entity is the
**Examiner Fee Rate** (SXMERF), which is read, added, changed, and deleted. The other
files are reference masters used for grade lookup, user-name and user-number
resolution, and screen headers.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examiner Fee Rate | SXMERF | Unable to determine from source code (not staged) | 2-part: Grade Number + Effective Date | Central -- loaded, added, changed, deleted on the full key; roll keys read adjacent records |
| Exam Grade Master | SGMGRD | Not staged | Grade Code (inferred from chained usage) | Grade validation; supplies Grade Number, Grade Name, Grade Description |
| Exam Grade Lookup View | SGMGRDL1 | Not staged | Unable to determine from source code | Declared input; no operation visible in the staged program body |
| School User Master | SCHUSR | Staged in _SUBPROGRAMS | School User Number | Create/Update By name resolution on the detail screen |
| Menu User Profile | MENUPRF | Staged in _SUBPROGRAMS | User Profile | Maps the signed-on IBM i profile to the internal User Number stamped on saves |
| System Control | MENUCTL | CTLSRC (staged in _SUBPROGRAMS) | Key 1 | Screen header and footer text |

### 9A.2 ERD Diagram

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attribute names are business terms.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAMINER_FEE_RATE {
        numeric GradeNumber FK
        numeric EffectiveDate
        numeric EndDate
        numeric FeeAmount
        string FeeType
        numeric CreateBy
        numeric CreateDate
        numeric CreateTime
        numeric UpdateBy
        numeric UpdateDate
        numeric UpdateTime
    }
    EXAM_GRADE_MASTER {
        string GradeCode PK
        numeric GradeNumber
        string GradeName
        string GradeDescription
    }
    SCHOOL_USER_MASTER {
        numeric SchoolUserNumber PK
        string SchoolUserName
    }
    MENU_USER_PROFILE {
        string UserProfile PK
        numeric UserNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAMINER_FEE_RATE }o--|| EXAM_GRADE_MASTER : "priced per exam grade"
    EXAMINER_FEE_RATE }o--o| SCHOOL_USER_MASTER : "created and updated by"
    MENU_USER_PROFILE ||--o{ EXAMINER_FEE_RATE : "audit user number from"
    SYSTEM_CONTROL ||--o{ EXAMINER_FEE_RATE : "screen header for"
```

### 9A.3 Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources. Only fields actually used by SXM659 are listed.

#### 9A.3.1 Examiner Fee Rate (SXMERF)

**Purpose:** The central data store. Each record holds one examiner fee rate for an
exam grade with a start (effective) date, an optional end date (0 = open-ended), a fee
amount, a fee type, and full create/update audit fields. Read, added, changed, and
deleted by this module.

> **Gap:** the SXMERF physical file source is not staged. The fields below are those
> provable from SXM659.RPG usage only. Full record layout: Unable to determine from
> source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SXFGRN | Numeric 6,0 (inferred) | Key 1 | References Exam Grade Master; roll keys position on it |
| Effective Date | SXFEDT | Numeric 8,0 | Key 2 | YYYYMMDD; the fee rate's start date; delete only when > today |
| End Date | SXFNDT | Numeric 8,0 | -- | 0 = open-ended; treated as 99999999 in clash checks |
| Fee Amount | SXFEEA | Numeric 7,2 (inferred) | -- | Must not be zero on save; edit field on SCRN2 |
| Fee Type | SXFTYP | Character 1 (inferred) | -- | Validated against business table SXFTYP |
| Created By | SXFCID | Numeric 5,0 (inferred) | -- | School User Number (INUSR#); resolved to a name |
| Created Date | SXFCDT | Numeric 8,0 (inferred) | -- | System date at add time |
| Created Time | SXFCTI | Numeric 6,0 (inferred) | -- | System time at add time |
| Updated By | SXFUID | Numeric 5,0 (inferred) | -- | School User Number (INUSR#); resolved to a name |
| Updated Date | SXFUDT | Numeric 8,0 (inferred) | -- | System date at save time (28 Jul 2016 change) |
| Updated Time | SXFUTI | Numeric 6,0 (inferred) | -- | System time at save time |

**Key design facts:**
- The record is addressed by Grade Number + Effective Date; one grade can hold several
  fee-rate records over time and multiple rate types.
- Add path: WRITE when the key is not found; change path: UPDATR when found.
- Delete path: only when the stored Effective Date is greater than the system date.
- Roll up/down: sequential READ/READP over SXMERF wrapping at file boundaries.

#### 9A.3.2 Exam Grade Master (SGMGRD)

**Purpose:** Register of exam grades. Read-only. Chained by the on-screen Exam Grade
Code to validate the grade and fill grade number, name, and description.

> **Gap:** the SGMGRD file source is not staged. The chain key is inferred to start
> with the grade code (the program chains the 8-character code, not the numeric number).
> Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | Unable to determine from source code | Character 8 (inferred) | Key part (inferred) | On-screen "Exam Grade Code" value; chain key |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | -- | Resolved numeric number (WXFGRN) |
| Grade Name | SXMGNM | Character 8 | -- | Shown on both screens |
| Grade Description | SXMGDS | Character 40 (inferred) | -- | Shown on both screens |
| Exam Number | SXMNUM | Numeric (inferred) | -- | Moved to a work field on the roll-key path; purpose beyond staging not provable |

#### 9A.3.3 Exam Grade Lookup View (SGMGRDL1)

**Purpose:** Declared as an input file in the staged source. No read or chain operation
on it is visible in the staged program body; its role is likely a leftover from an
earlier version. Unable to determine from source code.

#### 9A.3.4 School User Master (SCHUSR)

**Purpose:** Resolves Created By and Updated By user numbers to user names on the
detail screen. Read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School User Number | Unable to determine from source code | Numeric 5,0 (inferred) | PK (inferred) | Chain key from audit fields |
| School User Name | SCHNAM | Character 25-30 | -- | Displayed as Create By / Update By |

#### 9A.3.5 Menu User Profile (MENUPRF)

**Purpose:** Maps the signed-on IBM i user profile to the internal user number stamped
on every save. Read-only, keyed by user profile. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | Chained from the job's user profile (QUSER) |
| User Number | MENUSR | Numeric 5,0 | -- | Stamped as Created By / Updated By; 0 when profile not found |
| Default Menu | MENDEF | Character 6 | -- | Not used by this module |

#### 9A.3.6 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title. Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header |
| Screen Title | CTLSCR | Character 78 | Screen footer line |

### 9A.4 Relationship Descriptions

All relationships are **application-enforced only**. No database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examiner Fee Rate | Exam Grade Master | SXMERF -> SGMGRD | Many-to-one, read-only | Confirmed | Each fee rate references a Grade Number; the master supplies name and description and validates the grade code. |
| R-002 | Examiner Fee Rate | School User Master | SXMERF -> SCHUSR | Many-to-one (conditional), read-only | Confirmed | Created By and Updated By are resolved to user names on the detail screen. |
| R-003 | Menu User Profile | Examiner Fee Rate | MENUPRF -> SXMERF | One-to-many (audit source) | Confirmed | The signed-on profile's User Number is stamped into the audit fields on save. |
| R-004 | Examiner Fee Rate | System Control | SXMERF -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read at program startup. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| 2-part composite key | A fee rate is addressed by Grade Number + Effective Date; one grade can hold several rate records over time. |
| Add vs change on one screen | Cmd07 on SCRN1 requires an existing record (change); Cmd09 opens a blank Add form; save chains the key to decide UPDATE vs WRITE. |
| Clash protection is Add-mode only | The overlap/open-ended scan runs only when adding; editing dates does not re-run it. |
| Open-ended dates stored as zero | End Date 0 means open-ended; the clash check substitutes 99999999 so the record blocks overlaps indefinitely. |
| Delete guard | Cmd24 deletes only records whose stored Effective Date is after the system date. |
| Display dates converted at runtime | Stored dates are YYYYMMDD numerics; DAT507 converts to DD/MM/YYYY for display; SGM525 validates typed dates. |
| Audit stamping | Created and Updated By = MENUPRF user number (0 when unknown); dates = system date (YYYYMMDD); times = system time. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User registration | SGM580 with MINLVL=1 for program 'SXM659' | Program ends silently, no screen shown |
| V-002 | SCRN1/SCRN2 | Exam Grade Code | Not blank; must exist in Exam Grade Master | "Exam Grade Code must not be blank." / "Exam Grade Code is not exist, please check." |
| V-003 | SCRN1/SCRN2 | Fee start date | Not blank | "Examiner Fee Start Date must not be blank." |
| V-004 | SCRN1/SCRN2 | Start date value | Valid DD/MM/YYYY via SGM525 | SCRN1: "Fee Record already exist, <ADD> is not allow, please check." / SCRN2: "Invalid Date key in, please check." |
| V-005 | SCRN1 | Fee-rate record (grade + start date) | Must already exist (Cmd07 = change path) | "Examiner Fee Record not exist, please check." |
| V-006 | SCRN2 | End date (when entered) | Valid DD/MM/YYYY via SGM525; must not be before start date | "Invalid Date key in, please check." / "End Date must be later than Start Date, please check." |
| V-007 | SCRN2 (Add mode) | Existing records for the grade | No open-ended record; no date-range clash | "Active Examiner Fee Rate record exist." / "New Examiner Fee Rate record clash with existing rec." |
| V-008 | SCRN2 | Fee Rate Type | Not blank; valid value of business table SXFTYP | "Type is not valid." |
| V-009 | SCRN2 | Examiner Fee Amount | Not zero | "Examiner Fee Amount must not be zero, please check." |

---

## 11. Business Objects

| Object | Kind | Responsibility |
|---|---|---|
| SXM659CL | CL controller | Auth gate + launch |
| SXM659 | RPG program | All screen handling, validation, persistence |
| GETERF (subroutine) | Internal | Record load, mode indicators, description/audit resolution |
| FEEKEY (key list) | Internal | Grade Number + Effective Date composite key |
| ERR (array, 20x60) | Internal | Error message table (12 messages assigned) |

---

## 12. Database Analysis

### 12.1 SXMERF -- Examiner Fee Rate (primary)

Keyed physical file: Grade Number + Effective Date (composite, inferred from the FEEKEY
chain and the SETLL/READE roll-key usage). Opened for update (add/change/delete). Full
layout: Unable to determine from source code (source not staged).

> **Figure 4 -- ERD** (see Section 9A.2)
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

### 12.2 SGMGRD -- Exam Grade Master (read-only)

Chained by the on-screen grade code; supplies grade number, name, description. Layout
not staged.

### 12.3 SGMGRDL1 -- Exam Grade Lookup View (declared)

Declared input; no operation visible in the staged body.

### 12.4 SCHUSR -- School User Master (read-only)

Keyed by School User Number; supplies user names for the audit display. Staged in
_SUBPROGRAMS.

### 12.5 MENUPRF -- Menu User Profile (read-only)

Keyed by user profile (MENPRF, 10 chars); supplies User Number (MENUSR, 5,0) for the
audit stamp. Staged in _SUBPROGRAMS.

### 12.6 MENUCTL -- System Control (read-only)

Key 1; supplies CTLCTR (header) and CTLSCR (footer). Staged in _SUBPROGRAMS.

---

## 13. Data Flow

1. Menu -> SXM659CL -> SGM580 (auth) -> SXM659.
2. SXM659 -> MENUCTL (header), MENUPRF (user number), DAT508/DAT507 (system date).
3. SCRN1 Enter -> SGMGRD (grade validation) -> SXMERF (chain FEEKEY) -> GETERF load.
4. Cmd03 -> SXM657 (returns grade number + effective date in parameter fields).
5. Cmd04 -> SXM508 (returns grade name).
6. SCRN2 save -> SGM525 (dates), TBLF03/TBLF04 (SXFTYP), SXMERF UPDATE or WRITE.
7. Cmd24 -> SXMERF DELETE (future-dated records only).
8. GETERF -> SCHUSR (audit names), TBLF04 (type description), DAT507 (date display).

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Search / Entry Screen ("SXM659-1", "Examiner Fee Rate Maintenance")

| Field | Business meaning | Behaviour |
|---|---|---|
| Exam Grade Code | Grade to search/add | Enterable; blank or unknown code rejected on Enter |
| (resolved number) | Numeric grade number | Output, zero-suppressed; filled from SGMGRD |
| Grade Description | Grade description | Output; filled from SGMGRD |
| Rate Start Date | Fee-rate effective date (DD/MM/YYYY) | Enterable; required on Enter |
| Error line | Error message | Red output at row 19 |
| Date/Time | System date/time | Output from DAT508 / system |

Keys: Cmd01 Return, Cmd03 Srch Examiner Fee, Cmd04 Srch Exam Grade, Cmd07 Accept,
Cmd09 Add; Roll up / Roll down step through records.

### 14.2 SCRN2 -- Fee Rate Maintenance Detail ("SXM659-2")

| Field | Business meaning | Behaviour |
|---|---|---|
| Exam Grade Code | Grade | Enterable in Add mode only |
| (resolved number) | Numeric grade number | Output |
| Grade Description | Grade description | Output |
| Fee Rate Start Date | Effective date | Enterable per mode indicators |
| Fee Rate End Date | End date (blank = open-ended) | Protected unless record future-dated or still open/active |
| Examiner Fee Rate | Fee amount | Enterable; must not be zero |
| Fee Rate Type | Type code | Enterable; '?' inserts first valid SXFTYP value |
| (type description) | SXFTYP description | Output from TBLF04 |
| Create By/Date/Time | Create audit | Output only in change mode; name via SCHUSR |
| Update By/Date/Time | Update audit | Output only in change mode; name via SCHUSR |

Keys: Cmd01 Return, Cmd07 Accept, Cmd24 Delete (shown only in change mode with
allow-delete indicator on).

---

## 15. Reports

None. This module produces no printed output.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called From | Purpose | Availability |
|---|---|---|---|
| SXM657 | SXM659 (Cmd03) | Examiner Fee Rate search, maintenance mode 'M' (returns grade number + effective date) | Available (SCSRC) |
| SXM508 | SXM659 (Cmd04) | Exam Grade search (returns grade name) | Available (SCSRC) |
| SGM580 | SXM659CL | School User authentication (MINLVL=1, PRGNM='SXM659') | Available (SCSRC) |
| SGM525 | SXM659 | Date format validation (returns 'Y' when invalid) | Available (_SUBPROGRAMS) |
| TBLF03 | SXM659 | First value of business table SXFTYP ('?' help) | Available (MMSRC) |
| TBLF04 | SXM659 | SXFTYP value/description lookup | Available (MMSRC) |
| DAT507 | SXM659 | Date format conversion | Available (CTLSRC) |
| DAT508 | SXM659 | Current screen date with century | Available (_SUBPROGRAMS) |

### 16.2 Display Files

| File | Formats | Notes |
|---|---|---|
| SXM659FM | SCRN1, SCRN2 | Workstation file; ROLLUP(88)/ROLLDOWN(89) |

---

## 17. Error Handling

All validation failures write a message from the ERR array into the on-screen error
line and redisplay the current screen with the offending fields re-positioned (error
indicators 21-25, 28 drive field highlighting). No job log messages are issued by the
RPG. Authentication failure ends the controller silently.

| ID | Message Text | Trigger |
|---|---|---|
| ERR,1 | Exam Grade Code must not be blank. | Blank grade code on Enter |
| ERR,2 | Examiner Fee Start Date must not be blank. | Blank start date on Enter |
| ERR,3 | Examiner Fee Record not exist, please check. | SCRN1 Cmd07, record not found |
| ERR,4 | Invalid Date key in, please check. | Invalid date on SCRN2 |
| ERR,5 | End Date must be later than Start Date, please check. | End before start |
| ERR,6 | Fee Record already exist, <ADD> is not allow, please check. | Invalid start date on SCRN1 (mismatched message, see 23.4) |
| ERR,7 | Examiner Fee Amount must not be zero, please check. | Zero amount on save |
| ERR,8 | Exam Grade Code is not exist, please check. | Unknown grade code |
| ERR,9 | End Date must be current or future date. | Unused (validation commented out 2016) |
| ERR,10 | Type is not valid. | Blank/invalid fee type |
| ERR,11 | Active Examiner Fee Rate record exist. | Add: open-ended record exists for grade |
| ERR,12 | New Examiner Fee Rate record clash with existing rec. | Add: date range clash |

ERR,13 through ERR,20 are declared but never assigned.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580, MINLVL=1, PRGNM='SXM659' (SXM659CL) |
| Access level | Hardcoded in the controller; source change required to modify |
| Write authority | SXMERF opened for update; add/change/delete after the gate |
| Audit | Created/Updated By = MENUPRF user number (0 when unknown); system date/time stamps |
| Delete safeguard | Future-dated records only |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Examination Menu] --> CLP[SXM659CL controller]
    CLP --> AUTH[SGM580 School User auth check]
    CLP --> PGM[SXM659 main program]
    PGM --> FEE[SXM657 fee search, mode M]
    PGM --> GRD[SXM508 grade search]
    PGM --> DCHK[SGM525 date format check]
    PGM --> T3[TBLF03 table first value]
    PGM --> T4[TBLF04 table lookup]
    PGM --> D507[DAT507 date conversion]
    PGM --> D508[DAT508 screen date]
```

| Level | Program | Role |
|---|---|---|
| 0 | SXM659CL | Auth gate and launch |
| 1 | SXM659 | Main program |
| 2 | SXM657, SXM508, SGM525, TBLF03, TBLF04, DAT507, DAT508 | Callee utilities / search screens |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM659CL] --> PGM[SXM659]
    PGM --> DSPF[SXM659FM display file]
    PGM --> ERFD[(SXMERF examiner fee rate)]
    PGM --> GRDM[(SGMGRD exam grade master)]
    PGM --> LK1[(SGMGRDL1 declared only)]
    PGM --> USRM[(SCHUSR school user master)]
    PGM --> PROF[(MENUPRF menu user profile)]
    PGM --> CTRL[(MENUCTL system control)]
    PGM --> UTILS[SGM525, TBLF03, TBLF04, DAT507, DAT508]
    PGM --> SEARCHES[SXM657, SXM508]
    CLP --> AUTH[SGM580]
```

---

## 21. Logical Architecture

Presentation (SXM659FM, 2 screens) + single RPG program layer (dispatch, validation,
persistence) + shared utility layer (dates, tables, auth) + data layer (SXMERF primary,
five reference files). No batch processing, no spooled output.

---

## 22. Diagram Index

| Figure | File | Location |
|---|---|---|
| fig1_process_flow.jpg | diagrams/ | Section 5.2 (also BR wiki section 5) |
| fig2_component_graph.jpg | diagrams/ | Section 20 |
| fig3_call_hierarchy.jpg | diagrams/ | Section 19 |
| fig4_erd.jpg | diagrams/ | Sections 12.1 and 9A.2 (also ERD doc) |

---

## 23. Technical Observations

### 23.1 Code Complexity

- The Add-mode clash condition (lines 363-368) is a six-clause compound comparison of
  the new and existing date ranges; it is the most intricate logic in the program and
  should be re-derived carefully in any rewrite.
- Mode indicators (13 Add, 14 allow-delete, 15 allow-change) are set in three places
  (startup, Cmd09, GETERF) and drive both save behaviour and DDS field protection.

### 23.2 Notable Patterns

- Save decision by chain: one FEEKEY chain decides UPDATE vs WRITE (lines 425-451).
- Roll keys wrapped with end-of-file / high-value restarts (lines 132-173).
- '?'-triggered table help via TBLF03/TBLF04 -- a family-wide pattern.

### 23.3 Missing Documentation

- SXMERF and SGMGRD file definitions are not staged; key layouts are inferred from
  usage.
- SXM508's returned parameter layout is documented in the SXM508 module (S442).

### 23.4 Commented-out / removed code

- Lines 332-336 (change tag "22016C***"): the check "End Date must be >= Current Date"
  (ERR,9) was commented out in 2016. Past end dates are now accepted silently;
  ERR,9 remains declared but is never triggered.
- Line 434 (change tag "28076C***"): the update-date stamp was changed from the
  converted input date (OTDATE) to the system date (WSYSDT) on 28 Jul 2016.
- Message/condition mismatch: an invalid start date on SCRN1 (SGM525 flag 'Y') shows
  ERR,6 "Fee Record already exist, <ADD> is not allow, please check." -- the message
  text does not match the date-format condition. Documented as-is; not corrected.
- SGMGRDL1 is declared (F-spec line 14) but no operation on it is visible in the
  staged body.
- The proceed-from-SCRN1 guard `NKG GOTO START` (line 237) tests indicator KG, which is
  never set explicitly in the visible source. The adjacent comment `Cmd 07 - Accept` and
  the SCRN1 prompt `Cmd 07 = Accept` indicate Cmd07 sets it; the exact assignment mechanism:
  Unable to determine from source code.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Description | Availability |
|---|---|---|
| SXMERF | Examiner Fee Rate (primary, update) | Not found (not staged; usage confirms existence) |
| SGMGRD | Exam Grade Master | Not found (not staged; usage confirms existence) |
| SGMGRDL1 | Exam Grade Lookup View | Not found (declared only) |
| SCHUSR | School User Master | Available (_SUBPROGRAMS staged copy) |
| MENUPRF | Menu User Profile | Available (_SUBPROGRAMS staged copy) |
| MENUCTL | System Control | Available (CTLSRC; _SUBPROGRAMS staged copy) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SXM659CL | Controller | Available (staged) |
| SXM659 | Main program | Available (staged) |
| SXM657 | Fee search (mode M) | Available (SCSRC, staged) |
| SXM508 | Grade search | Available (SCSRC, staged) |
| SGM580 | School User auth | Available (SCSRC) |
| SGM525 | Date format check | Available (_SUBPROGRAMS staged) |
| TBLF03 | Table first value | Available (MMSRC) |
| TBLF04 | Table lookup | Available (MMSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| DAT508 | Screen date | Available (_SUBPROGRAMS staged) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM659FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

10 programs, 6 database files, 1 display file, 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM659CL.CLP | 27 | 01_SOURCE_FILE\SXM659_Examiner_Fee_Rate_Maintenance\ |
| SXM659.RPG | 571 | same folder |
| SXM659FM.DSPF | 179 | same folder |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2 rebuild from staged source (batch S466-S470 instructions) |
| 2.0 | December 2026 | copy+adapt of S466 set (S-No 466 -> 493 metadata update) |

---

## Appendix D: Program Call Matrix

### SXM659CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth (MINLVL=1, PRGNM='SXM659') | BIBASSRC/SCSRC (Available) |
| SXM659 | Launch main program | This folder (Available) |

### SXM659.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM657 | Fee search, mode 'M' (Cmd03) | SXM657_Examiner_Fee_Rate_Enquiry (Available) |
| SXM508 | Grade search (Cmd04) | SXM508_Exam_Grade_Enquiry (Available) |
| SGM525 | Date format validation | _SUBPROGRAMS (Available) |
| TBLF03 | SXFTYP first value ('?' help) | BIBASSRC/MMSRC (Available) |
| TBLF04 | SXFTYP description lookup | BIBASSRC/MMSRC (Available) |
| DAT507 | Date conversion | BIBASSRC/CTLSRC (Available) |
| DAT508 | Screen date with century | _SUBPROGRAMS (Available) |

---

*End of SXM659 Complete Functional Specification (Business View v2.0)*
*Business rules traced to local staged source: SXM659CL.CLP, SXM659.RPG, SXM659FM.DSPF*
*Document standard: Business View v2 | December 2026*
*Provenance: copy+adapt of the S466 doc set (SXM659); S-No metadata updated 466 -> 493.*
