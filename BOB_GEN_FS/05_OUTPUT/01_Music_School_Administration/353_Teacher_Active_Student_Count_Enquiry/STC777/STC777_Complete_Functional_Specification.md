# STC777 Complete Functional Specification
## Teacher Active Student Count Enquiry

> **Program:** STC777 / STC777CL | **CSV S No:** 353 | **Generated:** December 2026
> **AS/400 Files Downloaded:** None -- all source files were pre-staged in 01_SOURCE_FILE

---

## Section 1: Executive Summary

Teacher Active Student Count Enquiry (STC777) is a read-only green-screen module that shows the monthly active student counts for a specific teacher broken down by peak, non-peak, and Saturday/Sunday hours. The user specifies a teacher number and a month range (Month From / Month To). The system computes and displays a grand total and monthly average. A drill-down ('X') opens STC778 for student-level detail for a specific month. Access is controlled by SGM580 (school domain, minimum level 1).

**Source files analysed:** 3 (STC777CL.CLP, STC777.RPG, STC777FM.DSPF)
**Author:** Janice Tay, 7 July 2015
**Modification:** Line 22078 adds Saturday/Sunday active count field (WTESAC)

---

## Section 2: Module Identity

| Attribute | Value |
|---|---|
| Module Name | Teacher Active Student Count Enquiry |
| Primary Program | STC777 (RPG) |
| CL Controller | STC777CL |
| Display File | STC777FM |
| CSV S No | 353 |
| Written | 7 July 2015, Janice Tay |
| Source Library | BIBASSRC/SCSRC |

---

## Section 3: Source Programs Analyzed

| Program | Type | Lines | Status |
|---|---|---|---|
| STC777CL | CL | 29 | Pre-staged |
| STC777 | RPG | ~401 | Pre-staged |
| STC777FM | DSPF | 107 | Pre-staged |

**AS/400 Download:** None required. All source files pre-staged.

---

## Section 4: Program Architecture

```
STC777CL
  |-- RTVUSRPRF -> ASUSR
  |-- CALL SGM580 PARM('SCH' &ASUSR 1 &INNBR &USRLVL 'STC777' &CANCOD &STRNUM &SPELVL)
  |-- IF &CANCOD <> 'OK' THEN GOTO END
  |-- CALL STC777 PARM(&TCHR# &FLAG)

STC777
  |-- Open MENUCTL, get date via DATE10 + DAT507
  |-- Default Month From = current month - 5; Month To = current month
  |-- EXSR STRENM (compute default range)
  |-- EXSR NEWOPT (load subfile)
  |-- Input loop:
        Cmd01 = END
        Cmd02 = STC501 (teacher search)
        Validate teacher, month from, month to
        EXSR NEWOPT (reload on change)
        'X' selection -> CALL STC778
  |-- EXSR NEWOPT:
        CHAIN STCMST (get teacher name via SST508)
        KEY1 SETLL STCENR (by type+teacher+from-month)
        EXSR LDSFLE
  |-- EXSR LDSFLE:
        KEY2 READE STCENR (by type+teacher)
        Group by month (XTEYMN tracking)
        Accumulate peak, non-peak, Sat/Sun counts
        Write monthly total row to SCRN2
        Accumulate WGTTAC (grand total)
        Compute WAVGAC = WGTTAC / WMDIFF
```

---

## Section 5: Process Flow

```
START
  |
  +--> Authorisation check (SGM580)
  +--> Default month range (current month -5 to current month)
  +--> Display SCRN3 + SCRN1
  |
  +--> User Input
        |
        +--> Cmd01 = Return --> END
        +--> Cmd02 = STC501 (teacher search)
        |
        +--> Validate teacher# (STCMST CHAIN)
        +--> Validate Month From (format + range)
        +--> Validate Month To (format + range + <= current month)
        +--> Validate Month To >= Month From
        |
        +--> All valid --> NEWOPT --> LDSFLE
              |
              +--> KEY2 READE STCENR (teacher type=1, teacher#)
              +--> Group records by STEYMN (year/month)
              +--> Sum STEPAC (peak), STENAC (non-peak), STESAC (Sat/Sun)
              +--> When month changes: write SCRN2 row; reset totals
              +--> After EOF: write last month row if data exists
              +--> Compute WAVGAC = WGTTAC / WMDIFF
              |
              +--> Display subfile + header (grand total, average)
              |
              +--> 'X' selection --> CALL STC778 (student detail)
```

---

## Section 6: Screen Specifications

### SCRN1 (green-screen title: 'Teacher Active Student Count Enquiry')

