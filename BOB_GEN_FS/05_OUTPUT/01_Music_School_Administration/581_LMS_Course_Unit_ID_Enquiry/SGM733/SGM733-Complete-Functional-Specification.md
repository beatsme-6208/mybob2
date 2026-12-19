# SGM733 -- LMS Course Unit ID Enquiry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Area:** 01 -- Music School Administration | **Module:** LMS (S581)
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400
> **Generated:** December 2026

---

## Diagram Files

The following diagrams are defined in this document as mermaid source blocks. Rendered
images are to be created separately.

| Figure | File | Section | Description | Mermaid source location |
|---|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 | Main process flow | Section 5.2 of this document |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency | Section 20 of this document |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Call hierarchy | Section 19 of this document |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.4 / 9A | Entity relationship | Section 9A of this document |

Status of all figures: to be rendered separately.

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

SGM733CL/SGM733 is the LMS Course Unit ID Enquiry module for the Yamaha Music (Asia)
AS/400 School Administration System. It provides a read-only, key-positioned browse of the
SLMCCT LMS Course Unit register: the user starts at any LMS Course Unit ID, filters by
status (Active / Inactive / all), pages through 15-row subfile listings, and opens a
detail screen that resolves the parent course unit description, the class type text, the
status text, and the last-updated audit information.

The program also supports a selection mode used by a calling maintenance program: when
started with a non-'I' mode flag, an X selection key appears and selecting a row returns
the chosen LMS Course Unit ID to the caller.

The CL wrapper performs no authentication call of its own; access is enforced by the
calling menu and IBM i object authority.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| SGM733CL | CLP | 11 | BIBASSRC/SCSRC | CL wrapper -- passes LMS Course Unit ID and mode flag to SGM733 |
| SGM733 | RPG OPM | 225 | BIBASSRC/SCSRC | Enquiry program (subfile listing + detail) |
| SGM733FM | DDS DSPF | 158 | BIBASSRC/SCSRC | Display file (SCRN1 control, SCRN2 rows, SCRN3 keys, SCRN4 detail) |

### 1.2 Scope

This document covers all three staged source members of the SGM733 family plus the
documented interface of the shared utilities it calls (DAT508, DAT507, TBLF04). The
calling maintenance program that uses selection mode is not staged; its behaviour is
outside scope and marked accordingly.

---

## 2. Program Overview

### 2.1 SGM733CL -- CL Wrapper

| Attribute | Value |
|---|---|
| Program Name | SGM733CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 11 |
| Purpose | Passes a blank LMS Course Unit ID and the mode flag 'I' (enquiry) to SGM733 |
| Entry Parameters | None; declares &LCNID (char 8) and &MTDEQ (char 1, default 'I') |
| External Calls | SGM733 only |
| Auth Check | None -- no SGM580 or GETUSR call in this wrapper |

### 2.2 SGM733 -- LMS Course Unit ID Enquiry RPG

| Attribute | Value |
|---|---|
| Program Name | SGM733 |
| Program Type | OPM RPG (fixed format) |
| Library | BIBASSRC/SCSRC |
| Lines | 225 |
| Purpose | Subfile enquiry/selection over SLMCCT with a detail screen |
| Entry Parameters | YLCNID (8, LMS Course Unit ID, updated in selection mode), YMTDEQ (1, mode flag: 'I' enquiry, other = selection) |
| Subroutines | NEWOPT (re-position and reload subfile), LDSFLE (load one subfile page), DSPDTL (display detail) |
| Files Accessed | SGM733FM (display), MENUCTL (R), SCHUSR (R), SGMCCUL1 (R), SLMCCT (R) |
| External Calls | DAT508 (system date), DAT507 (date format), TBLF04 (table lookups) |

### 2.3 SGM733FM -- Display File

| Attribute | Value |
|---|---|
| File Name | SGM733FM |
| File Type | DDS Display File (24 x 80, DS3) |
| Record Formats | SCRN1 (subfile control: search fields, 15 rows / 14-page), SCRN2 (subfile rows), SCRN3 (command key line), SCRN4 (detail) |
| Screen Titles | 'LMS Course Unit Enquiry' (SCRN1), 'LMS Course Unit Enquiry' (SCRN4, id SGM733-2) |
| Last Modified | 12/08/2026 by TAYLH (from TS comments in SGM733FM) |

---

## 3. Functional Specification

### 3.1 SGM733CL -- Wrapper

| Field | Description |
|---|---|
| Function Name | SGM733CL |
| Description | Declares the LMS Course Unit ID (blank) and mode flag ('I') and calls SGM733 |
| Trigger | Menu option selection |
| Inputs | None |
| Processing | CALL PGM(SGM733) PARM(&LCNID &MTDEQ); ends. |
| Outputs | Nothing is read back from SGM733 after the call |
| Programs Called | SGM733 |
| Error Conditions | None in this wrapper |

### 3.2 SGM733 -- Initialisation

