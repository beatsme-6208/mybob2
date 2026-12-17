# SPM197 Business Rules Wiki
## GIRO Refund Request For Process (Batch Selection List)

**Program:** SPM197 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S168  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The GIRO Refund Request For Process (SPM197) displays the GIRO refund records that have been selected for batch processing (via SPM196) for user review and confirmation before the actual batch run is submitted. This is the confirmation view between selection and execution.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None (no CLP, no SGM580) |
| Access Control | IBM i menu authority |

---

## 3. Business Rules

### BR-001: Displays Pre-Selected Records
SPM197 reads GIRO refund records that have been flagged for batch processing by SPM196. Only records with the selection flag set are displayed.

### BR-002: Confirmation Before Batch
The purpose is to give the user one final review opportunity before the records proceed to the trial run (SPM188) or actual run (SPM190).

### BR-003: No New Selection
Unlike SPM196, SPM197 does not allow the user to change the selection. It is a view-only confirmation screen.

### BR-004: Batch Grouping Visible
Records are displayed grouped by bank code/branch (the same grouping used in SPM196), allowing the user to confirm the batch composition.

### BR-005: No Authentication
Called directly without CLP; IBM i menu authority.

---

## 4. Data Files

| File | Role |
|---|---|
| SPMRFH | GIRO Refund Header (selected records) |
| MENUCTL | Screen Header Control |

---

## 5. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S167 | Select GIRO Refund Request For Processing | Preceding selection step |
| S169 | Trial Run GIRO Refund Listing | Trial batch run |
| S170 | Actual Run For GIRO Refund | Actual batch execution |

---

## 6. Source Download Status

None. All source files already staged locally.
