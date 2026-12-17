# SRM529 — Organization Studio Charge Enquiry: Complete Functional Specification

**Document Version:** 1.0  
**Standard:** v2 Business View  
**Module:** Organization Studio Charge Enquiry  
**Primary Program:** SRM529  
**Generated:** 2026-12-16

---

## Section 1: Executive Summary

The Organization Studio Charge Enquiry module allows authorised staff to search and browse studio occupancy charge records assigned to an organisation (as opposed to individual students). Users can filter results by charge status (active or inactive) and optionally restrict by store. A selected charge number can be returned to the calling program for downstream processing. No detail drill-down screen is provided — only Option X (select) is supported.

| Source File | Type | Purpose |
|---|---|---|
| SRM529CL.clp | CL | Entry controller — authenticates user, calls RPG |
| SRM529.rpg | RPG | Main enquiry screen — subfile display, filtering |
| SRM529FM.dspf | DDS | Display file — enquiry subfile screen |

---

## Section 2: Program Overview

| Attribute | SRM529CL | SRM529 |
|---|---|---|
| Program Type | CL | RPG (OPM) |
| Library | BIBASSRC/SCSRC | BIBASSRC/SCSRC |
| Created | 09/11/2011 | 09/11/2011 |
| Last Modified | 24/04/2011 | 24/04/2011 |
| Author | TeeCH (CL); TAYLH (last mod) | TeeCH |
| Purpose | Authenticate user (SGM580, SCH min level 1); call SRM529 | Display organisation studio charge subfile; filter by status and store |
| Entry Parameters | XSTR# (store number, optional), KEY1 (return key) | XSTR#, KEY1 |
| Files Accessed | — | SGMOSD, DAT507 |
| External Calls | SGM580, SRM529 | DAT507 |

---

## Section 3: Functional Specification

### 3.1 CL Entry and Authentication (SRM529CL)

