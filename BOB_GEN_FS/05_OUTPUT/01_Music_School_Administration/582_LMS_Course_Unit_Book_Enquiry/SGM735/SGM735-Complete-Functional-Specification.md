# SGM735 -- LMS Course Unit Book Enquiry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Area:** 01 -- Music School Administration | **Module:** LMS (S582)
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
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.5 / 9A | Entity relationship | Section 9A of this document |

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

SGM735CL/SGM735 is the LMS Course Unit Book Enquiry module for the Yamaha Music (Asia)
AS/400 School Administration System. It provides a read-only, key-positioned browse of the
SLMCCB LMS Course Unit Book register: the user starts at any LMS Course Unit ID, filters
by status (Active / Inactive / all), pages through 15-row subfile listings, and opens a
detail screen that resolves the course unit description, the translated status text, and
the last-updated audit information for the exact row the user marked.

Because several book records can share one LMS Course Unit ID, the detail builder
re-matches on all four row fields (blueprint, status, start month, book number) before
displaying.

The program also supports a selection mode used by a calling maintenance program: when
started with a non-'I' mode flag, an X selection key appears and selecting a row returns
the chosen LMS Course Unit ID and book number to the caller.

The CL wrapper performs no authentication call of its own; access is enforced by the
calling menu and IBM i object authority.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| SGM735CL | CLP | 12 | BIBASSRC/SCSRC | CL wrapper -- passes LMS Course Unit ID, book number, and mode flag to SGM735 |
| SGM735 | RPG OPM | 223 | BIBASSRC/SCSRC | Enquiry program (subfile listing + detail) |
| SGM735FM | DDS DSPF | 148 | BIBASSRC/SCSRC | Display file (SCRN1 control, SCRN2 rows, SCRN3 keys, SCRN4 detail) |

### 1.2 Scope

This document covers all three staged source members of the SGM735 family plus the
documented interface of the shared utilities it calls (DAT508, DAT507, TBLF04). The
calling maintenance program that uses selection mode is not staged; its behaviour is
outside scope and marked accordingly.

---

## 2. Program Overview

### 2.1 SGM735CL -- CL Wrapper

| Attribute | Value |
|---|---|
| Program Name | SGM735CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 12 |
| Purpose | Passes a blank LMS Course Unit ID, a zero book number, and the mode flag 'I' (enquiry) to SGM735 |
| Entry Parameters | None; declares &LBUSM (char 8), &LBMTH (dec 2,0), &MTDEQ (char 1, default 'I') |
| External Calls | SGM735 only |
| Auth Check | None -- no SGM580 or GETUSR call in this wrapper |

### 2.2 SGM735 -- LMS Course Unit Book Enquiry RPG

| Attribute | Value |
|---|---|
| Program Name | SGM735 |
| Program Type | OPM RPG (fixed format) |
| Library | BIBASSRC/SCSRC |
| Lines | 223 |
| Purpose | Subfile enquiry/selection over SLMCCB with a detail screen |
| Entry Parameters | YLBUSM (8, LMS Course Unit ID), YLBMTH (2, book number), YMTDEQ (1, mode flag: 'I' enquiry, other = selection) |
| Subroutines | NEWOPT (re-position and reload subfile), LDSFLE (load one subfile page), DSPDTL (display detail) |
| Files Accessed | SGM735FM (display), MENUCTL (R), SCHUSR (R), SLMCCT (R), SLMCCB (R) |
| External Calls | DAT508 (system date), DAT507 (date format), TBLF04 (table lookup) |

### 2.3 SGM735FM -- Display File

| Attribute | Value |
|---|---|
| File Name | SGM735FM |
| File Type | DDS Display File (24 x 80, DS3) |
| Record Formats | SCRN1 (subfile control: search fields, 15 rows / 14-page), SCRN2 (subfile rows), SCRN3 (command key line), SCRN4 (detail) |
| Screen Titles | 'LMS Course Unit Book Enquiry' (SCRN1), 'LMS Course Unit Book Enquiry' (SCRN4, id SGM735-2) |
| Last Modified | 12/08/2026 by TAYLH (from TS comments in SGM735FM) |

---

## 3. Functional Specification

### 3.1 SGM735CL -- Wrapper

| Field | Description |
|---|---|
| Function Name | SGM735CL |
| Description | Declares the search fields (blank ID, zero book number) and mode flag ('I') and calls SGM735 |
| Trigger | Menu option selection |
| Inputs | None |
| Processing | CALL PGM(SGM735) PARM(&LBUSM &LBMTH &MTDEQ); ends. |
| Outputs | In selection mode, SGM735 updates the LMS Course Unit ID and book number parameters |
| Programs Called | SGM735 |
| Error Conditions | None in this wrapper |

### 3.2 SGM735 -- Initialisation

