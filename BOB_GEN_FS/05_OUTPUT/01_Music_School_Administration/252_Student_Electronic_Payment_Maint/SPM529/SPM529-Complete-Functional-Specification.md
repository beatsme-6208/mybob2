# Complete Functional Specification -- Student Electronic Payment Maintenance

**Program:** SPM529 / SPM529CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Student Electronic Payment Maintenance function enables authorised school payment staff to manage electronic payment records for students within their school.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM529CL] --> B[SGM580 authorisation check]
    B --> C{Authorised}
    C -->|No| Z[End - access denied]
    C -->|Yes| D[Launch interactive maintenance via SPM529 with school number]
    D --> Z2[End on user exit]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM529CL | CLP | Entry point; handles authorisation and launches maintenance |
| SGM580 | RPG | User authorisation validation |
| SPM529 | RPG | Interactive student electronic payment maintenance |

---

## 4. Authorisation

- Entry program: SGM580 | Module: SCH | Minimum access level: 1
