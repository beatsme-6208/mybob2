# SPM977 Business Rules Wiki
## School Manual Cheque Refund Update

**Program:** SPM977CL / SPM977  
**Domain:** Refund and Payment Management  
**Module S No:** S182  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The School Manual Cheque Refund Update (SPM977) allows an authorised school user to update or confirm manual cheque refund records previously entered via SPM626 (S181). This program is used to record the actual cheque details (issued date, cheque number) after the physical cheque has been prepared.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | SGM580 |
| User Group | SCH (School) |
| Minimum Access Level | 1 |
| Program Name Passed | SPM977 |

---

## 3. CL Controller Pattern

SPM977CL follows the standard maintenance pattern:
- CMD parameter for navigation
- FLAG/INCNTR loop
- SGM580 authentication before loop

---

## 4. Business Rules

### BR-001: Manual Cheque Refund Update Scope
SPM977 updates SPMCHQ records that were created by SPM626 (manual entry). The update records actual cheque details: issued date, physical cheque number, dispatch date.

### BR-002: SGM580 Authentication
Access requires school-level authentication (SCH, level 1).

### BR-003: CMD Navigation
CMD parameter enables Inquiry and Update modes. Add mode is not available here (new records are created in SPM626).

### BR-004: Status Progression
On update, the SPMCHQ status progresses from 'R' (Requested) to 'I' (Issued) when the cheque details are confirmed.

### BR-005: Cheque Number Recording
The actual physical cheque number assigned to the manual cheque is recorded in SPMCHQ on update.

### BR-006: Audit Trail
Update user ID and date are written on each update operation.

---

## 5. Data Files

| File | Role |
|---|---|
| SPMCHQ | Cheque Refund Record (updated) |
| MENUCTL | Screen Header Control |
| MENUPRF | Menu User Profile |

---

## 6. Source Download Status

None. All source files already staged locally.
