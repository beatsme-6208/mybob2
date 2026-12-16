# Complete Functional Specification: Course Fee Enquiry

**Module:** SGM513 - Course Fee Enquiry
**Menu Description:** Course Fee Enquiry
**Primary Controller:** SGM513CL
**Business Domain:** Music School Administration - Course Fees
**Document Standard:** Business View v2
**Author (original):** Tee Chong Hong, 24 December 2000
**Last Modified:** 06 June 2025 (TAYLH - add special billing check)
**Specification Date:** December 2026 (Session 28)
**Duration (this document):** ~22 min

---

## Table of Contents

1. Executive Summary
2. System Context
3. Source Files Inventory
4. How to Access
5. Programme Architecture
6. Screen Flow
7. Screen Descriptions
8. Business Rules (Business View)
9. User Stories
10. Validation Rules
11. Database Files
12. Called Sub-Programs and External Dependencies
13. Fee Calculation Detail
14. Error Handling
15. Security and Access Control
16. Modification History
17. Known Gaps and Business Risks
18. Considerations for Modernisation
19. Diagram Index
20. Process Flow Diagram
21. Component Graph Diagram
22. Call Hierarchy Diagram
23. Entity Relationship Diagram
24. Appendix A: Dependency Availability Matrix

---

## 1. Executive Summary

Course Fee Enquiry (SGM513) is a scrollable fee enquiry screen showing current course unit fees by school. For each active (non-expired) fee record, the programme calculates:

1. The sum of four fee components (tuition + facility + miscellaneous + assessment) = base monthly fee
2. GST applied to the base monthly fee = monthly fee with GST
3. Monthly fee with GST multiplied by the number of fee-term months = **Total Period Fee**

Since June 2025, the fee-term month count may be overridden by a special billing arrangement for the course unit.

Users may browse the list by typing a Course Unit Code to position, use Cmd 03 to call the Course Unit search screen (SGM551), or type X to drill into the full fee detail via SGM656. The screen is an enquiry; it does not allow editing.

---

## 2. System Context

| Item | Value |
|---|---|
| Programme ID | SGM513 |
| Controller CLP | SGM513CL |
| Menu Entry | Course Fee Enquiry (option 32) |
| Screen Title | "Search For Course Unit Fee" |
| Author | Tee Chong Hong |
| Created | 24 December 2000 |
| Last Modified | 06 June 2025 (TAYLH) |
| Source Library | BIBASSRC/SCSRC |
| Lines of Source | ~285 |
| Display File | SGM513FM |

---

## 3. Source Files Inventory

| File | Type | Lines | Description |
|---|---|---|---|
| SGM513CL | CLP | 29 | Controller - auth via SGM580, calls SGM513 |
| SGM513 | RPG (OPM) | ~285 | Course Unit Fee enquiry, fee calculation, drill-down |
| SGM513FM | DDS DSPF | ~100 | SCRN1 (control) + SCRN2 (subfile rows) + SCRN3 (command bar) |

---

## 4. How to Access

This programme requires a valid school user login. It is accessed as option 32 on the School Course Administration menu.

| Menu | Option | Called Program |
|---|---|---|
| School Course Administration | 32 | SGM513CL |

---

## 5. Programme Architecture

SGM513CL retrieves the user's IBM i profile and group, calls SGM580 for school user authentication (user group SCH, minimum access level 1, programme name SGM513). If authentication fails (CANCOD not 'OK'), the programme exits immediately. On success, SGM513 is called with the starting Course Unit Code and the authenticated user's school number.

SGM513 reads MENUCTL once for the company name. The current date is retrieved via DAT508 and converted to internal format via DAT507. At startup, the GST rate is retrieved by calling GETGST with the invoice date, GST qualification code (from OPTIONS file), and century prefix (from INVDAT).

