# Complete Functional Specification -- Print GIRO Application Forms

**Program:** SPM750 / SPM750CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Print GIRO Application Forms function allows authorised staff to print GIRO application forms for selected students from a subfile. Each selected entry triggers SPM746CL to print the form.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM750CL] --> B[SGM580 authorisation check]
    B --> C{Authorised}
    C -->|No| Z[End - access denied]
    C -->|Yes| D[Display GIRO application subfile via SPM750]
    D --> E[User selects records and exits]
    E --> Z2[End - SPM750 calls SPM746CL per selection internally]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM750CL | CLP | Entry point; auth, launches SPM750 |
| SGM580 | RPG | User authorisation |
| SPM750 | RPG | GIRO application subfile display and selection |
| SPM746CL | CLP | Prints individual GIRO application form |

---

## 4. Authorisation

- SGM580 | Module: SCH | Minimum level: 1
