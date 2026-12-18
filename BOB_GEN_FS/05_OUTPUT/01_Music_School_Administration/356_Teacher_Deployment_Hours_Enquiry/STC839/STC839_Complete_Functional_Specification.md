# STC839 Complete Functional Specification
## Teacher Deployable Hours Enquiry

> **Program:** STC839 / STC839CL | **CSV S No:** 356 | **Generated:** December 2026
> **AS/400 Files Downloaded:** None -- all source files were pre-staged in 01_SOURCE_FILE

---

## Section 1: Executive Summary

Teacher Deployable Hours Enquiry (STC839) displays individual deployable class schedule records for a specified teaching month. Each record shows teacher, course base, day, school/franchise location, peak/non-peak status, start/end times, and teaching hours. The screen can be called standalone (teacher# = 99999, view-only) or by another programme (e.g. STC836) which pre-sets a teacher number and allows 'X' selection to return the chosen record. Since modification 25103, the teacher pay type (Fixed/Commission) is shown in the header. Access requires school domain level 1 (SGM580).

**Source files analysed:** 3 (STC839CL.CLP, STC839.RPG, STC839FM.DSPF)
**Author:** Janice Tay, 17 August 2017.
**Modifications:** 170522 changed screen title/program ID; 220622 recompiled header text; 251023 added teacher pay type display.

---

## Section 2: Module Identity

| Attribute | Value |
|---|---|
| Module Name | Teacher Deployable Hours Enquiry |
| Primary Program | STC839 |
| CL Controller | STC839CL |
| Display File | STC839FM |
| CSV S No | 356 |
| Source Library | BIBASSRC/SCSRC |

---

## Section 3: Source Programs Analyzed

| Program | Type | Lines | Status |
|---|---|---|---|
| STC839CL | CL | 35 | Pre-staged |
| STC839 | RPG | ~380 | Pre-staged |
| STC839FM | DSPF | 111 | Pre-staged |

**AS/400 Download:** None required.

---

## Section 4: Program Architecture

```
STC839CL
  |-- Auth: SGM580 'SCH' level 1
  |-- CALL STC839 PARM(&TCHR# &MTH &DAY &FID &LID &STI)
      Parms: teacher# (5,0), month (6,0), day (1A), franchise ID (3,0), school# (3,0), start time (4,0)
      Default: teacher# = 99999 (standalone), all others zero/blank

STC839 (RPG)
  |-- Files: STC839FM, MENUCTL, MENUPRF, STCMST, SGMBSE, TBLSTR, SFCSTR, STCTDHL4
  |-- Entry: WTHTCH(5,0), WTHYMN(6,0), WTHDAY(1A), WTHFID(3,0), WTHLID(3,0), WTHSTI(4,0)
  |-- If WTHTCH=99999 (or 0 and WTHYMN=0): clear params; set IN61=off (view-only)
  |-- Else: set IN61=on (selectable); pre-load teacher, pay type
  |-- Mod 25103: CALL STC884 PARM(month, teacher#, pay-flag) -> WTXT (Fixed Pay / Commission Pay)
  |-- EXSR NEWOPT: init subfile, set KTDH4 key (month+type+teacher)
  |-- LDSFLE: READE STCTDHL4 by month
        |-- Apply filters: franchise ID, school#, teacher#
        |-- CHAIN STCMST (teacher name via SST508)
        |-- CHAIN SGMBSE (course base short name)
        |-- TBLF04 lookup (day code -> description)
        |-- CHAIN TBLSTR or SFCSTR (school/franchise short name)
        |-- WRITE SCRN2 row
  |-- 'X' selection (IN61=on): set return parms -> GOTO END
  |-- Cmd01=END; Cmd02=STC501 (teacher search)
```

---

## Section 5: Process Flow

```
START
  +--> Auth check (SGM580 SCH level 1)
  +--> Check teacher# parm: 99999 or 0+month=0 -> view-only mode
  +--> Else -> selectable mode; get teacher name + pay type (STC884)
  +--> Display SCRN3 + SCRN1
  |
  +--> Validate month (required, valid YYYYMM)
  +--> Optional teacher# validation (get name from STCMST via SST508)
  +--> EXSR NEWOPT -> EXSR LDSFLE
        |
        +--> READE STCTDHL4 by month (teacher type=1)
        +--> Apply franchise/school/teacher filters
        +--> For each record:
              +--> SST508 (teacher name)
              +--> SGMBSE CHAIN (course base short name)
              +--> TBLF04 (day code description)
              +--> TBLSTR or SFCSTR CHAIN (location short name)
              +--> WRITE SCRN2
        |
  +--> Display subfile
  +--> 'X' selection (selectable mode): load return parms -> END
  +--> Cmd01 -> END; Cmd02 -> STC501
```

---

## Section 6: Screen Specifications

### SCRN1 (green-screen title: 'Teacher Deployable Hrs Enquiry')

| Row | Field | Mode |
|---|---|---|
| 3:5 | 'Teaching Month.:' + WYYMM (YYYYMM) | Input |
| 3:35 | WTXT (Fixed Pay / Commission Pay -- mod 25103) | Display |
| 4:5 | 'Teacher Number.:' + WTCNUM | Input |
| 4:35 | WTCNAM (teacher name) | Display |
| 6-7 | Column headings | Label |
| 8+ | Subfile rows (SCRN2) | Display |

### SCRN2 (SFL)

| Column | Content |
|---|---|
| Selection | 'X' to return record (selectable mode only; underlined when IN61=1) |
| Teacher# | 5-digit teacher number |
| Name | 25-char teacher name |
| Course Base | 8-char course base short name |
| Day | 3-char day description |
| School/Franchise | 8-char school or franchise code |
| P/N/S | 1-char peak indicator |
| Start Time | HH:MM |
| End Time | HH:MM |
| Teaching Hours | 4-digit decimal |

### SCRN3 (Command line)
- Cmd 01 = Return; Cmd 02 = Search Teacher# (green)
- Row 7: 'X' header label (conditional on IN61=1)

---

## Section 7: Business Rules

| Rule | Summary |
|---|---|
| BR-001 | Teaching month required (zero/blank fails) |
| BR-002 | Month must be valid YYYYMM |
| BR-003 | Teacher filter narrows results to one teacher |
| BR-004 | 'X' selection returns record to calling programme (IN61=on mode only) |
| BR-005 | Pay type shown in header (mod 25103) |

*Full rules in STC839-Business-Rules-Wiki.md*

---

## Section 8: User Stories

| Story | Title | Priority |
|---|---|---|
| US-001 | View deployable class records for a month | P0 |
| US-002 | Filter by teacher number | P1 |
| US-003 | Select a record to return to calling screen | P1 |
| US-004 | Search for a teacher by number | P1 |

*Full user stories in STC839-User-Stories.md*

---

## Section 9: Data File Specifications

| File | Mode | Key |
|---|---|---|
| STC839FM | WORKSTN | -- |
| MENUCTL | Input | Record 1 |
| MENUPRF | Input | User profile |
| STCMST | Input | Teacher# |
| SGMBSE | Input | Course base# |
| TBLSTR | Input | School store# |
| SFCSTR | Input | Franchise + school# |
| STCTDHL4 | Input LF | Month (READE by WYYMM) |

---

## Section 10: Validation Rules

| ID | Field | Condition | Error |
|---|---|---|---|
| V-001 | Teaching Month | Zero/blank | "Please enter valid month." |
| V-002 | Teaching Month | Invalid YYYYMM | "Year/Month must be in YYYYMM format." |

---

## Section 11: Database Analysis

**STCTDHL4** (Logical file over STCTDH): provides deployable class schedule records. The main read loop uses READE with key WYYMM (year/month). Teacher type is set to '1'. Franchise and school filters are applied within the loop. Each record is enriched with teacher name (STCMST/SST508), course base (SGMBSE), day description (TBLF04/SZDAYC), and location (TBLSTR or SFCSTR).

**Dual access path for location:** When franchise ID is 0, the school is from TBLSTR (standard school). When franchise ID is non-zero, the school is from SFCSTR (franchise school).

**Mod 25103:** Added STC884 call to retrieve teacher pay type. TXT array: TXT,1='Fixed Pay ', TXT,2='Commission Pay'. WTXT displayed in header.

---

## Section 12: External Interfaces

| Programme | Purpose |
|---|---|
| SGM580 | Authorisation (SCH, level 1) |
| STC501 | Teacher search popup |
| STC884 | Teacher pay type lookup (mod 25103) |
| SST508 | Teacher name retrieval |
| TBLF04 | Day code description lookup (SZDAYC table) |
| DATE10 | System date |
| DAT507 | Date conversion |
| SGM525 | Date format validation |
| DAT506 | Date range validation |

---

## Section 13: Modification History

| Stamp | Description |
|---|---|
| 17 Aug 2017 | Programme written (Janice Tay) |
| 170522 | Changed screen title and programme ID display |
| 220622 | Recompiled screen header text |
| 251023 | Added teacher pay type display (STC884 call, TXT array) |

---

## Section 14: Known Gaps

| Gap | Description |
|---|---|
| STC884 availability | Assumed available; not in this source set |
| STCTDH physical base | STCTDHL4 is a logical file; physical file not confirmed |
| View-only mode | When called standalone (teacher#=99999), 'X' selection has no effect; screen gives no visual indication to the user |

---

## Section 15: ERD Summary

*Full ERD in STC839-ERD.md*. 7 database files; multiple confirmed relationships.

---

## Section 16: Considerations for Modernisation

1. The dual-mode (selectable/view-only) behaviour should be made explicit in a modern UI.
2. Day code lookup (TBLF04) could be pre-loaded as a reference dropdown.
3. Franchise/school dual-path logic is a candidate for consolidation in a unified location entity.

---

## Section 17: Appendix A -- Dependency Inventory

| Object | Type | Status |
|---|---|---|
| STC839CL | CL | Available (SCSRC) |
| STC839 | RPG | Available (SCSRC) |
| STC839FM | DSPF | Available (SCSRC) |
| STCTDHL4 | LF | Available (inferred) |
| STCMST | PF | Available (inferred) |
| SGMBSE | PF | Available (inferred) |
| TBLSTR | PF | Available (inferred) |
| SFCSTR | PF | Available (inferred) |
| MENUCTL | PF | Available (inferred) |
| MENUPRF | PF | Available (inferred) |
| SGM580 | RPG | Available (SCSRC) |
| STC501 | RPG | Available (SCSRC) |
| STC884 | RPG | Available (inferred) |
| SST508 | RPG | Available (SCSRC) |
| TBLF04 | RPG | Available (CTLSRC) |
| DATE10 | RPG | Available (CTLSRC) |
| DAT507 | RPG | Available (CTLSRC) |
| SGM525 | RPG | Available (SCSRC) |
| DAT506 | RPG | Available (CTLSRC) |

---

## Section 18: Appendix B -- Source Summary

**STC839CL.CLP (35 lines):** Auth via SGM580. Calls STC839 with 6 parameters: teacher# (default 99999), month (default 0), day, franchise ID, school#, start time.

**STC839.RPG (~380 lines):** Files: 7 database files. Entry: 6 parms. Key subroutines: NEWOPT, LDSFLE, INTSFL. Modification 25103 adds pay type display. IN61 controls selectable vs view-only mode.

**STC839FM.DSPF (111 lines):** SCRN2 (SFL with conditional selection field), SCRN1 (SFLCTL), SCRN3 (command keys). Screen size 24x80.

---

## Section 19: Appendix C -- Diagram Placeholders

### Figure 1 -- Process Flow

```mermaid
flowchart TD
    A[STC839CL - Auth SGM580] --> B{OK}
    B -->|No| Z[End]
    B -->|Yes| C{Teacher parm = 99999}
    C -->|Yes| D[View-only mode]
    C -->|No| E[Selectable mode - get teacher name + pay type]
    D --> F[Display SCRN1]
    E --> F
    F --> G{User input}
    G -->|Cmd01| Z
    G -->|Cmd02| H[Teacher search STC501]
    H --> F
    G -->|Re-submit| I[Validate month]
    I -->|Error| F
    I -->|Valid| J[Load subfile from STCTDHL4]
    J --> K[Display results]
    K -->|Select X - selectable mode| L[Return record to caller]
    L --> Z
```

*Diagram placeholder: diagrams\fig1_process_flow.jpg*

### Figure 2 -- Component Diagram

```mermaid
graph LR
    STC839CL --> SGM580
    STC839CL --> STC839
    STC839 --> STCTDHL4[(Deployment Hours LF)]
    STC839 --> STCMST[(Teacher Master)]
    STC839 --> SGMBSE[(Course Base)]
    STC839 --> TBLSTR[(School Store)]
    STC839 --> SFCSTR[(Franchise School)]
    STC839 --> STC501[Teacher Search]
    STC839 --> STC884[Pay Type Lookup]
    STC839 --> SST508[Teacher Name]
    STC839 --> TBLF04[Day Code Lookup]
    STC839 --> DATE10[System Date]
```

*Diagram placeholder: diagrams\fig2_component_graph.jpg*

### Figure 3 -- Call Hierarchy

```mermaid
graph TD
    STC839CL --> SGM580
    STC839CL --> STC839
    STC839 --> STC501
    STC839 --> STC884
    STC839 --> SST508
    STC839 --> TBLF04
    STC839 --> SGM525
    STC839 --> DAT506
    STC839 --> DATE10
    STC839 --> DAT507
```

*Diagram placeholder: diagrams\fig3_call_hierarchy.jpg*

### Figure 4 -- ERD

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ TEACHER_DEPLOYMENT_HOURS : "has deployable class records"
    SCHOOL_STORE ||--o{ TEACHER_DEPLOYMENT_HOURS : "identified by school"
    FRANCHISE_SCHOOL ||--o{ TEACHER_DEPLOYMENT_HOURS : "or franchise school"
    COURSE_BASE_MASTER ||--o{ TEACHER_DEPLOYMENT_HOURS : "course base"
```

*Diagram placeholder: diagrams\fig4_erd.jpg*

---

*End of STC839_Complete_Functional_Specification.md*
*Duration: S356 document set generated in approximately 5 minutes*
