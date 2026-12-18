# STC581 Complete Functional Specification
## Teacher Teaching School Enquiry

> **Program:** STC581 / STC581CL | **CSV S No:** 358 | **Generated:** December 2026
> **AS/400 Files Downloaded:** None -- all source files were pre-staged in 01_SOURCE_FILE

---

## Section 1: Executive Summary

Teacher Teaching School Enquiry (STC581) is functionally identical in structure to STC580 (Teacher Teaching Course Enquiry) but reads STCTSC (teacher-school assignments) instead of STCTCU. It shows the schools a specific teacher is assigned to, filtered by status. Each row shows course unit description/short name, school short code, effective and end dates, and last-updated details. No data is written or deleted. Access is menu-controlled (no SGM580 call). Can also be called by STC565 (flag='I').

**Author:** Janice Tay, 10 June 2002.

---

## Section 2: Module Identity

| Attribute | Value |
|---|---|
| Module Name | Teacher Teaching School Enquiry |
| Primary Program | STC581 |
| CL Controller | STC581CL |
| Display File | STC581FM |
| CSV S No | 358 |
| Source Library | BIBASSRC/SCSRC |

---

## Section 3: Source Programs Analyzed

| Program | Type | Lines | Status |
|---|---|---|---|
| STC581CL | CL | 9 | Pre-staged |
| STC581 | RPG | ~270 | Pre-staged |
| STC581FM | DSPF | 104 | Pre-staged |

**AS/400 Download:** None required.

---

## Section 4: Program Architecture

```
STC581CL
  |-- No auth check
  |-- CALL STC581 PARM(&TCHR# &FLAG)

STC581 (RPG)
  |-- Files: STC581FM, MENUCTL, STCTSC, STCMST, SGMCCT, TBLSTR, TBLFLDL1
  |-- Entry: XTCNUM(5,0), XFLG(1A)
  |-- If XFLG='I': IN60=on (teacher# protected)
  |-- Default status from TBLFLDL1 (SZSTSF)
  |-- EXSR NEWOPT: init subfile
  |-- LDSFLE: READE STCTSC by teacher#
        |-- Active filter: STTSND (school end date)
        |-- CHAIN SGMCCT (course description + short name)
        |-- CHAIN TBLSTR (school short code, using STRNUM)
        |-- Convert dates via DAT507
        |-- WRITE SCRN2
  |-- Cmd01=END; Cmd02=STC501; Roll Up=LDSFLE
```

---

## Section 5: Process Flow

```
START
  +--> No auth check
  +--> Default status from TBLFLDL1 (SZSTSF)
  +--> Validate teacher# (STCMST), status (TBLF04)
  +--> EXSR NEWOPT -> LDSFLE
        +--> READE STCTSC by teacher#
        +--> Active filter on STTSND (school end date)
        +--> CHAIN SGMCCT (course details)
        +--> CHAIN TBLSTR (school short code)
        +--> Convert dates (DAT507)
        +--> WRITE SCRN2 row
  +--> Cmd01=END; Cmd02=STC501; Roll Up=next page
```

---

## Section 6: Screen Specifications

### SCRN1 (green-screen title: 'Teacher Teaching School Enquiry')

| Row | Field | Mode |
|---|---|---|
| 4:3 | Teacher Number | Input (protected if IN60=on) |
| 4:29 | Teacher Name | Display |
| 5:3 | Status filter ('A', 'I', blank) | Input |
| 7:3 | Column headings (Course, Short Name, School, Eff Date, End Date, Updated By, Date) | Label |
| 8+ | Subfile rows (SCRN2) | Display |

---

## Section 7: Business Rules

| Rule | Summary |
|---|---|
| BR-001 | Teacher number required; must exist in STCMST |
| BR-002 | Status filter: A=active, I=inactive, blank=all (applied on STTSND) |
| BR-003 | '?' shows first value from SZSTSF table |

*Full rules in STC581-Business-Rules-Wiki.md*

---

## Section 8: User Stories

| Story | Title | Priority |
|---|---|---|
| US-001 | View schools a teacher is assigned to | P0 |
| US-002 | Filter by assignment status | P1 |
| US-003 | Search for a teacher | P1 |

*Full user stories in STC581-User-Stories.md*

---

## Section 9: Data File Specifications

| File | Mode | Key |
|---|---|---|
| STC581FM | WORKSTN | -- |
| MENUCTL | Input | Record 1 |
| STCTSC | Input | Teacher# (READE) |
| STCMST | Input | Teacher# |
| SGMCCT | Input | Course unit ID |
| TBLSTR | Input | School store# (STRNUM) |
| TBLFLDL1 | Input LF | SZSTSF table name |

---

## Section 10: Validation Rules

