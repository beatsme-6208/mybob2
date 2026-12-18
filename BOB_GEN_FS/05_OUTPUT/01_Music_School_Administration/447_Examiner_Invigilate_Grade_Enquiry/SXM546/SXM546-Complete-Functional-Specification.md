# SXM546 -- Examiner Invigilate Grade Enquiry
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

The Examiner Invigilate Grade Enquiry module (S447) lets authorised staff review the
exam grades each examiner is registered to invigilate. The list is positioned from a
starting Examiner Id, filtered by record status (all / active / inactive based on the
assignment End Date), and paged 12 rows at a time. Each row can be opened in a detail
view (Sel 'I') showing the grade description, examiner type description, and the
last-update audit trail. When the program is called by another (maintenance) program
with real values, a row can be picked (Sel 'X') and the Examiner Id, Grade Number, and
Effective Date are returned to the caller.

The module is read-only. The controller performs no authorisation check; the examiner
search popup (SXM543CL) and the central file (SXMIVG) are not staged.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SXM546CL.CLP | 01_SOURCE_FILE\SXM546_Examiner_Invigilate_Grade_Enquiry\ | Controller |
| SXM546.RPG | same folder | Main program |
| SXM546FM.DSPF | same folder | Display file (SCRN1-SCRN4) |

### 1.2 Scope

In scope: list browse, status filtering, examiner positioning, detail view, selection
return. Out of scope: the SXM543CL search internals and the full SXMIVG layout (not
staged).

---

## 2. Program Overview

### 2.1 SXM546CL (Controller, CLP)

Created by Janice Tay, 12/08/03. Declares &EXM (DEC 8, value 99999999) and &GRD (DEC 6,
no explicit value), then calls SXM546 with those two parameters. No authorisation logic,
no error handling. Note: the RPG declares three parameters; the third (Start Date) has
no controller-supplied value.

### 2.2 SXM546 (RPG)

"Examiner Id Search" (program header). Created by Janice Tay 11/08/2003; modified
18 Feb 2011 (TeeCH) to recompile after the SXMTCH address fields changed from 30 to 40
characters. OPM RPG with a workstation file (SXM546FM), a 4-element error-message array,
and subroutines NEWOPT / LDSFLE / DSPDTL / GTTNAM / GTNNAM. Opens MENUCTL, SXMENR,
SXMIVG, SGMGRD, STCMST, SXMTCH, SCHUSR -- all input (read-only).

### 2.3 SXM546FM (Display File)

Four record formats: SCRN1 (control, subfile controller for SCRN2), SCRN2 (subfile
row), SCRN3 (footer/overlay with error line and command keys), SCRN4 (detail screen).
Screen titles: "Search For Examiner Invigilate Grade" (SCRN1, 'SXM546-1') and "Examiner
Invigilate Grade Details" (SCRN4, 'SXM546-2').

---

## 3. Functional Specification

### 3.1 Startup and Parameter Handling

The program accepts Examiner Id, Grade Number, and Start Date. If Examiner Id = 99999999
or Grade Number = 999999, both search fields are zeroed and the 'X - Select Grade' key
is hidden (indicator 72 off). Otherwise the values are kept as the starting point and
the 'X' key is shown. The system date (with century) is retrieved via DAT508 and
converted to YYYYMMDD via DAT507 for filtering. The default record status is 'A'
(active).

### 3.2 List Screen (SCRN1/SCRN2/SCRN3)

Search fields: "Start at Examiner Id..." (with the resolved examiner name displayed) and
"Sel all/active/inactive" (blank = all; '?' opens the status prompt). The subfile lists
up to 12 rows: Sel, Examiner Id, Teacher/Examiner Number, Type, Grade, Description,
Effective Date, End Date. Roll keys page forward; Cmd01 ends; Cmd02 opens the examiner
search.

### 3.3 Examiner Search (Cmd02)

Calls SXM543CL with the current Examiner Id; a picked examiner repositions the list and
resolves the name (via the Examiner Master and, by entity type, the Teacher or
Non-Teacher master, with ARR004 assembling the display name). Cancelling redisplays the
screen. SXM543CL internals: Unable to determine from source code (not staged).

