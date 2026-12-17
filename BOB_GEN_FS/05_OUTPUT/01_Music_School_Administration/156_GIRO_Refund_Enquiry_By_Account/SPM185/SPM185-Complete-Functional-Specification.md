# SPM185 Complete Functional Specification
## GIRO Refund Enquiry By Account Number

**Program:** SPM185 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S156  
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

The GIRO Refund Enquiry By Account Number (SPM185) is a direct RPG enquiry program that allows users to retrieve all GIRO refund records associated with a specific bank account number. The program is called directly (no CLP, no authentication) and uses SPMRFQL2 — a logical view on the GIRO refund data keyed by account number — to retrieve matching records efficiently.

This module is duplicated at S173 and S199 in the menu structure.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | GIRO Refund Enquiry By Account Number |
| Primary Program | SPM185 |
| Controller CLP | None (direct call) |
| Green-Screen Title | (not confirmed from staged source) |
| S No | S156 |
| Duplicated At | S173 (first dup), S199 (second dup) |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No (this is the primary) |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM185 | RPG OPM | Main enquiry -- reads SPMRFQL2 by account# |
| SPM185FM | DDS DSPF | Display file (WORKSTN) |
| SPMRFH | DDS PF | GIRO Refund Header (physical) |
| SPMRFQL2 | DDS LF | Logical view on GIRO refund data, keyed by account# |
| SPMRFW | DDS PF | GIRO Refund Work File |
| MENUCTL | DDS PF | Screen Header Control (CTLSRC) |

---

## 4. Authentication and Security

No authentication program is called. This program is called directly from the menu. Access is controlled by IBM i menu object authority.

---

## 5. User Interface

### 5.1 Initial Screen
User enters:
- Bank account number (search key)

### 5.2 Results Subfile
Displays matching records with:
- Student number (each student linked to this account)
- Refund reference
- Amount
- Submission date
- Status

### 5.3 Available Commands

| Key | Action |
|---|---|
| Enter | Submit search |
| Roll Up/Down | Scroll results |
| F3/F12 | Exit |

---

## 6. Process Flow

```
Entry: User selects "GIRO Refund Enquiry By Account Number" from menu
  |
  v
SPM185 called directly (no CLP, no auth)
  |
  v
Chain MENUCTL key=1 for screen header
  |
  v
User enters bank account number
  |
  v
SETLL on SPMRFQL2 by account#
READ loop loads matching refund records into subfile
  |-- No match --> Message; re-enter or exit
  |-- Found --> Display subfile
  |
  v
User reviews; exits with F3/F12
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 7. Data Model

| File | Role | Key Fields |
|---|---|---|
| SPMRFH | GIRO Refund Header | RFTTXN (PK), RFTBKAC (account#) |
| SPMRFQL2 | Logical by account# | RFQBKAC (account# key), RFQTXN |
| SPMRFW | Work file | RFWMBR, RFWBKAC |
| MENUCTL | Screen header | Key=1 singleton |

---

## 8. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Bank account number is the primary search key |
| BR-002 | Read-only enquiry: no data modification |
| BR-003 | No authentication; controlled by IBM i menu authority |
| BR-004 | SPMRFQL2 provides keyed access by account# |
| BR-005 | SPMRFW cross-referenced as secondary file |
| BR-006 | Screen header from MENUCTL (chain key=1) |
| BR-007 | Multiple students may share one bank account; all associated records shown |

---

## 9. User Stories

| Story ID | Title |
|---|---|
| US-001 | Search GIRO Refunds by Bank Account Number |
| US-002 | Navigate Multiple Records |
| US-003 | Exit the Enquiry |

---

## 10. Error Handling

| Condition | Response |
|---|---|
| Account not found | Message; re-enter |
| No refund records for account | Message; allow exit |

---

## 11. Integration Points

| Program / File | Availability | Purpose |
|---|---|---|
| SPMRFH | Available (BIBASSRC/MMSRC) | GIRO Refund Header |
| SPMRFQL2 | Available (BIBASSRC/MMSRC) | Logical by account# |
| SPMRFW | Available (BIBASSRC/MMSRC) | Work file |
| MENUCTL | Available (BIBASSRC/CTLSRC) | Screen header |

---

## 12. Batch / Scheduled Processing

Interactive only. No batch submission.

---

## 13. Modification History

| Date | Author | Description |
|---|---|---|
| 01/09/2020 | TAYLH | Initial creation |

---

## 14. Known Gaps and Risks

| Item | Risk | Description |
|---|---|---|
| No authentication | Low | Enquiry only; no data risk |
| SPM185FM not confirmed staged | Low | Field names inferred |

---

## 15. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SPMRFH | BIBASSRC/MMSRC | Available |
| SPMRFQL2 | BIBASSRC/MMSRC | Available |
| SPMRFW | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
