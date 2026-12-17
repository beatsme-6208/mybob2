# New Student Referral Entry
## User Stories

**Module:** New Student Referral Entry
**Primary Program:** SST512CL
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School Administrator | Records and manages student referral entries |

---

## User Stories

### US-001: Authenticate and View Referral Amount
**As a** School Administrator, **I want to** log in securely and see the configured referral amount, **so that** I know what payout is associated with each valid referral.
- AC: SGM580 must return 'OK'; program terminates if not.
- AC: If referral amount (option 8294) is zero or not set, the main data entry screen is bypassed.
- AC: If no referral commission courses exist in SGMCRF, only a holding screen is shown.

### US-002: Search for a Student and Class
**As a** School Administrator, **I want to** search for a student and their class, **so that** I can link the referral to the correct student movement record.
- AC: Cmd 02 opens SST501 student search popup; selected student is returned and name displayed.
- AC: Cmd 03 (requires student number to be entered) calls SST604 class enquiry to select a class.
- AC: Cmd 04 opens SST516 to search and return existing referral records.

### US-003: Enter a New Student Referral
**As a** School Administrator, **I want to** record a new student referral, **so that** the referral commission can be tracked and paid out.
- AC: Student number, class number, and class start date must all be non-zero.
- AC: Student must exist in student name cross-reference; class must be valid and active.
- AC: Course associated with class must be in the referral commission table (SGMCRF, active status, within date range).
- AC: Student must be a genuinely new student (no other active class within the terminated student window).
- AC: Student must not already have a pending referral (SSTRFR SSRPFL = 'P').
- AC: Class registration must be on or after 1 April 2010.
- AC: User must be authorised for the class school (SGM527).
- AC: If all validations pass, Cmd 07 calls SST513 (new) or SST514 (amend existing).

### US-004: Search Existing Referral Records
**As a** School Administrator, **I want to** search existing referral records, **so that** I can find and update previously entered referrals.
- AC: Cmd 04 calls SST516; returned student, class, and date values are populated on the main screen.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