| Field | Description |
|---|---|
| Function Name | Mainline initialisation |
| Description | Prepares search position, status default, screen header, and system date |
| Processing | 1. If the incoming LMS Course Unit ID is not blank, copy it to the search field. 2. Default the status filter to 'A' (Active). 3. Open, chain (key 1), and close MENUCTL for the header text. 4. Call DAT508 to get the screen date (DDMMYYYY) and DAT507 to store a YYYYMMDD copy. 5. If the mode flag is 'I', the selection indicator is off; otherwise it is on (selection mode). |
| Files Used | MENUCTL (chain) |
| Programs Called | DAT508, DAT507 |

### 3.3 SGM735 -- Listing Screen (SCRN1)

| Field | Description |
|---|---|
| Function Name | SCRN1 display and routing |
| Description | Displays the search fields and subfile; routes commands |
| Trigger | Program start and after every return from the detail screen |
| Inputs | LMS Course Unit ID (8), Status (1), subfile rows (SCRN2), selection marks |
| Processing | 1. Write the command key line (SCRN3). 2. EXFMT SCRN1. 3. Cmd01 (KA): exit. 4. Search change indicator (02): re-run NEWOPT and rediscover the listing. 5. If the subfile is empty, rediscover the listing. 6. Otherwise loop over subfile rows: SEL='I' clears the mark, updates the row, and runs DSPDTL; SEL='X' with the selection indicator on copies the row ID and book number to the return parameters and exits; any other SEL value is cleared and the row updated. 7. Return to the listing screen. |
| Programs Called | (via DSPDTL: SGM735 detail logic) |

### 3.4 SGM735 Subroutine: NEWOPT

| Field | Description |
|---|---|
| Function Name | NEWOPT |
| Description | Re-positions SLMCCB at the search LMS Course Unit ID and loads one subfile page |
| Processing | 1. Reset the subfile record counter and a saved-position counter; clear the subfile. 2. SETLL SLMCCB with the search ID (positions at the first record greater than or equal to it; blank seeks to the start). 3. Call LDSFLE to load a page. 4. Mark the subfile for display. |
| Files Used | SLMCCB (positioned read) |

### 3.5 SGM735 Subroutine: LDSFLE

| Field | Description |
|---|---|
| Function Name | LDSFLE |
| Description | Loads up to one page (15) of SLMCCB records into the subfile, applying the status filter and resolving the row description |
| Processing | Loop: READ SLMCCB sequentially; skip records whose status differs from the filter when the filter is not blank; copy LMS Course Unit ID, blueprint, start month, book number and status into the row fields; CHAIN SLMCCT by the row LMS Course Unit ID and, on success, load the description into the row; write the subfile row; continue until file end or the page indicator turns off; finally restore the saved record counter. |
| Files Used | SLMCCB (sequential read), SLMCCT (chain) |

### 3.6 SGM735 Subroutine: DSPDTL

| Field | Description |
|---|---|
| Function Name | DSPDTL |
| Description | Re-locates the exact register record behind the selected row and displays the detail screen (SCRN4) |
| Processing | 1. SETLL SLMCCB at the row LMS Course Unit ID. 2. READE SLMCCB until a record matches all four row fields (blueprint, status, start month, book number) or file end. 3. For the matched record: copy LMS Course Unit ID, blueprint, start month, book number, status, updated time to detail fields. 4. CHAIN SLMCCT by the LMS Course Unit ID; on success load the description. 5. Call TBLF04 with table partition SZSTSF to translate the status code to text (blank if not found). 6. Call DAT507 to convert the stored updated date (YMD) to display form (DMY). 7. Copy the updated user number; CHAIN SCHUSR and, if found, load the user name. 8. EXFMT SCRN4; continue the READE loop (the loop structure re-reads, but a single matched row drives the displayed detail). |
| Files Used | SLMCCB (positioned + relative read), SLMCCT (chain), SCHUSR (chain) |
| Programs Called | TBLF04, DAT507 |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| CL Wrapper (SGM735CL) | Pass search fields and mode flag to SGM735 | Menu selection | SGM735 launch | -- |
| Initialisation | Set defaults, header, date, mode | Entry parameters | Ready screens | MENUCTL, DAT508, DAT507 |
| Subfile Loader (NEWOPT/LDSFLE) | Position and page the register; apply status filter; resolve row description | Search ID, status | Subfile rows | SLMCCB, SLMCCT |
| Command Router (SCRN1) | Route keys: end, re-search, detail, select | User input | Detail or return value | -- |
| Detail Builder (DSPDTL) | Re-match the exact row record; assemble and display detail | Selected row fields | SCRN4 display | SLMCCB, SLMCCT, SCHUSR, TBLF04, DAT507 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SGM735CL, which passes a blank LMS Course Unit ID, a zero book number, and mode flag 'I' to SGM735.
2. SGM735 copies any incoming ID to the search field, defaults Status to 'A', chains MENUCTL for the header, and fetches the system date via DAT508/DAT507. The mode flag sets the selection-mode indicator (off for 'I').
3. NEWOPT positions SLMCCB at the search ID (SETLL; blank = first record) and LDSFLE loads a 15-row page, skipping records that do not match the status filter; each row's description is resolved from SLMCCT.
4. The listing screen displays. Cmd01 ends the program. Changing the ID or Status re-runs the search.
5. Marking a row I and entering clears the mark and runs DSPDTL: SLMCCB is re-positioned at the row ID and advanced until the exact record (blueprint + status + start month + book number) is found; SLMCCT is chained for the description; TBLF04 translates the status (SZSTSF); DAT507 formats the updated date; SCHUSR resolves the updated-by name; SCRN4 is displayed.
6. In selection mode only, marking a row X and entering copies the row ID and book number into the return parameters and the program exits, returning them to the caller.
7. Cmd01 on SCRN4 returns to the listing with the search position preserved.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu option LMS Course Unit Book Enquiry selected] --> B[SGM735CL passes blank ID, zero book number and mode flag to SGM735]
  B --> C{Mode flag is I for enquiry}
  C -- Yes --> D[Enquiry mode: I selection key only]
  C -- No --> E[Selection mode: X selection key also enabled]
  D --> F[Load screen header from menu control file]
  E --> F
  F --> G[Position LMS Course Unit Book register at entered ID]
  G --> H[Load one page of records into subfile, filtered by status, with course unit description]
  H --> I[Listing screen displayed]
  I --> J{User action}
  J -- Cmd01 End --> K[Exit module]
  J -- New ID or status and Enter --> H
  J -- I on a row in enquiry mode --> L[Detail screen: exact row match, course unit description, book fields, status, last updated info]
  J -- X on a row in selection mode --> M[Return selected LMS Course Unit ID and book number to caller and exit]
  L --> I