### 3.4 Status Validation and Reload (Enter)

On Enter the status value is validated: blank/A/I are accepted; '?' prompts via TBLF03
(business table SZSTSF); anything failing the TBLF04 check raises "Please enter valid
status code." A valid value reloads the subfile (NEWOPT -> LDSFLE).

### 3.5 Filter Semantics

While loading rows, each assignment is tested against the current system date using only
its End Date:

- Status A: skip rows whose End Date is set and earlier than today (expired).
- Status I: skip rows whose End Date is zero or today-or-later (keep expired only).
- Blank: keep all rows.

The Effective Date is not part of the filter.

### 3.6 Detail View (Sel 'I')

Chains the assignment on Examiner Id + Grade Number + Effective Date, resolves the
examiner name by entity type, the entity-type description via business table STCTTY
(TBLF04), the grade description via the Exam Grade Master, and the "Last Updated By"
name via the School User master. Displays SCRN4; Cmd01 returns to the list.

### 3.7 Selection Return (Sel 'X')

Only when indicator 72 is on (real, non-sentinel start): copying the row's Examiner Id,
Grade Number, and Effective Date into the parameter fields and ending the program hands
the pick back to the calling (maintenance) program. The caller's identity is not
determinable from the staged source.

---

## 4. Logical Application Structure

