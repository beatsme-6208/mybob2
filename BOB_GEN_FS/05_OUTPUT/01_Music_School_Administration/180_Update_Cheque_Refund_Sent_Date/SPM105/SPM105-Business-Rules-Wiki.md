# SPM105 Business Rules Wiki
## Update Cheque Refund Sent Date

**Program:** SPM105 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S180  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The Update Cheque Refund Sent Date (SPM105) allows staff to record the date on which cheque refunds were physically dispatched to students. This is the final step in the auto-cheque workflow, completing the audit trail for cheque delivery.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None (no CLP, no SGM580) |
| Access Control | IBM i menu authority |

---

## 3. Business Rules

### BR-001: Sent Date Recording
The user enters the date on which cheques were dispatched. The sent date is written to SPMCHQ records for each printed cheque.

### BR-002: Batch or Individual Update
SPM105 may update either an individual cheque record or all records within a batch, depending on the entry mode.

### BR-003: No Authentication
Called directly without CLP; IBM i menu authority.

### BR-004: Finalises the Cheque Lifecycle
After the sent date is recorded, the cheque refund record is considered fully completed. The sent date enables downstream reporting on refund delivery timelines.

### BR-005: Prevents Double-Update
If a sent date is already recorded for a cheque record, the program displays the existing date and prevents overwriting (unless specifically allowed by the display logic).

---

## 4. Data Files

| File | Role |
|---|---|
| SPMCHQ | Cheque Refund Record (sent date updated) |
| MENUCTL | Screen Header Control |

---

## 5. Auto-Cheque Workflow Position

| Step | S No | Program | Description |
|---|---|---|---|
| 4 | S179 | SPM088CL | Print cheques |
| 5 | S180 | SPM105 | Update sent date (this module -- FINAL step) |

---

## 6. Source Download Status

None. All source files already staged locally.
