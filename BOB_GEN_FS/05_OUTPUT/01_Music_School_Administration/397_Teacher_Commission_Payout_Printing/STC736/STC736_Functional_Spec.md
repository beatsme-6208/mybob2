# Functional Specification — STC736 Teacher Commission Payout Printing

**Document Type:** Functional Specification  
**Module:** STC736  
**Menu Title:** Teacher Commission Payout Printing  
**Menu Number:** S397  
**System:** Music School Administration  
**AS/400 Files Downloaded:** None  
**Last Updated:** 2026-12-17  
**Status:** Final  

---

## Table of Contents
1. [Purpose and Scope](#1-purpose-and-scope)
2. [System Context](#2-system-context)
3. [Screen Specifications](#3-screen-specifications)
4. [Processing Logic](#4-processing-logic)
5. [Integration and Dependencies](#5-integration-and-dependencies)
6. [Data Files](#6-data-files)
7. [Error Handling](#7-error-handling)
8. [Business Rules](#8-business-rules)
9. [Diagrams](#9-diagrams)
10. [Appendix A — Function Key Summary](#appendix-a--function-key-summary)
11. [Appendix E — User Stories](#appendix-e--user-stories)

---

## 1. Purpose and Scope

STC736 provides an interactive print prompt for the **Teacher Commission Payout Listing**. The module allows Payroll Administrators to specify a Payroll Year/Month and a School/Store, validates that HR has completed payroll processing for the selected period, and submits a background print job (STC737JQ) to produce the listing.

**In Scope:**
- Print prompt with Payroll Year/Month and School/Store entry
- Application-level and school-level authority checks
- HR merge completion validation via STCLPRL1
- Background job submission (STC737JQ)
- Job-queue notification

**Out of Scope:**
- Actual report generation (handled by STC737)
- Payroll calculation or adjustment

---

## 2. System Context

### 2.1 Module Information

| Attribute | Value |
|-----------|-------|
| Program Name | STC736 (RPG), STC736CL (CL) |
| Display File | STC736FM |
| Calling Menu | S397 |
| Authority Check | SGM580 (SCH, level 1) |
| Menu Key | MENU16 — 8228 |
| Batch Program | STC737 submitted as STC737JQ |

### 2.2 User Roles

| Role | Access |
|------|--------|
| Payroll Administrator | Full access — enter prompt and submit job |
| Unauthorised User | Denied entry at SGM580 check |

---

## 3. Screen Specifications

### 3.1 SCRN1 — Teacher Commission Payout Printing

**Screen Title:** `Teacher Commission Payout Printing`

#### Input Fields

| Field | Label | Length | Type | Description |
|-------|-------|--------|------|-------------|
| PYYMM | Payroll Year/Month | 6 | Numeric | Target payroll period in YYYYMM format |
| SCHOOL | School/Store | 4 | Character | School code for the listing |

#### Display Behaviour
- On entry, **School/Store** is pre-populated with the user's default school from SCHUALL1.
- Error messages are shown inline adjacent to the offending field.
- After a successful submission, the screen is cleared and the user is returned to the menu.

#### Function Keys

| Key | Label | Action |
|-----|-------|--------|
| F1 | Return | Exit to calling menu without submitting |
| F2 | Search School | Open SGM526 school lookup |
| F7 | Accept | Validate all fields and submit print job |

---

## 4. Processing Logic

### 4.1 Entry and Authorisation

1. STC736CL calls SGM580 with application `SCH`, level `1`.
2. If authority check fails, the user is returned to the menu.
3. If authority check passes, MENU16 validates menu option key `8228`.
4. STC736CL calls STC736 (RPG interactive program) passing INNBR, PYYMM, STR#, KEY1.

### 4.2 Screen Initialisation

1. On first display, the School/Store field is read from SCHUALL1 using the logged-in user's identity.
2. PYYMM is left blank for the user to enter.

### 4.3 F7 Accept — Validation Sequence

Validation is performed in the following order:

| Step | Validation | Error on Fail |
|------|-----------|---------------|
| 1 | PYYMM not a future month | Error 01 |
| 2 | PYYMM valid YYYYMM format | Error 02 |
| 3 | PYYMM not blank | Error 03 |
| 4 | School not blank | Error 04 |
| 5 | SGM527 school authority check | Error 05 |
| 6 | (All Authorised Schools label) | Error 06 |
| 7 | School exists in TBLSTR | Error 07 |
| 8 | STCLPRL1 scan: status 'C' for school+PYYMM | Error 08 |

If any validation fails, the error is displayed on screen and the user is returned to SCRN1 for correction.

### 4.4 Job Submission

1. If all validations pass, STC736CL submits STC737 as batch job **STC737JQ** with parameters:
   - `PYYMMC` — Payroll Year/Month (character)
   - `STR#C` — School/Store code (character)
   - `INNBRC` — Installation number (character)
2. MSGJOBQ is called to send a job-queue notification message to the user confirming submission.
3. The user is returned to the calling menu.

### 4.5 F2 School Lookup

Pressing F2 suspends the current screen and calls SGM526 (school search). The selected school code is returned and placed in the School/Store field.

### 4.6 F1 Return

Pressing F1 exits without submitting a job and returns the user to the calling menu.

---

## 5. Integration and Dependencies

| Program / File | Type | Purpose |
|----------------|------|---------|
| SGM580 | Program | Application-level authority check |
| MENU16 | Program | Menu option key validation (8228) |
| SCHUALL1 | Logical File | Retrieve user's default school |
| SGM526 | Program | Interactive school lookup (F2) |
| SGM527 | Program | School-level authority check |
| TBLSTR | Physical File | School/Store master — validate school existence |
| STCLPRL1 | Logical File | Teacher payroll — HR merge completion check |
| STC737 | Program | Print program (batch, submitted as STC737JQ) |
| MSGJOBQ | Program | Job-queue submission notification |

---

## 6. Data Files

| File | Access | Key | Usage |
|------|--------|-----|-------|
| SCHUALL1 | Read | User ID | Default school for logged-in user |
| TBLSTR | Read | School Code | Validate school exists |
| STCLPRL1 | Read | School + PYYMM | Validate HR completion (status 'C') |

---

## 7. Error Handling

| Code | Field | Message Text | Action |
|------|-------|-------------|--------|
| 01 | PYYMM | Future payroll month — cannot print | Return to SCRN1 |
| 02 | PYYMM | Invalid YYYYMM format | Return to SCRN1 |
| 03 | PYYMM | Payroll Year/Month cannot be blank | Return to SCRN1 |
| 04 | School | School/Store cannot be blank | Return to SCRN1 |
| 05 | School | Not authorised for this school | Return to SCRN1 |
| 06 | School | All Authorised Schools (informational) | Return to SCRN1 |
| 07 | School | School/Store does not exist | Return to SCRN1 |
| 08 | School | Teacher payroll not processed by HR yet | Return to SCRN1 |

---

## 8. Business Rules

| Rule ID | Description |
|---------|-------------|
| BR-STC736-001 | Payroll Year/Month must not be blank |
| BR-STC736-002 | Payroll Year/Month must not be a future month |
| BR-STC736-003 | Payroll Year/Month must be a valid YYYYMM format |
| BR-STC736-004 | School/Store must not be blank |
| BR-STC736-005 | Default school pre-filled from user profile (SCHUALL1) |
| BR-STC736-006 | School must exist in school/store master (TBLSTR) |
| BR-STC736-007 | User must hold authority for the selected school (SGM527) |
| BR-STC736-008 | HR must have completed teacher payroll (STCLPRL1 status 'C') before printing |
| BR-STC736-009 | Print job submitted as background job STC737JQ; user notified via MSGJOBQ |

---

## 9. Diagrams

### 9.1 Process Flow

```mermaid
flowchart TD
    A([Start: User Opens STC736]) --> B[SGM580 Authority Check]
    B -->|Fail| Z1([Denied: Return to Menu])
    B -->|Pass| C[Display SCRN1\nPre-fill school from SCHUALL1]
    C --> D{User Action}
    D -->|F1 Return| Z2([Exit to Menu])
    D -->|F2 Search| E[SGM526 School Lookup]
    E --> C
    D -->|F7 Accept| F[Validate PYYMM]
    F -->|Blank/Future/Invalid| G[Show Error — Return to SCRN1]
    G --> C
    F -->|Valid| H[Validate School Not Blank]
    H -->|Blank| G
    H -->|Not Blank| I[Validate School in TBLSTR]
    I -->|Not Found| G
    I -->|Found| J[SGM527 School Authority Check]
    J -->|Not Authorised| G
    J -->|Authorised| K[Scan STCLPRL1 for Status C]
    K -->|Not Found| G2[Error 08: HR not processed]
    G2 --> C
    K -->|Found| L[Submit STC737JQ]
    L --> M[MSGJOBQ Notify User]
    M --> Z3([Return to Menu])
```

### 9.2 Entity Relationship Diagram

```mermaid
erDiagram
    UserProfile_SCHUALL1 {
        string USER_ID PK
        string DEFAULT_SCHOOL
    }

    SchoolStore_TBLSTR {
        string SCHOOL_CODE PK
        string SCHOOL_NAME
        string SCHOOL_TYPE
    }

    TeacherPayroll_STCLPRL1 {
        string SCHOOL_CODE PK
        string PAYROLL_YM PK
        string STATUS
        decimal TOTAL_AMOUNT
    }

    PrintJob_STC737JQ {
        string JOB_NAME
        string PAYROLL_YM
        string SCHOOL_CODE
        string INSTALL_NBR
    }

    UserProfile_SCHUALL1 ||--o{ SchoolStore_TBLSTR : "default school"
    SchoolStore_TBLSTR ||--o{ TeacherPayroll_STCLPRL1 : "has payroll records"
    TeacherPayroll_STCLPRL1 ||--o| PrintJob_STC737JQ : "triggers print on status C"
```

### 9.3 Call Hierarchy

```mermaid
flowchart LR
    STC736CL --> SGM580
    STC736CL --> STC736
    STC736CL --> MENU16
    STC736 --> SCHUALL1[(SCHUALL1)]
    STC736 --> SGM526
    STC736 --> SGM527
    STC736 --> TBLSTR[(TBLSTR)]
    STC736 --> STCLPRL1[(STCLPRL1)]
    STC736CL --> SBMJOB_STC737JQ[SBMJOB → STC737JQ]
    STC736CL --> MSGJOBQ
```

### 9.4 Component Graph

```mermaid
graph TD
    UI[SCRN1 Print Prompt\nSTC736FM]
    CL[CL Controller\nSTC736CL]
    RPG[RPG Interactive\nSTC736]
    AUTH[Authority Check\nSGM580]
    MENUV[Menu Validation\nMENU16]
    SCHOOL[School Lookup\nSGM526]
    SCHOOLAUTH[School Authority\nSGM527]
    SCHOOLMAST[(School Master\nTBLSTR)]
    USRDEF[(User Default School\nSCHUALL1)]
    PAYROLL[(Teacher Payroll\nSTCLPRL1)]
    BATCH[Print Job\nSTC737JQ]
    NOTIFY[Job Notification\nMSGJOBQ]

    CL --> AUTH
    CL --> RPG
    CL --> MENUV
    RPG --> UI
    RPG --> USRDEF
    RPG --> SCHOOL
    RPG --> SCHOOLAUTH
    RPG --> SCHOOLMAST
    RPG --> PAYROLL
    CL --> BATCH
    CL --> NOTIFY
```

---

## Appendix A — Function Key Summary

| Key | Screen | Action |
|-----|--------|--------|
| F1 | SCRN1 | Return to menu |
| F2 | SCRN1 | Open school lookup (SGM526) |
| F7 | SCRN1 | Accept — validate and submit print job |

---

## Appendix E — User Stories

### US-STC736-001 — Access the Print Prompt

**As a** Payroll Administrator,  
**I want to** open the Teacher Commission Payout Printing screen,  
**So that** I can initiate the listing for a specific payroll period and school.

**Acceptance Criteria:**
- AC1: The system verifies the user holds application-level authority before displaying the screen.
- AC2: Users without authority are redirected to the menu without accessing the screen.
- AC3: The Payroll Year/Month field is blank on entry.
- AC4: The School/Store field is pre-filled with the user's default school from their profile.

---

### US-STC736-002 — Enter Payroll Year/Month

**As a** Payroll Administrator,  
**I want to** enter a Payroll Year/Month,  
**So that** I can specify the payroll period for the listing.

**Acceptance Criteria:**
- AC1: The field accepts a six-digit year-month value (YYYYMM format).
- AC2: If blank, the system displays an error and does not proceed.
- AC3: If invalid format, the system displays an error and does not proceed.
- AC4: If a future month, the system displays an error and does not proceed.

---

### US-STC736-003 — Search for a School

**As a** Payroll Administrator,  
**I want to** use F2 to search for a school code,  
**So that** I can find and select the correct school.

**Acceptance Criteria:**
- AC1: Pressing F2 opens SGM526.
- AC2: Selecting a school populates the School/Store field.

---

### US-STC736-004 — Enter School/Store

**As a** Payroll Administrator,  
**I want to** specify a school or store code,  
**So that** the listing is printed for the correct organisational unit.

**Acceptance Criteria:**
- AC1: Blank school displays error.
- AC2: Non-existent school displays error.
- AC3: Unauthorised school displays error.

---

### US-STC736-005 — HR Payroll Completion Check

**As a** Payroll Administrator,  
**I want to** be informed if HR has not completed payroll processing,  
**So that** I do not print an incomplete listing.

**Acceptance Criteria:**
- AC1: System checks STCLPRL1 for confirmed record (status 'C').
- AC2: If not found, blocks submission with Error 08 message.
- AC3: If found, proceeds to submit job.

---

### US-STC736-006 — Submit Print Job

**As a** Payroll Administrator,  
**I want to** press F7 to submit the print job,  
**So that** the listing is generated in the background.

**Acceptance Criteria:**
- AC1: F7 triggers all validations.
- AC2: On pass, STC737 is submitted as STC737JQ.
- AC3: User receives job-queue notification.
- AC4: System returns to menu after submission.

---

### US-STC736-007 — Return to Menu

**As a** Payroll Administrator,  
**I want to** press F1 to cancel,  
**So that** I can exit without submitting.

**Acceptance Criteria:**
- AC1: F1 exits to menu without submitting.
