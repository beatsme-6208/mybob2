# Complete Functional Specification -- Batch Upload eDDA From IDEAL

**Program:** SPM887 / SPM887CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Batch Upload eDDA From IDEAL function processes the return file from the IDEAL bank system for electronic Direct Debit Authorisation (eDDA). The user enters the eDDA creation date and the system processes the uploaded records. No authorisation check and no batch submission are involved.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM887CL] --> B[Display eDDA date input screen via SPM887]
    B --> C{User action}
    C -->|Cancel CANCOD set| Z[End - no processing]
    C -->|Confirm| D[SPM887 processes eDDA return file for IDATE]
    D --> Z2[End]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM887CL | CLP | Entry point; minimal wrapper; declares variables and calls SPM887 |
| SPM887 | RPG | Interactive eDDA upload and processing program |

---

## 4. Parameters and Variables

| Variable | Type | Length | Description |
|---|---|---|---|
| IDATE | Decimal | 8,0 | eDDA creation date from IDEAL return file |
| IDATEC | Character | 8 | Character conversion of IDATE |
| CANCOD | Character | 2 | User exit/cancel code |

Note: MENU16 batch queue variables (RUNQ, CTLQS, etc.) are declared in the CLP but are not used. No batch job is submitted by this program.

---

## 5. Authorisation

- No SGM580 authorisation check is performed.
- Access is controlled by menu-level authority only.

---

## 6. Processing

- SPM887CL calls SPM887 with only IDATE and CANCOD.
- SPM887 handles all display, validation, and eDDA processing internally.
- If the user cancels, CANCOD is set and the program ends without processing.
- No SBMJOB command is issued — all processing occurs within SPM887 interactively.

---

## 7. Error Handling

| Condition | Behaviour |
|---|---|
| User cancels at input screen | CANCOD set, program ends without processing |
