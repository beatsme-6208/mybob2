# On Demand Course Registration
## Business Rules Wiki

**Module:** On Demand Course Registration
**Primary Program:** SST853CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

Registers a student for an On Demand (private one-to-one) course. Created 28/10/2009 by Janice Tay. The CLP authenticates via SGM580, creates a work file (WRKSST) using MBRGET/ADDMBR, calls SST853 for the interactive registration screen, then submits a background batch job (SEN501JQ) to a job queue retrieved from MENU16 option 9325. Optionally calls SST739CL for card printing if the card flag is 'Y', and SST053CL (via SPM050CL) for the registration confirmation slip. The loop returns to the registration screen after each registration, allowing multiple registrations in a single session.

| Program | Type | Purpose |
|---|---|---|
| SST853CL | CL Controller | SGM580 auth; WRKSST work file; calls SST853; submits SEN501JQ; calls SST739CL if card='Y'; calls SPM050CL for slip |
| SST853 | RPG OPM | Main On Demand registration screen; validates school, course unit, student; creates SGMCLM, WRKSST, SSTLCK, ECMLCK records |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST853CL |

Authentication: SGM580 (SCH, min level 1, program ref 'SST853'). Terminates if CANCOD != 'OK'.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Register a Student for an On Demand Course | P0 |
| US-002 | Search and Select School, Course Unit, and Student | P1 |
| US-003 | Print Registration Card and Confirmation Slip | P2 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
SGM580 called with group 'SCH', minimum level 1, program name 'SST853'. Terminates if CANCOD != 'OK'.

### BR-002: Work File Created per Session via MBRGET/ADDMBR
CLP calls MBRGET to get a unique work file member name, then ADDMBR to add a member to WRKSST. OVRDBF overrides WRKSST to this member. Work file cleared (ZAPMBR) on KA exit.

### BR-003: School Must Be Valid and User Authorised
School number validated against TBLSTR. SGM527 checks user authority for the selected school.

### BR-004: Course Unit Must Be an On Demand Type
Course unit short name validated against SGMCCUL1. Course code retrieved from SGMCCT. If course type != 'D' (Demand), error 07.

### BR-005: Course Unit Must Have Fee Record
SGMCUF checked for a fee record matching course unit, school, and effective date. If no fee record, error 09.

### BR-006: Course Unit Lesson Count from SGMCUE
SGMCUE provides the number of lessons per enrolment (WCMLSN) and validity period (WCMVPR) for the course unit.

### BR-007: Student Must Be a Valid Active Member
Student number validated against SSTMST. Student must not be terminated (error 14). Member must have an active e-commerce profile (MKTCIDL1, type 'C') (error 11, 19). Student must not be in the 'Terminated' (quit date set) status.

### BR-008: Student Locking via SSTLCK and ECMLCK
LCKSCL subroutine: receipt sequence from OPTIONS (key 8241). SSTLCK checked for existing lock. ECMLCK checked for member lock. If locked by another terminal, error 10 or 12 (with terminal ID in message). Locks written to SSTLCK and ECMLCK.

### BR-009: Class Master Header Written to SGMCLM
ADDHDR subroutine: new class record written to SGMCLM. Class type set to 'D' (Demand), status set to 'W' (Waiting). Class number auto-incremented from last SGMCLM record.

### BR-010: Work File Record Written to WRKSST
ADDSST subroutine: registration detail record written to WRKSST with student number, type '1' (Student), school, class, start date, enrolment transaction type 11 (New Intake), and status 'W'.

### BR-011: Student Master Updated if Student Rejoin
UPSMST subroutine: if student has a quit date (SSQUIT != 0), it is cleared, registration date updated, and ECM615CL called to reactivate the e-commerce profile (if membership status was 'I' -- Inactive).

### BR-012: Invoice Created via SPM037CL
CRTINV subroutine calls SPM037CL with transaction source '60' (On Demand Registration) to create the invoice. If invoice creation fails, error 18.

### BR-013: Class Master Updated to Active (SGMCLM)
UPDCLM subroutine: after invoice created, SGMCLM status updated from 'W' (Waiting) to 'A' (Active).

### BR-014: Batch Job SEN501JQ Submitted
After SST853 returns, CLP retrieves job queue from MENU16 option 9325 and submits SEN501JQ as a background job. SEN501JQ processes the WRKSST member.

### BR-015: Card Printing via SST739CL (if CARD='Y')
If the card flag returned from SST853 is 'Y', CLP calls SST739CL with student#, class#, and start date.

### BR-016: Registration Confirmation Slip via SPM050CL
After every registration (before looping back), CLP calls SPM050CL with student# and class# to print the registration confirmation slip.

### BR-017: Loop Back for Multiple Registrations
CLP loops back to SCREEN1 (MBRGET, ADDMBR, SST853) after each successful registration, allowing multiple registrations in one session. Only exits when SST853 returns KEY1='KA'.

### BR-018: Validity Date Must Be >= System Date
Error 21 if validity date from is less than system date.

