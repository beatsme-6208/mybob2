# SPM070 Business Rules Wiki
## Select Cheque Refund Request For Auto-Cheque

**Program:** SPM070 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S176  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The Select Cheque Refund Request For Auto-Cheque (SPM070) is an interactive selection screen that allows finance staff to choose which cheque refund records should be included in the next auto-cheque generation batch. Auto-cheques are system-generated cheques printed on pre-printed cheque stationery.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None (no CLP, no SGM580) |
| Access Control | IBM i menu authority |

---

## 3. Business Rules

### BR-001: Selection for Auto-Cheque Processing
SPM070 allows users to select cheque refund records (from SPMCHQ) that meet criteria for auto-cheque processing. Only eligible records (correct status, not yet assigned to a cheque) are presented for selection.

### BR-002: No Authentication
Called directly without CLP; IBM i menu authority.

### BR-003: Interactive Selection
The user marks individual cheque refund records for inclusion in the auto-cheque batch. The selection flag is updated on each selected record.

### BR-004: Integration with Auto-Cheque Programs
Records selected in SPM070 are subsequently processed by SPM072 (review/confirmation), SPM074CL (register and listing), and SPM088CL (actual cheque printing).

### BR-005: Eligible Records Only
Only cheque refund records in an eligible-for-auto-cheque status are displayed. Records already assigned to a previous auto-cheque batch, voided, or cancelled are excluded.

---

## 4. Data Files

| File | Role |
|---|---|
| SPMCHQ | Cheque Refund Record |
| MENUCTL | Screen Header Control |

---

## 5. Process Flow

```
1. SPM070 called directly from menu
2. Chain MENUCTL for screen header
3. Read SPMCHQ for eligible-for-auto-cheque records
4. Load subfile for user selection
5. User marks records; Enter confirms selections
6. Selection flags updated; proceed to SPM072
```

---

## 6. Auto-Cheque Workflow Position

| Step | Program | Description |
|---|---|---|
| 1 | SPM070 (this) | Select cheque refund records |
| 2 | SPM072 (S177) | Review selected records |
| 3 | SPM074CL (S178) | Produce register and listing |
| 4 | SPM088CL (S179) | Print actual auto-cheques |
| 5 | SPM105 (S180) | Update sent date |

---

## 7. Source Download Status

None. All source files already staged locally.
