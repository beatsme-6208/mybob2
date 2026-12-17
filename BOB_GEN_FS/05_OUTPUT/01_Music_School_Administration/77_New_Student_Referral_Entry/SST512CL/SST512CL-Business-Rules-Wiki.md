# New Student Referral Entry
## Business Rules Wiki

**Module:** New Student Referral Entry
**Primary Program:** SST512CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This module allows school staff to record a new student referral entry. When a student is referred to enrol in a course by another person, this module records the referral link and validates eligibility. If the referral is new, SST513 is called to add the record; if the referral was previously processed, SST514 is called to amend it. The referral scheme started on 1 April 2010.

| Program | Type | Purpose |
|---|---|---|
| SST512CL | CL Controller | SGM580 auth (SCH, min level 1); calls SST512 with user number |
| SST512 | RPG OPM | Main 544-line interactive program; referral entry and validation |
| SST513 | RPG OPM | Add new referral record |
| SST514 | RPG OPM | Amend existing referral record |
| SST516 | RPG OPM | Search existing referral records (Cmd 04) |
| SST604 | RPG OPM | Student class enquiry (Cmd 03) |
| SST501 | RPG OPM | Student search popup (Cmd 02) |
| SST510 | RPG OPM | Validate class start date |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST512CL |

Authentication: SGM580 (SCH, min level 1, program ref 'SST512'). Terminates if CANCOD != 'OK'.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and View Referral Amount | P0 |
| US-002 | Search for a Student and Class | P1 |
| US-003 | Enter a New Student Referral | P0 |
| US-004 | Search Existing Referral Records | P1 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
SGM580 called with group 'SCH', minimum level 1, program name 'SST512'. Terminates if CANCOD != 'OK'.

### BR-002: Referral Amount Is Configured via Option 8294
The referral payout amount per student (RFRAMT) is retrieved from OPTIONS using option number 8294. If RFRAMT = 0 (option not set), the main data entry screen (SCRN1) is bypassed and the program shows a holding screen (SCRN2).

### BR-003: Terminated Student Month Is Configured via Option 8295
The number of days after termination within which a referral is still allowed (TRMDAY) is retrieved from OPTIONS using option number 8295.

### BR-004: Referral Scheme Only Applies from 1 April 2010 Onwards
If the student's class start date (SMTCDT) is before 20100401, ERR,12 ("Student Registration was past date, REFERRAL not allowed !") is shown.

### BR-005: Student Number Is Mandatory
Student number cannot be zero. ERR,01 ("Student Number cannot be blank !").

### BR-006: Student Must Exist in Student Name Cross-Reference
Student number must exist in SSTMSX. ERR,03 ("Student Not exist, please check !").

### BR-007: Class Number Is Mandatory
Class number cannot be zero. ERR,04 ("Class Number must not be blank, please check !").

### BR-008: Class Start Date (Referral Date) Is Mandatory
Referral date (RDATE) must not be zero. ERR,05 ("Class Start Date must not be blank, please check !"). Date must pass SGM525 format validation (ERR,10) and SST510 validity check.

### BR-009: Class Must Be a Valid Active Class
Class number must exist in SGMCLM. ERR,07 ("Student has no active class being selected !"). If class is already ended (SSMCED != 0 and SSMCED = SSMCSD), ERR,11. If class is ended (SSMCED != 0), ERR,08 ("Student Class selected is already ended, please check !").

### BR-010: Student Movement Record Must Exist for the Class
Student movement record (SSTMTM key: student + class + effective date) must exist. ERR,09 ("Student Class not exist, please check !").

### BR-011: Course Must Be in the Referral Commission Table
The course associated with the class must exist in SGMCRF with active status ('A') and within the referral start-to-end date range. ERR,13 ("COURSE specify is not included in the REFERRAL Commission !").

### BR-012: Student Must Not Already Have an Active Referral for This Record
If the student already has an active referral record (SSTRFR SSRPFL = 'P'), ERR,14 ("Student already processed for Referral COMMISSION !").

### BR-013: Referred Student Must Not Be an Existing Student
If the student already has another active class (GOTNEW = 'Y'), ERR,15 ("This is our existing student, REFERRAL not allowed !"). New student check uses SSTMTML4 and considers terminated students within the TRMDAY window.

### BR-014: User Must Be Authorised for the Class School
SGM527 is called with the class school code. If not authorised, ERR,16 ("You're not authorised to this student record !"). Added 21/02/2012.

### BR-015: Add (New) vs Amend (Existing) Logic
If ADDFLG = 'A' (no existing referral record), SST513 is called to add. Otherwise SST514 is called to amend.

