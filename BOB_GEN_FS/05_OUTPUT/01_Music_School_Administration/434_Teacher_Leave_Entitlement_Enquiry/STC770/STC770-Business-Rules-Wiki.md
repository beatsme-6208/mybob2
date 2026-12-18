# Teacher Leave Entitlement Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teacher
Leave Entitlement Enquiry module (STC770CL/STC770) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine
from source code" indicate areas where the source does not provide sufficient evidence
to make a definitive claim.

**Staged source references:** STC770CL.CLP, STC770.RPG, STC770FM.DSPF (record formats
SCRN1, SCRN2, SCRN3, SCRN4) -- confirmed from local read of
01_SOURCE_FILE\STC770_Teacher_Leave_Entitlement_Enquiry\. Callee sources STC501,
SCHUSR.pf, STCMST.pf, STCLVT.pf confirmed from the local staged sources.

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

The Teacher Leave Entitlement Enquiry module is a read-only enquiry that lists teachers'
leave entitlement records. From the menu it opens with no teacher specified and the
leave type preset to "MC" (a leave type code; its description is Unable to determine
from source code), listing every MC entitlement record for every teacher. The user can
narrow the list with a "From Entitlement Start Yr/Mth" (the list shows entitlements
whose start year/month is on or after the entered value, continuing into later
year/months), a leave type (exact match), or a teacher found through the Cmd02 common
teacher search. Each row shows the teacher
number and name, the leave type and its unit of measure (day/hour), the combined
"Adjust" figure (carried forward + adjustment + pre-allocated), the entitlement, the
utilised amount, the pending amount, and a "Bal" figure that displays the negative of
the pending amount. Pressing "I" on a row opens a detail screen with the full
entitlement record, including the entitlement period (from year/month to year/month),
the balance, the "balance allowed to apply" (balance + pre-allocated -- pending), the
created and updated audit with the users' names, and the teacher's joined and quit
dates. The module is also called by other programs with a specific teacher number, in
which case the user may mark a row with "X" to select it; the selected row's teacher
number, entitlement start year/month, and leave type are then returned to the calling
program. STC770 writes no data.

| Property | Value |
|---|---|
| Module Name | Teacher Leave Entitlement Enquiry |
| Primary Program | STC770 |
| Controller | STC770CL |
| Screen File | STC770FM |
| DDS Record Formats | SCRN1 (list control), SCRN2 (list rows / subfile), SCRN3 (footer), SCRN4 (detail screen) |
| Primary Database File | STCETL (teacher leave entitlement) + logicals STCETLL1 / STCETLL3 -- read-only; physical file sources not staged |
| Reference Files | STCMST (teacher master), STCLVT (leave type master -- opened, lookup commented out), STCMLH (entitlement history -- scanned for the detail period match), SCHUSR (school user master), MENUCTL (system control) |
| Business Area | Music School Administration -- Teacher Leave / Entitlement |

---

## 2. How to Access This Module

This module is accessed from the teacher leave menu area (the exact menu option number
is Unable to determine from source code). Unlike the other modules in this family, the
controller performs NO authorisation check: it calls the program directly with default
parameters (teacher number 99999 meaning "menu invocation", entitlement start
year/month blank, leave type "MC"). Access is therefore governed by the menu option and
IBM i object authority alone.

The module is also callable by other programs with a specific teacher number (and
optionally an entitlement start year/month and leave type), which switches the module
into "selection" mode (BR-002).

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the teacher leave menu area |
| 3 | Select the Teacher Leave Entitlement Enquiry option |
| 4 | The program opens directly with the list screen (no silent auth check -- see BR-001) |

---

## 3. User Stories

Full stories with acceptance criteria are in `STC770-User-Stories.md`.

