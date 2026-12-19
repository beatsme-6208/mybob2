# Print Lic/Sat Tchr Token Rate List
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Print Lic/Sat Tchr
Token Rate List module (S-No S603; report program SFC819, called directly from the
print menu -- no CLP wrapper and no batch submission utility) from the perspective of
the people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review them
without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story
to be considered complete.

**Entry-point note (S603):** this menu entry calls SFC819 directly in the current
job. The sister entry S418 submits the very same report program through the shared
batch print utility SBMPGM (background job). Selection and report logic are identical
under both entries; only the entry point differs.

**Provenance:** this S603 document set was copied+adapted from the S418 document set;
the report-logic stories are unchanged and the entry-point references were updated
for the direct menu call.

---

## Metadata

| Field | Value |
|---|---|
| Module | Print Lic/Sat Tchr Token Rate List |
| S No. | S603 (sister entry S418 uses the same program via SBMPGM) |
| Primary Program | SFC819 (report, called directly) |
| Controller | None -- the menu calls SFC819 directly in the current job (no CLP, no batch wrapper) |
| Menu | Music School Administration -- Print menu (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher Token Pay (LIC/SAT) |
| Primary Users | Payroll administration users, Finance users, Management |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC819.RPG, SFC819RP.PRTF (staged); SBMPGM.CLP (staged, _SUBPROGRAMS -- S418 entry reference only) |

---

## Story Map Overview

The 3 user stories in this document are grouped into 2 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Producing the Report | US-001, US-002 | Printing and interpreting the rate listing |
| Epic 2: Report Execution | US-003 | Direct run in the current job, no background submission |

---

## How to Access This Module

The print menu option (S603) calls SFC819 directly in the current job. There is no
CLP wrapper and no batch submission; the report spools to the current job's output
queue. (The S418 entry calls SBMPGM with Parameter 1 = 'SFC819' instead, which
submits the same report to a batch queue.)

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Print menu | (option number not confirmed from source) | SFC819 (direct call, no CLP, no SBMPGM) |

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
  current job and prints every rate record in the rate file -- there is no filter and
  no prompt for criteria.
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
- Given the report runs from the menu, then the profile name on the header is the
  user who selected the menu option (the current job's user).

**Business Rules Covered:** BR-005 (header content), BR-008 (identity is the job's user,
no check)

#### User Interface

Report header lines only.

---

## Epic 2: Report Execution

---

### US-003 | Run the Report in the Current Job Without a Background Submission

**As a** Payroll Administration user,
**I want to** run the rate listing directly from the menu in my own job,
**so that** I can collect the spooled report as soon as it finishes, with no batch
submission step and no confirmation message to wait for.

**Priority:** P1 -- Should Have | **Confidence:** High (direct call path; no
submission utility is involved in the S603 entry)

#### Acceptance Criteria

- Given I select the print menu option, then the menu calls SFC819 directly in my
  current job -- there is no CLP wrapper, no batch submission (no SBMPGM/SBMJOB), and
  no confirmation message in this entry path.
- Given the report runs, then it spools to my current job's output queue with the
  standard header (system name, run date/time, page number, my profile name) and the
  "**** END OF REPORT ****" footer.
- Given the S418 menu entry is used instead (sister entry), then the same program is
  submitted via SBMPGM as a background job with an MSGJOBQ confirmation -- the
  selection and report logic are identical, only the entry point differs.
- Given the report cannot print (queue or printer problem), then the failure appears
  as a standard job/spooler message -- the report program itself has no error
  handling: Unable to determine from source code.

**Business Rules Covered:** BR-001 (direct entry, no CLP/batch utility), BR-007
(read-only)

#### User Interface

The menu option runs the report in the current job; output is a spooled report on the
job's output queue.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No selection criteria | Every run prints the entire rate file, including expired and open-ended records. | US-001 |
| Rate file layout unknown | SFCTPX definition not staged; field meanings inferred from names and labels. | US-001 |
| Zero end-date printing | The printed form of an open-ended end date depends on run-time conversion behaviour. | US-001 |
| No authority check | The report contains all rates and can be run by anyone with menu access. | US-002, US-003 |
| Entry-point variation | S603 calls SFC819 directly (no dependencies beyond the shared date utilities); the sister S418 entry additionally depends on SBMPGM, GETQJ, MSGJOBQ, and LDA-configured queue overrides. | US-003 |

---

## Considerations for Modernisation

1. **Add filters** (date range, status) to the print submission.
2. **Add an authorisation gate** around the menu option or the report program.
3. **Use native date handling** instead of DATE10/DAT507.
4. **Modernise delivery** (PDF/email) while keeping the header provenance fields.

---

*Provenance: copied+adapted from the S418 document set for S-No S603; entry point updated to direct menu call (same selection and report logic as the S418 SBMPGM entry)*
*Document standard: Business View v2 | Source session: December 2026*
*Printer references confirmed from local read of 01_SOURCE_FILE\SFC819_Print_New_Fee_Req_Payment_OS_List_LIC_SAT\SFC819RP.PRTF*