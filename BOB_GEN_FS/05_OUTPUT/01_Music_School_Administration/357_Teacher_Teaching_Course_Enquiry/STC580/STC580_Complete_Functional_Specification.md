# STC580 Complete Functional Specification
## Teacher Teaching Course Enquiry

> **Program:** STC580 / STC580CL | **CSV S No:** 357 | **Generated:** December 2026
> **AS/400 Files Downloaded:** None -- all source files were pre-staged in 01_SOURCE_FILE

---

## Section 1: Executive Summary

Teacher Teaching Course Enquiry (STC580) is a read-only green-screen module that shows the course unit assignments for a specific teacher. The user enters a teacher number and optionally filters by assignment status (Active / Inactive / all). The subfile shows course description, short name, teacher level, effective date, end date, and last-updated details. No data is written or deleted. Access is menu-controlled (no SGM580 in STC580CL). Can also be called by STC565 with XFLG='I' (teacher# pre-set, teacher field protected).

**Author:** Janice Tay, 7 June 2002.

---

## Section 2: Module Identity

| Attribute | Value |
|---|---|
| Module Name | Teacher Teaching Course Enquiry |
| Primary Program | STC580 |
| CL Controller | STC580CL |
| Display File | STC580FM |
| CSV S No | 357 |
| Source Library | BIBASSRC/SCSRC |

---

## Section 3: Source Programs Analyzed

| Program | Type | Lines | Status |
|---|---|---|---|
| STC580CL | CL | 9 | Pre-staged |
| STC580 | RPG | ~265 | Pre-staged |
| STC580FM | DSPF | 104 | Pre-staged |

**AS/400 Download:** None required.

---

## Section 4: Program Architecture

```
STC580CL
  |-- No auth check
  |-- CALL STC580 PARM(&TCHR# &FLAG)
      Defaults: teacher# = 0, flag = blank

STC580 (RPG)
  |-- Files: STC580FM, MENUCTL, STCTCU, STCMST, SGMCCT, TBLFLDL1
  |-- Entry: XTCNUM(5,0), XFLG(1A)
  |-- If XFLG='I': IN60=on (teacher# protected, called by STC565)
  |-- Default status from TBLFLDL1 (SZSTSF table)
  |-- EXSR NEWOPT: init subfile, load teacher name via STCMST/SST508
  |-- LDSFLE: READE STCTCU by teacher#
        |-- Active filter: skip if STTCND > 0 and STTCND < system date
        |-- Inactive filter: skip if STTCND = 0 or STTCND > system date
        |-- CHAIN SGMCCT (get course description + short name)
        |-- Convert dates via DAT507
        |-- WRITE SCRN2
  |-- Cmd01=END; Cmd02=STC501; Cmd03=Roll Up (LDSFLE)
  |-- '?' for status -> TBLF03; status validation -> TBLF04
```

---

## Section 5: Process Flow

```
START
  +--> No auth check
  +--> Default status from TBLFLDL1 (SZSTSF)
  +--> Display SCRN3 + SCRN1
  |
  +--> Validate teacher# (STCMST), status (TBLF04)
  +--> EXSR NEWOPT -> LDSFLE
        +--> READE STCTCU by teacher#
        +--> Apply active/inactive filter
        +--> Enrich with course unit details (SGMCCT)
        +--> Convert dates (DAT507)
        +--> WRITE SCRN2 row
  |
  +--> Cmd01=END; Cmd02=STC501; Roll Up=next page
```

---

## Section 6: Screen Specifications

### SCRN1 (green-screen title: 'Teacher Teaching Course Enquiry')

| Row | Field | Mode |
|---|---|---|
| 4:3 | Teacher Number | Input (protected if IN60=on) |
| 4:29 | Teacher Name | Display |
| 5:3 | 'Sel all/active/inactive:' + status code | Input |
| 7:3 | Column headings (Course Name, Short Name, Level, Eff Date, End Date, Updated By, Date) | Label |
| 8+ | Subfile rows (SCRN2) | Display |

### SCRN3 (Command line)
- Cmd 01=Return; Cmd 02=Search Teacher# (conditional on IN60=off); Roll Keys to Page

---

## Section 7: Business Rules

| Rule | Summary |
|---|---|
| BR-001 | Teacher number required; must exist in STCMST |
| BR-002 | Status filter: A=active, I=inactive, blank=all |
| BR-003 | '?' shows first value from SZSTSF table |

*Full rules in STC580-Business-Rules-Wiki.md*

---

## Section 8: User Stories

| Story | Title | Priority |
|---|---|---|
| US-001 | View courses assigned to a teacher | P0 |
| US-002 | Filter by assignment status | P1 |
| US-003 | Search for a teacher | P1 |

*Full user stories in STC580-User-Stories.md*

---

## Section 9: Data File Specifications

| File | Mode | Key |
|---|---|---|
| STC580FM | WORKSTN | -- |
| MENUCTL | Input | Record 1 |
| STCTCU | Input | Teacher# (READE) |
| STCMST | Input | Teacher# (CHAIN) |
| SGMCCT | Input | Course unit ID (CHAIN) |
| TBLFLDL1 | Input LF | Table name (CHAIN) |

---

## Section 10: Validation Rules

| ID | Field | Condition | Error |
|---|---|---|---|
| V-001 | Teacher Number | Not in STCMST | "Please enter valid teacher number." |
| V-002 | Status Code | Not in TBLF04 (SZSTSF) | "Please enter valid status code." |

---

## Section 11: Database Analysis

**STCTCU** (physical file): teacher-course assignment records. SETLL by teacher# then READE. Active status logic: STTCND (end date) used -- if STTCND > 0 and STTCND < system date, the assignment is inactive; if STTCND = 0 or > system date, it is active. SGMCCT chained for course description and short name. Dates converted from YYYYMMDD to DDMMYYYY via DAT507 for display.

---

## Section 12: External Interfaces

| Programme | Purpose |
|---|---|
| STC501 | Teacher search popup (Cmd 02) |
| SST508 | Teacher name retrieval |
| TBLF03 | First value from SZSTSF table |
| TBLF04 | Validate status code |
| DATE10 | System date |
| DAT507 | Date conversion |

---

## Section 13: Modification History

| Date | Description |
|---|---|
| 7 Jun 2002 | Programme written (Janice Tay) |

---

## Section 14: Known Gaps

| Gap | Description |
|---|---|
| No auth check | STC580CL does not call SGM580 |
| Called by STC565 | XFLG='I' path used by STC565 (not in this source set) |

---

## Section 15: ERD Summary

*Full ERD in STC580-ERD.md*. 5 database files; 2 confirmed relationships.

---

## Section 16: Appendix A -- Dependency Inventory

| Object | Type | Status |
|---|---|---|
| STC580CL | CL | Available (SCSRC) |
| STC580 | RPG | Available (SCSRC) |
| STC580FM | DSPF | Available (SCSRC) |
| STCTCU | PF | Available (inferred) |
| STCMST | PF | Available (inferred) |
| SGMCCT | PF | Available (inferred) |
| TBLFLDL1 | LF | Available (inferred) |
| MENUCTL | PF | Available (inferred) |
| STC501 | RPG | Available (SCSRC) |
| SST508 | RPG | Available (SCSRC) |
| TBLF03 | RPG | Available (CTLSRC) |
| TBLF04 | RPG | Available (CTLSRC) |
| DATE10 | RPG | Available (CTLSRC) |
| DAT507 | RPG | Available (CTLSRC) |

---

## Section 17: Appendix B -- Source Summary

**STC580CL.CLP (9 lines):** Minimal CL shell; calls STC580 with teacher# and flag.

**STC580.RPG (~265 lines):** F-specs: 6 files. Entry: teacher# and flag. Status defaults from TBLFLDL1. Active/inactive filter logic on STTCND field. Subroutines: NEWOPT, LDSFLE, INIT.

**STC580FM.DSPF (104 lines):** SCRN2 (SFL), SCRN1 (SFLCTL), SCRN3 (command keys). Screen size 24x80.

---

## Section 18: Appendix C -- Diagram Placeholders

### Figure 1 -- Process Flow

```mermaid
flowchart TD
    A[STC580CL - No auth] --> B[STC580 - Default status from SZSTSF]
    B --> C[Display SCRN1]
    C --> D{User input}
    D -->|Cmd01| Z[End]
    D -->|Cmd02| E[Teacher search STC501]
    E --> C
    D -->|Re-submit| F[Validate teacher and status]
    F -->|Error| C
    F -->|Valid| G[Load subfile from STCTCU]
    G --> H[Display course list]
    H -->|Roll Up| G
```

*Diagram placeholder: diagrams\fig1_process_flow.jpg*

### Figure 2 -- Component Diagram

```mermaid
graph LR
    STC580CL --> STC580
    STC580 --> STCTCU[(Teacher Course<br>Assignment)]
    STC580 --> STCMST[(Teacher Master)]
    STC580 --> SGMCCT[(Course Unit Master)]
    STC580 --> TBLFLDL1[(Reference Table LF)]
    STC580 --> STC501[Teacher Search]
    STC580 --> SST508[Teacher Name]
    STC580 --> TBLF03[Table First Value]
    STC580 --> TBLF04[Table Validate]
    STC580 --> DATE10[System Date]
    STC580 --> DAT507[Date Convert]
```

*Diagram placeholder: diagrams\fig2_component_graph.jpg*

### Figure 3 -- Call Hierarchy

```mermaid
graph TD
    STC580CL --> STC580
    STC580 --> STC501
    STC580 --> SST508
    STC580 --> TBLF03
    STC580 --> TBLF04
    STC580 --> DATE10
    STC580 --> DAT507
```

*Diagram placeholder: diagrams\fig3_call_hierarchy.jpg*

### Figure 4 -- ERD

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ TEACHER_COURSE_ASSIGNMENT : "is assigned to"
    COURSE_UNIT_MASTER ||--o{ TEACHER_COURSE_ASSIGNMENT : "included in"
```

*Diagram placeholder: diagrams\fig4_erd.jpg*

---

*End of STC580_Complete_Functional_Specification.md*
*Duration: S357 document set generated in approximately 4 minutes*