| Field | Description |
|---|---|
| Function Name | Entry Controller |
| Trigger | Menu selection or program call with XSTR# and KEY1 parameters |
| Processing | 1. Receives optional store number (XSTR#) and KEY1 from caller. 2. Calls SGM580 to authenticate the user (application SCH, minimum level 1, program name SRM529). 3. If authentication passes, calls SRM529 passing XSTR# and KEY1. |
| Outputs | Returns KEY1 to caller after SRM529 completes |
| Programs Called | SGM580 (authentication), SRM529 (enquiry screen) |

### 3.2 Subfile Loading (SRM529)

| Field | Description |
|---|---|
| Function Name | Load Organisation Studio Charge Subfile |
| Trigger | Program entry or status filter change |
| Processing | 1. Reads SGMOSD (Organisation Studio Occupancy Detail) keyed by organisation code. 2. If XSTR# was passed, additionally filters by store number. 3. Status 'A' (active): skips records whose end date has already passed. 4. Status 'I' (inactive): skips records whose end date is still in the future. 5. End date value of zero is treated as 99999999 (no expiry). 6. Calls DAT507 to convert stored YMD dates to DMY format for display. 7. Loads matching records into the subfile. |
| Files Used | SGMOSD (read) |
| Programs Called | DAT507 (date format conversion) |

### 3.3 Option Processing

| Field | Description |
|---|---|
| Function Name | Option X — Select Charge |
| Trigger | User enters Option X next to a subfile row |
| Processing | Captures the charge number from the selected row and places it into KEY1. Exits the program and returns to the caller with KEY1 set. |
| Outputs | KEY1 = selected charge number |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Entry Controller | Authenticate user; pass store filter and return key | XSTR#, KEY1 | KEY1 (return) | SGM580, SRM529 |
| Enquiry Screen | Filter and display organisation studio charges | Organisation code, status filter, optional store filter | Subfile rows; selected charge number | SGMOSD, DAT507 |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[Caller passes XSTR# and KEY1] --> B[SRM529CL: Authenticate via SGM580]
    B --> C{Authorised}
    C -- No --> Z[Exit to caller]
    C -- Yes --> D[SRM529: Read SGMOSD by organisation]
    D --> E{XSTR# provided}
    E -- Yes --> F[Filter by store number]
    E -- No --> G[No store filter]
    F --> H[Apply status filter]
    G --> H
    H --> I{Status = A}
    I -- Yes --> J[Skip records with expired end date]
    I -- No --> K{Status = I}
    K -- Yes --> L[Skip records with future end date]
    K -- No --> M[No date filter - show all]
    J --> N[Display enquiry subfile]
    L --> N
    M --> N
    N --> O{User action}
    O -- Change status filter --> D
    O -- Option X: select charge --> P[Set KEY1 = charge number]
    P --> Z
    O -- F3 or F12 --> Z
```

### Numbered Workflow

1. The caller (menu or program) passes optional store number (XSTR#) and KEY1 to SRM529CL.
2. SRM529CL authenticates the user via SGM580 (application: SCH, minimum level 1).
3. If authentication fails, the program exits immediately without displaying the screen.
4. SRM529 is called; it reads SGMOSD for organisation studio occupancy records.
5. If XSTR# was supplied, only records matching that store are included.
6. Status 'A': records with an already-expired end date are skipped.
7. Status 'I': records with an end date still in the future are skipped.
8. End date zero is treated as 99999999 (indefinite).
9. DAT507 converts stored dates to DMY display format.
10. Matching records are loaded into the subfile and displayed.
11. Option X: the charge number is placed into KEY1 and the program returns to the caller.
12. F3 or F12 exits without returning a charge number.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| XSTR# parameter is supplied | Filter SGMOSD records by that store number |
| XSTR# parameter is blank | Show records for all stores |
| Status = 'A' and end date < today | Skip record (expired active charge) |
| Status = 'I' and end date >= today | Skip record (charge still active) |
| End date = 0 | Treat as 99999999 (no expiry) |
| User enters Option X | Set KEY1 to charge number and exit to caller |
| User presses F3 or F12 | Exit without returning a charge number |
| Authentication level < 1 | SGM580 rejects access; CL exits |

---

## Section 7: State Transitions

| State | Value | Trigger | Next State |
|---|---|---|---|
| Status filter | 'A' (default) | Program entry | Active records displayed |
| Status filter | Changed by user | User modifies status field | Subfile reloaded |
| KEY1 | Blank | Program entry | Awaiting selection |
| KEY1 | Charge number | User presses Option X | Returned to caller; program exits |

---

## Section 8: Business Rules

| ID | Rule | Source Location |
|---|---|---|
| BR-001 | Only users authenticated to application SCH at minimum level 1 may access this enquiry. | SRM529CL — SGM580 call |
| BR-002 | This enquiry is designed for organisation charges only — it reads SGMOSD (Organisation Studio Occupancy Detail), not the student-facing charge header table. | SRM529 — SGMOSD file usage |
| BR-003 | An optional store number parameter (XSTR#) allows the caller to restrict results to a single school location. | SRM529CL / SRM529 — XSTR# parameter |
| BR-004 | An end date of zero is treated as an indefinite charge (no expiry date), mapped to 99999999 for all comparisons. | SRM529 — date comparison |
| BR-005 | Option X returns the selected charge number to the calling program; no detail drill-down (Option I) is available in this module. | SRM529 — option processing |

---

## Section 9: Validation Rules

| Validation | Condition | Action |
|---|---|---|
| User authorisation | SGM580 returns rejection | Program exits without loading enquiry screen |
| Status filter | 'A', 'I', or blank | Invalid values prevent subfile from loading (confirmed from source) |
| Store filter | XSTR# must match a valid SGMOSD store code if supplied | Records not matching are excluded; no error message raised |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related Files |
|---|---|---|---|
| Organisation Studio Occupancy | Studio charge record assigned to an organisation | Charge number, organisation code, store code, status, start date, end date, booking mode, charge amount | SGMOSD |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| SGMOSD | PF | Yes | No | No | No | Organisation studio occupancy detail — primary data source |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Caller | SRM529CL | Store number (XSTR#), return key (KEY1) |
| 2 | SRM529CL | SGM580 | Application (SCH), minimum level (1), program name (SRM529) |
| 3 | SGM580 | SRM529CL | Authorisation result |
| 4 | SRM529CL | SRM529 | XSTR#, KEY1 |
| 5 | SGMOSD | SRM529 | Organisation studio charge records |
| 6 | DAT507 | SRM529 | Dates in DMY display format |
| 7 | SRM529 | Display screen | Subfile rows |
| 8 | User input | SRM529 | Option X, status filter change |
| 9 | SRM529 | Caller | KEY1 = selected charge number (Option X) |

---

## Section 13: User Interface Analysis

### Enquiry Screen (SRM529FM — green-screen title: 'ORGANISATION STUDIO CHARGE ENQUIRY')

**Key Fields:**
| Field | Type | I/O | Description |
|---|---|---|---|
| Status Filter | Alphanumeric 1 | Input | 'A' active (default), 'I' inactive, blank = all |
| Store Filter | Alphanumeric | Input (protected if passed from caller) | Optional restriction to a single store |
| Subfile — Option | Alphanumeric 1 | Input | X = select charge number |
| Subfile — Charge Number | Alphanumeric | Output | Studio charge reference |
| Subfile — Start Date | Date (DMY) | Output | Charge start date |
| Subfile — End Date | Date (DMY) | Output | Charge end date (blank if zero / no expiry) |

**Function Keys:**
| Key | Function |
|---|---|
| F3 | Exit without selection |
| F12 | Return to previous screen |
| Enter | Process options or reload on filter change |

---

## Section 14: Reports

No printer files or printed reports are produced by this module.

---

## Section 15: External Interfaces

**Program Calls:**
| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| SGM580 | SRM529CL | User authentication | Application (SCH), minimum level (1), program name (SRM529) |
| SRM529 | SRM529CL | Main enquiry screen | XSTR#, KEY1 |
| DAT507 | SRM529 | Convert YMD date to DMY display format | Date value |

**Display Files:**
| Display File | Used By | Purpose |
|---|---|---|
| SRM529FM | SRM529 | Enquiry subfile screen |

---

## Section 16: Error Handling

No explicit MONITOR blocks identified. Authentication failure is handled by SGM580; the CL exits without calling SRM529 if rejected.

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| User authentication | SGM580 | Validates user is authorised for application SCH at minimum level 1 |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Calling menu / program | — | SRM529CL |
| 1 | SRM529CL | Menu | SGM580, SRM529 |
| 2 | SRM529 | SRM529CL | DAT507 |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU[Calling Menu] --> SRM529CL
    SRM529CL --> SGM580[SGM580 Auth]
    SRM529CL --> SRM529[SRM529 Enquiry]
    SRM529 --> SGMOSD[(SGMOSD Org Studio)]
    SRM529 --> DAT507[DAT507 Date Format]
```

**Component Dependency Table:**
| Component | Depends On |
|---|---|
| SRM529CL | SGM580, SRM529 |
| SRM529 | SGMOSD, DAT507 |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SRM529FM | Green-screen subfile enquiry |
| Business Logic | SRM529 | Status and store filtering; date range evaluation; option routing |
| Validation | SGM580 | User authentication and access control |
| Data Access | SGMOSD, DAT507 | Read-only access to organisation studio occupancy records |
| Database | BIBASSRC/SCSRC | IBM i physical files |

---

## Section 21: Mermaid Diagrams

| Figure | Description |
|---|---|
| Fig 1 | Process flow — Section 5 |
| Fig 2 | Component dependency graph — Section 19 |
| Fig 3 | Entity relationship diagram — SRM529-ERD.md |

---

## Section 22: Technical Observations

**Hard-coded Values:**
- Status default 'A' on entry
- End date sentinel value 0 = 99999999
- Authentication application 'SCH', minimum level '1' in SRM529CL

**Obsolete Techniques:**
- OPM RPG fixed-format source
- Indicator-driven screen logic

**Missing Documentation:**
- SGM580 — external authentication program
- DAT507 — external date utility

---

## Appendix A: Dependency Inventory

### A.1 Database Files
| Object | Type | Available | Notes |
|---|---|---|---|
| SGMOSD | PF | Available | Organisation studio occupancy detail |

### A.2 Programs
| Object | Type | Available | Notes |
|---|---|---|---|
| SGM580 | CL/RPG | Available (CTLSRC) | User authentication |
| SRM529 | RPG | Available | Main enquiry screen |
| DAT507 | RPG | Available (CTLSRC) | Date format conversion |

### A.3 Display Files
| Object | Type | Available | Notes |
|---|---|---|---|
| SRM529FM | DSPF | Available | Enquiry screen |

### A.6 Summary
| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 1 | 1 | 0 |
| Programs | 3 | 3 | 0 |
| Display Files | 1 | 1 | 0 |
| Printer Files | 0 | 0 | 0 |
