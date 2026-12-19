# Print LMS Course Unit List
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Print LMS Course Unit
List module (SGM734) from the perspective of the people who use it.

**Entry point (S604):** The S604 menu option calls SGM734 directly. The same report is
also reachable under S584, where the menu invokes the shared batch print driver SBMPGM
naming SGM734 (Parameter 1 = SGM734). The selection and report logic is identical in both
entries; stories US-002 and US-003 describe the SBMPGM driver path (S584 entry) and do
not apply to the S604 direct entry, where the report runs in the menu's calling job.

**Provenance:** Copied+adapted from the S584 set (584_Print_LMS_Course_Unit_List); S-No
metadata and entry-point notes updated for S604. Stories are written in plain business language, grouped by theme,
so that business stakeholders, product owners, and testers can review them without needing
to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Print LMS Course Unit List (S604) |
| Primary Program | SGM734 |
| Controller | None staged -- S604 menu calls SGM734 directly (S584 entry: SBMPGM, Parameter 1 = SGM734) |
| Provenance | Copied+adapted from S584 set (584_Print_LMS_Course_Unit_List); S-No and entry-point notes updated for S604 |
| Menu | Music School Administration -- LMS |
| Business Area | Music School Administration |
| Primary Users | LMS administrators, school administration users |
| Access Level | No in-module auth call; menu + IBM i object authority |
| Source Files | SGM734.rpg (staged), SBMPGM.CLP (driver, staged in _SUBPROGRAMS) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 3 user stories in this document are grouped into 2 epics. Each epic covers a distinct
business theme within the Print LMS Course Unit List module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Producing the List | US-001 | Printing the full register |
| Epic 2: Job Routing and Confirmation | US-002, US-003 | Print environment routing and confirmation |

---

## How to Access This Module

This module is accessed from the Music School Administration menu area as "Print LMS
Course Unit List".

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- LMS | option number not confirmed from source code | SGM734 (direct call; the S584 entry uses SBMPGM with Parameter 1 = SGM734) |

---

## Epic 1: Producing the List

This epic covers the core capability: producing the printed list.

---

### US-001 | Print the Full LMS Course Unit List

**As a** LMS administrator,
**I want to** produce a printed listing of the entire LMS Course Unit register from the
menu,
**so that** I (or management) can review the complete set of LMS course units on paper.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, when the report starts, then no selection
  screen is shown and the report runs immediately.
- Given the register contains N LMS Course Unit records, when the report completes, then
  the printed list contains one line for every record, in ascending LMS Course Unit ID
  order.
- Given a record has class type or status codes, when it is printed, then the codes are
  shown exactly as stored (no text translation is applied).
- Given the list spans more than one page, when a page breaks, then the report header is
  repeated at the top of the new page and a footer appears after the final line.
- Given I select the menu option, when the report runs, then the register is not modified
  in any way.

**Business Rules Covered:** BR-002 (entire register, unfiltered), BR-003 (six attributes
per line), BR-004 (header on every page), BR-005 (footer at the end)

#### User Interface

No screens. The output is a printed list on the user's output queue. The exact printed
column layout is defined by the report output specification and printer file SGM734RP,
which are not staged; the layout is "Unable to determine from source code."

---

## Epic 2: Job Routing and Confirmation

This epic covers how the print job is routed and how the user gets confirmation. The
stories below describe the SBMPGM driver path used by the S584 entry for the same report;
for the S604 direct entry the report runs in the menu's calling job and no separate job
submission or driver confirmation occurs.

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
  program name (SGM734) is used as the job name.

**Business Rules Covered:** BR-009 (INTERACT synchronous run), BR-010 (background
submission), BR-011 (environment resolution and overrides)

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

**Business Rules Covered:** BR-012 (job confirmation shown)

---

## Known Gaps and Business Risks

| Area | What Business Needs to Know |
|---|---|
| No in-module auth call | The staged entry point (report; driver template for the S584 path) contains no auth program call; access depends on the menu and object authority. See BR-001. |
| Report layout not staged | The report's output specification and printer file are not staged; the exact printed layout is "Unable to determine from source code." |
| No filter option | The list always contains the entire register, including inactive units. |

---

## Considerations for Modernisation

1. Add an optional selection (active-only, ID range) so the full register is not the only
   option.
2. Print translated class type and status text alongside the raw codes.
3. Stage and document the report layout (output specs + printer file) for migration.
4. Replace the per-option generated driver with a single configured report service.

---

*End of SGM734 User Stories (Business View v2.0)*
*Provenance: copied+adapted from S584 set for S604 (direct menu call to SGM734)*
*Document standard: Business View v2 | December 2026*
