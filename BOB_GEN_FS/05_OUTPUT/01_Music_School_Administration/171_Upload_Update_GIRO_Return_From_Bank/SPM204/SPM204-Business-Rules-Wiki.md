# SPM204 Business Rules Wiki
## Upload/Update GIRO Return From Bank

**Program:** SPM204 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S171  
**Source:** BIBASSRC/MMSRC  
**Created:** 11/12/2020 by TAYLH  

---

## 1. Module Overview

The Upload/Update GIRO Return From Bank (SPM204) processes GIRO return files received from the bank. After a GIRO refund batch is submitted to the bank (via SPM190), the bank returns a response file indicating which transactions were successful and which were rejected. SPM204 uploads and processes this return file, updating refund record statuses accordingly.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None (no CLP, no SGM580) |
| Access Control | IBM i menu authority |

---

## 3. Source Facts

| Item | Value |
|---|---|
| Created | 11/12/2020 by TAYLH |
| Amended | 09/06/2021: batch# added to file name |
| Files | SPM204FM (WORKSTN), MENUCTL, MENUPRF, APBANK |
| Compile date stamp | 23/06 indicator on first F-spec line (old compile date stamp) |

---

## 4. Business Rules

### BR-001: Bank Return File Upload
SPM204 reads a GIRO return file from the bank. The file location/name is determined by the APBANK configuration record (AP Bank Configuration).

### BR-002: Batch Number in File Name
Following the 09/06/2021 amendment by TAYLH, the batch number is embedded in the return file name. This allows the program to identify which refund batch the return file corresponds to.

### BR-003: APBANK Configuration
APBANK stores the bank-specific file naming conventions, IFS path, and processing parameters. SPM204 reads APBANK to determine where to find the return file.

### BR-004: Status Updates on Processing
For each record in the bank return file:
- Successful transactions: SPMRFH/SPMRFD status updated to indicate bank acceptance
- Rejected transactions: status updated to indicate rejection; reason code stored

### BR-005: Subfile Display of Return Records
SPM204 uses a subfile (SPM204FM WORKSTN) to display the uploaded return records for user review before or after processing.

### BR-006: User Review Step
The user can review the bank return records in the subfile and confirm processing. This provides an audit checkpoint before updating the GIRO refund records.

### BR-007: MENUCTL and MENUPRF
Standard screen header and user profile files are used for display context.

### BR-008: Compile Date Stamp
The 23/06 indicator on the first F-spec line of SPM204 is an old compile date stamp artifact common in OPM RPG programs. It has no functional impact.

---

## 5. Data Files

| File | Role |
|---|---|
| SPM204FM | WORKSTN display file (subfile) |
| MENUCTL | Screen Header Control |
| MENUPRF | Menu User Profile |
| APBANK | AP Bank Configuration |
| SPMRFH | GIRO Refund Header (updated) |
| SPMRFD | GIRO Refund Detail (updated) |

---

## 6. Process Flow

```
1. SPM204 called directly from menu
2. Chain MENUCTL key=1; read MENUPRF
3. Read APBANK for bank file configuration
4. Load bank return file from configured IFS path (batch# in filename)
5. Display return records in subfile for user review
6. User confirms; SPM204 processes each return record:
   - Accepted: status -> confirmed/processed
   - Rejected: status -> rejected; reason stored
7. Completion message; return to menu
```

---

## 7. Integration Points

| File | Purpose | Availability |
|---|---|---|
| APBANK | Bank configuration | Available (BIBASSRC/MMSRC) |
| SPMRFH | GIRO Refund Header | Available (BIBASSRC/MMSRC) |
| SPMRFD | GIRO Refund Detail | Available (BIBASSRC/MMSRC) |
| MENUCTL | Screen header | Available (BIBASSRC/CTLSRC) |
| MENUPRF | User profile | Available (BIBASSRC/CTLSRC) |

---

## 8. Modification History

| Date | Author | Change |
|---|---|---|
| 11/12/2020 | TAYLH | Initial creation |
| 09/06/2021 | TAYLH | Batch# added to bank return file name |

---

## 9. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S170 | Actual Run For GIRO Refund | Submits the GIRO batch to the bank; SPM204 processes the return |
| S154 | GIRO Refund Submitted Batch Enquiry | View of submitted batches |

---

## 10. Source Download Status

None. All source files already staged locally.
