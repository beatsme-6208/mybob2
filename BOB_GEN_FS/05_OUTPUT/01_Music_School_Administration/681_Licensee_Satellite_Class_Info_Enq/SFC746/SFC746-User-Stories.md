# Licensee/Satellite Class Info Enq

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Licensee/Satellite Class Info Enq module (SFC746CL/SFC746) from the
perspective of the people who use it. Stories are written in plain business
language, grouped by theme, so that business stakeholders, product owners,
and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must
be true for the story to be considered complete.

A source-level defect affecting the menu entry path is documented in
US-05 (and in the Business Rules Wiki, BR-12): the staged controller passes
three parameters to a program whose parameter list now has five, so as
staged the menu path displays an empty list. The stories below describe the
module's designed behaviour, with that caveat called out where it applies.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite Class Info Enq (S681) |
| Primary Program | SFC746 (subfile search panel) |
| Controller | SFC746CL |
| Detail program | SFC747 (called on `I` selection; source not staged) |
| Menu | Licensee/Satellite menu option S681 (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- Franchise (Licensee/Satellite) class enquiry |
| Primary Users | Franchise administration / licensee liaison users (SCH user group) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC746CL.CLP, SFC746.RPG, SFC746FM.DSPF (all staged) |

---

## Story Map Overview

The 10 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Browsing franchise class information | US-01, US-02, US-03, US-04 | Search, list, page, detail |
| E2 -- Returning a selection to the caller | US-05 | `X` selection (select mode) |
| E3 -- Trustworthy input | US-06, US-07, US-08 | Validation and existence guards |
| E4 -- Trust and safety | US-09 | Authorization gate |
| E5 -- Way out | US-10 | Clean exit |

---

## Epic E1 -- Browsing franchise class information

### US-01 -- Browse the franchise classes in a paginated list

**As a** franchise administration user,
**I want to** see the licensee/satellite classes in a screen list of 13 rows
showing class number, franchise id, outlet location, course code, day, start
and end dates, start time, teacher number, teacher or group name and class
status,
**so that** I can get an overview of what classes the franchise network runs.

**Acceptance criteria**

1. With no search options entered (all zeros/blank), the list starts at the
   beginning of the franchise class file and fills 13 rows.
2. Each row's start and end dates display as DD/MM/YYYY (the file stores
   them as YYYYMMDD and the program converts them).
3. For a class taught by an individual teacher (teacher type '1') the row
   shows the teacher's name from the teacher master; for a class run by a
   common-membership group it shows the member name.
4. (Known gap, acknowledged) The list only comes up empty-by-design when no
   filter matches; as staged, the menu entry path itself passes a
   misaligned parameter set, so the list appears empty even with no filters
   -- see US-05 criterion 4.
5. The module writes nothing: browsing cannot alter any data.

### US-02 -- Narrow the list by franchise, course unit, teacher, status or
starting class

**As a** franchise administration user,
**I want to** combine search options -- Franchise ID, CrseUnitCode,
Teacher# and Class Sts -- and start the listing from a Class number,
**so that** the list shows exactly the slice I am looking for.

**Acceptance criteria**

1. All four option filters apply together: a row is shown only if it matches
   every option that is not zero/blank.
2. Class Sts `?` and Class Sts blank both mean "all statuses".
3. Class# is a START position, not a match: Class# 500 lists all matching
   classes from number 500 upward.
4. Entering or changing any option and pressing F3 rebuilds the list from
   the new start position.
5. (Known gap, acknowledged) The former school/school-location option was
   removed on 10/03/2017; there is no school-level scoping anymore.

### US-03 -- Page forward through a long list

**As a** user,
**I want to** press the roll-up key to load the next page of 13 rows below
the rows I am looking at,
**so that** I can work through more rows than fit on one screen.

**Acceptance criteria**

1. F11 (the ROLLUP key) loads the next page; already-loaded rows remain
   visible above (the subfile is a KEEP/OVERLAY subfile).
2. Paging stops at the end of the matching rows; an empty result shows no
   rows (the "no detail" indicator is set).
3. (Known gap, acknowledged) The loader is not capped at the 13-row page
   size by a row counter (the DO counter is bypassed by the GOTO-per-row
   pattern, and SCRNSZ is set to 14); a search that matches 14 or more rows
   on one load reaches a subfile-full condition with no handling in the
   source -- exact runtime behaviour: "Unable to determine from source
   code."

### US-04 -- Open the detail view of a class

**As a** franchise administration user,
**I want to** type `I` in the Sel column of a row and press Enter,
**so that** I open the Licensee Class detail view for that class.

**Acceptance criteria**

1. For every row marked `I`, the detail program SFC747 is called in my own
   job with the class number (screen legend: "I = View Licensee Class").
2. After the detail returns, my mark is cleared, the list is redisplayed and
   I can continue browsing.
