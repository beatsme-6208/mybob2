# Waiting List Maintenance
## Business Rules Wiki

**Module:** Waiting List Maintenance
**Primary Program:** SST989
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This module allows school staff to maintain a waiting list for students who wish to enrol in a course or class when capacity becomes available. The main screen displays a filtered subfile of waiting list entries. Staff can add new entries (Cmd 09) or update existing entries (option X). Filters on the main screen allow narrowing by school, course code, remove date, class number, handphone number, and preferred schedule (month/day/time/AM-PM).

| Program | Type | Purpose |
|---|---|---|
| SST989 | RPG OPM | Main program (1,777 lines); no CLP wrapper; direct call with no authentication |
| SST989FM | DSPF | Display file containing SCRN1 (subfile control), SCRN2 (subfile), SCRN3 (footer), SCRN4 (view detail), SCRN5 (add/modify entry) |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | Direct call | SST989 |

No SGM580 authentication. The program is called directly. The user's default school is derived from SCHUALL1 at startup using the terminal user ID.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | View Waiting List Entries for a School and Course | P0 |
| US-002 | Add a New Waiting List Entry | P0 |
| US-003 | Modify an Existing Waiting List Entry | P1 |
| US-004 | View Detail of a Waiting List Entry | P1 |
| US-005 | Search by School (Cmd 02) | P1 |
| US-006 | Search by Course Code (Cmd 03) | P1 |
| US-007 | Filter by Preferred Schedule | P2 |

---

## Section 4: Business Rules

### BR-001: User Default School Is Retrieved at Startup
The terminal user ID is chained against MENUPRF to get the internal user number (MENUSR), then against SCHUALL1 (key: user number + default school flag 'Y') to obtain the default school number (STRNUM) and store name (STRNAM from TBLSTR).

### BR-002: School Number Must Be Valid
When a school number is entered, it must exist in TBLSTR. If not found, ERR,01 ("Please enter valid school number.") is displayed.

### BR-003: User Must Be Authorised for the Selected School
SGM527 is called to check whether the current user has authority for the selected school. If OUTCDA != 'Y', ERR,03 ("You are not authorised to access this school.") is displayed.

### BR-004: Course Code Must Be Valid
When a course code (short name) is entered, it must exist in SGMCCTL1. If not found, ERR,02 ("Please enter valid course code.") is displayed.

### BR-005: Waiting List Entry Must Have at Least One Name Field
When adding or modifying, at least one of first name (YWFNAM), last name (YWLNAM), or other name (YWONAM) must not be blank. ERR,04 ("Waiting list name must be enter.") if all three are blank.

### BR-006: Student Number (If Provided) Must Exist in Student Master
If a student number is entered (non-zero), it must exist in SSTMST. If not found, ERR,05 ("Student number is not valid."). The student's name is retrieved via ARR004 and date of birth pre-filled.

### BR-007: Date of Birth (If Provided) Must Be a Valid Date in DDMMYYYY Format
Date of birth is validated via SGM525 (format check) and DAT506 (year range check). ERR,06 ("Date of birth is not valid.").

### BR-008: If Student Number and DOB Both Provided, DOB Must Match Student Master
If student number is non-zero and DOB is entered, the entered DOB must match the student master (SSBDAT). ERR,19 ("Student's Date Of Birth not same as Date Of Birth entered.").

### BR-009: Contact Name Is Mandatory
The contact name (YYCNAM) must not be blank. ERR,07 ("Contact name cannot be blank.").

### BR-010: Contact Handphone Number Is Mandatory and Must Be Valid
The handphone number (YWSHPN) must not be blank (ERR,08) and must pass the CHKTEL subroutine (no special characters, no letters, no internal spaces). ERR,09 ("Contact number is not valid.").

### BR-011: Email Address (If Provided) Must Be Valid
If email (YWEMIL) is entered, it is validated via CHKEML. ERR,10 ("Invalid Email Address.").

### BR-012: Trial Lesson Flag Must Be Y or N
YWTRIL must be 'Y' or 'N'. ERR,11 ("Trial lesson option must be 'Y'-Yes or 'N'-No.").

### BR-013: Class Number (If Provided) Must Be a Valid Active Class in Same School
If a class number is entered, it must exist in SGMCLS with status 'A' and the same school as selected. The class course unit must exist in SGMCCU and must match the entered course code. Errors: ERR,12 (class not valid), ERR,15 (not active), ERR,16 (school mismatch), ERR,17 (course unit not found), ERR,18 (course code mismatch).

### BR-014: Remove Date (If Provided) Must Be Valid and Not in the Past
Remove date (YWRMVD/VRMVDT) must be a valid DDMMYYYY date (SGM525/DAT506 checks) and must be >= system date. ERR,13 (invalid date), ERR,14 ("Remove date must be >= system date.").

