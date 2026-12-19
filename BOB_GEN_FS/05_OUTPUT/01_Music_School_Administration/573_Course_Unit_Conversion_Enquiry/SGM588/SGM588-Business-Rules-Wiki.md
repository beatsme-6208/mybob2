# Course Unit Conversion Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Course
Unit Conversion Enquiry module (S573, controller SGM588CL, program SGM588) in plain
business language. It is intended for business stakeholders, system analysts, testers,
and anyone planning migration or modernisation work.

All rules are traced directly to the staged source code
(`01_SOURCE_FILE\SGM588CL_Course_Unit_Conversion_Enquiry\`: SGM588CL.CLP, SGM588.RPG,
SGM588FM.DSPF). Statements marked "Unable to determine from source code" indicate areas
where the source does not provide sufficient evidence to make a definitive claim.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The Course Unit Conversion Enquiry module (menu name "Course Unit Conversion Enquiry",
S No S573) lists the course unit conversion records: for each course unit that has been
converted (replaced/successor) to another unit, one line shows the original unit and
the unit it converts to, with both units' short names and descriptions.

| Property | Value |
|---|---|
| Module Name | Course Unit Conversion Enquiry (S573) |
| Controller | SGM588CL (CLP, calls SGM580 school-user authority check) |
| Primary Program | SGM588 (OPM RPG, 238 lines) |
| Screen File | SGM588FM (3 record formats: list controller, subfile, command line) |
| Business Area | Music School Administration -- Course Master Data |
| Created | 12/12/2000 (Janice Tay); 05/06/21 enquiry CL added |

The module has two modes selected by a third call parameter: enquiry mode (flag 'I',
the menu path) allows the user to mark one line with X and have both unit numbers
returned; a second mode (any other flag, used by a maintenance caller) displays the list
read-only with selection disabled. The staged caller SGM588CL always uses enquiry mode.

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu. The exact menu option
number is not confirmed from the staged source.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Course Unit Conversion Enquiry |
| 3 | Select the option; SGM588CL runs the school-user authority check (SGM580) |
| 4 | If authorised, SGM588 starts in enquiry mode and displays the conversion list from the first unit |
| 5 | The user may mark one line with X to return the unit pair, or press Cmd 01 to end |

Note: unlike the sibling course lookup modules in this batch, SGM588CL does perform the
standard SGM580 school-user authority check (see BR-001).

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SGM588-User-Stories.md.

- **US-001:** Launch the enquiry and pass the authority check
- **US-002:** View the course unit conversion list
- **US-003:** Select a conversion line and have both unit numbers returned

---

## 4. Business Rules

### BR-001: Standard School-User Authority Gate In The Controller

**Rule:** The controller first retrieves the current user profile (RTVUSRPRF), then
calls the shared authority program SGM580 with the caller type 'SCH', the user profile,
minimum level 1, the program name 'SGM588', and receives a cancel code. If the cancel
code is anything other than 'OK', the controller ends immediately and the enquiry never
runs. This is the standard School User authority pattern used across the SCH program
family.

Source: SGM588CL.CLP lines 22-25 (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR &MINLVL=1
&INNBR=0 &USRLVL 'SGM588' &CANCOD &STRNUM &SPELVL); GOTO END when &CANCOD not 'OK').

---

### BR-002: Two Modes Are Selected By A Call-Parameter Flag

**Rule:** The program receives a one-character mode flag as its third parameter. The
value 'I' (used by the menu controller) puts the module in enquiry mode, where the
select column is active and a line can be marked with X. Any other value (the
"maintenance caller" mode, per the source comment "If called by mtd program") displays
the list read-only: the select column is dimmed/disabled and the "Select with an X"
hint is hidden. No staged caller other than SGM588CL exists, so the read-only mode's
live caller is Unable to determine from source code.

Source: SGM588.RPG lines 70-74 (flag 'I' clears indicator 60, any other value sets it);
SGM588FM.DSPF SCRN2 lines 15-18 and SCRN3 line 93 (select field and hint keyed to the
same indicator); SGM588CL.CLP line 3 (FLAG value 'I').

---

### BR-003: The List Is Pre-Positioned By A Passed-In Unit

**Rule:** If the caller passes a non-zero course unit number (the menu controller
passes 0), the program looks that unit up in the course unit file and displays its
short name and description in the "Start at Course Unit" header, and positions the list
at that unit. With the menu's zero value the list starts at the first unit. The list
is positioned by the unit's short name through the unit short-name view.

Source: SGM588.RPG lines 34-38 (if unit number parameter not zero: CHAIN SGMCCU,
display short name and description); NEWOPT lines 139-150 (header chain and SETLL
SGMCCUL1 on the unit short name; the pre-05061 positioning key is shown in the change
history on lines 148-150).

---

### BR-004: The List Shows Conversion Records Only

**Rule:** The list is built by scanning the course unit file from the start position;
for each unit, the program positions the conversion file on that unit and, for each
conversion record found, writes one subfile line. A unit with no conversion records
contributes no line. Each line shows the original unit (number, short name,
description) and the conversion target (number, short name, description); both short
names and descriptions are looked up from the course unit file for each side.

Source: SGM588.RPG LDSFLE lines 167-182 (scan SGMCCUL1; per unit SETLL SGMCCV and
READE each conversion record into WRTDTL) and WRTDTL lines 217-237 (chain SGMCCU for
the original unit and again for the converted unit number).

---

### BR-005: Selecting A Line Returns Both Unit Numbers To The Caller

**Rule:** In enquiry mode only, marking a line with X and pressing Enter returns two
values to the caller: the original course unit number and the conversion target unit
number, and the program ends. Any other mark on a line is simply cleared. In read-only
mode the select column is not editable, so no selection is possible.

Source: SGM588.RPG lines 107-119 (read subfile; if select = 'X' copy both unit numbers
into the output parameters and GOTO END, otherwise clear the mark); SGM588CL.CLP line
31 (CALL SGM588 PARM(&OGUNUM &NGUNUM &FLAG) -- the two numbers return into the
controller's &OGUNUM / &NGUNUM).

---

### BR-006: No Re-Search And No Paging In The Current Source

**Rule:** The subfile physically holds 15 lines (page size 14), and the load routine
copies all matching conversion records into the subfile in one pass. The user actions
that would re-search (Change key 02) or page forward (Roll key 03) are present in the
source but commented out, so the current behaviour shows a single (possibly
truncated-at-15-lines) list with no way to continue it on screen.

Source: SGM588FM.DSPF lines 30-31 (SFLSIZ 15, SFLPAG 14); SGM588.RPG lines 47-49 (page
counter initialised to 14); commented blocks at lines 90-93 (key 02) and 96-99 (key 03).

---

### BR-007: Screen Date Via DATE10, Plus A Converted Date That Is Not Displayed

**Rule:** The header date is the system date from the shared DATE10 utility (DDMMYYYY
per the source comment). The program additionally converts that date to a numeric
year-month-day value via DAT507, but the converted value is never written to any screen
field in the staged source.

Source: SGM588.RPG lines 58-67 (CALL DATE10 into SCDATE; CALL DAT507 DMY to YMD into a
numeric field that is not referenced again); SGM588FM.DSPF line 49 (SCDATE display).

---

### BR-008: The Menu Title Is Read From The Menu Control File

**Rule:** At start-up the program opens, chains, and closes the shared menu control file
MENUCTL; the stored menu title is displayed in the top line of the screen.

Source: SGM588.RPG lines 53-55 (OPEN/CHAIN/CLOSE MENUCTL); SGM588FM.DSPF line 44
(CTLCTR REFFLD from MENUCTL).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Course Unit Conversion Enquiry] --> B[SGM588CL runs SGM580 school-user check with program name SGM588]
    B --> C{Cancel code OK}
    C -->|no| D[Controller ends - enquiry never runs]
    C -->|yes| E[SGM588 starts in enquiry mode, flag I]
    E --> F[If a unit number was passed in, show it in the header and position the list there]
    F --> G[Scan course units from that position]
    G --> H{Unit has conversion records}
    H -->|yes| I[Write one line per conversion: original unit plus converted unit details]
    H -->|no| J[No line for this unit]
    I --> G
    J --> G
    G --> K[Display the conversion list]
    K --> L{User action}
    L -->|Cmd 01| M[End - nothing returned]
    L -->|Enter with X on one line| N[Return the original unit number and the converted unit number to the caller]
    N --> O[Program ends]
    L -->|Other marks| P[Mark cleared, list redisplayed]
```

---

## 6. Validation Rules

No field validation logic exists in the staged source. The only input field on the
screen (the start-at header area) is display-only in the current behaviour because the
Change key handler is commented out. The select column accepts X in enquiry mode;
invalid marks are cleared by the program.

---

## 7. Data Entities

Business names with the physical file name in parentheses.

### Course Unit Master (SGMCCU)

Course unit records. Fields used: unit number, unit short name, unit description.
Chained to fill both sides of each conversion line and the header. Also read
sequentially (through its view) to drive the list. File definition not staged.

### Course Unit Short-Name View (SGMCCUL1)

Logical view of the course unit file keyed by unit short name (the SGM588 file spec
declares a renamed copy of the SGMCCU record over it). Used to position and scan the
list. Definition not staged.

### Course Unit Conversion (SGMCCV)

Conversion records, keyed by the original unit number. Fields used: original unit
number and conversion target unit number. The heart of this module -- one subfile line
per record. File definition not staged; any additional fields on the record are Unable
to determine from source code.

### Menu Control (MENUCTL)

Shared menu/session control record; only the menu title is used.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School-user authority check in the controller | Available (staged in _SUBPROGRAMS; CTLSRC family) |
| SGM588 | The enquiry program itself (called by SGM588CL) | Available (staged, this module) |
| DATE10 | Screen date with century | Available (CTLSRC) |
| DAT507 | Convert the screen date to a numeric year-month-day (result not displayed) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMCCU | CHAIN (header, both sides of each line); READ via view | Course unit master |
| SGMCCUL1 | SETLL + sequential READ | Unit short-name view driving the list |
| SGMCCV | SETLL + READE per unit | The conversion records (one line each) |
| MENUCTL | Open / Chain / Close | Menu title only |
| SGM588FM | Workstation display file | The list screen |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 school-user check: caller type 'SCH', current user profile, minimum level 1, program name 'SGM588' |
| Access level | Minimum level 1 (per the controller's &MINLVL); the effective user level is returned into &USRLVL by SGM580 |
| Reject behaviour | Any cancel code other than 'OK' ends the controller before the program runs |
| Residual control | IBM i object authority on SGM588CL / SGM588 |
| Write authority | None -- the module is read-only (no file updates in the staged source) |

---

## 10. Error Messages

No user-defined messages are declared in the staged source. CHAIN/SETLL misses are
handled by branching (a header lookup miss leaves the header blank; a unit with no
conversion records contributes no line). The authority failure path ends the controller
silently at the program level (any user-facing rejection message is produced by SGM580
itself; SGM580's message behaviour is documented in its own module). IBM i system
messages surface directly to the user.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Read-only mode caller unknown | The non-'I' flag mode (read-only display) has no staged caller; which maintenance program uses it, if any, is Unable to determine from source code. | BR-002 |
| No paging / re-search | Change and Roll handlers are commented out; a list longer than 15 lines cannot be viewed completely on screen. The command line still says "Roll Keys to Page". | BR-006 |
| Truncation without warning | Because all matching records are copied in one pass into a 15-line subfile, an overflow is silently truncated with no indicator. | BR-006 |
| File definitions not staged | SGMCCU, SGMCCUL1, SGMCCV, MENUCTL DDS are not in staging; SGMCCV may carry fields beyond the two used here -- Unable to determine from source code. | BR-003, BR-004 |
| Computed-but-unused date | The DAT507-converted date value is computed but never displayed or used; dead code in the current source. | BR-007 |
| Header label mismatch | The description field on the screen carries the DDS text "COMPANY NAME" (an apparent leftover label); the program uses it to display the start-at unit description. | BR-003 |

---

## 12. Considerations for Modernisation

1. **Restore paging or replace with a scrollable list.** The roll-up / change handlers
   exist in source but are disabled; re-enable them (or redesign) so conversion lists
   longer than 15 lines are fully viewable.
2. **Identify the read-only mode's caller.** Confirm whether any live maintenance
   program calls SGM588 with a non-'I' flag before dropping the mode.
3. **Recover the file definitions** (SGMCCV especially) into the migration baseline so
   the full conversion record structure is known.
4. **Remove the dead date conversion** or surface the converted date if it was intended
   for a later release.
5. **Fix the "COMPANY NAME" DDS label** on the start-at description field.

---

*End of SGM588 Business Rules Wiki (Business View v2.0)*
*Business rules traced to local staged source: SGM588CL.CLP, SGM588.RPG, SGM588FM.DSPF (01_SOURCE_FILE\SGM588CL_Course_Unit_Conversion_Enquiry\).*
*Document standard: Business View v2 | December 2026*
