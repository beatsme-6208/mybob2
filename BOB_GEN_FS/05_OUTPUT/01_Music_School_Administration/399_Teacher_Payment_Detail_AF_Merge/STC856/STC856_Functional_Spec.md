# Functional Specification — STC856 Teacher Payment Detail AF Merge

**Document Type:** Functional Specification  
**Module:** STC856  
**Menu Title:** Teacher Payment Detail A/F Merge  
**Menu Number:** S399  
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

STC856 provides a minimal interactive print prompt for the **Teacher Payment Details (STCTCL) Listing**. The module allows Payroll Administrators to enter a Payroll Year/Month, validates that the period is not in the future, and submits a background print job (STC562JQ) to generate the payment detail listing.

**In Scope:**
- Print prompt with Payroll Year/Month entry
- Application-level authority check
- Future-month validation
- Background job submission (STC562JQ)
- Job-queue notification

**Out of Scope:**
- Actual report generation (handled by the batch job STC562JQ)
- Payroll calculation or adjustment

---

## 2. System Context

### 2.1 Module Information

| Attribute | Value |
|-----------|-------|
| Program Name | STC856 (RPG), STC856CL (CL) |
| Display File | STC856FM |
| Calling Menu | S399 |
| Authority Check | SGM580 (SCH, level 1) |
| Menu Key | MENU16 — 8228 |
| Batch Job | STC562JQ |

### 2.2 User Roles

| Role | Access |
|------|--------|
| Payroll Administrator | Full access — enter prompt and submit job |
| Unauthorised User | Denied entry at SGM580 check |

---

## 3. Screen Specifications

### 3.1 SCRN1 — Print Teacher Payment Details

**Screen Title:** `Print Teacher Payment Details - STCTCL`

#### Input Fields

| Field | Label | Length | Type | Description |
|-------|-------|--------|------|-------------|
| PYYMM | Payroll Year/Month | 6 | Numeric | Target payroll period in YYYYMM format |

#### Display Behaviour
- The Payroll Year/Month field is blank on entry.
- If the entered value is a future month, an error is shown inline and the user must correct it.
- After a successful submission, the user is returned to the menu.

#### Function Keys

| Key | Label | Action |
|-----|-------|--------|
| F1 | Return | Exit to calling menu without submitting |
| F7 | Accept | Validate and submit print job |

---

## 4. Processing Logic

### 4.1 Entry and Authorisation

1. STC856CL calls SGM580 with application `SCH`, level `1`.
2. If authority check fails, the user is returned to the menu.
3. If authority check passes, MENU16 validates menu option key `8228`.
4. STC856CL calls STC856 (RPG interactive program) passing PYYMM, KEY1.

### 4.2 F7 Accept — Validation

| Step | Validation | Error on Fail |
|------|-----------|---------------|
| 1 | PYYMM not a future month | Error 01 |

This is the only validation performed in STC856. No blank or format checks are applied by the RPG program.

If the validation fails, the error is displayed on screen and the user is returned to SCRN1 for correction.

### 4.3 Job Submission

1. If the future-month check passes, STC856CL submits **STC562JQ** as a background batch job with parameter:
   - `PYYMMC` — Payroll Year/Month (character form)
2. MSGJOBQ is called to send a job-queue notification message referencing `STC562JQ`.
3. The user is returned to the calling menu.

### 4.4 F1 Return

Pressing F1 exits without submitting a job and returns the user to the calling menu.

---

## 5. Integration and Dependencies

| Program / File | Type | Purpose |
|----------------|------|---------|
| SGM580 | Program | Application-level authority check |
| MENU16 | Program | Menu option key validation (8228) |
| STC562JQ | Batch Job | Print job submitted upon acceptance |
| MSGJOBQ | Program | Job-queue submission notification |

---

## 6. Data Files

No physical or logical database files are directly accessed by STC856 or STC856CL during the interactive prompt session. All data access is handled by the batch print job STC562JQ.

---

## 7. Error Handling

| Code | Field | Message Text | Action |
|------|-------|-------------|--------|
| 01 | PYYMM | Future payroll month — cannot print | Return to SCRN1 |

