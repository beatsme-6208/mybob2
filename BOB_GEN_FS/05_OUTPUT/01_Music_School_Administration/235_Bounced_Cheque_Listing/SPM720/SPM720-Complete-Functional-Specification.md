# Complete Functional Specification -- Bounced Cheque Listing

**Program:** SPM720 / SPM720CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Bounced Cheque Listing function allows school payment staff to generate a printed report of all bounced cheque transactions recorded within a chosen date range. The report is produced as a background batch job, with the option to schedule it for a later time. No authorisation check is applied; access is controlled at the menu level.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM720CL] --> B[Display selection screen via SPM720]
    B --> C{User action}
    C -->|F1 Return| Z[End - no report]
    C -->|F7 Accept Print| D[Retrieve batch queue from MENU16 option 8228]
    D --> E{Run Date and Time entered}
    E -->|Scheduled| F[Submit SPM721JQ at scheduled date and time]
    E -->|Immediate| G[Submit SPM721JQ immediately]
    F --> H[Display job queue confirmation via MSGJOBQ]
    G --> H
    H --> Z2[End]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM720CL | CLP | Entry point; handles screen call and job submission |
| SPM720 | RPG | Selection screen display and date/time parameter collection |
| SPM721JQ | RPG | Batch report generation (bounced cheque listing) |
| MENU16 | RPG | System option retrieval (batch queue name, option 8228) |
| MSGJOBQ | RPG | Job queue confirmation message display |

---

## 4. Parameters and Variables

| Variable | Type | Length | Description |
|---|---|---|---|
| FRDT | Decimal | 8,0 | From Date (cheque bounce period start) |
| TODT | Decimal | 8,0 | To Date (cheque bounce period end) |
| XRUNDT | Decimal | 6,0 | Scheduled run date (optional) |
| XRUNTM | Decimal | 6,0 | Scheduled run time (optional) |
| JOBQ | Character | 10 | Batch queue name (retrieved from MENU16) |
| KEY1 | Character | 2 | User exit key (KA = cancel) |

---

## 5. Authorisation

- No SGM580 authorisation check is performed.
- Access is controlled by menu-level authority only.

---

## 6. Batch Submission Logic

1. MENU16 is called with option code 8228 to retrieve the target batch queue name.
2. If XRUNDT and XRUNTM are both non-zero, the job is submitted with a scheduled date and time.
3. If either is zero, the job is submitted immediately.
4. Job name and program for submission: SPM721JQ.
5. MSGJOBQ is called to confirm the submission.

---

## 7. Error Handling

| Condition | Behaviour |
|---|---|
| User presses F1 (KEY1 = KA) | Program ends without submitting |

---

## 8. Related Reports

| Report Program | Description |
|---|---|
| SPM721JQ | Bounced Cheque Listing (batch) |