For each page load, SGMCCUL1 is read sequentially by unit short name from the starting position. For each unit, SGMCUF records are read by unit number. Fee records with an end date before the current date are skipped (they are expired). For each current fee record, the four fee components are summed, GST is applied, and the total period fee is calculated using SGMFTM (fee term) or SGMCCY (special billing override, if applicable). The school short name is retrieved from TBLSTR per row.

---

## 6. Screen Flow

```
SGM513CL
  |
  +-- SGM580 (Authentication: USRGRP=SCH, MINLVL=1, PRGNM='SGM513')
  |     CANCOD != 'OK' ? -> EXIT
  |
  +-- SGM513 (Main Programme)
        |
        +-- SCRN1 + SCRN2: Fee Enquiry Screen
              |
              +-- Cmd 01: Return / Exit
              +-- Cmd 03: Search Course Unit -> call SGM551
              +-- New Unit Code entered: reposition and reload list
              +-- Roll Up: load next page of current fee records
              +-- X on row: call SGM656 (fee detail), refresh list on return
```

---

## 7. Screen Descriptions

### SCRN1 - Search Control Screen (Subfile Control)

Green-screen title: **'Search For Course Unit Fee'**

| Area | Content |
|---|---|
| Line 1 | Company name, date |
| Line 2 | Programme ID (SGM513), "Search For Course Unit Fee", time |
| Line 4 | "Start at Course Unit..:" - search field (8-char unit code); Unit Number (read-only); Course Unit Description (read-only, pink) |
| Lines 5-6 | Column headings |
| Lines 7+ | Subfile rows (up to 15 per page) |

### SCRN2 - Subfile Row

Each row displays:

| Column | Content | Notes |
|---|---|---|
| Selection | 1-char input | Error highlighted if non-X entered |
| Unit Code | 8-char unit short name | Red |
| Unit Description | 22-char unit name | |
| School Number | 3-digit number | Pink |
| School Short Name | 8-char abbreviation | Blue |
| Monthly Fee (base) | Decimal (7.2) | Sum of four components, pre-GST |
| Hours Indicator | 1-char peak/off-peak | |
| Fee Term Months | 1-digit count | Red - standard or special billing override |
| Monthly Fee with GST | Decimal (7.2) | Base fee plus GST |
| Total Period Fee | Decimal (7.2) | Monthly with GST x fee term months |
| Fee Start Date | DD/MM/YYYY | Turquoise |

### SCRN3 - Command Bar

| Key | Label |
|---|---|
| Cmd 01 | Return |
| X | View Detail |
| Cmd 03 | Search Course Unit |
| Roll Keys to Page | Paging |

---

## 8. Business Rules

> *This section presents business rules in plain English. No RPG field names, indicators, or opcodes are used.*

---

### BR-001: School User Authentication Required

**Rule:** Access requires a valid school user. The authentication programme is called with user group SCH and minimum access level 1. If the check fails, the programme exits without displaying any screen.

---

### BR-002: Search Positioning by Course Unit Code

**Rule:** The user may enter a Course Unit Short Name in the "Start at Course Unit" field. The results list repositions to begin at the first fee record for a unit code equal to or after the entered value.

---

### BR-003: Course Unit Description Auto-Populated

**Rule:** When a Course Unit Code is entered, the matching Unit Description and Unit Number are retrieved and shown in the header.

---

### BR-004: Expired Fee Records are Hidden

**Rule:** Fee records with an end date earlier than today are skipped during page loading. Only current and open-ended records are shown. An open-ended fee record (no end date) is always shown.

**Business impact:** Users always see the currently applicable fee schedule. Historical records are invisible from this screen.

---

### BR-005: Fee Calculation - Base Monthly Fee

**Rule:** The base monthly fee is calculated by summing four components for each fee record:
- Tuition fee
- Facility fee
- Miscellaneous fee
- Assessment fee

---

### BR-006: GST Applied to Monthly Fee

