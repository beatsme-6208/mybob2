# User Stories — Teacher Seminar Stock Inquiry (STC638)

**Module:** Teacher Seminar Stock Inquiry  
**Program Group:** STC638CL → STC638  
**Menu Reference:** S No 373 | **Document Version:** 1.0 | **Generated:** December 2026

---

## How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 373 | STC638CL |

---

## US-001 — Access Control
**As an** education staff member, **I want to** be validated before viewing stock inquiry, **so that** only authorised staff can access requisition data.
**Priority:** P0 | GETUSR EDU/C check; not authorised → silent exit.

## US-002 — View Seminar Stock Requisitions
**As an** education staff member, **I want to** enter or search for a seminar and see all associated requisition records, **so that** I can track which teachers have submitted textbook requisitions.
**Priority:** P0 | Valid seminar → subfile shows all requisitions per member. Invalid → error shown.

## US-003 — View Requisition Detail
**As an** education staff member, **I want to** select "I" beside a requisition row to view its full detail, **so that** I can see the complete requisition information.
**Priority:** P1 | "I" selection opens STC639 for the requisition detail.

## US-004 — Select Record (Selection Mode Only)
**As a** calling program user, **I want to** select "X" beside a row to return it to the calling program, **so that** the calling process can proceed with the selected requisition.
**Priority:** P1 | Only available when STC638 is called in selection mode (flag ≠ 'Y').

---

## Known Gaps

| Area | What Business Needs to Know |
|------|-----------------------------|
| Typo in error message | "Serminar# is not valid." is a verbatim source typo displayed to users. |
| Dual-mode design | STC638 supports both inquiry and selection modes. Changes affect all callers. |

---

*End of User Stories — STC638 Teacher Seminar Stock Inquiry*