### BR-019: Amendment 09/03/2010 and 05/01/2022
09/03/2010: Changed call ECM615 to ECM615CL. 05/01/2022: Recompile due to ECM615CL changes.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST853CL invoked] --> B[SGM580 auth SCH min level 1]
    B --> C{CANCOD}
    C -- not OK --> D[End]
    C -- OK --> E[SCREEN1: MBRGET, ADDMBR, OVRDBF WRKSST]
    E --> F[Call SST853 INNBR STRNUM CLASS# STU# STRDT CARD KEY1]
    F --> G{KEY1}
    G -- KA Exit --> H[DLTOVR ZAPMBR WRKSST]
    H --> D
    G -- OK Continue --> I[MENU16 option 9325 get job queue RUNQ]
    I --> J[SBMJOB SEN501JQ PARM MBR1 to RUNQ]
    J --> K{CARD}
    K -- Y --> L[SST739CL STU# CLASS# STRDT]
    L --> M[SPM050CL STU# CLASS#]
    K -- N --> M
    M --> E
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

| Field | Rule |
|---|---|
| School Number | Required; must exist in TBLSTR; user must be authorised (SGM527) |
| Course Unit | Required; must exist in SGMCCUL1; course type must be 'D' (Demand); must have fee record |
| Student Number | Required; must exist in SSTMST; must not be terminated; member must be active |
| Validity Date | Required; DDMMYYYY format; must be >= system date |
| Student Lock | Student must not be locked by another terminal (SSTLCK, ECMLCK) |

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | School user, minimum level 1 (SGM580) |
| School selection | SGM527 school authority check |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| On Demand Class Master | SGMCLM | Update (write, update) | Class number |
| Work File | WRKSST | Update (write, delete) | Per-session member |
| Student Lock | SSTLCK | Update (write, delete) | Student number |
| Member Lock | ECMLCK | Update (write, delete) | Member number |
| Student Master | SSTMST | Update (clear quit date if rejoin) | Student number |
| Course Unit Master L1 | SGMCCUL1 | Read | Course short name |
| Course Master | SGMCCT | Read | Course code |
| Course Unit Extension | SGMCUE | Read | Lesson count + validity |
| Course Unit Fee | SGMCUF | Read | Fee by unit, school, date |
| Member Profile | ECMMBR | Read | Member number |
| Customer ID | MKTCIDL1 | Read | Member reference |
| Options | OPTIONS | Read | Receipt sequence (8241) |
| School-User Allocation | SCHUALL1 | Read | User + school |
| Store Reference | TBLSTR | Read | School name |
| Screen Control | MENUCTL | Read | Record 1 |
| User Profile | MENUPRF | Read | User ID |

---

## Section 9: Error Messages

| Error | Message |
|---|---|
| ERR 01 | School number must be entered. |
| ERR 02 | School number must be valid school number. |
| ERR 03 | You are not authorised to access this school. |
| ERR 04 | Course unit short name must be entered. |
| ERR 05 | Course unit does not exist in course unit master. |
| ERR 06 | Course code does not exist in course master. |
| ERR 07 | This is not demand course, not allow to register. |
| ERR 08 | Validity Date From must be in DDMMYYYY format. |
| ERR 09 | Course unit fee does not exist. |
| ERR 10 | "PAYMENT/MOVEMENT/REGISTRATION IN PROCESS", Please Check! |
| ERR 11 | This student is not a valid member. |
| ERR 12 | Student record in used by [terminal]. Please check! |
| ERR 13 | On demand course registration for class# [n] completed. |
| ERR 14 | Student had TERMINATED, please create NEW student rec by Cmd04. |
| ERR 15 | Student Number must be entered. |
| ERR 16 | Student Number is not valid. |
| ERR 17 | Please 'Y' or 'N' for card printing. |
| ERR 18 | Error in creating invoice, please check. |
| ERR 19 | Member is inactive, not allow to register class. |
| ERR 20 | On demand course unit does not exist. |
| ERR 21 | Validity Date From must be >= System Date. |

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |
| MBRGET | Work file member generation | Not confirmed in BIBASSRC |
| ADDMBR | Add member to work file | Not confirmed in BIBASSRC |
| ZAPMBR | Clear/delete work file member | Not confirmed in BIBASSRC |
| SEN501JQ | Background enrolment processing | Available |
| SST739CL | Card printing | Available |
| SPM050CL | Registration confirmation slip | Available |
| SPM037CL | Invoice creation | Available |
| ECM615CL | E-commerce profile reactivation | Available |
| SGM527 | School authority check | Available |
| SGM526 | School search | Available |
| SGM662 | Course unit search | Available |
| ECM611 | Member/student search | Available |
| SST500 | Add/enquire student master | Available |
| ARR004 | Name formatting | Available |
| MENU16 | Job queue lookup | Available |
| GETALP | Numeric to alpha conversion | Available |
| DAT507 / DAT508 | Date utilities | Available (CTLSRC) |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| MBRGET / ADDMBR / ZAPMBR not confirmed in BIBASSRC | Work file session management programs may be in unknown library |
| Full RPG source not fully analysed beyond line 920 | Complete validation and processing steps for all 21 error conditions not all traced |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