3. The detail view itself (files read, fields shown) is out of scope here:
   SFC747 is not staged -- "Unable to determine from source code."
4. The call passes the panel's INNUMB parameter value unchanged (999 when
   entered from the menu as staged); what the detail program does with it is
   "Unable to determine from source code."

---

## Epic E2 -- Returning a selection to the caller

### US-05 -- Return one selected class to the calling program

**As a** program that launches this enquiry on the user's behalf,
**I want** the user to be able to mark one row `X` and have the program
return that row's franchise id, outlet location and class number to me,
**so that** I can continue my processing with the chosen class.

**Acceptance criteria**

1. When I call the program with real (non-sentinel) search parameters, the
   screen shows the "X = Sel Licensee Class" legend and an `X` mark on a row
   returns the row's values as the program's return parameters
   (franchise id, location, class number) and ends the run.
2. When the program is started with the sentinel "no filter" values (999 /
   999 / 99999999), it runs in browse mode: the X legend is hidden and only
   `I` is accepted.
3. (Defect, as staged) The staged controller was written for the earlier
   three-parameter interface; it passes 999, 999, 99999999 into a
   five-parameter list, so from the menu the program actually lands in
   select mode (X legend visible) while the franchise filter holds the
   sentinel 99999999 and no rows are listed at all. The menu path and the
   panel's parameter list must be reconciled before this story works.
4. The three return values map to the entry parameters FID, SCHSTR and
   CLASS# respectively; the panel performs no further processing after the
   selection (it returns immediately).

---

## Epic E3 -- Trustworthy input

### US-06 -- Know that the franchise id I typed is real (and which one it is)

**As a** user,
**I want** a non-blank Franchise ID to be checked against the franchise
master and its name echoed on the screen,
**so that** I know which outlet I am listing before I read the rows.

**Acceptance criteria**

1. An id that does not exist in the franchise master is rejected with
   "Franchise ID not exits, please check." (typo verbatim) and the Franchise
   ID field is highlighted; the screen redraws keeping my input.
2. A valid id shows the franchise name in the name area next to the field on
   the next screen write.
3. A blank/zero Franchise ID is NOT rejected -- it means "all franchises"
   (the dead message "Franchise ID must not be blank." is never shown).

### US-07 -- Be limited to valid class status codes

**As a** user,
**I want** the Class Sts field to accept only a valid status code, `?` or
blank,
**so that** I cannot request a listing by a nonsense status.

**Acceptance criteria**

1. `?` is accepted and treated as "all" (converted to blank before the list
   is built).
2. Blank is accepted and means "all" (screen legend "(Blank for all)").
3. Any other value that is not a code in the class status table SZSTSF is
   rejected with "Please eneter a valid class status or blank." (typo
   verbatim) and the Class Sts field is highlighted.

### US-08 -- Be told I may only mark `I` in browse mode

**As a** user browsing from the menu,
**I want** a clear message when I mark a row with anything other than `I`,
**so that** I do not wonder why nothing happens.

**Acceptance criteria**

1. In browse mode (sentinel entry), a non-blank mark other than `I` on any
   changed row produces "Please select by 'I' only." and the Sel column is
   reverse-imaged; the screen redraws.
2. In select mode (real entry parameters), an `X` mark is legal and
   processed as the selection (US-05).
3. (Known gap, acknowledged) As staged, the menu path runs in select mode by
   accident of the parameter mismatch (US-05), so this gate is bypassed --
   another symptom of the same defect.

---

## Epic E4 -- Trust and safety

### US-09 -- Only authorized users may reach this enquiry

**As a** security administrator,
**I want** the module to admit only users who pass the school-user
authorization check,
**so that** franchise class information is not reachable by unauthorised
profiles.

**Acceptance criteria**

1. The controller retrieves the signed-on profile and calls the family gate
   SGM580 with user group 'SCH', minimum access level 1 and program name
   'SFC746' (exact match -- no cross-naming quirk).
2. Any answer other than cancel code 'OK' ends the controller immediately:
   no screen, no processing, no print.
3. There is no per-outlet restriction inside the panel -- once inside, any
   franchise in the master can be listed; the SGM580 level is the only
   entitlement decision.
4. The panel is read-only: no story in this module can change data.

---

## Epic E5 -- Way out

### US-10 -- Leave without changing anything (F1)

**As a** user,
**I want** F1 (Cmd 01 = Return) to end the enquiry at any time,
**so that** I can back out without side effects.

**Acceptance criteria**

1. F1 is the first key tested after every screen display; it returns to the
   caller immediately.
2. No data is written, no report is produced and no program is called on
   the F1 path.
3. The screen legend "Cmd 01 = Return" maps to F1 (the legacy "Cmd nn"
   numbering means function keys F1/F2/F7; here only Cmd 01 is programmed,
   plus F3 = re-search and F11 = next page).
