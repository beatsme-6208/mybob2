# SPM849 Complete Functional Specification
## Authorise Deposit Refund

**Program:** SPM849CL / SPM849  
**Domain:** Refund and Payment Management  
**Module S No:** S153  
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

The Authorise Deposit Refund function (SPM849) allows an authorised user to approve deposit refund requests raised against student accounts. The CL controller (SPM849CL) is notably different from other refund authorisation programs: it does NOT use SGM580 for authentication. Instead, it uses a work file member pattern (MBRGET / ADDMBR / ADDLFMBR) to create a per-session staging area in WRKPAY before invoking the interactive RPG program.

This function is specific to deposit-type refunds (registration and instrument deposits) as opposed to recurring payment or GIRO refunds.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Authorise Deposit Refund |
| Primary Program | SPM849 |
| Controller CLP | SPM849CL |
| Green-Screen Title | (not confirmed from staged source) |
| S No | S153 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM849CL | CLP | Controller -- MBRGET/ADDMBR/ADDLFMBR work file; calls SPM849; cleanup |
| SPM849 | RPG OPM | Main authorisation program |
| SPM849FM | DDS DSPF | Display file |
| WRKPAY | DDS PF | Work Payment file (physical) |
| WRKPAYL1 | DDS LF | Logical view on WRKPAY |
| MENUCTL | DDS PF | Screen Header Control (CTLSRC) |
| MENUPRF | DDS PF | Menu User Profile (CTLSRC) |

---

## 4. Authentication and Security

**Key Finding: No SGM580 authentication.**

| Item | Value |
|---|---|
| Auth Program | None |
| Auth Method | IBM i menu object authority |
| Access Control | Job profile / menu authority only |

This is an atypical design compared to SPM588CL and SPM935CL which both use SGM580. The implication is that any IBM i user who can navigate to this menu option via the system menu has access to the authorisation function.

---

## 5. User Interface

### 5.1 Screen Overview
The SPM849 screen displays the deposit refund request details loaded into the work file for the current session:

- Student number and name
- Deposit type (registration / instrument)
- Deposit amount
- Refund reason
- Current status

### 5.2 Available Commands

| Key | Action |
|---|---|
| Enter | Authorise the displayed record |
| F3/F12 | Exit without authorising |

---

## 6. Process Flow

```
Entry: User selects "Authorise Deposit Refund" from menu
  |
  v
SPM849CL calls MBRGET --> unique member name assigned
  |
  v
ADDMBR adds member to WRKPAY physical file
ADDLFMBR adds member to WRKPAYL1 logical view
  |
  v
SPM849 called: loads deposit refund data into work file
  |
  v
User reviews deposit refund details on screen
  |-- F3/F12 --> Exit
  |-- Enter --> Authorise
  |
  v
Status updated to 'A'; return to CL
  |
  v
CL deletes work file members (ZAPMBR / RMVM)
Return to menu
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 7. Data Model

| File | Role | Key Fields |
|---|---|---|
| WRKPAY | Work staging file | Member name + txn key |
| WRKPAYL1 | Logical view | Keyed access to WRKPAY |
| MENUCTL | Screen header | Key=1 singleton |
| MENUPRF | User profile | User ID and level |

---

## 8. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Each session receives a unique work file member name via MBRGET to prevent concurrency conflicts |
| BR-002 | This function handles deposit refunds only; GIRO and cheque refunds are handled by separate programs |
| BR-003 | No SGM580 authentication; access controlled by IBM i job/menu authority only |
| BR-004 | Work file members must be deleted by the CL after session completion |
| BR-005 | On authorisation, refund record status is updated to 'A' |
| BR-006 | WRKPAYL1 logical member is added alongside WRKPAY physical member for keyed access |
| BR-007 | Concurrent user sessions are protected by unique member names from MBRGET |

---

## 9. User Stories

| Story ID | Title |
|---|---|
| US-001 | Authorise a Deposit Refund |
| US-002 | Session Isolation |
| US-003 | Exit Without Authorising |

---

## 10. Error Handling

| Condition | Response |
|---|---|
| MBRGET failure | CL exits; no interactive session started |
| Record already authorised | SPM849 displays current status; no update |
| Work file cleanup failure | Orphan member may remain in WRKPAY; manual RMVM required |

---

## 11. Integration Points

| Program / File | Availability | Purpose |
|---|---|---|
| MBRGET | Library UNKNOWN (not in BIBASSRC) | Work file member name generation |
| ADDMBR | Library UNKNOWN | Add physical file member |
| ADDLFMBR | Library UNKNOWN | Add logical file member |
| WRKPAY | Available (BIBASSRC/MMSRC) | Work payment staging |
| WRKPAYL1 | Available (BIBASSRC/MMSRC) | Keyed logical view |
| MENUCTL | Available (BIBASSRC/CTLSRC) | Screen header |
| MENUPRF | Available (BIBASSRC/CTLSRC) | User profile |

---

## 12. Batch / Scheduled Processing

This function is interactive only. No batch submission occurs within this program.

---

## 13. Modification History

| Date | Author | Description |
|---|---|---|
| Original | TAYLH | Initial creation |

---

## 14. Known Gaps and Risks

| Item | Risk Level | Description |
|---|---|---|
| No SGM580 authentication | High | Anyone with menu access can authorise deposit refunds; potential unauthorised approvals |
| MBRGET / ADDMBR / ADDLFMBR library unknown | Medium | These utilities are not confirmed in BIBASSRC; migration risk |
| SPM849FM not confirmed staged | Low | Field names inferred |

---

## 15. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| MBRGET | Library UNKNOWN | Not found |
| ADDMBR | Library UNKNOWN | Not found |
| ADDLFMBR | Library UNKNOWN | Not found |
| WRKPAY | BIBASSRC/MMSRC | Available |
| WRKPAYL1 | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
| MENUPRF | BIBASSRC/CTLSRC | Available |