```

---

## 6. Decision Logic

### 6.1 Mode Selection

| Condition | Action |
|---|---|
| Mode flag = 'I' | Selection-mode indicator off; only the I enquiry key is effective |
| Mode flag other than 'I' | Selection-mode indicator on; X key lit; X selection returns the ID and book number to the caller |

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
| SEL = 'I' | Mark cleared, row updated, detail screen shown for that row |
| SEL = 'X' and selection indicator on | Row ID and book number copied to return parameters; program ends |
| SEL = 'X' and selection indicator off | Treated as invalid: mark cleared, row updated, no detail |
| SEL blank | Row left as-is |
| SEL any other value | Mark cleared, row updated, no detail, no message |

### 6.4 Detail Row Matching

| Step | Condition | Action |
|---|---|---|
| 1 | SETLL SLMCCB at the row LMS Course Unit ID | Position at the first book record for that unit |
| 2 | READE SLMCCB | Advance until a record matches blueprint AND status AND start month AND book number, or file end |
| 3 | Match found | Build and display the detail for that record |
| 4 | No match found | No detail shown; control returns to the listing loop |

### 6.5 Detail Lookup Outcomes

| Lookup | Found | Not Found |
|---|---|---|
| SLMCCT chain by LMS Course Unit ID | Description shown | Description blank |
| TBLF04 SZSTSF for status | Text shown | Text blank |
| SCHUSR chain by updated-by number | Name shown | Name blank |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Initialisation | Program start | Listing screen (NEWOPT run, SCRN1 displayed) |
| Listing -- empty subfile | No records matched | Listing screen re-displayed with no rows |
| Listing -- populated | Row marked I + Enter | Detail screen (SCRN4) |
| Listing -- populated | Row marked X + Enter (selection mode) | Program exit with ID and book number returned |
| Detail screen | Cmd01 | Listing screen (position preserved) |
| Listing screen | Cmd01 | Program exit |
| Any screen | Search change + Enter | Listing screen re-loaded (NEWOPT) |

---

## 8. Business Rules

The full business rules for this module (embedded verbatim from
`SGM735-Business-Rules-Wiki.md`, section 4):

### BR-001: No In-Module Authentication Call

**Rule:** The CL wrapper SGM735CL contains no call to an authorisation program. Neither
SGM580 (school user check) nor any group/user check is performed inside this module. Access
to the module is therefore enforced by the calling menu and by IBM i object authority over
the SGM735CL object.

Source: SGM735CL.CLP lines 1-12; S501-S600 instructions section 10.4.

### BR-002: Two Operating Modes -- Enquiry and Selection

**Rule:** The module operates in enquiry mode when the mode flag is 'I', and in selection
mode when the mode flag is any other value. From the menu the user can only view; a
calling maintenance program can reuse the screens as a pick-list, selecting a row returns
the chosen LMS Course Unit ID and book number to the caller and exits.

Source: SGM735.RPG lines 20-53; SGM735FM.DSPF line 92.

### BR-003: Status Filter Defaults to Active

**Rule:** When the screen opens, the Status field is preset to 'A' (Active). The user may
change it to 'I' (Inactive) or leave it blank for all records; changing the value re-runs
the search.

Source: SGM735.RPG line 28; SGM735FM.DSPF lines 74-78; SGM735.RPG lines 134-137.

### BR-004: Search Starts at the Entered LMS Course Unit ID and Lists Onward

**Rule:** The listing is a key-positioned browse on the LMS Course Unit ID: it starts at
the ID the user typed (or the first record if blank) and lists every matching record from
that point onward, 15 rows per page.

Source: SGM735.RPG line 119; lines 127-164; SGM735FM.DSPF lines 28-29.

### BR-005: Each Row Shows the Linked Course Unit Description

**Rule:** The Description column on each listing row is resolved by looking up the LMS
Course Unit register (SLMCCT) with the LMS Course Unit ID on the row. A failed lookup
leaves that row's description blank.

Source: SGM735.RPG lines 151-152.

### BR-006: Book Records Carry Number, Blueprint, Start Month, and Status

**Rule:** Each LMS Course Unit Book record shows a book number (2 characters), a blueprint
description (up to 40 characters), a start month (2 digits), and a status.

Source: SGM735.RPG lines 139-150; SGM735FM.DSPF lines 18-23.

### BR-007: Detail Screen Resolves the Course Unit Description

**Rule:** The detail screen shows the course unit description by looking up the LMS Course
Unit register with the LMS Course Unit ID from the selected row. A failed lookup leaves
the description area blank.

Source: SGM735.RPG lines 181-182.

### BR-008: The Detail Must Match the Exact Row

**Rule:** When the detail screen opens, the program re-positions the register at the row's
LMS Course Unit ID and advances through the records until it finds the one that matches
all four row fields: the blueprint, the status, the start month, and the book number. The
detail is built only from that exact record. Because several book records can share the
same LMS Course Unit ID, matching on all four fields guarantees the detail corresponds to
the row the user marked. If no record matches, no detail is shown.

Source: SGM735.RPG lines 170-177.

### BR-009: Status Code Is Translated to Text

**Rule:** The status code on the detail screen is translated from shared table partition
SZSTSF using the shared table lookup utility; a code with no table entry leaves the text
area blank.

Source: SGM735.RPG lines 188-200.

### BR-010: Last-Updated-By Name Resolved From the School User Register

**Rule:** The last-updated-by user number stored on the book record is looked up in the
school user register to obtain the display name; a missing user leaves the name blank.

Source: SGM735.RPG lines 211-213.

### BR-011: Last-Updated Date Stored Year-First, Displayed Day-First

**Rule:** The last updated date is stored as an 8-digit numeric value in year-month-day
order and displayed as a day/month/year date.

Source: SGM735.RPG lines 203-207.

### BR-012: The Module Is Read-Only

**Rule:** This module never creates, updates, or deletes any database record.

Source: SGM735.RPG (no write/update/delete operations in source).

### BR-013: Invalid Selection Marks Are Silently Cleared

**Rule:** On the listing, only 'I' (or 'X' in selection mode) in the Sel column has an
effect; any other value is cleared and the listing re-displayed with no message.

Source: SGM735.RPG lines 93-100.

### BR-014: Detail Screen Returns to the Same Listing

**Rule:** From the detail screen, Cmd01 returns to the listing with the search position
and subfile contents preserved; the selection mark on the viewed row is cleared when the
detail is opened.

Source: SGM735.RPG lines 82-86, 101-104.

### BR-015: Screen Header Text Comes From the Menu Control File

**Rule:** The screen header text is retrieved from the shared menu control file (chain key
1) at program start, before any screen is shown.

Source: SGM735.RPG lines 31-34.

---

## 9. User Stories

The full user stories for this module (embedded verbatim from `SGM735-User-Stories.md`):

### US-001 | Access the LMS Course Unit Book Enquiry

**As a** LMS administrator,
**I want to** open the LMS Course Unit Book Enquiry screen from the menu,
**so that** I can review the register of LMS Course Unit Book records.

**Priority:** P0 -- Must Have

**Acceptance Criteria:**
- Given I select the menu option, when the CL wrapper starts the program, then the search
  and listing screen opens with the Status field already set to Active.
- Given I select the menu option, when the screen opens, then the current date and time
  are shown in the header and the screen title reads LMS Course Unit Book Enquiry.
- Given the module is invoked by the menu, when the mode flag is 'I', then only the I
  (enquiry) selection key is available and no values are returned to anyone.

**Business Rules Covered:** BR-001, BR-002, BR-003, BR-015

### US-002 | Search and Page Through LMS Course Unit Book Records

**As a** LMS administrator,
**I want to** start the listing at any LMS Course Unit ID I type in,
**so that** I can quickly see every book record for that unit and the units after it.

**Priority:** P0 -- Must Have

**Acceptance Criteria:**
- Given I type an LMS Course Unit ID and press Enter, when the module positions the
  register at that ID, then the listing shows every book record for that unit and for
  every higher unit, 15 rows per page.
- Given I leave the ID blank, when I press Enter, then the listing starts at the first
  record in the register.
- Given I reach the end of a page, when I press the roll keys, then the next page loads
  until no more records remain.
- Given the register contains no records at or after my ID, when I press Enter, then the
  subfile is empty and the screen simply re-displays with no rows.
- Given a row's LMS Course Unit has no record in the LMS Course Unit register, when I view
  the listing, then that row's Description column is blank while the rest of the row shows
  normally.

**Business Rules Covered:** BR-004, BR-005, BR-006

### US-003 | Filter the Listing by Status

**As a** LMS administrator,
**I want to** show only Active book records, only Inactive book records, or all records,
**so that** the listing contains exactly the population I need.

**Priority:** P1 -- Should Have

**Acceptance Criteria:**
- Given the screen just opened, when I read the Status field, then it already contains A
  and the listing shows only active records.
- Given I change Status to I and re-enter, when the listing reloads, then only inactive
  records are shown.
- Given I blank the Status field and re-enter, when the listing reloads, then active and
  inactive records are both shown.
- Given I change the status, when the module re-runs the search, then the page position
  resets to the first matching record.

**Business Rules Covered:** BR-003

### US-004 | View the Full Detail of a Book Record

**As a** LMS administrator,
**I want to** open the detail screen for any book record in the listing,
**so that** I can see the exact record I marked, with its course unit description and the
last update history.

**Priority:** P0 -- Must Have

**Acceptance Criteria:**
- Given I mark a row with I and press Enter, when the detail screen opens, then it shows
  the LMS Course Unit ID, the course unit description, the book number, the start month,
  the blueprint, the status with its text, and the last updated by (number and name),
  date and time -- all taken from the exact register record that matches the marked row.
- Given several book records share the same LMS Course Unit ID, when I mark one specific
  row, then the detail matches the row on blueprint, status, start month, and book number
  so I always see the record I pointed at.
- Given the row's LMS Course Unit has no record in the course unit register, when the
  detail opens, then the description area is blank while the rest of the detail is still
  shown.
- Given the status code has no matching entry in the shared table, when the detail opens,
  then the status text area is blank.
- Given I press Cmd01 on the detail screen, when I return, then I am back on the same
  listing page with my search position preserved.

**Business Rules Covered:** BR-006, BR-007, BR-008, BR-009, BR-010, BR-011, BR-013, BR-014

### US-005 | Select a Book Record for a Calling Maintenance Program

**As a** user of the LMS Course Unit Book maintenance screen,
**I want to** be dropped into this listing with an X selection key,
**so that** I can pick a book record and have the LMS Course Unit ID and book number
filled back into my maintenance screen.

**Priority:** P1 -- Should Have | Confidence: Medium (caller program not staged)

**Acceptance Criteria:**
- Given the maintenance program starts this module with a non-'I' mode flag, when the
  screen opens, then the command key line additionally shows X - Select record.
- Given I mark a row with X and press Enter, when the module ends, then the LMS Course
  Unit ID and the book number of the marked row are returned to the calling program.
- Given I mark a row with I instead, when the detail screen opens, then no values are
  returned and I can keep browsing.
- Given I enter any other value in the Sel column, when I press Enter, then the value is
  cleared and the listing re-displays with no values returned.

**Business Rules Covered:** BR-002, BR-013

---

## 9A. Embedded ERD (Business View)

The full ERD content of `SGM735-ERD.md` (embedded in full, not summarised):

### 9A.1 Entity Overview

Four database files are accessed by the SGM735 module. The central entity is the
**LMS Course Unit Book** register (SLMCCB), read-only in this module.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| LMS Course Unit Book | SLMCCB | LMS Course Unit ID (+ start month / book number) | Central register -- positioned, paged, and detailed by SGM735 |
| LMS Course Unit | SLMCCT | LMS Course Unit ID | Reference -- description for listing rows and the detail screen |
| School User | SCHUSR | User Number | Reference -- last-updated-by name on the detail screen |
| System Control | MENUCTL | Control Key (1) | Reference -- screen header text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LMS_COURSE_UNIT_BOOK {
        char LmsCourseUnitId PK
        num StartMonth PK
        char BookNumber PK
        char Blueprint
        char Status
        num LastUpdatedDate
        num LastUpdatedTime
        num LastUpdatedBy FK
    }
    LMS_COURSE_UNIT {
        char LmsCourseUnitId PK
        char Description
    }
    SCHOOL_USER {
        num UserNumber PK
        char UserName
    }
    SYSTEM_CONTROL {
        num ControlKey PK
        char ScreenTitle
    }
    LMS_COURSE_UNIT ||--o{ LMS_COURSE_UNIT_BOOK : "has book records"
    LMS_COURSE_UNIT_BOOK }o--o| SCHOOL_USER : "last updated by"
    LMS_COURSE_UNIT_BOOK }o--o| SYSTEM_CONTROL : "screen header"
```