---

## 8. Business Rules

| Rule ID | Description |
|---------|-------------|
| BR-STC856-001 | Payroll Year/Month must not be a future month |
| BR-STC856-002 | No blank or format validation is performed by the RPG program |
| BR-STC856-003 | Print job STC562JQ is submitted as background job; user notified via MSGJOBQ |

---

## 9. Diagrams

### 9.1 Process Flow

```mermaid
flowchart TD
    A([Start: User Opens STC856]) --> B[SGM580 Authority Check]
    B -->|Fail| Z1([Denied: Return to Menu])
    B -->|Pass| C[Display SCRN1\nPrint Teacher Payment Details]
    C --> D{User Action}
    D -->|F1 Return| Z2([Exit to Menu])
    D -->|F7 Accept| E[Validate PYYMM — not future month]
    E -->|Future| F[Error 01 — Return to SCRN1]
    F --> C
    E -->|Not Future| G[Submit STC562JQ]
    G --> H[MSGJOBQ Notify User]
    H --> Z3([Return to Menu])
```

### 9.2 Entity Relationship Diagram

```mermaid
erDiagram
    PrintPrompt_STC856 {
        string PAYROLL_YM
    }

    PrintJob_STC562JQ {
        string JOB_NAME
        string PAYROLL_YM
    }

    PrintPrompt_STC856 ||--o| PrintJob_STC562JQ : "submits on valid input"
```

### 9.3 Call Hierarchy

```mermaid
flowchart LR
    STC856CL --> SGM580
    STC856CL --> STC856
    STC856CL --> MENU16
    STC856CL --> SBMJOB_STC562JQ[SBMJOB → STC562JQ]
    STC856CL --> MSGJOBQ
```

### 9.4 Component Graph

```mermaid
graph TD
    UI[SCRN1 Print Prompt\nSTC856FM]
    CL[CL Controller\nSTC856CL]
    RPG[RPG Interactive\nSTC856]
    AUTH[Authority Check\nSGM580]
    MENUV[Menu Validation\nMENU16]
    BATCH[Print Job\nSTC562JQ]
    NOTIFY[Job Notification\nMSGJOBQ]

    CL --> AUTH
    CL --> RPG
    CL --> MENUV
    RPG --> UI
    CL --> BATCH
    CL --> NOTIFY
```

---

## Appendix A — Function Key Summary

| Key | Screen | Action |
|-----|--------|--------|
| F1 | SCRN1 | Return to menu |
| F7 | SCRN1 | Accept — validate and submit print job |

---

## Appendix E — User Stories

### US-STC856-001 — Access the Print Prompt

**As a** Payroll Administrator,  
**I want to** open the Teacher Payment Details print prompt,  
**So that** I can initiate the listing for a specific payroll period.

**Acceptance Criteria:**
- AC1: The system verifies the user holds application-level authority before displaying the screen.
- AC2: Users without authority are redirected to the menu without accessing the screen.
- AC3: The Payroll Year/Month field is blank on entry.

---

### US-STC856-002 — Enter Payroll Year/Month

**As a** Payroll Administrator,  
**I want to** enter a Payroll Year/Month,  
**So that** I can specify which period's payment details are printed.

**Acceptance Criteria:**
- AC1: The field accepts a six-digit year-month value.
- AC2: If a future month, the system displays an error and does not proceed.
- AC3: If not a future month, the system proceeds to submit the print job.

---

### US-STC856-003 — Submit Print Job

**As a** Payroll Administrator,  
**I want to** press F7 to submit the print job,  
**So that** the listing is generated in the background.

**Acceptance Criteria:**
- AC1: F7 applies the future-month validation.
- AC2: On pass, STC562JQ is submitted as background batch job.
- AC3: User receives job-queue notification.
- AC4: System returns to menu after submission.

---

### US-STC856-004 — Return to Menu

**As a** Payroll Administrator,  
**I want to** press F1 to cancel,  
**So that** I can exit without submitting.

**Acceptance Criteria:**
- AC1: F1 exits to menu without submitting.