| Field | Description |
|---|---|
| Function Name | Mainline initialisation |
| Description | Prepares search position, status default, screen header, and system date |
| Processing | 1. If the incoming LMS Course Unit ID is not blank, copy it to the search field. 2. Default the status filter to 'A' (Active). 3. Open, chain (key 1), and close MENUCTL for the header text. 4. Call DAT508 to get the screen date (DDMMYYYY) and DAT507 to store a YYYYMMDD copy. 5. If the mode flag is 'I', the enquiry indicator is off; otherwise it is on (selection mode). |
| Files Used | MENUCTL (chain) |
| Programs Called | DAT508, DAT507 |

### 3.3 SGM733 -- Listing Screen (SCRN1)

| Field | Description |
|---|---|
| Function Name | SCRN1 display and routing |
| Description | Displays the search fields and subfile; routes commands |
| Trigger | Program start and after every return from the detail screen |
| Inputs | LMS Course Unit ID (8), Status (1), subfile rows (SCRN2), selection marks |
| Processing | 1. Write the command key line (SCRN3). 2. EXFMT SCRN1. 3. Cmd01 (KA): exit. 4. Search change indicator (02): re-run NEWOPT and rediscover the listing. 5. If the subfile is empty, rediscover the listing. 6. Otherwise loop over subfile rows: SEL='I' clears the mark, updates the row, and runs DSPDTL; SEL='X' with the selection indicator on copies the row ID to the return parameter and exits; any other SEL value is cleared and the row updated. 7. Return to the listing screen. |
| Programs Called | (via DSPDTL: SGM733 detail logic) |

### 3.4 SGM733 Subroutine: NEWOPT

| Field | Description |
|---|---|
| Function Name | NEWOPT |
| Description | Re-positions SLMCCT at the search field and loads one subfile page |
| Processing | 1. Reset the subfile record counter; clear the subfile. 2. SETLL SLMCCT with the search ID (positions at the first record greater than or equal to it; blank seeks to the start). 3. Call LDSFLE to load a page. 4. Mark the subfile for display. |
| Files Used | SLMCCT (positioned read) |

### 3.5 SGM733 Subroutine: LDSFLE

| Field | Description |
|---|---|
| Function Name | LDSFLE |
| Description | Loads up to one page (15) of SLMCCT records into the subfile, applying the status filter |
| Processing | Loop: READ SLMCCT sequentially; skip records whose status differs from the filter when the filter is not blank; copy ID, description, abbreviation, course unit reference, class type and status into the row fields; write the subfile row; continue until file end or the page indicator turns off. |
| Files Used | SLMCCT (sequential read) |

### 3.6 SGM733 Subroutine: DSPDTL

| Field | Description |
|---|---|
| Function Name | DSPDTL |
| Description | Builds and displays the detail screen (SCRN4) for the selected row |
| Processing | 1. CHAIN SLMCCT by the selected ID; if not found, no detail is shown. 2. Copy ID, description, abbreviation, course unit reference, class type, status, updated time to detail fields. 3. CHAIN SGMCCUL1 by the course unit reference; on success load the unit description and unit number. 4. Call TBLF04 with table partition SLCCTY to translate the class type code to text (blank if not found). 5. Call TBLF04 with table partition SZSTSF to translate the status code to text (blank if not found). 6. Call DAT507 to convert the stored updated date (YMD) to display form (DMY). 7. Copy the updated user number; CHAIN SCHUSR and, if found, load the user name. 8. EXFMT SCRN4; return to the listing. |
| Files Used | SLMCCT (chain), SGMCCUL1 (chain), SCHUSR (chain) |
| Programs Called | TBLF04 (x2), DAT507 |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| CL Wrapper (SGM733CL) | Pass ID (blank) and mode flag to SGM733 | Menu selection | SGM733 launch | -- |
| Initialisation | Set defaults, header, date, mode | Entry parameters | Ready screens | MENUCTL, DAT508, DAT507 |
| Subfile Loader (NEWOPT/LDSFLE) | Position and page the register; apply status filter | Search ID, status | Subfile rows | SLMCCT |
| Command Router (SCRN1) | Route keys: end, re-search, detail, select | User input | Detail or return value | -- |
| Detail Builder (DSPDTL) | Assemble and display full detail | Selected ID | SCRN4 display | SLMCCT, SGMCCUL1, SCHUSR, TBLF04, DAT507 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SGM733CL, which passes a blank LMS Course Unit ID and mode flag 'I' to SGM733.
2. SGM733 copies any incoming ID to the search field, defaults Status to 'A', chains MENUCTL for the header, and fetches the system date via DAT508/DAT507. The mode flag sets the selection-mode indicator (off for 'I').
3. NEWOPT positions SLMCCT at the search ID (SETLL; blank = first record) and LDSFLE loads a 15-row page, skipping records that do not match the status filter.
4. The listing screen displays. Cmd01 ends the program. Changing the ID or Status re-runs the search.
5. Marking a row I and entering clears the mark and runs DSPDTL: SLMCCT is chained for the record; the course unit master is chained for the description and unit number; TBLF04 translates class type (SLCCTY) and status (SZSTSF); DAT507 formats the updated date; SCHUSR resolves the updated-by name; SCRN4 is displayed.
6. In selection mode only, marking a row X and entering copies the row ID into the return parameter and the program exits, returning the ID to the caller.
7. Cmd01 on SCRN4 returns to the listing with the search position preserved.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu option LMS Course Unit ID Enquiry selected] --> B[SGM733CL passes blank ID and mode flag to SGM733]
  B --> C{Mode flag is I for enquiry}
  C -- Yes --> D[Enquiry mode: I selection key only]
  C -- No --> E[Selection mode: X selection key also enabled]
  D --> F[Load screen header from menu control file]
  E --> F
  F --> G[Position LMS Course Unit register at entered ID]
  G --> H[Load one page of records into subfile, filtered by status]
  H --> I[Listing screen displayed]
  I --> J{User action}
  J -- Cmd01 End --> K[Exit module]
  J -- New ID or status and Enter --> H
  J -- I on a row in enquiry mode --> L[Detail screen: unit ID, description, course unit, class type, status, last updated info]
  J -- X on a row in selection mode --> M[Return selected LMS Course Unit ID to caller and exit]
  L --> I