### 9A.3 Entity Definitions

#### 9A.3.1 LMS Course Unit Book (SLMCCB)

**Purpose:** The register of book entries for LMS course units. Each record carries a book
number, a blueprint description, a start month, and a status, plus audit fields. Read-only
in this module. Field types are inferred from staged RPG/DSPF usage; the PF is not staged.

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID | Character 8 | Identifies the LMS course unit the book belongs to; search and listing key |
| Start Month | Numeric 2,0 | Month the book applies from; part of the row identity |
| Book Number | Character 2 | Short book identifier; part of the row identity; returned in selection mode |
| Blueprint | Character 40 | Free-text description of the book material |
| Status | Character 1 | A active / I inactive; text resolved from shared table partition SZSTSF |
| Last Updated Date | Numeric 8,0 | YYYYMMDD; displayed as DD/MM/YYYY |
| Last Updated Time | Numeric 6,0 | HHMMSS |
| Last Updated By | Numeric 5,0 | School user number; name resolved from the school user register |

#### 9A.3.2 LMS Course Unit (SLMCCT)

**Purpose:** The register of LMS Course Unit links; used read-only here to resolve the
Description column on the listing rows and on the detail screen.

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID | Character 8 | Key used for the description lookup |
| Description | Character 33 | Description shown in the Description column and on the detail |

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
| LMS Course Unit | LMS Course Unit Book | One-to-many | Each LMS Course Unit can have several book records (different start month / book number combinations). The module lists book records and resolves each row's description from its parent unit. |
| LMS Course Unit Book | School User | Many-to-one (optional) | The Last Updated By user number is looked up to fetch the display name. A missing match leaves the name blank. |
| LMS Course Unit Book | System Control | Display-only | Chained at program start; supplies the header text. Not a data relationship. |

