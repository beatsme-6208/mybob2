# SXM660 -- Exam Royalty Rate Maintenance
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

The Exam Royalty Rate Maintenance module (S492) lets authorised School Users maintain
the exam royalty rates (royalty payable per exam grade) held in the Exam Royalty
Payable file. The controller (SXM660CL) performs a School User (SGM580) authentication
check with minimum access level 1 before launching the programme. From a search screen
the user locates an existing royalty record (grade code + royalty start date, with
search helpers: the Exam Royalty search screen SXM658 in maintenance mode, the Exam
Grade search screen SXM508, and roll-key stepping), then changes it (Cmd07 Accept),
adds a new one (Cmd09), or deletes a future-dated one (Cmd24). All saves are validated
(grade existence, date validity via SGM525, end date not in the past, grade level 1-15,
syllabus and charge type against business tables SXYSYL/SXYTYP, non-zero amount,
required currency, and Add-mode date-range clash protection) and audit-stamped with the
signed-on user's number (from MENUPRF), dates, and the system time.

The central file (SXMRYT) and the grade master (SGMGRD) are not staged.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SXM660CL.CLP | 01_SOURCE_FILE\SXM660_Exam_Royalty_Rate_Maintenance\ | Controller (auth + launch) |
| SXM660.RPG | same folder | Main program |
| SXM660FM.DSPF | same folder | Display file (SCRN1/SCRN2) |

### 1.2 Scope

In scope: authentication gate, search/entry screen, maintenance detail screen, add /
change / delete of royalty records, validation, audit stamping, search integrations
(SXM658, SXM508). Out of scope: full SXMRYT/SGMGRD layouts (not staged), the internal
behaviour of the called search programs (documented in their own modules).

---

## 2. Program Overview

### 2.1 SXM660CL (Controller, CLP)

Retrieves the user profile (RTVUSRPRF), calls SGM580 with 'SCH', the user profile,
MINLVL=1, the internal user number, the user level, PRGNM='SXM660', the cancel code,
school number, and special level. If the returned cancel code is not 'OK', the program
ends. Otherwise SXM660 is called (no parameters).

### 2.2 SXM660 (RPG)

Program header: created/modified 05 Nov 2015 TAYLH ("Exam Royalty Payable Maintenance");
change tag 22036C*** (2 Mar 2022) tightened the grade-level check. OPM RPG with a
workstation file (SXM660FM), a 20-element error-message array, one subroutine
(GETRYT), and a key list ROYKEY (Grade Number + Effective Date). Opens MENUCTL,
MENUPRF, SGMGRD (record format renamed EXMGRD), SGMGRDL1 (declared; no operation
visible), SCHUSR -- all input -- and SXMRYT for update (add/change/delete).

### 2.3 SXM660FM (Display File)

Two record formats: SCRN1 (search/entry: grade code, resolved grade number, grade
description, royalty start date; keys Cmd01/03/04/07/09; ROLLUP/ROLLDOWN bound to
indicators 88/89) and SCRN2 (royalty maintenance detail: grade, start/end dates, grade
syllabus, grade level, royalty charge type, royalty rate, royalty currency, and
create/update audit lines shown only in change mode; keys Cmd01/07/24).

---

## 3. Functional Specification

### 3.1 Authentication Gate

SXM660CL retrieves the IBM i user profile and calls SGM580 (School User authority
check) with program name 'SXM660' and minimum level 1. A non-'OK' result ends the
program silently.

### 3.2 Startup

SXM660 chains the signed-on profile in MENUPRF to obtain the internal user number
(0 when not found); reads the screen header/footer from MENUCTL; retrieves the current
system date with century via DAT508 and converts it to YYYYMMDD via DAT507; sets mode
indicators (13 Add, 14 allow-delete, 15 allow-change all on initially); and opens SCRN1
with cleared search fields.

### 3.3 Search Screen (SCRN1)

- **Enter / Cmd07:** validates grade code (proceeding to SCRN2 requires Cmd07, the Accept key) (not blank; exists in SGMGRD -- fills number and
  description), start date (not blank; valid via SGM525), then requires the royalty
  record (grade + start date) to exist. On success the record is loaded (GETRYT) and
  SCRN2 opens in change mode.
- **Cmd03 (Srch Exam Royalty):** calls SXM658 with grade 0, date 0, flag 'M'. A
  returned grade number opens SCRN2 on that record; a zero return redisplays SCRN1.
- **Cmd04 (Srch Exam Grade):** calls SXM508; a returned grade name that exists in
  SGMGRD fills the code, description, and numeric grade number.
- **Cmd09 (Add):** clears all fields, sets Add mode, opens a blank SCRN2.
- **Roll up / Roll down:** step to the previous/next royalty record in file order
  (wrapping at boundaries), reposition SCRN1 on that record's grade and start date.
- **Cmd01:** end the program.

### 3.4 Maintenance Detail Screen (SCRN2)

Shows grade code (protected in change mode), start/end dates, grade syllabus (+
description), grade level, royalty charge type (+ description), royalty rate, royalty
currency, and -- in change mode -- Create By (name)/Date/Time and Update By
(name)/Date/Time.

- **Cmd07 (Accept):** re-validates (grade, dates, Add-mode clash scan, end-date rules,
  syllabus, level, type, amount, currency), then chains ROYKEY: found -> UPDATE; not
  found -> WRITE (new). Then clears fields and returns to SCRN1.
