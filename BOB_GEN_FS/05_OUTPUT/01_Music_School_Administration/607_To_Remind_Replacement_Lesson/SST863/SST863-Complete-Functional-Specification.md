# SST863 -- To Remind Replacement Lesson
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location in This Document |
|---|---|---|---|
| fig1 -- Process Flow | `diagrams/fig1_process_flow.jpg` | to be rendered separately | Section 5.2 (also in the Business Rules Wiki, section 5) |
| fig2 -- Component Dependency | `diagrams/fig2_component_graph.jpg` | to be rendered separately | Section 20 |
| fig3 -- Call Hierarchy | `diagrams/fig3_call_hierarchy.jpg` | to be rendered separately | Section 19 |
| fig4 -- ERD | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 9A (Figure 4) |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-externalinterfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Modification History](#appendix-b-modification-history)

---

## 1. Executive Summary

The To Remind Replacement Lesson module (SST863, controller SST863CL) sends SMS reminders
to the students of a class when a lesson is being held at a replacement date and/or time.

An authorised School User (access level 1 or higher, verified by SGM580 with program type
'SCH' and program name 'SST863') enters the class number, the replacement date and time,
and the school contact number and name. The system validates the class (existence in the
class master and authorisation for the class school), validates the replacement date
(real calendar date, not in the past, on or after the class actual commencement date,
present in the inventory calendar) and the replacement time (well-formed, in the future
if the date is today, within the school's operation hours for that day). The SMS text is
composed from hard-coded SMS template number 3 (which must be active) with the
replacement date, day name, time, contact phone, and contact/store name filled in; the
full text is previewed on screen before any student is selected.

The student list is then built from the class enrolment records: only students whose
enrolment period covers today are listed; SSTMST-flagged students are shown but cannot
be selected. Each listed student is resolved to a usable Singapore (+65) mobile number:
the student's own mobile first, then the household phone list (the first valid +65
entry, labelled Father/Mother/Guardian); students below the system household age limit
go straight to the household list. The user marks rows with 'X' and presses
Accept; one work record and one composed SMS text per selected student are staged in the
per-run work files, and the controller calls the shared SMS sending program SST895.

The module writes no permanent database file; all writes go to the transient,
per-run work members that the controller creates and then zeroes.

---

## 2. Program Overview

| Property | Value |
|---|---|
| Module Name | To Remind Replacement Lesson |
| Primary Program | SST863 (OPM RPG, fixed-format) |
| Controller | SST863CL (OPM CL) |
| Display File | SST863FM (record formats SCRN1, SCRN2, SCRN3, SCRN4; DSPSIZ(24 80 *DS3), PRINT) |
| Screen Title | "Send SMS To Remind Replacement Lesson" |
| Menu | Music School Administration -- Student SMS Reminders (menu option number not confirmed from source) |
| Library | BIBASSRC/SCSRC (assumed; source staged from there) |
| Called by | Menu via SST863CL |
| Calls | See section 16 and Appendix A |
| User parameters | INUSR# (internal user number), INSTR# (default school), MSGSRC (message source 'By Class #'), MSGTYP (message type 'SCH'), REFSRC ('C' = Student), SCH, MSGTX1, MSGTX2, CANCOD (return status) |
| Startup work | Clears leftover work-file records; loads SMS template 3; reads SMS balance; reads household age limit (used for the household phone fallback) |
| Return status | 'OK' on accepted send; 'NK' on Cmd01 return; blank otherwise |
| Permanent writes | None (per-run work members only) |

The CL controller passes the user and school context into SST863 and, only on a return
status of 'OK', calls SST895 (shared SMS sender) with the message header fields. On
exit it removes all file overrides and zeroes the three work members.

---

## 3. Functional Specification

### 3.1 Narrative

**Screen 1 (SCRN1) -- input and preview.** The user enters or searches (Cmd02) the
Class Number. Once a class is entered, Cmd03 (School Contact #) opens the school SMS
contact lookup and Cmd05 (View Class Detail) opens the class information popup. The user
enters the Replacement Date (the resolved day name is shown beside it) and the
Replacement Time, and the School Contact number together with the Name that will appear
in the SMS (both contact fields are auto-filled on Enter when the school has a
registered SMS contact, or via the contact lookup otherwise). Each Enter press re-runs
the full validation chain; on any failure the error
line shows the message and the relevant field is highlighted. When validation passes, the
composed SMS text is displayed as a preview (the notice "all SMS sent will be logged.
You are responsible for the message contents sent." is always visible) and the program
moves to the student screen.

**Screen 2 (SCRN2/SCRN3) -- class details and student subfile.** The class details
(school name, course unit, actual commencement and end dates, day and start/end times,
teacher number and name) are shown above the student subfile (page 8 rows, 9-row
capacity, roll keys). Each row: Sel, student number, name, student start and end dates,
mobile number to be used, and the "From" source of the number (Student / Father /
Mother / Guardian). Cmd01 returns to the input screen; Cmd03 reopens the class detail
popup; Cmd07 (Accept) stages the selected students and returns 'OK' to the controller,
which then sends the SMS via SST895.

### 3.2 Screen Inventory

| Screen | Record Format | Purpose | Key Fields |
|---|---|---|---|
| Input and preview | SCRN1 | Class, replacement date/time, school contact; message preview | YCLSNM, WCANCD, WDAYT, WCANCT, WTEPHN, TSNAM, WMHTXT (preview) |
| Student screen (header) | SCRN2 | Class detail block (rows 4-8) and subfile control | YTRNAM, YGUSNM, YGUDSC, YCLASD, YCLAED, YCJDAY, YCJSTI, YCJETI, YCJTCH, YCJTCT |
| Student subfile row | SCRN3 | One enrolment row | SEL, YSNUMB, YSNAME, YSMCSD, YSMCED, YSPAGR, YHPTYP, QSNAME (hidden) |
| Footer | SCRN4 | Command-key labels and error line (row 22) | Cmd01 Return, Cmd03 Class Details, Cmd07 Accept |

### 3.3 Command Key Behaviour

| Command | Screen | Action |
|---|---|---|
| Cmd01 (Return) | SCRN1 | End with status 'NK'; no send |
| Cmd02 (Search Class #) | SCRN1 | SGM602 class search; chosen class placed in Class #, screen revalidates |
| Cmd03 (School Contact #) | SCRN1 | SST862 contact lookup for the class school (only when a class is entered); fills WTEPHN/TSNAM if returned |
| Cmd05 (View Class Detail) | SCRN1 | SGM601 class detail popup |
| Cmd01 (Return) | SCRN2 | Back to SCRN1 |
| Cmd03 (Class Details) | SCRN2 | SGM601 class detail popup |
| Cmd07 (Accept) | SCRN2 | Stage work records per selected student; status 'OK'; controller sends via SST895 |

---

## 4. Logical Application Structure

```
SST863CL (CL)
  |-- RTVUSRPRF + CALL SGM580 (auth, type 'SCH', MINLVL 1, PRGNM 'SST863')
  |      +-- failure -> ENDALL (silent)
  |-- MBRGET -> ADDMBR WRKLBL -> ADDLFMBR WRKLBLL1 -> ADDMBR WRKFIL
  |-- OVRDBF WRKLBL / WRKLBLL1 / WRKFIL SHARE(*YES)
  |-- CALL SST863 (INUSR#, INSTR#, MSGSRC, MSGTYP, REFSRC, SCH, MSGTX1, MSGTX2, CANCOD)
  |      +-- startup: delete leftover WRKLBLL1 / WRKFIL records
  |      +-- load template 3 from MKTSMT; split into MSG01 / MSGNM / MSGTX2
  |      +-- read SMS balance (OPTIONE 0183); read household age limit (OPTIONS 'CTLQAL' -- used by the household phone fallback)
  |      +-- SCRN1 loop: Cmd01 / Cmd02 / Cmd03 / Cmd05 + Enter validation chain
  |      |     (class, authority, date, time, operation hours, contact, preview)
  |      +-- SCRN2 loop: EXSR LDSFLE (subfile build + phone resolution)
  |            Cmd01 / Cmd03 / Cmd07 (stage WRKLBL + WRKFIL per selected row)
  |-- if CANCOD 'OK': CALL SST895 (send SMS)
  +-- END: DLTOVR *ALL; ZAPMBR WRKLBL / WRKLBLL1 / WRKFIL

SST863 subroutines
  LDSFLE   build subfile rows (enrolment filter, name, SSTMST flag, phone resolution)
  CHKOPN   operation-hours check (SGMOPN / SGMOPD)
  GETHHY   household phone fallback read (SSTHHYL1)
  GETTYP   household type to label (F/M/G -> Father/Mother/Guardian)
  GETALP   numeric to alphabetic (error text substitution)
  GETPHN   direct MKTSTE contact read by school number (called on every Enter; an older
           commented-out variant (CHAIN MKTSTE by school + phone) remains below it)
```

---

## 5. Process Flow

### 5.1 Narrative

1. SST863CL retrieves the user profile and calls SGM580 (type 'SCH', minimum level 1,
   program 'SST863'). Failure ends the program silently. Success resolves the internal
   user number and the default school.
2. The controller obtains a unique member name (MBRGET), creates the members, overrides
   the three work files, and calls SST863.
3. SST863 deletes any leftover work records, loads SMS template 3 (must exist and be
   active), reads the SMS balance, and opens SCRN1.
4. On each Enter: Cmd01 returns 'NK'; otherwise the validation chain runs in code order
   -- template, class (zero / exists / authorisation), replacement date (blank,
   calendar, year range, not past, not before class start, inventory calendar),
   replacement time (blank, range, future-if-today, operation hours), school contact
   (GETPHN school SMS contact lookup, then SST862 auto-fill if still blank, then
   mandatory). The date/day/time/contact values are then assembled into
   the full message preview and the student subfile is loaded (LDSFLE) with phone
   resolution per row. The selectable count is checked against the SMS balance and must
   be at least one; on failure the user stays on SCRN1.
5. On SCRN2 the user pages the list, keys 'X' in the Sel column (invalid values are
   cleared with an error), and presses Cmd07. Each 'X' row writes one WRKLBL record and
   one WRKFIL record; if nothing was selected the error is shown. On success the program
   returns 'OK'.
6. The controller calls SST895 with the message header fields, then removes the file
   overrides and zeroes the work members.

### 5.2 Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: To Remind Replacement Lesson] --> B{SGM580 School User check, type SCH, minimum level 1, program SST863}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Controller: create work members WRKLBL / WRKLBLL1 / WRKFIL, override files]
    D --> E[SST863: clear leftover work records, load SMS template 3, read SMS balance]
    E --> F[SCRN1: enter Class #, Replacement Date/Time, School Contact]
    F --> G{Cmd01 Return?}
    G -- yes --> H[Status NK, end, controller skips send]
    G -- no --> I{Template 3 exists and active?}
    I -- no --> J[Error line, redisplay] --> F
    I -- yes --> K{Class # entered and exists in class master?}
    K -- no --> J
    K -- yes --> L{Class school equals default school or SGM527 authorises user?}
    L -- no --> J
    L -- yes --> M{Replacement date present, valid, today or later, on/after class start, day found in inventory calendar?}
    M -- no --> J
    M -- yes --> N{Replacement time present, well formed, future if today, within school operation hours?}
    N -- no --> J
    N -- yes --> O{School contact filled via GETPHN then SST862 auto-fill, phone and name present}
    O -- no --> J
    O -- yes --> P[Compose full SMS text, display preview, load student subfile]
    P --> Q{Selectable students within SMS balance and at least one?}
    Q -- no --> J
    Q -- yes --> R[SCRN2: class details plus student list, Sel X to select]
    R --> S{Sel values valid, at least one X?}
    S -- no --> T[Clear invalid Sel / show error, redisplay] --> R
    S -- yes, Cmd07 Accept --> U[Write work records per selected student, status OK]
    S -- Cmd01 --> V[Back to SCRN1]
    U --> W[Controller calls SST895 to send SMS]
    W --> X[Cleanup: remove overrides, zero work members]
```

---

## 6. Decision Logic

| ID | Decision Point | Condition | True Branch | False Branch | Source |
|---|---|---|---|---|---|
| D-001 | Controller authentication | SGM580 returns status 'OK' | Prepare work members, call SST863 | ENDALL (program ends silently) | SST863CL.CLP line 32 |
| D-002 | Return requested (SCRN1) | Cmd01 pressed | CANCOD = 'NK', end (no send) | Continue the Enter validation chain | SST863.RPG lines 210-213 |
| D-003 | SMS template present | Chain MKTSMT (template 3) found | Continue to status check | Error line (entry 1 loaded -- see Technical Observations), redisplay | lines 216-219, 468-471 |
| D-004 | SMS template active | SMTSTS is 'A' | Continue | ERR,18 ("Template Message is not active, not allow to send.") | lines 221-224, 472-475 |
| D-005 | Class number entered | YCLSNM not zero | Continue | ERR,2, Class # field highlighted (ind 22) | lines 243-246 |
| D-006 | Class exists | Chain SGMCLS found | Continue to authority check | GETALP builds "Class # nnn does not exist !", ERR,3, ind 22 | lines 248-260 |
| D-007 | Class school differs from default | STRNUM not equal INSTR# | Call SGM527 | Skip the check | lines 263-271 |
| D-008 | School authority granted | SGM527 returns 'Y' | YTRNUM = STRNUM, continue | ERR,1, ind 22 | lines 273-283 |
| D-009 | Class search returned a class (Cmd02) | XCLNUM not zero | YCLSNM = XCLNUM | Field unchanged | lines 232-239 |
| D-010 | Contact lookup returned a value (Cmd03) | INPHN not blank | WTEPHN = INPHN, TSNAM = TSNAMX | Fields unchanged | lines 286-295 |
| D-011 | Replacement date entered | WCANCD not zero | Continue | ERR,5, ind 23 | lines 304-307 |
| D-012 | Real calendar date | SGM525 accepts | Continue | ERR,6, ind 23 | lines 309-315 |
| D-013 | Allowed year range | DAT506 accepts | Continue | DAT506 writes its own message to the error line | lines 317-335 |
| D-014 | Not before today | ZCANCD not less than WSYSD | Continue | ERR,7, ind 23 | lines 338-342 |
| D-015 | Not before class actual start | ZCANCD not less than SCLASD | Continue | ERR,19, ind 23 | lines 343-349 |
| D-016 | Date in inventory calendar | Chain INVCAL (century + YYMMDD) found | Day name lookup | ERR,16, ind 23 | lines 359-381 |
| D-017 | Day code in shared day table | TBLF04 ('SZDAYC') found | WDAYT/WDAYC set | ERR,16, ind 23 | lines 383-393 |
| D-018 | Replacement time entered | WCANCT not zero | Continue | ERR,12, ind 25 | lines 396-399 |
| D-019 | Time well formed | 0 < WCANCT <= 2359 and minutes <= 59 | Continue | ERR,14, ind 25 | lines 402-414 |
| D-020 | Future if today | Not (date equals WSYSD and time <= WTIME) | Continue | ERR,13, ind 25 | lines 417-423 |
| D-021 | Within operation hours | CHKOPN sets indicator 86 | Continue | ERR,17, ind 25 | lines 425-431, subr. CHKOPN 906-940 |
| D-021A | School SMS contact unique (GETPHN, runs on every Enter) | Exactly one MKTSTE record of type 'S' for the school | WTEPHN/TSNAM filled from that record | Fields unchanged | line 435; subr. GETPHN 853-871 |
| D-022 | Contact auto-fill needed | WTEPHN blank and TSNAM blank (after GETPHN) | Call SST862 once | Skip the call | lines 438-448 |
| D-023 | Contact phone present | WTEPHN not blank | Continue | ERR,10, ind 24 | lines 452-456 |
| D-024 | Contact name present | TSNAM not blank | Continue | ERR,20, ind 24 and 26 | lines 458-462 |
| D-025 | Count within SMS balance | WCNT not greater than WBALN | Continue | ERR,8, back to SCRN1 | lines 520-525 |
| D-026 | At least one selectable student | WCNT greater than zero | Continue to SCRN2 | ERR,9, back to SCRN1 | lines 528-531 |
| D-027 | Student subfile has rows | *IN51 is '1' (rows found) | Continue | ERR,4, redisplay SCRN2 | lines 628-631 |
| D-028 | Row Sel value valid | SEL is 'X' or blank | 'X' counted | ERR,15, SEL cleared on the row | lines 640-655 |
| D-029 | Accept has selections | ZCNT greater than zero | Stage work records, CANCOD = 'OK' | ERR,9 | lines 708-714 |
| D-030 | Controller sends | CANCOD is 'OK' | Call SST895 | Skip the send | SST863CL.CLP lines 42-46 |
| D-031 | Enrolment row skipped (LDSFLE) | SSMCSD = SSMCED, or (SSMCED not zero and before today), or SSMCSD after today (250815) | Row not listed | Row listed | lines 735-743 |
| D-032 | Student flagged in SSTMST | Chain SSTMST found | SEL forced blank, row unselectable (ind 61) | Continue phone resolution | lines 765-769 |
| D-032A | Student below household age limit | Age (SST509 from SSBDAT and system date) less than WAGEL (OPTIONS 'CTLQAL' field 52) | Row marked unselectable (ind 61) and jump to the household phone loop | Continue to the own-number check | lines 771-783 |
| D-033 | Student own number usable | SSPAGR not blank, starts '+65', passes CHKMBL | SEL = 'X', "From" = Student | Fall to household read (ind 61 set) | lines 785-816 |
| D-034 | Household entry usable | SHYHPN starts '+65' and passes CHKMBL | YSPAGR set, SEL = 'X', "From" = Father/Mother/Guardian | Next household entry | subr. GETHHY 958-998 |

---

## 7. State Transitions

| State | Trigger | Next State | Notes |
|---|---|---|---|
| Controller start | SGM580 fails | End | Silent, no message |
| Controller start | SGM580 passes | Work-file preparation | MBRGET, ADDMBR/ADDLFMBR, OVRDBF x3 |
| Work-file preparation | done | SST863 startup | |
| SST863 startup | done | SCRN1 | Leftover work records deleted; template 3 loaded; balance read |
| SCRN1 | Cmd01 | End ('NK') | Controller skips the send |
| SCRN1 | Enter, any validation fails | SCRN1 | Error line set; field highlight indicators 22-26 as applicable |
| SCRN1 | Enter, all validations pass | SCRN2 | Message preview shown (ind 81); subfile loaded via LDSFLE |
| SCRN2 | Cmd01 | SCRN1 | |
| SCRN2 | Enter, invalid Sel value | SCRN2 | Row cleared, ERR,15 |
| SCRN2 | Cmd07, nothing selected | SCRN2 | ERR,9 |
| SCRN2 | Cmd07, one or more 'X' | Controller OK | WRKLBL + WRKFIL written per row; CANCOD 'OK'; LR set |
| Controller OK | CANCOD 'OK' | SST895 send | Message header fields passed |
| Controller OK | CANCOD not 'OK' | Cleanup | No send |
| SST895 send | returns | Cleanup | SST895 behaviour: Unable to determine from source code |
| Cleanup | DLTOVR *ALL + ZAPMBR x3 | End | |

Field-highlight indicators (set on validation failure, cleared on redisplay): 22 = Class #,
23 = Replacement Date, 24 = School Contact #, 25 = Replacement Time, 26 = Name Appeared
in SMS. Other significant indicators: 61 = row unselectable (SSTMST flagged),
62 = class entered (enables Cmd03), 81 = message preview shown, 86 = replacement time
inside operation hours.

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki, section 4). Rule text in business
language; the Source reference identifies the staged source location.

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The controller
retrieves the IBM i user profile (RTVUSRPRF) and calls SGM580 (type 'SCH', minimum
level 1, program name 'SST863'); on failure the program ends silently. The internal user
number and default school returned by SGM580 are passed into SST863.

Source: SST863CL.CLP lines 28-32.

### BR-002: Access Level Minimum of 1 Required

The minimum access level is 1, fixed in the controller. Changing it requires a source
change and recompile.

Source: SST863CL.CLP line 15 (DCL &MINLVL VALUE(1)).

### BR-003: Class Number Must Be Entered and Must Exist

The Class Number must not be zero/blank ("Please enter a valid class number.") and must
exist in the class master; a missing class shows "Class #       does not exist !" with
the entered number substituted in (GETALP).

Source: SST863.RPG lines 243-260.

### BR-004: User Must Be Authorised for the Class School

If the class school differs from the user's default school, SGM527 is called with the
user's internal number and the class school; unless it returns 'Y', "You are not
authorised to send sms for this class." is shown. When the schools match, no extra check
is made.

Source: SST863.RPG lines 263-283.

### BR-005: Class Search (Cmd02) and Class Detail (Cmd05)

Cmd02 opens the class master search (SGM602); a chosen class is placed in the field and
revalidated. Cmd05 opens the class information popup (SGM601).

Source: SST863.RPG lines 232-239, 298-301.

### BR-006: School SMS Contact Lookup (Cmd03)

Cmd03 opens the school SMS contact lookup (SST862) for the class school; a returned
contact fills the School Contact # and the Name Appeared in SMS fields.

Source: SST863.RPG lines 286-295.

### BR-007: School Contact Lookup and Default Auto-Fill Before Validation

On every Enter the program first runs the school SMS contact lookup (subroutine GETPHN):
the school SMS contact file (MKTSTE) is scanned by school number, and when the school
has exactly one contact of type 'S', the School Contact # and the Name Appeared in SMS
are filled from it. If both fields are still blank afterwards, SST862 (the school
contact lookup program) is called once to try to fill them; if nothing is returned the
values fail the mandatory checks (BR-008). An older commented-out variant of the lookup
(CHAIN MKTSTE by school and phone, source lines 873-891) is no longer used.

Source: SST863.RPG line 435 (EXSR GETPHN); subroutine GETPHN lines 853-871; lines 438-448 (SST862 auto-fill).

### BR-008: School Contact Number and Name Are Mandatory

After auto-fill, the School Contact # must not be blank ("Contact phone number not
found.Pls check SMS school contact file.") and the Name Appeared in SMS must not be
blank ("Store Name is blank, check School Contac# !").

Source: SST863.RPG lines 452-462.

### BR-009: Replacement Date Must Be Entered and Valid

The Replacement Date must not be blank ("Replacement Date must not be blank !"), must be
a real calendar date (SGM525: "Replacement Date must be in DDMMYYYY format."), and must
fall within the allowed year range (DAT506, which writes its own message).

Source: SST863.RPG lines 304-335.

### BR-010: Replacement Date Must Not Be in the Past

The Replacement Date must be on or after the system date ("Class Replacement Date must
be >= System Date.").

Source: SST863.RPG lines 338-342.

### BR-011: Replacement Date Must Be On or After the Class Actual Start Date

The Replacement Date must be on or after the class actual commencement date SCLASD
("Class Replacement Date must be >= Class Actual Start Date."). The original
between-start-and-end check (error 11) is commented out in the source.

Source: SST863.RPG lines 343-349; commented block 352-357.

### BR-012: Replacement Date Day Must Exist in the Inventory Calendar

The date must be found in the inventory calendar (INVCAL, keyed by century and
YYMMDD); the resulting day code must have a valid entry in the shared day table
(TBLF04 'SZDAYC'). Failure shows "Class replacement date not found in inventory
calendar." The resolved day name is displayed and later embedded in the SMS.

Source: SST863.RPG lines 359-393.

### BR-013: Replacement Time Must Be Entered and Well-Formed

The Replacement Time must not be blank ("Replacement time must not be blank."), must be
greater than 0 and not greater than 2359, and the minutes part must not exceed 59
("Invalid replacement time entered.").

Source: SST863.RPG lines 396-414.

### BR-014: Replacement Time Must Be in the Future on the Same Day

If the Replacement Date is today, the time must be later than the current time ("Time
must be > system time, if is replacement date is today.").

Source: SST863.RPG lines 417-423.

### BR-015: Replacement Time Must Fall Within the School's Operation Hours

The time must lie inside a school time slot (slot start <= time < slot end, SGMOPD) for
an operation-day record (SGMOPN) whose validity period covers the Replacement Date; a
blank validity end is treated as open-ended. Failure shows "Replacement lesson time not
within operation hour."

Source: SST863.RPG lines 425-431; subroutine CHKOPN lines 906-940.

### BR-016: SMS Template Number 3 Is Hard-Coded and Must Be Active

The SMS text is taken from template number 3, hard-coded (was 6 before the 110810
change). The template must exist and its status must be 'A'
("Template Message is not active, not allow to send."). The template text is split into
a prefix (characters 1-5), a name area (6-49, per-student substitution), and a body
(50-256). Note: the missing-template paths load error entry 1 (the authorisation text)
-- see Technical Observations.

Source: SST863.RPG lines 184-229 (WMTNUM = 3; chain; status check) and 86-105 (split).

### BR-017: The SMS Is Personalised Per Student

The composed message embeds the Replacement Date (DD/MM/YYYY), the day name, the
Replacement Time (HH:MM), the school contact phone, and the contact/store name (the
school name is prefixed since 021213, because the sender identifier changed to the
sender number). Per selected student, the student's name is substituted into the name
area; the full message is previewed before selection and a per-student copy is staged on
Accept.

Source: SST863.RPG lines 482-508 (assembly) and 689-699 (per-student write).

### BR-018: Only Currently Enrolled Students of the Class Are Listed

The list is built from the class enrolment records (SSTMTML2 by class). A row is skipped
when: (a) enrolment start and end dates are equal; (b) the end date is not zero and is
before today; or (c) the start date is after today (added 250815 -- future-start
enrolments).

Source: SST863.RPG subroutine LDSFLE lines 720-743.

### BR-019: Students Found in the SSTMST File Cannot Be Selected

For each listed student, SSTMST is chained by student number; a found record forces the
row unselectable (Sel forced blank, unselectable indicator). The business purpose of
SSTMST is Unable to determine from source code.

Source: SST863.RPG lines 765-769.

### BR-020: A Student's Own Mobile Number Must Be a Valid Singapore Number

Students below the household age limit (system option 'CTLQAL' field 52, compared
against the age computed by SST509 from the student's birth date) skip this check
entirely and go straight to the household number fallback (BR-021). For the remaining
students, the own mobile number (SSPAGR) is usable only when present, starting with
'+65' (prefix stripped for storage) and passing the shared mobile validity check
(CHKMBL). A blank number or any other prefix makes the own number unusable.

Source: SST863.RPG lines 771-777 (age calculation), 780-783 (age-limit branch), 785-816 (own number check).

### BR-021: Household Mobile Numbers Are the Fallback (Father / Mother / Guardian)

The household phone list (SSTHHYL1, keyed by the student's household number) is read in
order when the own number is unusable, and immediately for students below the household
age limit; the first '+65' entry that passes CHKMBL becomes the student's number, and
the row shows Father, Mother, or Guardian per the entry type (F/M/G). No valid entry
leaves the student unselectable. Since 251122 the read uses SSTHHYL1; the earlier
household-master (*STHHD) read is commented out.

Source: SST863.RPG lines 780-783 (young-student branch), 823-835 (household loop); subroutines GETHHY 958-998, GETTYP 1002-1014.

### BR-022: The SMS Balance Must Cover All Selectable Students

The count of selectable students (those with a usable phone) is compared with the SMS
balance quantity read at startup from OPTIONE record 0183 (field 103); if the count
exceeds the balance, "SMS bal qty is not sufficient for this class to send message." is
shown and the user returns to the input screen.

Source: SST863.RPG lines 145-147, 520-525.

### BR-023: At Least One Selectable Student Is Required

"No selectable student at all", "no row marked 'X' on the student screen", and "nothing
selected on Accept" all raise "There is no record selected for SMS to be sent."

Source: SST863.RPG lines 528-531, 634-637, 662-665, 708-711.

### BR-024: The Sel Column Accepts Only 'X' or Blank

Any other value is cleared on the row and "Pls use 'X' to select student." is shown on
the next pass.

Source: SST863.RPG lines 640-655.

### BR-025: The Student List Is Empty-Checked and Pageable

No listed students at all shows "There is no record in the browse list. Please check."
The subfile pages 8 rows (page size 9) with roll keys; Cmd03 on the student screen
reopens the class detail popup.

Source: SST863.RPG lines 628-631, 622-626; SST863FM.DSPF SFLSIZ(0009) SFLPAG(0008) ROLLUP(03).

### BR-026: Accept (Cmd07) Stages One Work Record per Selected Student

For every 'X' row the program writes a work record (WRKLBL: student number, name, phone,
class number, school number, teacher name, class start and end times) and a message work
record (WRKFIL, keyed by student number: the per-student composed SMS text). Nothing
selected raises the BR-023 error; otherwise the program returns status 'OK'.

Source: SST863.RPG lines 667-714.

### BR-027: The Controller Sends the SMS Only After a Successful Accept

The controller calls SST895 (shared SMS sender) only when SST863 returns 'OK', passing
the message header fields (source 'By Class #', type 'SCH', reference 'C' = Student),
the school, and the message text. On Cmd01 return the status is 'NK' and SST895 is never
called. The transmission and logging behaviour of SST895 is Unable to determine from
source code (not staged).

Source: SST863CL.CLP lines 42-46; SST863.RPG lines 210-213.

### BR-028: Per-Run Work Members Are Prepared, Cleaned, and Re-Cleared

The controller obtains a unique member name (MBRGET), creates the members in WRKLBL,
WRKLBLL1 (logical, via ADDLFMBR) and WRKFIL, and overrides the files to the new member
with share. SST863 deletes any leftover records at start. On exit the overrides are
removed and the members zeroed (ZAPMBR). No permanent database file is written.

Source: SST863CL.CLP lines 35-41, 48-51; SST863.RPG lines 166-178.

### BR-029: The Screen States That All SMS Are Logged and the User Owns the Content

The input screen shows the fixed notice "Please be reminded that all SMS sent will be
logged. You are responsible for the message contents sent." and displays the composed
message as a preview before any selection.

Source: SST863FM.DSPF lines 40-48; SST863.RPG lines 180, 515 (preview indicator 81).

---

## 9. User Stories

Full stories with complete acceptance criteria are in SST863-User-Stories.md; the set is
restated here for completeness.

### US-001 | Secure Access to the Replacement-Lesson SMS Reminder

As a school administration user, I want to be sure that only authorised staff can open
this module, so that student contact details and SMS sending are controlled.

Key acceptance criteria: only registered School Users with access level 1 or higher
enter; a failed check exits silently to the previous menu; the user's internal number
and default school are resolved for later checks; a class from a different school is
authorised via SGM527, otherwise "You are not authorised to send sms for this class."
is shown. (Covers BR-001, BR-002, BR-004.)

### US-002 | Identify the Class (Search and Detail View)

As a school administration user, I want to enter, search, and view class details, so
that I remind the right class.

Key acceptance criteria: Cmd02 opens the class search and places a chosen class into the
field; zero/blank shows "Please enter a valid class number."; a missing class shows
"Class #       does not exist !" with the number substituted; Cmd05 opens the class
detail popup; the class school drives all later checks and the student-screen header
shows school, course unit, actual dates, day/times, and teacher. (Covers BR-003, BR-004,
BR-005.)

### US-003 | Enter and Validate the Replacement Date and Time

As a school administration user, I want the replacement date and time checked
automatically, so that I never schedule a past, invalid, or out-of-hours lesson.

Key acceptance criteria: blank date, non-calendar date, out-of-range year, past date,
date before the class actual start, or date missing from the inventory calendar each
produce their specific error; the day name is shown beside the date; blank or malformed
time, same-day time not after the current time, or time outside the school's operation
hours each produce their specific error. (Covers BR-009 to BR-015.)

### US-004 | Select the School SMS Contact

As a school administration user, I want to choose the contact number and name that
appear in the SMS, so that students see the right contact reference.

Key acceptance criteria: Cmd03 opens the contact lookup (SST862) and fills both fields
when a contact is returned; on every Enter, if the school has exactly one registered
SMS contact the contact fields are filled from it automatically; with both fields still
blank afterwards the contact lookup is retried once automatically; a still-blank phone
or name raises its specific error; the values are embedded in the composed message.
(Covers BR-006 to BR-008.)

### US-005 | Preview the Composed SMS Message

As a school administration user, I want to see the exact SMS text before selecting any
student, so that I confirm wording, date, time, contact, and school name first.

Key acceptance criteria: on valid input the full composed text (from template 3 with
date, day, time, phone, and school/contact name filled in) is shown in the preview
area; a missing template or a non-active template blocks the preview with an error
(missing template currently reuses the authorisation error text); the standing
logged-SMS notice is always visible; each selected student's name is substituted into
the name area for that student's copy. (Covers BR-016, BR-017, BR-029.)

### US-006 | Review the Student List and Select Students for the Reminder

As a school administration user, I want to see each student with the number that will
be used and mark exactly who to remind, so that only deliverable numbers are used and I
control the recipient list.

Key acceptance criteria: the student screen shows the class details above the list;
only students whose enrolment covers today are listed; each row shows Sel, number,
name, start/end dates, the number to use, and the "From" source (Student/Father/
Mother/Guardian); unusable own numbers fall back to the first valid +65 household
entry, and students below the system household age limit use the household list
directly (selectable only if a valid +65 household number is found); SSTMST-flagged and
no-number students are shown but not selectable; an empty
class list shows its error; 'X' selects, other values are cleared with an error;
selectable count above the SMS balance or zero selectable blocks progression; the list
pages 8 rows with roll keys. (Covers BR-018 to BR-025.)

### US-007 | Accept and Send the SMS Reminder

As a school administration user, I want to confirm with Cmd07 and have the SMS sent to
all selected students, so that every selected recipient is reminded without further
steps.

Key acceptance criteria: Accept with one or more 'X' rows stages one work record and one
composed message per selected student and returns success; Accept with none selected
raises the selection error; on success the controller calls SST895 with the message
header (Unable to determine from source code); Cmd01 at any point sends nothing; work
members are cleaned up on exit and leftover records from an interrupted run are deleted
at the next start. (Covers BR-023, BR-026, BR-027, BR-028.)

---

## 9A. Embedded ERD (Business View)

> **Module:** To Remind Replacement Lesson (SST863CL / SST863)
> **Physical Files:** SGMCLS, SGMCLJ, SGMCLJL1, SGMCCU, SSTMTML2, SSTMSX, SSTMST,
> SSTHHYL1, STCMSX, MKTSMT, MKTSTE, INVCAL, SGMOPN, SGMOPD, TBLSTR, OPTIONE, OPTIONS,
> MENUCTL, WRKLBL, WRKLBLL1, WRKFIL
> **Note:** the module writes only the per-run work files; no file definition is staged,
> so all field types are inferred from SST863.RPG usage.

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Class Master | SGMCLS | SCSRC | Class number | Central -- validates the class; resolves school, course unit, actual dates |
| Class Schedule | SGMCLJ | SCSRC | Class number (SETLL) | Schedule row covering today: teacher, day, start/end times |
| Class Schedule Logical | SGMCLJL1 | SCSRC | Class number + (inferred) schedule key | Teacher number resolution (chain) |
| Course Unit | SGMCCU | SCSRC | Course unit number | Course unit name/description in the header |
| Student Class Enrolment | SSTMTML2 | SCSRC | Class number (SETLL) | Central listing source -- one row per enrolled student |
| Student Master | SSTMSX | SCSRC | Student number | Current student name (refresh) |
| Student Exclusion Flag | SSTMST | SCSRC | Student number (inferred) | Found -- row unselectable (purpose not provable) |
| Household Phone List | SSTHHYL1 | SCSRC | Household number (SETLL) | Fallback phone source (Father/Mother/Guardian) |
| Teacher Master | STCMSX | SCSRC | Teacher number | Teacher name in the header |
| SMS Template | MKTSMT | SCSRC | Template number (3) | SMS text (256 chars used) and active status |
| School SMS Contact | MKTSTE | SCSRC | School number (SETLL, read in active code) | Primary auto-fill source -- the school's single 'S' contact fills the contact fields on every Enter |
| Inventory Calendar | INVCAL | SCSRC | Century + year-month-day | Date existence check and day code |
| School Operation Day | SGMOPN | SCSRC | School number (SETLL) | Operation-day validity period per day code |
| School Operation Detail | SGMOPD | SCSRC | Operation day + day code (SETLL) | Time slots for the hours check |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number | School name in the header |
| SMS Options | OPTIONE | CTLSRC | Record key 0183 (inferred) | SMS balance quantity (field 103) |
| System Options | OPTIONS | CTLSRC | Key 'CTLQAL' (inferred) | Household age limit (field 52) -- routes young students straight to the household phone list |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| Work Label File | WRKLBL | -- | Multi-member (member per run) | One metadata record per selected student |
| Work Label Logical | WRKLBLL1 | -- | Multi-member logical over WRKLBL | Leftover cleanup at start |
| Work Message File | WRKFIL | -- | Multi-member (member per run) | One composed SMS text per selected student |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CLASS_MASTER {
        numeric ClassNumber PK
        numeric SchoolNumber
        numeric CourseUnitNumber
        numeric ActualCommencementDate
        numeric ActualEndDate
    }
    CLASS_SCHEDULE {
        numeric ClassNumber FK
        numeric ScheduleStartDate
        numeric ScheduleEndDate
        string DayCode
        numeric StartTime
        numeric EndTime
        numeric TeacherNumber FK
    }
    COURSE_UNIT {
        numeric CourseUnitNumber PK
        string CourseUnitName
        string CourseUnitDescription
    }
    STUDENT_CLASS_ENROLLMENT {
        numeric ClassNumber FK
        numeric StudentNumber
        string StudentName
        numeric EnrolmentStartDate
        numeric EnrolmentEndDate
        string MobilePhone
        numeric BirthDate
        numeric HouseholdNumber FK
    }
    STUDENT_MASTER {
        numeric StudentNumber PK
        string StudentName
    }
    STUDENT_EXCLUSION_FLAG {
        numeric StudentNumber PK
    }
    HOUSEHOLD_PHONE_LIST {
        numeric HouseholdNumber FK
        string HouseholdPhone
        string ContactType
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string TeacherName
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
    }
    SMS_TEMPLATE {
        numeric TemplateNumber PK
        string TemplateText
        string TemplateStatus
    }
    SCHOOL_OPERATION_DAY {
        numeric SchoolNumber FK
        string DayCode
        numeric ValidFrom
        numeric ValidTo
    }
    SCHOOL_OPERATION_DETAIL {
        numeric SchoolNumber FK
        string DayCode
        numeric SlotStartTime
        numeric SlotEndTime
    }
    INVENTORY_CALENDAR {
        numeric Century
        numeric YearMonthDay
        string DayCode
    }
    SCHOOL_SMS_CONTACT {
        numeric SchoolNumber FK
        string SmsContactType
        string ContactPhone
        string ContactName
    }
    SMS_OPTIONS {
        numeric SmsBalanceQuantity
    }
    SYSTEM_OPTIONS {
        numeric HouseholdAgeLimit
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    WORK_STAGING {
        numeric StudentNumber FK
        string StudentName
        string Phone
        numeric ClassNumber
        numeric SchoolNumber
        string TeacherName
        string SmsText
    }
    CLASS_MASTER ||--o{ CLASS_SCHEDULE : "has schedule rows"
    CLASS_MASTER ||--|| COURSE_UNIT : "runs course unit"
    CLASS_MASTER ||--o{ STUDENT_CLASS_ENROLLMENT : "enrols students"
    CLASS_MASTER }o--|| SCHOOL_MASTER : "held at school"
    CLASS_MASTER }o--o{ SCHOOL_SMS_CONTACT : "registered SMS contacts of"
    CLASS_SCHEDULE }o--|| TEACHER_MASTER : "taught by"
    STUDENT_CLASS_ENROLLMENT }o--|| STUDENT_MASTER : "student of"
    STUDENT_CLASS_ENROLLMENT }o--|| HOUSEHOLD_PHONE_LIST : "household fallback phone"
    STUDENT_EXCLUSION_FLAG ||--o{ STUDENT_CLASS_ENROLLMENT : "flags unselectable student"
    SCHOOL_OPERATION_DAY ||--o{ SCHOOL_OPERATION_DETAIL : "day has time slots"
    SCHOOL_MASTER ||--o{ SCHOOL_OPERATION_DAY : "operating days of"
    INVENTORY_CALENDAR ||--o{ SCHOOL_OPERATION_DAY : "day code from calendar"
    SMS_TEMPLATE ||--o{ WORK_STAGING : "wording for each message"
    STUDENT_CLASS_ENROLLMENT ||--|| WORK_STAGING : "selected student staged"
```

> **Rendering note:** WORK_STAGING combines the two per-run work files (WRKLBL holds the
> metadata; WRKFIL holds the SMS text, both keyed per selected student). STUDENT_
> EXCLUSION_FLAG (SSTMST) is shown one-to-many for readability; the module only chains it
> by student number. The HOUSEHOLD_PHONE_LIST relationship is a runtime fallback lookup,
> not a stored pointer.

### 9A.3 Entity Definitions

Field types marked "(inferred)" are not directly provable because the file definitions
are not staged.

#### 9A.3.1 Class Master (SGMCLS)

Entry point of the module; chained by the entered class number. Full layout: Unable to
determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Class Number | (chain field, YCLSNM) | Numeric 8,0 (inferred) | PK (inferred); CHAIN SGMCLS |
| School Number | YTRNUM | Numeric 3,0 (inferred) | Class school; authority, contact lookup, operation hours |
| Course Unit Number | SGUNUM | Numeric (inferred) | Chains the Course Unit for the header |
| Actual Commencement Date | SCLASD | Numeric 8,0 (inferred) | YMD; replacement date must be on/after it |
| Actual End Date | SCLAED | Numeric 8,0 (inferred) | YMD; display only (between-check commented out) |

#### 9A.3.2 Class Schedule (SGMCLJ) and Logical (SGMCLJL1)

Schedule rows per class; the row whose period covers today supplies the header values.
Full layouts: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Class Number | (SETLL field, YCLSNM) | Numeric 8,0 (inferred) | SETLL/READE key (inferred) |
| Schedule Start Date | SCJSDT | Numeric 8,0 (inferred) | Row considered when it covers today |
| Schedule End Date | SCJEDT | Numeric 8,0 (inferred) | Row considered when it covers today |
| Day Code | SCJDAY | Character 3 (inferred) | Converted to day name via TBLF04 'SZDAYC' |
| Start Time / End Time | SCJSTI / SCJETI | Numeric 4,0 (inferred) | Displayed and staged per selected student |
| Teacher Number | SCJTCH | Numeric 5,0 (inferred) | Chains STCMSX; also chained on SGMCLJL1 |

#### 9A.3.3 Student Class Enrolment (SSTMTML2)

Primary listing source; read by class number. Full layout: Unable to determine from
source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Class Number | (SETLL field, YCLSNM) | Numeric 8,0 (inferred) | SETLL/READE key (inferred) |
| Student Number | SSNUMB | Numeric 8,0 (inferred) | Chains SSTMSX / SSTMST |
| Student Name | SSNAME | Character 25 (inferred) | Fallback when no student master row |
| Enrolment Start / End Date | SSMCSD / SSMCED | Numeric 8,0 (inferred) | Display-converted; skip rules BR-018 |
| Mobile Phone | SSPAGR | Character 10 (inferred) | Own number; +65 filter and CHKMBL |
| Birth Date | SSBDAT | Numeric 8,0 (inferred) | Source of the SST509 age calculation (age-limit routing to the household list) |
| Household Number | SSHHDN | Numeric (inferred) | Key of the household fallback read |

#### 9A.3.4 Student Master (SSTMSX)

Current names; chained by student number. Full layout: Unable to determine from source
code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Student Number | (chain field, YSNUMB) | Numeric 8,0 (inferred) | PK (inferred); CHAIN SSTMSX |
| Student Name | SSNAME | Character 25 (inferred) | Shown in the list |

#### 9A.3.5 Student Exclusion Flag (SSTMST)

Chained by student number; found -- row unselectable. Purpose: Unable to determine from
source code. Full layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Student Number | (chain field, YSNUMB) | Numeric 8,0 (inferred) | PK (inferred); CHAIN SSTMST |

#### 9A.3.6 Household Phone List (SSTHHYL1)

Fallback phone source, keyed by household number (251122: read changed from *STHHD).
Full layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Household Number | (SETLL field, SSHHDN) | Numeric (inferred) | SETLL/READE key (inferred) |
| Household Phone | SHYHPN | Character 20 (inferred) | Must be +65 and pass CHKMBL |
| Contact Type | SHYTYP | Character 1 (inferred) | F = Father, M = Mother, G = Guardian |

#### 9A.3.7 Teacher Master (STCMSX)

Teacher names; chained by teacher number. Full layout: Unable to determine from source
code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Teacher Number | (chain field, YCJTCH) | Numeric 5,0 (inferred) | PK (inferred); CHAIN STCMSX |
| Teacher Name | STASNM | Character 40 (inferred) | Header; staged per selected student |

#### 9A.3.8 Course Unit (SGMCCU)

Chained by the class course unit number. Full layout: Unable to determine from source
code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Course Unit Number | (chain field, SGUNUM) | Numeric (inferred) | PK (inferred); CHAIN SGMCCU |
| Course Unit Name / Description | SGUSNM / SGUDSC | Character 8 / 40 (inferred) | Header |

#### 9A.3.9 School Master (TBLSTR)

JDA Store Table; the class school is chained here for the header name. Full layout:
Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Store Number | (chain field, YTRNUM) | Numeric 3,0 (inferred) | PK (inferred); CHAIN TBLSTR |
| Store Name | STRNAM | Character 30 (inferred) | Header (YTRNAM) |

#### 9A.3.10 SMS Template (MKTSMT)

Template 3 (hard-coded) is chained by number; text split at 5/49/256; status must be
'A'. Full layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Template Number | (chain field, WMTNUM = 3) | Numeric 8,0 (inferred) | PK (inferred); was 6 before 110810 |
| Template Text | SMTTXT | Character (up to 459; 256 used) | SMS wording |
| Template Status | SMTSTS | Character 1 | 'A' = active |

#### 9A.3.11 School SMS Contact (MKTSTE)

Read in active code: on every Enter the subroutine GETPHN runs SETLL/READE on MKTSTE by
school number, counts the 'S'-type contacts, and fills the School Contact # and Name
fields from the record when exactly one exists; when both fields are still blank the
external lookup SST862 (not staged) is also called. An older commented-out variant of
the subroutine (CHAIN MKTSTE by school and phone, source lines 873-891) is no longer
used. Full layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| School Number | (SETLL field, YTRNUM) | Numeric 3,0 (inferred) | SETLL/READE key of the active GETPHN read |
| Contact Type / Phone / Name | STETYP / STEPHN / STENAM | Character (inferred) | Active read: 'S'-type contacts counted; phone/name of the single record used |

#### 9A.3.12 Inventory Calendar (INVCAL)

Keyed by century and YYMMDD; confirms the date exists and supplies the day code. Full
layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Century | ZCANCC | Numeric 10,0 | Key part (DAT512 split) |
| Year-Month-Day | ZCANC6 | Numeric 6,0 | Key part (YYMMDD) |
| Day Code | DATDAY | Character 3 (inferred) | Lookup value for the day name |

#### 9A.3.13 School Operation Day (SGMOPN) and Detail (SGMOPD)

Per-school operation days with a validity period, and per-day time slots; used by the
operation-hours check. Full layouts: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| School Number | (SETLL field, YTRNUM) | Numeric 3,0 (inferred) | SETLL SGMOPN key (inferred) |
| Day Code | SOPCOD | Character 3 (inferred) | Matches the calendar day code |
| Valid From / Valid To | STREDT / STRNDT | Numeric 8,0 (inferred) | Zero end treated as open-ended |
| Slot Start / End Time | SOPSTI / SOPETI | Numeric 4,0 (inferred) | time >= start and < end |

#### 9A.3.14 SMS Options (OPTIONE) and System Options (OPTIONS)

OPTIONE record 0183 supplies the SMS balance (field 103); OPTIONS key 'CTLQAL' supplies
the household age limit (field 52) used to route students below that age straight to
the household phone list. Full layouts: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| SMS Balance Quantity | WBALN (field 103) | Numeric (inferred) | OPTIONE key 0183 |
| Household Age Limit | WAGEL (field 52) | Numeric (inferred) | OPTIONS key 'CTLQAL'; compared against the student's SST509-computed age |

#### 9A.3.15 System Control (MENUCTL)

Screen header/footer source; single control record (OPEN / CHAIN key 1 / CLOSE).
Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer (SCRN1 row 21, SCRN4 row 23) |

#### 9A.3.16 Controller Work Files (WRKLBL, WRKLBLL1, WRKFIL)

Multi-member staging files prepared by the controller (member per run; created,
overridden SHARE(*YES), zeroed at the end). SST863 deletes leftovers at start and, on
Accept, writes one WRKLBL record and one WRKFIL record per selected student. Record
layouts: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Student Number | WSNUMB (WRKLBL) / WFKYF1 (WRKFIL) | Numeric 8,0 (inferred) | WRKFIL key (inferred) |
| Student Name | WSNAME | Character 25 (inferred) | WRKLBL |
| Phone | WSADD1 | Character 10 (inferred) | WRKLBL -- own or household number |
| Class Number / School Number | WSPOST / WTRNUM | Numeric (inferred) | WRKLBL |
| Teacher Name | WSADD2 | Character 40 (inferred) | WRKLBL |
| Class Start / End Time | WGUNUM / WGCNUM | Numeric 4,0 (inferred) | WRKLBL |
| SMS Text | WFDAF1 | Character 256 (inferred) | WRKFIL -- per-student message |

### 9A.4 Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys.

| ID | From | To | Physical Files | Type | Description |
|---|---|---|---|---|---|
| R-001 | Class Schedule | Class Master | SGMCLJ -> SGMCLS | Many-to-one (by class) | The validated class number positions the schedule read. |
| R-002 | Class Master | School Master | SGMCLS -> TBLSTR | Many-to-one, read-only | Header name; the same school drives SGM527, SST862, and operation hours. |
| R-003 | Class Master | Course Unit | SGMCLS -> SGMCCU | Many-to-one, read-only | Header name/description; missing row leaves fields blank. |
| R-004 | Student Class Enrolment | Class Master | SSTMTML2 -> SGMCLS | Many-to-one (by class) | The subfile is the enrolment rows of the entered class. |
| R-005 | Student Class Enrolment | Student Master | SSTMTML2 -> SSTMSX | Many-to-one, read-only | Name refresh; missing master row uses the enrolment name. |
| R-006 | Student Class Enrolment | Household Phone List | SSTMTML2 -> SSTHHYL1 | Many-to-one, runtime fallback | First valid +65 household entry when the own number is unusable. |
| R-007 | Student Exclusion Flag | Student Class Enrolment | SSTMST -> (row filter) | Application filter | Found -- unselectable; purpose Unable to determine from source code. |
| R-008 | Class Schedule | Teacher Master | SGMCLJ -> STCMSX | Many-to-one, read-only | Header teacher name. |
| R-009 | SMS Template | Work Staging | MKTSMT -> WRKFIL | One-to-many (runtime) | Template 3 supplies the wording; one message per selected student. |
| R-010 | Inventory Calendar | Replacement date check | INVCAL | Existence check | Date must exist; its day code drives the day name. |
| R-011 | School Operation Day | School Operation Detail | SGMOPN -> SGMOPD | One-to-many (by school + day) | The hours check walks days and tests the time against the slots. |
| R-012 | SMS Options | Student count gate | OPTIONE (0183) | Application gate | Selectable count must not exceed the balance. |
| R-013 | Student Class Enrolment | Work Staging | SSTMTML2 -> WRKLBL/WRKFIL | One-to-one (per selected student) | Each 'X' row produces one metadata and one message record. |
| R-014 | Class Master | System Control | -- | n/a (screen header) | Header/footer text read once at startup. |
| R-015 | Class Master | School SMS Contact | SGMCLS -> MKTSTE | Many-to-many (by school), read-only | On every Enter, GETPHN reads the school's contacts; a single 'S'-type contact auto-fills the contact fields. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Two-tier listing | Class validation (chain) first; the enrolment listing (SETLL by class) and all downstream logic exist only after it passes. |
| Enrolment-window filter | A student is listed only while the enrolment period covers today (end before today or = start skips; start after today skips, 250815). |
| Phone resolution order | Students below the household age limit go straight to the household list; otherwise own mobile (+65, CHKMBL) first; otherwise the household list in stored order, first valid +65 entry wins; the "From" column records the source. |
| +65 hard-coding | Both own and household numbers are filtered on the literal '+65' prefix. |
| Hard-coded template | Template 3 with fixed placeholder positions (name 6-49; date/time/phone/store in the body); status must be 'A'. |
| Operation-hours gate | time >= slot start and < slot end for a day record whose validity period covers the date; blank end = open-ended. |
| Balance gate | The selectable count (not the selected count) is checked against the SMS balance at load time. |
| Transient work files | Member per run; created, overridden, zeroed; leftovers from an interrupted run are deleted at the next start. |
| No permanent writes | Apart from the work files, the module writes nothing. |

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | None of the 21 file sources is staged; all field types inferred from usage. | Layouts and keys must be recovered from the live system |
| SMS chain not staged | SST895, SST862, SST509, CHKMBL are actively called but not staged. | Transmission, logging, contact selection, age computation, and phone validation cannot be rebuilt from staging alone |
| SSTMST purpose unknown | The unselectable flag depends on a file with no documented purpose. | Business must confirm the intended use |
| No referential integrity | All relationships are application-enforced. | Data integrity risk |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1, program 'SST863' | Program ends silently, no screen |
| V-002 | SCRN1 | SMS template | Template 3 exists and status 'A' | Error line (entry 1 / entry 18 text), redisplay |
| V-003 | SCRN1 | Class Number (every Enter) | Not zero, exists in SGMCLS | "Please enter a valid class number." / "Class # nnn does not exist !" |
| V-004 | SCRN1 | Class Number (school differs from default) | SGM527 authorises the user for the class school | "You are not authorised to send sms for this class." |
| V-005 | SCRN1 | Replacement Date | Not blank | "Replacement Date must not be blank !" |
| V-006 | SCRN1 | Replacement Date | Valid calendar date (SGM525) | "Replacement Date must be in DDMMYYYY format." |
| V-007 | SCRN1 | Replacement Date | Within allowed year range (DAT506) | Message supplied by DAT506 |
| V-008 | SCRN1 | Replacement Date | On or after system date | "Class Replacement Date must be >= System Date." |
| V-009 | SCRN1 | Replacement Date | On or after class actual start date | "Class Replacement Date must be >= Class Actual Start Date." |
| V-010 | SCRN1 | Replacement Date | Day found in INVCAL with valid TBLF04 'SZDAYC' entry | "Class replacement date not found in inventory calendar." |
| V-011 | SCRN1 | Replacement Time | Not blank | "Replacement time must not be blank." |
| V-012 | SCRN1 | Replacement Time | 0 < time < 2359 and minutes <= 59 | "Invalid replacement time entered." |
| V-013 | SCRN1 | Replacement Time | Later than current time when date is today | "Time must be > system time, if is replacement date is today." |
| V-014 | SCRN1 | Replacement Time | Within school operation hours (SGMOPN/SGMOPD) | "Replacement lesson time not within operation hour." |
| V-015 | SCRN1 | School Contact # | Not blank after SST862 auto-fill attempt | "Contact phone number not found.Pls check SMS school contact file." |
| V-016 | SCRN1 | Name Appeared in SMS | Not blank after auto-fill attempt | "Store Name is blank, check School Contac# !" |
| V-017 | SCRN1 | Selectable student count | Within SMS balance (OPTIONE 0183) | "SMS bal qty is not sufficient for this class to send message." |
| V-018 | SCRN1 | Selectable student count | At least one student with a usable phone | "There is no record selected for SMS to be sent." |
| V-019 | SCRN2 | Student subfile | At least one listed student | "There is no record in the browse list. Please check." |
| V-020 | SCRN2 | Sel column | Only 'X' or blank allowed | Row cleared, "Pls use 'X' to select student." |
| V-021 | SCRN2 | Selection on Accept | At least one row marked 'X' | "There is no record selected for SMS to be sent." |
| V-022 | Controller | Accept result | Status must be 'OK' | Controller ends without calling the SMS sender |

---

## 11. Business Objects

| Object | Where | Fields | Description |
|---|---|---|---|
| Class Input | SCRN1 | Class Number, Replacement Date, Day Name, Replacement Time, Contact Phone, Contact Name | The user's replacement-lesson specification; revalidated on every Enter |
| Message Template | MKTSMT (template 3) | Prefix (chars 1-5), Name Area (6-49), Body (50-256), Status | Hard-coded source of the SMS wording |
| Composed Message | WMHTXT / MSGTX2 | Date parts, day name, time parts, phone, store name, per-student name slot | Previewed on SCRN1; per-student copies staged on Accept |
| Student Row | SCRN3 subfile | Sel, student number, name, start/end dates, phone, "From" source | One listed enrolment with resolved phone |
| Work Label Record | WRKLBL | Student number, name, phone, class, school, teacher, class start/end times | Staged per selected student for the SMS chain |
| Work Message Record | WRKFIL | Student number (key), SMS text | Staged per selected student |
| SMS Balance | OPTIONE 0183 | Balance quantity | Gate on the selectable student count |
| Operation Hours | SGMOPN/SGMOPD | Day, validity period, slot start/end | Gate on the replacement time |

---

## 12. Database Analysis

| # | File | Access | Key / Positioning | Operations |
|---|---|---|---|---|
| 1 | SGMCLS | Read | Chain by class number | CHAIN |
| 2 | SGMCLJ | Read | SETLL by class number | SETLL / READE |
| 3 | SGMCLJL1 | Read | Chain (teacher resolution) | CHAIN |
| 4 | SGMCCU | Read | Chain by course unit number | CHAIN |
| 5 | SSTMTML2 | Read | SETLL by class number | SETLL / READE (subfile build) |
| 6 | SSTMSX | Read | Chain by student number | CHAIN |
| 7 | SSTMST | Read | Chain by student number | CHAIN (unselectable flag) |
| 8 | SSTHHYL1 | Read | SETLL by household number | SETLL / READE (fallback phone) |
| 9 | STCMSX | Read | Chain by teacher number | CHAIN |
| 10 | MKTSMT | Read | Chain by template number 3 | CHAIN (startup, every Enter) |
| 11 | MKTSTE | Read | SETLL by school number | SETLL / READE (subr. GETPHN, on every Enter) |
| 12 | INVCAL | Read | Chain by century + YYMMDD | CHAIN |
| 13 | SGMOPN | Read | SETLL by school number | SETLL / READE (CHKOPN) |
| 14 | SGMOPD | Read | SETLL by day + day code | SETLL / READE (CHKOPN) |
| 15 | TBLSTR | Read | Chain by store number | CHAIN |
| 16 | OPTIONE | Read | Chain key 0183 | CHAIN (startup) |
| 17 | OPTIONS | Read | Chain key 'CTLQAL' | CHAIN (startup; household age limit used for young-student routing) |
| 18 | MENUCTL | Read | Positional, key 1 | OPEN / CHAIN / CLOSE (startup) |
| 19 | WRKLBL | Read/Write | Unkeyed within member | DELETE at start; WRITER on Accept |
| 20 | WRKLBLL1 | Read | Logical over WRKLBL | SETLL *LOVAL / READ / DELETE (leftover cleanup) |
| 21 | WRKFIL | Read/Write | Keyed by student number (inferred) | DELETE at start; WRITER on Accept |
| 22 | SST863FM | Display | -- | SCRN1 / SCRN2 / SCRN3 / SCRN4 |

Writes are limited to the per-run work members (19-21). No permanent file is updated.

---

## 13. Data Flow

1. Inbound (controller to program): internal user number, default school, message
   source ('By Class #'), message type ('SCH'), reference ('C' = Student), school, and
   two message-text variables.
2. Startup: template 3 text read from MKTSMT into the prefix/name/body work areas; SMS
   balance read from OPTIONE; household age limit read from OPTIONS (used for the
   young-student routing in the subfile build).
3. SCRN1: user input validated against SGMCLS, INVCAL, SGMOPN/SGMOPD, MKTSMT; contact
   values obtained from the school SMS contact file (MKTSTE, active GETPHN read) and,
   when both fields are still blank, from SST862 (external).
4. Message assembly: date parts (DD/MM/YY), day name, time parts (HH:MM), contact phone
   (positions 117-124 of the body), and contact/store name (108-115) are moved into the
   body subfields; WMHTXT = prefix + name slot + body; preview shown.
5. Subfile build: SSTMTML2 rows filtered (enrolment window, SSTMST); names refreshed
   from SSTMSX; phones resolved: the student's age is computed by SST509 from the birth
   date, and students below the household age limit use SSTHHYL1 directly; otherwise
   the own number (SSPAGR) first, then SSTHHYL1 (+65 filter, CHKMBL external).
6. Accept: per selected row, WRKLBL record (student, name, phone, class, school,
   teacher, class start/end times) and WRKFIL record (student key, per-student text =
   prefix + student name + body) are written; status 'OK' returned.
7. Outbound (controller to SST895): message source, type, school, reference, and the
   two message-text variables; SST895 consumes the work files.
8. Cleanup: DLTOVR *ALL; ZAPMBR on all three members.

---

## 14. User Interface Analysis

| Screen | Layout | Fields | Indicators |
|---|---|---|---|
| SCRN1 (input) | 24x80; title "Send SMS To Remind Replacement Lesson"; error line row 20; footer row 21 | Class # (row 9), Replacement Date + day name (row 11), Replacement Time (row 13), School Contact # + Name Appeared in SMS (row 15), message preview row 5 (underlined), note lines 17-18 (pink) | 22 Class #, 23 date, 24 phone, 25 time, 26 name (highlight on error); 62 class entered (Cmd03 active); 81 preview shown |
| SCRN2 (student header) | Class detail block rows 4-8 over subfile control; SFLSIZ 9, SFLPAG 8, ROLLUP(03), OVERLAY | School name, course unit name + description, actual start/end dates, day, start/end times, teacher number + name; message preview row 9 | 51 subfile rows found |
| SCRN3 (student row) | Subfile row | SEL, student number, name, student start date, student end date, phone, "From" source; hidden QSNAME (student name working copy) | 61 row unselectable (SEL forced blank) |
| SCRN4 (footer) | Footer with command labels; error line row 22 | Cmd01 Return, Cmd03 Class Details, Cmd07 Accept (green when rows present) | -- |

Command keys on SCRN1: Cmd01 Return, Cmd02 Search Class #, Cmd03 School Contact #
(active when a class is entered), Cmd05 View Class Detail, Cmd07 (unused on SCRN1).
Pink warning on SCRN1: "all SMS sent will be logged. You are responsible for the
message contents sent."

---

## 15. Reports

The module produces no reports. The display file carries the PRINT keyword, but no
printing of subfile data is performed by the program. (Print behaviour of the print
queue itself: Unable to determine from source code.)

---

## 16. External Interfaces

### 16.1 Programs Called

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST863CL | School User authentication (type 'SCH', MINLVL 1, PRGNM 'SST863') | Available (CTLSRC) |
| MBRGET | SST863CL | Unique work-member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | SST863CL | Create members in WRKLBL and WRKFIL | Available (staged in _SUBPROGRAMS) |
| ADDLFMBR | SST863CL | Create member in WRKLBLL1 | Available (staged in _SUBPROGRAMS) |
| SST863 | SST863CL | Main screen program | This module |
| SST895 | SST863CL | Shared SMS sender (only on status 'OK') | Not found |
| ZAPMBR | SST863CL | Zero work members at exit | Available (staged in _SUBPROGRAMS) |
| SGM602 | SST863 (Cmd02) | Class master search popup | Available (staged, own folder SGM602_Class_Master_Enquiry) |
| SGM601 | SST863 (Cmd05, SCRN2 Cmd03) | Class information detail popup | Available (staged in _SUBPROGRAMS) |
| SST862 | SST863 (Cmd03, auto-fill) | School SMS contact lookup | Not found |
| SGM527 | SST863 | School access authority check | Available (staged in _SUBPROGRAMS) |
| SGM525 | SST863 | Calendar date validation | Available (staged in _SUBPROGRAMS) |
| DAT506 | SST863 | Date year-range validation (own message) | Available (staged in _SUBPROGRAMS) |
| DAT507 | SST863 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| DATE10 | SST863 | Current date with century | Available (CTLSRC) |
| DAT512 | SST863 | Century / YYMMDD split | Available (staged in _SUBPROGRAMS) |
| TBLF04 | SST863 | Shared table lookup ('SZDAYC' day names) | Available (staged in _SUBPROGRAMS) |
| GETALP | SST863 | Numeric to alphabetic (error text) | Available (staged in _SUBPROGRAMS) |
| CHKMBL | SST863 | Mobile number validity check | Not found |
| SST509 | SST863 (per listed student) | Age calculation for the household age-limit routing | Available (staged in _SUBPROGRAMS) |

### 16.2 Message Header Passed to the SMS Chain

| Field | Value | Meaning |
|---|---|---|
| MSGSRC (WMHSRC) | '1 ' | By Class # |
| MSGTYP (WMHTYP) | 'SCH' | From School |
| REFSRC (WMDSRC) | 'C' | Student |
| MSGTX1 / MSGTX2 | Template-derived | Prefix+name-slot / composed body (set on Accept) |

---

## 17. Error Handling

Error messages are held in the in-source ERR table (20 entries of 68 characters,
maintained as the trailing text block of SST863.RPG, lines 1022-1041); "MOVEL ERR,n"
loads entry n onto the current screen's error line. The SRC table (4 entries, lines
1016-1020) holds the "From" labels Student / Father / Mother / Guardian.

| ID | Message Text (as in source) | When Shown |
|---|---|---|
| ERR,1 | "You are not authorised to send sms for this class." | SGM527 rejects the class school. Note: the template-not-found paths also load ERR,1 (see Technical Observations) |
| ERR,2 | "Please enter a valid class number." | Class Number zero/blank |
| ERR,3 | "Class #       does not exist !" | Class not found (number substituted by GETALP) |
| ERR,4 | "There is no record in the browse list. Please check." | No listed students on SCRN2 |
| ERR,5 | "Replacement Date must not be blank !" | Date not entered |
| ERR,6 | "Replacement Date must be in DDMMYYYY format." | SGM525 rejects the date |
| ERR,7 | "Class Replacement Date must be >= System Date." | Date earlier than today |
| ERR,8 | "SMS bal qty is not sufficient for this class to send message." | Selectable count exceeds the balance |
| ERR,9 | "There is no record selected for SMS to be sent." | No selectable student, or no 'X' selected (including Accept) |
| ERR,10 | "Contact phone number not found.Pls check SMS school contact file." | Phone still blank after auto-fill |
| ERR,11 | "Replacement Date must be between actual start and actual end Date." | Declared; referenced only by commented-out code -- not shown in active code |
| ERR,12 | "Replacement time must not be blank." | Time not entered |
| ERR,13 | "Time must be > system time, if is replacement date is today." | Same-day time not after the current time |
| ERR,14 | "Invalid replacement time entered." | Time out of range or minutes > 59 |
| ERR,15 | "Pls use 'X' to select student." | Invalid Sel value on a row |
| ERR,16 | "Class replacement date not found in inventory calendar." | Date not in INVCAL (or day table lookup failed) |
| ERR,17 | "Replacement lesson time not within operation hour." | Time outside operation hours |
| ERR,18 | "Template Message is not active, not allow to send." | Template 3 not active |
| ERR,19 | "Class Replacement Date must be >= Class Actual Start Date." | Date before the class actual start |
| ERR,20 | "Store Name is blank, check School Contac# !" | Name still blank after auto-fill |

The DAT506 year-range message is written by DAT506 itself, not from this table.
Field-highlight indicators accompany the errors (section 14). Controller-level
failures (SGM580) end the program with no message.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 from SST863CL: type 'SCH', MINLVL 1, PRGNM 'SST863' |
| Access level | Hardcoded 1 in the controller |
| Per-school authority | SGM527 only when the class school differs from the user's default school |
| Internal user number | Resolved by SGM580, passed as a parameter |
| Write authority | Per-run work files only; no permanent master updates |
| Failure behaviour | Silent exit to the calling menu |
| Audit note | Screen notice states all SMS are logged; the logging mechanism lives in SST895 (not staged: Unable to determine from source code) |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CLP[SST863CL] --> AUTH[SGM580]
    CLP --> MGET[MBRGET]
    CLP --> A1[ADDMBR WRKLBL]
    CLP --> A2[ADDLFMBR WRKLBLL1]
    CLP --> A3[ADDMBR WRKFIL]
    CLP --> MAIN[SST863]
    CLP --> SEND[SST895]
    CLP --> ZAP[ZAPMBR x3]
    MAIN --> C2[SGM602 on Cmd02]
    MAIN --> C3[SST862 on Cmd03 and auto-fill]
    MAIN --> C5[SGM601 on Cmd05 and SCRN2 Cmd03]
    MAIN --> AUTHZ[SGM527]
    MAIN --> D525[SGM525]
    MAIN --> D506[DAT506]
    MAIN --> D507[DAT507]
    MAIN --> D512[DAT512]
    MAIN --> D10[DATE10]
    MAIN --> T04[TBLF04]
    MAIN --> GALP[GETALP]
    MAIN --> MBL[CHKMBL]
    MAIN --> AGE[SST509 age calc]
    MAIN --> GP[GETPHN school contact lookup]
    MAIN --> LDS[LDSFLE subfile build]
    MAIN --> CHK[CHKOPN operation hours]
    LDS --> AGE
    LDS --> GETH[GETHHY household fallback]
    GETH --> GETT[GETTYP type label]
    LDS --> MBL
    GETH --> MBL
```

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    subgraph ThisModule[This module]
        CLP2[SST863CL]
        MAIN2[SST863]
        DSP[SST863FM]
    end
    subgraph SMSChain[SMS chain]
        S895[SST895 sender]
        S862[SST862 contact lookup]
        CMBL[CHKMBL mobile check]
    end
    subgraph Auth[Authentication]
        S580[SGM580]
        S527[SGM527]
    end
    subgraph Utility[Shared utilities]
        U1[DATE10 / DAT507 / DAT506 / DAT512 / SGM525]
        U2[TBLF04 / GETALP]
        U3[MBRGET / ADDMBR / ADDLFMBR / ZAPMBR]
    end
    subgraph Lookups[Lookups]
        L1[SGM601 detail]
        L2[SGM602 search]
    end
    CLP2 --> S580
    CLP2 --> U3
    CLP2 --> MAIN2
    CLP2 --> S895
    MAIN2 --> DSP
    MAIN2 --> S862
    MAIN2 --> CMBL
    MAIN2 --> S527
    MAIN2 --> U1
    MAIN2 --> U2
    MAIN2 --> L1
    MAIN2 --> L2
    S895 -. reads .- WFIL[WRKLBL / WRKLBLL1 / WRKFIL]
    MAIN2 --> WFIL
```

Solid arrows = calls; dotted arrow = work-file consumption by the SMS sender
(inferred from the staging pattern; SST895 not staged: Unable to determine from source
code).

---

## 21. Logical Architecture

- **Presentation:** fixed 24x80 display file, two user screens (input/preview, student
  subfile) plus footer; field highlighting by error indicator; message preview before
  selection.
- **Application:** single OPG RPG program; command-driven screens; one startup phase
  (work cleanup, template, balance); one validation phase (SCRN1 Enter chain); one
  listing phase (LDSFLE with per-row phone resolution); one staging phase (Accept).
  External behaviour is delegated to shared programs (auth, lookups, validation, SMS).
- **Data:** read-only masters plus two transient multi-member work files that carry the
  run's result to the SMS chain; no permanent writes.
- **Boundary:** the module's own code ends at the staging write and the 'OK' status;
  transmission, logging, and delivery handling belong to SST895 (not staged).

---

## 22. Diagram Index

| Figure | Subject | File | Mermaid Source |
|---|---|---|---|
| fig1 | Process flow | `diagrams/fig1_process_flow.jpg` | Section 5.2 |
| fig2 | Component dependency | `diagrams/fig2_component_graph.jpg` | Section 20 |
| fig3 | Call hierarchy | `diagrams/fig3_call_hierarchy.jpg` | Section 19 |
| fig4 | ERD | `diagrams/fig4_erd.jpg` | Section 9A.2 |

All four diagrams are to be rendered separately from the Mermaid source blocks above
(see BOB_WORKFLOW.md for the rendering procedure).

---

## 23. Technical Observations

1. **ERR,1 text reuse on the template-missing path.** The template-not-found handlers
   (lines 218 and 470) load ERR,1, whose text is "You are not authorised to send sms
   for this class." A missing template therefore displays an authorisation message.
   The not-active case (ERR,18) has the correct text.
2. **ERR,11 is declared but unused.** "Replacement Date must be between actual start
   and actual end Date." is only referenced by the commented-out check (lines 352-357);
   the active checks are the not-past (ERR,7) and not-before-class-start (ERR,19) rules.
3. **ENDHHY jump resolves (verified active).** Line 991 `GOTO ENDHHY` targets the
   `ENDHHY TAG` on line 997, which is active code (column 7 is a blank; the 25112C
   change marker occupies columns 1-5). The jump therefore resolves to a real tag and
   no transcription artifact is present in the staged source.
4. **SST509 age call is active (lines 772-777).** When the student's birth date is not
   zero, the program calls SST509 with the birth date, the system date, and the age
   result. The 12124/| change markers on these lines occupy columns 1-5; column 7 is a
   blank, so the call and all three PARM lines are active code.
5. **Age-limit routing is active (lines 780-783).** The OPTIONS key 'CTLQAL' field 52
   value read at startup (WAGEL) is compared with the SST509-computed student age; a
   younger student is marked unselectable and routed directly to the household phone
   loop, and becomes selectable only if a valid +65 household number is found.
6. **MKTSTE is read in active code.** The GETPHN subroutine (lines 853-871) is called
   on every Enter (line 435) and reads MKTSTE by school number (SETLL/READE); the
   commented block (lines 873-891) is an older CHAIN-based variant of the same lookup
   and is the only commented-out GETPHN.
7. **In-source message maintenance.** The ERR and SRC text blocks are maintained as the
   trailing lines of the source (ERR: 20 x 68 at lines 1022-1041; SRC: 4 x 68 at lines
   1016-1020); changing any message requires a recompile.
8. **Fixed template geometry.** The split of template 3 into prefix (1-5), name area
   (6-49), and body (50-256), and the in-body positions for the date parts, day, time
   parts, phone (117-124), and store name (108-115), are hard-coded; the template text
   must be maintained to match.
9. **Commented-out code** (column 7 '*'; the staged file has 267 such lines and no
   column 7 '-' comments) includes: the between-start/end date check (352-357), the
   older GETPHN variant (CHAIN MKTSTE by school and phone, 873-891), the old *STHHD
   household read (826-828), the old WFIRST-gated contact structure (434, 451, 453),
   and old template-6 / message-assembly lines (187, 466-467, 475-480, 500, 510-514).
   All are noted here per the documentation standard; none is active. Lines carrying
   change markers in columns 1-5 (e.g. 772-783, 997) have a blank column 7 and are
   active code.

---

## Appendix A: Dependency Inventory

### Programs

| Dependency | Role | Availability |
|---|---|---|
| SGM580 | School User authentication gate | Available (CTLSRC) |
| MBRGET | Work-member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Work-member creation | Available (staged in _SUBPROGRAMS) |
| ADDLFMBR | Logical work-member creation | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | Work-member zeroing | Available (staged in _SUBPROGRAMS) |
| SST895 | Shared SMS sender | Not found |
| SGM602 | Class master search popup | Available (staged, own folder SGM602_Class_Master_Enquiry) |
| SGM601 | Class information detail popup | Available (staged in _SUBPROGRAMS) |
| SST862 | School SMS contact lookup | Not found |
| SGM527 | School access authority check | Available (staged in _SUBPROGRAMS) |
| SGM525 | Calendar date validation | Available (staged in _SUBPROGRAMS) |
| DAT506 | Date year-range validation | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| DATE10 | Current date with century | Available (CTLSRC) |
| DAT512 | Century / YYMMDD split | Available (staged in _SUBPROGRAMS) |
| TBLF04 | Shared table lookup | Available (staged in _SUBPROGRAMS) |
| GETALP | Numeric to alphabetic | Available (staged in _SUBPROGRAMS) |
| CHKMBL | Mobile number validity check | Not found |
| SST509 | Age calculation (active call, per listed student) | Available (staged in _SUBPROGRAMS) |

### Physical / Display Files

| File | Role | Definition Staged? |
|---|---|---|
| SGMCLS | Class master | No |
| SGMCLJ / SGMCLJL1 | Class schedule (and logical) | No |
| SGMCCU | Course unit | No |
| SSTMTML2 | Student class enrolment (listing source) | No |
| SSTMSX | Student master | No |
| SSTMST | Student exclusion flag (purpose not provable) | No |
| SSTHHYL1 | Household phone list | No |
| STCMSX | Teacher master | No |
| MKTSMT | SMS template | No |
| MKTSTE | School SMS contact (read by the active GETPHN lookup) | No |
| INVCAL | Inventory calendar | No |
| SGMOPN / SGMOPD | School operation hours | No |
| TBLSTR | School (store) master | No (shared; TBLSTR.pf is staged for other modules) |
| OPTIONE / OPTIONS | SMS balance / age limit | No |
| MENUCTL | System control | No (shared; MENUCTL.pf is staged for other modules) |
| WRKLBL / WRKLBLL1 / WRKFIL | Per-run work files | No |
| SST863FM | Display file | Yes (staged) |

### Not-Found Dependencies

SST862, SST895, and CHKMBL are actively called but their sources are not staged and
were not found in the staged _SUBPROGRAMS inventory. Their behaviour (contact
selection, transmission and logging, phone validation) is Unable to determine from
source code.

---

## Appendix B: Modification History

Commented change markers found in the staged source (dates as written in the comments):

| Date Marker | Change | Location |
|---|---|---|
| 110810 | SMS template number changed from 6 to 3 | Line 184 area (WMTNUM) |
| 021213 | School name prefixed into the store-name slot because the sender identifier changed to the sender number | Message assembly (TSCHM) |
| 12124 | SSTMST chain added: found student is not selectable | Lines 765-769 |
| 250815 | Skip future-start-date students (enrolment start after system date) | Lines 735-743 (LDSFLE) |
| 25112 | Old household-master (*STHHD) read commented out | Household fallback area |
| 251122 | Household read changed to SSTHHYL1; GOTO ENDHHY / ENDSR restructuring (tag line verified active -- see Technical Observation 3) | Lines 958-998 |

Commented-out code (column 7 '*') noted per the documentation standard:
between-start/end date check (lines 352-357), older GETPHN variant (CHAIN MKTSTE, lines
873-891), old *STHHD household read (lines 826-828), old WFIRST-gated contact structure
(lines 434, 451, 453), old template-6 / message-assembly lines (187, 466-467, 475-480,
500, 510-514). No active behaviour derives from these blocks. The SST509 age call and
age-limit branch (lines 772-783) and the ENDHHY TAG (line 997) carry change markers in
columns 1-5 but a blank column 7, and are active code.

---

*End of SST863 Complete Functional Specification (Business View v2.0)*
*All rules, screens, and field usage traced to local staged source: SST863.RPG (1041 lines), SST863CL.CLP (53 lines), SST863FM.DSPF (214 lines)*
*Document standard: Business View v2 | December 2026*



