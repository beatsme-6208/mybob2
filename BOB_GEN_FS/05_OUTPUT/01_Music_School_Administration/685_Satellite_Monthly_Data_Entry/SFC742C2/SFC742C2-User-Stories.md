# Satellite Monthly Data Entry

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Satellite
Monthly Data Entry module (SFC742C2 / SFC742) from the point of view of the
people who use it. Stories are written in plain business language and grouped
by theme so that business stakeholders, product owners and testers can review
them without needing to understand the underlying technical system.

**Entry-point note.** The menu calls the controller **SFC742C2**, which in
turn calls the RPG program **SFC742** -- the same program object that module
S673 (Licensee Monthly Data Entry) runs through its own controller SFC742CL.
What distinguishes this module is the store constant the controller passes:
**1 (Satellite)** instead of 100 (Licensee). The screen itself is shared and
identical for both menus.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

Two boundaries matter when reading the criteria:

1. The module itself only **lists, validates and dispatches**. The actual
   monthly class-count add is done by SFC741 and the new-class add by SFC738;
   neither source is staged, so criteria about what those programs write stop
   at the call ("Unable to determine from source code.").
2. There is no change and no delete path in this module, so no story promises
   a correction.

---

## Metadata

| Field | Value |
|---|---|
| Module | Satellite Monthly Data Entry (S685) |
| Primary Program | SFC742 (search / marking panel, 361 source lines; shared with S673) |
| Controller / Entry Point | SFC742C2 (33 source lines) |
| Display File | SFC742FM (SCRN1 control, SCRN2 subfile, SCRN3 message line; shared with S673) |
| Called writers | SFC741 (add monthly class count) and SFC738 (add new class) -- sources not staged |
| Batch job | none -- everything runs in the interactive job |
| Menu | option S685 "Satellite Monthly Data Entry" (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- satellite (partner) monthly class reporting |
| Primary Users | Satellite school administration staff with school-user access level 1 or higher |
| Twin module | S673 Licensee Monthly Data Entry (SFC742CL -- same program, store 100 instead of 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC742C2.CLP, SFC742.RPG, SFC742FM.DSPF (staged); SGM580.RPG, DAT507.RPG, DAT508.RPG, MENUCTL.PF, SGMCCUL1.LF, SGMCCU.PF, STCMST.PF, ECMMBR.PF (staged references) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Finding the right classes | US-01, US-02 | A short, trustworthy, paged list |
| E2 -- Recording this month's classes | US-03, US-04, US-05 | See the count, mark it, add it |
| E3 -- Trust and safety | US-06, US-07 | Clean rejection, authority boundaries |

---

## Epic E1 -- Finding the right classes

### US-01 -- See only the satellite classes I am responsible for and that are still running

**As a** satellite school administration user,
**I want to** the list to contain only satellite classes I am registered for
and that are still active,
**so that** I am not asked to record counts for classes that are not mine or
that have stopped.

**Acceptance criteria**

1. The panel is reached only after the standard school-user check passes:
   user group SCH, minimum access level 1, program name SFC742 (BR-01). Any
   other result and the screen never appears.
2. A class row appears only when my user number and that class's franchise id
   exist in the user-franchise authority file; otherwise the row is silently
   omitted (BR-04).
3. A class row appears only when its status is 'A' (active). Closed,
   suspended and draft classes never appear (BR-05).
4. Only classes of store 1 (Satellite) appear -- the store constant is fixed
   by the controller, not by me; the twin licensee menu (S673) shows store 100
   (BR-06).
5. There is no "no rows" message: when nothing matches, the list is simply
   empty (acknowledged gap).

### US-02 -- Narrow the list to what I am looking for

**As a** satellite school administration user,
**I want to** filter the list by franchise id, by "class number starting
from" and by course unit code,
**so that** a franchise with hundreds of classes can be worked a handful of
rows at a time.

**Acceptance criteria**

1. Every filter is optional; with all three empty the list is "all active
   satellite classes of store 1 that I am entitled to" (BR-08).
2. An entered franchise id must exist in the franchise master; otherwise
   "Franchise ID not exits, please check !" appears and nothing is reloaded
   (BR-07). When it exists, its description is shown beside the field.
3. An entered course unit code must exist; otherwise "Course Unit Code is not
   exist, please check !" appears and the field is highlighted (BR-10).
   Accepted codes are the course unit short names, not the 6-digit numbers.
4. A class number entered in "ClassNumber / Start From:" starts the list at
   that number and skips lower numbers; it is a starting point, not an
   exact-match filter (BR-12).
5. Any change to a search field (Enter with a change) clears the list and
   reloads from the first matching row (BR-14).
6. Up to 13 rows are shown at a time; the Roll-Up key brings the next 13 rows
   while more matching rows remain, and disappears when there are none
   (BR-13).
7. (Known gap, acknowledged) Marks I had typed but not submitted are lost
   when the list reloads.
8. (Known gap, acknowledged) The "Course Unit No" box is never filled in, so
   it is always blank (BR-11).

---

## Epic E2 -- Recording this month's classes

### US-03 -- See what is already recorded for the month before I add anything

**As a** satellite school administration user,
**I want to** see, on every row, how many monthly class-count records that
class already has for the current month,
**so that** I do not record the same class twice or miss one that has not
been recorded.

**Acceptance criteria**

1. The ClsCurr column shows the number of monthly class-count records for
   that class number in the current month, counted from the monthly
   class-count file at the moment the row is loaded (BR-16).
2. The month is the system's current month (YYYYMM) worked out once at
   start-up; the screen shows the system date and offers no month field
   (BR-15).
3. Zero means "nothing recorded for this class this month yet" and is
   displayed as 0.
4. (Known gap, acknowledged) After I record a class, the row keeps showing
   the count from before the add until the list is reloaded (risk 4 of the
   wiki).
5. (Known gap, acknowledged) I cannot look at, or record for, any month other
   than the current one.

### US-04 -- Record many classes with one Enter

**As a** satellite school administration user,
**I want to** type X against every class that held classes this month and
press Enter once,
**so that** a month of satellite reporting takes one pass instead of one
screen per class.

**Acceptance criteria**

1. The screen legend states the contract: "X = AddMonthlyClassCount".
2. For every row still marked X, the module hands (my user number, the class
   number) to the monthly class-count add program, in the order the rows are
   displayed, top to bottom (BR-19).
3. After the hand-over the X is cleared from that row and the row is
   refreshed, so the same row cannot be recorded twice by accident in the
   same pass.
4. A row whose mark box was changed to blank is not recorded.
5. What the add program actually writes, and what it validates, is outside
   this module: "Unable to determine from source code."
6. (Known gap, acknowledged) There is no confirmation prompt and no "n
   records added" summary.
7. (Known gap, acknowledged) If the add program fails part-way through the
   batch, the rows already processed stay done and the rest are not
   attempted.

### US-05 -- Add one class directly by class number

**As a** satellite school administration user,
**I want to** put a class number in the ClassNumber field and press F9
(screen legend "Cmd 09 = AddNewClass"),
**so that** a class that is not on the current page -- or not on the list at
all -- can be recorded without scrolling to it.

**Acceptance criteria**

1. F9 is the only key that reaches the add-new-class program; the program
   passes my user number and the class number field as it stands (BR-21).
2. The list is rebuilt immediately afterwards, so if the class became
   visible it appears in the list.
3. (Known gap, acknowledged) This module does not check that the class number
   exists, is active or is mine before calling the program -- with an empty
   field it calls with 0; the validation duty belongs entirely to the add
   program (source not staged).

---

## Epic E3 -- Trust and safety

### US-06 -- Have a half-typed selection refused without anything being recorded

**As a** satellite school administration user,
**I want to** the screen refuse an incomplete or wrong selection,
**so that** a slip of the keyboard never records a monthly count I did not
ask for.

**Acceptance criteria**

1. A mark box containing anything other than X or blank is rejected with
   "Please select by 'X' only !", the list scrolls to that row and the mark
   box is highlighted (BR-18).
2. That Enter records **nothing at all** -- even valid X marks on other rows
   are not processed until the bad mark is corrected (all-or-nothing).
3. An unknown franchise or unknown course unit code stops the pass with its
   own message and no adds happen (BR-07, BR-10).
4. Nothing on this screen deletes or changes an existing monthly count; the
   only undo is to clear the X before pressing Enter (BR-20, BR-22).
5. (Known gap, acknowledged) The "School/School not exist" message highlights
   the ClassNumber field instead of a school field, because the
   franchise/school check reuses the ClassNumber error indicator (risk 6 of
   the wiki).

### US-07 -- Stay inside my authority

**As a** supervisor,
**I need to** the module to be closed to users below the minimum access
level and to classes of franchises they are not registered for,
**so that** satellite reporting cannot be done by, or seen by, the wrong
people.

**Acceptance criteria**

1. Entry requires the school-user check to pass: user exists, is a school
   user, has an access level, and meets the level required for program
   SFC742 (or level 1 if none is set) (BR-01).
2. The controller passes PRGNM = 'SFC742' -- the name of the program it
   calls, even though the controller itself is called SFC742C2. One
   authority row for 'SFC742' therefore covers both the satellite menu
   (S685) and the licensee menu (S673); that is the intended shared
   pattern, not a defect (BR-01, section 9 of the wiki).
3. Data scope is enforced row by row from the user-franchise authority file
   (BR-04); a franchise I am not registered for never appears, and the module
   gives me no way to enumerate it.
4. (Known gap, acknowledged) The franchise I type in the search field is not
   itself checked against my authority -- only against the franchise master;
   row filtering and the row-level authority check are what keep me in scope.
5. (Known gap, acknowledged) Calling the program directly, bypassing the
   menu, skips the entry check; the internal user number is then 0, so the
   row-level authority check fails and the list comes up empty rather than
   leaking data.

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-04, BR-05, BR-06 | SFC742.RPG lines 226-228, 245-251, 263-266; SFC742C2.CLP line 6 |
| US-02 | BR-07, BR-08, BR-10, BR-12, BR-13, BR-14 | SFC742.RPG lines 111-143, 149-158, 213-217, 258-277, 328; SFC742FM.DSPF lines 51-55, 94-116 |
| US-03 | BR-15, BR-16 | SFC742.RPG lines 55-57, 70-84, 314-321 |
| US-04 | BR-18, BR-19, BR-03 | SFC742.RPG lines 165-194; SFC742FM.DSPF line 129 |
| US-05 | BR-21 | SFC742.RPG lines 104-109; SFC742FM.DSPF line 56, line 126 |
| US-06 | BR-07, BR-09, BR-10, BR-18, BR-20, BR-22 | SFC742.RPG lines 111-143, 165-194; ERR lines 356-361 |
| US-07 | BR-01, BR-02, BR-04 | SFC742C2.CLP lines 15, 22-31; SGM580.rpg lines 32-141; SFC742.RPG lines 226-228, 245-248 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SFC742C2_Satellite_Monthly_Data_Entry*
