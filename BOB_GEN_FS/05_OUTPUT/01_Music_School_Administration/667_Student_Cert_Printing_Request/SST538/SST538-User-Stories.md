# Student Cert. Printing Request

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Student
Cert. Printing Request module (SST538CL/SST538) from the perspective of the
people who use it. Stories are written in plain business language, grouped
by theme, so that business stakeholders, product owners, and testers can
review them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete. Where the staged sources
cannot prove a behaviour (above all: what the background worker program
SST539 does after the request is accepted), the criterion says exactly:
"Unable to determine from source code."

---

## Metadata

| Field | Value |
|---|---|
| Module | Student Cert. Printing Request (S667) |
| Primary Program | SST538 (request panel) |
| Controller | SST538CL |
| Printing worker | SST539 -- receives the accepted request; source not staged |
| Menu | Music-school menu option S667 "Student Cert. Printing Request" (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- student certificate production |
| Primary Users | School administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST538CL.CLP (31 lines), SST538.RPG (280 lines), SST538FM.DSPF (68 lines) -- staged complete; shared utilities staged in _SUBPROGRAMS |

---

## Story Map Overview

The 7 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Access | US-001 | Authorized entry only |
| E2 -- Setting the criteria | US-002, US-003, US-004, US-005 | Type, month, school and course unit with validation |
| E3 -- Releasing or dropping the request | US-006, US-007 | F7 accept-and-reset, F1 clean return |

---

## How to Access This Module

From the music-school menu, option **S667** ("Student Cert. Printing
Request") runs the controller `SST538CL`. The controller verifies the
signed-on user against the school-user authority program (system 'SCH',
minimum level 1, program 'SST538'); an unauthorized user never sees the
panel. The panel stays open in a loop: after each accepted request it clears
for the next one, and F1 leaves.

---

## Epic E1 -- Access

### US-001 -- Reach the panel only with school authorization

**As a** Yamaha music school administrator,
**I want** the certificate-printing request panel to accept me only when I am
a registered school user of at least the minimum level,
**so that** certificate production cannot be started by unrelated user
profiles.

**Acceptance criteria**

1. On entry the signed-on user profile is checked by the school authority
   program with program name 'SST538', system 'SCH', minimum level 1.
2. A reply other than 'OK' ends the request immediately -- the panel is not
   displayed and no printing worker is called.
3. A passing check shows the panel with the system name banner and control
   line taken from the shared menu-control file.

---

## Epic E2 -- Setting the criteria

### US-002 -- Choose a valid certificate type, with help

**As a** school administration user,
**I want** to enter the one-character certificate type, or type '?' to pick
one from the maintained list and see its description,
**so that** the request points at a real certificate type and I can see in
plain words which one I chose.

**Acceptance criteria**

1. A blank type is rejected: "Certificate Type must not be blank !" and the
   field is prompted.
2. Typing '?' opens a pick list of the codes of certificate-type table
   SGUCTY; a chosen code is placed in the field; abandoning the list leaves
   the field blank.
3. A code that is not in the table is rejected: "Certificate Type not
   valid !".
4. For a valid code, the table description (up to 35 characters) is shown
   beside the field.

### US-003 -- Give the single printing month

**As a** school administration user,
**I want** to enter the one YYYYMM month the certificate run covers and have
impossible months rejected,
**so that** the printing request filters on a real, allowed month.

**Acceptance criteria**

1. A blank month is rejected (message 01; note: its text still says
   "Student YYYYMM From must not be blank !" -- legacy wording of the
   payroll template this screen was built from).
2. A value that does not form a real calendar month (checked as the first
   day of that month) is rejected: "Year/Month must be in YYYYMM format.".
3. A year outside the system's configured range is rejected with the
   utility message naming the allowed from/to years.
4. There is only one month on the screen -- no "to" month exists in this
   version (the unused messages about a "YYYYMM To" are dead text).

### US-004 -- Cover all schools or exactly one school

**As a** school administration user,
**I want** to leave the school field blank for all schools, or enter one
3-digit school number whose name is displayed back,
**so that** the request scope is unambiguous.

**Acceptance criteria**

1. Blank/zero school: the scope is all schools and the text "ALL SCH" is
   shown in the name area.
2. An entered school must exist in the school/store table; otherwise
   "School Selected does not exist !" is shown.
3. A valid school number displays the school's name beside the field.
4. (Known gap, acknowledged) The panel does not restrict the choice to the
   schools an individual user is responsible for; no further school-scope
   filtering is visible in this module -- downstream behaviour is
   "Unable to determine from source code."

### US-005 -- Narrow to one course unit of the chosen type

**As a** school administration user,
**I want** to leave the course unit blank for all units, or enter a course
unit code that is checked against the certificate type I chose,
**so that** certificates are requested only for units that really belong to
that certificate type.

**Acceptance criteria**

1. Blank course unit: the scope is all course units and the text "ALL CRSE"
   is shown in the description area.
2. A code that does not exist in the course-unit master is rejected:
   "Course Unit selected does not exist !".
3. An existing code whose certificate type differs from the selected type
   is rejected: "Course Unit Code not exist for Certificate Type !".
4. On a match, the unit's description is displayed and the unit's internal
   number appears in the field below, ready to be handed over with the
   request.

---

## Epic E3 -- Releasing or dropping the request

### US-006 -- Release a complete request and continue with the next one

**As a** school administration user,
**I want** F7 ("Cmd 07 = Accept") to pass my complete, validated criteria to
the certificate-printing system and immediately clear the screen,
**so that** I can queue several requests one after another during my
session.

**Acceptance criteria**

1. F7 releases the request only when all validations of US-002 to US-005
   pass; otherwise the failing message is shown and nothing is released.
2. The hand-off carries exactly: certificate type, printing month (YYYYMM),
   school number, school name (or "ALL SCH"), course unit code, course-unit
   internal number, course-unit description (or "ALL CRSE"), and the 5-digit
   number the controller passed in (always 0 as staged).
3. After the hand-off all criteria fields are cleared and the panel is
   redisplayed.
4. The panel itself shows no "request accepted" confirmation (known gap --
   see Known Gaps). What happens behind the hand-off -- jobs, lists, printed
   certificates -- is "Unable to determine from source code." (worker
   program SST539 not staged).

### US-007 -- Leave without releasing anything

**As a** school administration user,
**I want** F1 ("Cmd 01 = Return") to end the panel at any time,
**so that** a half-entered or mistaken request is dropped without trace.

**Acceptance criteria**

1. F1 exits the panel immediately, even with data typed into the fields.
2. No printing worker call is made and nothing is written: the module's
   database use is read-only.
3. Re-entry starts with the stored screen state; this module itself stores
   no request data between sessions.

---

## Known Gaps and Business Risks

1. **The heart of the process is unstaged.** What the accepted request
   becomes (batch jobs, spooled certificates, per-student output) lives in
   SST539 -- "Unable to determine from source code."
2. **No acceptance feedback**: the screen simply clears after F7; a mistyped
   but valid-looking request gives no visible confirmation to catch it.
3. **Legacy wording** (message 01/03 payroll text, unused "YYYYMM To"
   messages) can confuse users and testers; the screen has a single month.
4. **No per-user school restriction** in the panel (US-004 AC4).
5. **Staged sources themselves are complete** -- the earlier suspicion that
   the RPG was truncated was investigated and disproved line by line.

## Considerations for Modernisation

- Replace the positional 8-parameter CALL hand-off with a versioned request
  object (type, period, school scope, unit scope, requester, timestamp) so
  that the certificate service behind today's SST539 can be re-implemented
  independently.
- Add an acknowledgement with a request reference after acceptance.
- Turn the '?' code browse into a searchable dropdown; keep the code table
  (SGUCTY) as the master data.
- Consider a genuine From/To month range only if the business asks for it --
  the current code proves single-month scope; the dead "To" messages alone
  are not a requirement.

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-001 | BR-001 | SST538CL.CLP lines 20-23, 29 |
| US-002 | BR-003, BR-004, BR-005 | SST538.RPG lines 71-94, 224-240 |
| US-003 | BR-006, BR-007, BR-008, BR-009 | SST538.RPG lines 98-150 |
| US-004 | BR-010, BR-011 | SST538.RPG lines 152-167, 206-220 |
| US-005 | BR-012, BR-013 | SST538.RPG lines 169-175, 244-264 |
| US-006 | BR-002, BR-014 | SST538.RPG lines 177-197 |
| US-007 | BR-002, BR-015 | SST538.RPG lines 64-67, 199-201 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SST538CL_Student_Cert_Printing_Request*
