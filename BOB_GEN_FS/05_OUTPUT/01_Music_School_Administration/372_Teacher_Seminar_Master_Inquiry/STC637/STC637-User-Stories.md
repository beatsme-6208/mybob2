# User Stories — Teacher Seminar Master Inquiry (STC637)

**Module:** Teacher Seminar Master Inquiry  
**Program Group:** STC637CL → STC637  
**Menu Reference:** S No 372 | **Document Version:** 1.0 | **Generated:** December 2026

---

## How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 372 | STC637CL |

---

## US-001 — Access Control
**As an** education staff member, **I want to** be validated before viewing seminar details, **so that** only authorised staff can access seminar records.
**Priority:** P0 | GETUSR EDU/C check; not authorised → silent exit.

## US-002 — View Seminar Detail
**As an** education staff member, **I want to** enter or search for a seminar and view its full details, **so that** I can review the seminar attributes without risk of accidental modification.
**Priority:** P0 | Valid seminar → STC637-2 detail view shown with all fields (read-only). Invalid → error shown.

## US-003 — Drill Down to Stock Inquiry
**As an** education staff member, **I want to** press Cmd 03 from the seminar detail screen to open the stock inquiry, **so that** I can see which teachers have requisitions for this seminar.
**Priority:** P1 | Cmd 03 on STC637-2 opens STC638 for the same seminar.

---

## Known Gaps

| Area | What Business Needs to Know |
|------|-----------------------------|
| Read-only | Changes require STC628. |
| Any status viewable | No restriction on seminar status for viewing. |

---

*End of User Stories — STC637 Teacher Seminar Master Inquiry*