### BR-016: Student Number Must Be Entered Before Cmd 03
If Cmd 03 (search student class) is pressed without a student number, ERR,06 ("Student Number must be specify to Srch Student Class !") is shown.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST512CL called] --> B[SGM580 auth SCH min level 1]
    B --> C{Auth OK}
    C -- No --> D[End]
    C -- Yes --> E[SST512 called with user number]
    E --> F[Get referral amount from OPTIONS 8294]
    F --> G{RFRAMT = 0}
    G -- Yes --> H[Display SCRN2 holding screen - exit only]
    G -- No --> I[Check SGMCRF referral table exists]
    I --> J[Display SCRN1 main entry screen]
    J --> K{Command or input}
    K -- Cmd01=Exit --> L[End]
    K -- Cmd02=Student search --> M[Call SST501 student search]
    M --> J
    K -- Cmd03=Class search --> N{Student entered}
    N -- No --> O[ERR,06]
    N -- Yes --> P[Call SST604 class enquiry]
    P --> J
    K -- Cmd04=Referral search --> Q[Call SST516 referral search]
    Q --> J
    K -- Cmd07=Accept --> R[Validate student class referral eligibility]
    R --> S{All valid}
    S -- No --> J
    S -- Yes --> T{ADDFLG=A}
    T -- Add --> U[Call SST513 add referral]
    T -- Amend --> V[Call SST514 amend referral]
    U --> J
    V --> J
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

| Field | Rule | Error |
|---|---|---|
| Student Number | Must not be zero | ERR,01: Student Number cannot be blank ! |
| Student Number | Must exist in SSTMSX | ERR,03: Student Not exist, please check ! |
| Class Number | Must not be zero | ERR,04: Class Number must not be blank, please check ! |
| Class Start Date | Must not be zero | ERR,05: Class Start Date must not be blank, please check ! |
| Class Start Date | Must pass SGM525 format check | ERR,10: Invalid Class Start Date keyed in ! |
| Class | Must exist in SGMCLM and be active | ERR,07: Student has no active class |
| Class | Must not be ended | ERR,08: Student Class already ended |
| Movement record | Must exist in SSTMTM | ERR,09: Student Class not exist |
| Registration date | Must be >= 1 April 2010 | ERR,12: Past date REFERRAL not allowed |
| Course | Must be in SGMCRF referral table | ERR,13: Course not in REFERRAL Commission |
| Referral status | Student must not have SSRPFL='P' | ERR,14: Already processed |
| New student check | Student must not have another active class | ERR,15: Existing student REFERRAL not allowed |
| School authority | SGM527 must approve | ERR,16: Not authorised to this student record |

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | School user, minimum level 1 (SGM580) |
| Enter referral for class school | SGM527 authorisation for class school (added 21/02/2012) |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Student Name Cross-Reference | SSTMSX | Read | Student Number |
| Student Movement Master | SSTMTM | Read | Student + Class + Date |
| Student Movement (logical L4) | SSTMTML4 | Read | Student Number |
| Course Code Control | SGMCCT | Read | Course Code |
| System Options | OPTIONS | Read | Option Number |
| Referral Commission | SGMCRF | Read | Course + School |
| Class Master (logical) | SGMCLM | Read | Class Number |
| Course Unit Master | SGMCCU | Read | Course Unit |
| Student Referral | SSTRFR | Read | Student Number |
| Store Reference | TBLSTR | Read | Store Number |
| System Date | INVDAT | Read | Record 1 |
| Screen Header | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages

| Number | Text | Trigger |
|---|---|---|
| ERR,01 | Student Number cannot be blank ! | STUDN = 0 |
| ERR,02 | Payment Start Date cannot be blank ! | (not triggered in main flow) |
| ERR,03 | Student Not exist, please check ! | Not in SSTMSX |
| ERR,04 | Class Number must not be blank, please check ! | CLS# = 0 |
| ERR,05 | Class Start Date must not be blank, please check ! | RDATE = 0 |
| ERR,06 | Student Number must be specify to Srch Student Class ! | Cmd03 without student |
| ERR,07 | Student has no active class being selected ! | SGMCLM chain fails |
| ERR,08 | Student Class selected is already ended, please check ! | SSMCED != 0 |
| ERR,09 | Student Class not exist, please check ! | SSTMTM chain fails |
| ERR,10 | Invalid Class Start Date keyed in ! | SGM525 fail |
| ERR,11 | Student Class specify did not COMMENCE, please check ! | SSMCSD = SSMCED |
| ERR,12 | Student Registration was past date, REFERRAL not allowed ! | SMTCDT < 20100401 |
| ERR,13 | COURSE specify is not included in the REFERRAL Commission ! | Not in SGMCRF |
| ERR,14 | Student already processed for Referral COMMISSION ! | SSRPFL = 'P' |
| ERR,15 | This is our existing student, REFERRAL not allowed ! | Existing active class |
| ERR,16 | You're not authorised to this student record ! | SGM527 fail |

---

## Section 10: External Interfaces

| Program / File | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |
| SST501 | Student search popup | Available |
| SST604 | Student class enquiry | Available |
| SST513 | Add new referral record | Available |
| SST514 | Amend referral record | Available |
| SST516 | Search referral records | Available |
| SST510 | Validate class start date | Available |
| SGM525 | Date format validation | Available |
| SGM527 | User authority check | Available |
| DAT507 | Date conversion | Available (CTLSRC) |
| DAT508 | Get current date | Available (CTLSRC) |
| DATCHG | Date change utility | Available (CTLSRC) |
| DATE05 | Date arithmetic | Available (CTLSRC) |
| DAT505 | Date utility | Available (CTLSRC) |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| Referral scheme hardcoded to start 01/04/2010 | Historical entries before that date cannot be processed |
| New student eligibility check uses terminated student window (option 8295) | If option not set (TRMDAY=0), logic may differ from business intent |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
