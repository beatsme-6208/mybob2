# Complete Functional Specification -- GIRO Account Confirmation

**Program:** SPM745 / SPM745CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The GIRO Account Confirmation function enables authorised school payment staff to review and confirm pending GIRO account applications for students within their school.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM745CL] --> B[SGM580 authorisation check]
    B --> C{Authorised}
    C -->|No| Z[End - access denied]
    C -->|Yes| D[Launch interactive confirmation via SPM745 with school number]
    D --> Z2[End on user exit]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM745CL | CLP | Entry point; handles authorisation and launches confirmation |
| SGM580 | RPG | User authorisation validation |
| SPM745 | RPG | Interactive GIRO account confirmation subfile |

---

## 4. Parameters

| Variable | Type | Length | Description |
|---|---|---|---|
| INNBR | Decimal | 5,0 | School number (from authorisation, passed to SPM745) |
| CANCOD | Character | 2 | Authorisation result code (OK = authorised) |

---

## 5. Authorisation

- Entry program: SGM580 | Module: SCH | Minimum access level: 1