- **Cmd24 (Delete):** active only in change mode for future-dated records; deletes when
  the stored effective date is after today; returns to SCRN1.
- **Cmd01:** back to SCRN1.

### 3.5 Record Loading Subroutine (GETRYT)

Chains ROYKEY. When found: Add mode off; allow-delete on only when the effective date
is after today; allow-change on when the record is future-dated or its end date is
after today or open (0); loads amount, type (+ description via TBLF04), syllabus
(+ description via TBLF04 when non-blank), level, currency, dates (converted to
DD/MM/YYYY), and audit fields (user numbers resolved to names via SCHUSR). Fills grade
name/description from SGMGRD.

---

## 4. Logical Application Structure

Single-program module with two screens and one subroutine:

- Mainline: command dispatch on SCRN1 (Enter validation, Cmd01/03/04/09, roll keys
  88/89) and on SCRN2 (Enter validation + save, Cmd01/07/24).
- GETRYT: record load, mode-indicator computation, description/audit resolution.
- External calls: SXM658 (royalty search), SXM508 (grade search), SGM525 (date format),
  TBLF03/TBLF04 (SXYSYL/SXYTYP tables), DAT507/DAT508 (dates).

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. SXM660CL performs the SGM580 School User check (minimum level 1); on failure the
   program ends silently.
2. SCRN1 is the search/entry screen: grade code + royalty start date and Cmd07 (Accept) to change, or Cmd03/Cmd04/roll keys to find, or Cmd09 to add.
3. SCRN2 shows the record with audit trail; Cmd07 validates and saves, Cmd24 deletes
   future-dated records, Cmd01 returns.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Royalty Rate Maintenance] --> B{SGM580 School User check, minimum level 1, program SXM660}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM660 called, SCRN1 search screen opens]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd03 royalty search --> G[SXM658 maintenance mode pick or cancel] --> E
    E -- Cmd04 grade search --> H[SXM508 grade pick fills code, name, number] --> E
    E -- Roll up or down --> I[Step to adjacent royalty record, reposition] --> E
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
    N -- Cmd07 Accept --> Q[Validate grade, dates, syllabus, level, type, amount, currency, clash scan in add mode]
    Q -- any failure --> R[Show error message, stay on SCRN2] --> N
    Q -- valid --> S[Update existing or Write new record with audit stamp]
    S --> T[Clear fields, return to SCRN1] --> E
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Auth gate | SGM580 cancel code = 'OK' | Launch SXM660, else end silently |
| Cmd07 on SCRN1 | Record for grade + start date exists | Load and open SCRN2 (change), else ERR,3 |
| Save path | ROYKEY chain result | Found -> UPDATE; not found -> WRITE (new) |
| Delete eligibility | Stored effective date > system date | DELETE, else no-op |
| Allow-change indicator | Record future-dated OR end date > today OR end date = 0 | End date and value fields editable |
| Add-mode clash scan | Add mode on | Scan grade's records: open-ended -> ERR,11; range clash -> ERR,12 |
| End-date policy | End date entered and < system date | ERR,9 (check ACTIVE in this program) |
| Level check | Level <= 0 or > 15 | ERR,13 |
| Type/syllabus help | Field = '?' | TBLF03 inserts first table value |
| Roll wrap | End of file (roll up) / start of file (roll down) | Restart from first / last record |

---

## 7. State Transitions

Royalty records move through states driven by their dates (module actions in
brackets):

- **Future** (effective date > today): [change] all fields; [delete] via Cmd24.
- **Active** (effective date <= today, end date >= today or open): [change] amounts and
  attributes; [no delete].
- **Closed** (end date in the past): view-only in this module (fields protected; no
  delete). Note: the end-date validation prevents ENTERING a past end date, but stored
  past end dates are protected from change.

Screen states: SCRN1 (search/entry) <-> SCRN2 (change mode / add mode).

---

## 8. Business Rules

### BR-001: School User Authentication Required

Only registered School Users with access level 1 or higher can open this module. The
controller retrieves the IBM i user profile and calls SGM580 with the program name
'SXM660' and minimum level 1 before launching SXM660. If the check fails, the program
ends silently.

Source: SXM660CL.CLP lines 12, 19-22.

### BR-002: Signed-on User Number Stamped on Every Write

At startup the program looks up the signed-on user profile in the Menu User Profile
file; when found, the user number is taken from that record and used as the Created By
/ Updated By value on every save. When the profile is not found, the user number
defaults to 0.

Source: SXM660.RPG lines 32-34, 492, 508, 511.

### BR-003: Adding Requires Cmd09; Enter on the Search Screen Changes an Existing Record

Proceeding from the search screen (SCRN1) with Cmd07 (Accept) requires the royalty record for the entered
grade + start date to already exist; if it does not, the program shows "Examiner Fee
Record not exist, please check." (reused message text) and reloads the screen. A new
record can only be started with Cmd09 (Add), which clears all fields and opens the
blank detail screen.

Source: SXM660.RPG lines 223-235, lines 106-131.

### BR-004: Exam Grade Code Validation

The Exam Grade Code must not be blank, and it must exist in the Exam Grade Master. When
found, the numeric grade number, grade description, and exam number are filled in from
the master.

