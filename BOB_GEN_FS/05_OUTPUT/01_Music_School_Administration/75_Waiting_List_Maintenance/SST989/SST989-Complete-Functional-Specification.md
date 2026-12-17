# Waiting List Maintenance
## Complete Functional Specification

**Module:** Waiting List Maintenance
**Primary Program:** SST989
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026
**Status:** Draft

---

## Table of Contents

1. Executive Summary
2. Scope
3. Business Context
4. User Roles and Permissions
5. System Architecture
6. Program Inventory
7. Screen Descriptions
8. Business Rules
9. User Stories
10. Process Flow
11. Component Architecture
12. Data Model
13. Validation Rules
14. Error Messages
15. External Dependencies
16. Security
17. Performance Considerations
18. Modification History
19. Known Gaps and Risks
20. Appendix A - Dependency Table

---

## Section 1: Executive Summary

Waiting List Maintenance (SST989) enables school staff to record and manage prospective students who wish to enrol in a course or class when capacity becomes available. The main screen provides a filtered subfile of waiting list entries. Staff can add new entries and update existing ones. Filtering options include school, course code, remove date, class number, handphone number, and preferred schedule (up to 5 slots of month/day/time/AM-PM). No CLP wrapper or SGM580 authentication is used; the program is called directly.

---

## Section 2: Scope

**In scope:**
- Display waiting list entries in a subfile filtered by school, course, date, class, and schedule
- Add new waiting list entries with full validation
- Modify existing waiting list entries
- View detail of an existing entry

**Out of scope:**
- Automatic conversion of waiting list entry to student enrolment
- Email or SMS notification to waiting list applicants
- Batch processing or reporting

---

## Section 3: Business Context

Schools maintain a waiting list when classes are full. When a vacancy arises, staff consult this module to identify and contact the next prospective student. Each entry captures the applicant's name, DOB, contact details, preferred schedule, and an optional link to an existing student record. A remove date can be set to indicate when an entry should be considered expired.

---

## Section 4: User Roles and Permissions

| Role | Access |
|---|---|
| School Administrator | Full access: view, add, modify |
| Any terminal user | Access is unrestricted (no authentication) |

---

## Section 5: System Architecture

SST989 is a standalone OPM RPG program. It is called directly with no CLP wrapper and no SGM580 authentication. The user's default school is derived from SCHUALL1 at startup. School authority is verified per interaction via SGM527.

---

## Section 6: Program Inventory

| Program | Type | Lines | Purpose |
|---|---|---|---|
| SST989 | RPG OPM | 1,777 | Main waiting list maintenance program |
| SST989FM | DSPF | - | Display file: SCRN1 (subfile control), SCRN2 (subfile), SCRN3 (footer), SCRN4 (view detail), SCRN5 (add/modify) |

---

## Section 7: Screen Descriptions

### SCRN3 (Footer) + SCRN1 (Subfile Control) - Main Screen
Displays the school name and number, course code and description, remove date filter, class number filter, handphone filter, schedule filter fields, and the SCRN2 subfile of entries.

| Field | Description |
|---|---|
| School Number / Name | Entered school or default school; store name from TBLSTR |
| Course Code / Description | Filter by course short name; description from SGMCCTL1 |
| Remove Date | Filter: entries with remove date before this value are hidden |
| Class Number | Filter: show only entries linked to this class |
| Handphone | Filter: show only entries with this handphone |
| Schedule Filter (Mth/Day/Time/AM-PM) | Filter: show only entries matching any of 5 schedule slots |

**Subfile columns (SCRN2):** Sel, School, Course, First Name, Last Name, Other Name, Date of Birth (DDMMYYYY), Student Number, Contact Name, Handphone, Email, Trial, Class, Remarks, Remove Date.

### SCRN5 (Add / Modify Screen)
Full-page data entry screen for adding or modifying a single waiting list entry. Contains all fields stored in SSTWLS, including up to 5 preferred schedule slots.

### SCRN4 (View Detail)
Read-only display of a single waiting list entry. Cmd 01 returns to main screen.

---

## Section 8: Business Rules

