# Age Group Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Age
Group Enquiry module (S575, controller SGM583CL, program SGM583) in plain business
language. It is intended for business stakeholders, system analysts, testers, and
anyone planning migration or modernisation work.

All rules are traced directly to the staged source code
(`01_SOURCE_FILE\SGM583CL_Age_Group_Enquiry\`: SGM583CL.CLP, SGM583.RPG,
SGM583FM.DSPF). Statements marked "Unable to determine from source code" indicate
areas where the source does not provide sufficient evidence to make a definitive
claim.

**Important behavioural note:** the 2012 change that added the menu (CLP) call --
"Add call by CLP, only enquiry" -- is only partially present in the staged source.
The two lines that were supposed to block selection when the module is called from the
menu (the "if the code parameter is the 999 sentinel" test and the indicator switch
that it drives) are marked disabled, while the rest of the change (the copy of the
passed value into the start-code field, the selection condition, and the line update)
remains active. The practical consequence, under a strict reading of the staged
source, is documented in BR-002 and BR-003; the live compiled behaviour is Unable to
determine from source code.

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

The Age Group Enquiry module (menu name "Age Group Enquiry", S No S575) lists the age
group master records. Each age group carries a 3-position code, a description, a short
name, and a minimum and maximum age. The list starts at a user-enterable age group
code, pages in sets of 15 lines, and (by design for maintenance-program callers)
returns the code of a line the user marks with X.

| Property | Value |
|---|---|
| Module Name | Age Group Enquiry (S575) |
| Controller | SGM583CL (CLP, no authorisation call) |
| Primary Program | SGM583 (OPM RPG, 144 lines) |
| Screen File | SGM583FM (3 record formats: list controller, subfile, command line) |
| Business Area | Music School Administration -- Age Group Master Data |
| Created | 24/10/2000 (Tee Chong Hong); menu call added 12/06/12 (TAYLH) |

The menu controller calls the program with the sentinel code 999. The 12/06/12 change
was documented as "Add call by CLP, only enquiry" -- i.e., the menu path should browse
without allowing a selection to be returned.

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu. The exact menu
option number is not confirmed from the staged source.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Age Group Enquiry |
| 3 | Select the option; SGM583CL calls SGM583 with the sentinel code 999 |
| 4 | The screen is displayed; the passed sentinel positions the list past the last age group code, so the initial page comes up empty; typing a real age group code and pressing Change loads the list from that code |
| 5 | The user pages with the Roll key, re-searches with Change, and ends with Cmd 01 |

Note: SGM583CL performs NO School User (SGM580) check and no other authorisation of
its own (see BR-001). Unlike the sibling enquiry modules in this batch, the re-search
(Change) and paging (Roll) handlers are ACTIVE in this module (see BR-005).

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SGM583-User-Stories.md.

- **US-001:** Launch the Age Group Enquiry from the menu
- **US-002:** Browse age group records, page, and re-search
- **US-003:** Select an age group and have its code returned (caller contract)

---

## 4. Business Rules

### BR-001: No Controller-Level Authorisation Check

**Rule:** The controller SGM583CL declares a single numeric variable (3 positions,
fixed value 999) and immediately calls SGM583 passing it. It contains no SGM580 School
User check, no user-profile retrieval, and no access-level logic. The controller also
carries no program-name header comment at all. Access control therefore relies
entirely on the calling menu and on IBM i object authority.

Source: SGM583CL.CLP lines 1-9 (entire program: PGM, DCL &INCDE DEC(3) VALUE(999),
CALL PGM(SGM583) PARM(&INCDE), ENDPGM).

---

### BR-002: Two Call Modes By A Code Sentinel; The Selection Block Is Inactive In The Staged Source

**Rule:** The single parameter selects the caller: the sentinel 999 (always what the
menu controller passes) marks the menu enquiry call, and any other value is an age
group start code passed by a maintenance-program caller. The 12/06/12 design blocks
selection for the menu call: a test "if the parameter is 999" switches on an internal
selection-block indicator, and the selection acceptance condition then requires that
indicator to be off. In the staged source, however, the "if 999" test and the
indicator switch it drives are marked disabled, while the selection condition (which
still checks the indicator) remains active. Since the indicator is only ever cleared,
a strict reading of the staged source means the selection condition is always
satisfied and an X mark returns a code even from the menu path -- contrary to the
documented "only enquiry" intent. Whether the live compiled program enforces the
enquiry-only restriction is Unable to determine from source code.

Source: SGM583.RPG lines 27-32 (clear the indicator -- active; the "if 999" test and
the indicator switch -- disabled; the else-copy and end-if -- active); line 83 (the
selection condition still requires the indicator to be off); SGM583CL.CLP line 4
(sentinel 999).

---

### BR-003: The Passed Value Always Becomes The List Start Code

**Rule:** The value passed by the caller is copied into the "Start at Age Group Code"
field and the age group file is positioned on it. Because the "if 999" branch is
disabled in the staged source, this copy runs for every caller, including the menu:
the sentinel 999 is used as a start code, and -- since no age group code reaches 999 --
the positioning misses silently (no error indicator is specified) and the file is left
at the end, so the initial page comes up empty. The user can then type a real age
group code and press Change to load the list from there. In the designed (pre-disabled)
behaviour the sentinel branch would have left the start code at its initial value, so
the menu list would start at the first age group.

Source: SGM583.RPG line 31 (the copy -- active, in the else branch), line 109
(SETLL on the start code, no error indicator), NEWOPT lines 105-117;
SGM583FM.DSPF line 68 (the start-code input field).

---

### BR-004: The List Page Holds 15 Age Group Lines

**Rule:** Each page load writes up to 15 age group records to the subfile; the display
subfile physically accommodates 16 lines with a page size of 15. Each line shows the
age group code (3 positions, zero-filled), the description (40 characters), the short
name (8 characters), the minimum age (2 decimal places) and the maximum age (2 decimal
places). The select column carries the display file's field-error check
(CHECK(ER)); the program logic acts only on the X mark.

Source: SGM583.RPG line 35 (page size = 15), LDSFLE lines 121-143; SGM583FM.DSPF
lines 14-21 (the line fields, CHECK(ER) on the select column) and lines 26-27
(SFLSIZ 16, SFLPAG 15).

---

### BR-005: Re-Search (Change) And Paging (Roll) Are Active

**Rule:** Unlike the sibling course/subject enquiry modules in this batch, this module
keeps its interactive handlers enabled: pressing Change (02) after typing a start code
re-positions the age group file on the typed code and reloads the first page; pressing
the Roll key (03) loads the next 15 lines in sequence. The Roll key is deactivated by
the display file when the end of the age group file has been reached. The subfile area
itself is displayed only when at least one line has been loaded (the display file
gates the subfile display on the line-loaded indicator), so an empty list shows no
subfile area at all. When the subfile is empty, Enter simply re-displays the screen.

Source: SGM583.RPG lines 57-60 (Change handler -- active), lines 65-68 (Roll handler
-- active), line 73 (empty subfile re-display), line 132 (the line-loaded indicator
is set on the first line written); SGM583FM.DSPF line 29 (Roll key gated on the
end-of-file indicator) and line 34 (subfile display gated on the line-loaded
indicator).

---

### BR-006: Selecting A Line Returns The Age Group Code To The Caller

**Rule:** In the design, a maintenance-program caller lists from a given code, the
user marks one line with X and presses Enter, and the program copies that line's age
group code into the return parameter and ends immediately, so the caller receives the
selected code. Any other character on a line is (in the design) cleared and the line
re-written. In the staged source the clear of the non-X mark is marked disabled while
the line re-write remains active, so a non-X mark would persist on the line across
re-reads (a quirk to note at migration). Per BR-002, whether a menu (sentinel) call
can actually trigger the selection is Unable to determine from source code.

Source: SGM583.RPG lines 82-89 (X test and indicator condition -- active; copy the
code and end -- active; clear the mark -- disabled; update the line -- active),
line 25 (the return parameter).

---

### BR-007: Screen Date Comes From The Shared DATE10 Utility

**Rule:** The date shown in the screen header is the system date with century, fetched
from the shared utility program DATE10 at start-up.

Source: SGM583.RPG lines 42-43 (CALL DATE10, parameter SCDATE); SGM583FM.DSPF line 61
(SCDATE output field).

---

### BR-008: The Menu Title Is Read From The Menu Control File

**Rule:** At start-up the program opens, chains (error 99 not acted on), and closes
the shared menu control file MENUCTL; the stored menu title is displayed in the top
line and the shared screen control line is shown on the command line.

Source: SGM583.RPG lines 37-39; SGM583FM.DSPF lines 40 and 74 (CTLCTR / CTLSCR
REFFLD from MENUCTL).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Age Group Enquiry] --> B[SGM583CL calls SGM583 with sentinel code 999]
    B --> C[Read menu control file, fetch screen date via DATE10]
    C --> D[Copy the passed value into the start code field]
    D --> E[Position the age group file on the start code - sentinel 999 misses silently, initial page empty]
    E --> F[Load a page of up to 15 age group lines and display the screen]
    F --> G{User action}
    G -->|Cmd 01| H[End - nothing returned]
    G -->|Type a start code and press Change| I[Re-position on the typed code and reload the first page]
    I --> F
    G -->|Roll key, before end of file| J[Load the next 15 lines and redisplay]
    J --> F
    G -->|Enter with X on one line| K[Return that line's age group code to the caller and end]
    G -->|Enter with no lines or other marks| F
```

---

## 6. Validation Rules

No field validation logic exists in the staged source. The start-code field is a
3-position numeric input (the value is used as-is for positioning; a non-existent
code misses silently and leaves the file at the end). The select column carries the
display file's field-error check (CHECK(ER)); the program logic acts only on the X
mark. The age code and min/max age columns carry zero-filled or 3-format editing.

---

## 7. Data Entities

Business names with the physical file name in parentheses.

### Age Group Master (SGMAGE)

Age group records. Fields used: code (3,0, the positioning key), description (40),
short name (8), minimum age (5,2), maximum age (5,2). Positioned with SETLL on the
start code and read sequentially in pages of 15. File definition not staged.

### Menu Control (MENUCTL)

Shared menu/session control record; the menu title and the screen control line are
used. Definition not staged.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM583 | The enquiry program itself (called by SGM583CL) | Available (staged, this module) |
| DATE10 | Screen date with century | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMAGE | SETLL + sequential READ | Age group master |
| MENUCTL | Open / Chain / Close | Menu title and control line |
| SGM583FM | Workstation display file | The list screen |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | NONE. No SGM580 call, no RTVUSRPRF in SGM583CL; SGM583 performs no user check either |
| Access level | Not applicable -- no check is made |
| Residual control | The calling menu and IBM i object authority only |
| Write authority | None -- the module is read-only (no file updates anywhere in the staged source) |

---

## 10. Error Messages

No user-defined messages exist in the staged source. The MENUCTL chain error 99 is
not acted on (the title may be blank). The SETLL on the start code has no error
indicator: a non-existent code (including the 999 sentinel) misses silently and
leaves the file at the end, so the initial page is empty. The display file carries a
field-error check (CHECK(ER)) on the select column. IBM i system messages surface
directly to the user.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Partially disabled 2012 change | The "if 999" test and the selection-block indicator switch are marked disabled while the rest of the 12/06/12 change is active. Under a strict reading, a menu call can return a selected age group code (against the "only enquiry" intent), and the menu list starts empty because the sentinel is used as a start code. The live compiled behaviour is Unable to determine from source code. | BR-002, BR-003 |
| Empty initial list from the menu | Because the sentinel 999 is used as the start code, the list the user first sees is empty; a real code must be typed and Change pressed. This is a usability gap if the disabled branch would have started the list at the first record. | BR-003 |
| Non-X marks persist | The clear of an invalid select mark is disabled while the line update is active, so stray characters in the select column persist across re-reads in the staged source. | BR-006 |
| No authorisation gate | Neither the controller nor the program checks the user. | BR-001 |
| Controller has no header comment | SGM583CL carries no program-name/description header, unlike the other controllers in this batch. | BR-001 |
| Stray label in the page load | Line 127 of SGM583 defines a label ("READER") that no branch in the program ever uses -- almost certainly a typing slip for a read operation; harmless at run time, but it should be corrected or removed at migration. | BR-004, BR-005 |
| File definitions not staged | SGMAGE and MENUCTL DDS are not in staging; field meanings beyond program usage are Unable to determine from source code. | All file-dependent rules |

---

## 12. Considerations for Modernisation

1. **Complete or reverse the 12/06/12 change.** Either restore the disabled "if 999"
   branch (menu calls block selection and the sentinel no longer becomes a start code)
   or delete the vestigial indicator and condition. Verify the live behaviour first.
2. **Make the menu list start at the first age group** (or at a sensible default)
   instead of an empty page caused by the 999 sentinel start code.
3. **Restore or remove the invalid-mark clear** so the select column behaves
   consistently.
4. **Add a standard authorisation gate** (SGM580-style) in the controller if the
   module is to remain user-accessible.
5. **Recover the file definitions** (SGMAGE, MENUCTL) into the migration baseline and
   add a header comment block to the controller.

---

*End of SGM583 Business Rules Wiki (Business View v2.0)*
*Business rules traced to local staged source: SGM583CL.CLP, SGM583.RPG, SGM583FM.DSPF (01_SOURCE_FILE\SGM583CL_Age_Group_Enquiry\).*
*Document standard: Business View v2 | December 2026*