1. US-001 -- See the entitlement list for a leave type across all teachers
2. US-002 -- Narrow the list by entitlement start year/month and/or leave type
3. US-003 -- Find a teacher's entitlements by search
4. US-004 -- View the full detail of one entitlement record
5. US-005 -- Select an entitlement record for the calling program
6. US-006 -- Page through a long entitlement list

---

## 4. Business Rules

### BR-001: No Authorisation Gate in the Controller

**Rule:** The controller calls the program directly with default parameters (teacher
number 99999, entitlement start year/month blank, leave type "MC") and performs no
school-user authority check (no SGM580 call). Inside the program, the sentinel teacher
number 99999 is replaced by zero (list from the first teacher) and the leave type is
forced to "MC". Entry to the module is governed by the menu option and IBM i object
authority alone.

Source: STC770CL.CLP lines 7-15 (declarations 99999 / blank / 'MC'; CALL STC770); STC770.RPG lines 46-52 (IF WTCNUM IFNE 99999 set indicator 61, ELSE zero the teacher number and force 'MC').

### BR-002: Selection Mode When Called With a Teacher

**Rule:** When the program is called by another program with a teacher number other
than 99999, a "selection mode" flag is set: the footer then shows "X - Select Rec", and
marking a row "X" and pressing Enter ends the program and returns the selected row's
teacher number, entitlement start year/month, and leave type to the caller through the
entry parameters. In menu mode the "X" prompt is hidden and an "X" mark is simply
cleared.

Source: STC770.RPG lines 46-48 (indicator 61), 187-193 ('X' + indicator 61 returns YTCNUM/YTESYM/YTELTY into the entry parameters and ends), 194-197 (other marks cleared); STC770FM.DSPF SCRN3 line 104 ('X - Select Rec' under indicator 61).

### BR-003: List Filters -- Entitlement Start Yr/Mth and/or Leave Type

**Rule:** The list can be filtered by "From Entitlement Start Yr/Mth" (entitlements
whose start year/month is on or after the entered value are shown; the list continues
into later year/months and is not limited to the entered month) and/or by leave type
(exact match). With the year/month left blank the list runs from the first teacher
(or from the teacher number given on the entry line) across all year/months. In
year/month mode the list is positioned at the entered year/month on the
year/month-first logical and read forward in order. The entered year/month itself is
NOT validated at runtime (see BR-012). In year/month mode there is one additional
caveat: a record that fails the leave-type filter does not advance the list (see
BR-015).

Source: STC770.RPG NEWOPT lines 215-225 (SETLL by year/month + teacher, or by teacher only); LDSFLE lines 256-265 (skip records with start YM less than the entered value, or with a different leave type).

### BR-004: Cmd02 Opens the Common Teacher Search

**Rule:** Cmd02 opens the shared teacher search program (STC501). If a teacher is
selected, the list is reloaded positioned at that teacher (still subject to the
year/month and leave type filters); if the search is cancelled (zero returned), the
list is left unchanged.

Source: STC770.RPG lines 99-106 -- CALL STC501 PARM teacher number; if non-zero, EXSR NEWOPT then GOTO START.

### BR-005: The List Pages at 14 Rows

**Rule:** The subfile holds 14 rows per page (15 with the control row). The roll-up key
is enabled only while more rows remain to be loaded; the change-on-screen key reloads
the list from the current filters; the "I" and "X" selections are processed on
each refresh.

Source: STC770FM.DSPF -- SFLSIZ(0015) SFLPAG(0014), ROLLUP(03) under N55, CHANGE(02), SFLDSP/SFLCLR; STC770.RPG lines 155-173 (page load, change-on-screen, selection scan).

### BR-006: The Teacher Name Is Resolved From the Teacher Master

**Rule:** Each row's teacher name is built from the three name parts of the teacher
master record (first, middle/last, last/maiden concatenated into a 40-character name).
If the teacher no longer exists in the master, the name is shown blank.

Source: STC770.RPG LDSFLE lines 267-277 -- CHAIN STCMST; on not-found CALL ARR004 with the three name parts.

