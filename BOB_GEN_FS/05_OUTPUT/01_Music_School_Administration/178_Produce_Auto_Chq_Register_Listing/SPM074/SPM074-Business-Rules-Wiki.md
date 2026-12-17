# SPM074 Business Rules Wiki
## Produce Auto-Cheque Register and Listing

**Program:** SPM074CL / SPM074  
**Domain:** Refund and Payment Management  
**Module S No:** S178  
**Source:** BIBASSRC/MMSRC  
**Created:** 14/09/2011 by TAYLH  

---

## 1. Module Overview

The Produce Auto-Cheque Register and Listing (SPM074) generates the auto-cheque register report and assigns cheque numbers to the selected cheque refund records. This is the penultimate step before physical cheque printing (SPM088CL).

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None documented (work file pattern) |
| Access Control | IBM i menu authority |

---

## 3. CL Controller Parameters

| Parameter | Type | Description |
|---|---|---|
| MBR1 | 8A | Work file member name |
| QPWQDT | 8,0 | Processing date (numeric) |
| QPWCHQ | 6,0 | Starting cheque number |
| QAPBK# | 10,0 | Bank account number |
| CPWQDT | 8A | Processing date (character) |
| CPWCHQ | 6A | Starting cheque number (character) |

---

## 4. Business Rules

### BR-001: Cheque Number Assignment
QPWCHQ specifies the starting cheque number. The register assigns sequential cheque numbers starting from QPWCHQ to each selected cheque refund record.

### BR-002: Bank Account Number
QAPBK# identifies the bank account from which the auto-cheques will be drawn. This appears on the cheque register and on the printed cheques.

### BR-003: Processing Date
QPWQDT/CPWQDT provides the cheque date that appears on the auto-cheques.

### BR-004: Work File Member Isolation
MBR1 provides per-session work file isolation (MBRGET pattern).

### BR-005: Register Report Production
SPM074 produces a register listing showing each cheque number, payee (student), amount, and total. This is used for reconciliation.

### BR-006: Batch Job Submission
After the user confirms parameters in the interactive SPM074 screen, the CL submits a batch job for the register generation.

### BR-007: Created 14/09/2011
SPM074 is one of the original auto-cheque programs, created in September 2011 by TAYLH.

---

## 5. Data Files

| File | Role |
|---|---|
| SPMCHQ | Cheque Refund Record (cheque# assigned) |
| MBR1 work file | Per-session staging |
| MENUCTL | Screen Header Control |

---

## 6. Auto-Cheque Workflow Position

| Step | S No | Program | Description |
|---|---|---|---|
| 1 | S176 | SPM070 | Select records |
| 2 | S177 | SPM072 | Review |
| 3 | S178 | SPM074CL | Register and listing (this module) |
| 4 | S179 | SPM088CL | Print cheques |
| 5 | S180 | SPM105 | Update sent date |

---

## 7. Modification History

| Date | Author | Change |
|---|---|---|
| 14/09/2011 | TAYLH | Initial creation |

---

## 8. Source Download Status

None. All source files already staged locally.
