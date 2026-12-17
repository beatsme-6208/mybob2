# Complete Functional Specification -- School Refund Transaction Listing

**Program:** SPM859 / SPM859CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The School Refund Transaction Listing function allows school payment staff to generate a printed report of refund transactions within a chosen date range, with optional filtering by transaction type. A temporary work file ensures concurrent user safety. The report is submitted as a background batch job with optional scheduling.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM859CL] --> B[Allocate work file member via MBRGET and ADDMBR]
    B --> C[Display selection screen via SPM859]
    C --> D{User action}
    D -->|Cancel CANCOD=KA| E[Release work file via ZAPMBR]
    E --> Z[End - no report]
    D -->|Confirm| F[Retrieve batch queue from MENU16 option 8228]
    F --> G{Run Date provided}
    G -->|Scheduled| H[Submit SPM860JQ with scheduled date and time]
    G -->|Immediate| I[Submit SPM860JQ immediately]
    H --> J[Display job queue confirmation via MSGJOBQ]
    I --> J
    J --> K[Remove file overrides DLTOVR]
    K --> Z2[End]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM859CL | CLP | Entry point; work file management, screen call, and job submission |
| MBRGET | RPG | Allocates unique work file member name |
| ADDMBR | RPG | Registers member in WRKDLC work file |
| ZAPMBR | RPG | Releases work file member on cancel |
| SPM859 | RPG | Selection screen display and parameter collection |
| SPM860JQ | RPG | Batch report generation (school refund transaction listing) |
| MENU16 | RPG | System option retrieval (batch queue name, option 8228) |
| MSGJOBQ | RPG | Job queue confirmation message display |
| WRKDLC | Physical file | Temporary work file for concurrent session safety |

---

## 4. Parameters and Variables

| Variable | Type | Length | Description |
|---|---|---|---|
| FRDT | Decimal | 8,0 | From Date (refund period start) |
| TODT | Decimal | 8,0 | To Date (refund period end) |
| TYP | Character | 1 | Transaction type filter |
| XRUNDT | Decimal | 6,0 | Scheduled run date (optional; 0 = immediate) |
| XRUNTM | Decimal | 6,0 | Scheduled run time (optional) |
| MBR1 | Character | 8 | Unique work file member name |
| RUNQ | Character | 8 | Batch queue name (retrieved from MENU16) |
| CANCOD | Character | 2 | User exit code (KA = cancel) |

---

## 5. Authorisation

- No SGM580 authorisation check is performed.
- Access is controlled by menu-level authority only.

---

## 6. Work File Handling

| Step | Program | Action |
|---|---|---|
| Startup | MBRGET | Obtain unique member name |
| Startup | ADDMBR | Register member in WRKDLC |
| Running | OVRDBF | Override WRKDLC to use the allocated member |
| Cancel exit | ZAPMBR | Release (clean up) the work file member |
| Any exit | DLTOVR | Remove all file overrides |

---

## 7. Batch Submission Logic

1. MENU16 is called with option code 8228 to retrieve the target batch queue name.
2. If XRUNDT is non-zero, the job is submitted with a scheduled date and time.
3. If XRUNDT is zero, the job is submitted immediately.
4. Job program for submission: SPM860JQ (receives FRDTC, TODTC, TYP, MBR1).
5. MSGJOBQ is called to confirm the submission.

---

## 8. Error Handling

| Condition | Behaviour |
|---|---|
| User cancels at selection screen (CANCOD = KA) | Work file released, program ends |
| Program exits normally after submission | DLTOVR removes all overrides |

---

## 9. Related Reports

| Report Program | Description |
|---|---|
| SPM860JQ | School Refund Transaction Listing (batch) |