### BR-007: The "Adjust" Column Is a Runtime Sum

**Rule:** The list's green "Adjust" column is not a stored field: it is computed at
list load as carried forward + adjustment + pre-allocated for the row.

Source: STC770.RPG LDSFLE lines 282-284 -- Z-ADD STECFD, ADD STEADJ, ADD STEADD into the display field.

### BR-008: Balance Figures -- List "Bal" and Detail "Bal Allow to Apply"

**Rule:** Since the 31088 change, the list's red "Bal" column displays the negative of
the row's pending amount (zero minus pending). On the detail screen, "Balance" shows
the stored balance, and "Bal Allow to Apply" is computed as balance + pre-allocated --
pending. The program header comment states the formula as "Bring Forward + Adj -
Utitlise + additional - Pending", which does not match the active code; the active
code is documented here.

Source: STC770.RPG LDSFLE lines 289-292 (zero minus STEPST into the list balance field, stamp 31088); DSPDTL lines 393-396 (WTTBAL = STEBAL + STEADD -- STEPST, stamp 31088); header lines 13-15 (comment).

### BR-009: The Detail Screen Shows the Full Entitlement Record

**Rule:** Pressing "I" on a row opens the detail screen (SCRN4) for that entitlement
record: the teacher number and name, joined date and quit date (converted for
display), the leave type with its unit-of-measure description (day/hour, from the code
table), the entitlement period (from the entitlement start year/month to the
entitlement end year/month), carried forward, pre-allocated, entitlement, balance,
utilised, balance allowed to apply, pending, and the created and updated date/time/by
with the users' names resolved from the school user master. Cmd01 on the detail screen
returns to the list (the program does not exit).

Source: STC770.RPG DSPDTL subroutine lines 325-463; STC770FM.DSPF SCRN4 (lines 113-224); TBLF04 call with table name 'STEUOM' for the unit-of-measure description.

### BR-010: The Leave Type Description on the Detail Screen Is Blank at Runtime

**Rule:** The detail screen has a "Leave Type" description field, but the lookup that
would fill it (chain of the leave type master, added 310818/31088) is commented out:
the field always displays blank. The leave type code itself is still shown.

Source: STC770.RPG DSPDTL lines 343-356 -- MOVEL blanks the description field (stamp 31088); the CHAIN STCLVT / MOVEL SLVDSC lines are commented out.

### BR-011: The Entitlement Period Window (History Match) Runs for All Leave Types

**Rule:** The detail screen can show two entitlement-period dates (row 9, with a "To"
between them), sourced by scanning the entitlement history file for the selected
teacher and leave type: if a history record is found whose start year/month equals the
entitlement's start year/month and whose end year/month equals the entitlement's end
year/month, the two dates (converted for display) are shown. The 31088 change
commented out only the leave-type = "ML" test and its ENDIF -- the scan itself remains
active and now runs for every leave type. If no history record matches, the two dates
are blank.

Source: STC770.RPG DSPDTL lines 431-459 -- line 431 (IF leave type = 'ML') and line 459 (ENDIF) are C-spec comments (stamp 31088); lines 432-458 (SETLL/READ STCMLH by teacher + leave type, match on start YM + end YM, date conversions) are active code; STC770FM.DSPF SCRN4 lines 216-221 (VMLSDT/VMLEDT under indicator 62).

### BR-012: The Entered Year/Month Is Not Validated at Runtime

**Rule:** The original validations for the "From Entitlement Start Yr/Mth" field --
existence of an entitlement with that start year/month, a valid date format check, and
a year-range check -- are all commented out (13055). The three defined error messages
for this field are therefore unreachable, and any value the user types simply
positions/filters the list. Note that the commenting-out was left incomplete: the
opening "IF year/month is entered" line itself is still active code while its matching
ENDIF was commented out, which makes the staged member uncompilable as-is (see BR-016).

