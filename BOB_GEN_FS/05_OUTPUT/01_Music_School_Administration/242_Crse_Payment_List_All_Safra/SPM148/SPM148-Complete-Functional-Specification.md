# Complete Functional Specification -- Course Payment List For All/Safra Member

**Program:** SPM148 / SPM148CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Course Payment List For All/Safra Member function generates a printed listing of course payments for all students or Safra member students within a year-month range and as-at date. It supports multi-school reporting and an optional download output. The report requires authorisation and is submitted as a background batch job.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM148CL] --> B[SGM580 authorisation check]
    B --> C{Authorised}
    C -->|No| Z[End - access denied]
    C -->|Yes| D[Allocate work file member via MBRGET and ADDMBR]
    D --> E[Display selection screen via SPM148]
    E --> F{User action}
    F -->|KA Cancel| G[Remove work file override and release member]
    G --> Z2[End]
    F -->|Confirm| H[Retrieve batch queue from MENU16 option 8228]
    H --> I{Run Date and Time entered}
    I -->|Scheduled| J[Submit SPM149JQ with scheduled date and time]
    I -->|Immediate| K[Submit SPM149JQ immediately]
    J --> L[Display confirmation via MSGJOBQ]
    K --> L
    L --> Z3[End]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM148CL | CLP | Entry point; auth, work file management, screen call, job submission |
| SGM580 | RPG | User authorisation validation |
| MBRGET | RPG | Allocates unique work file member name |
| ADDMBR | RPG | Registers member in WRKDLC work file |
| ZAPMBR | RPG | Releases work file member on cancel |
| SPM148 | RPG | Selection screen display and parameter collection |
| SPM149JQ | RPG | Batch report generation (course payment list) |
| MENU16 | RPG | System option retrieval (batch queue name, option 8228) |
| MSGJOBQ | RPG | Job queue confirmation message display |
| WRKDLC | Physical file | Temporary work file for concurrent session safety |

---

## 4. Parameters and Variables

| Variable | Type | Length | Description |
|---|---|---|---|
| MTRNUM | Character | 1 | Multi-school flag (controls school scope) |
| WSYMTY | Character | 1 | Student type filter (All or Safra members) |
| WDWNYN | Character | 1 | Download flag (Y = generate download as well) |
| FRYM | Decimal | 6,0 | From Year-Month (YYYYMM format) |
| TOYM | Decimal | 6,0 | To Year-Month (YYYYMM format) |
| ASDT | Decimal | 8,0 | As-at date (YYYYMMDD format) |
| XRUNDT | Decimal | 6,0 | Scheduled run date (optional) |
| XRUNTM | Decimal | 6,0 | Scheduled run time (optional) |
| MBR1 | Character | 8 | Unique work file member name |
| JOBQ | Character | 10 | Batch queue name (retrieved from MENU16) |
| INNBR | Decimal | 5,0 | School number (from authorisation) |
| CANCOD | Character | 2 | Authorisation result code |
| KEY1 | Character | 2 | User exit key (KA = cancel) |

---

## 5. Authorisation

- Entry program: SGM580
- Module type: SCH (School)
- Minimum access level: 1
- If CANCOD returns other than 'OK', the program ends immediately.

---

## 6. Work File Handling

| Step | Program | Action |
|---|---|---|
| Startup | MBRGET | Obtain unique member name |
| Startup | ADDMBR | Register member in WRKDLC |
| Running | OVRDBF | Override WRKDLC to use the allocated member |
| Cancel exit | DLTOVR + ZAPMBR | Remove override and release member |

---

## 7. Batch Submission Logic

1. MENU16 is called with option code 8228 to retrieve the target batch queue name.
2. If XRUNDT and XRUNTM are both non-zero, the job is submitted with a scheduled date and time.
3. If either is zero, the job is submitted immediately.
4. Job name and program for submission: SPM149JQ.
5. SPM149JQ receives: MTRNUM, WSYMTY, WDWNYN, FRYMC, TOYMC, ASDTC, MBR1.
6. MSGJOBQ is called to confirm the submission.

---

## 8. Error Handling

| Condition | Behaviour |
|---|---|
| User not authorised (CANCOD not OK) | Program ends immediately |
| User cancels at selection screen (KEY1 = KA) | Work file released, program ends |

---

## 9. Related Reports

| Report Program | Description |
|---|---|
| SPM149JQ | Course Payment List All/Safra batch report |
