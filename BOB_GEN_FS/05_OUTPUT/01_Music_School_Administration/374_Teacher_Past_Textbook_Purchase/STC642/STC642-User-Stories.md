# User Stories — Teacher Past Textbook Purchase (STC642)

**Module:** Teacher Past Textbook Purchase  
**Program Group:** STC642CL → STC642  
**Menu Reference:** S No 374 | **Document Version:** 1.0 | **Generated:** December 2026

---

## How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 374 | STC642CL |

---

## US-001 — Access Control
**As an** education staff member, **I want to** be validated before viewing purchase records, **so that** only authorised staff can view textbook purchase history.
**Priority:** P0 | GETUSR EDU/C check; not authorised → silent exit.

## US-002 — View Past Textbook Purchases for a Member
**As an** education staff member, **I want to** enter a membership number to see all past textbook purchases, **so that** I can review what a teacher has bought through the seminar system.
**Priority:** P0 | Valid member → subfile shows SKU-level purchase rows. Invalid → error shown.

## US-003 — Search for a Member
**As an** education staff member, **I want to** search for a teacher member by name using Cmd 03, **so that** I can find their purchases without memorising the membership number.
**Priority:** P1 | Cmd 03 opens MKT605; selection reloads subfile.

## US-004 — View POS Receipt Detail
**As an** education staff member, **I want to** select "I" beside a purchase row, **so that** I can view the full POS receipt for that textbook purchase.
**Priority:** P1 | "I" opens POS526 for the receipt associated with the row.

## US-005 — View Seminar Stock Inquiry
**As an** education staff member, **I want to** select "S" beside a purchase row, **so that** I can see the seminar-level stock inquiry for that purchase.
**Priority:** P2 | "S" opens STC638 for the associated seminar.

---

## Known Gaps

| Area | What Business Needs to Know |
|------|-----------------------------|
| Read-only module | No changes can be made here. |
| Receipt may be absent | "I" on a row without a receipt number will find no POS data. |

---

*End of User Stories — STC642 Teacher Past Textbook Purchase*