### 9A.5 Key Design Notes

1. **Read-only module.** No entity is created, updated, or deleted by SGM735.
2. **Row identity is composite in effect.** Several book records share the same LMS Course
   Unit ID, so the detail screen re-matches on blueprint, status, start month, and book
   number to guarantee the exact row is displayed.
3. **Optional lookups.** The LMS Course Unit and school user lookups are non-mandatory;
   the program tolerates a missing match by displaying blanks.
4. **Code-to-text translation outside the schema.** Status text comes from a shared table
   partition (SZSTSF) via the table lookup utility.
5. **Dates stored as plain numeric** (YYYYMMDD) and converted at display time by a shared
   date utility.

### 9A.6 Known Gaps and Migration Notes

- The physical file definitions for SLMCCB, SLMCCT, SCHUSR and MENUCTL are not staged in
  this module folder; field types are inferred from the staged RPG and display file usage.
  Any statement about the exact composite key structure of SLMCCB or additional fields is
  "Unable to determine from source code."
- Migration should preserve the optional-lookup semantics (blanks, not errors).
- The shared table partition SZSTSF must be included in migration scope for the detail
  screen to display status text.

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
| LMS Course Unit Book | SLMCCB | Read-only | The enquiry subject; never modified here |
| LMS Course Unit | SLMCCT | Read-only | Reference for row and detail descriptions |
| School User | SCHUSR | Read-only | Reference for updated-by name |
| Menu Control | MENUCTL | Read-only | Header text |
| Code Table SZSTSF | (shared table facility) | Read-only via TBLF04 | Status text |