| Row | Field | Mode |
|---|---|---|
| 4:3-20 | Teacher Number (5-digit) | Input |
| 4:26 | Teacher Name (40 chars) | Display |
| 6:3 | 'Month From:' | Label |
| 6:16 | Month From (YYYYMM) | Input |
| 6:23 | 'To' | Label |
| 6:26 | Month To (YYYYMM) | Input |
| 6:57 | 'No. Of Mths.:' | Label |
| 6:73 | Month count | Display |
| 7:57 | 'Average Count:' | Label |
| 7:73 | Average count (WAVGAC) | Display |
| 9:3 | Column headings | Label |
| 10+ | Subfile rows (SCRN2) | Display |

### SCRN2 (Subfile rows)

| Column | Content |
|---|---|
| 10:4 | Selection field ('X' to drill down) |
| 10:7 | Year/Month (YYYY/MM format) |
| 10:19 | Peak active count |
| 10:33 | Non-peak active count |
| 10:46 | Sat/Sun active count |
| 10:63 | Monthly total active count |

### SCRN3 (Command line)
- Row 21: Error message (60 chars, red)
- Row 23: Cmd 01 = Return; "Select with an 'X'"
- Row 24 (conditional): Cmd 02 = Search Teacher# (hidden when called by programme)

---

## Section 7: Business Rules

| Rule ID | Summary |
|---|---|
| BR-001 | Teacher number required |
| BR-002 | Teacher must exist in teacher master |
| BR-003 | Month From required; must be valid YYYYMM |
| BR-004 | Month To required; must be valid YYYYMM; cannot exceed current month |
| BR-005 | Month To >= Month From |
| BR-006 | 'X' selection calls STC778 (student detail) |

*Full rules in STC777-Business-Rules-Wiki.md*

---

## Section 8: User Stories

| Story | Title | Priority |
|---|---|---|
| US-001 | View teacher monthly active student counts | P0 |
| US-002 | Set a date range for the enquiry | P1 |
| US-003 | Drill down to student detail for a month | P1 |
| US-004 | Search for a teacher by number | P1 |

*Full user stories in STC777-User-Stories.md*

---

## Section 9: Data File Specifications

| File | Type | Mode | Key |
|---|---|---|---|
| STC777FM | DSPF | WORKSTN | -- |
| MENUCTL | PF | Input | Record 1 |
| STCENR | PF | Input | KEY1: type+teacher+month; KEY2: type+teacher |
| STCMST | PF | Input | Teacher number |

---

## Section 10: Validation Rules

| ID | Field | Condition | Error |
|---|---|---|---|
| V-001 | Teacher Number | Not in STCMST | "Please enter valid teacher number." |
| V-002 | Month From | Zero/blank | "Please enter valid month from." |
| V-003 | Month To | Zero/blank | "Please enter valid month to." |
| V-004 | Month To | > current system month | "Month to cannot be later than system month." |
| V-005 | Month From or Month To | Invalid YYYYMM format | "Year/Month must be in YYYYMM format." |
| V-006 | Month To | < Month From | "Month to must be later than or equal to month from." |

---

## Section 11: Database Analysis

| File | Access | Key Pattern |
|---|---|---|
| STCENR | SETLL + READE | KEY1: teacher type (='1') + teacher# + month from; KEY2: type + teacher# |
| STCMST | CHAIN | Teacher number |
| MENUCTL | CHAIN | Record 1 |

**Key observation:** STCENR stores monthly enrolment data with teacher type, teacher number, and year/month as composite key. The RPG groups records by year/month to produce monthly totals (LDSFLE subroutine). The grand total (WGTTAC) and average (WAVGAC) are computed in memory.

**Modification 22078** added the Saturday/Sunday active count field (WTESAC/STESAC) to the existing peak+non-peak accumulation logic.

---

## Section 12: External Interfaces

| Programme | Purpose | Parameters |
|---|---|---|
| SGM580 | Authorisation check | SCH domain, min level 1 |
| STC501 | Teacher search popup | In/Out: teacher# |
| STC778 | Monthly student detail drill-down | In: teacher#, month from, month to, year/month |
| SST508 | Retrieve formatted teacher name | Out: first/last/other/full name |
| SGM525 | Validate date format | In: DMY date; Out: error flag |
| DAT506 | Validate date range | In: DMY date; Out: error flag, error message |
| DATE10 | Current date with century | Out: SCDATE |
| DAT507 | Date format conversion | In: date, from/to formats |

---

## Section 13: Security and Authorisation

SGM580 is called with:
- Domain: 'SCH'
- User: &ASUSR (from RTVUSRPRF)
- Minimum level: 1

If CANCOD != 'OK', the programme exits without displaying anything.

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

| Stamp | Programmer | Description |
|---|---|---|
| 07 Jul 2015 | Janice Tay | Programme written |
| 22078 | Unknown | Added Saturday/Sunday active count (WTESAC/STESAC) |

---

## Section 16: Known Gaps and Assumptions

| Gap | Description |
|---|---|
| 88-month cap | Month difference is capped at 88 months; excess is silently reduced |
| STCENR physical structure | Column names (STEYMN, STEPAC, STENAC, STESAC, WTELID) inferred from RPG usage |