```
SXM546CL
  -> SXM546
       startup: sentinel handling, date retrieval (DAT508, DAT507)
       NEWOPT  : resolve examiner name; position SXMIVG; clear subfile
       LDSFLE  : load one page (12 rows) with status filter and enrichment
       DSPDTL  : detail screen (chains SXMIVG/SGMGRD/SCHUSR, TBLF04 STCTTY)
       GTTNAM / GTNNAM : name assembly via ARR004
       selection loop : 'I' -> DSPDTL ; 'X' (enabled) -> return to caller
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. SXM546CL calls SXM546 with the sentinel Examiner Id 99999999; the list starts at the
   beginning with the selection key hidden.
2. The user filters by status (validated), searches an examiner (Cmd02 via SXM543CL),
   pages with the Roll keys, and views details (Sel I).
3. In maintenance-caller mode, Sel X returns the Examiner Id, Grade Number, and Effective
   Date and ends the program.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Examiner Invigilate Grade Enquiry] --> B[SXM546CL calls SXM546 with sentinel 99999999]
    B --> C{Sentinel examiner or grade?}
    C -- yes --> D[Zero search fields, hide X-Select key]
    C -- no --> E[Keep values, show X-Select key]
    D --> F[SCRN1 opens, list loaded from first examiner]
    E --> F
    F --> G{User action}
    G -- Cmd01 Return --> H[Exit module]
    G -- Cmd02 Examiner --> I[Open examiner search SXM543CL]
    I --> J{Examiner picked?}
    J -- no --> F
    J -- yes --> K[Reposition list at examiner, resolve name] --> F
    G -- Enter --> L{Status blank, A, or I?}
    L -- no --> M[Error: Please enter valid status code] --> F
    L -- yes --> N[Reload subfile with status filter] --> F
    G -- Roll keys --> O[Load next page of 12 rows] --> F
    G -- Sel I --> P[Open detail screen SCRN4 with audit trail] --> F
    G -- Sel X when enabled --> Q[Return Examiner Id, Grade, Effective Date to caller and end]
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Startup mode | Examiner Id = 99999999 OR Grade Number = 999999 | Zero fields, hide 'X' key; otherwise keep values, show 'X' key |
| Status prompt | Status = '?' | TBLF03 prompt on SZSTSF; result becomes the status |
| Status validity | TBLF04 on SZSTSF returns not-'Y' | ERR,1 "Please enter valid status code.", indicator 22, redisplay |
| Row filter (A) | End Date <> 0 AND End Date < system date | Row skipped (expired) |
| Row filter (I) | End Date = 0 OR End Date >= system date | Row skipped (not expired) |
| Name source | Entity Type = '1' | Teacher Master (STCMST); else Non-Teacher Master (SXMTCH) |
| Selection | Sel = 'I' | Detail screen |
| Selection | Sel = 'X' AND selection enabled | Return row values to caller, end program |

---

## 7. State Transitions

None. The module is a read-only enquiry; it does not change any business record state.

---

## 8. Business Rules

### BR-001: No Controller-Level Authorisation Check

**Rule:** The controller SXM546CL contains no authorisation logic. It does not call
SGM580 or check the user profile; it only declares two variables and calls SXM546.
Access control relies entirely on the calling menu and IBM i object authority.

Source: SXM546CL.CLP lines 7-13 (full program body).

### BR-002: Sentinel Values Control Startup Mode and Selection

**Rule:** When the program receives Examiner Id = 99999999 or Grade Number = 999999, it
treats them as "no value specified": the search fields are zeroed and the 'X - Select
Grade' key is hidden. Any other values are kept as the starting point and the 'X'
selection key is shown. The menu controller always sends 99999999 for the Examiner Id.

Source: SXM546.RPG lines 39-51; SXM546CL.CLP line 8.

### BR-003: Controller Passes Two of Three Declared Parameters

**Rule:** The RPG declares three parameters (Examiner Id, Grade Number, Start Date), but
the controller passes only two. The Grade Number variable has no explicit initial value
in the controller source; the Start Date parameter has no controller-supplied value.

Source: SXM546.RPG lines 34-37; SXM546CL.CLP lines 8-12.

### BR-004: Record Status Filter Must Be Valid

**Rule:** The Record Status selection accepts blank (all), A (active), or I (inactive).
'?' opens the status-value prompt (business table SZSTSF via TBLF03). Any other value is
rejected with "Please enter valid status code."

Source: SXM546.RPG lines 106-129.

### BR-005: Status Filter Semantics (Active / Inactive / All)

**Rule:** The filter is based only on the assignment's End Date compared with the current
system date: A hides rows whose End Date is set and in the past; I shows only rows whose
End Date is set and in the past; blank shows all. The Effective Date is not part of the
filter.

Source: SXM546.RPG lines 246-257.

### BR-006: Examiner Id Search Positions the List

**Rule:** Cmd02 opens SXM543CL with the current Examiner Id. A picked examiner
repositions the list and resolves the name; a cancelled search redisplays the screen.

Source: SXM546.RPG lines 84-102.

### BR-007: Examiner Names Are Resolved by Entity Type

**Rule:** Entity Type '1' resolves the Related Number against the Teacher Master; any
other type resolves against the Non-Teacher/Examiner Master. The display name is built
from three name parts by ARR004. Missing references leave the name blank without error.

Source: SXM546.RPG lines 91-100, 196-223, 357-379.

### BR-008: Subfile Pages Sequentially at 12 Rows

**Rule:** Rows are loaded from SXMIVG starting at the current Examiner Id position, 12
per page, enriched with examiner number/type, grade name/description, and dates converted
to DD/MM/YYYY.

Source: SXM546.RPG lines 53, 141-144, 237-300.

### BR-009: Detail View (Sel 'I')

**Rule:** The detail screen shows examiner identity, entity-type description (STCTTY),
grade name and description, effective/end dates, and the last-update audit trail with the
user name resolved from the School User master.

Source: SXM546.RPG lines 304-353.

### BR-010: Selection (Sel 'X') Returns the Row to the Caller

**Rule:** When selection is enabled, Sel 'X' copies the row's Examiner Id, Grade Number,
and Effective Date into the parameter fields and ends, returning the pick to the calling
maintenance program. On the menu path the key is hidden.

Source: SXM546.RPG lines 158-167.

### BR-011: Invigilate Grade Rows Are Keyed by a 3-Part Key

**Rule:** An assignment is uniquely identified by Examiner Id + Grade Number + Effective
Date; the detail view chains on this key and the browse positions by Examiner Id.

Source: SXM546.RPG lines 225, 306-309, 339.

---

## 9. User Stories

### US-001 | Open the Enquiry

**As a** Examination Administration user,
**I want to** open the Examiner Invigilate Grade Enquiry from the menu,
**so that** I can review which exam grades each examiner is registered to invigilate.

**Priority:** P0 -- Must Have | **Confidence:** High (launch); controller performs no
authorisation check.

#### Acceptance Criteria

- Given I select the menu option, when the system runs SXM546CL, then SXM546 is called
  with the sentinel Examiner Id 99999999, the search fields start empty, the list is
  positioned at the beginning, and the 'X - Select Grade' key is hidden.
- Given the screen opens: the title reads "Search For Examiner Invigilate Grade", with a
  "Start at Examiner Id" entry field (with the resolved examiner name beside it) and a
  "Sel all/active/inactive" status field.
- Given the controller: no School User (SGM580) check is performed.

### US-002 | Browse Invigilate Grade Assignments with Status Filtering

**As a** Examination Administration user,
**I want to** page through invigilate grade assignments and filter them by record status,
**so that** I can review current and expired examiner assignments separately.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the list is displayed: each row shows the Examiner Id, the Teacher/Examiner
  Number, the Type, the Grade name and Description, the Effective Date, and the End Date
  (DD/MM/YYYY).
- Given I enter status A and press Enter: only non-expired assignments are shown (rows
  with an End Date earlier than today are hidden; rows without an End Date are shown).
- Given I enter status I and press Enter: only expired assignments are shown.
- Given I leave the status blank: all assignments are shown.
- Given any other status value: "Please enter valid status code." is shown.
- Given I press the Roll-Up key: the next page of up to 12 rows is loaded.
- Given a missing reference record while browsing: the affected fields are left blank.

### US-003 | Position the List at a Specific Examiner

**As a** Examination Administration user,
**I want to** start the list at a specific Examiner Id, by typing it or using the
examiner search,
**so that** I can quickly find one examiner's assignments.

**Priority:** P1 -- Should Have | **Confidence:** High (direct entry); Medium (search
program not staged)

#### Acceptance Criteria

- Given I type an Examiner Id and press Enter: the list is positioned at that examiner's
  first assignment and the name is displayed beside the search field.
- Given I press Cmd02: the examiner search (SXM543CL) opens.
- Given I pick an examiner: the list is repositioned at that examiner.
- Given I cancel the search: the screen is redisplayed unchanged.
- Given the search layout of SXM543CL: Unable to determine from source code.

### US-004 | View the Detail of One Assignment

**As a** Examination Administration user,
**I want to** open a full detail view of one assignment,
**so that** I can see the grade description, examiner type description, and who last
updated the record.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I type 'I' on a row and press Enter: the detail screen (SCRN4) opens.
- Given the detail screen: it shows Examiner Id and name, Teacher Number and Teacher
  Type (with description), Invigilate Grade (number, name, description), Effective and
  End Dates, and Last Updated By/Date/Time.
- Given I press Cmd01 on the detail screen: I return to the list.

### US-005 | Return a Selected Assignment to a Calling Program

**As a** Maintenance-program user (indirect),
**I want to** pick an invigilate grade row so the calling program receives the Examiner
Id, Grade Number, and Effective Date,
**so that** the calling screen can continue with the picked assignment.

**Priority:** P2 -- Nice to Have | **Confidence:** Medium (caller not identified)

#### Acceptance Criteria

- Given selection is enabled and I type 'X' on a row: the program returns the Examiner
  Id, Grade Number, and Effective Date to the caller and ends.
- Given the menu path: the 'X' key is hidden.
- Given the calling program's identity: Unable to determine from source code.

---

## 9A. Embedded ERD (Business View)

> **Module:** Examiner Invigilate Grade Enquiry (SXM546CL / SXM546)
> **Physical Files:** SXMIVG, SXMENR, SGMGRD, STCMST, SXMTCH, SCHUSR, MENUCTL

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examiner Invigilate Grade Assignment | SXMIVG | Not staged | Examiner Id + Grade Number + Effective Date | Central; browsed and detail-chained; read-only |
| Examiner Master | SXMENR | Not staged | Examiner Id | Entity Type and Related Number |
| Exam Grade Master | SGMGRD | Not staged | Grade Number | Grade Name and Description |
| Teacher Master | STCMST | SCSRC (staged copy in SST930 folder) | Teacher Number | Name source for type '1' |
| Non-Teacher / Examiner Master | SXMTCH | Not staged | Examiner Number | Name source for other types |
| School User Master | SCHUSR | _SUBPROGRAMS | School User Number | Updater name on detail |
| System Control | MENUCTL | CTLSRC (_SUBPROGRAMS) | Key 1 | Screen header/footer |

### 9A.2 Entity Definitions

#### 9A.2.1 Examiner Invigilate Grade Assignment (SXMIVG)

**Purpose:** Each record assigns an examiner to an exam grade with an effective date and
an optional end date. Read-only in this module.

> **Gap:** file source not staged; fields below are provable from SXM546.RPG usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Id | SXIRNM | Numeric 8,0 (inferred) | Key 1 (inferred) | "Start at Examiner Id" search value |
| Grade Number | SXIGNU | Numeric 6,0 | Key 2 (inferred) | References Exam Grade Master |
| Effective Date | SXISDT | Numeric 8,0 | Key 3 (inferred) | YYYYMMDD; shown as DD/MM/YYYY |
| End Date | SXIEDT | Numeric 8,0 | -- | 0 = open-ended; drives the status filter |
| Last Updated Date | SXIUDT | Numeric 8,0 | -- | Detail screen |
| Last Updated Time | SXIUTI | Numeric 6,0 | -- | Detail screen |
| Last Updated By | SXIUID | Numeric 5,0 | -- | Resolved to a name via SCHUSR |

#### 9A.2.2 Examiner Master (SXMENR)

> **Gap:** file source not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Id | Unable to determine from source code | Numeric | PK (inferred) | Chain key |
| Entity Type | SXETTY | Character 1 | -- | '1' = teacher; other = non-teacher |
| Related Number | SXRTNU | Numeric 5,0 (inferred) | -- | Teacher or Examiner Number by type |

#### 9A.2.3 Exam Grade Master (SGMGRD)

> **Gap:** file source not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | Unable to determine from source code | Numeric 6,0 (inferred) | PK (inferred) | Chain key |
| Grade Name | SXMGNM | Character 8 | -- | List and detail |
| Grade Description | SXMGDS | Character 25/40 | -- | List and detail |

#### 9A.2.4 Teacher Master (STCMST)

Source: staged copy in `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | PK | Related Number when type '1' |
| First Name (Surname) | STFNAM | Character 12 | -- | Name part 1 for ARR004 |
| Middle or Last Name | STLNAM | Character 16 | -- | Name part 2 |
| Last or Maiden Name | STONAM | Character 16 | -- | Name part 3 |

