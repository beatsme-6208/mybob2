# User Stories — Teacher Textbook Req Approval (STC645)

**Module:** Teacher Textbook Req Approval  
**Program Group:** STC645CL → STC645  
**Menu Reference:** S No 376 | **Document Version:** 1.0 | **Generated:** December 2026

---

## How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 376 | STC645CL |

---

## US-001 — Authority Check (SLP Group)
**As a** sales approver, **I want to** be validated as an SLP group user at minimum level M before approving a requisition, **so that** only authorised approvers can complete the approval.
**Priority:** P0 | GETUSR SLP/M check; not authorised → exit.

## US-002 — Enter Seminar to Approve
**As a** sales approver, **I want to** enter or search for a seminar in Pending status, **so that** I can review and approve its textbook requisitions.
**Priority:** P0 | Valid Pending seminar → approval screen shown. Invalid/not Pending → error shown.

## US-003 — Approve on Behalf of Another User (Optional)
**As a** senior approver, **I want to** optionally enter an on-behalf-of user ID, **so that** the approval is recorded under a delegate's authority.
**Priority:** P1 | On-behalf user must exist in ARSLSP. Invalid user → error shown.

## US-004 — Approve the Seminar
**As a** sales approver, **I want to** press Cmd 07 to approve the seminar, **so that** the seminar moves to Completed status and teachers can proceed to purchase their textbooks.
**Priority:** P0 | Approval authority check passes → seminar updated to 'C'; requisition 'X' records updated to 'W'.

---

## Known Gaps

| Area | What Business Needs to Know |
|------|-----------------------------|
| Discount authority check | ARSLSP records must be up to date for all approvers. |
| Approval is irreversible | Completed status cannot be reversed through this module. |
| On-behalf-of practice | Business should confirm the on-behalf approval is authorised. |

---

*End of User Stories — STC645 Teacher Textbook Req Approval*
