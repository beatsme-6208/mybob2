# SFC576 Complete Functional Specification
## Franchise Teacher Class Enquiry

> **Document Type:** Complete Functional Specification
> **Program:** SFC576 / SFC576CL
> **Menu Text:** Franchise Teacher Class Enquiry
> **CSV S No:** 352
> **Source Library:** BIBASSRC/SCSRC
> **Generated:** December 2026
> **AS/400 Files Downloaded:** None -- all source files were pre-staged in 01_SOURCE_FILE

---

## Table of Contents

1. Executive Summary
2. Module Identity and Context
3. Source Programs Analyzed
4. Program Architecture
5. Process Flow
6. Screen Specifications
7. Business Rules (embedded from Business View Wiki)
8. User Stories (embedded from Business View)
9. Data File Specifications
10. Validation Rules
11. Database Analysis
12. External Interfaces
13. Security and Authorisation
14. Error Handling
15. Modification History
16. Known Gaps and Assumptions
17. ERD Summary
18. Considerations for Modernisation
19. Functional Dependency Matrix
20. Appendix A -- Dependency Inventory
21. Appendix B -- Source Code Summary
22. Appendix C -- Diagram Placeholders

---

## Section 1: Executive Summary

The Franchise Teacher Class Enquiry (SFC576) is a read-only green-screen enquiry module for the Yamaha Music (Asia) AS/400 School Administration System. It allows school administration users to browse and filter the classes taught by a franchisee teacher across franchise school locations. Users can filter by franchise, school, course unit, teaching month, day of week, and class status. Two drill-down actions are available: view class details (SFC573) or view enrolled students (SFC574). No data is written, updated, or deleted by this module.

**Source files analysed:** 3 (SFC576CL.CLP, SFC576.RPG, SFC576FM.DSPF)
**Total source lines:** approximately 457 lines
**Author:** Janice Tay, January 2003

---

## Section 2: Module Identity and Context

| Attribute | Value |
|---|---|
| Module Name | Franchise Teacher Class Enquiry |
| Primary Program | SFC576 (RPG) |
| CL Controller | SFC576CL |
| Display File | SFC576FM |
| CSV S No | 352 |
| Called from | School Administration menu |
| Written | 14 January 2003, Janice Tay |
| Last Modified | 14 January 2003 (SFC576FM timestamp) |
| Source Library | BIBASSRC/SCSRC |
| Output Folder | 05_OUTPUT\01_Music_School_Administration\352_Franchise_Teacher_Class_Enquiry\SFC576\ |

---

## Section 3: Source Programs Analyzed

| Program | Type | Lines | Source File |
|---|---|---|---|
| SFC576CL | CL Controller | 11 | BIBASSRC/SCSRC (pre-staged) |
| SFC576 | RPG IV Fixed-Format | ~447 | BIBASSRC/SCSRC (pre-staged) |
| SFC576FM | DDS Display File | 147 | BIBASSRC/SCSRC (pre-staged) |

