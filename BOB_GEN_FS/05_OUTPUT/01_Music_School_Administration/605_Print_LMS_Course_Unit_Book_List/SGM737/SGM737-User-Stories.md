# Print LMS Course Unit Book List
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Print LMS Course Unit
Book List module (SGM737, called directly from the S605 menu) from the perspective of
the people who use it. This S605 set was copied+adapted from the S585 set: the S585 menu
invoked the report through the SBMPGM batch print driver (Parameter 1 = SGM737), while
the S605 menu calls SGM737 directly; the report logic is the same under both entries. Stories are written in plain business language,
grouped by theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

This module is the book-register counterpart of the Print LMS Course Unit List module
(S584), but it is a separate report program with its own data source and fields.

---

## Metadata

| Field | Value |
|---|---|
| Module | Print LMS Course Unit Book List (S605) |
| Primary Program | SGM737 |
| Controller | None staged -- S605 menu calls SGM737 directly (S585 menu used SBMPGM, Parameter 1 = SGM737) |
| Menu | Music School Administration -- LMS |
| Business Area | Music School Administration |
| Primary Users | LMS administrators, school administration users |
| Access Level | No in-module auth call; menu + IBM i object authority |
| Source Files | SGM737.rpg (staged); SBMPGM.CLP (S585 driver, staged in _SUBPROGRAMS, not in the S605 entry path) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 3 user stories in this document are grouped into 2 epics. Each epic covers a distinct
business theme within the Print LMS Course Unit Book List module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Producing the List | US-001 | Printing the full book register |
| Epic 2: Job Routing and Confirmation | US-002, US-003 | Print environment routing and confirmation |

---

## How to Access This Module

This module is accessed from the Music School Administration menu area as "Print LMS
Course Unit Book List".

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- LMS | option number not confirmed from source code | SGM737 (direct call; S585 menu used SBMPGM, Parameter 1 = SGM737) |

---

## Epic 1: Producing the List

This epic covers the core capability: producing the printed list.

---

### US-001 | Print the Full LMS Course Unit Book List

**As a** LMS administrator,
**I want to** produce a printed listing of the entire LMS Course Unit Book register from
the menu,
**so that** I (or management) can review the complete set of course unit books on paper.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, when the report starts, then no selection screen is
  shown and the report runs immediately.
- Given the book register contains N book records, when the report completes, then the
  printed list contains one line for every record, in ascending LMS Course Unit ID order.
- Given a book record belongs to an LMS Course Unit, when it is printed, then the line
  shows the resolved course unit description alongside the book's start month, book
  number, blueprint, and status.
- Given a book's LMS Course Unit has no record in the course unit register, when it is
  printed, then the line's description area is blank while the rest of the line prints.
- Given a record has a status code, when it is printed, then the code is shown exactly as
  stored (no text translation is applied).
- Given the list spans more than one page, when a page breaks, then the report header is
  repeated at the top of the new page and a footer appears after the final line.
- Given I select the menu option, when the report runs, then no register is modified in
  any way.

**Business Rules Covered:** BR-002 (entire register, unfiltered), BR-003 (six attributes
per line), BR-004 (description resolved from the course unit register), BR-005 (header on
every page), BR-006 (footer at the end)

#### User Interface

No screens. The output is a printed list on the user's output queue. The exact printed
column layout is defined by the report output specification and printer file SGM737RP,
which are not staged; the layout is "Unable to determine from source code."

---

## Epic 2: Job Routing and Confirmation

This epic covers how the print job is routed and how the user gets confirmation.

**Scope note:** US-002 and US-003 describe the SBMPGM batch print driver used by the S585
menu entry (Parameter 1 = SGM737). The S605 menu calls SGM737 directly, so on the S605
path the report runs in the submitting user's job and these driver routing and
confirmation steps do not occur.

---

### US-002 | Have the Print Job Routed to My Standard Print Environment

**As a** LMS administrator,
**I want** the print job to go to my normal printer/job queue settings,
**so that** I do not have to configure anything per print and the list lands where I
expect it.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, when the driver resolves my print environment, then my
  standard output queue, job description, and job queue are used for the report.
- Given my resolved job description is INTERACT, when the driver starts the report, then
  it runs in my current session job (synchronously) rather than as a batch job.
- Given my resolved job description is a batch description, when the driver submits the
  report, then it runs as a background job with my job queue, output queue, and library
  list from the job description.
- Given an administrator has set a job-queue override in my user data area, when the
  driver resolves the environment, then the override queue is used instead of my standard
  queue.
- Given no job name override is set, when the driver names the job, then the report
  program name (SGM737) is used as the job name.

**Business Rules Covered:** BR-010 (INTERACT synchronous run), BR-011 (background
submission), BR-012 (environment resolution and overrides)

---

### US-003 | See the Job Confirmation After Submission

**As a** LMS administrator,
**I want to** see a confirmation screen after my print job is submitted,
**so that** I know the job was accepted and can track it if it is a background job.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the report was submitted as a background job, when the driver displays the job
  message screen, then it identifies the submitted job (by its resolved job name) and its
  queue status.
- Given the report ran synchronously (INTERACT job description), when it completes, then
  I return to the menu with the print output available on my output queue.

**Business Rules Covered:** BR-013 (job confirmation shown)

---

## Known Gaps and Business Risks

| Area | What Business Needs to Know |
|---|---|
| No in-module auth call | The staged entry point (driver + report) contains no auth program call; access depends on the menu and object authority. See BR-001. |
| Report layout not staged | The report's output specification and printer file SGM737RP are not staged; the exact printed layout is "Unable to determine from source code." |
| Report data source not staged | The book report file SLMCCBL1 is not defined in the staged source; the exact printed population (and any ordering/filtering it applies) is "Unable to determine from source code." |
| No filter option | The list always contains the entire book register, including inactive books. |

---

## Considerations for Modernisation

1. Add an optional selection (active-only, ID range) so the full register is not the only
   option.
2. Print translated status text alongside the raw code.
3. Stage and document the report layout (output specs, printer file, report file
   definition) for migration.
4. Replace the per-option generated driver with a single configured report service.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Original document set for menu S585 (SBMPGM driver entry) |
| 2.1 | December 2026 | Copied+adapted from S585 set for menu S605; S-No metadata updated to S605; entry-point difference documented (S605 menu calls SGM737 directly; S585 menu used the SBMPGM driver, Parameter 1 = SGM737); report selection and processing logic unchanged |

---

*End of SGM737 User Stories (Business View v2.1)*
*Document standard: Business View v2 | December 2026*
