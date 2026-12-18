# STC836 Complete Functional Specification
## Teaching Day Vs Deployment Hours Enquiry

> **Program:** STC836 / STC836CL | **CSV S No:** 355 | **Generated:** December 2026
> **AS/400 Files Downloaded:** None -- all source files were pre-staged in 01_SOURCE_FILE

---

## Section 1: Executive Summary

Teaching Day Vs Deployment Hours Enquiry (STC836) is a read-only green-screen module that compares, for a given teaching month and school base, the potential, deployable, and actual teaching hours by day of week for each teacher. Each teacher occupies 3 subfile rows: potential hours (pink), deployable hours (green), and actual student hours (white). A licensee indicator column is also shown. Users can filter by school base, course base, course code, or individual teacher. Cmd 06 toggles a fold/expand view. Drill-down options 'S' (school detail via STC837) and 'F' (fee code via STC857) are available. Access requires school domain level 1.

**Source files analysed:** 3 (STC836CL.CLP, STC836.RPG, STC836FM.DSPF)
**Author:** Janice Tay. Last DDS compile: 12 April 2024.
**Modifications:** 12044 adds TBLSTX file; 25103 adds STC884 teacher pay-type lookup.

---

## Section 2: Module Identity

| Attribute | Value |
|---|---|
| Module Name | Teaching Day Vs Deployment Hours Enquiry |
| Primary Program | STC836 |
| CL Controller | STC836CL |
| Display File | STC836FM |
| CSV S No | 355 |
| Source Library | BIBASSRC/SCSRC |

---

## Section 3: Source Programs Analyzed

| Program | Type | Lines | Status |
|---|---|---|---|
| STC836CL | CL | 29 | Pre-staged |
| STC836 | RPG | ~570 | Pre-staged |
| STC836FM | DSPF | 206 | Pre-staged |

**AS/400 Download:** None required.

---

## Section 4: Program Architecture

```
STC836CL
  |-- Auth: SGM580 'SCH' level 1
  |-- CALL STC836 PARM(&STRNUM)   <- passes user's school number

STC836 (RPG)
  |-- Files: STC836FM, MENUCTL, MENUPRF, STCTDYL4, STCTDHL4, STCMST, STCLAP, SGMCCT L1, SGMBSE, TBLSTR, TBLSTX
  |-- Entry: INSTR# (school number from CL)
  |-- Get user profile from MENUPRF
  |-- Get system date via DATE10 + DAT507
  |-- Set date range (WSTRD/WENDD) for the teaching month
  |-- Subroutines:
        NEWOPT: initialise subfile
        LDSFLE: load teacher rows (3 per teacher from STCTDHL4/STCTDYL4)
        INTSFL: initialise subfile row
        GETTD: get teaching day hours
        GETDP: get deployment hours (KEY: month+type+teacher)
        GETLA: get licensee hours (STCLAP)
  |-- Cmd01=Return; Cmd02=School base search; Cmd03=Course base search; Cmd04=Course code search
  |-- Cmd06=SFLFOLD toggle
  |-- 'S' -> CALL STC837; 'F' -> CALL STC857
  |-- Mod 25103: CALL STC884 to get teacher pay type (Fixed/Commission)
```

---

## Section 5: Process Flow

```
START
  +--> Auth check (SGM580 SCH level 1)
  +--> Get user school default from MENUPRF
  +--> Get system date, set month range
  +--> Display SCRN3 + SCRN1 search panel
  |
  +--> User Input
        +--> Cmd01 -> END
        +--> Cmd02 -> school base search
        +--> Cmd03 -> course base search
        +--> Cmd04 -> course code search
        |
        +--> Validate month, school base, course base, course code
        +--> EXSR NEWOPT -> EXSR LDSFLE
              |
              +--> For each teacher in STCTDHL4 (by month):
                    +--> GETTD: get Mon-Sun teaching day hours
                    +--> GETDP: get Mon-Sun deployable hours
                    +--> Compute potential hours
                    +--> GETLA: get LA hours
                    +--> Mod 25103: CALL STC884 (get pay type Fixed/Commission)
                    +--> Write 3 SCRN2 rows per teacher
        |
        +--> Display subfile
        +--> Cmd06 -> toggle SFLFOLD
        +--> 'S' selection -> CALL STC837 (school detail)
        +--> 'F' selection -> CALL STC857 (teacher fee code)
```

