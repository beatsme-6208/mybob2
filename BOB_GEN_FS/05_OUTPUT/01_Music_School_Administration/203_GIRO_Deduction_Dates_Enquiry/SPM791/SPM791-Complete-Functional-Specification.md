# Complete Functional Specification -- GIRO Deduction Dates Enquiry

**Program:** SPM791 (Controller: SPM791CL)  
**Menu Entry:** S No 203, Menu 17 -- GIRO Deduction Dates Enquiry  
**System:** Music School Administration -- GIRO Management  
**Type:** Interactive Enquiry (SGM580 authenticated)  
**Source Library:** BIBASSRC/SCSRC  
**Date:** December 2026

---

## 1. Overview

The GIRO Deduction Dates Enquiry (SPM791) allows authorised school users to view the scheduled GIRO deduction dates for their school. The program requires SGM580 authentication at minimum level 1.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM791CL] --> B[RTVUSRPRF -- get current user ID]
    B --> C[Call SGM580 auth: group=SCH, minlvl=1, pgm=SPM791]
    C --> D{CANCOD = 'OK'}
    D -->|No| E[Exit -- not authorised]
    D -->|Yes| F[Call SPM791 with INNBR]
    F --> G[Display GIRO deduction dates screen]
    G --> H{User action}
    H -->|F3 Exit| I[Return to menu]
    H -->|Roll Up/Down| G
```

---

## 3. Authentication

SGM580 is called with:
- Group: SCH (school user)
- Minimum level: 1
- Program name: 'SPM791'

Returns: INNBR, STRNUM, SPELVL, USRLVL, CANCOD.

---

## 4. Input Parameters to SPM791

| Parameter | Type | Description |
|---|---|---|
| &INNBR | DEC(5) | School internal number from SGM580 |

---

## 5. Screen Design (Inferred)

**Screen 1 -- GIRO Deduction Dates:**
- Lists scheduled deduction dates for the authenticated school
- Read-only display
- Roll Up/Down for pagination
- F3 to exit

---

## 6. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 authentication required: SCH group, minimum level 1 |
| BR-002 | If CANCOD not 'OK', program exits without displaying data |
| BR-003 | INNBR from SGM580 restricts data to the user's authorised school |
| BR-004 | Display is read-only -- no updates permitted |
| BR-005 | GIRO deduction dates are maintained by SPM500 (GIRO Schedule Date Table) |

---

## 7. Data Model

| Entity | Business Name | Access |
|---|---|---|
| GIRO Schedule Date Table | Scheduled deduction dates | Read-only |
| School User Master | User authentication data | Via SGM580 |

---

## 8. External Dependencies

| Dependency | Description | Status |
|---|---|---|
| SGM580 | School user authentication | Available (BIBASSRC/SCSRC) |

---

## Appendix A -- Source Files

| Member | Type | Library/File | Notes |
|---|---|---|---|
| SPM791CL | CLP | BIBASSRC/SCSRC | Controller -- auth + single CALL |
| SPM791 | RPG OPM | BIBASSRC/SCSRC | Main enquiry program |