#### 9A.2.5 Non-Teacher / Examiner Master (SXMTCH)

> **Gap:** file source not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | Unable to determine from source code | Numeric | PK (inferred) | Chain key |
| First Name | SXFNAM | Character (40 after 2011 change) | -- | Name part 1 |
| Middle or Last Name | SXLNAM | Character | -- | Name part 2 |
| Other Name | SXONAM | Character | -- | Name part 3 |

#### 9A.2.6 School User Master (SCHUSR)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School User Number | Unable to determine from source code | Numeric 5,0 (inferred) | PK (inferred) | Chain key |
| School User Name | SCHNAM | Character 30 | -- | "Last Updated By" display |

#### 9A.2.7 System Control (MENUCTL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | SCRN1/SCRN4 header |
| Screen Title | CTLSCR | Character 78 | SCRN3 footer |

### 9A.3 Relationship Descriptions

All relationships are application-enforced only; no database-level constraints are
provable from the staged sources.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examiner Invigilate Grade Assignment | Examiner Master | SXMIVG -> SXMENR | Many-to-one, read-only | Confirmed | Assignment references an Examiner Id |
| R-002 | Examiner Invigilate Grade Assignment | Exam Grade Master | SXMIVG -> SGMGRD | Many-to-one, read-only | Confirmed | Assignment references a Grade Number |
| R-003 | Examiner Master | Teacher Master | SXMENR -> STCMST | Many-to-one (conditional) | Confirmed | Type '1' -> Teacher Number |
| R-004 | Examiner Master | Non-Teacher Master | SXMENR -> SXMTCH | Many-to-one (conditional) | Confirmed | Other types -> Examiner Number |
| R-005 | Examiner Invigilate Grade Assignment | School User Master | SXMIVG -> SCHUSR | Many-to-one (conditional) | Confirmed | Last Updated By name resolution |
| R-006 | Examiner Invigilate Grade Assignment | System Control | SXMIVG -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text |