### BR-015: Preferred Schedule Fields Must Be Valid
Preferred schedule slots (up to 5): month in YYYYMM format (ERR,23), month must be >= current system month when adding (ERR,24), day must be 1-7 (ERR,20), start time must be 0900-2000 (ERR,21), AM/PM must be 'AM', 'PM', or blank (ERR,22). AM requires time < 1200 (ERR,25); PM requires time >= 1200 (ERR,26).

### BR-016: Subfile Loads in Pages of 10 Rows
SCRNSZ = 10. LDSFLE loads up to SCRNSZ entries per page from SSTWLSL3 (sorted by school number).

### BR-017: Subfile Filtering by School, Course, Remove Date, Class, and Handphone
When WTRNUM is non-zero, only records for that school are shown. If WGCSNM is non-blank, filtered by course. If WRMVDT is non-zero, records with remove date < WRMVDT and remove date != 0 are skipped. If WWCLSN is non-zero, only entries with matching class number are shown. If WWSHPN is non-blank, only matching handphone entries.

### BR-018: Preferred Schedule Search Condition (Added 02/10/2019 by TAYLH)
If the schedule search fields (WSWMTH, WSWDAY, WSWTIM, WSWDAP) are non-blank, only entries that have a matching schedule preference slot are included in the subfile. Matching uses multiple partial-match combinations (month only, day only, time only, full match, etc.) via the CHKCON subroutine.

### BR-019: Add Writes a New Record to SSTWLS with Audit Fields
On add, the system date (WSYSDT), current time (TTIME), and user number (INUSR#) are written to SWMSCD/SWMSCH/SWMSCM (created date/time/user) and SWMSUD/SWMSUH/SWMSUM (updated date/time/user).

### BR-020: Modify Updates Existing Record via SSTWLSL3
On modify, only SWMSUD/SWMSUH/SWMSUM (updated date/time/user) are refreshed; the created-by fields are not changed.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST989 called directly] --> B[Open MENUCTL - get school name]
    B --> C[Get user ID from SDS]
    C --> D[Chain MENUPRF - get user number]
    D --> E[Chain SCHUALL1 - get default school]
    E --> F[Chain TBLSTR - get store name]
    F --> G[Call DAT508 - get current date DDMMYYYY]
    G --> H[Convert to YYYYMMDD via DAT507]
    H --> I[NEWOPT - clear and load subfile SCRN2]
    I --> J[Display SCRN3 footer and SCRN1 control]
    J --> K{Command or option pressed}
    K -- Cmd01=Exit --> L[End program]
    K -- Cmd02=School search --> M[Call SGM526 - school search]
    M --> N[Validate school and SGM527 auth check]
    N --> I
    K -- Cmd03=Course search --> O[Call SGM507 - course search]
    O --> P[Validate course in SGMCCTL1]
    P --> I
    K -- Cmd09=Add new --> Q[INTDTA - clear add screen fields]
    Q --> R[MTDREC - display SCRN5 add/modify screen]
    R --> S{Validate all fields}
    S -- Errors --> R
    S -- OK --> T{Add or Modify}
    T -- Add IN61 --> U[Write RSSTWLS record to SSTWLS]
    T -- Modify IN62 --> V[Update existing record via SSTWLSL3]
    U --> I
    V --> I
    K -- Roll up --> W[LDSFLE - load next page]
    W --> J
    K -- X on subfile row --> X[RTRDTL - retrieve detail from SSTWLSL3]
    X --> R
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

| Field | Rule | Error |
|---|---|---|
| School Number | Must exist in TBLSTR | ERR,01: Please enter valid school number. |
| School Number | User must be authorised (SGM527) | ERR,03: You are not authorised to access this school. |
| Course Code | Must exist in SGMCCTL1 | ERR,02: Please enter valid course code. |
| Name Fields | At least one of first/last/other name required | ERR,04: Waiting list name must be enter. |
| Student Number | If non-zero, must exist in SSTMST | ERR,05: Student number is not valid. |
| Date of Birth | If provided, must be valid DDMMYYYY | ERR,06: Date of birth is not valid. |
| Date of Birth | Must match student master if student number given | ERR,19: Student's Date Of Birth not same as Date Of Birth entered. |
| Contact Name | Must not be blank | ERR,07: Contact name cannot be blank. |
| Handphone | Must not be blank | ERR,08: Contact number must not be blank. |
| Handphone | Must pass CHKTEL (no special chars, no letters, no spaces) | ERR,09: Contact number is not valid. |
| Email | If provided, must pass CHKEML | ERR,10: Invalid Email Address. |
| Trial Lesson | Must be Y or N | ERR,11: Trial lesson option must be 'Y'-Yes or 'N'-No. |
| Class Number | Must be active class in same school with matching course | ERR,12/15/16/17/18 (various) |
| Remove Date | Must be valid DDMMYYYY and >= system date | ERR,13/14 |
| Intake Month | Must be YYYYMM format and >= current system month (on add) | ERR,23/24 |
| Day Preference | Must be 1-7 | ERR,20: Day must be between 1 and 7. |
| Time Preference | Must be 0900-2000 | ERR,21: Start Time must be between 09:00 and 20:00. |
| AM/PM | Must be AM, PM, or blank | ERR,22: Please enter 'AM' or 'PM' or no input. |
| AM time | Must be < 1200 | ERR,25: Start Time must be between 09:00 and 11:59 for 'AM'. |
| PM time | Must be >= 1200 | ERR,26: Start Time must be between 12:00 and 20:00 for 'PM'. |

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | No SGM580 authentication; direct call |
| View entries | Available to any user with terminal access |
| Filter by school | SGM527 authorisation check per school |
| Add entry | SGM527 authorisation for selected school |
| Modify entry | SGM527 authorisation for selected school |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Waiting List | SSTWLS | Write (add new) | School + Created date/time |
| Waiting List (logical) | SSTWLSL3 | Read/Update | School + Created date + Time |
| Class Master | SGMCLS | Read | Class Number |
| Course Unit Control | SGMCCU | Read | Course Unit Number |
| Course Code Control | SGMCCTL1 | Read | Course Short Name |
| Student Master | SSTMST | Read | Student Number |
| Store Reference | TBLSTR | Read | Store Number |
| School User Access | SCHUALL1 | Read | User Number + Default school flag |
| Menu User Profile | MENUPRF | Read | User ID |
| Screen Header Control | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages

