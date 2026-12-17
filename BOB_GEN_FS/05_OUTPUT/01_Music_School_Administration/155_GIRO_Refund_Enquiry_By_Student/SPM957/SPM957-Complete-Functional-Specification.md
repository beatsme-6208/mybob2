# SPM957 Complete Functional Specification
## GIRO Refund Enquiry By Student

**Program:** SPM957CL / SPM957  
**Domain:** Refund and Payment Management  
**Module S No:** S155  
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

The GIRO Refund Enquiry By Student (SPM957) enables an authorised school user to view all GIRO refund records associated with a specific student number. The CL controller (SPM957CL) authenticates the user via SGM580 and passes routing parameters: REFTXN='G' (GIRO), RSTS (status filter), BCH# (batch context), and CANCO2 (secondary cancel code). The interactive RPG program displays matching records in a subfile.

This module is duplicated at S172 and S198 in the menu structure.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | GIRO Refund Enquiry By Student |
| Primary Program | SPM957 |
| Controller CLP | SPM957CL |
| Green-Screen Title | (not confirmed from staged source) |
| S No | S155 |
| Duplicated At | S172 (first dup), S198 (second dup) |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No (this is the primary) |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM957CL | CLP | Controller -- auth via SGM580; params BCH#, REFTXN='G', RSTS, CANCO2 |
| SPM957 | RPG OPM | Main enquiry program |
| SPM957FM | DDS DSPF | Display file (WORKSTN) |
| SPMRFH | DDS PF | GIRO Refund Header |
| SPMRFW | DDS PF | GIRO Refund Work File |
| MENUCTL | DDS PF | Screen Header Control (CTLSRC) |
| MENUPRF | DDS PF | Menu User Profile (CTLSRC) |

---

## 4. Authentication and Security

| Parameter | Value |
|---|---|
| Auth Program | SGM580 |
| User Group | SCH |
| Minimum Level | 1 |
| Program Name | SPM957 |

---

## 5. User Interface

### 5.1 Initial Screen
User enters:
- Student number (search key)

### 5.2 Results Subfile
Displays matching GIRO refund records with:
- Refund reference number
- Student number
- Refund amount
- Submission date
- Batch number
- Status

### 5.3 Available Commands

| Key | Action |
|---|---|
| Enter | Submit student number / refresh |
| Roll Up/Down | Scroll results |
| F3/F12 | Exit to menu |

---

## 6. Process Flow

```
Entry: User selects "GIRO Refund Enquiry By Student" from menu
  |
  v
SPM957CL calls SGM580 (SCH, level 1, PRGNM='SPM957')
  |-- Auth fail --> Exit
  |-- Auth pass --> Call SPM957 with BCH#, REFTXN='G', RSTS, CANCO2
  |
  v
SPM957: User enters student number
  |
  v
Read SPMRFH where student=entered# AND type='G' [AND status=RSTS if set]
  |-- No records --> Message; allow re-entry or exit
  |-- Found --> Load subfile
  |
  v
Display subfile; user reviews
  |-- F3/F12 --> Exit
  |-- Roll keys --> Scroll
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 7. Data Model

| File | Role | Key Fields |
|---|---|---|
| SPMRFH | GIRO Refund Header | RFTTXN (PK), RFTSTID (student), RFTSTUS, RFTTYP |
| SPMRFW | Work File | RFWMBR, RFWSTID |
| MENUCTL | Screen header | Key=1 singleton |
| MENUPRF | User profile | User ID |

---

## 8. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Filter by student number entered on initial screen |
| BR-002 | REFTXN='G' restricts to GIRO type refunds |
| BR-003 | RSTS parameter optionally filters by status; blank = all statuses |
| BR-004 | BCH# parameter provides optional batch context |
| BR-005 | Read-only enquiry; no updates to any file |
| BR-006 | SGM580 authentication required: SCH, level >= 1 |
| BR-007 | CANCO2 enables display of cancel reason detail |

---

## 9. User Stories

| Story ID | Title |
|---|---|
| US-001 | Enquire on GIRO Refunds for a Student |
| US-002 | Filter by Status |
| US-003 | Exit the Enquiry |

---

## 10. Error Handling

| Condition | Response |
|---|---|
| Student number not found | Error message; re-enter |
| No GIRO refund records for student | Informational message; F3 to exit |
| Authentication failure | CL exits; return to menu |

---

## 11. Integration Points

| Program / File | Availability | Purpose |
|---|---|---|
| SGM580 | Available (BIBASSRC/SCSRC) | Authentication |
| SPMRFH | Available (BIBASSRC/MMSRC) | GIRO Refund Header |
| SPMRFW | Available (BIBASSRC/MMSRC) | GIRO Refund Work File |
| MENUCTL | Available (BIBASSRC/CTLSRC) | Screen header |
| MENUPRF | Available (BIBASSRC/CTLSRC) | User profile |

---

## 12. Batch / Scheduled Processing

Interactive only. No batch submission.

---

## 13. Modification History

| Date | Author | Description |
|---|---|---|
| Original | TAYLH | Initial creation |

---

## 14. Known Gaps and Risks

| Item | Risk | Description |
|---|---|---|
| SPM957FM not confirmed staged | Low | Field names inferred |

---

## 15. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SPMRFH | BIBASSRC/MMSRC | Available |
| SPMRFW | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
| MENUPRF | BIBASSRC/CTLSRC | Available |