**AS/400 Download:** No files were downloaded for this document. All source files were already staged in `01_SOURCE_FILE\SFC576_Franchise_Teacher_Class_Enquiry\`.

---

## Section 4: Program Architecture

```
SFC576CL  (CL Controller)
  |-- No authorisation check (no SGM580 call)
  |-- CALL SFC576 PARM(&TCHR# &FLAG)
        |-- Opens MENUCTL for system date and centre code
        |-- Calls DATE10, DAT507 for date formatting
        |-- Reads SFCMST to default franchise ID
        |-- Reads TBLFLDL1 to default class status
        |-- Calls TBLF03/TBLF04 for '?' reference table lookups
        |-- Calls STC501 (teacher search popup, Cmd 02)
        |-- Calls SGM551 (course unit search popup, Cmd 03)
        |-- Calls SFC563 (school search popup, Cmd 04)
        |-- Calls SST508 (get formatted teacher name)
        |-- Loads subfile SCRN2 from SFCCLJL1 / SFCCLS
        |-- On 'L': CALL SFC573 (class detail)
        |-- On 'S': CALL SFC574 (class students)
```

**Entry parameters:**
- &TCHR# (5,0 decimal) -- Teacher number; defaults to 0 when called from menu
- &FLAG (1 char) -- 'I' when called by another programme (e.g. STC565); blank when called from CL

---

## Section 5: Process Flow

```
START
  |
  +--> Default franchise ID from SFCMST (first franchise with royalty flag)
  +--> Open MENUCTL, get system date via DATE10 + DAT507
  +--> Default class status from TBLFLDL1 (SCLSTS table)
  |
  +--> Display SCRN3 (command line) + SCRN1 (search criteria)
  |
  +--> User Input
        |
        +--> Cmd 01 = Return --> END
        +--> Cmd 02 = Teacher search --> CALL STC501 --> refresh SCRN1
        +--> Cmd 03 = Course unit search --> CALL SGM551 --> refresh SCRN1
        +--> Cmd 04 = School search --> CALL SFC563 --> refresh SCRN1
        |
        +--> Validate all filters
              |
              +--> Teacher# not found   --> ERR,1 (IN21) --> re-display
              +--> Course unit invalid  --> ERR,2 (IN22) --> re-display
              +--> Day code invalid     --> ERR,3 (IN23) --> re-display
              +--> Status code invalid  --> ERR,4 (IN27) --> re-display
              +--> Franchise ID blank   --> ERR,5 (IN24) --> re-display
              +--> Franchise invalid    --> ERR,6 (IN24) --> re-display
              +--> School invalid       --> ERR,9 (IN25) --> re-display
              +--> Month invalid        --> ERR,8 (IN26) --> re-display
              |
              +--> All valid --> EXSR NEWOPT
                    |
                    +--> Clear subfile, SETLL SFCCLJL1 by teacher+franchise key
                    +--> EXSR LDSFLE
                          |
                          +--> READE SFCCLJL1 (by KEYTCH: teacher + franchise ID)
                          +--> For each record:
                                +--> Filter by school, month, day, class status (via SFCCLS)
                                +--> Convert date via DAT507
                                +--> WRITE SCRN2 (subfile row)
                          +--> Loop until page full (SCRNSZ=10) or EOF
                    |
                    +--> Display SCRN1 (control) with SCRN2 (subfile)
                    |
                    +--> Roll Up (Cmd 03) --> EXSR LDSFLE (next page)
                    +--> User selects row:
                          +--> 'L' --> CALL SFC573 (class detail)
                          +--> 'S' --> CALL SFC574 (class students)
```

---

## Section 6: Screen Specifications

### Screen SCRN1 (Subfile Control) -- green-screen title: 'Teacher Franchisee Class Enquiry'

| Row | Col | Field / Literal | Mode |
|---|---|---|---|
| 1 | 3 | 'SFC576' (programme ID) | Display |
| 1 | 20 | Centre Code (from MENUCTL) | Display |
| 1 | 65-78 | Date (SCDATE) | Display |
| 2 | 20 | 'Teacher Franchisee Class Enquiry' | Display |
| 4 | 3 | 'Teacher Number.:' | Label |
| 4 | 20 | Teacher Number (input) | Input |
| 4 | 28 | Teacher Name (40 chars) | Display |
| 6 | 3 | 'Id/Sch/Course Unit/Month/Day:' | Label |
| 6 | 33 | Franchise Id (input, 3 digits) | Input |
| 6 | 39 | School Number (input, 3 digits) | Input |
| 6 | 45 | Course Unit (input, 8 chars) | Input |
| 6 | 56 | Teaching Month (YYYYMM, input) | Input |
| 6 | 65 | Day Code (1 char, input) | Input |
| 7 | 3 | 'Sel rec base on class size:' | Label |
| 7 | 31 | Class Status (1 char, input) | Input |
| 10 | 3 | Column headings for subfile | Display |
| 11 | 3-79 | Subfile rows (SCRN2) | Display |

### Screen SCRN2 (Subfile Rows) -- loaded from SFCCLJL1/SFCCLS

| Column | Content |
|---|---|
| Selection | 1-char entry field ('L' = class detail, 'S' = students) |
| School Number | 3-digit school number |
| Class ID | 10-char class identifier |
| Course Unit | 12-char course unit short name |
| Start Date | DD/MM/YYYY formatted |
| Month | YYYYMM format |
| Day | Day code |
| Start Time | HH:MM |
| End Time | HH:MM |
| Class Size | 3-digit count |

### Screen SCRN3 (Command Line)

| Row | Content |
|---|---|
| 21 | Error message (60 chars, red) |
| 22 | System control line from MENUCTL |
| 23 | Cmd 01 = Return |
| 23 (conditional) | Cmd 02 = Search Teacher# (hidden when called by programme) |
| 23 | 'L' = Class Detail |
| 24 | Cmd 03 = Course Unit / Cmd 04 = School |
| 24 | 'S' = Class Students |

---

## Section 7: Business Rules

*The full business rules are documented in the Business View Wiki (SFC576-Business-Rules-Wiki.md). Key rules are summarised here for reference.*

| Rule ID | Rule Summary |
|---|---|
| BR-001 | Teacher number is required to load the class list |
| BR-002 | Teacher must exist in the teacher master |
| BR-003 | Franchise and school identifiers validated separately |
| BR-004 | Course unit short name validated against course master |
| BR-005 | Teaching month must be valid calendar month (YYYYMM) |
| BR-006 | Day-of-week code validated against SZDAYC reference table |
| BR-007 | Class status: Active / Inactive / blank (all) |
| BR-008 | 'L' selection calls class detail programme (SFC573) |
| BR-009 | 'S' selection calls class students programme (SFC574) |

---

## Section 8: User Stories

*The full user stories are documented in SFC576-User-Stories.md. The story list is reproduced below.*

| Story | Title | Priority |
|---|---|---|
| US-001 | Open the Franchise Teacher Class Enquiry | P0 |
| US-002 | Filter the class list by franchise and school location | P1 |
| US-003 | Filter the class list by course unit | P1 |
| US-004 | Filter the class list by teaching month | P1 |
| US-005 | Filter the class list by day of week | P1 |
| US-006 | Filter the class list by class status | P1 |
| US-007 | View class details | P1 |
| US-008 | View students enrolled in a class | P1 |
| US-009 | Search for a teacher by number | P1 |

---

## Section 9: Data File Specifications

| File | Type | Mode | Key | Purpose |
|---|---|---|---|---|
| SFC576FM | DSPF | WORKSTN | -- | Green-screen display |
| MENUCTL | PF | Input | Record 1 | System date, centre code |
| SFCMST | PF | Input | SFCMST key | Franchise master (for default franchise ID) |
| SFCCLS | PF | Input | Composite | Class definition (for class size/status check) |
| SFCCLJL1 | LF | Input | Teacher + Franchise + Class | Franchise class schedule (logical file) |
| SGMCCUL1 | LF | Input | Course unit short name | Course unit master (logical file) |
| STCMST | PF | Input | Teacher number | Teacher master |
| SFCSTR | PF | Input | Franchise + School | Franchise school location |
| TBLFLDL1 | LF | Input | Table name | Reference table default values |

---

## Section 10: Validation Rules

| Rule ID | Field | Condition | Error Shown |
|---|---|---|---|
| V-001 | Teacher Number | Not found in STCMST | "Please enter valid teacher number." |
| V-002 | Course Unit | Not found in SGMCCUL1 | "Please eneter a valid course unit" |
| V-003 | Day Code | Not found in TBLF04 (SZDAYC) | "Please eneter a valid day code" |
| V-004 | Class Status | Not found in TBLF04 (SCLSTS) | "Please eneter a valid class status or blank." |
| V-005 | Franchise ID | Zero/blank | "Please enter franchisee id." |
| V-006 | Franchise ID | Not found in SFCSTR | "Please eneter a valid franchisee id." |
| V-007 | School Number | Franchise+School not found in SFCSTR | "Please eneter a valid school number." |
| V-008 | Teaching Month | Month portion out of range 01-12 | "Please eneter a valid month." |

---

## Section 11: Database Analysis

**Files accessed by SFC576:**

| File | Physical/Logical | Access Type | Key Used |
|---|---|---|---|
| SFCCLJL1 | LF (over SFCCLJ) | SETLL + READE | KEYTCH: teacher# + franchise ID |
| SFCCLS | PF | CHAIN | KEYCLS: franchise ID + school# + class ID |
| SFCMST | PF | SETLL + READ | Sequential scan for royalty flag |
| SFCSTR | PF | CHAIN | SFCSTR key; also KEYSTR (franchise + school) |
| SGMCCUL1 | LF (over SGMCCU) | CHAIN | Course unit short name |
| STCMST | PF | CHAIN | Teacher number |
| TBLFLDL1 | LF | CHAIN | Table name (TBLNAM) |
| MENUCTL | PF | CHAIN | Record 1 |

**Key relationships observed:**
- SFCCLJL1 is keyed by teacher number + franchise ID, enabling efficient teacher-based class lookup.
- SFCCLS is chained with the composite key (franchise + school + class) to retrieve class size for status filtering.
- SFCSTR is chained twice: once with franchise ID alone (validate franchisee), and once with franchise + school (validate school).

---

## Section 12: External Interfaces

| Programme/File | Type | Purpose | Parameters |
|---|---|---|---|
| STC501 | Called RPG | Teacher search popup | In: teacher#; Out: selected teacher# |
| SGM551 | Called RPG | Course unit search popup | In/Out: course unit short name, course unit number |
| SFC563 | Called RPG | Franchise school search popup | In/Out: franchise ID, school number |
| SFC573 | Called RPG | Class detail drill-down ('L') | Franchise ID, school#, class ID |
| SFC574 | Called RPG | Class students drill-down ('S') | Franchise ID, school#, class ID |
| SST508 | Called RPG | Retrieve formatted teacher name | Out: first name, last name, other name, full name |
| TBLF03 | Called RPG | Get first value from reference table | In/Out: table name, table value |
| TBLF04 | Called RPG | Validate value in reference table | In: table name, value; Out: description, Y/N flag |
| DATE10 | Called RPG | Get current date with century (DDMMYYYY) | Out: SCDATE (8 digits) |
| DAT507 | Called RPG | Date format conversion | In: date, from-format, to-format; Out: converted date |

---

## Section 13: Security and Authorisation

**CL Controller (SFC576CL):** No authorisation check is performed. SFC576CL does not call SGM580. Access is controlled by menu security only.

**Risk:** Any user who can access this menu option can run the enquiry. This differs from other STC modules (e.g. STC777CL, STC567CL) which call SGM580 with 'SCH' domain and minimum level 1.

---

## Section 14: Error Handling

| Indicator | Error | Message |
|---|---|---|
| *IN21 | Teacher not found | "Please enter valid teacher number." (ERR,1) |
| *IN22 | Course unit invalid | "Please eneter a valid course unit" (ERR,2) -- typo in source |
| *IN23 | Day code invalid | "Please eneter a valid day code" (ERR,3) -- typo in source |
| *IN24 | Franchise invalid | "Please enter franchisee id." (ERR,5) or "Please eneter a valid franchisee id." (ERR,6) |
| *IN25 | School invalid | "Please eneter a valid school number." (ERR,9) -- typo in source |
| *IN26 | Month invalid | "Please eneter a valid month." (ERR,8) -- typo in source |
| *IN27 | Status invalid | "Please eneter a valid class status or blank." (ERR,4) -- typo in source |
| *IN98 | SFCMST EOF | Handled silently; franchise ID defaults to 0 |

---

## Section 15: Modification History

| Date | Programmer | Description |
|---|---|---|
| 14 Jan 2003 | Janice Tay | Programme written |

No subsequent modification stamps found in the source code.

---

## Section 16: Known Gaps and Assumptions

| Gap | Description |
|---|---|
| No authorisation check | SFC576CL omits SGM580 call; access is menu-controlled only |
| Typos in 7 error messages | "eneter" should be "enter" -- confirmed from source lines |
| SFCCLJL1 physical base | Physical file name SFCCLJ not confirmed; assumed from logical file naming convention |
| SGMCCUL1 physical base | Physical file SGMCCU assumed from naming convention |
| Called by STC565 | XFLG='I' path suggests STC565 can call SFC576 directly with teacher# preset; STC565 not in this source set |

---

## Section 17: ERD Summary

*Full ERD with Mermaid source is in SFC576-ERD.md. Summary:*
- 8 database files accessed
- 2 confirmed relationships (teacher-to-class-schedule; franchise-to-school)
- 3 inferred relationships (school-to-schedule; course-to-schedule; class-definition-to-schedule)
- No data written or updated by this module

---

## Section 18: Considerations for Modernisation

1. Add authorisation check to SFC576CL (call SGM580 with 'SCH' domain, MINLVL=1) to match the standard pattern used by other teacher enquiry modules.
2. Correct the seven "eneter" typos in error messages.
3. The page-forward subfile pattern (SCRNSZ=10, Roll Up) can be replaced with server-side pagination in a REST API.
4. The '?' lookup for reference table values can be replaced with a dropdown list in a web UI.
5. The franchise/school composite filter can be presented as a hierarchical selector.
6. SFC573 and SFC574 drill-downs can be implemented as navigation links or modal panels in a modern UI.

---

## Section 19: Functional Dependency Matrix

| Function | SFC576CL | SFC576 | SFC576FM | STC501 | SGM551 | SFC563 | SFC573 | SFC574 | SST508 | TBLF03/04 | DATE10/DAT507 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Open module | X | X | X | | | | | | | | X |
| Load class list | | X | X | | | | | | X | | X |
| Filter by teacher | | X | | X | | | | | X | | |
| Filter by course unit | | X | | | X | | | | | X | |
| Filter by school | | X | | | | X | | | | | |
| Filter by day/status | | X | | | | | | | | X | |
| View class detail | | X | | | | | X | | | | |
| View class students | | X | | | | | | X | | | |

---

## Section 20: Appendix A -- Dependency Inventory

| Object | Type | Status | Notes |
|---|---|---|---|
| SFC576CL | CL | Available (SCSRC) | CL controller |
| SFC576 | RPG | Available (SCSRC) | Main programme |
| SFC576FM | DSPF | Available (SCSRC) | Display file |
| SFCCLJL1 | LF | Available (inferred from source) | Franchise class schedule by teacher+franchise |
| SFCCLS | PF | Available (inferred from source) | Class definition |
| SFCMST | PF | Available (inferred from source) | Franchise master |
| SFCSTR | PF | Available (inferred from source) | Franchise school |
| SGMCCUL1 | LF | Available (inferred from source) | Course unit by short name |
| STCMST | PF | Available (inferred from source) | Teacher master |
| TBLFLDL1 | LF | Available (inferred from source) | Reference table values |
| MENUCTL | PF | Available (inferred from source) | System control |
| STC501 | RPG | Available (SCSRC) | Teacher search popup |
| SGM551 | RPG | Available (SCSRC) | Course unit search |
| SFC563 | RPG | Available (SCSRC) | Franchise school search |
| SFC573 | RPG | Available (SCSRC) | Class detail |
| SFC574 | RPG | Available (SCSRC) | Class students |
| SST508 | RPG | Available (SCSRC) | Teacher name retrieval |
| TBLF03 | RPG | Available (CTLSRC) | Reference table first value |
| TBLF04 | RPG | Available (CTLSRC) | Reference table validation |
| DATE10 | RPG | Available (CTLSRC) | System date with century |
| DAT507 | RPG | Available (CTLSRC) | Date format conversion |

---

## Section 21: Appendix B -- Source Code Summary

**SFC576CL.CLP (11 lines):** Minimal CL shell. Declares two parameters (teacher number, flag), calls SFC576 directly with no authorisation check.

**SFC576.RPG (~447 lines):** Main RPG programme. F-specs open 8 files. Entry parameters: teacher number (5,0) and flag (1 char, 'I' = called by programme). Subroutines: NEWOPT (initialise/reload subfile), LDSFLE (load one page of subfile). Validation: teacher, franchise, school, course unit, month, day code, class status. Drill-down: 'L' calls SFC573, 'S' calls SFC574.

**SFC576FM.DSPF (147 lines):** Three record formats: SCRN2 (SFL -- subfile rows), SCRN1 (SFLCTL -- search criteria and subfile control), SCRN3 (command keys and error line). Screen size 24x80.

---

## Section 22: Appendix C -- Diagram Placeholders

### Figure 1 -- Main Process Flow

```mermaid
flowchart TD
    A[SFC576CL calls SFC576] --> B[Default franchise ID from Franchise Master]
    B --> C[Get system date via DATE10 and DAT507]
    C --> D[Default class status from Reference Table]
    D --> E[Display search screen SCRN1]
    E --> F{User input}
    F -->|Cmd 01| G[Return to menu]
    F -->|Cmd 02| H[Teacher search popup STC501]
    F -->|Cmd 03| I[Course unit search popup SGM551]
    F -->|Cmd 04| J[School search popup SFC563]
    F -->|Re-submit| K[Validate all filters]
    H --> E
    I --> E
    J --> E
    K -->|Validation error| E
    K -->|All valid| L[Load subfile from Franchise Class Schedule]
    L --> M[Display results list SCRN2]
    M -->|Roll Up| L
    M -->|Select L| N[Class detail SFC573]
    M -->|Select S| O[Class students SFC574]
    N --> M
    O --> M
```

*Diagram image placeholder: diagrams\fig1_process_flow.jpg*

---

### Figure 2 -- Component Diagram

```mermaid
graph LR
    SFC576CL[SFC576CL<br>CL Controller] --> SFC576[SFC576<br>Main Enquiry RPG]
    SFC576 --> SFCCLJL1[(Franchise Class<br>Schedule LF)]
    SFC576 --> SFCCLS[(Franchise Class<br>Definition)]
    SFC576 --> STCMST[(Teacher<br>Master)]
    SFC576 --> SFCMST[(Franchise<br>Master)]
    SFC576 --> SFCSTR[(Franchise<br>School)]
    SFC576 --> SGMCCUL1[(Course Unit<br>Master LF)]
    SFC576 --> STC501[STC501<br>Teacher Search]
    SFC576 --> SGM551[SGM551<br>Course Unit Search]
    SFC576 --> SFC563[SFC563<br>School Search]
    SFC576 --> SFC573[SFC573<br>Class Detail]
    SFC576 --> SFC574[SFC574<br>Class Students]
    SFC576 --> SST508[SST508<br>Teacher Name]
    SFC576 --> TBLF03[TBLF03<br>Table First Value]
    SFC576 --> TBLF04[TBLF04<br>Table Validate]
    SFC576 --> DATE10[DATE10<br>System Date]
    SFC576 --> DAT507[DAT507<br>Date Convert]
```

*Diagram image placeholder: diagrams\fig2_component_graph.jpg*

---

### Figure 3 -- Call Hierarchy

```mermaid
graph TD
    SFC576CL --> SFC576
    SFC576 --> STC501
    SFC576 --> SGM551
    SFC576 --> SFC563
    SFC576 --> SFC573
    SFC576 --> SFC574
    SFC576 --> SST508
    SFC576 --> TBLF03
    SFC576 --> TBLF04
    SFC576 --> DATE10
    SFC576 --> DAT507
```

*Diagram image placeholder: diagrams\fig3_call_hierarchy.jpg*

---

### Figure 4 -- ERD

*See SFC576-ERD.md for the full Mermaid ERD source.*

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ FRANCHISE_CLASS_SCHEDULE : "teaches"
    FRANCHISE_MASTER ||--o{ FRANCHISE_SCHOOL : "operates"
    FRANCHISE_SCHOOL ||--o{ FRANCHISE_CLASS_SCHEDULE : "hosts"
    COURSE_UNIT_MASTER ||--o{ FRANCHISE_CLASS_SCHEDULE : "offered as"
    FRANCHISE_CLASS_DEFINITION ||--o{ FRANCHISE_CLASS_SCHEDULE : "defines"
```

*Diagram image placeholder: diagrams\fig4_erd.jpg*

---

*End of SFC576_Complete_Functional_Specification.md*
*Duration: S352 document set generated in approximately 8 minutes*