```

---

## 6. Decision Logic

### 6.1 Mode Selection

| Condition | Action |
|---|---|
| Mode flag = 'I' | Selection-mode indicator off; only the I enquiry key is effective |
| Mode flag other than 'I' | Selection-mode indicator on; X key lit; X selection returns the ID to the caller |

### 6.2 Status Filter

| Condition | Action |
|---|---|
| Status filter = 'A' | Only records with status 'A' are loaded into the subfile |
| Status filter = 'I' | Only records with status 'I' are loaded |
| Status filter blank | All records are loaded |
| Any other value | No record matches, so the subfile is empty |

### 6.3 Subfile Row Selection

| Condition | Action |
|---|---|
| SEL = 'I' | Mark cleared, row updated, detail screen shown for that ID |
| SEL = 'X' and selection indicator on | Row ID copied to return parameter; program ends |
| SEL = 'X' and selection indicator off | Treated as invalid: mark cleared, row updated, no detail |
| SEL blank | Row left as-is |
| SEL any other value | Mark cleared, row updated, no detail, no message |

### 6.4 Detail Lookup Outcomes

| Lookup | Found | Not Found |
|---|---|---|
| SLMCCT chain by selected ID | Detail built and shown | No detail shown; control returns to the listing loop |
| SGMCCUL1 chain by course unit reference | Unit description and number shown | Description and number blank |
| TBLF04 SLCCTY for class type | Text shown | Text blank |
| TBLF04 SZSTSF for status | Text shown | Text blank |
| SCHUSR chain by updated-by number | Name shown | Name blank |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Initialisation | Program start | Listing screen (NEWOPT run, SCRN1 displayed) |
| Listing -- empty subfile | No records matched | Listing screen re-displayed with no rows |
| Listing -- populated | Row marked I + Enter | Detail screen (SCRN4) |
| Listing -- populated | Row marked X + Enter (selection mode) | Program exit with ID returned |
| Detail screen | Cmd01 | Listing screen (position preserved) |
| Listing screen | Cmd01 | Program exit |
| Any screen | Search change + Enter | Listing screen re-loaded (NEWOPT) |

---

## 8. Business Rules

The full business rules for this module (embedded verbatim from
`SGM733-Business-Rules-Wiki.md`, section 4):

### BR-001: No In-Module Authentication Call

**Rule:** The CL wrapper SGM733CL contains no call to an authorisation program. Neither
SGM580 (school user check) nor any group/user check is performed inside this module. Access
to the module is therefore enforced by the calling menu and by IBM i object authority over
the SGM733CL object.

Source: SGM733CL.CLP lines 1-11; S501-S600 instructions section 10.4.

### BR-002: Two Operating Modes -- Enquiry and Selection

**Rule:** The module operates in enquiry mode when the mode flag is 'I', and in selection
mode when the mode flag is any other value. From the menu the user can only view; a
calling maintenance program can reuse the screens as a pick-list, selecting a row returns
the chosen LMS Course Unit ID to the caller and exits.

Source: SGM733.RPG lines 20-52; SGM733FM.DSPF line 93.

### BR-003: Status Filter Defaults to Active

**Rule:** When the screen opens, the Status field is preset to 'A' (Active). The user may
change it to 'I' (Inactive) or leave it blank for all records; changing the value re-runs
the search.

Source: SGM733.RPG line 27; SGM733FM.DSPF lines 75-79; SGM733.RPG lines 132-135.

### BR-004: Search Starts at the Entered ID and Lists Onward

**Rule:** The listing is a key-positioned browse: it starts at the LMS Course Unit ID the
user typed (or the first record if blank) and lists every matching record from that point
onward, 15 rows per page.

Source: SGM733.RPG line 117; lines 125-160; SGM733FM.DSPF lines 29-30.

### BR-005: Detail Screen Resolves the Parent Course Unit

**Rule:** The detail screen shows the course unit description and unit number by looking up
the course unit master with the abbreviation stored on the LMS Course Unit record. A failed
lookup leaves those areas blank.

Source: SGM733.RPG lines 176-178.

### BR-006: Class Type and Status Codes Are Translated to Text

**Rule:** The LMS class type code is translated from shared table partition SLCCTY and the
status code from SZSTSF using the shared table lookup utility; a code with no table entry
leaves the text area blank.

Source: SGM733.RPG lines 180-205.

### BR-007: Last-Updated-By Name Resolved From the School User Register

**Rule:** The last-updated-by user number stored on the LMS Course Unit record is looked up
in the school user register to obtain the display name; a missing user leaves the name
blank.

Source: SGM733.RPG lines 216-218.

### BR-008: Last-Updated Date Stored Year-First, Displayed Day-First

**Rule:** The last updated date is stored as an 8-digit numeric value in year-month-day
order and displayed as a day/month/year date.

Source: SGM733.RPG lines 208-212.

### BR-009: The Module Is Read-Only

**Rule:** This module never creates, updates, or deletes any database record.

Source: SGM733.RPG (no write/update/delete operations in source).

### BR-010: Invalid Selection Marks Are Silently Cleared

**Rule:** On the listing, only 'I' (or 'X' in selection mode) in the Sel column has an
effect; any other value is cleared and the listing re-displayed with no message.

Source: SGM733.RPG lines 92-99.

### BR-011: Detail Screen Returns to the Same Listing

**Rule:** From the detail screen, Cmd01 returns to the listing with the search position and
subfile contents preserved; the selection mark on the viewed row is cleared when the detail
is opened.

Source: SGM733.RPG lines 82-85, 98-103.

### BR-012: Screen Header Text Comes From the Menu Control File

**Rule:** The screen header text is retrieved from the shared menu control file (chain key
1) at program start, before any screen is shown.

Source: SGM733.RPG lines 31-33.

---

## 9. User Stories

The full user stories for this module (embedded verbatim from `SGM733-User-Stories.md`):

### US-001 | Access the LMS Course Unit ID Enquiry

**As a** LMS administrator,
**I want to** open the LMS Course Unit ID Enquiry screen from the menu,
**so that** I can review the register of LMS Course Unit IDs.

**Priority:** P0 -- Must Have

**Acceptance Criteria:**
- Given I select the menu option, when the CL wrapper starts the program, then the search
  and listing screen opens with the Status field already set to Active.
- Given I select the menu option, when the screen opens, then the current date and time
  are shown in the header and the screen title reads LMS Course Unit Enquiry.
- Given the module is invoked by the menu, when the mode flag is 'I', then only the I
  (enquiry) selection key is available and no ID is returned to anyone.

**Business Rules Covered:** BR-001, BR-002, BR-003, BR-012

### US-002 | Search and Page Through LMS Course Unit IDs

**As a** LMS administrator,
**I want to** start the listing at any LMS Course Unit ID I type in,
**so that** I can quickly reach the part of the register I am interested in.

**Priority:** P0 -- Must Have

**Acceptance Criteria:**
- Given I type an ID and press Enter, when the module positions the register at that ID,
  then the listing shows that unit and every unit with a higher ID, 15 rows per page.
- Given I leave the ID blank, when I press Enter, then the listing starts at the first
  record in the register.
- Given I reach the end of a page, when I press the roll keys, then the next page loads
  until no more records remain.
- Given the register contains no records at or after my ID, when I press Enter, then the
  subfile is empty and the screen simply re-displays with no rows.

**Business Rules Covered:** BR-004

### US-003 | Filter the Listing by Status

**As a** LMS administrator,
**I want to** show only Active units, only Inactive units, or all units,
**so that** the listing contains exactly the population I need.

**Priority:** P1 -- Should Have

**Acceptance Criteria:**
- Given the screen just opened, when I read the Status field, then it already contains A
  and the listing shows only active units.
- Given I change Status to I and re-enter, when the listing reloads, then only inactive
  units are shown.
- Given I blank the Status field and re-enter, when the listing reloads, then active and
  inactive units are both shown.
- Given I change the status, when the module re-runs the search, then the page position
  resets to the first matching record.

**Business Rules Covered:** BR-003

### US-004 | View the Full Detail of an LMS Course Unit

**As a** LMS administrator,
**I want to** open the detail screen for any unit in the listing,
**so that** I can see the complete information including the linked course unit and the
last update history.

**Priority:** P0 -- Must Have

**Acceptance Criteria:**
- Given I mark a row with I and press Enter, when the detail screen opens, then it shows
  the Course Unit ID, description, abbreviation, course unit, course unit number, LMS class
  type with its text, status with its text, last updated by (number and name), last updated
  date and time.
- Given the unit's course unit reference has no matching course unit master record, when
  the detail opens, then the description and unit number areas are blank while the rest of
  the detail is still shown.
- Given the class type code or status code has no matching entry in the shared tables,
  when the detail opens, then the corresponding text area is blank.
- Given I press Cmd01 on the detail screen, when I return, then I am back on the same
  listing page with my search position preserved.

**Business Rules Covered:** BR-005, BR-006, BR-007, BR-008, BR-010, BR-011

### US-005 | Select an LMS Course Unit ID for a Calling Maintenance Program

**As a** user of the LMS Course Unit maintenance screen,
**I want to** be dropped into this listing with an X selection key,
**so that** I can pick an LMS Course Unit ID and have it filled back into my maintenance
screen.

**Priority:** P1 -- Should Have | Confidence: Medium (caller program not staged)

**Acceptance Criteria:**
- Given the maintenance program starts this module with a non-'I' mode flag, when the
  screen opens, then the command key line additionally shows X - Select record.
- Given I mark a row with X and press Enter, when the module ends, then the selected LMS
  Course Unit ID is returned to the calling program.
- Given I mark a row with I instead, when the detail screen opens, then no ID is returned
  and I can keep browsing.
- Given I enter any other value in the Sel column, when I press Enter, then the value is
  cleared and the listing re-displays with no ID returned.

**Business Rules Covered:** BR-002, BR-010

---

## 9A. Embedded ERD (Business View)

The full ERD content of `SGM733-ERD.md` (embedded in full, not summarised):

### 9A.1 Entity Overview

Four database files are accessed by the SGM733 module. The central entity is the
**LMS Course Unit** register (SLMCCT), read-only in this module.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| LMS Course Unit | SLMCCT | LMS Course Unit ID | Central register -- positioned, paged, and detailed by SGM733 |
| Course Unit Master | SGMCCUL1 | Course Unit Abbreviation | Reference -- description and unit number on the detail screen |
| School User | SCHUSR | User Number | Reference -- last-updated-by name on the detail screen |
| System Control | MENUCTL | Control Key (1) | Reference -- screen header text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LMS_COURSE_UNIT {
        char LmsCourseUnitId PK
        char Description
        char Abbreviation
        char CourseUnitRef FK
        char ClassType
        char Status
        num LastUpdatedDate
        num LastUpdatedTime
        num LastUpdatedBy FK
    }
    COURSE_UNIT_MASTER {
        char CourseUnitRef PK
        char UnitDescription
        num UnitNumber
    }
    SCHOOL_USER {
        num UserNumber PK
        char UserName
    }
    SYSTEM_CONTROL {
        num ControlKey PK
        char ScreenTitle
    }
    LMS_COURSE_UNIT }o--o| COURSE_UNIT_MASTER : "described by"
    LMS_COURSE_UNIT }o--o| SCHOOL_USER : "last updated by"
    LMS_COURSE_UNIT }o--o| SYSTEM_CONTROL : "screen header"
```

