# SPM196 Business Rules Wiki
## Select GIRO Refund Request For Processing

**Program:** SPM196 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S167  
**Source:** BIBASSRC/MMSRC  
**Created:** 25/09/2020 by TAYLH  

---

## 1. Module Overview

The Select GIRO Refund Request For Processing (SPM196) is an interactive program that allows users to select GIRO refund records for batch processing. The selection is keyed by bank code and branch, and the selected records are grouped for submission to the GIRO refund batch run (SPM188/SPM190).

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
| Created | 25/09/2020 by TAYLH |
| Files | SPM196FM (WORKSTN), MENUCTL, MENUPRF, BNKCOD, BNKBRN, SPMRFH, SPMRFHL5, SPMPYH |
| Key file for selection | SPMRFHL5 (logical view on SPMRFH, ordered by bank code/branch) |

---

## 4. Business Rules

### BR-001: Bank Code and Branch as Selection Keys
The user enters a bank code and optionally a branch code. SPMRFHL5 (a logical view on SPMRFH keyed by bank code/branch) is used to retrieve matching refund records for selection.

### BR-002: BNKCOD and BNKBRN Validation
Before displaying refund records, the program validates the entered bank code against BNKCOD (Bank Code Reference) and the branch against BNKBRN (Bank Branch Reference) to ensure valid selections.

### BR-003: Payment Header Cross-Reference
SPMPYH (Payment Header) is opened to cross-reference payment information associated with the GIRO refund records being selected.

### BR-004: User Selection for Batch
The user marks individual GIRO refund records for inclusion in the next batch run. Selected records are updated with a batch selection flag.

### BR-005: No Authentication
SPM196 is called directly without a CLP or SGM580 check. Access is via IBM i menu authority.

### BR-006: MENUPRF for User Context
MENUPRF is read to obtain the current user's context (school restrictions, access level) for filtering the displayed records.

### BR-007: Integration with Batch Programs
Records selected in SPM196 are subsequently processed by the trial run (SPM188) and actual run (SPM190) GIRO refund batch programs.

---

## 5. Data Files

| File | Role |
|---|---|
| SPM196FM | WORKSTN display file |
| MENUCTL | Screen Header Control |
| MENUPRF | Menu User Profile |
| BNKCOD | Bank Code Reference |
| BNKBRN | Bank Branch Reference |
| SPMRFH | GIRO Refund Header |
| SPMRFHL5 | Logical view on SPMRFH, keyed by bank code/branch |
| SPMPYH | Payment Header |

---

## 6. Process Flow

```
1. SPM196 called directly from menu
2. Chain MENUCTL key=1; read MENUPRF
3. User enters bank code and branch
4. Validate against BNKCOD and BNKBRN
5. SETLL SPMRFHL5 by bank code/branch; READ loop loads subfile
6. User marks records for selection (Enter)
7. Selected records updated with batch selection flag
8. Return to menu; records ready for SPM188/SPM190
```

---

## 7. Integration Points

| File | Purpose | Availability |
|---|---|---|
| BNKCOD | Bank Code Reference | Available (BIBASSRC/MMSRC) |
| BNKBRN | Bank Branch Reference | Available (BIBASSRC/MMSRC) |
| SPMRFH | GIRO Refund Header | Available (BIBASSRC/MMSRC) |
| SPMRFHL5 | Logical by bank/branch | Available (BIBASSRC/MMSRC) |
| SPMPYH | Payment Header | Available (BIBASSRC/MMSRC) |
| MENUCTL | Screen header | Available (BIBASSRC/CTLSRC) |
| MENUPRF | User profile | Available (BIBASSRC/CTLSRC) |

---

## 8. Modification History

| Date | Author | Change |
|---|---|---|
| 25/09/2020 | TAYLH | Initial creation |

---

## 9. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S168 | GIRO Refund Request For Process | Displays selected batch for confirmation |
| S169 | Trial Run GIRO Refund Listing | Trial run of selected records |
| S170 | Actual Run For GIRO Refund | Actual batch processing of selected records |

---

## 10. Source Download Status

None. All source files already staged locally.
