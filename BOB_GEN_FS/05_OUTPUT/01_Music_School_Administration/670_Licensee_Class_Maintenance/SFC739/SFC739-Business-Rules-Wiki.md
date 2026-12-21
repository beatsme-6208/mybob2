# Licensee Class Maintenance

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Licensee Class Maintenance module
(menu S670: controller program SFC739CL, interactive program SFC739) in plain
business language. It is one of four module documents; the companion
documents are the User Stories, the ERD, and the Complete Functional
Specification (which embeds this wiki in full).

The module is the front door for maintaining classes belonging to Yamaha's
licensee and satellite music schools. From a single entry screen an
authorized user finds a licensee class (by search or by typing its class
number), is checked against the licensee-access list for that class, and is
then handed either to the class-change helper or to the add-class helper.
The entry program itself only looks data up: it writes nothing. What the
class can actually be changed to is decided inside the helper programs.

Source basis: staged members SFC739CL.CLP (31 lines), SFC739.RPG (199
lines, of which 98 are full comment lines and none are commented-out code
via the '-' column-7 marker), SFC739FM.DSPF (58 lines) in
01_SOURCE_FILE\SFC739CL_Licensee_Class_Maintenance, plus the staged source
of the search helper SFC746. No live system access was used; wherever the
staged source cannot prove a behaviour, the statement reads exactly "Unable
to determine from source code."

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

The Licensee Class Maintenance menu (on-screen title "Licensee/Satellite
Class Maintenance") is the entry point of a three-program family that looks
after the class master for licensee and satellite schools:

| Program | Type | Purpose |
|---|---|---|
| SFC739CL | CL controller | Access check (SGM580); resolves the user's internal number; runs the entry program |
| SFC739 | Interactive RPG | Entry screen: read a class number (typed or found via search), verify it exists, verify the user's access to its licensee, verify its status, then hand the user to the right helper. Reads only -- it never updates a file |
| SFC739FM | Display file | The single entry screen (title "Licensee/Satellite Class Maintenance") with Cmd 01/02/07/09 |
| SFC746 | Class search helper | Pops up a selectable list of licensee classes (this is also the stand-alone "Licensee/Satellite Class Info Enq" menu, S681); returns the class the user marks for selection |
| SFC738 | Add-class helper | Invoked by Cmd 09 to add a new licensee class. Source not staged: behaviour Unable to determine from source code |
| SFC748 | Class-change helper | Invoked by Cmd 07 on a validated, active, authorised class. Source not staged: behaviour Unable to determine from source code |
| SFC750 | Void helper (retired) | Was invoked by the former Cmd 08 "Void Class + All detail"; the whole Cmd 08 block is commented out in the source and is not reachable |

A "licensee" is a franchised/satellite school operator; each class belongs to
one licensee. On top of the school-user access check at entry, the module
enforces per-licensee access: the user's internal number must appear in the
licensee user access list for the licensee that owns the class.

The entry program performs no adds, changes or deletes itself; every update
path leads into a helper program.

## 2. How to Access This Module

This module is offered as menu option "Licensee Class Maintenance" (S No
670) in the Music School Administration menu. Entry is protected by the
standard school-user access check (user group 'SCH', minimum access level 1,
program name 'SFC739'); a user who fails the check never sees the screen.
After that gate, every class read is additionally checked against the
licensee user access list (see BR-006).

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 670) | (option number not confirmed from source) | SFC739CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SFC739-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Licensee Class Maintenance Entry Screen | P0 | BR-001, BR-002, BR-015 |
| US-002 | Find a Licensee Class by Search | P0 | BR-004, BR-005, BR-006 |
| US-003 | Enter a Class Number Directly and Have It Verified | P0 | BR-006, BR-007, BR-008, BR-009, BR-011 |
| US-004 | Only Touch Classes of My Own Licensee | P0 | BR-002, BR-006 |
| US-005 | Open an Active Class for Maintenance | P0 | BR-009, BR-010 |
| US-006 | Add a New Licensee Class | P0 | BR-012 |
| US-007 | Leave the Module; Voiding Is No Longer Offered | P0 | BR-003, BR-013, BR-014 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SFC739'. If the check does not return OK, the controller ends
immediately: no screen and no message raised by the controller itself (the
failure presentation is the shared check program's own).

Source: SFC739CL.CLP lines 20-23 -- RTVUSRPRF followed by CALL SGM580 with
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL),
&MINLVL = 1, &PRGNM = 'SFC739'; IF &CANCOD *NE 'OK' THEN GOTO END.

### BR-002: The user's internal number travels with every action