### 9A.3 Entity Definitions

#### 9A.3.1 LMS Course Unit (SLMCCT)

**Purpose:** The register of LMS Course Unit links. Each record connects an LMS course
unit ID to a parent course unit (by abbreviation) and an LMS class type, with a status and
audit fields. Read-only in this module. Field types are inferred from staged RPG/DSPF
usage; the PF is not staged.

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID | Character 8 | Unique identifier; search and listing key |
| Description | Character 33 | Description of the LMS course unit |
| Abbreviation | Character 8 | Abbreviation of the unit |
| Course Unit Reference | Character 8 | Abbreviation of the parent course unit (looked up in the course unit master) |
| LMS Class Type | Character 10 | Class type code; text resolved from shared table partition SLCCTY |
| Status | Character 1 | A active / I inactive; text resolved from shared table partition SZSTSF |
| Last Updated Date | Numeric 8,0 | YYYYMMDD; displayed as DD/MM/YYYY |
| Last Updated Time | Numeric 6,0 | HHMMSS |
| Last Updated By | Numeric 5,0 | School user number; name resolved from the school user register |

#### 9A.3.2 Course Unit Master (SGMCCUL1)

**Purpose:** Master list of course units; used read-only to resolve the description and
unit number for the course unit referenced by an LMS Course Unit.

