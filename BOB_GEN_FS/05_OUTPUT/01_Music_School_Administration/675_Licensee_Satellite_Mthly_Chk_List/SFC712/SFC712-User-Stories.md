# Licensee/Satellite Mthly Chk List

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Licensee/Satellite Mthly Chk List module (SFC712CL/SFC712) from the
perspective of the people who use it. Stories are written in plain business
language, grouped by theme, so that business stakeholders, product owners,
and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete. Every criterion is traceable to
the staged source; where a capability depends on the unstaged batch job
SFC711JQ it is marked as a known gap rather than asserted.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite Mthly Chk List (S675) |
| Primary Program | SFC712 (selection panel) |
| Controller | SFC712CL |
| Batch listing job | SFC711JQ (job name SFC711JQ) -- source not staged |
| Menu | Licensee/Satellite (franchise) menu option S675 (exact menu number not confirmed from source) |
| Access control | SGM580, user group 'SCH', minimum access level 1, PRGNM 'SFC712' |
| Business Area | Music School Administration -- Licensee/Satellite (franchise) monthly cycle |
| Primary Users | Franchise administration users (Licensee/Satellite support and head-office franchise administration) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC712CL.CLP (71 lines), SFC712.RPG (243 lines), SFC712FM.DSPF (68 lines) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Requesting the monthly check list | US-01, US-02 | Identity range and reporting month |
| E2 -- Working inside my own authority | US-03 | Defaults and entitlements for franchise identities |
| E3 -- Getting the report delivered | US-04, US-05 | Batch submission, PDF by e-mail, confirmation |
| E4 -- Trust and safety | US-06, US-07 | Clean cancel, no data changed |

---

## Epic E1 -- Requesting the monthly check list

### US-01 -- Choose which franchise identities the check list covers

**As a** franchise administration user,
**I want to** enter an "Id From" and an "Id To" Licensee/Satellite identity
number and see the franchise name of each one beside it,
**so that** the monthly check list covers exactly the group of franchise
schools I am working on.

**Acceptance criteria**

1. Both identity numbers are required: a blank start gives "Licensee/
   Satellite Id From must be entered." and a blank end gives "Licensee/
   Satellite Id To must be entered.", each with the offending field
   highlighted and the cursor placed on it.
2. A number that is not one of my authorised identities is rejected with
   "You are not authorised to access this Id.Pls check.".
3. A number that is authorised but has no franchise master record is
   rejected with "Licensee/Satellite Id not valid Id." and its description
   area is cleared.
4. A valid identity shows its 40-character franchise description next to the
   number as soon as the entry passes the checks.
5. A reversed range (Id To lower than Id From) is rejected and both fields
   are highlighted at the same time. (Known wording defect, acknowledged: the
   message text says "Id To must >= Licensee/Satellite Id To" although the
   rule is Id To >= Id From.)
6. Identities in between the two numbers are not individually checked at
   this screen (known gap -- the range endpoints are the only authority
   tests).

### US-02 -- Pick one reporting month

**As a** franchise administration user,
**I want to** enter the Item Yr/Mth as a six-digit year and month,
**so that** the check list reports the monthly cycle I am closing.

**Acceptance criteria**

1. The month is required; leaving it blank is rejected with "Printing Year /
   Month must be blank !".
2. A month that does not form a real calendar month is rejected with
   "Year/Month must be in YYYYMM format." (the day part is always taken as
   the first of the month).
3. A year outside the range configured in the system options is rejected and
   the date utility's own message ("Year MUST be within <from> and <to>.")
   is shown on the error line.
4. The field is prompted with "( e.g:YYYYMM )" on the screen.
5. (Known gap, acknowledged) A month later than the current system month is
   **not** rejected -- that rule is commented out in the program and its
   message is never used.

---

## Epic E2 -- Working inside my own authority

### US-03 -- Only see the franchise identities I am entitled to

**As a** franchise administration user,
**I want** my Id From and Id To to arrive already filled with the first and
last franchise identity I am entitled to,
**so that** I normally only have to press a key to run the list for my whole
book of schools and never see identities that are not mine.

**Acceptance criteria**

1. On entry the range is rebuilt from the franchise-authority list for my
   internal user number: the first identity I am entitled to becomes Id From
   and the last becomes Id To, in the order stored in that list.
2. Any value carried in from a previous caller is discarded -- the screen
   never inherits an old range.