### 9A.4 Key Design Notes

- 3-part composite key (Examiner Id + Grade Number + Effective Date).
- Read-only module; the 'X' selection returns values in memory only.
- Sequential browse positioned by Examiner Id; End-Date-only filtering.
- Dates stored YYYYMMDD, displayed DD/MM/YYYY via DAT507.
- Best-effort name resolution on the browse path.

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAMINER_ASSIGNMENT {
        numeric ExaminerId FK
        numeric GradeNumber FK
        numeric EffectiveDate
        numeric EndDate
        numeric LastUpdateDate
        numeric LastUpdateTime
        numeric LastUpdateUser
    }
    EXAMINER_MASTER {
        numeric ExaminerId PK
        string EntityType
        numeric RelatedNumber
    }
    EXAM_GRADE_MASTER {
        numeric GradeNumber PK
        string GradeName
        string GradeDescription
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleLastName
        string OtherName
    }
    NON_TEACHER_MASTER {
        numeric ExaminerNumber PK
        string FirstName
        string MiddleLastName
        string OtherName
    }
    SCHOOL_USER_MASTER {
        numeric SchoolUserNumber PK
        string SchoolUserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAMINER_ASSIGNMENT }o--|| EXAMINER_MASTER : "assigned to examiner"
    EXAMINER_ASSIGNMENT }o--|| EXAM_GRADE_MASTER : "for exam grade"
    EXAMINER_MASTER }o--o| TEACHER_MASTER : "type 1 names"
    EXAMINER_MASTER }o--o| NON_TEACHER_MASTER : "other types names"
    EXAMINER_ASSIGNMENT }o--o| SCHOOL_USER_MASTER : "last updated by"
    SYSTEM_CONTROL ||--o{ EXAMINER_ASSIGNMENT : "screen header for"
```

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Record Status (Enter) | Blank, A, I, or '?' prompt; validated against SZSTSF via TBLF04 | "Please enter valid status code." |

No other field validation exists; a non-existent starting Examiner Id simply yields an
empty list.

---

## 11. Business Objects

| Object | Type | Notes |
|---|---|---|
| Examiner invigilate grade assignment | Business record (SXMIVG) | Examiner + grade + effective date, optional end date |
| Record status filter | User selection | Blank / A / I, validated against SZSTSF |
| Selection payload | Return values | Examiner Id, Grade Number, Effective Date (Sel 'X' path) |

---

## 12. Database Analysis

### 12.1 SXMIVG -- Examiner Invigilate Grade Assignments (central)

Read-only. Sequential browse positioned by Examiner Id (SETLL); detail chained on
Examiner Id + Grade Number + Effective Date. End Date drives the status filter. File
definition not staged; layout above is usage-inferred.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAMINER_ASSIGNMENT {
        numeric ExaminerId FK
        numeric GradeNumber FK
        numeric EffectiveDate
        numeric EndDate
        numeric LastUpdateDate
        numeric LastUpdateTime
        numeric LastUpdateUser
    }
    EXAMINER_MASTER {
        numeric ExaminerId PK
        string EntityType
        numeric RelatedNumber
    }
    EXAM_GRADE_MASTER {
        numeric GradeNumber PK
        string GradeName
        string GradeDescription
    }
    EXAMINER_ASSIGNMENT }o--|| EXAMINER_MASTER : "assigned to examiner"
    EXAMINER_ASSIGNMENT }o--|| EXAM_GRADE_MASTER : "for exam grade"
```

### 12.2 SXMENR / SGMGRD / STCMST / SXMTCH / SCHUSR / MENUCTL

Read-only reference masters (see Entity Definitions in section 9A). STCMST, SCHUSR, and
MENUCTL have staged definitions; SXMENR, SGMGRD, and SXMTCH do not.

---

## 13. Data Flow

1. Controller passes Examiner Id (sentinel 99999999) and Grade Number to the program.
2. Program reads MENUCTL (header), retrieves the system date (DAT508/DAT507).
3. List load reads SXMIVG sequentially, enriching each row from SXMENR, SGMGRD,
   STCMST/SXMTCH (via ARR004), converting dates with DAT507.
4. Detail view chains SXMIVG (3-part key), SGMGRD, SCHUSR, and validates the entity type
   via TBLF04 (STCTTY).
5. Sel 'X' writes the row's key values back into the program parameters (return to
   caller); no database writes occur anywhere.

