# STC567 Complete Functional Specification
## Teacher Teaching Hours Enquiry

> **Program:** STC567 / STC567CL | **CSV S No:** 354 | **Generated:** December 2026
> **AS/400 Files Downloaded:** None -- all source files were pre-staged in 01_SOURCE_FILE

---

## Section 1: Executive Summary

Teacher Teaching Hours Enquiry (STC567) is a read-only green-screen module that shows the monthly teaching hours for a specific teacher, broken down by peak, non-peak, and Saturday/Sunday hours. The user specifies a teacher number and a month range. Cumulative totals and a monthly average are displayed. A drill-down ('X') opens STC568 for monthly teaching detail. Licensee hours are separately identified in the header with an asterisk remark in subfile rows. Access requires school domain level 1 (SGM580).

**Source files analysed:** 3 (STC567CL.CLP, STC567.RPG, STC567FM.DSPF)
**Author:** Janice Tay. Last DDS compile: 11 June 2024 (STC567FM).

---

## Section 2: Module Identity

| Attribute | Value |
|---|---|
| Module Name | Teacher Teaching Hours Enquiry |
| Primary Program | STC567 |
| CL Controller | STC567CL |
| Display File | STC567FM |
| CSV S No | 354 |
| Source Library | BIBASSRC/SCSRC |

---

## Section 3: Source Programs Analyzed

| Program | Type | Lines | Status |
|---|---|---|---|
| STC567CL | CL | 35 | Pre-staged |
| STC567 | RPG | ~600+ | Pre-staged |
| STC567FM | DSPF | 128 | Pre-staged |

**AS/400 Download:** None required.

---

## Section 4: Program Architecture

```
STC567CL
  |-- RTVUSRPRF -> ASUSR
  |-- CALL SGM580 PARM('SCH' &ASUSR 1 ... 'STC567' &CANCOD ...)
  |-- IF &CANCOD <> 'OK' THEN GOTO END
  |-- CALL STC567 PARM(&TCHR# &FLAG &FRYM &TOYM)

STC567 (RPG)
  |-- Files: STC567FM (WORKSTN), MENUCTL, STCHRS, STCMST, STCLAP, SFLTHR L1, TBLFLDL1(*)
  |-- Entry: teacher# (5,0), flag (1 char), from-month (6,0), to-month (6,0)
  |-- EXSR STRENM: default month range
  |-- EXSR NEWOPT: init subfile, get teacher name
  |-- Main loop: validate inputs -> EXSR LDSFLE
  |-- LDSFLE: group STCHRS records by year/month, accumulate hours
  |-- LAHR: get licensee hours from STCLAP/SFLTHR L1
  |-- 'X' selection -> CALL STC568 (Cmd X - teaching detail)
```

**Modification stamps observed:**
- 21084: Added XFRYM/XTOYM parameters (from-month / to-month passed from CL)
- 24061x: Last DDS recompile (STC567FM header update)

---

## Section 5: Process Flow

```
START
  +--> Auth check (SGM580 SCH level 1)
  +--> Default month range (STRENM)
  +--> Display SCRN3 + SCRN1
  |
  +--> Input loop
        +--> Cmd01 -> END
        +--> Cmd02 -> STC501 (teacher search)
        +--> Validate teacher, month from, month to
        +--> All valid -> NEWOPT -> LDSFLE
              |
              +--> READE STCHRS by teacher
              +--> Group by STEYMN (year/month)
              +--> Sum STCHRS peak/non-peak/Sat-Sun per month
              +--> Accumulate totals (WGTOTH)
              +--> Write SCRN2 row; compute average (WAVGH)
              +--> LAHR: get LA peak/non-peak from STCLAP/SFLTHR
        |
        +--> Display subfile
        +--> 'X' selection -> CALL STC568 PARM(teacher, month-from, month-to, year/month, remark)
```

---

## Section 6: Screen Specifications

### SCRN1 (green-screen title: 'Teacher Teaching Hours Enquiry')

| Row | Field | Mode |
|---|---|---|
| 4:3 | Teacher Number (5-digit) | Input |
| 4:26 | Teacher Name (40 chars) | Display |
| 5:34 | 'Total Hours.:' + WGTOTH | Display |
| 5:34 | 'LA Peak Hr....:' + WTLPKH | Display |
| 6:3 | 'Month From:' + Month From input | Input |
| 6:23-30 | 'To' + Month To input | Input |
| 6:57 | 'No. Of Mths.:' + count | Display |
| 7:57 | 'Average Hour:' + WAVGH | Display |
| 9:3 | Column headings (Yr/Mth, Peak, Non-Peak, Sat/Sun, Total, Rmk) | Label |
| 10+ | Subfile rows (SCRN2) | Display |

