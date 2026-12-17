# Complete Functional Specification -- Print Payment Statement Full Address

**Program:** SPM249 / SPM249CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Print Payment Statement Full Address function allows school payment staff to re-print a student payment statement that includes the student's full address. The user enters a transaction number, optionally schedules the print, and the statement is submitted as a background batch job. This function was introduced in September 2023 as an enhancement to the standard statement re-print.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM249CL] --> B[Display selection screen via SPM249]
    B --> C{User action}
    C -->|Cancel CANCOD=KA| Z[End - no print]
    C -->|Confirm| D[Retrieve batch queue from MENU16 option 8228]
    D --> E{Run Date provided}
    E -->|Scheduled| F[Submit SPM250JQ with scheduled date and time]
    E -->|Immediate| G[Submit SPM250JQ immediately]
    F --> H[Display confirmation via MSGJOBQ job PymtState]
    G --> H
    H --> Z2[End]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM249CL | CLP | Entry point; handles screen call and job submission |
| SPM249 | RPG | Selection screen display and parameter collection |
| SPM250JQ | RPG | Batch payment statement with full address print program |
| MENU16 | RPG | System option retrieval (batch queue name, option 8228) |
| MSGJOBQ | RPG | Job queue confirmation (job name 'PymtState') |

---

## 4. Parameters and Variables

| Variable | Type | Length | Description |
|---|---|---|---|
| WTNUM | Decimal | 8,0 | Transaction number identifying the payment statement |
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
4. Job name and program for submission: SPM250JQ (receives transaction number only).
5. MSGJOBQ is called with job name 'PymtState' to confirm the submission.

---

## 7. Differences from Standard Payment Statement Re-Print (SPM779)

| Feature | SPM779 | SPM249 |
|---|---|---|
| Written | Jun 2004 | Sep 2023 |
| Batch program | SPM780J1 | SPM250JQ |
| Parameters to batch | WTNUM, WTRNM, WFPAG, WTPAG | WTNUM only |
| Page range selection | Yes | No |
| Full address printing | No | Yes |

---

## 8. Error Handling

| Condition | Behaviour |
|---|---|
| User cancels at selection screen (CANCOD = KA) | Program ends without submitting |

---

## 9. Related Reports

| Report Program | Description |
|---|---|
| SPM250JQ | Payment Statement with Full Address batch print program |