Source: STC770.RPG lines 109-151 -- the WTESYM IFNE 0 block: CHAIN STCETLL3, SGM525 date-format check, DAT506 year-range check are all commented out (stamps 13055/13005), but line 109 (IF WTESYM IFNE 0) is active and line 151 (ENDIF) is a comment; ERR items 01-03 defined at lines 466-468 with no active references.

### BR-013: "X" Selection Is Only Available in Selection Mode

**Rule:** In menu mode the "X - Select Rec" prompt is hidden and any "X" (or other)
mark the user types on a row is cleared on the next refresh. Only in selection mode
(called with a teacher other than 99999) does "X" return the row to the caller.

Source: STC770.RPG lines 187-197 (X handled only with indicator 61; other marks cleared and saved); STC770FM.DSPF SCRN3 (prompt under indicator 61).

### BR-014: This Module Writes No Data

**Rule:** STC770 opens all its database files read-only; the only writes are to the
subfile (selection flags cleared after processing).

Source: STC770.RPG F-specs -- all files IF E DISK (or WORKSTN); no WRITE/UPDATE/DELET operations in the source.

### BR-015: In Year/Month Mode a Non-Matching Leave Type Does Not Advance the List

**Rule:** In year/month mode, when the list reader skips a record because its leave
type does not match the entered type, the skip path does not read the next record of
the year/month logical (both reads there are commented out, stamps 13005/13055): the
same record is re-tested and, based on code analysis, the page-load loop does not
terminate (the session would appear frozen). In teacher mode (no year/month entered,
the default from the menu) the skip path does advance, so the normal listing is
unaffected. The exact runtime behaviour of the last-compiled program is Unable to
determine from source code (see also BR-016).

Source: STC770.RPG LDSFLE lines 252-254 (active reads: STCETLL3 in year/month mode, STCETL in teacher mode), 311-314 (at the READER tag only "71 READ STCETL" is active; the STCETLL3 reads are commented out, stamps 13055/13005), 315 (ENDDO loops back while the end-of-file indicator is still clear).

### BR-016: The Staged Source Is Uncompilable as Staged (Unbalanced IF)

**Rule:** The staged RPG member contains nine active IF statements but only eight
active ENDIF statements: the opening IF of the disabled year/month validation (line
109) was left active when the rest of that block was commented out (13055), while its
matching ENDIF (line 151) was commented out. An IF without an ENDIF is a compile
error, so the member as staged cannot be the exact source of the last-compiled
program; the runtime behaviour of the compiled program is therefore Unable to
determine from source code for the period after the 13055 change. The business
behaviour documented in this wiki follows the evident intent (validation disabled).

Source: STC770.RPG line 109 (active "C WTESYM IFNE 0"), line 151 (commented "31055C*** ENDIF"); IF/ENDIF inventory of the active C-specs (IFs at lines 47, 109, 182, 187, 194, 220, 256, 262, 439; ENDIFs at lines 52, 186, 193, 197, 225, 260, 265, 456).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start - menu option or called by another program] --> B{Called with a teacher number other than 99999}
    B -->|No - menu mode| C[Teacher number set to zero, leave type forced to MC]
    B -->|Yes - selection mode| D[Selection flag set - X returns the row to the caller]
    C --> E[Load screen header and date]
    D --> E
    E --> F[Load entitlement list - optional filter by start YM and leave type, 14 rows per page]
    F --> G[Display list screen]
    G --> H{User action}
    H -->|Cmd01 Return| I[End program - in selection mode with no X pressed, the original parameters are returned]
    H -->|Cmd02 Search Teacher| J[Open common teacher search STC501]
    J -->|Teacher selected| F
    J -->|Cancelled| G
    H -->|Change on screen| F
    H -->|Roll-up key| K[Load next page]
    K --> G
    H -->|I on a row| L[Open detail screen for that entitlement record]
    L -->|Cmd01| G
    H -->|X on a row, selection mode only| M[Return the row teacher number, entitlement start YM, leave type to the calling program and end]