---

## Section 17: ERD Summary

*Full ERD in STC777-ERD.md*
- 3 database files; 1 confirmed relationship; 1 inferred

---

## Section 18: Considerations for Modernisation

1. The 88-month cap should be configurable and displayed to users when triggered.
2. Replace YYYYMM text input with a calendar month picker.
3. Implement STC778 drill-down as a navigation link.
4. Present peak/non-peak/Sat-Sun data as a stacked bar chart.

---

## Section 19: Functional Dependency Matrix

| Function | STC777CL | STC777 | SGM580 | STC501 | STC778 | SST508 | DATE10/DAT507 |
|---|---|---|---|---|---|---|---|
| Authorisation | X | | X | | | | |
| Open module | X | X | | | | | X |
| Load count list | | X | | | | X | |
| Teacher search | | X | | X | | | |
| Student detail | | X | | | X | | |

---

## Section 20: Appendix A -- Dependency Inventory

| Object | Type | Status |
|---|---|---|
| STC777CL | CL | Available (SCSRC) |
| STC777 | RPG | Available (SCSRC) |
| STC777FM | DSPF | Available (SCSRC) |
| STCENR | PF | Available (inferred) |
| STCMST | PF | Available (inferred) |
| MENUCTL | PF | Available (inferred) |
| SGM580 | RPG | Available (SCSRC) |
| STC501 | RPG | Available (SCSRC) |
| STC778 | RPG | Available (SCSRC) |
| SST508 | RPG | Available (SCSRC) |
| SGM525 | RPG | Available (SCSRC) |
| DAT506 | RPG | Available (CTLSRC) |
| DATE10 | RPG | Available (CTLSRC) |
| DAT507 | RPG | Available (CTLSRC) |

---

## Section 21: Appendix B -- Source Code Summary

**STC777CL.CLP (29 lines):** Retrieves user profile, calls SGM580 for authorisation, calls STC777 with teacher number and flag parameters.

**STC777.RPG (~401 lines):** F-specs: STC777FM (WORKSTN), MENUCTL, STCENR, STCMST. Entry parameters: teacher# (5,0), flag (1 char). Key subroutines: NEWOPT (init subfile), LDSFLE (load monthly rows grouped from STCENR), INTSF2 (reset accumulators), STRENM (default month range). Modification 22078 adds Saturday/Sunday count field.

**STC777FM.DSPF (107 lines):** SCRN2 (SFL), SCRN1 (SFLCTL with teacher input + month range + summary fields), SCRN3 (command keys). Screen size 24x80.

---

## Section 22: Appendix C -- Diagram Placeholders

### Figure 1 -- Process Flow

```mermaid
flowchart TD
    A[STC777CL - Auth check SGM580] --> B{Auth OK}
    B -->|No| Z[End]
    B -->|Yes| C[STC777 - Default month range]
    C --> D[Display SCRN1]
    D --> E{User Input}
    E -->|Cmd01| Z
    E -->|Cmd02| F[Teacher search STC501]
    F --> D
    E -->|Re-submit| G[Validate teacher + month range]
    G -->|Error| D
    G -->|Valid| H[Load monthly count subfile from STCENR]
    H --> I[Display results list]
    I -->|Select X| J[Student detail STC778]
    J --> I
```

*Diagram image placeholder: diagrams\fig1_process_flow.jpg*

### Figure 2 -- Component Diagram

```mermaid
graph LR
    STC777CL --> SGM580
    STC777CL --> STC777
    STC777 --> STCENR[(Teacher Enrolment<br>Summary)]
    STC777 --> STCMST[(Teacher Master)]
    STC777 --> STC501[Teacher Search]
    STC777 --> STC778[Student Detail]
    STC777 --> SST508[Teacher Name]
    STC777 --> DATE10[System Date]
    STC777 --> DAT507[Date Convert]
    STC777 --> SGM525[Date Validate]
    STC777 --> DAT506[Date Range Validate]
```

*Diagram image placeholder: diagrams\fig2_component_graph.jpg*

### Figure 3 -- Call Hierarchy

```mermaid
graph TD
    STC777CL --> SGM580
    STC777CL --> STC777
    STC777 --> STC501
    STC777 --> STC778
    STC777 --> SST508
    STC777 --> SGM525
    STC777 --> DAT506
    STC777 --> DATE10
    STC777 --> DAT507
```

*Diagram image placeholder: diagrams\fig3_call_hierarchy.jpg*

### Figure 4 -- ERD

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ TEACHER_ENROLMENT_SUMMARY : "has monthly counts for"
```

*Diagram image placeholder: diagrams\fig4_erd.jpg*

---

*End of STC777_Complete_Functional_Specification.md*
*Duration: S353 document set generated in approximately 5 minutes*
