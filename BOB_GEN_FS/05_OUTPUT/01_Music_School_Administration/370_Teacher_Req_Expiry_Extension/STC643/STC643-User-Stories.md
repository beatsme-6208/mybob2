# User Stories — Teacher Requisition Expiry Extension (STC643)

**Module:** Teacher Requisition Expiry Extension  
**Program Group:** STC643CL → STC643  
**Menu Reference:** S No 370 | **Document Version:** 1.0 | **Generated:** December 2026

---

## How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 370 | STC643CL |

---

## US-001 — Access Control
**As an** education staff member, **I want to** be validated before extending a requisition expiry, **so that** only authorised staff can modify requisition dates.
**Priority:** P0 | GETUSR EDU/C check; not authorised → silent exit.

## US-002 — Load a Requisition
**As an** education staff member, **I want to** enter or search for a requisition number, **so that** I can see its current expiry date and member details.
**Priority:** P0 | Valid Work or Partial status requisition → membership and current expiry shown. Invalid → error shown.

## US-003 — Enter New Expiry Date
**As an** education staff member, **I want to** enter a new expiry date that is greater than today, **so that** the teacher has more time to purchase the textbook.
**Priority:** P0 | Date must be entered, valid, and future. Errors shown for each failure.

## US-004 — Accept to Save Extension
**As an** education staff member, **I want to** press Cmd 07 to save the new expiry date, **so that** the requisition record is updated.
**Priority:** P0 | All validations pass → requisition record updated with new date and updating user ID.

---

## Known Gaps

| Area | What Business Needs to Know |
|------|-----------------------------|
| No maximum extension limit | Business should define a maximum extension period. |
| Status restriction | Only W or P status can be extended. |

---

*End of User Stories — STC643*