```

**Figure 1:** STC770 Teacher Leave Entitlement Enquiry -- main process flow.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | From Entitlement Start Yr/Mth | None at runtime -- the original existence, date-format, and year-range checks are commented out (13055) | No error; the value simply positions/filters the list |
| V-002 | SCRN1 | Teacher Number | Only via the Cmd02 search (STC501) -- a typed value is not checked against the teacher master in this module | No error in this module; the list simply positions at the typed number |

There are no other runtime validations in this module. The three defined error messages
(see Section 10) are unreachable at runtime.

---

## 7. Data Entities

### Teacher Leave Entitlement (STCETL, with logicals STCETLL1 and STCETLL3)

**Purpose:** One record per teacher leave entitlement per leave type and start
year/month. The list source of this module (read-only). The physical file and the two
logical files were not staged; the fields below are documented from program and screen
usage.

| Business Field Name | Description |
|---|---|
| Teacher Number | The teacher the entitlement belongs to (5-digit) |
| Entitlement Start Yr/Mth | The entitlement's start year/month (6-digit YYYYMM); the main list filter |
| Leave Type | 2-character leave type code (for example MC, ML; catalogue in the leave type master) |
| Unit of Measure | Day/Hour code for the entitlement amounts (described via the code table) |
| Carried Forward | Balance carried forward into the period |
| Adjustment | Adjustment applied to the entitlement |
| Pre-allocated | Amount pre-allocated |
| Entitlement | The entitlement amount |
| Utilised | The amount already used |
| Pending | The amount currently pending (leave applications) |
| Balance | The stored balance |
| Created Date/Time/By | Creation audit (by = user number, name resolved from the school user master) |
| Updated Date/Time/By | Last update audit (by = user number, name resolved from the school user master) |
| Entitlement End Yr/Mth | End year/month of the entitlement period (shown on the detail screen) |

Source: field usage in STC770.RPG (STENUM, STESYM, STELTY, STEUOM, STECFD, STEADJ,
STEADD, STEENT, STEUTL, STEPST, STEBAL, STEEYM, STECBY/STECTI/STECBY, STELUB/STELUT/
STELUD) and STC770FM.DSPF SCRN2/SCRN4.

### Teacher Master (STCMST)

**Purpose:** The teacher register. Read to resolve each row's teacher name and the
detail screen's joined/quit dates.

| Business Field Name | Description |
|---|---|
| Teacher Number | Key of the file (5-digit) |
| First / Middle or Last / Last or Maiden Name | The three name parts, concatenated for display |
| Joined Date | Shown on the detail screen (converted for display) |
| Quit Date | Shown on the detail screen (converted for display) |

Source: staged physical file `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf`.

### Leave Type Master (STCLVT)

**Purpose:** Leave types with descriptions and payroll attributes. Opened by the
module; the description lookup is commented out (31088), so no data is read at
runtime.

| Business Field Name | Description |
|---|---|
| Leave Type | 2-character code (key, with status) |
| Status | Entry status (part of the key) |
| Description | The (commented-out) lookup target |
| Unit of Measure | D = Days, H = Hours |
| Pay attributes | Pay class commission, deduct teacher pay, paid reliever, payroll adjustment code, authorised user group |

Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\STCLVT.pf`.

### Entitlement History (STCMLH)

**Purpose:** History of entitlement periods per teacher and leave type (start date,
end date, audit). Scanned at runtime on the detail screen: the program searches for a
record of the selected teacher and leave type whose start/end year/months match the
entitlement's start/end year/months, to display the entitlement period window (the
31088 change removed the "ML"-only restriction but left the scan active).

| Business Field Name | Description |
|---|---|
| Teacher Number | Part of the key (with leave type) |
| Leave Type | Part of the key |
| Start Date / End Date | The entitlement period window (8-digit dates; year/month derived by division) |