Source: SXM660.RPG lines 176-195, lines 265-284.

### BR-005: Royalty Start Date Must Not Be Blank and Must Be a Valid Date

The royalty start date must not be blank (reused message text "Examiner Fee Start Date
must not be blank."). The date is format-checked by SGM525 (valid DD/MM/YYYY); an
invalid date is rejected. On the search screen the rejection message is "Fee Record
already exist, <ADD> is not allow, please check." (reused text; message and condition do
not match); on the detail screen it is "Invalid Date key in, please check."

Source: SXM660.RPG lines 197-213, lines 287-301; _SUBPROGRAMS\SGM525.rpg.

### BR-006: End Date Rules -- Valid, Not Before Start, Not in the Past

The royalty end date may be blank (stored as 0 = open-ended). If entered, it is
format-checked by SGM525, must not be earlier than the start date, and must be the
current date or a future date ("End Date must be current or future date."). This
end-date-in-past check is ACTIVE in SXM660 (the sibling SXM659 removed its equivalent
in 2016).

Source: SXM660.RPG lines 343-380 (ERR,9 active at lines 365-371).

### BR-007: Date-Range Clash Protection When Adding

In Add mode the program scans every royalty record of the same grade. An add is rejected
when an existing record for the grade is open-ended ("Active Examiner Fee Rate record
exist." -- reused text) or when the new start/end date range clashes with an existing
record's range ("New Examiner Fee Rate record clash with existing rec." -- reused text).
An open-ended end date (0) is treated as 99999999. Change mode does not run the clash
scan. In this program the clash scan runs BEFORE the end-date validations.

Source: SXM660.RPG lines 313-341.

### BR-008: Grade Syllabus Optional; If Given Must Be Valid (Table SXYSYL)

The Grade Syllabus is optional. When blank, its description is cleared. When entered,
'?' inserts the first valid value of business table SXYSYL (TBLF03), and the value is
checked via TBLF04; an invalid syllabus is rejected ("Exam Syllabus not valid."). The
matching description is shown beside the field.

Source: SXM660.RPG lines 382-414.

### BR-009: Grade Level Must Be Between 1 and 15

The Exam Grade Level must be a whole number between 1 and 15 inclusive; anything else
is rejected ("Exam Grade level must be range between 1 and 15."). Change of 2 Mar 2022
tightened the check from "less than 0" to "less than or equal to 0", so a level of 0 is
now also rejected.

Source: SXM660.RPG lines 416-424 (change tag "22036C***").

### BR-010: Royalty Charge Type Must Be Valid (Table SXYTYP)

The Royalty Charge Type must not be blank ("Type is not valid."). '?' inserts the first
valid value of business table SXYTYP (TBLF03); the value is checked via TBLF04 and its
description is displayed.

Source: SXM660.RPG lines 426-461.

### BR-011: Royalty Rate Amount Must Not Be Zero

The Royalty Rate amount must not be zero (reused message text "Examiner Fee Amount must
not be zero, please check.").

Source: SXM660.RPG lines 463-468.

### BR-012: Royalty Currency Is Required

The Royalty Currency (3 characters, upper-case entry check) must not be blank ("Exam
Royalty Rate Currency must not be blank.").

Source: SXM660.RPG lines 470-475; SXM660FM.DSPF lines 181-183.

### BR-013: Save Writes or Updates With Audit Stamp

On Cmd07 (Accept) the program chains the record on grade + effective date: when it
exists it is UPDATED (amount, level, type, currency, syllabus, dates, updated-by/
date/time); when it does not exist it is WRITTEN as a new record (all fields plus full
create and update audit). Add stamps Created and Updated Date with the system date; the
UPDATE path stamps Updated Date from the work date field left by the most recent date
conversion (see Section 23.4). Both use the current system time and the signed-on user
number. After a successful save the fields are cleared and the program returns to the
search screen.

Source: SXM660.RPG lines 479-526 (UPDATR: SXYUDT = OTDATE line 491; WRITE: SXYCDT and
SXYUDT = WSYSDT lines 507, 510).

### BR-014: Delete Only for Future-Dated Records via Cmd24

Cmd24 (Delete) is only active in change mode and only when the loaded record's
effective date is after today. The program chains the record and, when its stored
effective date is greater than the current system date, deletes it; otherwise nothing is
deleted. The program then returns to the search screen.

Source: SXM660.RPG lines 253-263, lines 533-546.

### BR-015: Field Protection Reflects Record Status

On the detail screen in change mode the Exam Grade Code and Royalty Start Date cannot
be re-keyed (Add mode only); the Royalty End Date, syllabus, level, type, amount, and
currency are protected unless the record is future-dated or still open/active; Delete
is only offered for future-dated records.

Source: SXM660.RPG lines 533-546; SXM660FM.DSPF lines 100-192, 216.

### BR-016: Search Helpers -- Royalty Search and Grade Search

Cmd03 calls the Exam Royalty Payable Enquiry program (SXM658) in maintenance mode
(flag 'M'), which returns the picked grade number and effective date; when nothing is
picked the search screen is re-displayed. Cmd04 calls the Exam Grade Enquiry program
(SXM508); a returned grade name that exists in the Exam Grade Master fills the code,
description, and grade number.

Source: SXM660.RPG lines 64-91, lines 93-104.

### BR-017: Roll Keys Step Through Royalty Records

The Roll up / Roll down keys move the search screen to the previous / next royalty
record in file order, wrapping at the file boundaries, and reposition the screen on
that record's grade and start date.

Source: SXM660.RPG lines 133-152, lines 154-173; SXM660FM.DSPF lines 9-10.

### BR-018: Date Display Conversion

Dates are stored as YYYYMMDD numerics and displayed as DD/MM/YYYY; all conversions run
through DAT507 (DAT508 supplies the current screen date with century).

Source: SXM660.RPG lines 38-47, 82-87, 145-150, 215-221, 303-309, 356-363, 589-619.

---

## 9. User Stories

### US-001 | Secure Access to the Exam Royalty Rate Maintenance

**As a** Examination Administration user, **I want to** have my School User registration
verified before the maintenance screen opens, **so that** only authorised users can
change royalty data.

Acceptance criteria:
- Given I select the menu option, when the system runs SXM660CL, then the controller
  retrieves my user profile and calls SGM580 with program name 'SXM660' and minimum
  access level 1.
- Given my registration passes (result 'OK'), then SXM660 is called and SCRN1 opens.
- Given my registration fails, then the program ends silently with no screen shown.
- Given the access level: hardcoded at 1 in the controller.

**Business Rules Covered:** BR-001

### US-002 | Locate an Existing Royalty Rate

**As a** Examination Administration user, **I want to** find the royalty-rate record I
want to work on using several helpers, **so that** I can reach it without knowing exact
file keys.

Acceptance criteria:
- Given I type a grade code and start date and press Cmd07 (Accept): grade validated, date
  validated, record must exist; on success SCRN2 opens in change mode.
- Given Cmd03: SXM658 (maintenance mode) opens; a pick returns grade number + effective
  date and opens SCRN2; cancel returns to SCRN1.
- Given Cmd04: SXM508 opens; a grade pick fills code, description, and number.
- Given Roll up / Roll down: SCRN1 steps to the adjacent royalty record (wrapping).

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-016, BR-017

### US-003 | Change an Existing Royalty Rate

**As a** Examination Administration user, **I want to** change the royalty amount,
currency, syllabus, level, type, or end date of an existing record, **so that** royalty
terms stay current.

Acceptance criteria:
- Given change mode: grade code and start date protected; value fields protected unless
  the record is future-dated or still open/active.
- Given Cmd07: all validations re-run, then the record is UPDATED.
- Given the save succeeds: audit stamped with my user number, dates, and system time;
  return to SCRN1.
- Given any validation fails: error shown, nothing saved.

**Business Rules Covered:** BR-002, BR-004, BR-005, BR-006, BR-008, BR-009, BR-010, BR-011, BR-012, BR-013, BR-015

### US-004 | Add a New Royalty Rate with Clash Protection

**As a** Examination Administration user, **I want to** start a new royalty rate for a
grade with protection against overlaps, **so that** a grade never carries two
conflicting active royalty rates.

Acceptance criteria:
- Given Cmd09: all fields cleared; SCRN2 opens in Add mode with the grade code
  enterable.
- Given Cmd07: all validations run (grade, dates, end date not in the past, syllabus,
  level, type, amount, currency).
- Given Add mode: open-ended existing record or date-range clash rejects the add (open
  end date treated as 99999999).
- Given the save succeeds: new record written with full audit stamps; return to SCRN1.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-005, BR-006, BR-007, BR-008, BR-009, BR-010, BR-011, BR-012, BR-013

### US-005 | Delete a Future-Dated Royalty Rate

**As a** Examination Administration user, **I want to** delete a royalty rate that has
not started yet, **so that** wrongly keyed future rates do not affect payment.

Acceptance criteria:
- Given a future-dated record: Cmd24 is offered.
- Given Cmd24: the record is deleted (stored effective date > today) and SCRN1 reopens.
- Given a record effective today or earlier: delete is inactive; nothing is deleted.

**Business Rules Covered:** BR-014, BR-015

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Royalty Rate Maintenance (SXM660CL / SXM660)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMRYT, SGMGRD, SGMGRDL1, SCHUSR, MENUCTL, MENUPRF
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

### 9A.1 Entity Overview

Six database files are accessed by the SXM660 module. The central entity is the
**Exam Royalty Payable** record (SXMRYT), which is read, added, changed, and deleted.
The other files are reference masters used for grade lookup, user resolution, and
screen headers.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Royalty Payable | SXMRYT | Unable to determine from source code (not staged) | 2-part: Grade Number + Effective Date | Central -- loaded, added, changed, deleted on the full key; roll keys read adjacent records |
| Exam Grade Master | SGMGRD | Not staged | Grade Code (inferred from chained usage) | Grade validation; supplies Grade Number, Name, Description, Exam Number |
| Exam Grade Lookup View | SGMGRDL1 | Not staged | Unable to determine from source code | Declared input; no operation visible in the staged program body |
| School User Master | SCHUSR | Staged in _SUBPROGRAMS | School User Number | Create/Update By name resolution |
| Menu User Profile | MENUPRF | Staged in _SUBPROGRAMS | User Profile | Maps the signed-on profile to the internal User Number stamped on saves |
| System Control | MENUCTL | CTLSRC (staged in _SUBPROGRAMS) | Key 1 | Screen header and footer text |

### 9A.2 ERD Diagram

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attribute names are business terms.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_ROYALTY_PAYABLE {
        numeric GradeNumber FK
        numeric EffectiveDate
        numeric ExamNumber
        numeric EndDate
        numeric Amount
        numeric GradeLevel
        string ChargeType
        string Currency
        string Syllabus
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
        numeric ExamNumber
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
    EXAM_ROYALTY_PAYABLE }o--|| EXAM_GRADE_MASTER : "priced per exam grade"
    EXAM_ROYALTY_PAYABLE }o--o| SCHOOL_USER_MASTER : "created and updated by"
    MENU_USER_PROFILE ||--o{ EXAM_ROYALTY_PAYABLE : "audit user number from"
    SYSTEM_CONTROL ||--o{ EXAM_ROYALTY_PAYABLE : "screen header for"
```

### 9A.3 Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources. Only fields actually used by SXM660 are listed.

#### 9A.3.1 Exam Royalty Payable (SXMRYT)

**Purpose:** The central data store. Each record holds one royalty rate for an exam
grade with a start (effective) date, optional end date (0 = open-ended), amount, charge
type, currency, optional syllabus, grade level (1-15), and full create/update audit
fields. Read, added, changed, and deleted by this module.

> **Gap:** the SXMRYT physical file source is not staged. Fields provable from SXM660.RPG
> usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SXYGRN | Numeric 6,0 (inferred) | Key 1 | References Exam Grade Master |
| Effective Date | SXYEDT | Numeric 8,0 | Key 2 | YYYYMMDD; royalty start date; delete only when > today |
| Exam Number | SXYEMN | Numeric (inferred) | -- | Copied from the grade master's exam number on WRITE |
| End Date | SXYNDT | Numeric 8,0 | -- | 0 = open-ended; treated as 99999999 in clash checks; must be >= today when entered |
| Amount | SXYAMT | Numeric 7,2 (inferred) | -- | Royalty rate; must not be zero |
| Grade Level | SXYLVL | Numeric 2,0 (inferred) | -- | 1-15 |
| Charge Type | SXYTYP | Character 1 (inferred) | -- | Validated against business table SXYTYP |
| Currency | SXYCUR | Character 3 (inferred) | -- | Required; upper-case check on entry |
| Syllabus | SXYSYL | Character 2 (inferred) | -- | Optional; validated against business table SXYSYL |
| Created By | SXYCID | Numeric 5,0 (inferred) | -- | School User Number (INUSR#) |
| Created Date | SXYCDT | Numeric 8,0 (inferred) | -- | System date at add time |
| Created Time | SXYCTI | Numeric 6,0 (inferred) | -- | System time at add time |
| Updated By | SXYUID | Numeric 5,0 (inferred) | -- | School User Number (INUSR#) |
| Updated Date | SXYUDT | Numeric 8,0 (inferred) | -- | ADD: system date; UPDATE: work date field (see 23.4) |
| Updated Time | SXYUTI | Numeric 6,0 (inferred) | -- | System time at save time |

**Key design facts:**
- Addressed by Grade Number + Effective Date; one grade can hold several royalty records
  over time.
- Add path: WRITE when the key is not found; change path: UPDATR when found.
- Delete path: only when the stored Effective Date is greater than the system date.
- Roll up/down: sequential READ/READP over SXMRYT wrapping at file boundaries.

#### 9A.3.2 Exam Grade Master (SGMGRD)

**Purpose:** Register of exam grades. Read-only. Chained by the on-screen Exam Grade
Code; supplies grade number, name, description, and exam number.

> **Gap:** the SGMGRD file source is not staged. Chain key inferred to start with the
> grade code. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | Unable to determine from source code | Character 8 (inferred) | Key part (inferred) | On-screen "Exam Grade Code" value; chain key |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | -- | Resolved numeric number (WXYGRN) |
| Grade Name | SXMGNM | Character 8 | -- | Shown on both screens |
| Grade Description | SXMGDS | Character 40 (inferred) | -- | Shown on both screens |
| Exam Number | SXMNUM | Numeric (inferred) | -- | Copied to the royalty record's Exam Number on WRITE |

#### 9A.3.3 Exam Grade Lookup View (SGMGRDL1)

**Purpose:** Declared as an input file; no operation on it is visible in the staged
program body. Unable to determine from source code.

#### 9A.3.4 School User Master (SCHUSR)

**Purpose:** Resolves Created By / Updated By user numbers to user names on the detail
screen. Read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School User Number | Unable to determine from source code | Numeric 5,0 (inferred) | PK (inferred) | Chain key from audit fields |
| School User Name | SCHNAM | Character 25-30 | -- | Displayed as Create By / Update By |

#### 9A.3.5 Menu User Profile (MENUPRF)

**Purpose:** Maps the signed-on IBM i user profile to the internal user number stamped
on every save. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | Chained from the job's user profile |
| User Number | MENUSR | Numeric 5,0 | -- | Stamped as Created By / Updated By; 0 when profile not found |

#### 9A.3.6 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title. Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header |
| Screen Title | CTLSCR | Character 78 | Screen footer line |

### 9A.4 Relationship Descriptions

All relationships are **application-enforced only**. No database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Royalty Payable | Exam Grade Master | SXMRYT -> SGMGRD | Many-to-one, read-only | Confirmed | Each royalty record references a Grade Number; the master supplies name, description, and exam number. |
| R-002 | Exam Royalty Payable | School User Master | SXMRYT -> SCHUSR | Many-to-one (conditional), read-only | Confirmed | Created/Updated By resolved to user names on the detail screen. |
| R-003 | Menu User Profile | Exam Royalty Payable | MENUPRF -> SXMRYT | One-to-many (audit source) | Confirmed | The signed-on profile's User Number is stamped into the audit fields on save. |
| R-004 | Exam Royalty Payable | System Control | SXMRYT -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read at program startup. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| 2-part composite key | A royalty record is addressed by Grade Number + Effective Date. |
| Add vs change on one screen | Cmd07 on SCRN1 requires an existing record; Cmd09 opens a blank Add form; save chains the key to decide UPDATE vs WRITE. |
| Clash protection is Add-mode only | The overlap/open-ended scan runs only when adding, and (uniquely in this program) runs BEFORE the end-date validations. |
| End-date policy differs from sibling | SXM660 enforces "end date >= current date" (the sibling SXM659 removed this check in 2016). |
| Open-ended dates stored as zero | End Date 0 means open-ended; clash check substitutes 99999999. |
| Delete guard | Cmd24 deletes only records whose stored Effective Date is after the system date. |
| Audit stamping | Created/Updated By = MENUPRF user number (0 when unknown); ADD stamps system date on both audit dates; UPDATE stamps the work date field for Updated Date. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User registration | SGM580 with MINLVL=1 for program 'SXM660' | Program ends silently, no screen shown |
| V-002 | SCRN1/SCRN2 | Exam Grade Code | Not blank; must exist in Exam Grade Master | "Exam Grade Code must not be blank." / "Exam Grade Code is not exist, please check." |
| V-003 | SCRN1/SCRN2 | Royalty start date | Not blank | "Examiner Fee Start Date must not be blank." (reused text) |
| V-004 | SCRN1/SCRN2 | Start date value | Valid DD/MM/YYYY via SGM525 | SCRN1: "Fee Record already exist, <ADD> is not allow, please check." / SCRN2: "Invalid Date key in, please check." |
| V-005 | SCRN1 | Royalty record (grade + start date) | Must already exist (Cmd07 = change path) | "Examiner Fee Record not exist, please check." (reused text) |
| V-006 | SCRN2 | End date (when entered) | Valid date; not before start; not in the past | "Invalid Date key in, please check." / "End Date must be later than Start Date, please check." / "End Date must be current or future date." |
| V-007 | SCRN2 (Add mode) | Existing records for the grade | No open-ended record; no date-range clash | "Active Examiner Fee Rate record exist." / "New Examiner Fee Rate record clash with existing rec." (reused texts) |
| V-008 | SCRN2 | Grade Syllabus (when entered) | Valid value of business table SXYSYL | "Exam Syllabus not valid." |
| V-009 | SCRN2 | Grade Level | Whole number 1-15 | "Exam Grade level must be range between 1 and 15." |
| V-010 | SCRN2 | Royalty Charge Type | Not blank; valid value of business table SXYTYP | "Type is not valid." |
| V-011 | SCRN2 | Royalty Rate amount | Not zero | "Examiner Fee Amount must not be zero, please check." (reused text) |
| V-012 | SCRN2 | Royalty Currency | Not blank | "Exam Royalty Rate Currency must not be blank." |

---

## 11. Business Objects

| Object | Kind | Responsibility |
|---|---|---|
| SXM660CL | CL controller | Auth gate + launch |
| SXM660 | RPG program | All screen handling, validation, persistence |
| GETRYT (subroutine) | Internal | Record load, mode indicators, description/audit resolution |
| ROYKEY (key list) | Internal | Grade Number + Effective Date composite key |
| ERR (array, 20x60) | Internal | Error message table (15 messages assigned) |

---

## 12. Database Analysis

### 12.1 SXMRYT -- Exam Royalty Payable (primary)

Keyed physical file: Grade Number + Effective Date (composite, inferred from the ROYKEY
chain and the SETLL/READE roll-key usage). Opened for update (add/change/delete). Full
layout: Unable to determine from source code (source not staged).

> **Figure 4 -- ERD** (see Section 9A.2)
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

### 12.2 SGMGRD -- Exam Grade Master (read-only)

Chained by the on-screen grade code; supplies grade number, name, description, exam
number. Layout not staged.

### 12.3 SGMGRDL1 -- Exam Grade Lookup View (declared)

Declared input; no operation visible in the staged body.

### 12.4 SCHUSR -- School User Master (read-only)

Keyed by School User Number; supplies user names for the audit display. Staged in
_SUBPROGRAMS.

### 12.5 MENUPRF -- Menu User Profile (read-only)

Keyed by user profile; supplies User Number for the audit stamp. Staged in
_SUBPROGRAMS.

### 12.6 MENUCTL -- System Control (read-only)

Key 1; supplies CTLCTR (header) and CTLSCR (footer). Staged in _SUBPROGRAMS.

---

## 13. Data Flow

1. Menu -> SXM660CL -> SGM580 (auth) -> SXM660.
2. SXM660 -> MENUCTL (header), MENUPRF (user number), DAT508/DAT507 (system date).
3. SCRN1 Enter -> SGMGRD (grade validation) -> SXMRYT (chain ROYKEY) -> GETRYT load.
4. Cmd03 -> SXM658 (returns grade number + effective date in parameter fields).
5. Cmd04 -> SXM508 (returns grade name).
6. SCRN2 save -> SGM525 (dates), TBLF03/TBLF04 (SXYSYL/SXYTYP), SXMRYT UPDATE or WRITE.
7. Cmd24 -> SXMRYT DELETE (future-dated records only).
8. GETRYT -> SCHUSR (audit names), TBLF04 (type/syllabus descriptions), DAT507 (dates).

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Search / Entry Screen ("SXM660-1", "Exam Royalty Payable Maintenance")

| Field | Business meaning | Behaviour |
|---|---|---|
| Exam Grade Code | Grade to search/add | Enterable; blank or unknown code rejected on Enter |
| (resolved number) | Numeric grade number | Output, zero-suppressed |
| Grade Description | Grade description | Output; filled from SGMGRD |
| Royalty Start Date | Effective date (DD/MM/YYYY) | Enterable; required on Enter |
| Error line | Error message | Red output at row 19 |

Keys: Cmd01 Return, Cmd03 Srch Exam Royalty, Cmd04 Srch Exam Grade, Cmd07 Accept,
Cmd09 Add; Roll up / Roll down step through records.

### 14.2 SCRN2 -- Royalty Rate Maintenance Detail ("SXM660-2")

| Field | Business meaning | Behaviour |
|---|---|---|
| Exam Grade Code | Grade | Enterable in Add mode only |
| (resolved number) | Numeric grade number | Output |
| Grade Description | Grade description | Output |
| Royalty Start Date | Effective date | Enterable per mode indicators |
| Royalty End Date | End date (blank = open-ended) | Protected unless record future-dated or still open/active |
| Grade Syllabus | Syllabus code (optional) | '?' help; validated against SXYSYL |
| (syllabus description) | SXYSYL description | Output from TBLF04 |
| Grade Level | Level 1-15 | Numeric entry, validated |
| Royalty Charge Type | Type code | '?' help; validated against SXYTYP |
| (type description) | SXYTYP description | Output from TBLF04 |
| Royalty Rate | Amount | Enterable; must not be zero |
| Royalty Currency | Currency code (3 chars) | Required; upper-case check |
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
| SXM658 | SXM660 (Cmd03) | Exam Royalty Payable search, maintenance mode 'M' | Available (SCSRC) |
| SXM508 | SXM660 (Cmd04) | Exam Grade search (returns grade name) | Available (SCSRC) |
| SGM580 | SXM660CL | School User authentication (MINLVL=1, PRGNM='SXM660') | Available (SCSRC) |
| SGM525 | SXM660 | Date format validation | Available (_SUBPROGRAMS) |
| TBLF03 | SXM660 | First value of SXYSYL / SXYTYP ('?' help) | Available (MMSRC) |
| TBLF04 | SXM660 | SXYSYL / SXYTYP description lookup | Available (MMSRC) |
| DAT507 | SXM660 | Date format conversion | Available (CTLSRC) |
| DAT508 | SXM660 | Current screen date with century | Available (_SUBPROGRAMS) |

### 16.2 Display Files

| File | Formats | Notes |
|---|---|---|
| SXM660FM | SCRN1, SCRN2 | Workstation file; ROLLUP(88)/ROLLDOWN(89) |

---

## 17. Error Handling

All validation failures write a message from the ERR array into the on-screen error
line and redisplay the current screen with the offending fields highlighted (error
indicators 21-29 drive field highlighting). No job log messages are issued by the RPG.
Authentication failure ends the controller silently. Fifteen messages are assigned
(see BR wiki section 10 for the full table); several reuse "Examiner Fee" wording from
the sibling module.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580, MINLVL=1, PRGNM='SXM660' (SXM660CL) |
| Access level | Hardcoded in the controller; source change required to modify |
| Write authority | SXMRYT opened for update; add/change/delete after the gate |
| Audit | Created/Updated By = MENUPRF user number (0 when unknown); date/time stamps |
| Delete safeguard | Future-dated records only |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Examination Menu] --> CLP[SXM660CL controller]
    CLP --> AUTH[SGM580 School User auth check]
    CLP --> PGM[SXM660 main program]
    PGM --> ROY[SXM658 royalty search, mode M]
    PGM --> GRD[SXM508 grade search]
    PGM --> DCHK[SGM525 date format check]
    PGM --> T3[TBLF03 table first value]
    PGM --> T4[TBLF04 table lookup]
    PGM --> D507[DAT507 date conversion]
    PGM --> D508[DAT508 screen date]
```

| Level | Program | Role |
|---|---|---|
| 0 | SXM660CL | Auth gate and launch |
| 1 | SXM660 | Main program |
| 2 | SXM658, SXM508, SGM525, TBLF03, TBLF04, DAT507, DAT508 | Callee utilities / search screens |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM660CL] --> PGM[SXM660]
    PGM --> DSPF[SXM660FM display file]
    PGM --> RYTD[(SXMRYT exam royalty payable)]
    PGM --> GRDM[(SGMGRD exam grade master)]
    PGM --> LK1[(SGMGRDL1 declared only)]
    PGM --> USRM[(SCHUSR school user master)]
    PGM --> PROF[(MENUPRF menu user profile)]
    PGM --> CTRL[(MENUCTL system control)]
    PGM --> UTILS[SGM525, TBLF03, TBLF04, DAT507, DAT508]
    PGM --> SEARCHES[SXM658, SXM508]
    CLP --> AUTH[SGM580]
```

---

## 21. Logical Architecture

Presentation (SXM660FM, 2 screens) + single RPG program layer (dispatch, validation,
persistence) + shared utility layer (dates, tables, auth) + data layer (SXMRYT primary,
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

- The Add-mode clash condition (lines 329-334) is a six-clause compound comparison of
  the new and existing date ranges; it is the most intricate logic in the program.
- Mode indicators (13 Add, 14 allow-delete, 15 allow-change) are set in three places
  (startup, Cmd09, GETRYT) and drive both save behaviour and DDS field protection.
- Validation order differs from the sibling SXM659: the clash scan (lines 313-341) runs
  BEFORE the end-date validations (lines 343-380).

### 23.2 Notable Patterns

- Save decision by chain: one ROYKEY chain decides UPDATE vs WRITE (lines 481-512).
- Roll keys wrapped with end-of-file / high-value restarts (lines 133-173).
- '?'-triggered table help via TBLF03/TBLF04 -- a family-wide pattern, applied here to
  two tables (SXYSYL, SXYTYP).

### 23.3 Missing Documentation

- SXMRYT and SGMGRD file definitions are not staged; key layouts are inferred from
  usage.
- Business-table definitions (SXYSYL, SXYTYP) are not staged; only their use via
  TBLF03/TBLF04 is provable.

### 23.4 Commented-out / removed code

- Lines 418-419 (change tag "22036C***", 2 Mar 2022): the grade-level check was changed
  from "WXYLVL IFLT 0" (level below 0 rejected) to "WXYLVL IFLE 0" (level 0 also
  rejected); the old line remains as a comment.
- Reused message text: ERR,2/3/6/7/11/12 carry "Examiner Fee" wording although this
  module maintains royalty records -- copied from the sibling SXM659 module.
- Message/condition mismatch: an invalid start date on SCRN1 (SGM525 flag 'Y') shows
  ERR,6 "Fee Record already exist, <ADD> is not allow, please check." -- the message
  text does not match the date-format condition. Documented as-is; not corrected.
- Update-date asymmetry: the UPDATE path stamps SXYUDT from OTDATE (the work field
  holding the most recent DAT507 conversion output, line 491), while the WRITE path
  stamps SXYUDT with the system date WSYSDT (line 510). The exact value stamped on
  update depends on which conversion ran last; documented as-is.
- SGMGRDL1 is declared (F-spec line 11) but no operation on it is visible in the staged
  body.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Description | Availability |
|---|---|---|
| SXMRYT | Exam Royalty Payable (primary, update) | Not found (not staged; usage confirms existence) |
| SGMGRD | Exam Grade Master | Not found (not staged; usage confirms existence) |
| SGMGRDL1 | Exam Grade Lookup View | Not found (declared only) |
| SCHUSR | School User Master | Available (_SUBPROGRAMS staged copy) |
| MENUPRF | Menu User Profile | Available (_SUBPROGRAMS staged copy) |
| MENUCTL | System Control | Available (CTLSRC; _SUBPROGRAMS staged copy) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SXM660CL | Controller | Available (staged) |
| SXM660 | Main program | Available (staged) |
| SXM658 | Royalty search (mode M) | Available (SCSRC, staged) |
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
| SXM660FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

10 programs, 6 database files, 1 display file, 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM660CL.CLP | 27 | 01_SOURCE_FILE\SXM660_Exam_Royalty_Rate_Maintenance\ |
| SXM660.RPG | 657 | same folder |
| SXM660FM.DSPF | 217 | same folder |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2 rebuild from staged source (batch S466-S470 instructions) |
| 2.0 | December 2026 | copy+adapt of S467 set (S-No 467 -> 492 metadata update) |

---

## Appendix D: Program Call Matrix

### SXM660CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth (MINLVL=1, PRGNM='SXM660') | BIBASSRC/SCSRC (Available) |
| SXM660 | Launch main program | This folder (Available) |

### SXM660.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM658 | Royalty search, mode 'M' (Cmd03) | SXM658_Exam_Royalty_Payable_Enquiry (Available) |
| SXM508 | Grade search (Cmd04) | SXM508_Exam_Grade_Enquiry (Available) |
| SGM525 | Date format validation | _SUBPROGRAMS (Available) |
| TBLF03 | SXYSYL/SXYTYP first value ('?' help) | BIBASSRC/MMSRC (Available) |
| TBLF04 | SXYSYL/SXYTYP description lookup | BIBASSRC/MMSRC (Available) |
| DAT507 | Date conversion | BIBASSRC/CTLSRC (Available) |
| DAT508 | Screen date with century | _SUBPROGRAMS (Available) |

---

*End of SXM660 Complete Functional Specification (Business View v2.0)*
*Business rules traced to local staged source: SXM660CL.CLP, SXM660.RPG, SXM660FM.DSPF*
*Document standard: Business View v2 | December 2026*
*Provenance: copy+adapt of the S467 doc set (SXM660); S-No metadata updated 467 -> 492.*
