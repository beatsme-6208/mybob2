# SPM209 Complete Functional Specification
## GIRO Refund Submitted Batch Enquiry

**Program:** SPM209 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S154  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## Table of Contents

1. Executive Summary
2. Module Identity
3. Source Files Inventory
4. Authentication and Security
5. User Interface
6. Process Flow
7. Data Model
8. Business Rules
9. User Stories
10. Error Handling
11. Integration Points
12. Batch / Scheduled Processing
13. Modification History
14. Known Gaps and Risks
15. Appendix A: Dependency Matrix

---

## 1. Executive Summary

The GIRO Refund Submitted Batch Enquiry (SPM209) is a read-only interactive subfile program that displays GIRO refund batches which have been submitted for processing. It is called directly (no CLP controller) and uses the SFLLOC subfile pattern for position-based navigation. The program was created on 05/01/2021 by TAYLH and amended on 18/04/2022 to load the most recent batches first.

This module is duplicated as S175 in the menu structure.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | GIRO Refund Submitted Batch Enquiry |
| Primary Program | SPM209 |
| Controller CLP | None (direct call) |
| Green-Screen Title | (not confirmed from staged source) |
| S No | S154 |
| Duplicate At | S175 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No (this is the primary) |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM209 | RPG OPM | Main enquiry program; SFLLOC subfile; 15 error messages |
| SPM209FM | DDS DSPF | Display file (WORKSTN) for subfile and control record |
| SPMGRH | DDS PF | GIRO Refund Batch Header |
| MENUCTL | DDS PF | Screen Header Control (CTLSRC) |
| MENUPRF | DDS PF | Menu User Profile (CTLSRC) |

---

## 4. Authentication and Security

No authentication program is called. Access is controlled by IBM i menu authority (the menu option that calls SPM209 must be accessible to the user).

---

## 5. User Interface

### 5.1 Main Screen (SFLLOC Subfile)
The screen displays submitted GIRO refund batches in a scrollable subfile with the following columns:

- Batch number
- Submission date
- Batch status
- Record count
- Total refund amount

The SFLLOC field allows position-to navigation. Roll Up / Roll Down scroll the list.

### 5.2 Available Commands

| Key | Action |
|---|---|
| Enter | Refresh / no-op in enquiry mode |
| Roll Up | Scroll down the list |
| Roll Down | Scroll up the list |
| F3/F12 | Exit to menu |
| SFLLOC field | Position subfile to entered batch/date |

---

## 6. Process Flow

```
Entry: User selects "GIRO Refund Submitted Batch Enquiry" from menu
  |
  v
SPM209 called directly (no CLP, no auth)
  |
  v
Chain MENUCTL (key=1) for screen header
Chain MENUPRF for user profile
  |
  v
SETLL *HIVAL on SPMGRH; READP to load latest batch first
  |-- No records --> Message ERR,1; allow exit only
  |-- Records found --> Load SFLLOC subfile
  |
  v
Display subfile page
  |-- F3/F12 --> Exit
  |-- Roll Up/Down --> Navigate
  |-- SFLLOC entry --> Reposition
  (loop)
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 7. Data Model

| File | Role | Key Fields |
|---|---|---|
| SPMGRH | GIRO Refund Batch Header | GRHBCH (batch#, PK), GRHSDT (submission date), GRHSTUS (status) |
| MENUCTL | Screen header | Key=1 singleton |
| MENUPRF | User profile | User ID |

---

## 8. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Read-only enquiry: no data modification |
| BR-002 | Only submitted/processed batches are displayed |
| BR-003 | Records loaded latest first (SETLL *HIVAL + READP) since 18/04/2022 amendment |
| BR-004 | SFLLOC field supports position-to navigation |
| BR-005 | 15 error messages defined for navigation and boundary conditions |
| BR-006 | Screen header loaded from MENUCTL (chain key=1) |
| BR-007 | User profile loaded from MENUPRF |
| BR-008 | SPMGRH (GIRO Refund Batch Header) is the sole data source |

---

## 9. User Stories

| Story ID | Title |
|---|---|
| US-001 | View Submitted GIRO Refund Batches |
| US-002 | Position to a Specific Batch |
| US-003 | Scroll the Batch List |
| US-004 | Exit the Enquiry |

---

## 10. Error Handling

| Condition | Response |
|---|---|
| No submitted batches | Message ERR,1; F3 to exit |
| End of list (Roll Up at bottom) | Message ERR,2 |
| Start of list (Roll Down at top) | Message ERR,3 |
| Invalid SFLLOC entry | Messages ERR,4 through ERR,6 |
| Other navigation errors | Messages ERR,7 through ERR,15 |

---

## 11. Integration Points

| Program / File | Availability | Purpose |
|---|---|---|
| SPMGRH | Available (BIBASSRC/MMSRC) | GIRO Refund Batch Header |
| MENUCTL | Available (BIBASSRC/CTLSRC) | Screen header |
| MENUPRF | Available (BIBASSRC/CTLSRC) | User profile |

---

## 12. Batch / Scheduled Processing

This function is interactive only. No batch submission occurs.

---

## 13. Modification History

| Date | Author | Description |
|---|---|---|
| 05/01/2021 | TAYLH | Initial creation |
| 18/04/2022 | TAYLH | Load latest batch first (SETLL *HIVAL + READP pattern) |

---

## 14. Known Gaps and Risks

| Item | Risk Level | Description |
|---|---|---|
| No drill-down to refund detail | Low | Individual records within a batch require a separate enquiry |
| No authentication | Low | Enquiry only; no data risk |

---

## 15. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SPMGRH | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
| MENUPRF | BIBASSRC/CTLSRC | Available |