The access check converts the signed-in user into an internal user number,
and the controller passes that number to the entry program as its only
input. Every per-class access decision in this module is made against that
number (unlike some sibling enquiry modules, which receive the number and
never use it).

Source: SFC739CL.CLP line 29 (CALL PGM(SFC739) PARM(&INNBR)); SFC739.RPG
*ENTRY PLIST PARM INNUMB (line 39); INNUMB is a key part of both access-list
lookups (lines 41-43 KLIST, 82 and 158 CHAIN SFRUAL).

### BR-003: This entry screen changes nothing itself

The entry program only reads: the menu control record, the licensee class
master, and the licensee user access list. It contains no file write,
update or delete of any kind. All actual adding and changing of class data
happens inside the helper programs (BR-010, BR-012).

Source: SFC739.RPG -- file specifications lines 13-18 (SFC739FM workstation
file; MENUCTL, SFRUAL, SFRCLS read-only input files); the only CALLs to
helper programs are at lines 75 (SFC746), 145 (SFC738) and 180 (SFC748); no
WRITE/UPDATE/DELETE operation appears in the active code.

### BR-004: Cmd 02 searches the licensee classes

Cmd 02 (SrchClass) opens the licensee class search helper over the licensee
class master. The user narrows and marks a class there; when a class is
confirmed for selection, control returns here with that class number. If no
usable class comes back, the search is simply offered again: the search
cycles until a class passes the existence, access and active-status checks,
or the user's access is refused (BR-006).

Source: SFC739.RPG lines 73-93 -- Cmd 02 (indicator KB) loop: CALL 'SFC746'
with a zero franchise filter, a zero location filter and the class number
returned by the helper; CHAIN SFRCLS; go to the maintenance handoff only on
a found, authorised, active class; otherwise the loop repeats the CALL.
SFC746.RPG lines 208-213 -- a row marked 'X' with the helper started in
selection mode returns its licensee, location and class number to the
caller.

### BR-005: A searched class must be active before it can be maintained

From the search path, only a class whose status is 'A' (active) proceeds to
maintenance. A class found but not active, or a class that no longer exists
when it is re-read, sends the user back to the search screen; a class whose
licensee the user is not entitled to produces the access error (BR-006).

Source: SFC739.RPG lines 80-93 -- after the search returns: CHAIN SFRCLS
(indicator 98); if found, access-list check then test class status equals
'A' (line 88) with the handoff on success; every non-success path falls
through to the loop-end at lines 91-93, re-invoking the search helper.

### BR-006: A class may only be opened when the user is linked to its licensee

Before any class is read for maintenance (search path or typed path), the
user's internal number is checked against the licensee user access list for
the licensee that owns the class. No access-list entry means the message
"You are not authorised to access this class.Pls check." on the red error
line, the class number field highlighted, and control back to the entry
screen. This per-licensee gate was added on 17/04/2015.

Source: SFC739.RPG key list KUAL1 (internal number + licensee of the read
class, lines 41-43), CHAIN SFRUAL at lines 82-90 (search path) and 158-163
(typed path); not-found produces message 06 (table entry line 198) with the
error flag; the SFRUAL file specification (line 16) and the typed-path
chain (line 158) carry the sequence-area marker '17045', matching the
170415 history entry "Check user authority to access class".

### BR-007: The class number must name an existing class

On the typed path (class number entered on the entry screen), the class
must exist in the licensee class master. A missing class produces "Class
not exits, please check !" (source wording kept verbatim, including the
spelling) on the red error line with the class number field highlighted.

Source: SFC739.RPG lines 151-156 -- CHAIN SFRCLS on the entered class
number; not-found loads message 01 (table entry line 193) and returns to
the entry screen.

### BR-008: A class that is being voided is locked out

A class whose status is 'V' (being voided) is refused with "Class record
BEING VOIDED......." and cannot be opened for maintenance.

Source: SFC739.RPG lines 164-169 -- class status equals 'V' loads message
05 (table entry line 197); the history entry 291216 "Chg display msg" and
the sequence markers '29126' show this replaced the former single
not-active test (the older check is still visible, commented, on line 164).

### BR-009: Only an active class can be maintained

After the voiding check, a class whose status is not 'A' (active) is refused
with "Class record not in ACTIVE status." Only active classes reach the
maintenance handoff.

Source: SFC739.RPG lines 170-174 -- class status not equal to 'A' loads
message 07 (table entry line 199); active status is also the gate on the
search path (BR-005).

### BR-010: Cmd 07 opens the chosen class in the class-change helper

