# SPM188 Business Rules Wiki
## Trial Run GIRO Refund and Listing

**Program:** SPM188CL / SPM188  
**Domain:** Refund and Payment Management  
**Module S No:** S169  
**Source:** BIBASSRC/MMSRC  
**Created:** 11/09/2020 by TAYLH  

---

## 1. Module Overview

The Trial Run GIRO Refund and Listing (SPM188) provides a dry-run capability for the GIRO refund batch process. It produces a trial listing report without updating any records, allowing finance staff to verify the batch before committing to the actual run.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None documented (may use standard MBRGET pattern) |
| Access Control | IBM i menu authority |

---

## 3. CL Controller Pattern

SPM188CL follows the work file member pattern:

- Calls MBRGET to obtain a unique work file member name (WRKLBL)
- QPWQDT (8,0) and CPWQDT (8A) hold the numeric and character form of the processing date
- Calls SPM188 for interactive parameter entry
- Submits the trial batch job to a job queue

---

## 4. CL Parameters

| Parameter | Type | Description |
|---|---|---|
| WRKLBL work file | 8A | Work file member (from MBRGET) |
| QPWQDT | 8,0 | Processing date (numeric YYYYMMDD) |
| CPWQDT | 8A | Processing date (character) |

---

## 5. Business Rules

### BR-001: Trial Run (No File Updates)
The trial run reads the selected GIRO refund records and produces a listing report but does NOT update any file records. This protects against errors before the actual run.

### BR-002: Work File Member Isolation
MBRGET provides a unique member name for the WRKLBL work file, preventing concurrent trial run sessions from conflicting.

### BR-003: Processing Date
QPWQDT specifies the processing date for the trial run. This date appears on the trial listing report.

### BR-004: Batch Job Submission
After the user confirms parameters in SPM188, the CL submits a batch job for the trial run listing. The interactive session completes; the report is generated asynchronously.

### BR-005: Report Output
The trial listing shows which GIRO refund records would be processed in the actual run, with amounts and totals.

---

## 6. Data Files

| File | Role |
|---|---|
| WRKLBL | Work file (per-session member) |
| SPMRFH | GIRO Refund Header (selected records) |
| MENUCTL | Screen Header Control |

---

## 7. Process Flow

```
1. MBRGET assigns unique member name
2. ADDMBR creates WRKLBL member
3. CL calls SPM188 with processing date
4. User confirms parameters
5. Batch job submitted for trial listing
6. CL cleans up work file
7. Report generated asynchronously
```

---

## 8. Integration Points

| Program / File | Purpose | Availability |
|---|---|---|
| MBRGET | Work file member generation | Library UNKNOWN (not in BIBASSRC) |
| WRKLBL | Work label file | BIBASSRC/MMSRC (assumed) |
| SPMRFH | GIRO Refund Header | Available (BIBASSRC/MMSRC) |
| MENUCTL | Screen header | Available (BIBASSRC/CTLSRC) |

---

## 9. Modification History

| Date | Author | Change |
|---|---|---|
| 11/09/2020 | TAYLH | Initial creation |

---

## 10. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S167 | Select GIRO Refund Request | Pre-selection step |
| S168 | GIRO Refund Request For Process | Confirmation view |
| S170 | Actual Run For GIRO Refund | Actual batch (follow-up to trial) |

---

## 11. Source Download Status

None. All source files already staged locally.