3. If I have no authority rows at all, both fields come up blank and I must
   type them; whatever I then type fails the authority test.
4. The descriptions of the defaulted identities are shown next to the
   numbers.
5. If my internal user number was not supplied by the authority check
   (user number zero), no identity can pass the checks and the report cannot
   be requested.

---

## Epic E3 -- Getting the report delivered

### US-04 -- Send the request to the batch listing job and know it was accepted

**As a** franchise administration user,
**I want** Cmd 07 to hand my request to the system's monthly check list job
and show me a confirmation,
**so that** I can get on with my work while the list is produced.

**Acceptance criteria**

1. Cmd 07 is the only key that launches the report; pressing Enter alone
   re-displays the panel, and Cmd 01 cancels.
2. The job is submitted with my user number, Id From, Id To, the month and
   the additional-feature flag, and carries the job name SFC711JQ.
3. The job goes to the job queue configured as system option 8228.
4. A confirmation naming job SFC711JQ is displayed after submission.
5. Submission happens immediately; this screen offers no scheduled date or
   time.
6. (Known gap, acknowledged) What the job actually prints -- columns,
   selection logic, output queue -- is not determinable from this module's
   source: "Unable to determine from source code."

### US-05 -- Ask for the report as a PDF e-mail attachment when I have e-mail

**As a** franchise administration user with a registered e-mail address,
**I want** to tick "Receive Report In PDF Format Through E-mail Attachment"
before I submit the request,
**so that** the check list reaches me as a PDF without me collecting a
printed copy.

**Acceptance criteria**

1. The "Additional Feature" heading, the tick box and its caption appear
   only when the system confirms that my signed-on user has an e-mail
   address; when it does not, all three are hidden and the field cannot be
   used.
2. The tick box accepts only 'X' or blank -- anything else is rejected with
   "Please select by 'X' only.".
3. Whatever I ticked is passed unchanged to the listing job.
4. The e-mail eligibility check is made once when the screen is entered,
   before I type anything.
5. (Known gap, acknowledged) How the listing job produces and sends the PDF
   is "Unable to determine from source code."; at this screen the rule is
   enforced by hiding the option, not by a second program check at accept
   time.

---

## Epic E4 -- Trust and safety

### US-06 -- Abandon the request cleanly

**As a** franchise administration user,
**I want** Cmd 01 (Return) to leave the screen immediately,
**so that** a mistaken visit does not create a listing job nobody asked for.

**Acceptance criteria**

1. Cmd 01 returns the cancel key 'KA' and the controller ends without
   looking up a job queue and without submitting a job.
2. Nothing is written to any file on the cancel path; no work file or
   work member is created by this module at all.

### US-07 -- Know that asking for a report changes no business data

**As a** franchise administration user or auditor,
**I want** this screen to read reference data only,
**so that** running the check list can never alter franchise, authority or
monthly data.

**Acceptance criteria**

1. The panel only reads the menu-control caption record, the franchise
   authority list and the franchise master; it never adds, updates or
   deletes a record.
2. The panel produces no printed output of its own -- the listing is created
   solely by the batch job.
3. Every error path returns to the same screen with the message cleared on
   the next attempt, so no half-submitted request can linger.

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-06, BR-07, BR-08 | SFC712.RPG lines 118-167; ERR E-list lines 238-242; SFC712FM.DSPF lines 36-47 |
| US-02 | BR-09, BR-10 | SFC712.RPG lines 170-214; SGM525.rpg; DAT506.rpg; SFC712FM.DSPF lines 48-53 |
| US-03 | BR-02, BR-04, BR-05 | SFC712.RPG lines 77-96; SGM580.rpg lines 62-64 |
| US-04 | BR-13, BR-14, BR-15, BR-16, BR-17 | SFC712.RPG lines 112-115, 223-225; SFC712CL.CLP lines 49-69 |
| US-05 | BR-11, BR-12 | SFC712.RPG lines 98-104, 216-221; SGM670.rpg lines 16-39; SFC712FM.DSPF lines 54-66 |
| US-06 | BR-13, BR-18 | SFC712.RPG lines 112-115; SFC712CL.CLP line 49 |
| US-07 | BR-18, BR-19 | SFC712.RPG lines 14-17, 58-60, 109-110 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SFC712CL_LicenseeSatellite_Mthly_Chk_List*