**Rule:** The current GST rate is retrieved at programme startup. GST is calculated as: Base Monthly Fee x (GST Rate / 100). The monthly fee inclusive of GST is then multiplied by the fee-term month count to produce the Total Period Fee.

---

### BR-007: Special Billing Overrides Fee Term Month Count

**Rule:** If a special billing arrangement exists for a course unit, the fee-term month count used in the Total Period Fee calculation is taken from the special billing record, overriding the standard course fee term. Added June 2025.

---

### BR-008: X Selection Drills into Fee Detail

**Rule:** Typing X on any fee row calls SGM656 (fee detail) with the Unit Number, School Number, Hours Indicator, and Fee Start Date. The fee list is refreshed after return. Only X is a valid selection character; any other entry triggers an error.

---

### BR-009: Cmd 03 Opens Course Unit Search

**Rule:** Pressing Cmd 03 calls SGM551 (Course Unit Enquiry) in selection mode. The selected unit is returned and the fee list reloads from that unit.

---

### BR-010: Paging

**Rule:** The list shows up to 15 rows per page. Roll Up loads the next page of current fee records.

---

### BR-011: Exit

**Rule:** Cmd 01 exits the enquiry. No data is changed.

---

## 9. User Stories

> *This section summarises user stories. Full detail with acceptance criteria is in [`SGM513-User-Stories.md`](SGM513-User-Stories.md).*

### Story Map Overview

| Epic | Story ID | Title | Priority |
|---|---|---|---|
| Access and Security | US-001 | Authenticate and Open the Course Fee Enquiry | P0 |
| Finding and Browsing | US-002 | Search by Course Unit Code | P1 |
| Finding and Browsing | US-003 | See Only Current Fees | P0 |
| Finding and Browsing | US-008 | Page Through Fee Results | P1 |
| Understanding Fees | US-004 | Understand Total Period Fee Including GST | P1 |
| Understanding Fees | US-005 | Understand Special Billing Fee Term Override | P1 |
| Drill-Down and Tools | US-006 | Drill Into Fee Detail | P1 |
| Drill-Down and Tools | US-007 | Search for a Course Unit Using the Lookup Screen | P1 |
| Exit | US-009 | Exit the Course Fee Enquiry | P0 |

### US-001 Summary
**As a** school administrator, **I want to** log in and open the Course Fee Enquiry, **so that** I can view the current fee schedule. Authentication is required; screen does not open if credentials are invalid.

### US-002 Summary
**As a** school administrator, **I want to** type a Course Unit Code to jump to that unit's fees, **so that** I can find fees quickly without scrolling.

### US-003 Summary
**As a** school administrator, **I want to** see only current fee records, **so that** I am not confused by expired schedules. Historical fees require a separate report.

### US-004 Summary
**As a** school administrator, **I want to** see the total fee a student would pay including GST, **so that** I can answer fee queries accurately.

### US-005 Summary
**As a** school administrator, **I want to** understand when a special billing arrangement affects the fee total, **so that** I can explain unexpected totals to students or parents.

### US-006 Summary
**As a** school administrator, **I want to** select a fee row with X to view the full fee detail, **so that** I can see all components, effective dates, and other attributes.

### US-007 Summary
**As a** school administrator, **I want to** press Cmd 03 to browse and select a course unit, **so that** I can find the right unit without knowing its exact code.

### US-009 Summary
**As a** school administrator, **I want to** press Cmd 01 to exit, **so that** I can return to the menu. No data is changed.

---

## 10. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Selection character | Only X is valid in the selection field | Error indicator set; row highlighted; message "Please select by 'X' only !" |
| Fee end date | End date earlier than today | Fee record is skipped - not shown in results |
| Authentication | School user, minimum level 1 | Programme exits immediately without displaying screen |

---

## 11. Database Files

