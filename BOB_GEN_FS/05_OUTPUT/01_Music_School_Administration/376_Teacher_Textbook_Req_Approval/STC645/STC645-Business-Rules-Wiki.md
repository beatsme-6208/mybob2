# Business Rules Wiki — Teacher Textbook Req Approval (STC645)

**Module:** Teacher Textbook Req Approval  
**Program Group:** STC645CL → STC645  
**Menu Reference:** S No 376 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Textbook Requisitions  
**Document Version:** 1.0  
**Generated:** December 2026  
**AS/400 Files Downloaded:** None (all source pre-staged)

---

## 1. System Overview

This module allows authorised Sales (SLP group, minimum level M) users to approve a teacher textbook requisition seminar. The approver enters a seminar number in Pending (P) status and confirms approval via Cmd 07. On acceptance, the seminar status is updated to 'C' (Completed), and all associated requisition records with status 'X' are updated to 'W' (Work) to allow fulfilment. The approver can optionally act on behalf of another user (Cmd 02). The module validates the approver's discount authority before completing the approval.

| Program | Type | Purpose |
|---------|------|---------|
| STC645CL | CL Controller | Entry point; validates SLP user at minimum level M via GETUSR; passes JDA user ID to STC645 |
| STC645 | RPG Approval | Seminar approval — updates seminar to Completed and requisition records to Work status |

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 376 | STC645CL |

---

## 3. Business Rules

### BR-001 — SLP User Authority Required
STC645CL calls GETUSR to verify the user is a valid Sales (SLP) group user at minimum level M. If not authorised (CANCOD ≠ 'OK'), the module exits. The JDA user ID is passed to STC645.

### BR-002 — Seminar Number Must Be Valid and in Pending Status
If not found: *"The seminar number entered is invalid !"* If not in Pending status: *"The seminar specified is not in pending status !"*

### BR-003 — Approval Authority Checked Against Discount Limits
The system checks the approver's discount commission authority (SPCOMM from ARSLSP) against the requisition records via PRC618. If the approval authority is insufficient: *"Your discount approval authority is exceeded !"*

### BR-004 — On-Behalf-Of Approval (Cmd 02)
If a supervisor's user ID is set, the system checks whether the approval user (or the on-behalf-of user) has the required authority level. The on-behalf-of user must exist in ARSLSP.

### BR-005 — Seminar Search (Cmd 03)
Pressing Cmd 03 opens STC630 to search for a seminar in Pending status.

### BR-006 — Accept Updates Seminar and Requisition Records
On Cmd 07 (Accept):
1. The seminar record is updated: status → 'C' (Completed), updated-by user and date recorded.
2. All requisition header records linked to the seminar with status 'X' are updated to 'W' (Work).

---

## 4. Screen Description

### Screen STC645 — Teacher TextBook Requisition Approval
*(green-screen title: 'Teacher TextBook Requisition Approval')*

| Field | Type | Description |
|-------|------|-------------|
| Approval By | Display | Current approver's name (from ARSLSP) |
| Approval On Behalf | Input | Optional; on-behalf-of user ID |
| On-Behalf Name | Display | Resolved name of on-behalf user |
| Enter Seminar Number | Input | Seminar to approve |

**Commands:** Cmd 01 = Return, Cmd 02 = User Search (SOE001 — available if not supervisor level 26), Cmd 03 = Search Seminar (STC630, Pending filter), Cmd 07 = Accept (approve)

---

## 5. Validation Rules

| Rule | Condition | Failure |
|------|-----------|---------|
| Authority check | SLP user level M | Module exits |
| Seminar must be found | Seminar Number | Error shown |
| Seminar must be Pending | Seminar Status | Error shown |
| On-behalf user must exist | On-Behalf ID | Error shown |
| Approval authority sufficient | Discount commission check | Error shown |

---

## 6. Error Messages

| Message | When Shown |
|---------|-----------|
| The seminar number entered is invalid ! | Seminar not found |
| The seminar specified is not in pending status ! | Status is not P |
| Your discount approval authority is exceeded ! | Approver authority is insufficient |

---

## 7. External Interfaces

| Program or File | Purpose |
|-----------------|---------|
| GETUSR | Authority check — SLP group, level M |
| STC630 | Seminar search helper (Pending filter) |
| SOE001 | User (salesperson) search helper (Cmd 02) |
| PRC618 | Discount authority check |
| Seminar Master (STCSEM) | Seminar header (update) |
| Seminar Requisition logical (STCSRHL1) | Requisition records by seminar (update) |
| AR Salesperson (ARSLSP) | Provides approver name and discount commission |
| Options table (OPTIONS) | Provides control value for user level check |

---

## 8. Known Gaps and Business Risks

| Area | What Business Needs to Know |
|------|-----------------------------|
| Discount authority check | The approval is gated on the approver's discount commission authority (PRC618). Business must ensure ARSLSP records are up to date for all approvers. |
| On-behalf-of approval | The on-behalf-of option allows a supervisor to approve on behalf of a delegate. Business should confirm this is an authorised practice. |
| Approval is irreversible | Once a seminar is set to Completed (C), it cannot be re-opened for approval through this module. |
| Requisition records updated | All 'X' status requisition records linked to the seminar are updated to 'W' on approval. Business should confirm that only 'X' status records should transition. |

---

*End of Business Rules Wiki — STC645 Teacher Textbook Req Approval*