Once the entered class passes existence, licensee-access and status checks,
Cmd 07 (Accept) hands the user's internal number and the class number to
the class-change helper, which presents the class itself for maintenance.
What the helper allows to be changed and which files it writes is Unable to
determine from source code (SFC748 not staged). When the helper returns,
the entry screen re-appears.

Source: SFC739.RPG line 177 (without Cmd 07 the verified entry just
re-displays) and lines 178-184 -- GETREC: CALL 'SFC748' with the internal
number and the class number, then return to the entry screen.

### BR-011: Pressing Enter only verifies

With a class number typed but no function key, the entry program runs the
same verifications (exists, licensee access, not voiding, active) and then
redraws the screen. The class is only opened in the change helper through
Cmd 07 (BR-010).

Source: SFC739.RPG lines 151-177 -- the verification block runs for every
key that is not Cmd 01, Cmd 02 or Cmd 09; line 177 sends a screen redraw
whenever Cmd 07 was not pressed.

### BR-012: Cmd 09 adds a new licensee class through the add-class helper

Cmd 09 (AddRec) invokes the add-class helper, passing the user's internal
number and receiving the class number involved. The add screen itself, the
fields captured and the files written are Unable to determine from source
code (SFC738 not staged).

Source: SFC739.RPG lines 144-149 -- Cmd 09 (indicator KI) block: CALL
'SFC738' with the internal number and the class number (8-digit); the
loop-exit mechanism for this block is not visible in SFC739 itself
(see Known Gaps).

### BR-013: Voiding a class is no longer offered from this screen

The module once offered a Cmd 08 "Void Class + All detail" that checked the
class existed, was active and had no processed detail records, then called
a void helper (SFC750). The entire Cmd 08 block is commented out in the
source and cannot be triggered; its three messages remain in the message
table but are never shown. No class deletion or void path exists in the
active code of this module.

Source: SFC739.RPG lines 96-140 (whole block carries the column-7 comment
marker, including the call to 'SFC750' at lines 136-138); messages 02-04 at
table lines 194-196 are referenced only from that commented block.

### BR-014: Cmd 01 leaves the module at any time

Cmd 01 (Return) from the entry screen ends the entry program and, with it,
the controller. Nothing is written, so there is nothing to undo.

Source: SFC739.RPG line 68 (Cmd 01, indicator KA, branches to the end of
the program at lines 186-187); SFC739CL.CLP has no further steps after the
program call.

### BR-015: The screen shows the shared control lines, the date and the time

At start the module reads the shared menu control record; its two control
lines fill the screen's header line and description line. The screen also
shows the current date (day/month/year, century included) and the current
time.

Source: SFC739.RPG line 45 (chain of MENUCTL record 1 -- the same-named
control fields flow to the display file), lines 49-52 (date-with-century
utility and clock read); SFC739FM.DSPF lines 20-41 (control lines on rows 1 and
21, the 'Date:' label with the day/month/year display mask at row 1 columns
65-78, and the 'Time:' label with its display area at row 2 columns 65-75).

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Licensee Class Maintenance" from the menu; the
   controller SFC739CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SFC739'). If the check does not return OK, the run ends
   silently; otherwise the user's internal number is passed to the entry
   program.
3. The entry screen appears: class number field (blank), program reference,
   module/screen control lines, date and time.
4. The user either:
   - presses Cmd 01 (Return) to leave;
   - presses Cmd 02 (SrchClass): the class search helper opens; the user
     marks a class and confirms it. Only a class that exists, belongs to a
     licensee the user is authorised for, and is active leads on; anything
     else repeats the search (a failed licensee check bounces to the entry
     screen with the access error);
   - presses Cmd 09 (AddRec): the add-class helper opens (its internals are
     not staged);
   - or types a class number and presses Enter and/or Cmd 07 (Accept): the
     class is verified (exists, licensee access, not voiding, active);
     errors appear on the red line with the field highlighted; on a clean
     verification Cmd 07 opens the class in the class-change helper.