---

## 14. User Interface Analysis

### SCRN1 -- Search and List (SXM546-1)

Header: system name (MENUCTL), current date/time. Fields: "Start at Examiner Id..."
(input, with resolved name output), "Sel all/active/inactive" (input, '?' prompt hint,
"(Blank - All)" note). Subfile columns: Sel, Examiner Id, Teacher/Examiner Number, Type,
Grade, Description, Effective Date, End Date. Command keys: Cmd01 End, Cmd02 Examiner,
Roll keys to page; 'X-Select Grade' shown only when selection is enabled; "Sel:
I-View Details" shown when rows exist. Error line on the SCRN3 overlay (row 20).

### SCRN4 -- Examiner Invigilate Grade Details (SXM546-2)

Display-only: Examiner Id and name, Teacher Number, Teacher Type (+ description),
Invigilate Grade (number, name, description), Effective Date, End Date, Last Updated
By/Date/Time. Cmd01 = Return.

---

## 15. Reports

No print function or printer file in the staged source.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Purpose | Availability |
|---|---|---|
| SXM543CL | Examiner Id search popup (Cmd02) | Not found |
| ARR004 | Assemble display name from three name parts | Available (staged in _SUBPROGRAMS) |
| TBLF03 | Business-table value prompt | Available (MMSRC) |
| TBLF04 | Business-table validation/description (SZSTSF, STCTTY) | Available (MMSRC) |
| DAT507 | Date conversion DMY<->YMD | Available (CTLSRC) |
| DAT508 | Current screen date with century | Available (staged in _SUBPROGRAMS) |