| Field | Type | Business meaning |
|---|---|---|
| Course Unit Reference | Character 8 | Abbreviation used as the lookup key by this module |
| Unit Description | Character 40 | Full description of the course unit, shown on the detail screen |
| Unit Number | Numeric 6,0 | Numeric unit identifier, shown on the detail screen |

#### 9A.3.3 School User (SCHUSR)

**Purpose:** Register of school users; used read-only to resolve the last-updated-by user
number into a display name.

| Field | Type | Business meaning |
|---|---|---|
| User Number | Numeric 5,0 | Unique school user identifier |
| User Name | Character 30 | Display name shown as Last Updated By |

#### 9A.3.4 System Control (MENUCTL)

**Purpose:** Shared screen header store; chained once with key 1 to fill the screen title
areas.

| Field | Type | Business meaning |
|---|---|---|
| Control Key | Numeric 1,0 | Fixed value 1 for this chain |
| Screen Title | Character 40+78 | Header text shown at the top and bottom of the screens |

### 9A.4 Relationship Descriptions

| From | To | Relationship | How it is used |
|---|---|---|---|
| LMS Course Unit | Course Unit Master | Many-to-one (optional) | The Course Unit Reference is looked up to fetch the description and unit number for the detail screen. A missing match leaves those areas blank. |
| LMS Course Unit | School User | Many-to-one (optional) | The Last Updated By user number is looked up to fetch the display name. A missing match leaves the name blank. |
| LMS Course Unit | System Control | Display-only | Chained at program start; supplies the header text. Not a data relationship. |