5. When a helper returns, the entry screen re-appears for the next action.
6. This module itself never writes a file; all class adds and changes are
   made inside the helpers.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Licensee Class Maintenance"] --> B["Controller SFC739CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SFC739"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown"]
    D -- "yes" --> F["Entry screen: class number entry, control lines, date and time"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: nothing was written"]
    G -- "no" --> K{"Cmd 02 SearchClass pressed"}
    K -- "yes" --> L["Class search helper opens over the licensee class master"]
    L --> M{"Selected class exists and user is linked to its licensee"}
    M -- "access refused" --> N["Access error on red line, field highlighted, back to entry screen"]
    N --> F
    M -- "yes" --> P{"Class status is ACTIVE"}
    P -- "no" --> L
    P -- "yes" --> Q["Class-change helper opens for the selected class"]
    Q --> F
    K -- "no" --> R{"Cmd 09 AddRec pressed"}
    R -- "yes" --> S["Add-class helper opens, class number returned -- internals not staged"]
    S --> F
    R -- "no" --> T["Entered class number verified: exists, licensee access, not voiding, active"]
    T --> U{"Verification failed"}
    U -- "yes" --> V["Error on red line, class number highlighted, screen redrawn"]
    V --> F
    U -- "no" --> W{"Cmd 07 Accept pressed"}
    W -- "no" --> F
    W -- "yes" --> Q
```

## 6. Validation Rules

All validations of the typed class number run inside the entry program; any
failure loads the message onto the screen error line (red, row 20),
highlights the class number field, and redraws the screen.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Class number must name an existing licensee class | Class Number (typed path) | "Class not exits, please check !"; class number highlighted |
| V2 | User must be linked to the licensee that owns the class | Internal user number + class licensee (both typed and search paths) | "You are not authorised to access this class.Pls check."; class number highlighted; search path returns to the entry screen |
| V3 | Class must not be voiding | Class status 'V' | "Class record BEING VOIDED......."; class number highlighted |
| V4 | Class must be active | Class status not 'A' | Typed path: "Class record not in ACTIVE status."; search path: no message, the search screen simply re-opens |
| V5 | Maintenance handoff requires Cmd 07 | Verification result + Cmd 07 | Without Cmd 07 the verified class is not opened; the screen redraws (no message) |

Search-path note: the search loop repeats until a class that exists, is
authorised and is active comes back from the helper; only a licensee-access
refusal leaves the loop, and it lands back on the entry screen.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| User (resolved by SGM580; no file in this module) | The signed-in user, resolved at entry into an internal user number, a user level and a school number | gate at entry; the internal number drives every licensee-access check |
| Licensee Class Master (SFRCLS) | One record per licensee/satellite class: class number, owning licensee, status, and the class details maintained by the helpers | read here to verify and open a class; written by the helpers (not staged) -- Unable to determine from source code |
| Licensee User Access List (SFRUAL) | Which internal user numbers are entitled to which licensee's classes | read for every class access; no maintenance screen exists in this module |
| Menu Control (MENUCTL) | Shared control record (key 1) holding the module and screen description lines | read once at start |
| Class Detail (logical file referenced only from the commented-out void block) | Per-date class detail records the retired void check scanned for processed entries | no longer read by active code |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SFC739CL | Access check (user group 'SCH', minimum level 1, program 'SFC739') | Available (staged, _SUBPROGRAMS) |
| SFC739 | SFC739CL | The entry program (this module) | Available (SCSRC) -- staged with this module |
| SFC746 | SFC739 (Cmd 02) | Licensee class search helper; returns the class marked for selection | Available (staged in the SFC746CL_LicenseeSatellite_Class_Info_Enq module folder) |
| SFC738 | SFC739 (Cmd 09) | Add-class helper | Not found |
| SFC748 | SFC739 (Cmd 07) | Class-change helper | Not found |
| SFC750 | (commented-out Cmd 08 only) | Void helper of the retired void function | Not found |
| SFC749 | (commented-out call only) | Earlier search helper replaced by SFC746 | Not found |
| DAT508 | SFC739 | Current date with century (day/month/year) for the screen | Available (CTLSRC; staged with real content) |
| DAT507 | SFC739 | Date format conversion (day-month-year to year-month-day) | Available (CTLSRC; staged with real content) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC739FM | SFC739 | The entry screen (single display record) | Available (SCSRC) -- staged with this module |
| MENUCTL | SFC739 | Shared control record read once at start; its two control lines fill the screen header and description lines | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| SFRCLS | SFC739 (read), SFC746 (read) | Licensee Class Master | Not found (file definition not staged; the file is used by many staged SFC-family programs) |
| SFRUAL | SFC739 | Licensee User Access List for the licensee-access check | Not found (file definition not staged; used by many staged SFC-family programs) |
| Commented-out file references (shown as "*FRDTLL1" and "*FCMST" in the source; the leading character of the original file names was replaced by the comment marker) | none -- both file specifications are commented out | Former class-detail and company-master reads | Not found |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SFC739' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Read/open a class | The user's internal number must be listed in the Licensee User Access List for the licensee owning the class | Enforced on both the search path and the typed path; refusal shows the access message (BR-006) |
| Add a class (Cmd 09) | Entry-level school-user check only in the staged source | Any further restriction inside the add helper is Unable to determine from source code (SFC738 not staged) |
| Change a class (Cmd 07) | Entry check + licensee-access check + class status checks | What the change helper itself permits or further restricts is Unable to determine from source code (SFC748 not staged) |

The controller passes program name 'SFC739' -- its own program's name -- to
the access check; there is no program-name variation in this CLP (contrast
the known family quirks elsewhere in the batch). The CLP is the same
standard template also used by sibling controller SFC/SST programs (for
example SST741CL of S669), differing only in the program-name value and the
business call target.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
brackets). Messages 02, 03 and 04 belong to the retired void function and
are no longer reachable; the table still carries them:

| # | Message (verbatim) | When Shown | Status |
|---|---|---|---|
| 01 | Class not exits, please check ! | Typed class number not found in the licensee class master | Active |
| 02 | Please specify CLASS# to Void ! | (void function retired) | Dormant -- referenced only from commented-out code |
| 03 | Class not in 'ACTIVE' status, not allowed to VOID ! | (void function retired) | Dormant -- referenced only from commented-out code |
| 04 | Class record had PROCESSED, not allowed to VOID ! | (void function retired) | Dormant -- referenced only from commented-out code |
| 05 | Class record BEING VOIDED....... | Selected class status is 'V' | Active |
| 06 | You are not authorised to access this class.Pls check. | User is not linked to the class's licensee in the access list | Active |
| 07 | Class record not in ACTIVE status. | Typed-path class status is neither 'V' nor 'A' | Active |

The message area is the red line at row 20; on every error the class number
field is shown highlighted/protected until the next entry.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Add helper not staged | SFC738 is not in staging: which fields a new licensee class needs, which files the add writes, and what further validation it applies cannot be documented. | BR-012; US-006 |
| Change helper not staged | SFC748 is not in staging: what may be changed on an open class, and which files it writes, cannot be documented. | BR-010; US-005 |
| Cmd 09 loop exit not visible | The Cmd 09 block calls the add helper inside a loop with no visible exit in this program; how control comes back to the entry screen after an add session depends on internals of the unstaged helper: Unable to determine from source code. | BR-012; US-006 |
| Void function silently retired | Cmd 08 and its void helper call are fully commented out; three message-table entries remain. A modern replacement should decide explicitly whether licensee classes still need a void-with-detail capability. | BR-013; US-007 |
| File definitions not staged | Neither the Licensee Class Master (SFRCLS) nor the Licensee User Access List (SFRUAL) definitions are staged; field lists for the ERD come from usage across staged programs only. | BR-006, BR-007 to BR-009 |
| Search cannot be refused outright | The search loop re-opens until a valid, authorised, active class comes back or the licensee check refuses; a "cancel back to the entry screen" path from the search helper is not visible (the helper's exit key returns a class number of 0, which re-triggers the search). | BR-004, BR-005; US-002 |
| Course display field never filled | The entry screen shows a course-code display area beside the class number, but the staged entry program never populates it: it always displays blank. | US-003 |
| Access list maintenance lives elsewhere | There is no screen in this module to maintain who may access which licensee; entitlement changes must be made wherever the Licensee User Access List is maintained (not found in this module's scope). | BR-006; US-004 |

## 12. Considerations for Modernisation

1. **Stage or rebuild SFC738 and SFC748** (add and change helpers). They
   hold the actual class maintenance rules; without them the module's
   update behaviour cannot be specified.
2. **Decide the fate of voiding.** The Cmd 08 "Void Class + All detail"
   function (and its SFC750 helper) was removed by commenting out. Either
   restore an explicitly documented void/cancel workflow or delete the dead
   block and its three dormant messages.
3. **Model the licensee-access rule natively.** The per-licensee gate (user
   number plus class licensee against the Licensee User Access List) is the
   module's core security rule; it maps directly to a role/scope check in a
   modern authorisation framework. Publish an admin path for maintaining
   that list.
4. **Make the search a proper cancellable lookup.** In a modern UI the
   class picker should allow return without selection; today the caller
   re-opens the picker until a usable class is returned.
5. **Replace the shared utilities** (SGM580 gate, DAT508, DAT507, MENUCTL
   header lines) with platform-native identity, date and screen-label
   facilities.
6. **Remove dead artefacts:** the two commented-out file references, the
   unused course display area, the unprocessed roll-up key definition, and
   the never-used work fields (date/time work areas, job/user system
   fields) all date from earlier designs.
