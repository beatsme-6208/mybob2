# SPM935 Complete Functional Specification
## Cancel CHQ/GIRO Refund Request

**Program:** SPM935CL / SPM935  
**Domain:** Refund and Payment Management  
**Module S No:** S151  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## Table of Contents

1. Executive Summary
2. Module Identity
3. Source Files Inventory
4. Authentication and Security
5. User Interface
6. Process Flow
7. Data Model
8. Business Rules
9. User Stories
10. Error Handling
11. Integration Points
12. Batch / Scheduled Processing
13. Modification History
14. Known Gaps and Risks
15. Appendix A: Dependency Matrix

---

## 1. Executive Summary

The Cancel CHQ/GIRO Refund Request function (SPM935) allows an authorised school user to cancel one or more cheque or GIRO refund requests that are currently in Requested ('R') status. The function is accessed via a CL controller (SPM935CL) which first authenticates the user through SGM580, then passes routing parameters to the interactive RPG program.

The core purpose is to withdraw a refund request from the processing queue before the next batch run executes. Once a record is cancelled, it is excluded from future batch processing and the cancellation is recorded with a full audit trail.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Cancel CHQ/GIRO Refund Request |
| Primary Program | SPM935 |
| Controller CLP | SPM935CL |
| Green-Screen Title | (not confirmed from staged source) |
| S No | S151 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM935CL | CLP | Controller -- auth via SGM580; passes REFTXN, RSTS, BCH#, CANCO2 |
| SPM935 | RPG OPM | Main cancel program; subfile selection and status update |
| SPM935FM | DDS DSPF | Display file for subfile and control record |
| SPMRFH | DDS PF | GIRO Refund Header |
| SPMCHQ | DDS PF | Cheque Refund Record |
| MENUCTL | DDS PF | Screen Header Control (CTLSRC) |
| MENUPRF | DDS PF | Menu User Profile (CTLSRC) |

---

## 4. Authentication and Security

The CL controller SPM935CL invokes SGM580 with the following parameters:

| Parameter | Value |
|---|---|
| User Group | SCH |
| Minimum Level | 1 |
| Program Name | SPM935 |

If authentication fails, SPM935CL exits without calling SPM935. No unauthenticated access to the interactive program is possible.

---

## 5. User Interface

### 5.1 Screen Layout

The main screen is a subfile displaying refund request records filtered by batch number and status 'R'. Key columns include:

- Refund transaction type (CHQ or GIRO)
- Student number
- Refund amount
- Requested date
- Selection field (enter 'X' or '4' to select for cancellation)

The screen header (provided by MENUCTL) shows the school name and current date.

### 5.2 Available Commands

| Key | Action |
|---|---|
| Enter | Confirm selected cancellations |
| F3/F12 | Exit without changes |
| Roll Up/Down | Scroll the subfile |

---

## 6. Process Flow

```
Entry: User selects "Cancel CHQ/GIRO Refund Request" from menu
  |
  v
SPM935CL calls SGM580 (auth: SCH, level 1, PRGNM='SPM935')
  |-- Auth fail --> Exit to menu
  |-- Auth pass --> Continue
  |
  v
SPM935CL calls SPM935 with REFTXN='Q', RSTS='R', BCH#, CANCO2
  |
  v
SPM935 reads SPMRFH / SPMCHQ records where status='R' and batch=BCH#
  |-- No records --> Display message; allow exit
  |-- Records found --> Load subfile
  |
  v
User reviews subfile; selects records for cancellation
  |-- F3/F12 --> Exit without changes
  |-- Enter with selections --> Process cancellations
  |
  v
For each selected record:
  - Update status from 'R' to 'C'
  - Write cancelling user ID, date, CANCO2 code
  |
  v
Display confirmation; return to menu
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 7. Data Model

| File | Role | Key Fields |
|---|---|---|
| SPMRFH | GIRO Refund Header | RFTTXN (PK), RFTSTUS, RFTBCH |
| SPMCHQ | Cheque Refund Record | CHQNUM (PK), CHQSTUS, CHQBCH |
| MENUCTL | Screen Header Control | Key=1 (singleton) |
| MENUPRF | Menu User Profile | MPUID (user ID) |

---

## 8. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Only refund requests in status 'R' (Requested) are eligible for cancellation |
| BR-002 | Parameter REFTXN='Q' routes to the cancellation display mode |
| BR-003 | Batch number (BCH#) limits the displayed records to a specific refund batch |
| BR-004 | Access requires SGM580 authentication: group SCH, level >= 1 |
| BR-005 | Cancellation is irreversible through this function; a new request must be raised if needed |
| BR-006 | Secondary cancel code (CANCO2) is stored on each cancelled record |
| BR-007 | Both CHQ and GIRO refund types are handled by the same program |
| BR-008 | Audit trail: cancelling user ID, date, and CANCO2 written to each cancelled record |

---

## 9. User Stories

| Story ID | Title | Summary |
|---|---|---|
| US-001 | Cancel a Requested Refund | Select 'R' status records and transition to 'C' |
| US-002 | View Records Pending Cancellation | Browse subfile before deciding |
| US-003 | Exit Without Cancellation | Abandon without changes |

---

## 10. Error Handling

| Condition | Response |
|---|---|
| No records in 'R' status for given batch | Display informational message; F3 to exit |
| Record status changed since subfile loaded | Reject with conflict message on attempt to cancel |
| Authentication failure | CL exits; user returned to menu |
| Invalid selection option | Error message; cursor returned to field |

---

## 11. Integration Points

| Program / File | Availability | Purpose |
|---|---|---|
| SGM580 | Available (BIBASSRC/SCSRC) | School user authentication |
| MENUCTL | Available (BIBASSRC/CTLSRC) | Screen header |
| MENUPRF | Available (BIBASSRC/CTLSRC) | User profile |
| SPMRFH | Available (BIBASSRC/MMSRC) | GIRO refund records |
| SPMCHQ | Available (BIBASSRC/MMSRC) | Cheque refund records |

---

## 12. Batch / Scheduled Processing

This function is interactive only. No batch submission is performed. The batch that would have processed the cancelled records is a separate program invoked from the GIRO/cheque refund batch menu.

---

## 13. Modification History

| Date | Author | Description |
|---|---|---|
| Original | TAYLH | Initial creation |

---

## 14. Known Gaps and Risks

| Item | Risk Level | Description |
|---|---|---|
| SPM935FM source not confirmed staged | Low | Display file not retrieved; field names inferred from business logic |
| Cancellation irreversibility | Medium | No undo function exists; operator errors require new refund request |

---

## 15. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
| MENUPRF | BIBASSRC/CTLSRC | Available |
| SPMRFH | BIBASSRC/MMSRC | Available |
| SPMCHQ | BIBASSRC/MMSRC | Available |
| DATE10 | BIBASSRC/CTLSRC | Available |
| DAT507 | BIBASSRC/CTLSRC | Available |