### 16.2 Display Files

SXM546FM (SCRN1, SCRN2, SCRN3, SCRN4) -- staged.

---

## 17. Error Handling

One application message: ERR,1 "Please enter valid status code." (invalid record
status). ERR,2-ERR,4 are declared but never assigned. No MONMSG; IBM i system messages
surface directly.

---

## 18. Security

No School User (SGM580) check, no user-profile check, no access level in the controller
or the program. Contrast with sibling exam controllers (SXM657CL, SXM625CL) which call
SGM580 with MINLVL=1. The module is read-only, which limits the exposure.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[SXM546CL]
    CLP --> RPG[SXM546]
    RPG --> SXM543CL[SXM543CL - examiner search, not staged]
    RPG --> ARR004[ARR004 - name assembly]
    RPG --> TBLF03[TBLF03 - table prompt]
    RPG --> TBLF04[TBLF04 - table validation]
    RPG --> DAT507[DAT507 - date conversion]
    RPG --> DAT508[DAT508 - screen date]
```

| Level | Program | Notes |
|---|---|---|
| 0 | SXM546CL | Controller |
| 1 | SXM546 | Main program |
| 2 | SXM543CL, ARR004, TBLF03, TBLF04, DAT507, DAT508 | Utilities and search |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    CLP[SXM546CL] --> RPG[SXM546]
    RPG --> DSPF[SXM546FM display]
    RPG --> IVG[(SXMIVG)]
    RPG --> ENR[(SXMENR)]
    RPG --> GRD[(SGMGRD)]
    RPG --> TCH[(STCMST)]
    RPG --> MTCH[(SXMTCH)]
    RPG --> USR[(SCHUSR)]
    RPG --> CTL[(MENUCTL)]
    RPG --> SRCH[SXM543CL - not staged]
    RPG --> UTIL[ARR004 / TBLF03 / TBLF04 / DAT507 / DAT508]
```

