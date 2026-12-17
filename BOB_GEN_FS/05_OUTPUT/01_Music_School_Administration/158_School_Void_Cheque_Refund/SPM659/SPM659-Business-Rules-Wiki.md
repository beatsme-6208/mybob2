# SPM659 Business Rules Wiki
## School Void Cheque Refund

**Program:** SPM659CL / SPM659  
**Domain:** Refund and Payment Management  
**Module S No:** S158  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The School Void Cheque Refund function (SPM659) allows an authorised school user to void a cheque refund record that has already been issued. Voiding a cheque refund marks it as invalid, typically because the physical cheque was lost, damaged, or incorrectly issued.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | SGM580 |
| User Group | SCH (School) |
| Minimum Access Level | 1 |
| Program Name Passed | SPM659 |

---

## 3. CL Controller Pattern

SPM659CL follows the standard maintenance CL pattern:

- CMD parameter for screen navigation (Add/Inquiry/Update/Delete modes)
- FLAG (1A) and INCNTR (3,0) variables for loop control
- Calls SGM580 for authentication before entering loop
- Calls SPM659 iteratively within the loop

---

## 4. Business Rules

### BR-001: Voiding Issued Cheques Only
The void function applies to cheque refund records that have been issued (status = 'I' or equivalent issued status). Records that have not been issued, or that have already been voided, are not eligible.

### BR-002: SGM580 Authentication Required
The CL controller invokes SGM580 (SCH, level 1) before allowing access to the void function. Unauthenticated users are blocked.

### BR-003: CMD Parameter Navigation
The CMD parameter controls the operational mode (Add/Inquiry/Update/Delete) and enables navigation between records in the FLAG/INCNTR loop without returning to the menu.

### BR-004: Void Status Update
On confirmation, the cheque refund record status is updated to 'V' (Void). The cheque number and refund amount are retained in the record for audit purposes.

### BR-005: Audit Trail
The voiding user's ID and the void date are written to the cheque refund record on confirmation.

### BR-006: Replacement Cheque Required Separately
Voiding a cheque does not automatically create a replacement. If a replacement cheque is required, a new refund request must be raised through the appropriate program.

### BR-007: One Void Per Record
A cheque refund record that is already in 'V' (Void) status cannot be voided again. The program displays the current status and prevents duplicate void actions.

---

## 5. Data Files

| File | Role |
|---|---|
| SPMCHQ | Cheque Refund Record |
| MENUCTL | Screen Header Control |
| MENUPRF | Menu User Profile |

---

## 6. Process Flow

```
1. SGM580 authenticates user (SCH, level >= 1)
2. CL enters FLAG/INCNTR loop with CMD parameter
3. SPM659 displays cheque refund record
4. User confirms void (Enter/Cmd key)
5. Status updated to 'V'; audit fields written
6. Loop continues to next record or user exits
```

---

## 7. Error Conditions

| Condition | Handling |
|---|---|
| Record already voided | Display current status; prevent action |
| Record not in issued status | Error message; void not permitted |
| Authentication failure | CL exits without calling SPM659 |

---

## 8. Integration Points

| Program / File | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available (BIBASSRC/SCSRC) |
| SPMCHQ | Cheque Refund Record | Available (BIBASSRC/MMSRC) |
| MENUCTL | Screen header | Available (BIBASSRC/CTLSRC) |
| MENUPRF | User profile | Available (BIBASSRC/CTLSRC) |

---

## 9. Modification History

| Date | Author | Change |
|---|---|---|
| Original | TAYLH | Initial creation |

---

## 10. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S150 | CHQ/GIRO Refund Request Maintenance | Creates the cheque refund requests |
| S160 | Cheque Refund Enquiry By Cheque# | Enquiry to verify status before voiding |
| S181 | School Manual Cheque Refund Entry | Entry of manual replacement cheques |

---

## 11. Source Download Status

None. All source files already staged locally.
