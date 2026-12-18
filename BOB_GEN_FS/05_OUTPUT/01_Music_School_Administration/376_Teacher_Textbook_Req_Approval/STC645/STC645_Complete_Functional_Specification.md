# Functional Specification — Teacher Textbook Req Approval (STC645)

**Module:** Teacher Textbook Req Approval  
**Program Group:** STC645CL → STC645  
**Menu Reference:** S No 376 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Textbook Requisitions  
**Document Version:** 1.0 | **Generated:** December 2026  
**AS/400 Files Downloaded:** None | **Prepared By:** Bob (AI-assisted reverse engineering)

---

## 1. Module Overview

**Teacher Textbook Req Approval** (STC645) is the approval action module for the seminar textbook requisition process. An authorised SLP group user (minimum level M) selects a Pending seminar, optionally sets an on-behalf-of user, and presses Cmd 07 to approve. On approval, the seminar status transitions from Pending to Completed, and all requisition records linked to the seminar with 'X' status are updated to 'W' (Work) to enable fulfilment.

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 376 | STC645CL |

---

## 3. User Interface

### Screen STC645 — Teacher TextBook Requisition Approval
*(green-screen title: 'Teacher TextBook Requisition Approval')*

| Field | Type | Description |
|-------|------|-------------|
| Approval By | Display | Current approver's name |
| Approval On Behalf | Input | Optional on-behalf-of user ID |
| On-Behalf Name | Display | Resolved name |
| Enter Seminar Number | Input | Seminar to approve |

**Commands:** Cmd 01 = Return, Cmd 02 = User Search (SOE001), Cmd 03 = Seminar Search (STC630), Cmd 07 = Accept

---

## 4. Screen Flow Diagram

```mermaid
flowchart TD
    A([Menu: S No 376]) --> B[STC645CL\nGETUSR SLP/M]
    B -->|Not authorised| Z([Exit])
    B -->|Authorised| C[STC645 Screen\nTeacher TextBook Requisition Approval]
    C -->|Cmd 02| D[SOE001\nUser Search]
    D -->|Selected| C
    C -->|Cmd 03| E[STC630\nSeminar Search P]
    E -->|Selected| C
    C -->|Cmd 07 Valid| F[Update Seminar to C\nUpdate Requisitions X → W]
    F --> C
    C -->|Cmd 01| G([Exit])
```

*Diagram placeholder: diagrams\fig2_STC645_ScreenFlow.jpg*

---

## 5. Business Rules

| Rule ID | Description |
|---------|-------------|
| BR-001 | GETUSR SLP/M authority check |
| BR-002 | Seminar must be found and in Pending status |
| BR-003 | Approver discount authority checked via PRC618 |
| BR-004 | On-behalf-of user must exist in ARSLSP if entered |
| BR-005 | Cmd 03 opens seminar search (Pending filter) |
| BR-006 | Cmd 07 sets seminar to Completed; requisitions X → W |

---

## 6. Error Messages

| Message | Trigger |
|---------|---------|
| The seminar number entered is invalid ! | Seminar not found |
| The seminar specified is not in pending status ! | Status is not P |
| Your discount approval authority is exceeded ! | Approver authority insufficient |

---

## 7. External Dependencies

| Program or File | Purpose |
|-----------------|---------|
| GETUSR | Authority check — SLP group, level M |
| STC630 | Seminar search (Pending filter) |
| SOE001 | User search helper (Cmd 02) |
| PRC618 | Discount authority check |
| Seminar Master (STCSEM) | Update status to Completed |
| Seminar Requisition logical (STCSRHL1) | Update requisition status X → W |
| AR Salesperson (ARSLSP) | Approver name and discount commission |
| Options (OPTIONS) | Control value for user level |

---

## 8. Known Gaps

| Area | What Business Needs to Know |
|------|-----------------------------|
| Discount authority check | ARSLSP must be maintained for all approvers. |
| Approval irreversible | Completed status cannot be reversed here. |
| On-behalf-of approval | Business should confirm this is an authorised practice. |
| Only X→W transition | Only 'X' status requisitions are updated. Business should confirm this is the intended scope. |

---

*End of Functional Specification — STC645 Teacher Textbook Req Approval*
