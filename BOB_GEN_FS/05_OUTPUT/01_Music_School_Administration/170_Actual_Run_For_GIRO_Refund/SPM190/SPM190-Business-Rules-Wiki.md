# SPM190 Business Rules Wiki
## Actual Run For GIRO Refund Process

**Program:** SPM190CL / SPM190  
**Domain:** Refund and Payment Management  
**Module S No:** S170  
**Source:** BIBASSRC/MMSRC  
**Created:** 14/09/2020 by TAYLH  

---

## 1. Module Overview

The Actual Run For GIRO Refund Process (SPM190) is the execution step of the GIRO refund batch workflow. After the user has selected records (SPM196), reviewed them (SPM197), and optionally run a trial (SPM188), SPM190 performs the actual GIRO refund batch processing — updating record statuses, generating the GIRO transaction file, and producing the final batch register.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None documented (work file pattern) |
| Access Control | IBM i menu authority + KEY1='KG' gate |

---

## 3. CL Controller Parameters

| Parameter | Type | Description |
|---|---|---|
| KEY1 | 2A | Authorization key; must be 'KG' to submit actual batch |
| QPWQDT | 8,0 | Processing date (numeric YYYYMMDD) |
| CPWQDT | 8A | Processing date (character) |
| BCH | 8,0 | Batch number assigned for this run |
| MBR1 | 8A | Work file member name |

---

## 4. Business Rules

### BR-001: KEY1='KG' Gate
The actual run only proceeds when KEY1='KG'. This two-character key acts as a secondary authorization gate, preventing accidental submission of the actual run.

### BR-002: Batch Number Assignment
The BCH parameter holds the batch number for this actual run. All refund records processed in this run are tagged with this batch number for traceability.

### BR-003: Work File Member Isolation
MBR1 provides a unique member name for per-session work file isolation, following the standard MBRGET pattern.

### BR-004: Processing Date
QPWQDT/CPWQDT specify the GIRO processing date that will appear on the transaction file submitted to the bank.

### BR-005: Actual File Updates
Unlike the trial run (SPM188), SPM190 updates SPMRFH records (status changed to 'P' Processed), creates the GIRO transaction file for the bank, and produces the final batch register.

### BR-006: GIRO File Generation
After processing, a GIRO transaction file is generated for submission to the bank. The format and destination of this file are configured in APBANK (AP Bank Configuration).

### BR-007: Post-Run Status
All processed refund records have status updated to 'P' (Processed). These records no longer appear in selection screens for future runs.

---

## 5. Data Files

| File | Role |
|---|---|
| SPMRFH | GIRO Refund Header (updated to 'P') |
| SPMRFD | GIRO Refund Detail |
| SPMGRH | GIRO Refund Batch Header (new batch record written) |
| MBR1 work file | Per-session staging |
| MENUCTL | Screen Header Control |

---

## 6. Process Flow

```
1. MBRGET assigns unique MBR1 member
2. CL calls SPM190 with KEY1='KG', BCH, QPWQDT/CPWQDT
3. SPM190 reads selected SPMRFH records
4. For each record: status -> 'P'; batch# set to BCH
5. GIRO transaction file generated
6. SPMGRH batch header record written
7. Batch register report produced
8. CL cleans up work file
```

---

## 7. Integration Points

| Program / File | Purpose | Availability |
|---|---|---|
| SPMRFH | GIRO Refund Header (updated) | Available (BIBASSRC/MMSRC) |
| SPMRFD | GIRO Refund Detail | Available (BIBASSRC/MMSRC) |
| SPMGRH | Batch Header (written) | Available (BIBASSRC/MMSRC) |
| MENUCTL | Screen header | Available (BIBASSRC/CTLSRC) |
| MBRGET | Work file member generation | Library UNKNOWN |

---

## 8. Modification History

| Date | Author | Change |
|---|---|---|
| 14/09/2020 | TAYLH | Initial creation |

---

## 9. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S167 | Select GIRO Refund Request | Pre-selection step |
| S169 | Trial Run GIRO Refund Listing | Trial before actual run |
| S171 | Upload/Update GIRO Return From Bank | Post-processing of bank return file |

---

## 10. Source Download Status

None. All source files already staged locally.
