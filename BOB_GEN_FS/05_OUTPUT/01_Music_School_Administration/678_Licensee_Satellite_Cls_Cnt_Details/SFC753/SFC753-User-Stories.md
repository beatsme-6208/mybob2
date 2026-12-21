# Licensee/Satellite Class Count Details

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Licensee/
Satellite Class Count Details module (SFC753CL/SFC753) from the perspective of
the people who use it. Stories are written in plain business language, grouped
by theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so
that [I get a business outcome]. Acceptance criteria describe what must be true
for the story is considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite Class Count Details (S678) |
| Primary Program | SFC753 (selection panel) |
| Controller | SFC753CL |
| Detail listing program | SFC754 (called in-job; print file SFC754RP) -- source not staged |
| Menu | Licensee/Satellite menu option S678 (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- Franchise (Licensee/Satellite) monthly class counts |
| Primary Users | Franchise administration / licensee liaison users (SCH user group) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC753CL.CLP, SFC753.RPG, SFC753FM.DSPF (all staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Requesting the class count listing | US-01, US-02 | Outlet, month and class-status scope |
| E2 -- Trustworthy input | US-03, US-04, US-05 | Validation and existence guards |
| E3 -- Trust and safety | US-06 | Authorization gate |
| E4 -- Way out | US-07 | Clean exit without printing |

---

## Epic E1 -- Requesting the class count listing

### US-01 -- Print the class count detail for one outlet and month

**As a** franchise administration user,
**I want to** enter a Processing Yr/Mth (YYYYMM) and the 3-digit Licensee/
Satellite Id and press F7 (Cmd 07 = Accept),
**so that** I get the printed class-count detail listing for that single outlet
and month.

**Acceptance criteria**

1. With a valid month, an existing outlet id and a legal report type, F7
   dispatches the detail program SFC754 with the three values (id, year/month,
   report type) and the listing prints in my own job.
2. The listing prints through SFC754RP at 180 columns wide, 12 CPI, no fixed
   page length (controller override).
3. The printed content itself is out of scope here (SFC754 not staged --
   "Unable to determine from source code.").
4. After the print dispatch the screen closes; a second listing needs a second
   run.

### US-02 -- Choose which class statuses the listing counts

**As a** franchise administration user,
**I want to** set Report Type to A (Active), P (Process), V (Voided) or leave it
blank for all,
**so that** the listing matches the class-status scope of my task.

**Acceptance criteria**

1. Only A, P, V and blank are accepted; anything else is rejected with
   "Report Type must be A , P or V only !" and the field is highlighted.
2. Blank is explicitly allowed and the screen legend says "( A=Active,
   P=Process, V=Voided, Blank=All )".
3. The character is passed to SFC754 unchanged; (known gap, acknowledged) the
   dead message "Report Type must not be blank !" is never shown, and how each
   code filters the output lives inside SFC754 -- "Unable to determine from
   source code.".

---

## Epic E2 -- Trustworthy input

### US-03 -- Get precise, field-pointing error messages

**As a** user of the screen,
**I want** each input mistake to produce its own red message on line 19 and
highlight the offending field,
**so that** I can fix the exact problem instead of guessing.

**Acceptance criteria**

1. Blank year/month: "Processing Yr/Mth must not be blank." (field highlighted).
2. Month part greater than 12: "Month cannot be greater than 12 !"; month part
   equal to 0: "Month cannot be equal to 0 !".
3. Zero id: "Licensee/Satellite ID cannot be zero !"; bad report type:
   "Report Type must be A , P or V only !".
4. After any error the screen redraws keeping everything I typed; error
   messages and highlights clear on the next pass.
5. (Known gap, acknowledged) The year part of the year/month is not validated
   at all -- only the month part (1-12) and the later data-existence check
   guard against nonsense values.

### US-04 -- Know that the outlet id I typed is real (and which one it is)

**As a** user,
**I want** the system to check the Licensee/Satellite Id against the franchise
master and echo the outlet's name,
**so that** I never print for a wrong or non-existent outlet.

**Acceptance criteria**

1. An id that is not in the master SFCMST is rejected with "Licensee/Satellite
   ID doest not exist,pls check !" (typo shown exactly as in the program).
2. A valid id shows the 40-character outlet name next to the Id field in pink
   on the next screen refresh.
3. Only a single id is supported -- no ranges, no multi-select.

### US-05 -- Be stopped when the month has no data

**As a** user,
**I want** the system to check that monthly licensee/satellite data exists for
the month I entered before printing,
**so that** I do not collect empty listings for months that were never
generated.

**Acceptance criteria**

1. The entered YYYYMM is looked up in the monthly data file SFRDTL; a month
   without data is rejected with "Licensee/Satellite data not exist, please
   check !".
2. The check is a key lookup on the year/month, so it proves data exists for
   that month, not necessarily for the chosen outlet (the per-outlet outcome is
   decided inside SFC754 -- unprovable from staged source).
3. The check runs on every key press that gets that far, not only on F7.

---

## Epic E3 -- Trust and safety

### US-06 -- Only authorized users may reach this report

**As a** security administrator,
**I want** the controller to verify the signed-on user against the school-user
authorization data before the screen appears,
**so that** franchise financial/class data cannot be printed by unauthorized
staff.

**Acceptance criteria**

1. The controller calls the standard gate SGM580 with user group 'SCH', minimum
   access level 1 and program name 'SFC753' (exact match, no cross-naming).
2. If the gate does not return cancel code 'OK', the controller ends -- no
   screen, no print, no further processing.
3. (Known gap, acknowledged) Beyond the gate there is no per-outlet entitlement
   check: any existing outlet id passes; filtering per user inside SFC754 is
   not provable from staged source.

---

## Epic E4 -- Way out

### US-07 -- Leave without printing (F1)

**As a** user,
**I want** F1 (screen legend "Cmd 01 = Return") to close the screen immediately,
**so that** I can abandon a mistaken request without producing output.

**Acceptance criteria**

1. F1 exits at once -- even if the current screen contents are invalid; nothing
   is printed and no job is submitted anywhere (the module never uses batch
   submission).
2. F2, F3, F5 and F9 are enabled on the screen but unprogrammed: they simply
   re-display the panel after validation (Enter behaves the same).

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-02, BR-03, BR-12 | SFC753CL.CLP lines 29-30; SFC753.RPG lines 24-25, 109-114 |
| US-02 | BR-08 | SFC753.RPG lines 92-100; SFC753FM.DSPF lines 65-66, 68-71 |
| US-03 | BR-04, BR-05, BR-14 | SFC753.RPG lines 51-52, 56-76, 78-82, 92-100 |
| US-04 | BR-06, BR-07 | SFC753.RPG lines 78-90; SFC753FM.DSPF lines 58-64 |
| US-05 | BR-09 | SFC753.RPG lines 102-107 |
| US-06 | BR-01 | SFC753CL.CLP lines 13, 20-23 |
| US-07 | BR-10, BR-11 | SFC753.RPG lines 54, 109; SFC753FM.DSPF lines 15-20, 45, 48 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SFC753CL_LicenseeSatellite_Cls_Cnt_Details*