---

## 21. Logical Architecture

Presentation: SXM546FM (list + detail). Control: SXM546 (browse, filter, selection
return). Data: read-only access to SXMIVG plus reference masters. Utilities: shared date,
name, and table programs. No persistence layer beyond the IBM i files.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1 | Process Flow | Section 5.2 |
| fig2 | Component Dependency | Section 20 |
| fig3 | Call Hierarchy | Section 19 |
| fig4 | ERD | Section 12.1 / 9A.5 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Moderate: one control loop with indicator-driven handlers (Cmd01/Cmd02, status
validation, reload on change, roll page, selection loop), three subroutines, and a
page-load routine with enrichment chains. No writes.

### 23.2 Notable Patterns

- Sentinel-value protocol (99999999 / 999999) shared with sibling exam programs.
- Indicator 72 gates the 'X' selection key -- the same program serves both menu browse
  and maintenance-caller pick modes.
- Indicator-driven subfile control (50 clear, 51 has-rows, 55 end-of-file).
- Business-table validation pattern (TBLF03 prompt / TBLF04 validate) for status and
  entity-type codes.

### 23.3 Missing Documentation

- SXM543CL / SXM543 source and screen not staged.
- SXMIVG, SXMENR, SGMGRD, SXMTCH file definitions not staged.
- The calling maintenance program for the 'X' selection path is not identifiable from
  the staged source.

### 23.4 Commented-out / removed code

None found in SXM546.RPG or SXM546CL.CLP (the header modification history records only
the 2011 recompile for the SXMTCH address-field change).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Access | Availability |
|---|---|---|---|
| SXMIVG | Physical | Read (browse + detail chain) | Not found |
| SXMENR | Physical | Read | Not found |
| SGMGRD | Physical | Read | Not found |
| STCMST | Physical | Read | Available (staged copy in SST930 folder) |
| SXMTCH | Physical | Read | Not found |
| SCHUSR | Physical | Read | Available (staged in _SUBPROGRAMS) |
| MENUCTL | Physical | Read | Available (CTLSRC; staged in _SUBPROGRAMS) |

### A.2 Programs

| Program | Availability |
|---|---|
| SXM543CL | Not found |
| ARR004 | Available (staged in _SUBPROGRAMS) |
| TBLF03 | Available (MMSRC) |
| TBLF04 | Available (MMSRC) |
| DAT507 | Available (CTLSRC) |
| DAT508 | Available (staged in _SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM546FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

1 CLP + 1 RPG + 1 DSPF staged. 6 callee programs (5 Available, 1 Not found). 7 database
files (3 Available, 4 Not found).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM546CL.CLP | 14 | 01_SOURCE_FILE\SXM546_Examiner_Invigilate_Grade_Enquiry\ |
| SXM546.RPG | 382 | 01_SOURCE_FILE\SXM546_Examiner_Invigilate_Grade_Enquiry\ |
| SXM546FM.DSPF | 163 | 01_SOURCE_FILE\SXM546_Examiner_Invigilate_Grade_Enquiry\ |

Full text of each file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### SXM546CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM546 | Main enquiry program (PARM &EXM &GRD) | 01_SOURCE_FILE\SXM546_Examiner_Invigilate_Grade_Enquiry\ |

### SXM546.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | Screen date with century | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |
| DAT507 | Date conversion DMY<->YMD | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg |
| SXM543CL | Examiner Id search (Cmd02) | Not staged |
| TBLF03 | SZSTSF value prompt | Available (MMSRC) |
| TBLF04 | SZSTSF / STCTTY validation and description | Available (MMSRC) |
| ARR004 | Name assembly from three name parts | 01_SOURCE_FILE\_SUBPROGRAMS\ARR004.rpg |

---

*End of SXM546 Functional Specification -- Business View v2.0*
*Built from staged sources: SXM546CL.CLP, SXM546.RPG, SXM546FM.DSPF*