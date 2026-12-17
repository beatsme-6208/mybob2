# SPM588 Business Rules Wiki
## Authorise InterSchool Refund

**Program:** SPM588CL / SPM588  
**Domain:** Refund and Payment Management  
**Module S No:** S152  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The Authorise InterSchool Refund function allows an authorised school user to approve inter-school refund transactions. An inter-school refund occurs when a student payment needs to be refunded by a school other than the one that collected the original payment (i.e., the student has transferred schools).

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | SGM580 |
| User Group | SCH (School) |
| Minimum Access Level | 1 |
| Program Name Passed | SPM588 |

---

## 3. CL Controller Pattern

SPM588CL follows the standard FLAG/INCNTR loop pattern:

- Declares &FLAG (1A) and &INCNTR (3,0) counter
- Calls SGM580 for authentication
- Loops via CMD parameter for navigation between records
- Calls SPM588 (RPG) with the CMD parameter on each iteration

---

## 4. Business Rules

### BR-001: Inter-School Refund Scope
This function applies exclusively to refunds where the collecting school differs from the school now holding the student account. Standard same-school refunds are handled through separate programs (SPM935, SPM849).

### BR-002: Authorisation Required Before Processing
An inter-school refund cannot be included in a batch run until it has been authorised through this function. The authorisation sets a status flag on the refund record.

### BR-003: School Access Restriction
Only school users with the appropriate access level may authorise inter-school refunds. The SGM580 check enforces this gate.

### BR-004: CMD Parameter Navigation
The CMD parameter controls screen navigation and processing mode (Add, Inquiry, Update, Delete). The FLAG/INCNTR loop in the CL allows the user to process multiple records in sequence without returning to the menu.

### BR-005: Status Update on Authorisation
On authorisation, the refund record status is updated to 'A' (Authorised), enabling downstream batch processing.

### BR-006: Audit Trail
The authorising user's ID and the authorisation date are written to the refund record on successful authorisation.

### BR-007: One Authorisation Per Record
A refund record that is already in 'A' (Authorised) or later status cannot be re-authorised. The program displays the current status and prevents duplicate authorisation.

---

## 5. Data Files

| File | Role |
|---|---|
| SPMRFH | GIRO Refund Header (inter-school refunds) |
| MENUCTL | Screen Header Control |
| MENUPRF | Menu User Profile |

---

## 6. Process Flow

```
1. SGM580 authenticates user (SCH, level >= 1)
2. CL enters FLAG/INCNTR loop with CMD parameter
3. SPM588 displays pending inter-school refund
4. User reviews and presses Authorise (Enter/Cmd key)
5. Status updated to 'A'; audit fields written
6. Loop continues to next record or user exits
```

---

## 7. Error Conditions

| Condition | Handling |
|---|---|
| Record already authorised | Display current status; no update allowed |
| Authentication failure | CL exits without calling SPM588 |
| No pending records | Display message; allow exit |

---

## 8. Integration Points

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (BIBASSRC/SCSRC) |
| MENUCTL | Screen header | Available (BIBASSRC/CTLSRC) |
| MENUPRF | User profile | Available (BIBASSRC/CTLSRC) |

---

## 9. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S151 | Cancel CHQ/GIRO Refund Request | Cancels refund requests; complementary function |
| S153 | Authorise Deposit Refund | Same authorisation pattern for deposit refunds |
| S150 | CHQ/GIRO Refund Request Maintenance | Creates the inter-school refund requests |

---

## 10. Source Download Status

None. All source files already staged locally.
