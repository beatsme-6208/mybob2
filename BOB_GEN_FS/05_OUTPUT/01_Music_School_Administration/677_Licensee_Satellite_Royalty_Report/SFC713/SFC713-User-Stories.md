# Licensee/Satellite Royalty Report

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Licensee/Satellite Royalty Report module (SFC713CL/SFC713) from the
perspective of the people who use it. Stories are written in plain business
language, grouped by theme, so that business stakeholders, product owners, and
testers can review them without needing to understand the underlying technical
system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story is considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite Royalty Report (S677) |
| Primary Program | SFC713 (selection screen) |
| Controller | SFC713CL |
| Report producer | SFC714CL, called in-job on accept -- source not staged |
| Menu | Music School Administration menu, S No 677 (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- Franchise (Licensee/Satellite) royalty reporting |
| Primary Users | Head-office franchise/finance users authorised for school group 'SCH' |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC713CL.CLP, SFC713.RPG, SFC713FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Access | US-01 | Authorised entry |
| E2 -- Building the report request | US-02, US-03, US-04 | Franchise, month, report type |
| E3 -- Entitlement boundaries | US-05 | Satellite-course options |
| E4 -- Acting on the request | US-06, US-07 | Accept, exit, refresh |

---

## Epic E1 -- Access

### US-01 -- Open the royalty report screen as an authorised school user

**As a** head-office franchise user,
**I want** the system to check my school-group authority when I choose
"Licensee/Satellite Royalty Report",
**so that** only entitled users can request franchise royalty reports.

**Acceptance criteria**

1. The standard school-user check runs before the screen appears, with user
   group 'SCH', minimum access level 1, and program name 'SFC713'; if it does
   not return OK, the module ends without showing the screen.
2. My internal user number is remembered for the whole run and is what every
   later franchise check is based on.
3. A profile that is not registered as a school user never reaches this
   screen (the shared check program reports that).

---

## Epic E2 -- Building the report request

### US-02 -- Choose a Licensee/Satellite I am entitled to

**As a** franchise administrator,
**I want to** enter a Licensee/Satellite Id and have the system confirm both
that it exists and that royalty records are allocated to me for it,
**so that** I work only inside my data scope.

**Acceptance criteria**

1. A blank id is rejected: "Franchise ID cannot be zero !" and the field is
   highlighted.
2. An id that is not in the set of royalty records allocated to my user
   number is rejected: "You are not authorised to access this Id.Pls check.".
3. An id that is not in the franchise master is rejected: "Franchise ID doest
   not exist,pls check !" (source spelling preserved).
4. A valid id shows the franchise name/description beside the field so I can
   see I picked the right outlet.

### US-03 -- Choose the royalty month to report on

**As a** franchise administrator,
**I want to** enter the Royalty Processing Yr/Mth (YYYYMM),
**so that** the report covers exactly the royalty month I am checking.

**Acceptance criteria**

1. A blank month is rejected: "Royalty Processing Yr/Mth must not be blank !".
2. A month part above 12 is rejected: "Month cannot be greater than 12 !";
   a zero month part is rejected: "Month cannot be equal to 0 !".
3. (Known gap, acknowledged) Nothing else is validated: any year value and
   future months are accepted by this screen; behaviour of the report
   producer for those inputs is Unable to determine from source code.

### US-04 -- Choose one of the six royalty report types

**As a** franchise administrator,
**I want to** pick Report Type 1-6 (Classes Detail, Course Listing, Location
By Base Summary, Location By Item Yr/Mth Summary, Class# Item Yr/Mth,
Satellite Course Listing),
**so that** the output is the exact royalty view I need.

**Acceptance criteria**

1. A blank type is rejected: "Report Type must not be blank !".
2. Values outside 1-6 are rejected: "Report Type must be 1 to 6 only !".
3. The chosen type is handed to the report producer unchanged on accept.

---

## Epic E3 -- Entitlement boundaries

### US-05 -- See satellite-course options only when entitled

**As a** head-office user,
**I want** the special options "5. Royalty By Class#, Item Yr/Mth" and
"6. Royalty By Satellite Course Listing" to appear only for users entitled to
franchise 100's satellite-course royalty data,
**so that** ordinary franchise users are not offered reports they should not
run.

**Acceptance criteria**

1. When my royalty records include the franchise-100 record, both legend
   lines are displayed.
2. When they do not, both lines are hidden.
3. (Known gap, acknowledged) The screen still *accepts* typed values 5 and 6
   even when the lines are hidden -- the gate is visibility only; any real
   enforcement would have to live in the report producer, whose source is not
   staged (Unable to determine from source code.).

---

## Epic E4 -- Acting on the request

### US-06 -- Accept and get the report produced

**As a** franchise administrator,
**I want** F7 (Cmd 07 = Accept) to produce my royalty report immediately in my
own session,
**so that** I get the output without a separate batch booking step.

**Acceptance criteria**

1. With all checks passed, F7 calls the royalty report producer SFC714CL with
   exactly three values: the franchise id (as 3 characters), the year/month
   (as 6 characters), and the report type.
2. The call runs inside my interactive job -- no batch job is submitted and no
   job-queue message is displayed by this module's controller.
3. After the call the screen program ends: one accepted request per opening
   of the screen; for another franchise I must re-enter the module.
4. What the producer outputs (spooled report name, layout, data selection) is
   Unable to determine from source code -- SFC714CL is not staged.

### US-07 -- Leave the screen cleanly, or refresh it

**As a** franchise administrator,
**I want** F1 (Cmd 01 = Return) to abandon my request at any moment, and the
other keys to refresh safely,
**so that** mistakes have no consequence.

**Acceptance criteria**

1. F1 exits immediately at any point -- no validation, no message, no report
   call, nothing left behind (the module writes no files).
2. F2/F3/F5/F9 and Enter are enabled keys with no dedicated action: they
   re-display the screen; if the current entry is invalid, the first failed
   rule's message is shown while doing so.
3. The printed legend "Roll keys To Page" exists, but the screen has a single
   format and no roll behaviour is traceable in the program.

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-001, BR-002 | SFC713CL.CLP lines 20-23, 29; SGM580.rpg |
| US-02 | BR-004, BR-005, BR-006 | SFC713.RPG lines 98-117 |
| US-03 | BR-007, BR-008 | SFC713.RPG lines 76-96 |
| US-04 | BR-009 | SFC713.RPG lines 119-145 |
| US-05 | BR-003 | SFC713.RPG lines 33-36, 47-50; SFC713FM.DSPF lines 79-83 |
| US-06 | BR-011, BR-012, BR-015 | SFC713.RPG lines 147-162; SFC713CL.CLP (no SBMJOB) |
| US-07 | BR-010, BR-013 | SFC713.RPG lines 70-74, 151; SFC713FM.DSPF lines 9-20 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SFC713CL_LicenseeSatellite_Royalty_Report*
