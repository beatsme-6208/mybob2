# User Stories — Void Teacher Textbook Requisition (STC646)

**Module:** Void Teacher Textbook Requisition  
**Program Group:** STC646CL → STC646  
**Menu Reference:** S No 371 | **Document Version:** 1.0 | **Generated:** December 2026

---

## How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 371 | STC646CL |

---

## US-001 — Access Control
**As an** education staff member, **I want to** be validated before voiding a requisition, **so that** only authorised staff can void records.
**Priority:** P0 | GETUSR EDU/C check; not authorised → silent exit.

## US-002 — Load a Requisition to Void
**As an** education staff member, **I want to** enter or search for a requisition number to review its details before voiding, **so that** I confirm I am voiding the correct record.
**Priority:** P0 | Valid non-C/non-V requisition → membership and expiry shown. Invalid → error shown.

## US-003 — Confirm Void
**As an** education staff member, **I want to** press Cmd 07 to void the requisition, **so that** the record is permanently marked as voided and no further purchases can be made against it.
**Priority:** P0 | Cmd 07 sets requisition status to 'V'; updating user and date recorded.

---

## Known Gaps

| Area | What Business Needs to Know |
|------|-----------------------------|
| Void is irreversible | Voided requisitions cannot be re-activated. |
| No confirmation step | Void executes immediately on Cmd 07. |

---

*End of User Stories — STC646 Void Teacher Textbook Requisition*
