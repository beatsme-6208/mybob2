# User Stories — Seminar Stock Requisition (STC633)

**Module:** Seminar Stock Requisition  
**Program Group:** STC633CL → STC633  
**Menu Reference:** S No 369 — Group 19, Teacher Seminar & Textbook Requisition  
**Document Version:** 1.0  
**Generated:** December 2026  

---

## How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 369 | STC633CL |

---

## US-001 — Access Control
**As an** education staff member, **I want to** be validated before creating a requisition, **so that** only authorised staff can initiate seminar stock orders.

**Priority:** P0 | **Acceptance:** GETUSR EDU/C check; not authorised → silent exit.

## US-002 — Enter Seminar for Requisition
**As an** education staff member, **I want to** enter or search for a seminar that is in Work status and has teacher assignments, **so that** I can create a stock requisition for it.

**Priority:** P0 | **Acceptance:** Valid seminar in Work status with assignments → seminar detail shown. Invalid/no assignments → error shown.

## US-003 — Set Purchase Expiry Date
**As an** education staff member, **I want to** enter a purchase expiry date for the requisition, **so that** the system knows by when the stock must be purchased.

**Priority:** P0 | **Acceptance:** Date must be entered, valid, and in the future. Errors shown for each failure condition.

## US-004 — Accept to Create Requisition
**As an** education staff member, **I want to** press Cmd 07 to submit the requisition, **so that** the stock requisition records are created for the assigned teachers.

**Priority:** P0 | **Acceptance:** All validations pass → STC634CL called; requisition created.

---

## Known Gaps and Business Risks

| Area | What Business Needs to Know |
|------|-----------------------------|
| Work-status dependency | Seminar must be in Work status before requisition can be created. |
| Assignment pre-requisite | Teachers must be assigned first (via STC631). |
| Shared screen format | SCRN2 format is shared with STC628 — changes to the DDS affect both modules. |

---

*End of User Stories — STC633 Seminar Stock Requisition*