---

## 12. Database Analysis

### 12.1 SLMCCB -- LMS Course Unit Book Register

- **Access:** Positioned (SETLL by LMS Course Unit ID) and sequential/relative reads only.
- **Key used:** LMS Course Unit ID (8-character).
- **Filter applied in program:** Status compared to the user-selected filter.
- **Row re-match in detail:** blueprint, status, start month, book number.
- Field layout as in section 9A.3.1. The PF definition is not staged; the full key
  structure is "Unable to determine from source code."

### 12.2 SLMCCT -- LMS Course Unit Register

- **Access:** Chain by LMS Course Unit ID (for row descriptions and the detail).
- Field used: description. PF not staged.

### 12.3 SCHUSR -- School User Register

- **Access:** Chain by user number (the value of the book record's Last Updated By).
- Field used: user name. PF not staged.

### 12.4 MENUCTL -- Menu Control

- **Access:** Chain key 1 once at start.
- Fields used: header text areas. PF not staged.

### 12.5 ERD Diagram

See section 9A.2 (Figure 4).

---

## 13. Data Flow

1. **Menu -- SGM735CL:** no data; the wrapper declares blank ID, zero book number, and
   mode flag 'I'.
2. **SGM735CL -- SGM735:** LMS Course Unit ID and book number (both updated by SGM735 in
   selection mode) plus the mode flag.
3. **MENUCTL -- SGM735:** header text at start.
4. **DAT508 -- SGM735:** screen system date.
5. **SLMCCB -- SGM735:** positioned/sequential/relative record stream; status-filtered
   into the subfile; exact record re-matched for the detail.
6. **SLMCCT -- SGM735:** description for each listing row and for the detail.
7. **TBLF04 -- SGM735:** status text (SZSTSF) for the detail.
8. **DAT507 -- SGM735:** date conversions (system date to YYYYMMDD; stored date to display
   form).
9. **SCHUSR -- SGM735:** updated-by name for the detail.
10. **SGM735 -- calling program (selection mode only):** the selected LMS Course Unit ID
    and book number.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Search and Listing (SGM735FM, record format: SCRN1)

| Field | Position | Business meaning |
|---|---|---|
| Program ID label | row 1 | 'SGM735' |
| Header text | rows 1-2 | School name and screen title from the menu control file; current date and time |
| LMS Course Unit ID (ZLBUSM) | row 4, col 22 | Search position (8 characters) |
| Status (ZSTS) | row 4, col 40 | A-Active / I-Inactive / blank for all (1 character, underlined) |
| Column captions | rows 6-7 | Sel / ID / Description / Mth / Book# / Blue Print / Status |
| Subfile (SCRN2) | rows 8 onward | Up to 15 rows: Sel, ID (8), Description (15), Start Month (2), Book# (2), Blue Print (40), Status (1) |

#### SCRN1 Function Keys

| Key | Action |
|---|---|
| Cmd01 | End (shown on the SCRN3 command line) |
| Sel I | Enquiry -- open the detail for the marked row |
| Sel X | Select record -- shown and effective only in selection mode |
| Roll keys | Page the subfile |
| Enter | Re-run the search when the search fields changed; otherwise process marked rows |

### 14.2 SCRN4 -- Detail (SGM735FM, record format: SCRN4)

| Field | Position | Business meaning |
|---|---|---|
| LMS Course Unit ID (WLBUSM) | row 4 | The selected book record's LMS Course Unit ID |
| Course unit description (WLCDSC) | row 5 | Description resolved from the LMS Course Unit register (60 positions) |
| Start Month (WLBMTH) | row 7 | 2-digit start month |
| Book Number (WLBBKN) | row 9 | 2-character book identifier |
| Blueprint (WLBBPD) | row 12 | Free-text book description (40 characters) |
| Status (WLBSTS) | row 14 | Status code |
| Status text (WLBSTT) | row 14, col 26 | Translated text |
| Last Updated By number (WLBUID) | row 17 | 5-digit user number |
| Last Updated By name (WLBUIT) | row 17, col 36 | Resolved name |
| Last Updated Date (VLBUDT) | row 18 | Display-form date |
| Last Updated Time (WLBUTI) | row 18, col 36 | HH:MM:SS |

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
| SGM735 | SGM735CL | Main enquiry program | Available (staged) |
| DAT508 | SGM735 | Screen system date | Available (CTLSRC) |
| DAT507 | SGM735 | Date format conversion | Available (CTLSRC) |
| TBLF04 | SGM735 | Table value-to-description lookup | Available (MMSRC) |

### 16.2 Display Files

| Display File | Formats | Used By |
|---|---|---|
| SGM735FM | SCRN1, SCRN2, SCRN3, SCRN4 | SGM735 |

---

## 17. Error Handling

The module defines no error messages and issues no user-facing errors. Handling is by
re-display:

| Situation | Handling |
|---|---|
| No register record matches the four row fields | No detail shown; control returns to the listing |
| LMS Course Unit lookup fails | Detail (or row) shown with blank description |
| Table lookup finds no status text | Detail shown with blank text area |
| School user lookup fails | Detail shown with blank name |
| Invalid selection mark | Mark cleared; listing re-displayed |
| Empty result set | Listing re-displayed with no rows |

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged entry point. SGM735CL makes no SGM580 or GETUSR call |
| Access control | Enforced by the calling menu and IBM i object authority over SGM735CL |
| Data access | Read-only; no database writes are possible from this module |
| Selection mode | A calling maintenance program can drive the screens with a non-'I' mode flag; that program is the authority boundary in that case |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
  M[Music School Administration menu] --> W[SGM735CL]
  MT[LMS Course Unit Book maintenance program, not staged] --> P[SGM735]
  W --> P
  P --> D508[DAT508]
  P --> D507[DAT507]
  P --> T4[TBLF04]
```

| Level | Program | Called By | Notes |
|---|---|---|---|
| 0 | Menu | -- | Entry point |
| 1 | SGM735CL | Menu | Wrapper, no auth call |
| 1 | SGM735 | SGM735CL / maintenance program | Main program (selection mode caller not staged) |
| 2 | DAT508, DAT507, TBLF04 | SGM735 | Shared utilities |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
  P[SGM735] --> F1[SGM735FM display file]
  P --> F2[SLMCCB]
  P --> F3[SLMCCT]
  P --> F4[SCHUSR]
  P --> F5[MENUCTL]
  P --> U1[DAT508]
  P --> U2[DAT507]
  P --> U3[TBLF04]
  U3 --> T1[Table partition SZSTSF]
  W[SGM735CL] --> P
```

---

## 21. Logical Architecture

| Layer | Components | Notes |
|---|---|---|
| Presentation | SGM735FM (SCRN1-SCRN4) | 5250 display file; subfile-based listing |
| Application | SGM735 (mainline + NEWOPT/LDSFLE/DSPDTL) | All enquiry logic in one OPM program |
| Control | SGM735CL | Thin CL wrapper, no auth |
| Data | SLMCCB (primary), SLMCCT, SCHUSR, MENUCTL (references) | All read-only |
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

Low. One mainline loop with three small subroutines (NEWOPT, LDSFLE, DSPDTL). The detail
subroutine contains the only non-trivial logic: a relative-read loop that re-matches the
exact row on four fields.

### 23.2 Notable Patterns

- **Dual-mode enquiry/selection pattern** (mode flag 'I' vs other) shared with SGM733 in
  this batch; the same screen serves both a menu enquiry and a maintenance pick-list.
- **Indicator-60-driven UI** -- the X selection key on the command line and the valid
  handling of X in the row loop are both gated by one program indicator set from the mode
  flag.
- **Subfile page size 15 / page 14** via SFLSIZ/SFLPAG in the display file.
- A **saved subfile counter** (SAVRRN) is maintained by LDSFLE so page loading can resume
  correctly after a detail view.

### 23.3 Missing Documentation

- The calling maintenance program (selection-mode client) is not staged; its name and
  behaviour are "Unable to determine from source code."
- PF definitions for SLMCCB, SLMCCT, SCHUSR, MENUCTL are not staged in this folder; the
  exact composite key of SLMCCB is "Unable to determine from source code."
- The menu option number for this module is not present in the staged source.

### 23.4 Commented-out / removed code

- No commented-out (column-7 '- ') code lines were found in the staged SGM735 source.
- The RPG header comment says "Created On 12/08/2026" and "Created By Janice Tay"; the
  DSPF contains earlier TS comment lines (91/05/17) inherited from a template display
  file.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| SLMCCB | Read (positioned, sequential, relative) | Available (SCSRC; PF not staged, usage confirmed in SGM735) |
| SLMCCT | Read (chain) | Available (SCSRC; PF not staged, usage confirmed in SGM735) |
| SCHUSR | Read (chain) | Available (SCSRC; shared file, staged elsewhere) |
| MENUCTL | Read (chain) | Available (CTLSRC) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM735CL | CL wrapper | Available (staged) |
| SGM735 | Enquiry program | Available (staged) |
| DAT508 | Screen system date | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| TBLF04 | Table lookup | Available (MMSRC) |
| SGM580 | (NOT called by this module) | Available (SCSRC) -- listed for contrast |

### A.3 Display Files

| Display File | Availability |
|---|---|
| SGM735FM | Available (staged) |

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
| SGM735CL.CLP | 12 | 01_SOURCE_FILE\SGM735CL_LMS_Course_Unit_Book_Enquiry\SGM735CL.CLP |
| SGM735.RPG | 223 | 01_SOURCE_FILE\SGM735CL_LMS_Course_Unit_Book_Enquiry\SGM735.RPG |
| SGM735FM.DSPF | 148 | 01_SOURCE_FILE\SGM735CL_LMS_Course_Unit_Book_Enquiry\SGM735FM.DSPF |

Full text remains in the staged source folder; not reproduced here.

---

## Appendix C: Prompt Version History

| Version | Date | Standard | Notes |
|---|---|---|---|
| 2.0 | December 2026 | Business View v2 (S501-S600 batch) | Generated from staged OPM source; markdown only; mermaid source blocks in-document |

---

## Appendix D: Program Call Matrix

### D.1 SGM735CL (1 called program)

| Target | Purpose | Where Staged |
|---|---|---|
| SGM735 | Main enquiry program | 01_SOURCE_FILE\SGM735CL_LMS_Course_Unit_Book_Enquiry\ |

### D.2 SGM735 (3 external calls)

| Target | Purpose | Where Staged |
|---|---|---|
| DAT508 | Screen system date | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| DAT507 | Date format conversion | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| TBLF04 | Table lookup (SZSTSF) | 01_SOURCE_FILE\_SUBPROGRAMS\ |

### D.3 Summary Statistics

- Total programs in call tree: 5 (SGM735CL, SGM735, DAT508, DAT507, TBLF04)
- Total display files: 1 (SGM735FM)
- Total database files: 4 (all read-only)
- Not found: none

---

*End of SGM735 Complete Functional Specification (Business View v2.0) | December 2026*
