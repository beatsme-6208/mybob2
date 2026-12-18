# User Stories — Teacher Textbook Req Approval Report (STC647)

**Module:** Teacher Textbook Req Approval Report  
**Program Group:** STC647 (no CL) | **Menu Reference:** S No 375 | **Document Version:** 1.0 | **Generated:** December 2026

---

## How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 375 | STC647 (no CL controller) |

---

## US-001 — View Seminar Details Before Printing
**As a** staff member, **I want to** enter or search for a seminar in Pending status and see its course, trainer, and location, **so that** I can confirm I am printing the correct report.
**Priority:** P0 | Valid Pending seminar → details shown. Not found or not Pending → error shown.

## US-002 — Review Requisitions Before Printing
**As a** staff member, **I want to** press Cmd 05 to drill into the seminar stock inquiry, **so that** I can review the teacher requisition records before printing the approval report.
**Priority:** P1 | Cmd 05 opens STC638 in inquiry mode for the loaded seminar.

## US-003 — Print the Approval Report
**As a** staff member, **I want to** press Cmd 07 to submit the print job, **so that** the Teacher Textbook Requisition Approval Report is generated.
**Priority:** P0 | Cmd 07 calls STC648 with the seminar number.

---

## Known Gaps

| Area | What Business Needs to Know |
|------|-----------------------------|
| No authority check | No programmatic access control. Menu security only. |
| No CL controller | No wrapping CL for error handling. |

---

*End of User Stories — STC647 Teacher Textbook Req Approval Report*
