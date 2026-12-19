# Course Code Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Course
Code Enquiry module (S571, controller SGM507CL, program SGM507) in plain business
language. It is intended for business stakeholders, system analysts, testers, and anyone
planning migration or modernisation work.

All rules are traced directly to the staged source code
(`01_SOURCE_FILE\SGM507_Course_Search\`: SGM507CL.clp, SGM507.rpg, SGM507FM.dspf).
Statements marked "Unable to determine from source code" indicate areas where the source
does not provide sufficient evidence to make a definitive claim.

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

The Course Code Enquiry module (menu name "Course Code Enquiry", S No S571) lets a user
search and browse the course master (course code) records, and optionally pick one course
whose short name and number are returned to the calling program.

| Property | Value |
|---|---|
| Module Name | Course Code Enquiry (S571) |
| Controller | SGM507CL (CLP, no authorisation call) |
| Primary Program | SGM507 (OPM RPG, 179 lines) |
| Screen File | SGM507FM (3 record formats: list controller, subfile, command line) |
| Business Area | Music School Administration -- Course Master Data |
| First written | Nov 1987 (Tee Chong Hong per header); major revision 22/01/13 (active-only filter) |

The program displays a list of course records in a 14-line subfile. The list starts at
the course short name typed in the "Start at Course Code" field, shows only ACTIVE
courses, and displays each course with its number, base information, category flags,
level, type, fee term, registration flag and royalty value. Marking a line with X and
pressing Enter returns the course short name and course number to the caller and ends
the session.

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu. The exact menu option
number is not confirmed from the staged source.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Course Code Enquiry |
| 3 | Select the option; the system runs SGM507CL, which calls SGM507 |
| 4 | The course list screen is displayed, starting at the beginning of the course master |
| 5 | The user may type a course short name to re-start the list, page with the Roll key, or select a course with X |
| 6 | Pressing the Return command (Cmd 01) ends the module and returns to the menu |

Note: SGM507CL performs NO School User (SGM580) check and no other authorisation of its
own (see BR-001).

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SGM507-User-Stories.md.

- **US-001:** Launch the Course Code Enquiry from the menu
- **US-002:** Browse course records page by page
- **US-003:** Restart the list from a given course code
- **US-004:** Select a course and have its code and number returned to the caller

---

## 4. Business Rules

### BR-001: No Controller-Level Authorisation Check

**Rule:** The controller SGM507CL declares two variables (an 8-character name and a
6-position number, both uninitialised) and immediately calls SGM507, passing them as
output parameters. It contains no SGM580 School User check, no user-profile retrieval
(RTVUSRPRF), and no access-level logic. Access control therefore relies entirely on the
calling menu and on IBM i object authority.

Source: SGM507CL.clp lines 1-11 (entire program body: two DCL statements and one CALL).

---

### BR-002: Search Starts From A User-Typed Course Short Name

**Rule:** The list is positioned with a SETLL on the course master's short-name key using
the value typed in the "Start at Course Code" field. If that short name exactly matches a
course master record, the matching course's number and description are shown in the list
header (the "Course / Course Crse" header block); otherwise the header shows blanks and
the list simply starts at or after the typed value.

Source: SGM507.rpg NEWOPT lines 116-122 (CHAIN SGMCCTL1 by short name fills description
and number; SETLL SGMCCTL1 on the same key positions the list).

---

### BR-003: Only Active Course Records Are Listed

**Rule:** While scanning the course master for list lines, every record whose course
status is not 'A' (active) is skipped and never displayed. This is the documented
22/01/13 change ("Only display active course code").

Source: SGM507.rpg LDSFLE lines 145-148 (read SGMCCTL1; if status not 'A', loop back to
the next record without writing the line).

---

### BR-004: The List Shows 14 Lines Per Page; Roll Loads the Next Page

**Rule:** Each page of the subfile holds 14 course lines (subfile size 29, page size 14
in the display definition; the program loads 14 lines per page). Pressing the Roll key
loads the next 14 lines in sequence from the course master; when the file ends, the
screen simply re-displays with no new lines.

Source: SGM507FM.dspf SCRN1 lines 36-37 (SFLSIZ 29, SFLPAG 14); SGM507.rpg line 33
(SCRNSZ = 14) and lines 63-66 (03 rollup key calls the load-one-page routine).

---

### BR-005: Selection Returns Course Short Name and Course Number To The Caller

**Rule:** The user marks exactly one line with X and presses Enter. The program then
returns that line's course short name and course number into the caller's output
variables and ends immediately. If Enter is pressed with no X marked, the program
clears nothing and re-displays the list; pressing Cmd 01 (Return/End) leaves without
returning a selection.

Source: SGM507.rpg lines 76-87 (read subfile, if SEL = 'X' copy short name and number
into the parameters and GOTO END); SGM507CL.clp line 9 (CALL SGM507 PARM(&XGCSNM
&XGCNUM)).

---

### BR-006: Base Information Is Joined From The Course Base File

**Rule:** For each listed course the program looks up the course base file by the
course's base number with all three category selectors zeroed (base number + category
+ sub-category = 0/0/0). When a base record is found its base short name is shown on
the line; when the lookup misses the base short name is displayed blank. The three
category flag columns on the line are copied straight from the course record itself.

Source: SGM507.rpg LDSFLE lines 150-165 (copy category flags; build key base number,
0, 0, 0; CHAIN SGMBSE; on miss blank the base short name).

---

### BR-007: Screen Date Comes From The Shared DATE10 Utility

**Rule:** The date shown in the screen header is the system date with century, fetched
from the shared utility program DATE10 at start-up (not from the IBM i job date
directly).

Source: SGM507.rpg lines 40-41 (CALL DATE10, parameter SCDATE); SGM507FM.dspf line 71
(SCDATE output field).

---

### BR-008: The Menu Title Is Read From The Menu Control File

**Rule:** At start-up the program opens, chains, and closes the shared menu control
file MENUCTL. The menu title stored there (field CTLCTR) is displayed in the top line
of the screen, so the header always shows the menu name of the menu that launched
the module.

Source: SGM507.rpg lines 35-37 (OPEN/CHAIN/CLOSE MENUCTL); SGM507FM.dspf line 50
(CTLCTR REFFLD from MENUCTL).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Course Code Enquiry] --> B[SGM507CL calls SGM507 with two blank output parameters]
    B --> C[Read menu control file, fetch screen date via DATE10]
    C --> D{User typed a new Start at Course Code}
    D -->|yes| E[Chain course master on short name - show header number and description if matched]
    E --> F[Position list at typed short name, load first 14 active lines]
    D -->|no| F
    F --> G[Display list screen]
    G --> H{User action}
    H -->|Cmd 01| I[End - no course returned]
    H -->|Roll key| J[Load next 14 active lines and redisplay]
    J --> G
    H -->|Enter with X marked on one line| K[Return that line's course short name and course number to caller]
    K --> L[Program ends, caller receives the values]
    H -->|Enter with no X| G
```

---

## 6. Validation Rules

No field validation logic exists in the staged source. The "Start at Course Code" field
is a free-text 8-character search key (no format check); a non-matching value simply
positions the list at or after that value. The list lines are display-only (no edit
fields on the subfile).

---

## 7. Data Entities

Business names with the physical file name in parentheses.

### Course Master (SGMCCTL1)

Course records keyed by course short name. Fields used: course short name, course
number, course description, course status (must be 'A' to be listed), base number,
three category flag values, level, course type, product type character, fee term,
registration flag, royalty value. The file definition itself is not staged; the field
list is taken from the program's usage.

### Course Base (SGMBSE)

Base records keyed by base number plus category and sub-category (all used zero here).
Field used: base short name. Lookup is per course line; a miss blanks the base short
name. File definition not staged.

### Menu Control (MENUCTL)

Shared menu/session control record. Only the menu title field is used, to print the
screen header. File definition not staged (shared utility file).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DATE10 | Return the system date with century for the screen header | Available (CTLSRC) |
| SGM507 | The enquiry program itself (called by SGM507CL) | Available (staged, this module) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMCCTL1 | Set-position (SETLL) + relative read (sequential scan for list) | Course master, active-records-only filter applied |
| SGMBSE | Chain (lookup by base number, 0, 0, 0) | Course base short name enrichment |
| MENUCTL | Open / Chain / Close | Menu title only |
| SGM507FM | Workstation display file | The list screen |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | NONE. No SGM580 call, no RTVUSRPRF in SGM507CL; SGM507 performs no user check either |
| Access level | Not applicable -- no check is made |
| Residual control | The calling menu and IBM i object authority only |
| Write authority | None -- the module is read-only (no file updates anywhere in the staged source) |

---

## 10. Error Messages

No user-defined messages (DCL MSG / DSPMSG) exist in the staged source. SETLL/CHAIN
operations are performed without error indicators in most places; a SETLL miss simply
starts the list at the first record and a CHAIN miss blanks the related header or base
name. IBM i system messages (for example a busy file) would surface directly to the
user.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No authorisation gate | Neither the controller nor the program checks the user against the School User file; any menu-reachable profile can open the module. Whether this matches the access policy used by sibling enquiry modules (which mostly call SGM580) needs confirmation. | BR-001 |
| File definitions not staged | SGMCCTL1, SGMBSE and MENUCTL DDS are not in staging; field meanings beyond the program usage are Unable to determine from source code. | BR-002, BR-006 |
| No error handling on positioning | A SETLL miss is silent; a user typing a short name beyond the last record gets a list that starts at the end of file (possibly empty), with no message. | BR-002, BR-004 |
| Selection clears nothing | If Enter is pressed with X marked on a line that no longer exists in the file (record added after paging), the stale line values are still returned; there is no re-verification. | BR-005 |
| Menu placement unknown | The exact menu option number for S571 is not in the staged source. | -- |

---

## 12. Considerations for Modernisation

1. **Add a standard authorisation gate** (SGM580-style School User check) in the
   controller, consistent with sibling enquiry modules.
2. **Recover the file definitions** (SGMCCTL1, SGMBSE) into the migration baseline so
   the active-status filter and the base join can be re-implemented precisely.
3. **Replace the 1987-era GOTO-based screen loop** with a standard paginated lookup
   service; the current code keeps all 14 lines in a KEEP subfile and re-reads it on
   every Enter.
4. **Add friendly "no records from here" feedback** when the search key misses the
   end of the file.
5. **Document the caller contract**: SGM507CL's two output variables are currently
   uninitialised, so the module can also act as a pure browse when the caller ignores
   the returned values.

---

*End of SGM507 Business Rules Wiki (Business View v2.0)*
*Business rules traced to local staged source: SGM507CL.clp, SGM507.rpg, SGM507FM.dspf (01_SOURCE_FILE\SGM507_Course_Search\).*
*Document standard: Business View v2 | December 2026*