### 9A.5 Key Design Notes

1. **Read-only module.** No entity is created, updated, or deleted by SGM733.
2. **Optional lookups.** The course unit master and school user lookups are non-mandatory;
   the program tolerates a missing match by displaying blanks.
3. **Code-to-text translation outside the schema.** Class type and status text come from
   shared table partitions (SLCCTY, SZSTSF) via the table lookup utility.
4. **Dates stored as plain numeric** (YYYYMMDD) and converted at display time by a shared
   date utility.

### 9A.6 Known Gaps and Migration Notes

- The physical file definitions for SLMCCT, SGMCCUL1, SCHUSR and MENUCTL are not staged in
  this module folder; field types are inferred from the staged RPG and display file usage.
  Any statement about key structures or additional fields is "Unable to determine from
  source code."
- Migration should preserve the optional-lookup semantics (blanks, not errors).
- The shared table partitions SLCCTY and SZSTSF must be included in migration scope for the
  detail screen to display text.

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Sel column | Must be I, X (selection mode only), or blank | Any other value is silently cleared and the listing re-displayed |
| V-002 | SCRN1 | Status field | A, I, or blank (blank means all) | Other values match no records; the listing appears empty |
| V-003 | SCRN1 | LMS Course Unit ID | Free entry; blank is valid | Blank seeks to the first record; no existence check is performed |

---

## 11. Business Objects

| Business Object | Backing File | Lifecycle in this module | Notes |
|---|---|---|---|
| LMS Course Unit | SLMCCT | Read-only | The enquiry subject; never modified here |
| Course Unit | SGMCCUL1 | Read-only | Reference for description and unit number |
| School User | SCHUSR | Read-only | Reference for updated-by name |
| Menu Control | MENUCTL | Read-only | Header text |
| Code Tables SLCCTY / SZSTSF | (shared table facility) | Read-only via TBLF04 | Class type and status text |

---

## 12. Database Analysis

### 12.1 SLMCCT -- LMS Course Unit Register

- **Access:** Positioned (SETLL by ID) and sequential reads only.
- **Key used:** LMS Course Unit ID (8-character).
- **Filter applied in program:** Status compared to the user-selected filter.
- Field layout as in section 9A.3.1. The PF definition is not staged; full layout is
  "Unable to determine from source code."

### 12.2 SGMCCUL1 -- Course Unit Master

- **Access:** Chain by course unit abbreviation (the value of the LMS Course Unit's
  Course Unit Reference).
- Fields used: description (40) and unit number (6). PF not staged.

### 12.3 SCHUSR -- School User Register