| Rule | Description | Reference |
|---|---|---|
| BR-001 | User default school retrieved from SCHUALL1 at startup | SST989-Business-Rules-Wiki.md |
| BR-002 | School number must exist in TBLSTR | SST989-Business-Rules-Wiki.md |
| BR-003 | User must be authorised for selected school via SGM527 | SST989-Business-Rules-Wiki.md |
| BR-004 | Course code must exist in SGMCCTL1 | SST989-Business-Rules-Wiki.md |
| BR-005 | At least one name field required | SST989-Business-Rules-Wiki.md |
| BR-006 | Student number (if given) must exist in SSTMST | SST989-Business-Rules-Wiki.md |
| BR-007 | Date of birth must be valid DDMMYYYY | SST989-Business-Rules-Wiki.md |
| BR-008 | DOB must match student master if student number given | SST989-Business-Rules-Wiki.md |
| BR-009 | Contact name is mandatory | SST989-Business-Rules-Wiki.md |
| BR-010 | Handphone mandatory and must pass CHKTEL | SST989-Business-Rules-Wiki.md |
| BR-011 | Email (if provided) must pass CHKEML | SST989-Business-Rules-Wiki.md |
| BR-012 | Trial lesson flag must be Y or N | SST989-Business-Rules-Wiki.md |
| BR-013 | Class (if given) must be active, same school, matching course | SST989-Business-Rules-Wiki.md |
| BR-014 | Remove date must be valid and >= system date | SST989-Business-Rules-Wiki.md |
| BR-015 | Preferred schedule fields validated (month, day, time, AM/PM) | SST989-Business-Rules-Wiki.md |
| BR-016 | Subfile loads 10 rows per page from SSTWLSL3 | SST989-Business-Rules-Wiki.md |
| BR-017 | Subfile filtered by school, course, remove date, class, handphone | SST989-Business-Rules-Wiki.md |
| BR-018 | Schedule search filter (CHKCON) added 02/10/2019 | SST989-Business-Rules-Wiki.md |
| BR-019 | Add writes new record with created-by audit fields | SST989-Business-Rules-Wiki.md |
| BR-020 | Modify updates existing record; updates only updated-by fields | SST989-Business-Rules-Wiki.md |

---

## Section 9: User Stories

| Story | Title | Reference |
|---|---|---|
| US-001 | View Waiting List Entries for a School and Course | SST989-User-Stories.md |
| US-002 | Add a New Waiting List Entry | SST989-User-Stories.md |
| US-003 | Modify an Existing Waiting List Entry | SST989-User-Stories.md |
| US-004 | View Detail of a Waiting List Entry | SST989-User-Stories.md |
| US-005 | Search for a School (Cmd 02) | SST989-User-Stories.md |
| US-006 | Search for a Course Code (Cmd 03) | SST989-User-Stories.md |
| US-007 | Filter by Preferred Schedule | SST989-User-Stories.md |

---

## Section 10: Process Flow

```mermaid
flowchart TD
    A[SST989 called directly] --> B[Open MENUCTL]
    B --> C[Get user ID from SDS]
    C --> D[Chain MENUPRF - get user number]
    D --> E[Chain SCHUALL1 - get default school]
    E --> F[Chain TBLSTR - get store name]
    F --> G[Call DAT508 - get current date]
    G --> H[Convert YYYYMMDD via DAT507]
    H --> I[NEWOPT - clear and load subfile]
    I --> J[Display SCRN3 and SCRN1]
    J --> K{Input}
    K -- Cmd01 --> L[End]
    K -- Cmd02 --> M[SGM526 school search - validate - SGM527]
    M --> I
    K -- Cmd03 --> N[SGM507 course search - validate SGMCCTL1]
    N --> I
    K -- Cmd09=Add --> O[INTDTA clear fields - MTDREC SCRN5]
    O --> P{Validations pass}
    P -- No --> O
    P -- Yes --> Q[Write SSTWLS record with audit fields]
    Q --> I
    K -- X=Modify --> R[RTRDTL from SSTWLSL3 - MTDREC SCRN5]
    R --> S{Validations pass}
    S -- No --> R
    S -- Yes --> T[Update SSTWLSL3 record - refresh updated-by]
    T --> I
    K -- RollUp --> U[LDSFLE next page]
    U --> J
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 11: Component Architecture

```mermaid
flowchart LR
    SST989 --> SGM526
    SST989 --> SGM507
    SST989 --> SGM527
    SST989 --> SGM525
    SST989 --> DAT506
    SST989 --> DAT507
    SST989 --> DAT508
    SST989 --> ARR004
    SST989 --> CHKEML
    SST989 --> SSTWLS[(Waiting List)]
    SST989 --> SSTWLSL3[(Waiting List Logical)]
    SST989 --> SSTMST[(Student Master)]
    SST989 --> SGMCLS[(Class Master)]
    SST989 --> SGMCCU[(Course Unit Master)]
    SST989 --> SGMCCTL1[(Course Code Control)]
    SST989 --> TBLSTR[(Store Reference)]
    SST989 --> SCHUALL1[(School User Access)]
    SST989 --> MENUPRF[(Menu User Profile)]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 12: Data Model

