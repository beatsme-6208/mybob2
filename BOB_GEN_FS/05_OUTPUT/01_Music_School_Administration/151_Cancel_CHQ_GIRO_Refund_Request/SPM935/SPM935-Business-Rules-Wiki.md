# SPM935 Business Rules Wiki
## Cancel CHQ/GIRO Refund Request

**Program:** SPM935CL / SPM935  
**Domain:** Refund and Payment Management  
**Module S No:** S151  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The Cancel CHQ/GIRO Refund Request function allows an authorised school user to cancel a cheque or GIRO refund request that is currently in Requested ('R') status. The cancellation marks the refund record as cancelled, preventing it from being processed in a subsequent batch run.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | SGM580 |
| User Group | SCH (School) |
| Minimum Access Level | 1 |
| Program Name Passed | SPM935 |

Access is restricted to school-level users with access level 1 or above. The CL controller invokes SGM580 before calling the main program.

---

## 3. CL Controller Parameters

| Parameter | Type | Description |
|---|---|---|
| REFTXN | 1A | Transaction type ('Q' for this entry point) |
| RSTS | 1A | Refund status filter ('R' = Requested) |
| BCH# | 8,0 | Batch number for the refund batch |
| CANCO2 | 1A | Secondary cancel code |

---

## 4. Business Rules

### BR-001: Status Pre-Condition for Cancellation
Only refund requests in 'R' (Requested) status may be cancelled. Records in any other status (e.g., 'P' Processed, 'C' Cancelled, 'A' Authorised) are not eligible and must be rejected with an appropriate error message.

### BR-002: Transaction Type Routing
The parameter REFTXN='Q' distinguishes this entry point from other calling modes of the same program family. The main program uses this to determine the display mode and available options.

### BR-003: Batch Number Linkage
The batch number (BCH#) ties the cancellation to a specific refund batch. The program reads refund records associated with the given batch number and status 'R' for display in the selection subfile.

### BR-004: Authorised Users Only
Only users authenticated via SGM580 with school access level >= 1 may invoke this function. Unauthenticated access is blocked at the CL level before the interactive RPG program is reached.

### BR-005: Cancellation is Irreversible
Once a refund request is marked as cancelled, the cancellation cannot be undone through this function. A new refund request would need to be raised if the refund is still required.

### BR-006: Secondary Cancel Code
The CANCO2 parameter carries an additional cancel classification code. This code is stored against the cancelled record to identify the reason or authority level for the cancellation.

### BR-007: Refund Type Coverage
The function handles both CHQ (cheque) and GIRO refund types. The refund type is stored in the refund header record (SPMRFH) and is used to display the appropriate description to the user.

### BR-008: Audit Trail
All cancellations are recorded with the cancelling user's ID, the cancellation date, and the CANCO2 code. This information is preserved in the refund record for audit and reporting purposes.

---

## 5. Data Files

| File | Role | Key Fields |
|---|---|---|
| SPMRFH | GIRO Refund Header | Refund Txn, Status, Batch# |
| SPMCHQ | Cheque Refund Record | Cheque#, Status, Student# |
| MENUCTL | Screen Header Control | School name and date |
| MENUPRF | Menu User Profile | User ID and profile |

---

## 6. Process Flow

```
1. SGM580 authenticates user (SCH, level >= 1)
2. CL passes REFTXN='Q', RSTS='R', BCH#, CANCO2 to SPM935
3. SPM935 reads refund records with RSTS='R' for the given BCH#
4. User selects records to cancel via subfile
5. Cancellation updates status to 'C' and records audit fields
6. User exits; control returns to menu
```

---

## 7. Error Conditions

| Condition | Handling |
|---|---|
| No records found in 'R' status | Display "No records found" message; allow exit only |
| Record already cancelled | Reject selection; display status message |
| Authorisation failure | SGM580 returns error; CL exits without calling SPM935 |

---

## 8. Integration Points

| Program | Purpose |
|---|---|
| SGM580 | School user authentication (AVAILABLE in BIBASSRC/SCSRC) |
| MENUCTL | Screen header data (AVAILABLE in BIBASSRC/CTLSRC) |
| MENUPRF | User profile data (AVAILABLE in BIBASSRC/CTLSRC) |

---

## 9. Modification History

| Date | Author | Change |
|---|---|---|
| Original | TAYLH | Initial creation |

---

## 10. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S150 | CHQ/GIRO Refund Request Maintenance | Creates the refund requests that this function cancels |
| S155 | GIRO Refund Enquiry By Student | Enquiry view of GIRO refund records |
| S160 | Cheque Refund Enquiry By Cheque# | Enquiry view of cheque refund records |

---

## 11. Source Download Status

None. All source files already staged locally.