| ID | Field | Condition | Error |
|---|---|---|---|
| V-001 | Teacher Number | Not in STCMST | "Please enter valid teacher number." |
| V-002 | Status Code | Not in TBLF04 (SZSTSF) | "Please enter valid status code." |

---

## Section 11: Database Analysis

**STCTSC** (teacher-school assignment records): keyed by teacher#. SETLL + READE pattern. Active status logic uses STTSND (school assignment end date). SGMCCT chained for course details. TBLSTR chained using STRNUM (school number from STCTSC) for school short code.

**Key difference from STC580:** STC580 reads STCTCU (teacher-course file, end date = STTCND). STC581 reads STCTSC (teacher-school file, end date = STTSND). Logic is otherwise identical.

---

## Section 12: External Interfaces

| Programme | Purpose |
|---|---|
| STC501 | Teacher search popup |
| SST508 | Teacher name retrieval |
| TBLF03 / TBLF04 | Reference table lookup/validation |
| DATE10 / DAT507 | Date utilities |

---

## Section 13: Modification History

| Date | Description |
|---|---|
| 10 Jun 2002 | Programme written (Janice Tay) |

---

## Section 14: Known Gaps

| Gap | Description |
|---|---|
| No auth check | STC581CL does not call SGM580 |
| Called by STC565 | XFLG='I' path (not in this source set) |

---

## Section 15: ERD Summary

*Full ERD in STC581-ERD.md*. 6 database files; 3 confirmed relationships.

---

## Section 16: Appendix A -- Dependency Inventory

| Object | Type | Status |
|---|---|---|
| STC581CL | CL | Available (SCSRC) |
| STC581 | RPG | Available (SCSRC) |
| STC581FM | DSPF | Available (SCSRC) |
| STCTSC | PF | Available (inferred) |
| STCMST | PF | Available (inferred) |
| SGMCCT | PF | Available (inferred) |
| TBLSTR | PF | Available (inferred) |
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

**STC581CL.CLP (9 lines):** Minimal CL shell; calls STC581 with teacher# and flag.

**STC581.RPG (~270 lines):** Structurally identical to STC580. Reads STCTSC instead of STCTCU. Uses STTSND for active/inactive filter. TBLSTR lookup for school short code.

**STC581FM.DSPF (104 lines):** SCRN2 (SFL), SCRN1 (SFLCTL), SCRN3 (command keys). Screen layout mirrors STC580FM with school code column instead of teacher level.

---

## Section 18: Appendix C -- Diagram Placeholders

### Figure 1 -- Process Flow

```mermaid
flowchart TD
    A[STC581CL - No auth] --> B[STC581 - Default status SZSTSF]
    B --> C[Display SCRN1]
    C --> D{User input}
    D -->|Cmd01| Z[End]
    D -->|Cmd02| E[Teacher search STC501]
    E --> C
    D -->|Re-submit| F[Validate teacher and status]
    F -->|Error| C
    F -->|Valid| G[Load subfile from STCTSC]
    G --> H[Display school list]
    H -->|Roll Up| G
```

*Diagram placeholder: diagrams\fig1_process_flow.jpg*

### Figure 2 -- Component Diagram

```mermaid
graph LR
    STC581CL --> STC581
    STC581 --> STCTSC[(Teacher School<br>Assignment)]
    STC581 --> STCMST[(Teacher Master)]
    STC581 --> SGMCCT[(Course Unit Master)]
    STC581 --> TBLSTR[(School Store)]
    STC581 --> STC501[Teacher Search]
    STC581 --> SST508[Teacher Name]
    STC581 --> TBLF03[Table First Value]
    STC581 --> TBLF04[Table Validate]
    STC581 --> DATE10[System Date]
    STC581 --> DAT507[Date Convert]
```

*Diagram placeholder: diagrams\fig2_component_graph.jpg*

### Figure 3 -- Call Hierarchy

```mermaid
graph TD
    STC581CL --> STC581
    STC581 --> STC501
    STC581 --> SST508
    STC581 --> TBLF03
    STC581 --> TBLF04
    STC581 --> DATE10
    STC581 --> DAT507
```

*Diagram placeholder: diagrams\fig3_call_hierarchy.jpg*

### Figure 4 -- ERD

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ TEACHER_SCHOOL_ASSIGNMENT : "is assigned to"
    COURSE_UNIT_MASTER ||--o{ TEACHER_SCHOOL_ASSIGNMENT : "for course"
    SCHOOL_STORE ||--o{ TEACHER_SCHOOL_ASSIGNMENT : "at school"
```

*Diagram placeholder: diagrams\fig4_erd.jpg*

---

*End of STC581_Complete_Functional_Specification.md*
*Duration: S358 document set generated in approximately 4 minutes*