Source: field usage in the active STC770.RPG block (lines 432-458); physical file not
staged.

### School User Master (SCHUSR)

**Purpose:** Resolves the user numbers in the entitlement record's created/updated
audit to user names on the detail screen.

| Business Field Name | Description |
|---|---|
| User Number | Key of the file |
| User Name | Displayed next to the created-by / updated-by user numbers |

Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (record text
"School User Master").

### System Control (MENUCTL)

**Purpose:** Provides the centred system name and footer title text. Read-only.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| STC501 | Common teacher search (teacher number in/out) -- Cmd02 | Available |
| ARR004 | Concatenate the three teacher name parts into a 40-character display name | Available |
| DAT508 | Retrieve the current screen date with century | Available |
| DAT507 | Date format conversion (year-month-day to day-month-year) | Available (CTLSRC) |
| TBLF04 | Code/description lookup (unit-of-measure description, table name 'STEUOM') | Available (MMSRC) |
| SGM525 | Date format validation -- call commented out (13055); not used at runtime | Available (source staged) |
| DAT506 | Year-range validation -- call commented out (13055); not used at runtime | Available (source staged) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCETL | Read (SETLL/READ by teacher) | List source; physical source not staged |
| STCETLL1 | Read (SETGT by leave type + start YM) | Positioning only (the consuming loop is commented out); source not staged |
| STCETLL3 | Read (SETLL/READ by start YM + teacher) | List source in year/month mode; CHAIN in the detail screen; source not staged |
| STCMST | Read (chain by teacher) | Name, joined/quit dates |
| STCLVT | Opened (lookup commented out) | Leave type description (never read at runtime) |
| STCMLH | Read (SETLL/READ) in the detail-screen period match | Entitlement history (all leave types since 31088) |
| SCHUSR | Read (chain by user number) | Audit user names |
| MENUCTL | Read (chain 1) | Screen header/footer text |

---

## 9. Security and Authorization

| Aspect | Implementation | Notes |
|---|---|---|
| Entry gate | None in the controller (no SGM580 call) | Deviation from the family pattern; entry is governed by the menu option and IBM i object authority |
| User scoping | None | The list is not restricted to the running user's schools; every teacher's entitlement records are visible |
| Selection capability | Indicator flag set only when called with a teacher other than 99999 | Menu users cannot "select and return" a row |
| Record locking | None | All files opened read-only |
| Audit trail | Read-only use: the entitlement record's created/updated audit is displayed | The module writes no audit of its own |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 5 elements, 60 characters
each); three are defined, and all three are unreachable at runtime (their validation
blocks are commented out).

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Please enter Entitlement Start Yr/Mth" | Defined, but the reference in the active code is commented out (13055) -- not displayed | -- |
| ERR,2 | "Entitlement Start Yr/Mth does not exist." | Defined, but the reference is commented out (13055) -- not displayed | -- |
| ERR,3 | "Entitlement Start Yr/Mth must be in YYYYMM format." | Defined, but the reference is commented out (13055) -- not displayed | -- |
| ERR,4 | (no text defined) | Unused slot | -- |
| ERR,5 | (no text defined) | Unused slot | -- |