| File | Type | Access | Description |
|---|---|---|---|
| MENUCTL | Physical | Read-once | System control record (company name) |
| SGMCUF | Physical | Keyed sequential read | Course Unit Fee file - source of all displayed fee rows |
| SGMCCUL1 | Logical | Keyed sequential read | Course Unit indexed by Short Name |
| SGMCCT | Physical | Keyed chain | Course Master (get course code and fee term per unit) |
| SGMFTM | Physical | Keyed chain | Fee Term Master (get months per fee term) |
| SGMCCY | Physical | Keyed chain | Special Billing file (override fee term, June 2025+) |
| TBLSTR | Physical | Keyed chain | School/Store Master (get school short name per row) |
| INVDAT | Physical | Read-once | Invoice Date file (get current billing date and century) |
| OPTIONS | Physical | Keyed chain | System Options file (get GST qualification code) |
| SGM513FM | Display | Workstn | Screen definitions |

---

## 12. Called Sub-Programs and External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (BIBASSRC) |
| DAT507 | Date format conversion (DMY to YMD) | Available (BIBASSRC/CTLSRC) |
| DAT508 | Get current date in DDMMYYYY format | Available (BIBASSRC/CTLSRC) |
| GETGST | Retrieve current GST rate | Available (BIBASSRC/MMSRC) |
| SGM551 | Course Unit Enquiry (called on Cmd 03) | Available (BIBASSRC/SCSRC) |
| SGM656 | Fee Detail programme (called on X selection) | Available (BIBASSRC/SCSRC) |

---

## 13. Fee Calculation Detail

For each displayed fee record, the following calculation is performed:

```
Step 1: Base Monthly Fee = Tuition + Facility + Miscellaneous + Assessment
Step 2: GST Amount = Base Monthly Fee x (GST Rate / 100)
Step 3: Monthly Fee with GST = Base Monthly Fee + GST Amount
Step 4: Determine Fee Term Months:
        - If SGMCCY record exists for this unit:
            Fee Term Months = months from Special Billing fee term (SGMFTM)
          Else:
            Fee Term Months = months from standard course fee term (SGMFTM, keyed by SGMCCT fee term code)
Step 5: Total Period Fee = Monthly Fee with GST x Fee Term Months
```

Both Monthly Fee with GST and Total Period Fee are displayed in the results list. Expired fee records (end date < today) are excluded before calculation.

---

## 14. Error Handling

| Error | Trigger | Behaviour |
|---|---|---|
| Invalid selection character | Non-X entered in selection field | Error indicator set; row cursor positioned; message shown; next Enter re-highlights |
| Authentication failure | CANCOD != 'OK' from SGM580 | Programme exits without displaying any screen |
| Course not found | Chain to SGMCCT fails | Course Short Name field is set to blank for that row |
| School not found | Chain to TBLSTR fails | School Short Name field is set to blank for that row |

---

## 15. Security and Access Control

| Action | Required Access | Notes |
|---|---|---|
| Open the programme | School user, minimum level 1 | SGM580 called; exit if not OK |
| Drill into fee detail (X) | Same session - no additional check | SGM656 called directly |
| Search course unit (Cmd 03) | Same session - SGM551 handles its own access | No additional check in SGM513 |

---

## 16. Modification History

| Date | Author | Description |
|---|---|---|
| 24 December 2000 | Tee Chong Hong | Programme created (Course Unit Fee Search) |
| 11 June 2009 | Tee Chong Hong | Modified to make enquiry screen more user-friendly |
| 13 July 2009 | Tee Chong Hong | Modified column headings on enquiry screen |
| 29 May 2012 | Janice Tay | Removed requirement for Unit Number to be non-blank before loading subfile |
| 06 June 2025 | TAYLH | Added special billing check (SGMCCY) to override fee term month count |

---