### SCRN2 (Subfile rows)

| Column | Content |
|---|---|
| Selection | 'X' to drill down to STC568 |
| Year/Month | YYYY/MM format |
| Peak Hours | 5-digit decimal |
| Non-Peak Hours | 5-digit decimal |
| Sat/Sun Hours | 5-digit decimal |
| Total Hours | 7-digit decimal |
| Remark | '*' if licensee hours included |

### SCRN3 (Command line)
- Cmd 01 = Return; Cmd 02 = Search Teacher# (conditional on flag)
- "Select with an 'X'" instruction
- "* = LicenseeHours" note

---

## Section 7: Business Rules

| Rule | Summary |
|---|---|
| BR-001 | Teacher number required; must exist in STCMST |
| BR-002 | Month From required; valid YYYYMM format |
| BR-003 | Month To required; valid YYYYMM; <= current month |
| BR-004 | Month To >= Month From |
| BR-005 | 'X' selection calls STC568 |
| BR-006 | Rows with licensee hours are marked with '*' |

*Full rules in STC567-Business-Rules-Wiki.md*

---

## Section 8: User Stories

| Story | Title | Priority |
|---|---|---|
| US-001 | View teacher monthly teaching hours | P0 |
| US-002 | Set a date range | P1 |
| US-003 | Drill down to monthly detail | P1 |
| US-004 | Search for a teacher | P1 |

*Full user stories in STC567-User-Stories.md*

---

## Section 9: Data File Specifications

| File | Mode | Key |
|---|---|---|
| STC567FM | WORKSTN | -- |
| MENUCTL | Input | Record 1 |
| STCHRS | Input | teacher# + year/month |
| STCMST | Input | Teacher number |
| STCLAP | Input | Licensee leave lookup |
| SFLTHR L1 | Input | Licensee teaching hours LF |
| TBLFLDL1 | Input | Table name (unused in main flow per source) |

---

## Section 10: Validation Rules

| ID | Field | Condition | Error |
|---|---|---|---|
| V-001 | Teacher Number | Not in STCMST | "Please enter valid teacher number." |
| V-002 | Month From | Zero/blank | "Please enter valid month from." |
| V-003 | Month To | Zero/blank | "Please enter valid month to." |
| V-004 | Month To | > current month | "Month to cannot be later than system month." |
| V-005 | Month | Invalid format | "Year/Month must be in YYYYMM format." |
| V-006 | Month To | < Month From | "Month to must be later than or equal to month from." |

---

## Section 11: Database Analysis

| File | Access Pattern | Purpose |
|---|---|---|
| STCHRS | READE by teacher+from-month | Monthly teaching hour records per teacher |
| STCMST | CHAIN by teacher# | Teacher name lookup |
| STCLAP | CHAIN | Leave application for LA hours |
| SFLTHR L1 | READE | Licensee teaching hour records (logical file) |

STCHRS is grouped by year/month in LDSFLE subroutine to produce monthly totals. The LAHR subroutine separately queries STCLAP and SFLTHR L1 for licensee-specific hours shown in the header.

---

## Section 12: External Interfaces

| Programme | Purpose |
|---|---|
| SGM580 | Authorisation (SCH, level 1) |
| STC501 | Teacher search popup |
| STC568 | Teaching hour detail drill-down |
| SST508 | Teacher name retrieval |
| SGM525 | Date format validation |
| DAT506 | Date range validation |
| DATE10 | System date |
| DAT507 | Date conversion |

---

## Section 13: Security and Authorisation

SGM580 called with SCH domain, minimum level 1. CANCOD must be 'OK' to proceed.

---

## Section 14: Error Handling

| Indicator | Error | Message |
|---|---|---|
| *IN21 | Teacher not found | ERR,1 |
| *IN22 | Month From invalid | ERR,2 / ERR,5 |
| *IN23 | Month To invalid | ERR,3 / ERR,6 |
| *IN22+23 | Month To < Month From | ERR,4 |

---

## Section 15: Modification History

| Stamp | Description |
|---|---|
| 21084 | Added XFRYM/XTOYM parameters (CL passes month range to RPG) |
| 24061x | DDS recompile -- screen header text updated |

---

## Section 16: Known Gaps

| Gap | Description |
|---|---|
| SFLTHR physical base | SFLTHR L1 is a logical file; physical base not confirmed from source |
| Licensee hours per month | '*' remark shown but LA hours not broken out per month row |

---

## Section 17: ERD Summary

*Full ERD in STC567-ERD.md*. 4 database files; 2 confirmed relationships.