| Entity | File | Access | Key |
|---|---|---|---|
| Waiting List | SSTWLS | Write | School + Created date + Created time |
| Waiting List Logical | SSTWLSL3 | Read/Update | School Number |
| Student Master | SSTMST | Read | Student Number |
| Class Master | SGMCLS | Read | Class Number |
| Course Unit Master | SGMCCU | Read | Course Unit Number |
| Course Code Control | SGMCCTL1 | Read | Course Short Name |
| Store Reference | TBLSTR | Read | Store Number |
| School User Access | SCHUALL1 | Read | User Number + Default flag |
| Menu User Profile | MENUPRF | Read | User ID |
| Screen Header Control | MENUCTL | Read | Record 1 |

---

## Section 13: Validation Rules

Refer to Section 6 of SST989-Business-Rules-Wiki.md for the complete validation rules table (26 error conditions, fields: school, course, name, student number, DOB, contact, handphone, email, trial flag, class, remove date, 5 schedule slots).

---

## Section 14: Error Messages

Refer to Section 9 of SST989-Business-Rules-Wiki.md for the complete error message table (ERR,01 through ERR,26).

---

## Section 15: External Dependencies

| Program / File | Purpose | Availability |
|---|---|---|
| SGM526 | School search popup | Available |
| SGM507 | Course code search popup | Available |
| SGM527 | User authority for school | Available |
| SGM525 | Date format validation | Available |
| DAT506 | Date year range validation | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| DAT508 | Get current date DDMMYYYY | Available (CTLSRC) |
| ARR004 | Format full name | Available |
| CHKEML | Email validation | Not confirmed in BIBASSRC |
| SSTWLS | Waiting list physical file | Available |
| SSTWLSL3 | Waiting list logical | Available |
| SSTMST | Student master | Available |
| SGMCLS | Class master | Available |
| SGMCCU | Course unit master | Available |
| SGMCCTL1 | Course code control logical | Available |
| TBLSTR | Store reference | Available |
| SCHUALL1 | School user access | Available |
| MENUPRF | Menu user profile | Available |
| MENUCTL | Screen header control | Available |

---

## Section 16: Security

No SGM580 authentication. Access is controlled only by terminal sign-on. School-level authority is verified per operation via SGM527.

---

## Section 17: Performance Considerations

The LDSFLE subroutine applies multiple filter checks (CHKCON) per record read from SSTWLSL3. With a large waiting list file and many filter combinations, page load may be slower for heavy filter conditions. SCRNSZ = 10 limits subfile pages to 10 rows.

---

## Section 18: Modification History

| Date | Author | Description |
|---|---|---|
| 15/07/2019 | Janice Tay (TAYLH) | Program created |
| 02/10/2019 | TAYLH | Added more validation checks (schedule search CHKCON, class validation enhancements, student DOB cross-check) |

---

## Section 19: Known Gaps and Risks

| Gap | Risk |
|---|---|
| No authentication | Any user with terminal access can reach this program |
| CHKEML not confirmed in BIBASSRC | Email validation failure risk |
| ARR004 not confirmed in BIBASSRC | Student name formatting failure risk |
| Remove date filter silently hides old entries | Staff may miss entries if filter date not adjusted |

---

## Appendix A: Dependency Table

| Program | Description | Location | Availability |
|---|---|---|---|
| SGM526 | School search popup | BIBASSRC/SCSRC | Available |
| SGM507 | Course code search popup | BIBASSRC/SCSRC | Available |
| SGM527 | User authority check | BIBASSRC/SCSRC | Available |
| SGM525 | Date format validation | BIBASSRC/SCSRC | Available |
| DAT506 | Date year range | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | Date conversion | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT508 | Current date | BIBASSRC/CTLSRC | Available (CTLSRC) |
| ARR004 | Name formatting | BIBASSRC | Available |
| CHKEML | Email validation | BIBASSRC | Not confirmed |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