## 17. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| Expired fees not visible | Historical fee schedules are completely hidden from this screen. A separate report is needed to view past fees. | US-003 |
| Special billing confusion | The June 2025 special billing override changes the Total Period Fee for some units without any visual indicator to the user. Users may not understand why the total differs from similar units. | US-005 |
| GST rate accuracy | Total Period Fee is only as accurate as the GST rate in OPTIONS/INVDAT. An incorrectly configured rate produces wrong totals. | US-004 |
| SGM656 dependency | X selection depends on SGM656. If that programme is unavailable, the drill-down fails. | US-006 |

---

## 18. Considerations for Modernisation

1. Add a date filter to allow users to query fees as at a historical date.
2. Expose a REST API for current fee retrieval so portals and third-party tools can access fees directly.
3. Display GST-exclusive and GST-inclusive amounts in separate columns for transparency.
4. Build a unified fee calculation engine for standard and special billing, replacing runtime conditional logic.
5. Add a visual indicator on rows that use the special billing override fee term.

---

## 19. Diagram Index

| Diagram | File | Description |
|---|---|---|
| Fig 1 | `diagrams/fig1_process_flow.jpg` | End-to-end process flow from authentication to exit |
| Fig 2 | `diagrams/fig2_component_graph.jpg` | Programme and file component relationships |
| Fig 3 | `diagrams/fig3_call_hierarchy.jpg` | Call hierarchy from CLP to sub-programmes |
| Fig 4 | `diagrams/fig4_erd.jpg` | Entity relationship diagram |

---

## 20. Process Flow Diagram

> **Diagram placeholder** — see `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects option 32 Course Fee Enquiry] --> B[SGM513CL calls SGM580 for authentication]
    B --> C{Authenticated}
    C -->|no| Z[Exit - no screen shown]
    C -->|yes| D[SGM513 opens - get date and GST rate]
    D --> E[Load first page of current fee records]
    E --> F[Display fee enquiry screen]
    F --> G{User action}
    G -->|Cmd 01 Return| Z
    G -->|New Unit Code entered| H[Reposition list to new code]
    H --> E
    G -->|Cmd 03 Search Unit| I[Call SGM551 unit search]
    I --> J{Unit selected}
    J -->|yes| H
    J -->|no - cancelled| F
    G -->|Roll Up| K[Load next page of current fees]
    K --> F
    G -->|X on row| L[Call SGM656 fee detail]
    L --> M[Refresh fee list]
    M --> F
    G -->|Invalid selection| N[Show error - X only]
    N --> F
```

---

## 21. Component Graph Diagram

> **Diagram placeholder** — see `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    MENU[IBM i Menu option 32] --> SGM513CL[SGM513CL CLP]
    SGM513CL --> SGM580[SGM580 Authentication]
    SGM513CL --> SGM513[SGM513 RPG]
    SGM513 --> SGM513FM[SGM513FM Display File]
    SGM513 --> MENUCTL[MENUCTL System Control]
    SGM513 --> SGMCUF[SGMCUF Fee File]
    SGM513 --> SGMCCUL1[SGMCCUL1 Unit by Code]
    SGM513 --> SGMCCT[SGMCCT Course Master]
    SGM513 --> SGMFTM[SGMFTM Fee Term]
    SGM513 --> SGMCCY[SGMCCY Special Billing]
    SGM513 --> TBLSTR[TBLSTR School Master]
    SGM513 --> INVDAT[INVDAT Invoice Date]
    SGM513 --> OPTIONS[OPTIONS System Options]
    SGM513 --> DAT507[DAT507 Date Converter]
    SGM513 --> DAT508[DAT508 Date Utility]
    SGM513 --> GETGST[GETGST GST Rate]
    SGM513 --> SGM551[SGM551 Unit Search]
    SGM513 --> SGM656[SGM656 Fee Detail]
```

---

## 22. Call Hierarchy Diagram