---

## Section 18: Considerations for Modernisation

1. Configure the month-range cap (88 months) rather than hard-coding.
2. Integrate LA hours into the monthly breakdown for transparency.
3. Present peak/non-peak/Sat-Sun/LA as a stacked bar chart.

---

## Section 19: Functional Dependency Matrix

| Function | STC567CL | STC567 | SGM580 | STC501 | STC568 | SST508 | DATE10/DAT507 |
|---|---|---|---|---|---|---|---|
| Authorisation | X | | X | | | | |
| Open module | X | X | | | | | X |
| Load hours list | | X | | | | X | |
| Teacher search | | X | | X | | | |
| Teaching detail | | X | | | X | | |

---

## Section 20: Appendix A -- Dependency Inventory

| Object | Type | Status |
|---|---|---|
| STC567CL | CL | Available (SCSRC) |
| STC567 | RPG | Available (SCSRC) |
| STC567FM | DSPF | Available (SCSRC) |
| STCHRS | PF | Available (inferred) |
| STCMST | PF | Available (inferred) |
| STCLAP | PF | Available (inferred) |
| SFLTHR L1 | LF | Available (inferred) |
| MENUCTL | PF | Available (inferred) |
| SGM580 | RPG | Available (SCSRC) |
| STC501 | RPG | Available (SCSRC) |
| STC568 | RPG | Available (SCSRC) |
| SST508 | RPG | Available (SCSRC) |
| SGM525 | RPG | Available (SCSRC) |
| DAT506 | RPG | Available (CTLSRC) |
| DATE10 | RPG | Available (CTLSRC) |
| DAT507 | RPG | Available (CTLSRC) |

---

## Section 21: Appendix B -- Source Summary

**STC567CL.CLP (35 lines):** Auth via SGM580; calls STC567 with teacher#, flag, from-month, to-month.

**STC567.RPG (~600 lines):** Files: STCHRS, STCMST, STCLAP, SFLTHR L1. Key subroutines: NEWOPT, LDSFLE, INTSF2, STRENM (default range), LAHR (LA hours). Modification 21084 added month-range parameters. Last DDS recompile June 2024.

**STC567FM.DSPF (128 lines):** SCRN2 (SFL), SCRN1 (SFLCTL), SCRN3 (command line). Screen size 24x80.

---

## Section 22: Appendix C -- Diagram Placeholders

### Figure 1 -- Process Flow

```mermaid
flowchart TD
    A[STC567CL - Auth SGM580] --> B{OK}
    B -->|No| Z[End]
    B -->|Yes| C[STC567 - Default month range]
    C --> D[Display SCRN1]
    D --> E{User input}
    E -->|Cmd01| Z
    E -->|Cmd02| F[Teacher search STC501]
    F --> D
    E -->|Re-submit| G[Validate teacher + months]
    G -->|Error| D
    G -->|Valid| H[Load monthly hours from STCHRS]
    H --> I[Get LA hours LAHR]
    I --> J[Display results]
    J -->|Select X| K[Teaching detail STC568]
    K --> J
```

*Diagram placeholder: diagrams\fig1_process_flow.jpg*

### Figure 2 -- Component Diagram

```mermaid
graph LR
    STC567CL --> SGM580
    STC567CL --> STC567
    STC567 --> STCHRS[(Teacher Hours)]
    STC567 --> STCMST[(Teacher Master)]
    STC567 --> STCLAP[(Leave Application)]
    STC567 --> SFTHR[(Licensee Hours LF)]
    STC567 --> STC501[Teacher Search]
    STC567 --> STC568[Teaching Detail]
    STC567 --> SST508[Teacher Name]
    STC567 --> DATE10[System Date]
    STC567 --> DAT507[Date Convert]
```

*Diagram placeholder: diagrams\fig2_component_graph.jpg*

### Figure 3 -- Call Hierarchy

```mermaid
graph TD
    STC567CL --> SGM580
    STC567CL --> STC567
    STC567 --> STC501
    STC567 --> STC568
    STC567 --> SST508
    STC567 --> SGM525
    STC567 --> DAT506
    STC567 --> DATE10
    STC567 --> DAT507
```

*Diagram placeholder: diagrams\fig3_call_hierarchy.jpg*

### Figure 4 -- ERD

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ TEACHER_HOURS : "has teaching hours for"
    TEACHER_MASTER ||--o{ TEACHER_LEAVE_APPLICATION : "has licensee leave for"
```

*Diagram placeholder: diagrams\fig4_erd.jpg*

---

*End of STC567_Complete_Functional_Specification.md*
*Duration: S354 document set generated in approximately 4 minutes*
