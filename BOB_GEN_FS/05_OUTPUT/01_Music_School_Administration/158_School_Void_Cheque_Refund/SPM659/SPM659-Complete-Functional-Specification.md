# SPM659 Complete Functional Specification
## School Void Cheque Refund

**Program:** SPM659CL / SPM659  
**Domain:** Refund and Payment Management  
**Module S No:** S158  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The School Void Cheque Refund function (SPM659) allows an authorised school user to void a cheque refund that has been issued. Voiding is required when a physical cheque is lost, damaged, or incorrectly issued. The CL controller (SPM659CL) authenticates via SGM580 and uses the standard FLAG/INCNTR loop pattern for session management.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | School Void Cheque Refund |
| Primary Program | SPM659 |
| Controller CLP | SPM659CL |
| S No | S158 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM659CL | CLP | Controller -- auth via SGM580; CMD param; FLAG/INCNTR loop |
| SPM659 | RPG OPM | Main void program |
| SPM659FM | DDS DSPF | Display file |
| SPMCHQ | DDS PF | Cheque Refund Record |
| MENUCTL | DDS PF | Screen Header Control (CTLSRC) |
| MENUPRF | DDS PF | Menu User Profile (CTLSRC) |

---

## 4. Authentication and Security

| Parameter | Value |
|---|---|
| Auth Program | SGM580 |
| User Group | SCH |
| Minimum Level | 1 |
| Program Name | SPM659 |

---

## 5. User Interface

The screen displays the cheque refund record details:
- Cheque number
- Student number
- Issued date
- Amount
- Current status

User confirms void via Enter key. F3/F12 exits without action.

---

## 6. Process Flow

```
Entry: User selects "School Void Cheque Refund"
  |
  v
SPM659CL calls SGM580 (SCH, level 1, PRGNM='SPM659')
  |-- Auth fail --> Exit
  |-- Auth pass --> Enter FLAG/INCNTR loop
  |
  v
CL calls SPM659 with CMD
  |
  v
Display cheque refund record
  |-- F3/F12 --> Exit
  |-- Enter --> Void
  |
  v
SPMCHQ status updated to 'V'; audit written
  |
  v
CL increments INCNTR; loop to next or exit
```

---

## 7. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Only cheque records in issued status ('I') can be voided |
| BR-002 | SGM580 authentication required: SCH, level >= 1 |
| BR-003 | CMD parameter enables navigation in FLAG/INCNTR loop |
| BR-004 | On void: SPMCHQ status set to 'V' |
| BR-005 | Void user ID and date written to SPMCHQ |
| BR-006 | No automatic replacement cheque is created |
| BR-007 | Already-voided records cannot be voided again |

---

## 8. Error Handling

| Condition | Response |
|---|---|
| Record not in issued status | Error message; void blocked |
| Record already voided | Display current status; no action |
| Auth failure | CL exits |

---

## 9. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SPMCHQ | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
| MENUPRF | BIBASSRC/CTLSRC | Available |