> **Diagram placeholder** — see `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CLP[SGM513CL CLP] --> AUTH[SGM580 Authentication]
    CLP --> RPG[SGM513 RPG]
    RPG --> DAT508[DAT508]
    RPG --> DAT507[DAT507]
    RPG --> GETGST[GETGST GST Rate]
    RPG --> MENUCTL_R[Read MENUCTL]
    RPG --> INVDAT_R[Read INVDAT]
    RPG --> OPTIONS_R[Read OPTIONS]
    RPG --> SGMCCUL1_R[Read SGMCCUL1 Unit by Code]
    RPG --> SGMCUF_R[Read SGMCUF Fee Records]
    RPG --> SGMCCT_C[Chain SGMCCT Course Master]
    RPG --> SGMFTM_C[Chain SGMFTM Fee Term]
    RPG --> SGMCCY_C[Chain SGMCCY Special Billing]
    RPG --> TBLSTR_C[Chain TBLSTR School Master]
    RPG --> SGM551_CALL[Call SGM551 Unit Search]
    RPG --> SGM656_CALL[Call SGM656 Fee Detail]
    RPG --> SCRN1[Display SCRN1 Search Control]
    RPG --> SCRN2[Write SCRN2 Subfile Rows]
    RPG --> SCRN3[Write SCRN3 Command Bar]
```

---

## 23. Entity Relationship Diagram

> **Diagram placeholder** — see `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_UNIT {
        int UnitNumber PK
        string UnitCode
        string UnitDescription
        int ParentCourseNumber FK
    }
    COURSE {
        int CourseNumber PK
        string CourseCode
        int FeeTermCode FK
    }
    FEE_TERM {
        int FeeTermCode PK
        int MonthCount
    }
    SCHOOL {
        int SchoolNumber PK
        string SchoolShortName
    }
    FEE_RECORD {
        int UnitNumber PK
        int SchoolNumber PK
        string HoursIndicator PK
        int StartDate PK
        decimal TuitionFee
        decimal FacilityFee
        decimal MiscFee
        decimal AssessmentFee
        int EndDate
    }
    SPECIAL_BILLING {
        int UnitNumber PK
        int FeeTermCode FK
    }
    COURSE_UNIT }o--|| COURSE : "belongs to"
    COURSE }o--|| FEE_TERM : "has standard fee term"
    FEE_RECORD }o--|| COURSE_UNIT : "fee for"
    FEE_RECORD }o--|| SCHOOL : "applies at"
    SPECIAL_BILLING }o--|| COURSE_UNIT : "overrides fee term for"
    SPECIAL_BILLING }o--|| FEE_TERM : "uses special fee term"
```

---

## 24. Appendix A: Dependency Availability Matrix

| Dependency | Type | Availability |
|---|---|---|
| SGM580 | Auth programme | Available (BIBASSRC) |
| SGMCUF | Physical file | Available (BIBASSRC/SCSRC) |
| SGMCCUL1 | Logical file | Available (BIBASSRC/SCSRC) |
| SGMCCT | Physical file | Available (BIBASSRC/SCSRC) |
| SGMFTM | Physical file | Available (BIBASSRC/SCSRC) |
| SGMCCY | Physical file | Available (BIBASSRC/SCSRC) |
| TBLSTR | Physical file | Available (BIBASSRC/SCSRC) |
| INVDAT | Physical file | Available |
| OPTIONS | Physical file | Available |
| MENUCTL | Physical file | Available |
| DAT507 | Utility programme | Available (BIBASSRC/CTLSRC) |
| DAT508 | Utility programme | Available (BIBASSRC/CTLSRC) |
| GETGST | Utility programme | Available (BIBASSRC/MMSRC) |
| SGM551 | Programme | Available (BIBASSRC/SCSRC) |
| SGM656 | Programme | Available (BIBASSRC/SCSRC) |

---

*Specification generated from source analysis of SGM513, SGM513CL, SGM513FM (OPM RPG, IBM i).*
*AS400 downloads this session: None — all source was already staged locally in `01_SOURCE_FILE\SGM513_Course_Unit_Fee_Enquiry\`.*
*Document duration: ~22 min*
