# SPM588 Complete Functional Specification
## Authorise InterSchool Refund

**Program:** SPM588CL / SPM588  
**Domain:** Refund and Payment Management  
**Module S No:** S152  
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

The Authorise InterSchool Refund function (SPM588) enables an authorised school user to approve refund requests where the refund must be processed by a school different from the one that originally collected the payment. This scenario arises when a student transfers schools and an outstanding refund remains against the original school's account.

The CL controller (SPM588CL) first authenticates the user via SGM580, then uses a FLAG/INCNTR loop to allow sequential processing of multiple records within one session. The main RPG program (SPM588) updates the refund record status to 'A' (Authorised) and writes the audit trail on confirmation.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Authorise InterSchool Refund |
| Primary Program | SPM588 |
| Controller CLP | SPM588CL |
| Green-Screen Title | (not confirmed from staged source) |
| S No | S152 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM588CL | CLP | Controller -- auth via SGM580; FLAG/INCNTR loop; CMD parameter |
| SPM588 | RPG OPM | Main authorisation program |
| SPM588FM | DDS DSPF | Display file |
| SPMRFH | DDS PF | GIRO Refund Header |
| MENUCTL | DDS PF | Screen Header Control (CTLSRC) |
| MENUPRF | DDS PF | Menu User Profile (CTLSRC) |

---

## 4. Authentication and Security

| Parameter | Value |
|---|---|
| Auth Program | SGM580 |
| User Group | SCH |
| Minimum Level | 1 |
| Program Name | SPM588 |

---

## 5. User Interface

### 5.1 Screen Overview
The main screen displays the inter-school refund record details for the current record in the CL loop:

- Student number and name
- Original collecting school
- Current school
- Refund amount and type
- Current status

### 5.2 Available Commands

| Key | Action |
|---|---|
| Enter | Confirm authorisation for displayed record |
| F3/F12 | Exit session |
| F5 | Refresh / re-read record |

---

## 6. Process Flow

```
Entry: User selects "Authorise InterSchool Refund" from menu
  |
  v
SPM588CL calls SGM580 (SCH, level 1, PRGNM='SPM588')
  |-- Auth fail --> Exit to menu
  |-- Auth pass --> Enter FLAG/INCNTR loop
  |
  v
CL calls SPM588 with current CMD
  |
  v
SPM588 displays inter-school refund record
  |-- F3/F12 --> Exit loop; return to menu
  |-- Enter --> Authorise record
  |
  v
Status updated to 'A'; audit trail written
  |
  v
CL increments INCNTR; loops to next record
  (until FLAG='1' or user exits)
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 7. Data Model

| File | Role | Key Fields |
|---|---|---|
| SPMRFH | GIRO Refund Header | RFTTXN (PK), RFTSTUS, RFTTYP |
| MENUCTL | Screen Header | Key=1 (singleton) |
| MENUPRF | User Profile | MPUID |

---

## 8. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Applies to inter-school refunds only (collecting school differs from current school) |
| BR-002 | Refund cannot join a batch run until authorised ('A' status) through this function |
| BR-003 | School access level >= 1 required via SGM580 |
| BR-004 | CMD parameter controls navigation in FLAG/INCNTR loop |
| BR-005 | Authorisation sets RFTSTUS to 'A' |
| BR-006 | Authorising user ID and date written to SPMRFH on confirmation |
| BR-007 | Records already in 'A', 'P', or 'C' status cannot be re-authorised |

---

## 9. User Stories

| Story ID | Title |
|---|---|
| US-001 | Authorise an InterSchool Refund |
| US-002 | Navigate Multiple Records |
| US-003 | View Current Record Status |

---

## 10. Error Handling

| Condition | Response |
|---|---|
| Record already authorised | Display current status; no update |
| Authentication failure | CL exits without entering loop |
| No pending records | Display message; allow exit |

---

## 11. Integration Points

| Program / File | Availability | Purpose |
|---|---|---|
| SGM580 | Available (BIBASSRC/SCSRC) | Authentication |
| MENUCTL | Available (BIBASSRC/CTLSRC) | Screen header |
| MENUPRF | Available (BIBASSRC/CTLSRC) | User profile |
| SPMRFH | Available (BIBASSRC/MMSRC) | Refund header records |

---

## 12. Batch / Scheduled Processing

This function is interactive only. After authorisation, records are picked up by a separate batch GIRO refund processing program.

---

## 13. Modification History

| Date | Author | Description |
|---|---|---|
| Original | TAYLH | Initial creation |

---

## 14. Known Gaps and Risks

| Item | Risk Level | Description |
|---|---|---|
| SPM588FM not confirmed staged | Low | Field names inferred |
| No SGM580 access level verification visible in staged source | Low | Standard pattern assumed |

---

## 15. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
| MENUPRF | BIBASSRC/CTLSRC | Available |
| SPMRFH | BIBASSRC/MMSRC | Available |