| Number | Text | Trigger |
|---|---|---|
| ERR,01 | Please enter valid school number. | School not in TBLSTR |
| ERR,02 | Please enter valid course code. | Course short name not in SGMCCTL1 |
| ERR,03 | You are not authorised to access this school. | SGM527 returns 'N' |
| ERR,04 | Waiting list name must be enter. | All name fields blank |
| ERR,05 | Student number is not valid. | SSTMST chain fails |
| ERR,06 | Date of birth is not valid. | SGM525/DAT506 fail on DOB |
| ERR,07 | Contact name cannot be blank. | Contact name blank |
| ERR,08 | Contact number must not be blank. | Handphone blank |
| ERR,09 | Contact number is not valid. | CHKTEL fails |
| ERR,10 | Invalid Email Address. | CHKEML fails |
| ERR,11 | Trial lesson option must be 'Y'-Yes or 'N'-No. | YWTRIL not Y or N |
| ERR,12 | Class number is not valid. | Class not in SGMCLS |
| ERR,13 | Remove date is not valid date. | SGM525/DAT506 fail on remove date |
| ERR,14 | Remove date must be >= system date. | Remove date < system date |
| ERR,15 | Class number is not active class. | SCLSTS != 'A' |
| ERR,16 | Preferred class's school must be same as school code. | Class school != selected school |
| ERR,17 | Class course unit not found in course unit master. | SGMCCU chain fails |
| ERR,18 | Class's course code must be same as course code. | SGCNUM != entered course code |
| ERR,19 | Student's Date Of Birth not same as Date Of Birth entered. | DOB mismatch |
| ERR,20 | Day must be between 1 and 7. | Day < '1' or > '7' |
| ERR,21 | Start Time must be between 09:00 and 20:00. | Time < 0900 or > 2000 |
| ERR,22 | Please enter 'AM' or 'PM' or no input. | AM/PM field not AM, PM, or blank |
| ERR,23 | Intake Month must be in YYYYMM format. | Month fails SGM525 |
| ERR,24 | Intake Month must be >= system month. | Month < current system month (add only) |
| ERR,25 | Start Time must be between 09:00 and 11:59 for 'AM'. | AM and time >= 1200 |
| ERR,26 | Start Time must be between 12:00 and 20:00 for 'PM'. | PM and time < 1200 |

---

## Section 10: External Interfaces

| Program / File | Purpose | Availability |
|---|---|---|
| SGM526 | School search popup (Cmd 02) | Available |
| SGM507 | Course code search popup (Cmd 03) | Available |
| SGM527 | User authority check for school | Available |
| SGM525 | Date format validation | Available |
| DAT506 | Date year range validation | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| DAT508 | Get current date DDMMYYYY | Available (CTLSRC) |
| ARR004 | Format full name from first/last/other | Available |
| CHKEML | Email address validation | Available |
| SSTWLS | Waiting list physical file | Available |
| SSTWLSL3 | Waiting list logical (key: school + date) | Available |
| SGMCLS | Class master | Available |
| SGMCCU | Course unit master | Available |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| No SGM580 authentication | Any user with terminal access can reach this program |
| CHKEML not in BIBASSRC | Email validation unavailable if utility missing |
| ARR004 not in BIBASSRC | Student name formatting unavailable if utility missing |
| Preferred schedule search (CHKCON) is complex | 14 partial-match combinations; edge cases possible if future schedule slots added |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
