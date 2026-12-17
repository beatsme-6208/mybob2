# Complete Functional Specification -- Print Payment Statement

**Program:** SPM779 / SPM779CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Print Payment Statement function allows school payment staff to re-print a student payment statement by entering the transaction number and an optional page range. The statement is submitted as a background batch print job with optional scheduling.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM779CL] --> B[Display selection screen via SPM779]
    B --> C{User action}
    C -->|Cancel CANCOD=KA| Z[End - no print]
    C -->|Confirm| D[Retrieve batch queue from MENU16 option 8228]
    D --> E{Run Date provided}
    E -->|Scheduled| F[Submit SPM780J1 with scheduled date and time]
    E -->|Immediate| G[Submit SPM780J1 immediately]
    F --> H[Display confirmation via MSGJOBQ job PymtState]
    G --> H
    H --> Z2[End]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM779CL | CLP | Entry point; handles screen call and job submission |
| SPM779 | RPG | Selection screen display and parameter collection |
| SPM780J1 | RPG | Batch payment statement print program |
| MENU16 | RPG | System option retrieval (batch queue name, option 8228) |
| MSGJOBQ | RPG | Job queue confirmation (job name 'PymtState') |

---

## 4. Parameters and Variables

| Variable | Type | Length | Description |
|---|---|---|---|
| WTNUM | Decimal | 8,0 | Transaction number identifying the payment statement |
| WTRNM | Decimal | 3,0 | Name reference for the statement (optional) |
| WFPAG | Decimal | 6,0 | From Page (start of page range; optional) |
| WTPAG | Decimal | 6,0 | To Page (end of page range; optional) |
| XRUNDT | Decimal | 6,0 | Scheduled run date (optional; 0 = immediate) |
| XRUNTM | Decimal | 6,0 | Scheduled run time (optional) |
| RUNQ | Character | 8 | Batch queue name (retrieved from MENU16) |
| CANCOD | Character | 2 | User exit code (KA = cancel) |

---

## 5. Authorisation

- No SGM580 authorisation check is performed.
- Access is controlled by menu-level authority only.

---

## 6. Batch Submission Logic

1. MENU16 is called with option code 8228 to retrieve the target batch queue name.
2. If XRUNDT is non-zero, the job is submitted with a scheduled date and time.
3. If XRUNDT is zero, the job is submitted immediately.
4. Job name and program for submission: SPM780J1.
5. MSGJOBQ is called with job name 'PymtState' to confirm the submission.

---

## 7. Error Handling

| Condition | Behaviour |
|---|---|
| User cancels at selection screen (CANCOD = KA) | Program ends without submitting |

---

## 8. Related Reports

| Report Program | Description |
|---|---|
| SPM780J1 | Payment Statement batch print program |