- **Access:** Chain by user number (the value of the LMS Course Unit's Last Updated By).
- Field used: user name. PF not staged.

### 12.4 MENUCTL -- Menu Control

- **Access:** Chain key 1 once at start.
- Fields used: header text areas. PF not staged.

### 12.5 ERD Diagram

See section 9A.2 (Figure 4).

---

## 13. Data Flow

1. **Menu -- SGM733CL:** no data; the wrapper declares blank ID and mode flag 'I'.
2. **SGM733CL -- SGM733:** LMS Course Unit ID (updated by SGM733 in selection mode) and
   mode flag.
3. **MENUCTL -- SGM733:** header text at start.
4. **DAT508 -- SGM733:** screen system date.
5. **SLMCCT -- SGM733:** positioned/sequential record stream; status-filtered into the
   subfile; single record for the detail.
6. **SGMCCUL1 -- SGM733:** description and unit number for the detail.
7. **TBLF04 -- SGM733:** class type text (SLCCTY) and status text (SZSTSF) for the detail.
8. **DAT507 -- SGM733:** date conversions (system date to YYYYMMDD; stored date to display
   form).
9. **SCHUSR -- SGM733:** updated-by name for the detail.
10. **SGM733 -- calling program (selection mode only):** the selected LMS Course Unit ID.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Search and Listing (SGM733FM, record format: SCRN1)

| Field | Position | Business meaning |
|---|---|---|
| Program ID label | row 1 | 'SGM733' |
| Header text | rows 1-2 | School name and screen title from the menu control file; current date and time |
| LMS Course Unit ID (ZLCNID) | row 4, col 22 | Search position (8 characters) |
| Status (ZSTS) | row 4, col 40 | A-Active / I-Inactive / blank for all (1 character, underlined) |
| Column captions | rows 6-7 | Sel / ID / Description / Abbreviation / Course Unit / Class Type / Status |
| Subfile (SCRN2) | rows 8 onward | Up to 15 rows: Sel, ID (8), Description (33), Abbreviation (8), Course Unit (8), Class Type (10), Status (1) |

#### SCRN1 Function Keys

| Key | Action |
|---|---|
| Cmd01 | End (shown on the SCRN3 command line) |
| Sel I | Enquiry -- open the detail for the marked row |
| Sel X | Select record -- shown and effective only in selection mode |
| Roll keys | Page the subfile |
| Enter | Re-run the search when the search fields changed; otherwise process marked rows |

### 14.2 SCRN4 -- Detail (SGM733FM, record format: SCRN4)

| Field | Position | Business meaning |
|---|---|---|
| Course Unit ID (WLCNID) | row 4 | The selected LMS Course Unit ID |
| Description (WLCDSC) | row 6 | Description of the unit (60 positions) |
| Course Unit (WLCUSM) | row 8 | Course unit reference (abbreviation) |
| Course unit description (WLCUDS) | row 8, col 36 | Description from the course unit master |
| Unit number (WLCUNM) | row 8, col 29 | Number from the course unit master |
| Abbreviation (WLCABM) | row 10 | Unit abbreviation |
| LMS Class Type (WLCCTY) | row 12 | Class type code |
| Class type text (WLCCTT) | row 12, col 34 | Translated text |
| Status (WLMSTS) | row 14 | Status code |
| Status text (WLMSTT) | row 14, col 26 | Translated text |
| Last Updated By number (WLMUID) | row 17 | 5-digit user number |
| Last Updated By name (WLMUIT) | row 17, col 36 | Resolved name |
| Last Updated Date (VLMUDT) | row 18 | Display-form date |
| Last Updated Time (WLMUTI) | row 18, col 36 | HH:MM:SS |

#### SCRN4 Function Keys

| Key | Action |
|---|---|
| Cmd01 | Return to the listing |

---

## 15. Reports

This module produces no printed or spooled reports. It is a screen enquiry only.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called From | Purpose | Availability |
|---|---|---|---|
| SGM733 | SGM733CL | Main enquiry program | Available (staged) |
| DAT508 | SGM733 | Screen system date | Available (CTLSRC) |
| DAT507 | SGM733 | Date format conversion | Available (CTLSRC) |
| TBLF04 | SGM733 | Table value-to-description lookup | Available (MMSRC) |

### 16.2 Display Files

| Display File | Formats | Used By |
|---|---|---|
| SGM733FM | SCRN1, SCRN2, SCRN3, SCRN4 | SGM733 |

---

## 17. Error Handling

The module defines no error messages and issues no user-facing errors. Handling is by
re-display:

| Situation | Handling |
|---|---|
| Selected row no longer exists in SLMCCT | No detail shown; control returns to the listing |
| Course unit master lookup fails | Detail shown with blank description and unit number |
| Table lookup finds no text | Detail shown with blank text area |
| School user lookup fails | Detail shown with blank name |
| Invalid selection mark | Mark cleared; listing re-displayed |
| Empty result set | Listing re-displayed with no rows |

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged entry point. SGM733CL makes no SGM580 or GETUSR call |
| Access control | Enforced by the calling menu and IBM i object authority over SGM733CL |
| Data access | Read-only; no database writes are possible from this module |
| Selection mode | A calling maintenance program can drive the screens with a non-'I' mode flag; that program is the authority boundary in that case |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
  M[Music School Administration menu] --> W[SGM733CL]
  MT[LMS Course Unit maintenance program, not staged] --> P[SGM733]
  W --> P
  P --> D508[DAT508]
  P --> D507[DAT507]
  P --> T4[TBLF04]
```

| Level | Program | Called By | Notes |
|---|---|---|---|
| 0 | Menu | -- | Entry point |
| 1 | SGM733CL | Menu | Wrapper, no auth call |
| 1 | SGM733 | SGM733CL / maintenance program | Main program (selection mode caller not staged) |
| 2 | DAT508, DAT507, TBLF04 | SGM733 | Shared utilities |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
  P[SGM733] --> F1[SGM733FM display file]
  P --> F2[SLMCCT]
  P --> F3[SGMCCUL1]
  P --> F4[SCHUSR]
  P --> F5[MENUCTL]
  P --> U1[DAT508]
  P --> U2[DAT507]
  P --> U3[TBLF04]
  U3 --> T1[Table partitions SLCCTY and SZSTSF]
  W[SGM733CL] --> P
```

---

## 21. Logical Architecture

| Layer | Components | Notes |
|---|---|---|
| Presentation | SGM733FM (SCRN1-SCRN4) | 5250 display file; subfile-based listing |
| Application | SGM733 (mainline + NEWOPT/LDSFLE/DSPDTL) | All enquiry logic in one OPM program |
| Control | SGM733CL | Thin CL wrapper, no auth |
| Data | SLMCCT (primary), SGMCCUL1, SCHUSR, MENUCTL (references) | All read-only |
| Shared services | DAT508, DAT507 (dates), TBLF04 (code tables) | CTLSRC/MMSRC utilities |

---

## 22. Diagram Index

| Figure | Topic | Section | Rendered image |
|---|---|---|---|
| Figure 1 | Process flow | 5.2 | `diagrams/fig1_process_flow.jpg` (to be rendered separately) |
| Figure 2 | Component dependency | 20 | `diagrams/fig2_component_graph.jpg` (to be rendered separately) |
| Figure 3 | Call hierarchy | 19 | `diagrams/fig3_call_hierarchy.jpg` (to be rendered separately) |
| Figure 4 | ERD | 9A.2 / 12.5 | `diagrams/fig4_erd.jpg` (to be rendered separately) |

---

## 23. Technical Observations

### 23.1 Code Complexity

Low. One mainline loop with three small subroutines (NEWOPT, LDSFLE, DSPDTL). No nested
loops beyond the subfile row scan. The status filter is a simple comparison; the search is
a single SETLL.

### 23.2 Notable Patterns

- **Dual-mode enquiry/selection pattern** (mode flag 'I' vs other) shared with SGM735 in
  this batch; the same screen serves both a menu enquiry and a maintenance pick-list.
- **Indicator-60-driven UI** -- the X selection key on the command line and the valid
  handling of X in the row loop are both gated by one program indicator set from the mode
  flag.
- **Subfile page size 15 / page 14** via SFLSIZ/SFLPAG in the display file.
- All four display record formats live in one display file with the subfile control
  (SCRN1) and rows (SCRN2) linked via SFLCTL.

### 23.3 Missing Documentation

- The calling maintenance program (selection-mode client) is not staged; its name and
  behaviour are "Unable to determine from source code."
- PF definitions for SLMCCT, SGMCCUL1, SCHUSR, MENUCTL are not staged in this folder.
- The menu option number for this module is not present in the staged source.

### 23.4 Commented-out / removed code

- No commented-out (column-7 '- ') code lines were found in the staged SGM733 source.
- The RPG header comment says "Created On 12/08/2026" and "Created By Janice Tay"; the
  DSPF contains an earlier TS comment line (91/05/17) inherited from a template display
  file.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| SLMCCT | Read (positioned, sequential) | Available (SCSRC; PF not staged, usage confirmed in SGM733) |
| SGMCCUL1 | Read (chain) | Available (SCSRC; PF not staged, usage confirmed in SGM733) |
| SCHUSR | Read (chain) | Available (SCSRC; shared file, staged elsewhere) |
| MENUCTL | Read (chain) | Available (CTLSRC) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM733CL | CL wrapper | Available (staged) |
| SGM733 | Enquiry program | Available (staged) |
| DAT508 | Screen system date | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| TBLF04 | Table lookup | Available (MMSRC) |
| SGM580 | (NOT called by this module) | Available (SCSRC) -- listed for contrast |

### A.3 Display Files

| Display File | Availability |
|---|---|
| SGM733FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

3 staged source files for the module; 3 shared utilities; 4 database files (all read-only);
0 not-found dependencies. The selection-mode calling program is not staged and is outside
this module's dependency set.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SGM733CL.CLP | 11 | 01_SOURCE_FILE\SGM733CL_LMS_Course_Unit_ID_Enquiry\SGM733CL.CLP |
| SGM733.RPG | 225 | 01_SOURCE_FILE\SGM733CL_LMS_Course_Unit_ID_Enquiry\SGM733.RPG |
| SGM733FM.DSPF | 158 | 01_SOURCE_FILE\SGM733CL_LMS_Course_Unit_ID_Enquiry\SGM733FM.DSPF |

Full text remains in the staged source folder; not reproduced here.

---

## Appendix C: Prompt Version History

| Version | Date | Standard | Notes |
|---|---|---|---|
| 2.0 | December 2026 | Business View v2 (S501-S600 batch) | Generated from staged OPM source; markdown only; mermaid source blocks in-document |

---

## Appendix D: Program Call Matrix

### D.1 SGM733CL (1 called program)

| Target | Purpose | Where Staged |
|---|---|---|
| SGM733 | Main enquiry program | 01_SOURCE_FILE\SGM733CL_LMS_Course_Unit_ID_Enquiry\ |

### D.2 SGM733 (3 external calls)

| Target | Purpose | Where Staged |
|---|---|---|
| DAT508 | Screen system date | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| DAT507 | Date format conversion | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| TBLF04 | Table lookup (SLCCTY, SZSTSF) | 01_SOURCE_FILE\_SUBPROGRAMS\ |

### D.3 Summary Statistics

- Total programs in call tree: 5 (SGM733CL, SGM733, DAT508, DAT507, TBLF04)
- Total display files: 1 (SGM733FM)
- Total database files: 4 (all read-only)
- Not found: none

---

*End of SGM733 Complete Functional Specification (Business View v2.0) | December 2026*
