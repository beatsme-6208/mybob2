# SPM204 Complete Functional Specification
## Upload/Update GIRO Return From Bank

**Program:** SPM204 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S171  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Upload/Update GIRO Return From Bank (SPM204) processes the bank's GIRO return response file following a GIRO refund batch run (SPM190). Created 11/12/2020 by TAYLH and amended 09/06/2021 to include the batch number in the file name, SPM204 reads the bank return file (configured via APBANK), displays the records in a subfile for user review, then updates SPMRFH/SPMRFD records to reflect acceptance or rejection by the bank.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Upload/Update GIRO Return From Bank |
| Primary Program | SPM204 |
| Controller CLP | None (direct call) |
| S No | S171 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM204 | RPG OPM | Main upload/update program; SFLLOC subfile; 23 error messages |
| SPM204FM | DDS DSPF | Display file (WORKSTN) |
| APBANK | DDS PF | AP Bank Configuration (file path, format) |
| SPMRFH | DDS PF | GIRO Refund Header (updated on return processing) |
| SPMRFD | DDS PF | GIRO Refund Detail (updated on return processing) |
| MENUCTL | DDS PF | Screen Header Control (CTLSRC) |
| MENUPRF | DDS PF | Menu User Profile (CTLSRC) |

---

## 4. Authentication and Security

No authentication. Called directly from menu. Access via IBM i object authority.

---

## 5. User Interface

### 5.1 Main Screen (Subfile)
Displays bank return records with:
- Refund reference
- Amount
- Bank response status (accepted/rejected)
- Rejection reason (if applicable)
- Batch number

### 5.2 Available Commands

| Key | Action |
|---|---|
| Enter | Confirm processing of return file |
| Roll Up/Down | Scroll subfile |
| F3/F12 | Exit without processing |

---

## 6. Process Flow

```
Entry: User selects "Upload/Update GIRO Return From Bank"
  |
  v
SPM204 called directly
Chain MENUCTL key=1; read MENUPRF
Read APBANK for bank file path configuration
  |
  v
Load bank return file from IFS (batch# in filename)
  |-- File not found --> Error; F3 to exit
  |-- File found --> Load subfile
  |
  v
Display return records for user review
  |-- F3/F12 --> Exit without processing
  |-- Enter --> Confirm and process
  |
  v
For each return record:
  - Accepted: SPMRFH/SPMRFD status -> accepted
  - Rejected: status -> rejected; reason code stored
  |
  v
Processing complete; return to menu
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 7. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Bank return file loaded from IFS path configured in APBANK |
| BR-002 | Batch# embedded in return file name (since 09/06/2021 amendment) |
| BR-003 | APBANK provides bank-specific file naming and path configuration |
| BR-004 | Accepted records: SPMRFH/SPMRFD status updated to accepted state |
| BR-004b | Rejected records: status updated to rejected; bank rejection reason stored |
| BR-005 | Subfile displays all return records for user review before processing |
| BR-006 | User must explicitly confirm (Enter) before record updates are applied |
| BR-007 | MENUCTL/MENUPRF provide screen header and user context |
| BR-008 | 23/06 indicator on first F-spec = old compile date stamp; no functional impact |

---

## 8. User Stories

| Story ID | Title |
|---|---|
| US-001 | Upload Bank GIRO Return File |
| US-002 | Review Return Records Before Processing |
| US-003 | Exit Without Processing |

---

## 9. Modification History

| Date | Author | Description |
|---|---|---|
| 11/12/2020 | TAYLH | Initial creation |
| 09/06/2021 | TAYLH | Batch# added to bank return file name |

---

## 10. Known Gaps and Risks

| Item | Risk | Description |
|---|---|---|
| Bank return file format | Medium | File format details stored in APBANK; not confirmed from staged source |
| IFS file path configuration | Low | APBANK holds path; standard configuration |

---

## 11. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| APBANK | BIBASSRC/MMSRC | Available |
| SPMRFH | BIBASSRC/MMSRC | Available |
| SPMRFD | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
| MENUPRF | BIBASSRC/CTLSRC | Available |