The display file defines an ERROR field (row 20, red) on the detail screen and sets
MSGLOC(24); no active code writes to the error field.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No authorisation gate | Unlike the sibling modules, this module has no SGM580 check and no school scoping: any user who can reach the menu option can see every teacher's leave entitlement data. Whether this is intentional is Unable to determine from source code. | BR-001 |
| No runtime validation of the filter | The "From Entitlement Start Yr/Mth" field is not validated (existence/format/year-range checks commented out, 13055); all three error messages are dead. Users typing a wrong value get an empty or misleading list instead of a message. | BR-012 |
| List "Bal" column is the negative of pending | Since 31088 the list "Bal" column shows zero minus pending (a negative number in red), which is easily misread as a balance; the detail screen carries the real balance and the "balance allowed to apply". | BR-008 |
| Leave type description never shown | The detail screen's leave type description lookup (STCLVT) is commented out (31088); users see the code only. | BR-010 |
| Entitlement period dates are conditional | The two period dates on the detail screen display only when a matching entitlement-history record exists (same teacher, same leave type, matching start and end year/months); the 31088 change widened the match from "ML" only to all leave types. If the history data is not maintained, the dates will simply be blank. | BR-011 |
| Freeze risk in year/month mode | Based on code analysis: with a year/month entered, if the list encounters an entitlement of a different leave type, the list load does not advance past that record (the skip path does not re-read the year/month logical) and the session may appear frozen. The default menu listing (no year/month) is unaffected. Runtime not verified. | BR-015 |
| Staged source does not compile as staged | The 13055 commenting-out of the year/month validation was left incomplete: the opening IF is active but its ENDIF is commented out, an unbalanced construct the RPG compiler rejects. The compiled program on the live system was evidently built from a slightly different state of this member. | BR-016 |
| Physical file sources not staged | STCETL, STCETLL1, STCETLL3 and STCMLH physical/logical file definitions were not found in the staged sources; field lists and key structures are documented from usage only. | BR-003, BR-009, BR-011 |
| Header comment disagrees with the code | The 310818 header states "Bal allow to apply leave = Bring Forward + Adj - Utitlise + additional - Pending"; the active code computes balance + pre-allocated -- pending. | BR-008 |
| Vestigial positioning call | The start-up SETGT on the entitlement logical (by leave type + high-value YM) still runs, but the loop that used the position is commented out; it has no visible effect. | -- |

---

## 12. Considerations for Modernisation

1. **Add (or justify) an authorisation gate.** Align the module with the family
   pattern (SGM580 check) or document the business reason the entitlement data is
   visible to every user who can reach the menu.

2. **Re-enable or remove the filter validation.** Either restore a light validation of
   the "From Entitlement Start Yr/Mth" field (format at minimum) or remove the three
   dead error messages and the commented-out blocks.

3. **Clarify the "Bal" column.** The list column showing the negative of pending
   should be relabelled or recomputed so it cannot be misread as a balance.

4. **Restore the leave type description.** The STCLVT lookup exists and the file is
   open; re-enabling it (or using the code table) would make the detail screen
   self-describing.

5. **Verify the entitlement period display.** The history match now runs for all
   leave types (the "ML" restriction was removed 31088); confirm the period-window
   display is intended and that the entitlement history data is maintained.

6. **Fix the year/month-mode skip path.** Restore the read of the year/month logical
   on the skip path (commented out 13005/13055) so a non-matching leave type advances
   the list instead of stalling it.

7. **Repair the unbalanced IF.** Comment out (or restore) the leftover IF at line 109
   so the member compiles as staged; then re-verify the behaviour of the
   last-compiled program against the fixed source.

8. **Document the physical files.** Recover the STCETL/STCETLL1/STCETLL3/STCMLH
   definitions so the key structures and the full field catalogue are known.

9. **Clean up commented-out code.** The 13055, 13005, 14096, 20098 and 31088 commented
   blocks (validation, list reads, default YM, balance variant, STCLVT lookup, ML
   test) should be removed or turned into change-log notes.

---

*End of STC770 Business Rules Wiki (Business View v2.0)*
*Source files: STC770CL.CLP (17 lines), STC770.RPG (468 lines), STC770FM.DSPF (224 lines) -- 01_SOURCE_FILE\STC770_Teacher_Leave_Entitlement_Enquiry\*
*Reference sources: 01_SOURCE_FILE\_SUBPROGRAMS\STC501.rpg, SCHUSR.pf, STCLVT.pf; 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf*
*Document standard: Business View v2 | December 2026*
