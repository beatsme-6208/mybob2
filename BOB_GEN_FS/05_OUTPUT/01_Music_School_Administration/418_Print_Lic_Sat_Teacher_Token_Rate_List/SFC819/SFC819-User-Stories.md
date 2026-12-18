# Print Lic/Sat Tchr Token Rate List
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Print Lic/Sat Tchr
Token Rate List module (batch report program SFC819, submitted via SBMPGM) from the
perspective of the people who use it. Stories are written in plain business language,
grouped by theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Print Lic/Sat Tchr Token Rate List |
| Primary Program | SFC819 (batch report) |
| Controller | None of its own -- menu calls SBMPGM (Parameter 1 = 'SFC819') |
| Menu | Music School Administration -- Print menu (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher Token Pay (LIC/SAT) |
| Primary Users | Payroll administration users, Finance users, Management |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC819.RPG, SFC819RP.PRTF (staged); SBMPGM.CLP (staged, _SUBPROGRAMS) |

---

## Story Map Overview

The 3 user stories in this document are grouped into 2 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Producing the Report | US-001, US-002 | Printing and interpreting the rate listing |
| Epic 2: Job Submission | US-003 | Background submission and confirmation |

---

## How to Access This Module

The print menu option calls SBMPGM with Parameter 1 = 'SFC819'. SBMPGM submits the
report to a batch queue; the user does not wait for it.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Print menu | (option number not confirmed from source) | SBMPGM (Parameter 1 = 'SFC819') |

---

## Epic 1: Producing the Report

---

### US-001 | Print the Full LIC/SAT Token Incentive Rate List on Demand

**As a** Payroll Administration user,
**I want to** print a complete listing of the Licence/Satellite teacher token incentive
pay rates,
**so that** I have an official paper record of every rate and its validity period.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the print menu option, then the report program SFC819 runs in the
  background and prints every rate record in the rate file -- there is no filter and no
  prompt for criteria.
- Given the report runs, then each detail line shows: effective date, end date,
  description (60 characters), from-hours, to-hours, and incentive rate % (printed with
  a % sign); dates are printed in DD/MM/YYYY.
- Given a rate record has an open-ended validity (end date zero), then it is still
  printed as a detail line.
- Given the report finishes, then the last page contains the footer line "**** END OF
  REPORT ****".
- Given the report has more lines than fit on one page, then a fresh header is printed
  at each page overflow.

**Business Rules Covered:** BR-003 (no filtering), BR-004 (detail content), BR-006
(page overflow), BR-005 (header/footer)

#### User Interface

No interactive screen. Output is a spooled 132-column report titled "Licensee/Satellite
Teacher Token Incentive Rate List".

---

### US-002 | Identify on the Report Who Ran It, When, and on Which Page

**As a** Management reviewer,
**I want to** see the run date, time, page number, and the submitting user's profile
name on the report header,
**so that** I can trust the provenance of a printed copy.

**Priority:** P2 -- Nice to Have | **Confidence:** High

#### Acceptance Criteria

- Given the report header prints, then it shows: the system name (from System Control),
  the run date with century and time, the page number, the submitting user's profile
  name (from the job), the program name 'SFC819', and the report title with column
  headings.
- Given the job runs in the background, then the profile name on the header is the
  user who selected the menu option (the submitting job's user).

**Business Rules Covered:** BR-005 (header content), BR-008 (identity is the job's user,
no check)

#### User Interface

Report header lines only.

---

## Epic 2: Job Submission

---

### US-003 | Receive Confirmation That the Print Job Was Submitted

**As a** Payroll Administration user,
**I want to** be notified when the print job is submitted, without waiting for it,
**so that** I can carry on working and collect the report later.

**Priority:** P1 -- Should Have | **Confidence:** High (submission path); the message
text itself comes from the shared utility MSGJOBQ

#### Acceptance Criteria

- Given I select the print menu option, then the shared batch utility SBMPGM resolves
  the job queue, job description, and output queue for the job (via GETQJ, honouring a
  job-queue override stored in the job's LDA) and submits "CALL SFC819" via SBMJOB.
- Given the job is submitted, then a job-queue message is posted to my message queue
  (MSGJOBQ) and I remain free to continue.
- Given the resolved job description is configured as 'INTERACT', then SBMPGM instead
  calls SFC819 directly in my current job (same report, no background job).
- Given the report cannot print (queue or printer problem), then the failure appears as
  a standard job/spooler message -- the report program itself has no error handling:
  Unable to determine from source code.

**Business Rules Covered:** BR-001 (submission via SBMPGM), BR-007 (read-only)

#### User Interface

Menu returns immediately after submission; confirmation arrives as a message queue
entry.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No selection criteria | Every run prints the entire rate file, including expired and open-ended records. | US-001 |
| Rate file layout unknown | SFCTPX definition not staged; field meanings inferred from names and labels. | US-001 |
| Zero end-date printing | The printed form of an open-ended end date depends on run-time conversion behaviour. | US-001 |
| No authority check | The report contains all rates and can be submitted by anyone with menu access. | US-002, US-003 |
| Batch dependency chain | The module depends on SBMPGM, GETQJ, MSGJOBQ, and LDA-configured queue overrides being present in the target environment. | US-003 |

---

## Considerations for Modernisation

1. **Add filters** (date range, status) to the print submission.
2. **Add an authorisation gate** around the menu option or the report program.
3. **Use native date handling** instead of DATE10/DAT507.
4. **Modernise delivery** (PDF/email) while keeping the header provenance fields.

---

*Document standard: Business View v2 | Source session: December 2026*
*Printer references confirmed from local read of 01_SOURCE_FILE\SFC819_Print_New_Fee_Req_Payment_OS_List_LIC_SAT\SFC819RP.PRTF*