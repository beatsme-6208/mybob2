# SH Authorise Payment Req/Confirm
## User Stories

**Module:** SH Authorise Payment Req/Confirm
**Primary Program:** SST214
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School Head | Authorises relief payment requests for student medical leave |

---

## User Stories

### US-001: Authorise Relief Payment Request

**As a** School Head,
**I want to** review and authorise updated leave records for relief payment,
**So that** approved relief payments can be submitted to the payroll batch.

**Acceptance Criteria:**
- AC-001-1: System shows leave records with status 'U' (Updated) for the selected school and date range.
- AC-001-2: User enters 'S' to authorise a record (calls SST215).
- AC-001-3: If relief pay flag is 'N', status is set to 'P' (no payment required). Otherwise status is set to 'S' (SH Authorised).
- AC-001-4: Subfile refreshes after authorisation.

---

### US-002: Review Leave Record Before Authorising

**As a** School Head,
**I want to** view the full detail of a leave record before authorising,
**So that** I can confirm the relief details are correct.

**Acceptance Criteria:**
- AC-002-1: User enters 'I' to view full leave detail (calls SST207).
- AC-002-2: Enquiry view does not modify any data.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
