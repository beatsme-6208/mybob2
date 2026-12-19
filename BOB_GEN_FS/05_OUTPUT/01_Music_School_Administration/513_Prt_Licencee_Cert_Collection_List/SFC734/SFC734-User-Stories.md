# Prt Licencee Cert Collection List
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Prt Licencee Cert Collection List** module (S513, panel
SFC734, CLP wrapper SFC734CL, batch print program SFC735). Roles are expressed in
plain business terms. Each acceptance criterion is testable and traceable to the
staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S513 -- Prt Licencee Cert Collection List |
| Primary Program | SFC734 (panel) |
| Controller | SFC734CL (SGM580 authority check, CALL SFC734, then SBMJOB SFC735 on the MENU16-selected job queue, MSGJOBQ status) |
| Menu | Prt Licencee Cert Collection List (screen title "Print Licencee Exam Collection Listing") |
| Access Level | SGM580 school-user check: user type 'SCH', minimum level 1, program reference 'SFC734' |
| Source Files | 01_SOURCE_FILE\SFC734_Prt_Licencee_Cert_Collection_List\ (SFC734.RPG, SFC734CL.CLP, SFC734FM.DSPF, SFC735.RPG, SFC735RP.PRTF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Select what to list | US-001, US-002 |
| Epic 2: Produce the listing | US-003, US-004, US-005 |

## How to Access This Module

Menu: Prt Licencee Cert Collection List. After the CLP authority check passes, screen
SFC734 (SCRN1) shows the licencee store number and its description, the exam period
field "( YYYYMM )", the examination code with the resolved exam number and name, and
the command footer (Cmd01 Return, Cmd02 Srch Licencee Store, Cmd03 Srch Exam Code,
Cmd07 Accept) with a red error line.

## Epic 1: Select what to list

### US-001 | Select the licencee store, exam period and examination code

As a school administration user,
I want to key or search the licencee store, the exam period and the examination code
on one screen,
So that I can target one licencee school, one period and one examination for the
collection listing.

Acceptance Criteria:
- Cmd02 opens the licencee store search; a selected store shows its description from
  the licencee store master, a cancelled search leaves the screen unchanged, and a
  store with no master row shows no description (BR-003).
- Cmd03 opens the exam search; the resolved exam number and name are shown beside
  the code (BR-004).
- The exam period is entered as a 6-digit YYYYMM value.

### US-002 | Have selections validated against the store, candidate and exam masters

As a school administration user,
I want every selection to be validated before I can accept,
So that I never submit a listing for a store, period or exam that cannot be printed.

Acceptance Criteria:
- A blank store is rejected with "Store / School must not be blank !"; a store not in
  the master is rejected with "Store / School not exist, please check !" (BR-005).
- A blank period is rejected with "Exam Period must not be blank !"; an impossible
  period date is rejected with "Invalid date keyed in !" (BR-006).
- With no candidate rows for the store and period: "No candidate found for this
  PERIOD !"; with rows but none confirmed: "Result not being updated yet, collection
  list not available!" (BR-007).
- A blank exam code is rejected with "Examination Code must not be blank !"; an
  unknown code with "Examination Code not found, please check !" (BR-008).

## Epic 2: Produce the listing

### US-003 | Submit the collection listing as a batch print job

As a school administration user,
I want Accept to submit the listing as a batch print job on the configured job queue
and show me a status message,
So that the report is produced without keeping me at the screen.

Acceptance Criteria:
- On Cmd07 the CLP obtains the job queue from system option 8228 via MENU16,
  submits SFC735 as batch job SFC735 with the store number, period and exam number,
  and displays the MSGJOBQ status message for that job (BR-009).
- On Cmd01 the program simply returns without submitting (BR-002).

### US-004 | Receive the printed listing with candidate, grade, teacher and signature fields

As a certificate-collection clerk at a licencee school,
I want the report to list each qualifying candidate with name, grade, teacher and a
signature line,
So that I can collect certificates from candidates and record their signatures.

Acceptance Criteria:
- One line per candidate whose grade row matches the selected exam, whose status is
  'C' and whose result is not blank, in file order with a running sequence number
  (BR-010).
- The candidate name is assembled from the student master (type '1') or candidate
  file (other types) via the shared name utility; the teacher name from the Yamaha
  teacher file (type '0') or centre teacher master, blank when the master row is
  missing (BR-013, BR-014).
- Each line ends with a blank signature line and the report ends with
  "**** END OF REPORT ****" (BR-015).
- Each page header repeats the program context: program name, centre title,
  date, user, time, period, page, school/store number and description (BR-017),
  with at most 18 detail lines per page (BR-016).
- Each candidate's certificate number is the 2-digit year of the period plus the
  8-character application number (currently computed, not printed on the layout)
  (BR-011).

### US-005 | Be told plainly when nothing can be printed yet

As a school administration user,
I want a specific on-screen reason whenever a submission is refused,
So that I know whether the problem is the store, the period, the exam or the results
not being updated yet.

Acceptance Criteria:
- Each of the eight validation failures shows its own distinct message and re-displays
  the screen for correction (BR-005, BR-006, BR-007, BR-008, V-01..V-08).
- The "results not updated yet" case is reported separately from the "no candidates
  at all" case (BR-007).

## Known Gaps and Business Risks

- MENU16, SFC599 and SXM505 are not in the source mirror; job-queue selection and
  the two search screens are "Unable to determine from source code."
- File layouts for SFCMST, SXMEAPL2, SGMEXML1, SGMGRD, STMST, SXMCAN, SXMTCH, TCMST
  are not staged; behaviour statements rest on RPG usage only.
- Error 3 ("You are not authorised to access this school.") is defined but never
  used; there is no per-school authorization in the panel.
- The certificate number is computed but not printed; the dead 'F'-result blanking
  branch remains in the batch program.

## Considerations for Modernisation

- Provide on-demand printing with preview and inline job status instead of a
  fire-and-forget batch job.
- Document candidate type and teacher type codes and the grade/exam-number match
  rule; clean up dead code (error 3, WXRFRS branch, unprinted certificate number).

---

*End of SFC734 User Stories -- Business View v2.0, module S513.*