---

## Section 6: Screen Specifications

### SCRN1 (green-screen title: 'Teaching Days Vs Deployment Hrs Enquiry')

| Row | Field | Mode |
|---|---|---|
| 3:5 | 'Teaching Month.:' + WYYMM (YYYYMM) | Input |
| 4:5 | 'Teacher Sch Base:' + WTCSTR (school base#) | Input |
| 4:35 | WTRNAM (school name, 30 chars) | Display |
| 5:5 | 'Teacher Course Base:' + WGBNUM | Input |
| 5:35 | WGBBSD (course base description) | Display |
| 6:5 | 'Course Code.:' + WGCSNM | Input |
| 6:35 | WGCDSC (course description) | Display |
| 7:2 | 'OR Teacher#.:' + WTCNUM | Input |
| 8-13 | Column headers (3 rows) | Label |
| 11+ | Subfile rows (3 per teacher) | Display |

### SCRN2 (SFL -- 3 rows per teacher)

Row 1 (potential hours -- pink): Teacher#, Name, Course Base Short Name, Mon-Tue-Wed-Thu-Fri-Sat-Sun hours, Total, LA count
Row 2 (deployable hours -- green): Teacher name cont., same day columns
Row 3 (actual hours with students -- white): same day columns

### SCRN3 (Command line)
- Cmd 01=Return; Cmd 02=Sch Base; Cmd 03=Course Base; Cmd 04=Course Code; Cmd 06=Toggle
- Sel: S=View Details by Sch, F=View Teacher Fee Code

---

## Section 7: Business Rules

| Rule | Summary |
|---|---|
| BR-001 | Teaching month required; must be valid YYYYMM |
| BR-002 | School base is primary filter; defaults from user profile |
| BR-003 | Course base filter narrows to teachers in that course base |
| BR-004 | Course code filter narrows to teachers for that course |
| BR-005 | Teacher filter shows only that teacher |
| BR-006 | Cmd 06 toggles fold/expand display |
| BR-007 | 'S' selection opens STC837 (school detail) |
| BR-008 | 'F' selection opens STC857 (fee code) |

*Full rules in STC836-Business-Rules-Wiki.md*

---

## Section 8: User Stories

| Story | Title | Priority |
|---|---|---|
| US-001 | View teaching day vs deployment hours for a school | P0 |
| US-002 | Filter by course base | P1 |
| US-003 | Filter by course code | P1 |
| US-004 | Filter by individual teacher | P1 |
| US-005 | Toggle expanded view | P1 |
| US-006 | Drill down to school detail | P1 |
| US-007 | Drill down to teacher fee code | P1 |

*Full user stories in STC836-User-Stories.md*

---

## Section 9: Data File Specifications

| File | Mode | Key |
|---|---|---|
| STC836FM | WORKSTN | -- |
| MENUCTL | Input | Record 1 |
| MENUPRF | Input | User profile ID |
| STCTDHL4 | Input LF | Month + type + teacher# |
| STCTDYL4 | Input LF | Month + teacher# |
| STCMST | Input | Teacher# |
| STCLAP | Input | LA leave lookup |
| SGMCCT L1 | Input LF | Course code |
| SGMBSE | Input | Course base# |
| TBLSTR | Input | School store# |
| TBLSTX | Input | Extended table values |

---

## Section 10: Validation Rules

| ID | Field | Condition | Error |
|---|---|---|---|
| V-001 | Teaching Month | Invalid format | Error shown (indicator-based) |
| V-002 | School Base | Not found | Error shown |
| V-003 | Course Base | Not found | Error shown |
| V-004 | Course Code | Not found | Error shown |

---

## Section 11: Database Analysis

**STCTDHL4** (Logical file over STCTDH): keyed by year/month + teacher type + teacher#. Provides deployable hour records per teacher per month. GETDP subroutine reads this file.

**STCTDYL4** (Logical file over STCTDY): provides teaching day hour records. GETTD subroutine reads this.

The module reads both files for each teacher and computes 3 display rows showing potential vs deployable vs actual hours by day of week.

Modification 12044 added TBLSTX for extended reference table data.
Modification 25103 added STC884 call to retrieve teacher pay type (Fixed=F, Commission=C) which is shown in the detail rows.

---

## Section 12: External Interfaces

| Programme | Purpose |
|---|---|
| SGM580 | Authorisation |
| STC837 | School detail drill-down ('S') |
| STC857 | Teacher fee code view ('F') |
| STC884 | Teacher pay type lookup (mod 25103) |
| SST508 | Teacher name retrieval |
| DATE10 / DAT507 | Date utilities |
| SGM525 / DAT506 | Date validation |

---

## Section 13: Security and Authorisation

SGM580 called with SCH domain, minimum level 1. CANCOD must be 'OK'.

---

## Section 14: Modification History

| Stamp | Description |
|---|---|
| 12044 | Added TBLSTX file for extended table values |
| 25103 | Added STC884 call to display teacher pay type (Fixed/Commission) |
| 24041x | DDS recompile (screen header update) |

---

## Section 15: Known Gaps

| Gap | Description |
|---|---|
| STC837, STC857 | Drill-down programmes assumed available; not in this source set |
| STCTDH/STCTDY physical bases | Physical files behind logical files not confirmed from source |

---

## Section 16: ERD Summary

*Full ERD in STC836-ERD.md*. 10 database files; multiple confirmed relationships.

---

## Section 17: Considerations for Modernisation

1. The 3-row per teacher subfile display could be an expandable row in a web grid.
2. Day-by-day comparison (Mon-Sun) is an excellent candidate for a heatmap chart.
3. The fold toggle (Cmd 06) maps to a show/hide details control in a modern UI.
4. Pay-type display (mod 25103) could be a colour-coded badge (Fixed = blue, Commission = orange).

---

## Section 18: Functional Dependency Matrix

| Function | STC836CL | STC836 | SGM580 | STC837 | STC857 | STC884 | SST508 | DATE10/DAT507 |
|---|---|---|---|---|---|---|---|---|
| Authorisation | X | | X | | | | | |
| Open module | X | X | | | | | | X |
| Load deployment list | | X | | | | X | X | |
| School base search | | X | | | | | | |
| Drill-down school | | X | | X | | | | |
| Drill-down fee code | | X | | | X | | | |

---

## Section 19: Appendix A -- Dependency Inventory

| Object | Type | Status |
|---|---|---|
| STC836CL | CL | Available (SCSRC) |
| STC836 | RPG | Available (SCSRC) |
| STC836FM | DSPF | Available (SCSRC) |
| STCTDHL4 | LF | Available (inferred) |
| STCTDYL4 | LF | Available (inferred) |
| STCMST | PF | Available (inferred) |
| STCLAP | PF | Available (inferred) |
| SGMCCT L1 | LF | Available (inferred) |
| SGMBSE | PF | Available (inferred) |
| TBLSTR | PF | Available (inferred) |
| TBLSTX | PF | Available (inferred) |
| MENUPRF | PF | Available (inferred) |
| MENUCTL | PF | Available (inferred) |
| SGM580 | RPG | Available (SCSRC) |
| STC837 | RPG | Available (inferred) |
| STC857 | RPG | Available (inferred) |
| STC884 | RPG | Available (inferred) |
| SST508 | RPG | Available (SCSRC) |
| DATE10 | RPG | Available (CTLSRC) |
| DAT507 | RPG | Available (CTLSRC) |
| SGM525 | RPG | Available (SCSRC) |
| DAT506 | RPG | Available (CTLSRC) |

---

## Section 20: Appendix B -- Source Summary

**STC836CL.CLP (29 lines):** Auth via SGM580; calls STC836 with school number parameter.

**STC836.RPG (~570 lines):** F-specs: 11 database files. Key subroutines: NEWOPT, LDSFLE, INTSFL, GETTD, GETDP, GETLA. Modification 12044 adds TBLSTX; mod 25103 adds STC884 pay-type call. Displays 3 rows per teacher using the subfile fold feature (SFLFOLD/CF06).

**STC836FM.DSPF (206 lines):** SCRN2 (SFL with SFLFOLD), SCRN1 (SFLCTL with 5 filter fields), SCRN3 (command keys). Screen size 24x80.

---

## Section 21: Appendix C -- Diagram Placeholders

### Figure 1 -- Process Flow

```mermaid
flowchart TD
    A[STC836CL - Auth SGM580] --> B{OK}
    B -->|No| Z[End]
    B -->|Yes| C[STC836 - Get user school default]
    C --> D[Get system date and month range]
    D --> E[Display SCRN1 search panel]
    E --> F{User input}
    F -->|Cmd01| Z
    F -->|Cmd02/03/04| G[Search popup]
    G --> E
    F -->|Cmd06| H[Toggle fold/expand]
    H --> E
    F -->|Re-submit| I[Validate month and filters]
    I -->|Error| E
    I -->|Valid| J[Load 3-row subfile per teacher]
    J --> K[Display results]
    K -->|Select S| L[School detail STC837]
    K -->|Select F| M[Teacher fee code STC857]
    L --> K
    M --> K
```

*Diagram placeholder: diagrams\fig1_process_flow.jpg*

### Figure 2 -- Component Diagram

```mermaid
graph LR
    STC836CL --> SGM580
    STC836CL --> STC836
    STC836 --> STCTDHL4[(Deployment Hours LF)]
    STC836 --> STCTDYL4[(Teaching Days LF)]
    STC836 --> STCMST[(Teacher Master)]
    STC836 --> SGMBSE[(Course Base)]
    STC836 --> SGMCCTL1[(Course Unit LF)]
    STC836 --> TBLSTR[(School Store)]
    STC836 --> MENUPRF[(User Profile)]
    STC836 --> STC837[School Detail]
    STC836 --> STC857[Fee Code View]
    STC836 --> STC884[Pay Type Lookup]
    STC836 --> SST508[Teacher Name]
    STC836 --> DATE10[System Date]
```

*Diagram placeholder: diagrams\fig2_component_graph.jpg*

### Figure 3 -- Call Hierarchy

```mermaid
graph TD
    STC836CL --> SGM580
    STC836CL --> STC836
    STC836 --> STC837
    STC836 --> STC857
    STC836 --> STC884
    STC836 --> SST508
    STC836 --> SGM525
    STC836 --> DAT506
    STC836 --> DATE10
    STC836 --> DAT507
```

*Diagram placeholder: diagrams\fig3_call_hierarchy.jpg*

### Figure 4 -- ERD

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ TEACHER_DEPLOYMENT_HOURS : "has deployment records"
    TEACHER_MASTER ||--o{ TEACHER_TEACHING_DAYS : "has teaching day records"
    SCHOOL_BASE ||--o{ TEACHER_DEPLOYMENT_HOURS : "referenced by"
    COURSE_BASE_MASTER ||--o{ TEACHER_DEPLOYMENT_HOURS : "filters"
    COURSE_UNIT_MASTER ||--o{ TEACHER_DEPLOYMENT_HOURS : "associated with"
```

*Diagram placeholder: diagrams\fig4_erd.jpg*

---

*End of STC836_Complete_Functional_Specification.md*
*Duration: S355 document set generated in approximately 5 minutes*
