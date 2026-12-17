# SPM196 Complete Functional Specification
## Select GIRO Refund Request For Processing

**Program:** SPM196 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S167  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Select GIRO Refund Request For Processing (SPM196) is an interactive selection screen that allows finance staff to group GIRO refund records by bank code and branch for batch processing. The program was created on 25/09/2020 by TAYLH. It is called directly (no CLP, no authentication) and is a key preparatory step before the trial run (SPM188) and actual run (SPM190) GIRO batch programs.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Select GIRO Refund Request For Processing |
| Primary Program | SPM196 |
| Controller CLP | None (direct call) |
| S No | S167 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM196 | RPG OPM | Main selection program |
| SPM196FM | DDS DSPF | Display file (WORKSTN) |
| MENUCTL | DDS PF | Screen Header Control (CTLSRC) |
| MENUPRF | DDS PF | Menu User Profile (CTLSRC) |
| BNKCOD | DDS PF | Bank Code Reference |
| BNKBRN | DDS PF | Bank Branch Reference |
| SPMRFH | DDS PF | GIRO Refund Header |
| SPMRFHL5 | DDS LF | Logical view on SPMRFH, keyed by bank code/branch |
| SPMPYH | DDS PF | Payment Header |

---

## 4. Authentication and Security

No authentication. Called directly from menu. Access via IBM i object authority.

---

## 5. User Interface

### 5.1 Selection Screen
User enters:
- Bank code (validated against BNKCOD)
- Bank branch (validated against BNKBRN)

### 5.2 Results Subfile
Displays GIRO refund records for the selected bank/branch:
- Refund reference
- Student number
- Amount
- Status
- Payment header reference (from SPMPYH)

### 5.3 Available Commands

| Key | Action |
|---|---|
| Enter | Submit bank code/branch; confirm selections |
| Selection field | Mark record for batch inclusion |
| F3/F12 | Exit |

---

## 6. Process Flow

```
Entry: User selects "Select GIRO Refund Request For Processing"
  |
  v
SPM196 called directly
Chain MENUCTL, read MENUPRF
  |
  v
User enters bank code and branch
Validate against BNKCOD and BNKBRN
  |-- Invalid --> Error; re-enter
  |-- Valid --> SETLL SPMRFHL5; READ loop loads subfile
  |
  v
User marks records; Enter confirms
Selected records updated with batch selection flag
  |
  v
Records ready for SPM188 (trial) or SPM190 (actual) batch
```

---

## 7. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Bank code and branch are the selection keys; SPMRFHL5 provides keyed access |
| BR-002 | Bank code validated against BNKCOD; branch against BNKBRN |
| BR-003 | SPMPYH cross-referenced for payment context display |
| BR-004 | User marks records; selection flag stored for batch programs |
| BR-005 | No authentication; IBM i menu authority |
| BR-006 | MENUPRF read for user context (school restrictions) |
| BR-007 | Selected records consumed by SPM188 (trial) and SPM190 (actual) |

---

## 8. User Stories

| Story ID | Title |
|---|---|
| US-001 | Select GIRO Refund Records by Bank Code and Branch |
| US-002 | Cross-Reference Payment Header |
| US-003 | Exit Without Selecting |

---

## 9. Modification History

| Date | Author | Description |
|---|---|---|
| 25/09/2020 | TAYLH | Initial creation |

---

## 10. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| BNKCOD | BIBASSRC/MMSRC | Available |
| BNKBRN | BIBASSRC/MMSRC | Available |
| SPMRFH | BIBASSRC/MMSRC | Available |
| SPMRFHL5 | BIBASSRC/MMSRC | Available |
| SPMPYH | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
| MENUPRF | BIBASSRC/CTLSRC | Available |
