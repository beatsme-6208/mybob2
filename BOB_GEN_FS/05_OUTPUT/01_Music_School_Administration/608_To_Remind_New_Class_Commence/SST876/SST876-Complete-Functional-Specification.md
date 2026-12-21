# SST876 -- To Remind New Class Commence
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 of this document |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 of this document |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 of this document |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.15 of this document (and Section 9A) |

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
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

The To Remind New Class Commence module (S608, controller SST876CL, screen program
SST876) sends an SMS reminder about an upcoming class commencement to the
students/parents/guardians of a class. The message is always built from the fixed SMS
message template number 7 (hard-coded), personalised per student with the student's
name, the class's course unit, the commencement date and time (defaulted from the class
and its schedules, then adjustable by the user but validated on every Enter, see
BR-007), and the school SMS contact number.

The flow is: authorisation gate (SGM580, School User type 'SCH', minimum level 1) ->
per-session work-file member preparation -> screen 1 (class selection, date/time,
school contact, message preview) -> screen 2 (student selection subfile with per-student
mobile resolution) -> Accept writes one detail row (WRKLBL) and one personalised
message row (WRKFIL) per selected student -> controller calls the SMS
sending/logging program (SST895, not staged) -> cleanup (DLTOVR + ZAPMBR).

### 1.1 Source Files Analyzed

| File | Lines | Staged Path |
|---|---|---|
| SST876CL.CLP | 53 | 01_SOURCE_FILE\SST876CL_To_Remind_New_Class_Commence\SST876CL.CLP |
| SST876.RPG | 1073 | 01_SOURCE_FILE\SST876CL_To_Remind_New_Class_Commence\SST876.RPG |
| SST876FM.DSPF | 216 | 01_SOURCE_FILE\SST876CL_To_Remind_New_Class_Commence\SST876FM.DSPF |

### 1.2 Scope

In scope: the CLP controller, the main RPG program (both screens and all active
subroutines), and the display file. Out of scope / not staged: SST895 (SMS
sending/logging), SST862 (school contact selection), CHKMBL (mobile format check), and
all physical file definitions; the behaviour of those programs and file layouts beyond
the fields used by this module is marked "Unable to determine from source code."

---

## 2. Program Overview

### 2.1 SST876CL.CLP -- Controller (53 lines)

OPM CL program. Sequence:

1. Declare message variables (&MSGSRC 6, &MSGTYP 3, &REFSRC 1, &SCH 3 0, &MSGTX1 256,
   &MSGTX2 203), &MINLVL=1, &INNBR=0, &PRGNM='SST876'.
2. RTVUSRPRF RTNUSRPRF(&ASUSR).
3. CALL SGM580 PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL).
   If &CANCOD is not 'OK', go to ENDALL (silent exit).
4. START label: CALL MBRGET PARM(&MBR1); CALL ADDMBR PARM('WRKLBL' &MBR1); CALL
   ADDLFMBR PARM('WRKLBLL1' 'WRKLBL' &MBR1); CALL ADDMBR PARM('WRKFIL' &MBR1);
   OVRDBF WRKLBL / WRKLBLL1 / WRKFIL to &MBR1, SHARE(*YES).
5. CALL SST876 PARM(&INNBR &STRNUM &MSGSRC &MSGTYP &REFSRC &SCH &MSGTX1 &MSGTX2 &CANCOD).
   If &CANCOD is not 'OK', go to END (skip the send).
6. CALL SST895 PARM(&MSGSRC &MSGTYP &SCH &REFSRC &MSGTX1 &MSGTX2).
7. END label: DLTOVR FILE(*ALL); CALL ZAPMBR ('WRKLBLL1' &MBR1); CALL ZAPMBR
   ('WRKLBL' &MBR1); CALL ZAPMBR ('WRKFIL' &MBR1).

### 2.2 SST876.RPG -- Main Program (1073 lines)

OPM RPG, fixed format. Header (column 7 comments): program written 07/01/2010 (TeeCH),
"Send Message to remind class commencement for future date class only"; change history
11/08/2010 (add work file WRKFIL, split message text variables), 01/10/2012 (allow user
to change commencement date), 24/10/2012 (new text - purchase books), 02/12/2013 (YAMAHA
in front of school name since sender name changed to sender number), 25/11/2022 (read
household phone number from the household phone list instead of the old household
master), 17/12/2024 (change message text). Header note: "Hard code message template
number 7".

File specifications: SST876FMCF (workstation display, KINFDS INFDS, plus subfile
control SCRN3), MENUCTL, OPTIONE, OPTIONS (added 24/10/2017), TBLSTR, INVCAL, SGMOPN,
SGMOPD, SGMCLS, SGMCLJ (+ logical SGMCLJL1), SGMCCU, SSTMSX, SSTMST, *STHHD (COMMENTED
OUT, 25/11/2022), SSTHHYL1, STCMSX, SSTMTML2, MKTSMT, MKTSTE, WRKLBLL1 (update),
WRKFIL (update).

Interface (PLIST, 9 parameters; the former 160-character message-text parameter is
commented out and replaced by the two parts below):

| # | Parameter | Length | Meaning |
|---|---|---|---|
| 1 | INUSR# | 50 | Internal user number (from SGM580) |
| 2 | INSTR# | 30 | User's default school number (from SGM580) |
| 3 | WMHSRC | 6 | Message source code (set to '1 ' = By Class #) |
| 4 | WMHTYP | 3 | Message type (set to 'SCH' = from school) |
| 5 | WMDSRC | 1 | Source type (set to 'C' = customer/student) |
| 6 | OUTSTR | 30 | Sending school (set to the class's school) |
| 7 | WMHTX1 | 256 | Message text part 1 (assembled, returned) |
| 8 | WMHTX2 | 203 | Message text part 2 (assembled, returned) |
| 9 | CANCOD | 2 | Status: 'OK' = accept and send, 'NK' = aborted |

Subroutines (all active): GETALP (numeric to alpha for error display), CHKOPN (checks
the commencement time against the school's operation hours; called from the date/time
validation at line 465), INTDTL (initialise subfile row fields), GETHHY (household
phone fallback), GETTYP (household contact-type to display code), GETCRS (course unit
description), LDSFLE (load the student subfile), GETPHN (school SMS contact auto-fill
from MKTSTE when the school has exactly one 'S' contact; an earlier implementation of
this subroutine is preserved in the source as a commented-out block, lines 881-899).

### 2.3 SST876FM.DSPF -- Display File (216 lines)

DSPSIZ(24 80 *DS3), MSGLOC(24), PRINT attribute. Record formats:

- **SCRN1** (control): CF01, CF07, CF02, CF03 (indicator 62), CF05 (indicator 62),
  KEEP, BLINK. Fields: system name, date, time, error line (68 chars, red), footer,
  message preview (380 chars, row 5), Class # (8 numeric, input, indicators 22),
  Commencement Date (8 numeric DDMMYYYY, input, indicator 23), day-of-week display
  (35 chars, row 13), School Contact# (20 chars, indicator 24), Commencement Time
  (4 numeric HHMM, input, indicator 25), Name Appeared in SMS (8 chars, indicators
  24/26), course unit description (40 chars). Command keys: Cmd01 Return, Cmd02
  Search Class #, Cmd03 School Contact# (with class), Cmd05 View Class Detail (with
  class), Cmd07 Accept.
- **SCRN3** (subfile rows): KEEP. Fields: Sel (1 char, CHECK(ER), protected styling
  when non-selectable), Student # (8), Student Name (25), Start Date (8), hidden raw
  start date, End Date (8), hidden raw end date, Mobile # (10, red), phone source
  (8), hidden student name (44).
- **SCRN2** (subfile control, SFLCTL SCRN3): SFLSIZ 0008, SFLPAG 0007, CF01, CF07
  (indicator 51), CF03, KEEP, BLINK, OVERLAY, ROLLUP(03) (indicator 55 off), SFLDSP
  (indicators 50/51), SFLCLR (indicator 50), SFLRCDNBR, SFLCSRRRN. Header fields:
  system name, date/time, Class Number (8), school name (30), course unit code (8) and
  description (40), Actual Comm Date and Actual End Date (8 each), Day (3), Start/End
  Time (6 each, '  :  :  '), Teacher # (5) and name (40), message preview (380, row
  9).
- **SCRN4** (overlay): KEEP. Fields: footer, Cmd01 Return, Cmd07 Accept (indicator
  51), Cmd03 Class Details, "Roll Keys to Page" hint, error line (row 22).

---

## 3. Functional Specification

### 3.1 Controller Processing (SST876CL)

- Authentication: the controller retrieves the IBM i user profile and calls SGM580 with
  program type 'SCH', minimum level 1, and program name 'SST876'. On failure it ends
  silently (ENDALL) without any message. On success SGM580 returns the internal user
  number (&INNBR), the user's access level (&USRLVL), and the user's default school
  (&STRNUM); the controller also carries a sending-school variable (&SCH, 3 0) that
  SST876 fills in and that is passed to SST895.
- Work-file preparation: MBRGET returns a member name; the controller creates that
  member in WRKLBL (ADDMBR), in the logical WRKLBLL1 (ADDLFMBR over WRKLBL), and in
  WRKFIL (ADDMBR), and overrides all three to that member (OVRDBF SHARE(*YES)).
- Main call: SST876 is called with the 9 parameters of Section 2.2.
- Send: only if SST876 returned 'OK', the controller calls SST895 with the message
  source, message type, sending school, source type, and the two message text parts.
- Cleanup (always, on both the send and the abort path): DLTOVR FILE(*ALL) removes all
  overrides, then ZAPMBR zeroes the three work members.

### 3.2 Screen 1 -- Class, Date/Time, Contact, Preview (SCRN1)

Initialisation: status and message variables blanked; message source '1 ' (By Class #),
message type 'SCH', source type 'C'; the system header/footer is read from MENUCTL; the
remaining SMS balance is read from OPTIONE (chain key 0183, 0 when the file has no
row); an age-limit value is read from OPTIONS (chain key 8220, 0 when the file has no
row) and later gates the household phone fallback (BR-012); the current date is obtained
(DATE10) and converted to year-month-day (DAT507), from which the current year-month is
derived; any rows left in the session files WRKLBLL1/WRKFIL from a previous run are
deleted; SMS template 7 is read (MKTSMT) and its text loaded into the preview and the
template-slot fields.

On each screen pass:

1. Cmd01 (Return): status 'NK', end.
2. Template check: template 7 must exist (else error 1) and be active, status 'A'
   (else error 18).
3. Cmd02 (Search Class #): SGM602 opens scoped to the user's default school; a returned
   class number fills the Class # field.
4. Class validation: the class number must not be blank (error 2) and must exist in
   SGMCLS (error 3, with the entered number formatted as characters in the message).
5. Cross-school authority: if the class's school differs from the user's default
   school, SGM527 must authorise the user for the class's school (else error 1).
6. Defaults: the Commencement Date defaults to the class's actual commencement date
   (converted to day/month/year). The Commencement Time defaults from the class
   schedule (SGMCLJ): the first row whose month range covers the current month (rows
   with start = end are skipped; a blank end date is open-ended); if none, the latest
   schedule row (SGMCLJL1) supplies the time; if the class has no schedule row at all,
   error 12. The user may then change date and time freely, but the values are
   validated on every Enter (step 7).
7. Date/time validation (BR-007, lines 353-470): the entered date must be a valid
   calendar date (SGM525, error 6), within the allowed year range (DAT506), present in
   the inventory calendar (INVCAL, error 16, which also resolves the day-of-week
   name/code shown on screen and in the message), and >= the system date (error 7),
   as must the class's actual commencement date ("new classes only", error 7); the
   time must not be blank (error 22), must be 0000-2359 with minutes <= 59 (error
   14), must be after the current time when the date is today (error 13), and must
   fall within a school operation-hours slot for that day (CHKOPN, error 23). Any
   failure redisplayes the screen with the relevant field highlighted.
8. Cmd03 (School Contact#, with class): SST862 opens for the class's school; a returned
   phone and name fill the contact fields. Independently of Cmd03, the contact is
   auto-filled by GETPHN when the school has exactly one 'S'-type SMS contact in
   MKTSTE. If the contact is still blank afterwards, SST862 is offered automatically;
   then a blank phone is error 10 and a blank name is error 20.
9. Cmd05 (View Class Detail, with class): SGM601 opens for the class.
10. Message preview: the two text parts are assembled from template 7 (Section 13) and
    the preview box shows part 1 followed by part 2.
11. Student subfile load (LDSFLE, Section 3.4): the class's enrolments are listed with
    per-student phone resolution; the selectable count is compared with the SMS balance
    (error 8) and a zero count is error 9.
12. Cmd07 (Accept): the class context (school name, course unit, actual start/end
    dates, today's lesson day/times/teacher with the latest-schedule fallback) is
    resolved and the student selection screen (SCRN2/SCRN3/SCRN4) opens.

### 3.3 Screen 2 -- Student Selection (SCRN2/SCRN3/SCRN4)

The subfile shows up to 8 rows per page (7 visible). On each pass:

1. Cmd01 (Return): back to screen 1.
2. Cmd03 (Class Details): SGM601 opens for the class; the subfile is redisplayed.
3. An empty list is error 4; zero selectable students is error 9.
4. Sel validation: only 'X' or blank is accepted; other values are cleared with error
   15.
5. Cmd07 (Accept) with at least one 'X': for each selected row the program writes a
   WRKLBL detail row (student number, name, mobile number, class number, sending
   school, teacher name, lesson start/end times) and a WRKFIL message row keyed by
   student number (message part 1 with that student's own name in the name slot;
   message part 2 with the school contact phone), then sets status 'OK' and ends.
   With no 'X' rows, error 9 is shown and the screen stays.

### 3.4 Subroutines

- **LDSFLE (load student subfile):** clears the subfile, then reads SSTMTML2 positioned
  at the class number. Rows where enrolment start = enrolment end, the end date is not
  blank, and the end date is before today are skipped. For each row: the student name
  is resolved (SSTMSX) and the student profile (SSTMST) is chained; the per-row
  processing (and the row itself) happens only when the profile is found, so an
  enrolment without a profile record does not reach the subfile. The age is calculated
  when a birth date is present (SST509; 0 otherwise) and is used: when the age is
  below the age limit read from OPTIONS, the student's own number is bypassed and the
  household phone list is used instead (lines 802-805). Otherwise phone resolution is:
  the student's own mobile (SSPAGR) when present and valid per CHKMBL, else the first
  valid household phone (GETHHY). Rows without a usable number are marked
  non-selectable (Sel forced blank, protected styling). The row is appended to the
  subfile with the enrolment dates converted to day/month/year.
- **GETHHY (household phone fallback):** reads SSTHHYL1 by household number with the
  active flag 'Y'. Each phone must start with '+'; a '+65' prefix is normalised to the
  local format; the number is validated with CHKMBL; the first valid number is used and
  the contact type is resolved (GETTYP: 'F'/'M'/'G' to the displayed source code).
  Phones not in +65 format are skipped to the next household phone. (An older
  household-master lookup against *STHHD is commented out, replaced 25/11/2022.)
- **GETCRS (course unit description):** chains SGMCCU by the class's course unit
  number and fills the course unit description (message slot and display).
- **GETALP:** converts the entered class number to characters for the error-3 message.
- **INTDTL:** initialises the subfile row fields.
- **GETTYP:** maps the household phone contact-type flag to the displayed source code.
- **CHKOPN:** checks the commencement date/time against the school's operation hours:
  reads the SGMOPN operation periods by school number (a zero end date is treated as
  open-ended) and, for the period whose validity range (start/end dates) covers the
  date, reads the SGMOPD time slots keyed by school and day code; the time is inside
  the operation hours when it is >= the slot start time and < the slot end time
  (indicator 86 set). Called from the date/time validation (line 465); a miss raises
  error 23.
- **GETPHN:** school SMS contact auto-fill from MKTSTE. Reads the school's contact
  rows (SETLL/READ by school number) and counts the rows with contact type 'S'; when
  exactly one such contact exists, its phone and name are filled into the contact
  fields. Called from the screen 1 contact validation (line 473). An earlier
  implementation of this subroutine (chain by school number plus phone, or by name
  keylist) is preserved in the source as a commented-out block (lines 881-899,
  marker 11080). The MKTSTE file specification is active.

---

## 4. Logical Application Structure

```
SST876CL (CL controller)
 |-- SGM580 .............. auth gate (type SCH, min level 1, program SST876)
 |-- MBRGET / ADDMBR / ADDLFMBR ... per-run work member creation
 |-- OVRDBF x3 ........... override WRKLBL, WRKLBLL1, WRKFIL
 |-- SST876 .............. main screen program
 |    |-- Screen 1 (SCRN1): class, date/time, contact, preview
 |    |    |-- SGM602 (Cmd02 class search), SST862 (Cmd03/auto contact),
 |    |    |    SGM601 (Cmd05 detail), SGM527 (cross-school authority)
 |    |    |-- DATE10, DAT507 (date utilities)
 |    |    +-- LDSFLE: SSTMTML2 + SSTMSX + SSTMST + SST509 + CHKMBL
 |    |         + GETHHY: SSTHHYL1 + GETTYP
 |    +-- Screen 2 (SCRN2/SCRN3/SCRN4): student selection
 |         |-- SGM601 (Cmd03 detail)
 |         +-- Accept: WRITER WRKLBL, WRITER WRKFIL per selected student
 |-- SST895 .............. SMS send/log (on OK only)  [not staged]
 +-- DLTOVR *ALL, ZAPMBR x3  ... cleanup
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects menu S608. SST876CL performs the SGM580 School User check (type
   'SCH', minimum level 1, program 'SST876'). On failure it ends silently.
2. On success the controller creates the per-run work members (MBRGET, ADDMBR,
   ADDLFMBR) and overrides WRKLBL, WRKLBLL1, WRKFIL, then calls SST876.
3. SST876 initialises (header, SMS balance, current date, template 7, clear any
   leftover work rows) and opens screen 1.
4. The user enters or searches a class (SGM602). The class must exist; a
   cross-school class additionally needs SGM527 authority. Defaults for the
   commencement date/time are derived from the class and its schedules; the user may
   change them, but every Enter re-validates the values (format, year range, calendar
   existence, new-classes-only, future date, time range, same-day time, operation
   hours; BR-007). The school contact (phone plus name) must exist (auto-filled by
   GETPHN for a single contact, otherwise SST862 offered).
5. The message preview is assembled from template 7. The student subfile is loaded
   (enrolments with per-student phone resolution: own mobile, then household +65
   phones). The selectable count is checked against the SMS balance and for
   non-zeroness.
6. Cmd07 on screen 1 resolves the class context (school, course unit, actual dates,
   today's lesson day/times/teacher, latest-schedule fallback) and opens screen 2.
7. On screen 2 the user marks rows 'X' and presses Cmd07: one WRKLBL detail row and
   one WRKFIL message row are written per selected student and status 'OK' is set.
8. The controller calls SST895 (send/log) because the status is 'OK', then removes the
   overrides and zeroes the three work members. Cmd01 at any point yields status 'NK'
   (or returns to screen 1), so SST895 is never called.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: To Remind New Class Commence] --> B{SGM580 check: type SCH, minimum level 1, program SST876}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Create session work-file members MBRGET/ADDMBR, override WRKLBL, WRKLBLL1, WRKFIL]
    D --> E[SST876: load SMS template 7, resolve user number and default school, current month]
    E --> F[SCRN1: class #, commencement date/time, school contact, message preview]
    F --> G{User action}
    G -- Cmd01 Return --> H[Status NK, no send, controller cleanup]
    G -- Cmd02 Search Class --> I[SGM602 class search scoped to default school] --> F
    G -- Cmd03 or Cmd05 with class --> J[SST862 contact select / SGM601 class detail] --> F
    G -- Enter --> K{Class # present and exists?}
    K -- no --> L[Error 2 or 3, redisplay] --> F
    K -- yes --> M{Class in default school, or user authorised via SGM527?}
    M -- no --> N[Error 1: not authorised for this class] --> F
    M -- yes --> O[Defaults: commencement date from class, time from current-month schedule, fallback latest schedule]
    O --> P1{Date and time pass the format, calendar, range, and operation-hours checks?}
    P1 -- no --> Q1[Error 6, 7, 13, 14, 16, 22, or 23, relevant field highlighted, redisplay] --> F
    P1 -- yes --> P{Template 7 found and active?}
    P -- no --> Q[Error 1 or 18, redisplay] --> F
    P -- yes --> R{School contact phone and name present?}
    R -- no --> S[SST862 contact select, then error 10 or 20 if still missing] --> F
    R -- yes --> T[Build message preview, load student subfile with phone resolution]
    T --> U{Selectable students within SMS balance, and at least one?}
    U -- no --> V[Error 8 balance or 9 no student] --> F
    U -- yes --> W{Cmd07 Accept on screen 1?}
    W -- no --> F
    W -- yes --> X[SCRN2: student selection subfile with class context]
    X -- Cmd01 --> F
    X -- Cmd03 --> Y[SGM601 class detail] --> X
    X -- Enter or Cmd07 --> Z{Sel values only X or blank, list not empty, at least one X?}
    Z -- no --> AA[Error 4, 9, or 15, redisplay] --> X
    Z -- yes and Cmd07 --> AB[Per selected student: WRKLBL detail row + WRKFIL message row, status OK]
    AB --> AC{Controller: status OK?}
    AC -- no --> H
    AC -- yes --> AD[CALL SST895 with message header and texts, then remove overrides and zero work members]
```

---

## 6. Decision Logic

| # | Decision | Condition (business terms) | True | False |
|---|---|---|---|---|
| D1 | Entry authorisation | SGM580 returns OK (School User, level >= 1) | continue to work-file setup | silent exit |
| D2 | Send after main program | status returned by SST876 is 'OK' | call SST895 | skip send, cleanup only |
| D3 | Class school check | class school differs from user's default school | SGM527 authority check required | no further check |
| D4 | Cross-school authority | SGM527 returns 'Y' | accept class | error 1 |
| D5 | Class exists | class found in SGMCLS | continue | error 3 |
| D6 | Current-month schedule row | a schedule row's month range covers the current month (start = end rows skipped, blank end open) | time default from that row | fallback: latest schedule row; none at all -> error 12 |
| D7 | Template available | template 7 found | must be active | error 1 |
| D8 | Template active | status 'A' | continue | error 18 |
| D9 | Contact present | phone and name not blank | continue | SST862 offered, then error 10 / 20 |
| D10 | Balance sufficient | selectable student count <= remaining SMS balance | continue | error 8 |
| D11 | Any selectable student | selectable count > 0 | continue | error 9 |
| D12 | Date format | entered date is a valid calendar date in DDMMYYYY (SGM525) | continue | error 6, date highlighted |
| D13 | Year range | year inside the options from/to year range (DAT506) | continue | DAT506 message, date highlighted |
| D14 | Calendar existence | date found in the inventory calendar (INVCAL) | day-of-week name/code resolved, continue | error 16, date highlighted |
| D15 | New classes only | class actual commencement date >= system date | continue | error 7, date highlighted |
| D16 | Future date | commencement date >= system date | continue | error 7, date highlighted |
| D17 | Time range | time present, 0000-2359, minutes <= 59 | continue | error 22 (blank) / error 14, time highlighted |
| D18 | Same-day time | if commencement date = today, time > current system time | continue | error 13, time highlighted |
| D19 | Operation hours | time inside an SGMOPN period and an SGMOPD slot for that school and day (CHKOPN) | continue | error 23, time highlighted |
| D20 | Student age vs age limit | age (SST509, 0 without birth date) >= age limit from OPTIONS | own number considered | household fallback forced |
| D21 | Student phone (own) | student mobile present and valid per CHKMBL | use it, row selectable | household fallback |
| D22 | Household phone | phone starts with '+' and '+65' (local) and valid per CHKMBL | first valid used, row selectable | next household phone; none -> row not selectable |
| D23 | Sel value | 'X' or blank | ok | cleared, error 15 |
| D24 | Accept payload | at least one 'X' row | write work rows, status 'OK' | error 9 |

---

## 7. State Transitions

| State | Event | Next State | Effect |
|---|---|---|---|
| Menu (outside) | option selected, auth pass | Screen 1 ready | work members created and overridden |
| Menu (outside) | option selected, auth fail | Menu (outside) | silent exit, nothing created |
| Screen 1 | Cmd01 | Aborted | status 'NK'; cleanup |
| Screen 1 | validation error | Screen 1 | error shown, fields highlighted |
| Screen 1 | Cmd02 / Cmd03 / Cmd05 | helper program | return to Screen 1 with filled field |
| Screen 1 | Cmd07 (all checks pass) | Screen 2 | class context resolved, subfile visible |
| Screen 2 | Cmd01 | Screen 1 | selection discarded |
| Screen 2 | Cmd03 | SGM601 | return to Screen 2 |
| Screen 2 | Enter, invalid/empty selection | Screen 2 | error 4 / 9 / 15 |
| Screen 2 | Cmd07 with one or more 'X' | Send handover | WRKLBL/WRKFIL rows written, status 'OK' |
| Send handover | status 'OK' | Cleanup | SST895 called |
| Any abort | -- | Cleanup | overrides removed, work members zeroed |

---

## 8. Business Rules

The complete business rules for this module (also in SST876-Business-Rules-Wiki.md,
Section 4):

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The CL
controller (SST876CL) retrieves the IBM i user profile and calls SGM580 (program type
'SCH', minimum access level 1, program name 'SST876') before launching SST876. If the
check fails, the program ends silently with no message. On success the controller
receives the user's internal user number and default school number, which it passes to
SST876.

Source: SST876CL.CLP lines 28-32.

### BR-002: Access Level Minimum of 1 Required

The minimum access level required to use this module is 1, fixed in the controller
program. It cannot be changed without a source code change and recompile.

Source: SST876CL.CLP line 15 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

### BR-003: Cross-School Class Access Needs Per-School Authority

The class being reminded is normally in the user's own (default) school. If the
selected class belongs to a different school, the shared authority program SGM527 must
confirm that the user is authorised for that school; otherwise the entry is rejected
with "You are not authorised to send sms for this class."

Source: SST876.RPG lines 253-267.

### BR-004: Fixed SMS Message Template Number 7

The SMS text is always built from SMS message template number 7. The template number is
hard-coded (the program header explicitly notes "Hard code message template number 7");
the user cannot choose a different template. The template must exist in the SMS
template master and must carry status 'A' (active); a missing template raises "You are
not authorised to send sms for this class." (error 1, a re-used generic error) and an
inactive template raises "Template Message is not active, not allow to send."

Source: SST876.RPG lines 174-188, 204-219, header lines 16-18.

### BR-005: A Valid Class Number Is Mandatory

The Class # field must not be blank ("Please enter a valid class number.") and the
class must exist in the class master ("Class # <number> does not exist !", with the
entered number formatted as characters in the message). Cmd02 opens the class search
program SGM602 scoped to the user's default school; a returned class number is placed
in the field automatically.

Source: SST876.RPG lines 222-250.

### BR-006: Commencement Date and Time Are Defaulted, Then User-Adjustable

When a class is accepted, the Commencement Date defaults to the class's actual
commencement date and the Commencement Time defaults to the start time of the class
schedule row whose period covers the current month (schedule start month <= current
month <= schedule end month; rows where start equals end are skipped, a blank end date
is treated as open-ended). If no such current schedule row exists, the start time of
the class's latest schedule row is used instead. If the class has no schedule row at
all, "Class Commencement Time is not found, please check the class !" is shown. Since
the 01/10/2012 change, the user may freely change both the date and the time after the
defaults are shown; the changed values are validated on every Enter (BR-007).

Source: SST876.RPG lines 274-330.

### BR-007: Commencement Date and Time Must Pass Format, Calendar, Range, and Operation-Hours Checks

On every screen 1 pass in which a valid class has been entered, the entered
Commencement Date and Commencement Time are validated before the message is assembled
and before Accept can be taken (lines 353-470, active code). The checks run in this
order:

1. The date is converted from day/month/year to year-month-day (DAT507, lines
   355-359) and must be a valid calendar date (SGM525, lines 362-370); otherwise
   "Commencement Date must be in DDMMYYYY format." (error 6, date highlighted).
2. The year must be inside the from/to year range kept in the options master (DAT506,
   lines 372-380; the range and the 34-character message come from the options file);
   otherwise the DAT506 message "Year MUST be within <from> and <to>." is shown (date
   highlighted).
3. The date must exist in the inventory calendar (INVCAL, keyed by century plus
   YYMMDD via DAT512, lines 384-416); otherwise "Class commencement date not found in
   inventory calendar." (error 16). The calendar row's day code is resolved to a day
   name through the day-code table (TBLF04, table 'SZDAYC'): the full name is shown in
   the screen 1 day-of-week display and the 3-character day code is written into the
   day-of-week slot of the message (BR-009).
4. "New classes only": the class's actual commencement date (SCLASD) must be >= the
   system date, otherwise "Class commencement Date must be >= System Date." (error 7,
   lines 420-424).
5. The Commencement Date must be >= the system date (error 7, lines 428-432).
6. The time must not be blank (error 22, lines 435-439), must be within 0000 to 2359
   (error 14, lines 440-445) and the minute part must not exceed 59 (error 14, lines
   447-453).
7. If the Commencement Date is today, the time must be after the current system time
   (error 13, lines 456-462).
8. The commencement time must fall inside one of the school's operation-hours slots
   for that day (CHKOPN, lines 465-470 and subroutine CHKOPN lines 914-948: the
   SGMOPN operation period whose validity range covers the date, then the SGMOPD slot
   for the school and day code with start time >= slot start and < slot end);
   otherwise "Comme c ement lesson time not within operation hour." (error 23).

Any failure shows the error and redisplayes the screen (date errors highlight the date
field, time errors highlight the time field); the user may correct and re-enter. The
user may still adjust the date and time freely (BR-006); the changed values are
re-validated on the next Enter.

Source: SST876.RPG lines 353-470 (active: DAT507 355-359, SGM525 362-370, DAT506
372-380, DAT512/INVCAL/TBLF04 384-416, SCLASD/WSYSD 420-424, ZCANCD/WSYSD 428-432,
WCANCT checks 435-453, same-day time 456-462, EXSR CHKOPN 465-470) and subroutine
CHKOPN lines 914-948.

### BR-008: A School SMS Contact With Phone and Name Is Required

The module needs a school SMS contact (phone number plus the name that appears in the
SMS). First, the contact is auto-filled (GETPHN, lines 473, 860-879): the school's
contact rows in MKTSTE are read by school number and the 'S' (SMS) rows are counted;
when exactly one 'S' contact exists, its phone and name are used. If the contact is
still blank, the school contact selection program SST862 is invoked for the class's
school so the user can pick one. After that,
a blank contact phone is rejected with "Contact phone number not found.Pls check SMS
school contact file." and a blank contact name with "Store Name is blank, check School
Contac# !". Cmd03 (available once a class is selected) re-opens SST862 at any time.

Source: SST876.RPG lines 334-344, 472-486, 490-500.

### BR-009: The Message Is Assembled From Template 7 Slots With Student and Class Data

The final SMS consists of two text parts. Part 1 (up to 256 characters) is template 7
re-assembled from its slots: a fixed prefix (5 chars), the student name (44 chars), a
fixed middle (89 chars), the course unit description of the class (40 chars, looked up
from the course unit master via the class's course unit number), and the date/time
block (77 chars) into which the Commencement Date is written as DD/MM/YYYY, the
day-of-week code, and the Commencement Time as HH:MM. Part 2 (up to 203 characters) is
the template 7 text (first 202 characters) into which the school contact phone number
is written at a fixed slot. The student-name slot in the preview on screen 1 is blank;
each selected student's own name is inserted when the student rows are written on
Accept (screen 2). The day-of-week slot carries the 3-character day code resolved
during date validation (BR-007: the inventory calendar row's day code, resolved
through the day-code table to a day name; the first 3 characters go into the message,
line 522; the full name is shown on screen 1).

Source: SST876.RPG lines 74-98, 394-411, 505-544, 716-728.

### BR-010: The SMS Balance Must Cover Every Selectable Student

The options master (OPTIONE) holds the school's remaining SMS balance. After the
student list is loaded, if the number of students with a selectable (valid) phone
number exceeds the remaining balance, "SMS bal qty is not sufficient for this class to
send message." is shown and the reminder cannot proceed.

Source: SST876.RPG lines 128-130, 548-553.

### BR-011: The Student List Covers the Class's Enrolments, Excluding Finished Same-Day Ones

The student selection subfile is built from the student class enrolment listing
(SSTMTML2) positioned at the class number. An enrolment is skipped when its start date
equals its end date, the end date is not blank, and the end date is before today (a
single-day enrolment that has already ended). All other enrolments of the class appear,
with their enrolment start and end dates converted to day/month/year for display.

Source: SST876.RPG subroutine LDSFLE lines 762-782.

### BR-012: Each Student's Mobile Number, Then the Household Mobile, Is Resolved and Validated

For every listed student the student profile is chained (SSTMST); the age is set to 0
when no profile or no birth date exists, otherwise calculated from the birth date
(SST509). When the student's age is below the age limit kept in the options master
(OPTIONS, value at position 52; 0 when the file has no row), the student's own number
is bypassed entirely and the household phone list is used (lines 793-805). Otherwise
a mobile number is resolved in this order: (1) the student's own mobile number (from
the student profile) if present and valid per the mobile-format check CHKMBL; (2)
otherwise the household phone list (SSTHHYL1, by the student's household number,
active-flag 'Y' rows): each phone must start with '+'; numbers with the '+65' prefix
are normalised to the local format and validated with CHKMBL; the first valid
household phone is used. Phones that do not start with '+' or that start with a
foreign (non +65) prefix make that row non-selectable, as do numbers that fail the
CHKMBL format check.

Source: SST876.RPG lines 791-805, 806-826, subroutine GETHHY lines 966-1015, lines
839-842; OPTIONS read lines 132-134.

### BR-013: The Source of the Shown Number Is Displayed Per Row

The subfile shows, per row, which contact the number came from: for the student's own
number, the first character of the phone-source code (01 Student, 02 Father, 03
Mother, 04 Guardian per the source comment); for a household number, a character
derived from the household phone's contact-type flag ('F', 'M', 'G' map to the 2nd,
3rd, or 4th character position respectively).

Source: SST876.RPG line 820, lines 1019-1031 (GETTYP), source comment lines 1044-1049.

### BR-014: Rows Without a Usable Number Are Not Selectable

A subfile row is selectable (the Sel column accepts input) only when a usable mobile
number was resolved for the student (BR-012). Rows without a usable number are forced
to Sel = blank and displayed with a distinct (non-selectable) style; the total count
of selectable rows drives both the SMS balance check (BR-010) and the "no student
selected" validation.

Source: SST876.RPG lines 806-826, 839-842; SST876FM.DSPF SCRN3 SEL attribute.

### BR-015: Sel Column Accepts Only 'X' or Blank; at Least One Student Must Be Selected

On the student selection screen the Sel column accepts 'X' (select this student) or
blank. Any other value is cleared with "Pls use 'X' to select student.". If the
subfile is empty ("There is no record in the browse list. Please check.") or no row is
marked 'X' when Accept is pressed ("There is no student record selected for SMS to be
sent."), the screen stays put.

Source: SST876.RPG lines 655-692, 737-741.

### BR-016: Accept Writes One Work-File Row Per Selected Student and Returns OK

Pressing Cmd07 (Accept) on the student screen with at least one 'X' row makes the
program write, for each selected student: (a) a detail row to the session label work
file (WRKLBL) holding the student number, student name, mobile number, class number,
sending school, teacher name, and the lesson start/end times of the class schedule
shown on the screen; and (b) a message row to the session message work file (WRKFIL)
keyed by the student number, holding the two assembled message parts with that
student's own name in the student-name slot. The program then returns status 'OK' to
the controller.

Source: SST876.RPG lines 699-742.

### BR-017: The Controller Sends Only on OK and Always Cleans Up

Before calling SST876 the controller obtains a member name (MBRGET) and creates that
member in the three multi-member session files (WRKLBL, its logical WRKLBLL1, and
WRKFIL) and overrides the files to that member (shared). If SST876 returns status
'OK', the controller calls the SMS sending/logging program SST895, passing the
message-source, message-type, sending-school, source-type, and the two message text
parts. On every exit (send or abort) the controller removes the file overrides and
zeroes the three work members. The internal behaviour of SST895 (how it uses the
work-file rows, how the SMS is actually dispatched and logged) is Unable to determine
from source code (SST895 is not staged).

Source: SST876CL.CLP lines 35-51.

### BR-018: Cmd01 (Return) Aborts Without Sending, at Either Screen

Pressing Cmd01 (Return) on the first screen sets the status to 'NK' and ends SST876;
on the student selection screen it returns to the first screen. In both cases the
controller never reaches the SST895 call, so no SMS is sent and no message rows are
created.

Source: SST876.RPG lines 199-202, 645; SST876CL.CLP line 44.

### BR-019: The Message Header Carries Source, Type, and Sending School

The message header parameters returned to the controller (and on to SST895) are fixed:
message source '1 ' (meaning "By Class #"), message type 'SCH' (from school), source
type 'C' (customer/student), and the sending school = the class's school number (the
class school, not necessarily the user's default school).

Source: SST876.RPG lines 120-122, 564-566.

### BR-020: Cmd07 on Screen 1 Adds Class Context and Opens the Student Screen

Accept on the first screen (after all validations pass) resolves the class context for
display and for the Accept processing: the school name, the course unit code and
description, the class actual start/end dates (day/month/year), and the lesson day,
start/end times, and teacher number/name of the class schedule that covers today's
date; when no schedule covers today, the latest schedule row supplies the teacher
number (and times only where it exists). The student selection screen (subfile, 7
visible rows per page) then opens. Cmd05 (screen 1) and Cmd03 (screen 2) open the
class detail program SGM601 for the class at any time.

Source: SST876.RPG lines 563-639, 347-350, 649-653.

---

## 9. User Stories

The complete user stories for this module (also in SST876-User-Stories.md):

### US-001 | Secure Access to the Class Commencement Reminder

**As a** School administration user,
**I want to** be sure that only authorised staff can open the class commencement
reminder,
**so that** student phone numbers and SMS content are only handled by authorised staff.

**Priority:** P0 -- Must Have | **Confidence:** High

Acceptance criteria:

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (program type 'SCH'), then only users
  with a School User account and access level 1 or higher are allowed in.
- Given an authorised user passes the access check, then the user's internal user
  number and default school are resolved, per-session work storage is prepared, and the
  reminder screen opens.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.
- Given I select a class that belongs to a school other than my default school, then
  the system checks whether I am authorised for that school; if I am not, the message
  "You are not authorised to send sms for this class." is shown and the class is
  rejected.

**Business Rules Covered:** BR-001, BR-002, BR-003

---

### US-002 | Select a Class and See the Contact and Message Preview

**As a** School administration user,
**I want to** pick the class whose commencement I want to remind, and immediately see
which school contact will be the sender and what the SMS will say,
**so that** I can confirm the message before anyone receives it.

**Priority:** P0 -- Must Have | **Confidence:** High

Acceptance criteria:

- Given I enter a Class # and press Enter, then a blank number is rejected with
  "Please enter a valid class number." and a non-existent class is rejected with
  "Class # <number> does not exist !".
- Given I press Cmd02 (Search Class #), then the class search opens for my default
  school and a chosen class number fills the Class # field.
- Given a valid class is accepted, then the screen shows the course unit, the school
  contact number and the name that will appear in the SMS, and the message preview
  built from SMS message template 7.
- Given the class has no schedule at all, then "Class Commencement Time is not found,
  please check the class !" is shown.
- Given the school has no SMS contact phone or name after the contact selection is
  offered, then "Contact phone number not found.Pls check SMS school contact file." or
  "Store Name is blank, check School Contac# !" is shown.
- Given I press Cmd03 (School Contact#), then the school contact selection program
  opens so I can choose a different contact.
- Given I press Cmd05 (View Class Detail), then the class detail program opens for the
  selected class.
- Given SMS message template 7 is missing or not active, then the module cannot
  proceed ("Template Message is not active, not allow to send." when inactive).

**Business Rules Covered:** BR-004, BR-005, BR-008, BR-020

---

### US-003 | Confirm or Adjust the Commencement Date and Time

**As a** School administration user,
**I want to** see the commencement date and time suggested for the class and, if
needed, change them,
**so that** the reminder matches the actual first lesson (including re-commencements or
adjusted schedules).

**Priority:** P0 -- Must Have | **Confidence:** High

Acceptance criteria:

- Given a valid class is accepted, then the Commencement Date defaults to the class's
  actual commencement date.
- Given the class has a schedule row covering the current month, then the Commencement
  Time defaults to that row's start time; otherwise the latest schedule row's start
  time is used.
- Given I change the Commencement Date or Time, then the new values are used in the
  message preview and in the final SMS (the values are written as DD/MM/YYYY and
  HH:MM into the message slots).
- Given I enter a commencement date that is not a valid calendar date, then
  "Commencement Date must be in DDMMYYYY format." is shown and the date field is
  highlighted.
- Given I enter a date outside the allowed year range, or a date that does not exist
  in the inventory calendar, then the corresponding error (year-range message from
  the options, or "Class commencement date not found in inventory calendar.") is
  shown and the date field is highlighted.
- Given the class's actual commencement date is before today, then "Class
  commencement Date must be >= System Date." is shown (new classes only).
- Given I enter a blank time, a time outside 0000-2359, or a time that is not after
  the current time when the date is today, then the matching error is shown and the
  time field is highlighted.
- Given the commencement time falls outside the school's operation hours for that
  day, then "Comme c ement lesson time not within operation hour." is shown and the
  time field is highlighted.

**Business Rules Covered:** BR-006, BR-007, BR-009

---

### US-004 | Choose Which Students Receive the Reminder

**As a** School administration user,
**I want to** see every student of the class with a usable mobile number and pick who
gets the SMS,
**so that** the reminder goes to the right students and I do not waste the school's
SMS balance.

**Priority:** P0 -- Must Have | **Confidence:** High

Acceptance criteria:

- Given I press Cmd07 (Accept) on the first screen, then the student selection screen
  opens showing the class number, school name, course unit, class actual start/end
  dates, and the lesson day, start/end times, and teacher for the schedule covering
  today (or the latest schedule's teacher as a fallback).
- Given the student list, then each row shows the selection flag, student #, student
  name, enrolment start and end dates, the mobile number to be used, and the source of
  that number (student/father/mother/guardian).
- Given a student's own mobile number is present and valid, then that number is shown
  and the row is selectable.
- Given the student has no usable own number, then the first valid household number
  (local +65 format) is used and marked with its contact type; given no usable number
  exists, then the row is shown but not selectable.
- Given the number of selectable students exceeds the school's remaining SMS balance,
  then "SMS bal qty is not sufficient for this class to send message." is shown and the
  reminder cannot proceed.
- Given no student is selectable at all, then "There is no student record selected for
  SMS to be sent." is shown.
- Given I key 'X' in the Sel column of a selectable row, then that student is selected;
  given I key any other value, then it is cleared with "Pls use 'X' to select student."

**Business Rules Covered:** BR-010, BR-011, BR-012, BR-013, BR-014, BR-015, BR-020

---

### US-005 | Accept the Selection and Hand It to the SMS Sending Chain

**As a** School administration user,
**I want to** finalise my selection with one action and have the reminder queued for
sending and logging,
**so that** the SMS goes out consistently and the send is auditable.

**Priority:** P0 -- Must Have | **Confidence:** High

Acceptance criteria:

- Given at least one student row is marked 'X' and I press Cmd07 (Accept), then for
  each selected student the system stores one detail record (student, name, mobile
  number, class, sending school, teacher, lesson times) and one personalised message
  record (the template 7 text with the student's own name, the course unit, the
  commencement date/time, and the school contact number) in the session storage.
- Given the selection is accepted, then the sending program is invoked with the message
  source ('By Class #'), the message type (from school), the source type
  (customer/student), the sending school, and the message texts.
- Given the acceptance is complete, then the session storage is cleaned up whether or
  not the send was invoked.
- Given no row is marked 'X' when I press Accept, then "There is no student record
  selected for SMS to be sent." is shown and nothing is queued.
- Given the exact behaviour of the sending program (dispatch and logging), then it is
  Unable to determine from source code (the sending program is not staged); the screen
  notice states that all SMS sent will be logged.

**Business Rules Covered:** BR-016, BR-017, BR-019

---

### US-006 | Leave Without Sending (Safe Abort at Any Screen)

**As a** School administration user,
**I want to** be able to back out of the module at any point without sending anything,
**so that** I never accidentally send a reminder I have not finished preparing.

**Priority:** P1 -- Should Have | **Confidence:** High

Acceptance criteria:

- Given I press Cmd01 (Return) on the first screen, then the module ends, the send
  program is not invoked, and the session storage is cleaned up.
- Given I press Cmd01 (Return) on the student selection screen, then I return to the
  first screen without losing the class I had selected.
- Given I leave the module in any way other than a completed Accept on the student
  screen, then no SMS is sent.

**Business Rules Covered:** BR-018, BR-017

---

## 9A. Embedded ERD (Business View)

> **Module:** To Remind New Class Commence (SST876CL / SST876)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMCLS, SGMCLJ, SGMCLJL1, SGMCCU, TBLSTR, STCMSX, SSTMTML2, SSTMSX, SSTMST, SSTHHYL1, MKTSMT, MKTSTE, OPTIONE, OPTIONS, SGMOPN, SGMOPD, INVCAL, MENUCTL, WRKLBL, WRKLBLL1, WRKFIL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

### 9A.1 Entity Overview

The SST876 module reads twelve reference/listing files, three validation-reference
files (the operation-hours tables SGMOPN/SGMOPD and the inventory calendar INVCAL,
used by the date/time validation), two options files, and the system control file, and
writes to three per-session work files. The central entities are the **Class Master**
(SGMCLS), the **Student Class Enrolment Listing** (SSTMTML2), and the **SMS Template
Master** (MKTSMT). The work files carry the accepted selection and the assembled
messages to the sending program.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Class Master | SGMCLS | SCSRC | Class number | Central -- class existence, school, commencement date, course unit |
| Class Schedule | SGMCLJ | SCSRC | Class number (plus schedule order) | Commencement time default; today's lesson day/time/teacher |
| Latest Class Schedule | SGMCLJL1 | SCSRC | Class number -- logical, latest row per class | Fallback schedule (start time, teacher) |
| Course Unit Master | SGMCCU | SCSRC | Course unit number | Course unit code/description for display and message |
| School Master | TBLSTR | SCSRC (JDA Store Table) | School number | School name display |
| Teacher Master | STCMSX | SCSRC | Teacher number | Teacher name display |
| Student Class Enrolment Listing | SSTMTML2 | SCSRC | Class number | Central -- student selection subfile rows |
| Student Master | SSTMSX | SCSRC | Student number | Student name resolution |
| Student Profile | SSTMST | SCSRC | Student number | Birth date, student mobile, phone source, household number |
| Household Phone List | SSTHHYL1 | SCSRC | Household number (plus active flag) | Fallback mobile numbers when the student's own is unusable |
| SMS Template Master | MKTSMT | SCSRC | Template number | Central -- template 7 supplies the SMS text slots |
| School SMS Contact | MKTSTE | SCSRC | School number (plus phone) | Read by school number (GETPHN): a single 'S' contact auto-fills the contact; otherwise SST862 |
| SMS Options | OPTIONE / OPTIONS | SCSRC | Control code (0183 / 8220) | Remaining SMS balance (OPTIONE); age limit gating the household phone fallback (OPTIONS, BR-012) |
| Operation Hours | SGMOPN / SGMOPD | SCSRC | School (SGMOPN); school plus day code (SGMOPD) | Time validation for the commencement time (BR-007, error 23) |
| Inventory Calendar | INVCAL | SCSRC | Century plus YYMMDD | Calendar existence check; day code for the day-of-week display and message slot |
| System Control | MENUCTL | CTLSRC | (accessed by position) | Screen header/footer text |
| Session Label File | WRKLBL | -- | Multi-member (member per run) | One detail row per selected student |
| Session Label Logical | WRKLBLL1 | -- | Multi-member logical over WRKLBL | Controller work file |
| Session Message File | WRKFIL | -- | Multi-member (member per run) | One message row per selected student (two text parts) |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CLASS_MASTER {
        numeric ClassNumber PK
        numeric SchoolNumber
        numeric CourseUnitNumber
        numeric ActualCommenceDate
        numeric ActualEndDate
    }
    CLASS_SCHEDULE {
        numeric ClassNumber FK
        numeric ScheduleStartDate
        numeric ScheduleEndDate
        numeric StartTime
        numeric EndTime
        numeric TeacherNumber
        string DayCode
    }
    LATEST_CLASS_SCHEDULE {
        numeric ClassNumber PK
        numeric StartTime
        numeric TeacherNumber
    }
    COURSE_UNIT_MASTER {
        numeric CourseUnitNumber PK
        string CourseUnitCode
        string CourseUnitDescription
    }
    SCHOOL_MASTER {
        numeric SchoolNumber PK
        string SchoolName
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string TeacherName
    }
    STUDENT_CLASS_ENROLLMENT {
        numeric ClassNumber FK
        numeric StudentNumber FK
        numeric EnrolmentStartDate
        numeric EnrolmentEndDate
    }
    STUDENT_MASTER {
        numeric StudentNumber PK
        string StudentName
    }
    STUDENT_PROFILE {
        numeric StudentNumber PK
        numeric BirthDate
        string StudentMobile
        string PhoneSourceType
        numeric HouseholdNumber
    }
    HOUSEHOLD_PHONE_LIST {
        numeric HouseholdNumber PK
        string ActiveFlag
        string Phone
        string ContactTypeFlag
    }
    SMS_TEMPLATE_MASTER {
        numeric TemplateNumber PK
        string TemplateStatus
        string TemplateText
    }
    SCHOOL_SMS_CONTACT {
        numeric SchoolNumber FK
        string ContactPhone
        string ContactName
    }
    SMS_OPTIONS {
        string ControlCode PK
        numeric SMSBalance
        numeric AgeLimit
    }
    SESSION_MESSAGE_FILE {
        numeric StudentNumber PK
        string MessagePartOne
        string MessagePartTwo
    }
    SCHOOL_MASTER ||--o{ CLASS_MASTER : "offers"
    CLASS_MASTER ||--o{ CLASS_SCHEDULE : "scheduled by"
    CLASS_MASTER ||--|| LATEST_CLASS_SCHEDULE : "latest schedule of"
    CLASS_MASTER }o--|| COURSE_UNIT_MASTER : "uses"
    CLASS_SCHEDULE }o--|| TEACHER_MASTER : "taught by"
    CLASS_MASTER ||--o{ STUDENT_CLASS_ENROLLMENT : "enrols"
    STUDENT_MASTER ||--o{ STUDENT_CLASS_ENROLLMENT : "has"
    STUDENT_MASTER ||--|| STUDENT_PROFILE : "profile of"
    STUDENT_PROFILE ||--o{ HOUSEHOLD_PHONE_LIST : "household phones for"
    SCHOOL_MASTER ||--o{ SCHOOL_SMS_CONTACT : "contacts for"
    CLASS_MASTER ||--o{ SESSION_MESSAGE_FILE : "message rows for"
    STUDENT_MASTER ||--|| SESSION_MESSAGE_FILE : "personalised for"
```

> **Rendering note:** the LATEST_CLASS_SCHEDULE relationship represents the SGMCLJL1
> logical file, the latest schedule row of a class; it is not a second physical table.
> The SMS_TEMPLATE_MASTER text is referenced by the module by a hard-coded template
> number (7) -- an application-level reference, not a database key. The
> SESSION_MESSAGE_FILE rows are written per run into a multi-member work file (WRKFIL).

### 9A.3 Entity Definitions

#### 9A.3.1 Class Master (SGMCLS)

Register of classes. The entered class number is chained here to prove existence and
to obtain the class's school, actual commencement date, and course unit. The SGMCLS
file source is not staged; fields below are provable from SST876.RPG usage only. Full
record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (key field) | Numeric | PK | Entered by the user or via the class search (SGM602) |
| Class School Number | STRNUM | Numeric 3,0 (inferred) | -- | Compared with the user's default school; drives the SGM527 authority check |
| Actual Commencement Date | SCLASD | Numeric 8,0 (year-month-day) | -- | Defaulted into the Commencement Date field (converted to day/month/year) |
| Actual End Date | SCLAED | Numeric 8,0 (year-month-day) | -- | Displayed on the student screen (day/month/year) |
| Course Unit Number | SGUNUM | Numeric (inferred) | -- | Chains the Course Unit Master for the course unit in the message |

#### 9A.3.2 Class Schedule (SGMCLJ)

Recurring schedule rows of a class. Used to default the Commencement Time (the start
time of the row covering the current month) and to display today's lesson day, times,
and teacher. The SGMCLJ file source is not staged; full record layout: Unable to
determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (key field) | Numeric | FK | Read positioned at the class number |
| Schedule Start Date | SCJSDT | Numeric 9,0 (YYYYMMDD) | -- | Rows with start = end are skipped; /100 gives the year-month |
| Schedule End Date | SCJEDT | Numeric 9,0 (YYYYMMDD) | -- | Blank/0 treated as open-ended (999999999) |
| Start Time | SCJSTI | Numeric 4,0 (HHMM) | -- | Defaults the Commencement Time; displayed on the student screen |
| End Time | SCJETI | Numeric 4,0 (HHMM) | -- | Displayed on the student screen; stored per selected student |
| Teacher Number | SCJTCH | Numeric 5,0 (inferred) | FK | Chains the Teacher Master |
| Day Code | SCJDAY | Character 1-3 | -- | Resolved to a day name via the day-code table (TBLF04) |

#### 9A.3.3 Latest Class Schedule (SGMCLJL1)

The latest schedule row of a class, used as a fallback when no schedule row covers the
current month (supplies the Commencement Time default) and when no schedule covers
today (supplies the teacher on the student screen). The SGMCLJL1 logical file source is
not staged; underlying record: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (key field) | Numeric | PK | Chained by class number |
| Start Time | SCJSTI | Numeric 4,0 (HHMM) | -- | Fallback Commencement Time |
| Teacher Number | SCJTCH | Numeric 5,0 (inferred) | FK | Fallback teacher on the student screen |

#### 9A.3.4 Course Unit Master (SGMCCU)

Register of course units. Chained by the class's course unit number to obtain the
course unit code and description shown on screen 2 and inserted into the message
(40-character slot). The SGMCCU file source is not staged; full record layout: Unable
to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Number | SGUNUM | Numeric | PK | From the Class Master |
| Course Unit Code | SGUSNM | Character 8 (inferred) | -- | Displayed on the student screen |
| Course Unit Description | SGUDSC | Character 40 (inferred) | -- | Displayed on both screens; message slot MSGCU |

#### 9A.3.5 School Master (TBLSTR)

Register of schools/stores. Chained by the class's school number to obtain the school
name shown on the student screen.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric 3,0 | PK | The class's school |
| School Name | STRNAM | Character 30 (inferred) | -- | Displayed on the student screen |

The TBLSTR file source is not staged in this module's context; full record layout:
Unable to determine from source code.

#### 9A.3.6 Teacher Master (STCMSX)

Register of teachers. Chained by teacher number to obtain the teacher name shown on
the student screen and stored per selected student.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (key field) | Numeric 5,0 (inferred) | PK | From the Class Schedule |
| Teacher Name | STASNM | Character 40 (inferred) | -- | Displayed and stored per selected student |

The STCMSX file source is not staged; full record layout: Unable to determine from
source code.

#### 9A.3.7 Student Class Enrolment Listing (SSTMTML2)

Per-student enrolment rows per class; the source of the student selection subfile.
Read positioned at the class number. The SSTMTML2 file source is not staged; full
record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (key field) | Numeric | FK | Read positioned at the accepted class |
| Student Number | SSNUMB | Numeric 8,0 (inferred) | FK | Chains Student Master and Student Profile |
| Enrolment Start Date | SSMCSD | Numeric 8,0 (year-month-day) | -- | Displayed (day/month/year); skip rule: start = end < today |
| Enrolment End Date | SSMCED | Numeric 8,0 (year-month-day) | -- | Displayed (day/month/year); skip rule as above |

#### 9A.3.8 Student Master (SSTMSX)

Student name resolution for the subfile rows.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | (key field) | Numeric 8,0 (inferred) | PK | From the enrolment row |
| Student Name | SSNAME | Character 25/44 (inferred) | -- | Displayed in the subfile; inserted into the message name slot on Accept |

The SSTMSX file source is not staged; full record layout: Unable to determine from
source code.

#### 9A.3.9 Student Profile (SSTMST)

Per-student contact and personal data: birth date, the student's own mobile number,
the source of that number, and the household number used for the fallback phone lookup.
The SSTMST file source is not staged; full record layout: Unable to determine from
source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | (key field) | Numeric 8,0 (inferred) | PK | Chained by the enrolment's student number |
| Birth Date | SSBDAT | Numeric 8,0 (inferred) | -- | When present, age is calculated (SST509); age below the OPTIONS age limit forces the household phone fallback (BR-012) |
| Student Mobile | SSPAGR | Character 10 (inferred) | -- | Primary number; blank or invalid -> household fallback |
| Phone Source Type | SRC | Character 4 (inferred) | -- | 01 Student / 02 Father / 03 Mother / 04 Guardian (first char shown) |
| Household Number | SSHHDN | Numeric/char (inferred) | FK | Keys the Household Phone List lookup |

#### 9A.3.10 Household Phone List (SSTHHYL1)

Active phone numbers of a household, used when the student's own number is missing or
invalid. Read by household number with the active flag 'Y'. Introduced 25/11/2022 to
replace the older household master file (*STHHD, file specification now commented
out). The SSTHHYL1 file source is not staged; full record layout: Unable to determine
from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Household Number | (key field) | Numeric/char (inferred) | PK | From the Student Profile |
| Active Flag | (key field 2) | Character 1 | PK | 'Y' rows are used |
| Phone Number | SHYHPN | Character 20 (inferred) | -- | Must start with '+'; '+65' normalised to local; format-checked (CHKMBL) |
| Contact Type Flag | SHYTYP | Character 1 (inferred) | -- | 'F'/'M'/'G' map to the displayed contact source |

#### 9A.3.11 SMS Template Master (MKTSMT)

SMS message templates. Template number 7 is hard-coded as the text source for this
module; the 256-character template text is slot-laid out (fixed prefix, student name,
fixed middle, course unit, date/time block) and a 202-character view of it forms the
second message part. The MKTSMT file source is not staged; full record layout: Unable
to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Template Number | (key field) | Numeric | PK | Hard-coded value 7 |
| Template Status | SMTSTS | Character 1 | -- | Must be 'A' (active) to send |
| Template Text | SMTTXT | Character 256 | -- | Slot layout: prefix 1-5, name 6-49, middle 50-138, course unit 139-178, date/time block 180-256 (date 7-16, day 18-20, time 22-26); second-part view 1-202 (school name slot 95-102, phone slot 104-111) |

#### 9A.3.12 School SMS Contact (MKTSTE)

School-level SMS contact records (phone plus the name appearing in the SMS). Read by
school number (SETLL/READ) in subroutine GETPHN (lines 860-879, active; an earlier
implementation of the subroutine is preserved in the source as a commented-out block,
lines 881-899, marker 11080). The 'S' (SMS) rows are counted and, when exactly one
exists, its phone and name auto-fill the contact fields; otherwise the school contact
selection program SST862 (not staged) resolves the contact. The MKTSTE file source is
not staged; full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (key field) | Numeric 3,0 (inferred) | PK | SETLL/READ position from the class's school number |
| Contact Type | STETYP | Character 1 (inferred) | -- | 'S' (SMS) rows are counted by GETPHN |
| Contact Phone | STEPHN | Character 20 (inferred) | -- | Auto-filled into the contact phone when exactly one 'S' row exists |
| Contact Name | STENAM | Character 8 (inferred) | -- | Auto-filled into the contact name when exactly one 'S' row exists |

#### 9A.3.13 SMS Options (OPTIONE / OPTIONS)

OPTIONE (chained with key 0183) holds the remaining SMS balance used for the
pre-send check. OPTIONS (added 24/10/2017, chained with key 8220) holds the age-limit
value that gates the household phone fallback (BR-012). File sources are not staged;
full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Control Code | (key field) | Character | PK | Chain keys: OPTIONE 0183, OPTIONS 8220 (lines 128, 133) |
| SMS Balance | CTLQNV | Numeric (inferred) | -- | From OPTIONE (CTLQNV at position 103); selectable students must not exceed it |
| Age Limit | CTLQNV | Numeric 52 (inferred) | -- | From OPTIONS; age below this value forces the household phone fallback (BR-012) |

#### 9A.3.14 System Control (MENUCTL)

Provides the centred system name and the screen footer title. Read-only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System Name (centred) | CTLCTR | Character 40 (inferred) | -- | Screen header of both screens |
| Screen Title | CTLSCR | Character 78 (inferred) | -- | Screen footer |

#### 9A.3.15 Session Work Files (WRKLBL / WRKLBLL1 / WRKFIL)

Multi-member per-session files. The controller creates one member per run, overrides
the files to it, and zeroes it on exit. WRKLBL stores one detail row per selected
student; WRKFIL stores one message row per selected student keyed by student number,
with two text parts per row; WRKLBLL1 is the logical over WRKLBL. File sources are not
staged; field names below are the RPG field names used by this module. Full record
layout: Unable to determine from source code.

**WRKLBL detail row**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | WSNUMB | Numeric 8,0 (inferred) | -- | From the subfile row |
| Student Name | WSNAME | Character 25 (inferred) | -- | From the subfile row |
| Mobile Number | WSADD1 | Character 10 (inferred) | -- | The number to be used |
| Class Number | WSPOST | Character 8 (inferred) | -- | The reminded class |
| Sending School | WTRNUM | Numeric 3,0 (inferred) | -- | The class's school |
| Teacher Name | WSADD2 | Character 40 (inferred) | -- | From the schedule context |
| Lesson Start Time | WGUNUM | Numeric 4,0 (inferred) | -- | From the schedule context |
| Lesson End Time | WGCNUM | Numeric 4,0 (inferred) | -- | From the schedule context |

**WRKFIL message row**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | WFKYF1 | Character 8 (inferred) | PK | Row key |
| Message Part One | WFDAF1 | Character 256 | -- | Template 7 re-assembled with this student's name, course unit, date, time |
| Message Part Two | WFDAF2 | Character 203 | -- | Template text (202 chars) with the school contact phone in the phone slot |

#### 9A.3.16 Operation Hours (SGMOPN, SGMOPD)

SGMOPN holds the per-school operation periods (validity from/to date); SGMOPD holds
the time slots per school and day code. Read by subroutine CHKOPN during the
commencement time validation (BR-007, error 23 when no slot covers the time).

**SGMOPN**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (key field) | Numeric 3,0 (inferred) | PK | SETLL/READ position from the class's school |
| Period Start Date | STREDT | Numeric 8,0 (inferred) | -- | 0 treated as open start |
| Period End Date | STRNDT | Numeric 8,0 (inferred) | -- | 0 treated as open-ended (99999999) |

**SGMOPD**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | SOPCOD | Numeric 3,0 (inferred) | PK | Key field 1 |
| Day Code | (key field 2) | Character 1-3 (inferred) | PK | Key field 2, from the inventory calendar row |
| Slot Start Time | SOPSTI | Numeric 4,0 (HHMM) | -- | Time must be >= slot start |
| Slot End Time | SOPETI | Numeric 4,0 (HHMM) | -- | Time must be < slot end |

The SGMOPN/SGMOPD file sources are not staged; full record layouts: Unable to
determine from source code.

#### 9A.3.17 Inventory Calendar (INVCAL)

Calendar of valid dates. Chained during the commencement date validation: the date
must exist (BR-007, error 16 when not found) and the row's day code is resolved
through the day-code table (TBLF04) to the full day name shown on screen 1 and the
3-character day code written into the message's day-of-week slot (BR-009).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Century | (key field 1) | Numeric 10 (inferred) | PK | From DAT512 |
| Date (YYMMDD) | (key field 2) | Numeric 6,0 (inferred) | PK | From DAT512 |
| Day Code | DATDAY | Character/numeric 1-3 (inferred) | -- | Resolved via the day-code table (TBLF04 'SZDAYC') |

The INVCAL file source is not staged; full record layout: Unable to determine from
source code.

### 9A.4 Relationship Descriptions

1. **SCHOOL_MASTER ||--o{ CLASS_MASTER "offers":** each class belongs to exactly one
   school (the class school number). The module compares it with the user's default
   school to decide whether a per-school authority check is required.
2. **CLASS_MASTER ||--o{ CLASS_SCHEDULE "scheduled by":** a class has zero or more
   schedule rows. The row covering the current month supplies the Commencement Time
   default; the row covering today supplies the displayed day/times/teacher.
3. **CLASS_MASTER ||--|| LATEST_CLASS_SCHEDULE "latest schedule of":** the SGMCLJL1
   logical presents the latest schedule row per class; used as fallback for the time
   default and the teacher display.
4. **CLASS_MASTER }o--|| COURSE_UNIT_MASTER "uses":** each class references one course
   unit; the course unit description is inserted into the message.
5. **CLASS_SCHEDULE }o--|| TEACHER_MASTER "taught by":** the schedule row's teacher
   number resolves to the teacher name for display and for the per-student detail row.
6. **CLASS_MASTER ||--o{ STUDENT_CLASS_ENROLLMENT "enrols":** the subfile lists the
   class's enrolment rows (excluding finished same-day rows).
7. **STUDENT_MASTER ||--o{ STUDENT_CLASS_ENROLLMENT "has":** each enrolment row
   belongs to one student, whose name is resolved from the Student Master.
8. **STUDENT_MASTER ||--|| STUDENT_PROFILE "profile of":** one profile per student,
   carrying the mobile number, its source, and the household number.
9. **STUDENT_PROFILE ||--o{ HOUSEHOLD_PHONE_LIST "household phones for":** fallback
   numbers are read by household number with the active flag; only +65 (local) numbers
   that pass the format check are usable.
10. **SCHOOL_MASTER ||--o{ SCHOOL_SMS_CONTACT "contacts for":** read by school number
    in this program (GETPHN); when the school has exactly one 'S' contact it is
    auto-filled, otherwise the contact selection program SST862 (not staged) resolves
    it.
11. **CLASS_MASTER ||--o{ SESSION_MESSAGE_FILE "message rows for" / STUDENT_MASTER
    ||--|| SESSION_MESSAGE_FILE "personalised for":** on Accept, one WRKFIL row is
    written per selected student (keyed by student number), holding the two message
    parts personalised with that student's name.

### 9A.5 Key Design Notes

- **Template-driven text:** the SMS wording lives entirely in template 7 of the SMS
  Template Master, laid out as fixed slots. The program only fills the slots (student
  name, course unit, date, time, phone); the slot offsets are hard-coded in the program,
  so template and program must stay in sync.
- **Two-part message:** the assembled SMS is stored as two parts (256 + 203 characters)
  per student; how the sending program combines and dispatches them is Unable to
  determine from source code (SST895 not staged).
- **Work-file handover:** the accepted selection and messages exist only in per-session
  work-file members (WRKLBL/WRKFIL) until the sending program processes them; the
  controller zeroes the members on every exit.
- **Phone resolution ladder:** student's own mobile first, then the household active
  phone list (first valid +65 number); the displayed source flag distinguishes
  student/father/mother/guardian.
- **Retired household master:** the *STHHD file specification is commented out; the
  household phone list (SSTHHYL1) replaced it on 25/11/2022.
- **Age-based phone routing:** the student age (SST509, 0 when no birth date) is
  compared with the age limit in OPTIONS; a student below the limit bypasses the
  student's own number and is always routed to the household phone list (BR-012).

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1 | Program ends silently, no screen |
| V-002 | SCRN1 | Class # | Must not be blank | "Please enter a valid class number." |
| V-003 | SCRN1 | Class # | Must exist in the class master | "Class # <number> does not exist !" |
| V-004 | SCRN1 | Class school | If not the default school, SGM527 must authorise the user | "You are not authorised to send sms for this class." |
| V-005 | SCRN1 | Class schedule | At least one schedule row must exist (time default) | "Class Commencement Time is not found, please check the class !" |
| V-006 | SCRN1 | SMS template 7 | Must exist, status 'A' | Error 1 (missing) / "Template Message is not active, not allow to send." |
| V-007 | SCRN1 | School contact phone | Must not be blank (SST862 offered first) | "Contact phone number not found.Pls check SMS school contact file." |
| V-008 | SCRN1 | School contact name | Must not be blank | "Store Name is blank, check School Contac# !" |
| V-009 | SCRN1 | Selectable students | Count must be within the remaining SMS balance (OPTIONE) | "SMS bal qty is not sufficient for this class to send message." |
| V-010 | SCRN1 | Selectable students | At least one student with a usable number | "There is no student record selected for SMS to be sent." |
| V-011 | SCRN2 | Subfile rows | List must not be empty | "There is no record in the browse list. Please check." |
| V-012 | SCRN2 | Sel column | Only 'X' or blank allowed | Row cleared, "Pls use 'X' to select student." |
| V-013 | SCRN2 | Sel column | At least one 'X' on Accept | "There is no student record selected for SMS to be sent." |
| V-014 | SCRN2 | Per-student phone | Student mobile, else household mobile, must pass the mobile format check | Row not selectable (no error text on screen) |
| V-015 | SCRN1 | Commencement Date | Must be a valid calendar date (SGM525, DDMMYYYY) | "Commencement Date must be in DDMMYYYY format." |
| V-016 | SCRN1 | Commencement Date | Year must be within the allowed year range (DAT506; range from the options file) | Year-range message supplied by DAT506 |
| V-017 | SCRN1 | Commencement Date | Must exist in the inventory calendar (INVCAL) | "Class commencement date not found in inventory calendar." |
| V-018 | SCRN1 | Class actual commencement date | Must be >= the system date ("new classes only") | "Class commencement Date must be >= System Date." |
| V-019 | SCRN1 | Commencement Date | Must be >= the system date | "Class commencement Date must be >= System Date." |
| V-020 | SCRN1 | Commencement Time | Must not be blank | "Comme cement lesson time must not be blank." |
| V-021 | SCRN1 | Commencement Time | Must be within 0000-2359 and the minute part <= 59 | "Valid commencement time entered." |
| V-022 | SCRN1 | Commencement Time | If the date is today, the time must be after the current system time | "Time must be > system time, if is commencement date is today." |
| V-023 | SCRN1 | Commencement Time | Must fall within a school operation-hours slot for that day (CHKOPN, SGMOPN/SGMOPD) | "Comme cement lesson time not within operation hour." |
| V-024 | SCRN2 | Student age vs age limit | Age (SST509, 0 without a birth date) below the OPTIONS age limit | No error; the student's own number is bypassed and the household phone list is used (BR-012) |

Note: the commencement date and time fields carry full active validation on every
screen 1 pass (V-015 to V-023, BR-007); date failures highlight the date field and
time failures highlight the time field. The DDS edit words (blank allowed) only gate
input, not the values used.

---

## 11. Business Objects

| Business Object | Origin | Lifecycle in this Module |
|---|---|---|
| School User session (user number, default school, access level) | SGM580 in the controller | Created at entry; drives the cross-school authority check and the class search scope |
| SMS template 7 (text + status) | MKTSMT | Read at start; re-checked on every screen pass; slots copied into the template-slot fields |
| Class context (class, school, course unit, actual dates) | SGMCLS + SGMCCU + TBLSTR | Resolved when the class is accepted; displayed on screen 2 |
| Commencement date/time | SGMCLS/SGMCLJ defaults, user-edited | Written into the message slots on every screen pass and on Accept |
| School SMS contact (phone + name) | SST862 selection | Resolved on class acceptance; written into the message part 2 phone slot |
| Student selection row | SSTMTML2 + SSTMSX + SSTMST + SSTHHYL1 | Loaded into the subfile; phone resolved; selectability set |
| Accepted selection (detail rows + message rows) | Accept processing | Written to WRKLBL/WRKFIL; consumed by SST895; zeroed on exit |
| Message header (source '1 ', type 'SCH', source type 'C', sending school) | Fixed values + class school | Returned to the controller and passed to SST895 |

---

## 12. Database Analysis

### 12.1 SGMCLS (Class Master)

Chained by class number (existence check); supplies class school, actual commencement
date, actual end date, course unit number. Definition not staged; fields per Section
9A.3.1.

### 12.2 SGMCLJ (Class Schedule)

Read by class number (SETLL then sequential); supplies the Commencement Time default
(row covering the current month) and today's lesson day/times/teacher. Definition not
staged; fields per Section 9A.3.2.

### 12.3 SGMCLJL1 (Latest Class Schedule, logical)

Chained by class number; fallback row for the time default and the teacher. Definition
not staged; fields per Section 9A.3.3.

### 12.4 SGMCCU (Course Unit Master)

Chained by course unit number; code and description. Definition not staged; fields per
Section 9A.3.4.

### 12.5 TBLSTR (School Master)

Chained by school number; school name. Definition not staged; fields per Section
9A.3.5.

### 12.6 STCMSX (Teacher Master)

Chained by teacher number; teacher name. Definition not staged; fields per Section
9A.3.6.

### 12.7 SSTMTML2 (Student Class Enrolment Listing)

Read by class number (SETLL then sequential); subfile source with the same-day-finished
skip rule. Definition not staged; fields per Section 9A.3.7.

### 12.8 SSTMSX (Student Master)

Chained by student number; student name. Definition not staged; fields per Section
9A.3.8.

### 12.9 SSTMST (Student Profile)

Chained by student number; birth date, student mobile, phone source, household number.
Definition not staged; fields per Section 9A.3.9.

### 12.10 SSTHHYL1 (Household Phone List)

Read by household number with active flag 'Y'; fallback phones with +65 normalisation
and format check. Definition not staged; fields per Section 9A.3.10.

### 12.11 MKTSMT (SMS Template Master)

Chained by template number 7; status and 256-character slot-laid text. Definition not
staged; fields per Section 9A.3.11.

### 12.12 MKTSTE (School SMS Contact)

Read by school number (SETLL then sequential) in subroutine GETPHN; 'S' contacts are
counted and a single 'S' contact auto-fills the contact phone and name. Definition not
staged; fields per Section 9A.3.12.

### 12.13 OPTIONE / OPTIONS (SMS Options)

OPTIONE (chain key 0183): remaining SMS balance (0 when no row). OPTIONS (chain key
8220, added 24/10/2017): age-limit value that gates the household phone fallback
(BR-012; 0 when no row). Definitions not staged; fields per Section 9A.3.13.

### 12.14 MENUCTL (System Control)

Opened, chained (key 1), closed at start; header and footer text. Fields per Section
9A.3.14.

### 12.15 WRKLBL / WRKLBLL1 / WRKFIL (Session Work Files)

Multi-member; one member per run created and zeroed by the controller. Leftover rows
are deleted at program start (SETLL *LOVAL + delete loop). WRKLBL: detail rows;
WRKFIL: message rows keyed by student number. Definitions not staged; fields per
Section 9A.3.15.

### 12.16 ERD Diagram

See Section 9A.2 (Figure 4) for the full ERD of this module's files.

---

## 13. Data Flow

1. **Controller -> SST876:** internal user number, default school number (from
   SGM580); message header and text parts returned.
2. **SST876 <- files:** template 7 text (MKTSMT); class school/date/course unit
   (SGMCLS); schedule times (SGMCLJ/SGMCLJL1); course unit description (SGMCCU);
   school name (TBLSTR); teacher name (STCMSX); enrolment rows (SSTMTML2); student
   names (SSTMSX); student mobiles and household numbers (SSTMST); household phones
   (SSTHHYL1); SMS balance (OPTIONE); age limit (OPTIONS); header/footer (MENUCTL).
3. **SST876 -> subfile (SCRN3):** one row per non-skipped enrolment: selection flag,
   student number/name, enrolment dates (day/month/year), resolved mobile number, phone
   source code.
4. **SST876 -> WRKLBL / WRKFIL:** on Accept, one detail row and one message row per
   selected student (message part 1 personalised with the student's name; message part
   2 with the school contact phone).
5. **SST876 -> controller -> SST895:** message source '1 ', type 'SCH', sending school
   (the class's school), source type 'C', message text parts; SST895 behaviour is
   Unable to determine from source code (not staged).
6. **Controller -> work files:** cleanup (DLTOVR *ALL, ZAPMBR x3) on every exit.

---

## 14. User Interface Analysis

### 14.1 Screen 1 (SCRN1, "SST876-1" -- Send SMS To Remind Class Commencement)

| Field | Business Meaning | Input/Output | Notes |
|---|---|---|---|
| System name / footer | Centre header and footer text | Output | From MENUCTL |
| Date / Time | System date and time | Output | Date from DATE10 (day/month/year display) |
| Error line | Red error message | Output | 68 chars |
| Message preview | Assembled SMS preview (part 1 then part 2) | Output | 380 chars, row 5; standing notice about SMS logging and content responsibility |
| Class # | Class to remind | Input (8 numeric) | Blank-highlighted when rejected; Cmd02 fills it |
| Commencement Date | SMS reminder date | Input (8 numeric DDMMYYYY) | Defaulted from the class's actual commencement date; user-adjustable; validated on every Enter (V-015 to V-019), highlighted on error |
| Day-of-week display | Day name of the commencement date | Output (35 chars) | Full day name resolved from the inventory calendar row's day code via the day-code table (TBLF04 'SZDAYC'); 3-char code goes into the message (BR-007/BR-009) |
| Commencement Time | SMS reminder time | Input (4 numeric HHMM) | Defaulted from the schedule; user-adjustable; validated on every Enter (V-020 to V-023), highlighted on error |
| School Contact# | Phone shown in the SMS | Output (20 chars) | Auto-filled by GETPHN for a single 'S' contact, else SST862; Cmd03 re-selects |
| Name Appeared in SMS | Sender name shown in the SMS | Output (8 chars) | Auto-filled by GETPHN for a single 'S' contact, else SST862 |
| Course unit | Class's course unit description | Output (40 chars) | From SGMCCU |

Command keys: Cmd01 Return; Cmd02 Search Class #; Cmd03 School Contact# (with class);
Cmd05 View Class Detail (with class); Cmd07 Accept.

### 14.2 Screen 2 (SCRN2/SCRN3, "SST876-2" -- student selection subfile)

Header: class number, school name, course unit code and description, actual start and
end dates (day/month/year), lesson day, start/end times, teacher number/name, message
preview (row 9).

Subfile rows (8 per page, 7 visible):

| Column | Business Meaning | Notes |
|---|---|---|
| Sel | 'X' to select; blank otherwise | CHECK(ER); protected (non-selectable) styling when no usable phone |
| Student # | Student number | 8 digits |
| Student Name | Student name | 25 chars |
| Start Date / End Date | Enrolment start/end | day/month/year |
| Mobile# | Resolved mobile number (own or household) | 10 chars, red |
| From | Source of the number | Student/Father/Mother/Guardian code |

Command keys (SCRN4 overlay): Cmd01 Return (to screen 1); Cmd03 Class Details; Cmd07
Accept; roll keys to page.

---

## 15. Reports

None. This module produces no print files and no reports; its output is the SMS
messages handed to SST895 (dispatch behaviour Unable to determine from source code).
The display file carries a PRINT attribute but no print processing exists in the
program.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called From | Program | Purpose | Staged? |
|---|---|---|---|
| SST876CL | SGM580 | School User auth gate (type 'SCH', MINLVL 1, PRGNM 'SST876') | Available (_SUBPROGRAMS) |
| SST876CL | MBRGET | Work member name | Available (_SUBPROGRAMS) |
| SST876CL | ADDMBR | Create work members (WRKLBL, WRKFIL) | Available (_SUBPROGRAMS) |
| SST876CL | ADDLFMBR | Create work logical member (WRKLBLL1) | Available (CTLSRC) |
| SST876CL | ZAPMBR | Zero work members (cleanup) | Available (_SUBPROGRAMS) |
| SST876CL | SST876 | Main program | This module |
| SST876CL | SST895 | SMS send/log (on OK) | Not found |
| SST876 | SGM602 | Class search (Cmd02) | Available (SGM602_Class_Master_Enquiry) |
| SST876 | SGM601 | Class detail (Cmd05 screen 1, Cmd03 screen 2) | Available (_SUBPROGRAMS) |
| SST876 | SST862 | School contact selection (Cmd03, auto) | Not found |
| SST876 | SGM527 | Cross-school authority check | Available (_SUBPROGRAMS) |
| SST876 | DATE10 | Current date | Available (CTLSRC) |
| SST876 | DAT507 | Date conversion (YMD/DMY) | Available (CTLSRC) |
| SST876 | SGM525 | Calendar-date validity check (DDMMYYYY) | Available (_SUBPROGRAMS) |
| SST876 | DAT506 | Year-range check (range from the options file) | Available (_SUBPROGRAMS) |
| SST876 | DAT512 | Century + YYMMDD split for the calendar key | Available (CTLSRC) |
| SST876 | SST509 | Age calculation | Available (_SUBPROGRAMS) |
| SST876 | CHKMBL | Mobile format check | Not found |
| SST876 | GETALP | Numeric to alpha (error display) | Available (_SUBPROGRAMS) |
| SST876 | TBLF04 | Code description lookup (day name display) | Available (CTLSRC) |

### 16.2 Display Files

| File | Formats | Used By |
|---|---|---|
| SST876FM | SCRN1 (control), SCRN2 (subfile control), SCRN3 (subfile rows), SCRN4 (overlay) | SST876 |

---

## 17. Error Handling

- All user-facing error texts live in a compile-time array (ERR, 23 elements, 60
  characters each); the active subset is listed in Section 10. Messages are shown in
  the red error line (row 20 on screen 1, row 22 via the SCRN4 overlay on screen 2)
  with the relevant field(s) protected/underscored via display indicators.
- The class-not-found message (error 3) embeds the entered class number in a fixed
  slot (formatted via GETALP).
- Error handling is display-and-retry: there are no exception handlers, no retry
  loops, and no message-file writes in the staged source. Unauthorised entry and
  aborts exit silently.
- Work-file integrity is handled procedurally: leftover rows are deleted at start and
  members are zeroed at exit by the controller; there is no commit/rollback logic in
  the staged source.

---

## 18. Security

- **Entry:** SGM580 gate in the controller (type 'SCH', minimum level 1, program name
  'SST876' -- the program's own name, no PRGNM override); silent exit on failure.
- **Per-school authority:** SGM527 when the class's school differs from the user's
  default school.
- **Data writes:** only to per-session work-file members (WRKLBL/WRKFIL), created and
  zeroed per run; no master data is updated.
- **SMS balance:** pre-send check against the remaining balance (OPTIONE).
- **Audit:** the screen notice states that all SMS sent will be logged and that the
  user is responsible for the content; the logging itself is performed by SST895
  (Unable to determine from source code).

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S608: To Remind New Class Commence] --> CLP[SST876CL controller]
    CLP --> A1[SGM580 auth gate]
    CLP --> A2[MBRGET member name]
    CLP --> A3[ADDMBR create work member]
    CLP --> A4[ADDLFMBR work logical member]
    CLP --> RPG[SST876 screen program]
    CLP --> A5[SST895 SMS send and log]
    CLP --> A6[ZAPMBR zero work members]
    RPG --> B1[SGM602 class search Cmd02]
    RPG --> B2[SST862 school contact select Cmd03]
    RPG --> B3[SGM601 class detail Cmd05 / Cmd03]
    RPG --> B4[SGM527 school authority check]
    RPG --> B5[DATE10 current date]
    RPG --> B6[DAT507 date conversion]
    RPG --> B7[SST509 age calculation]
    RPG --> B8[CHKMBL mobile format check]
    RPG --> B9[GETALP alpha conversion]
    RPG --> B10[TBLF04 code description lookup]
```

| Level | Program | Called By | Notes |
|---|---|---|---|
| 0 | Menu (S608) | -- | Calls SST876CL |
| 1 | SST876CL | Menu | Controller |
| 2 | SGM580 / MBRGET / ADDMBR / ADDLFMBR / SST876 / SST895 / ZAPMBR | SST876CL | See Section 16.1 |
| 3 | SGM602 / SGM601 / SST862 / SGM527 / DATE10 / DAT507 / SST509 / CHKMBL / GETALP / TBLF04 | SST876 | See Section 16.1 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SST876CL] --> RPG[SST876]
    RPG --> DSPF[SST876FM display file]
    RPG --> F1[SGMCLS, SGMCLJ, SGMCLJL1, SGMCCU]
    RPG --> F2[TBLSTR, STCMSX, OPTIONE, OPTIONS]
    RPG --> F3[SSTMTML2, SSTMSX, SSTMST, SSTHHYL1]
    RPG --> F4[MKTSMT, MKTSTE, MENUCTL]
    RPG --> WF[WRKLBL, WRKLBLL1, WRKFIL]
    CLP --> WF
```

---

## 21. Logical Architecture

- **Presentation:** fixed-format green-screen I/O (two screens, one subfile) via
  SST876FM; command-key navigation; no browser or API layer.
- **Application:** OPM CL controller (auth, work-file lifecycle, send handover) plus
  one OPM RPG main program with subroutine-based structure (subfile load, household
  phone fallback, course unit lookup, operation-hours check).
- **Integration:** a fan-out of small shared services (SGM602/SGM601/SGM527, DATE10,
  DAT507, SST509, CHKMBL, GETALP, TBLF04) and one outbound handover to the SMS
  sending/logging program (SST895).
- **Data:** read-mostly against class, schedule, enrolment, student, household,
  template, and options files; write activity confined to per-session multi-member
  work files.
- **Control:** indicator-driven screen logic; fixed template number; hard-coded
  minimum access level.

---

## 22. Diagram Index

| Figure | Title | Section | Mermaid Source |
|---|---|---|---|
| Figure 1 | Process Flow | 5.2 | Section 5.2 of this document |
| Figure 2 | Component Dependency | 20 | Section 20 of this document |
| Figure 3 | Call Hierarchy | 19 | Section 19 of this document |
| Figure 4 | ERD | 12.16 / 9A.2 | Section 9A.2 of this document |

---

## 23. Technical Observations

### 23.1 Code Complexity

- 1073 lines of fixed-format OPM RPG with heavy use of GOTO/TAG control flow (START,
  SCR01, SCR02, NEXT, SUBJEC, HHYHP, GOHHY, NXTHHY, ENDHHY, NXTCLJ, NXTSST, END,
  ENDOPN). The screen passes are long; a modern refactor into procedures per screen
  action is advisable.
- The controller is simple and linear (auth -> work-file setup -> call -> optional
  send -> cleanup).

### 23.2 Notable Patterns

- **Per-run multi-member work files** (MBRGET/ADDMBR/ADDLFMBR/OVRDBF/ZAPMBR) as a
  session-data handover to the sending program -- the same pattern used across the
  SMS reminder family.
- **Template-slot message building:** a 256-character template with fixed character
  offsets for name, course unit, date, day, time, and phone; two assembled parts are
  returned to the controller.
- **Phone resolution ladder** (student mobile -> household active phones, +65
  normalisation) with a per-row selectability flag.
- **Error array + display indicators** for all user-facing messages.

### 23.3 Missing Documentation

- SST895 (SMS send/log), SST862 (contact selection), and CHKMBL (mobile format check)
  are not staged; their behaviour is Unable to determine from source code.
- DAT512 is staged only as a placeholder pointing to BIBASSRC/CTLSRC; its internal
  behaviour is Unable to determine from source code (the call parameters show a
  century plus YYMMDD split of the YYYYMMDD date).
- All physical file definitions (SGMCLS, SGMCLJ, SGMCLJL1, SGMCCU, TBLSTR, STCMSX,
  SSTMTML2, SSTMSX, SSTMST, SSTHHYL1, MKTSMT, MKTSTE, OPTIONE, OPTIONS, WRKLBL,
  WRKLBLL1, WRKFIL) are not staged; only the fields used by this module are known.
- The content/layout of SMS template 7 (its exact wording) is not in the source.

### 23.4 Commented-out / removed code

- **Date/time validation block (lines 353-470):** this block is ACTIVE code, not
  commented out. The change markers seen in the leftmost columns (e.g. '02102', ' | ')
  are sequence-area annotations, not comment characters; the column 7 character is a
  blank, which makes every line in the block executable (SGM525 calendar check,
  DAT506 year-range check, DAT512 + INVCAL + TBLF04 day-of-week resolution, the
  "new classes only" rule, commencement date >= system date, time-not-blank ERR,22,
  time range 0000-2359 ERR,14, same-day time ERR,13, CHKOPN operation-hours check
  ERR,23). See BR-007 and V-015 to V-023.
- **GETPHN, former implementation (lines 881-899, marker 11080):** the earlier
  MKTSTE lookup (chain by school plus phone, or by the name keylist) is commented out;
  the current GETPHN (lines 860-879, SETLL/READ counting 'S' contacts) is active and
  called from the contact validation (line 473).
- **Household master file *STHHD:** the file specification and the CHAIN to it are
  commented out (25/11/2022); the household phone list (SSTHHYL1) replaced it.
- **Message assembly variants:** the 11/08/2010 assembly of the two text parts and the
  earlier screen-preview assembly (including the school name into the part-2 slot) are
  present in the staged source alongside the 17/12/2024 preview line; the active
  preview is built from the two returned text parts, and the per-student rows written
  on Accept always carry both parts.
- **Parameter list:** the former 160-character message-text parameter is commented out
  and replaced by the two-part text parameters (256 + 203), matching the controller's
  9-parameter call.
- **Unassigned error array entries:** ERR,5 (date not blank), ERR,11 (date between
  actual start and end), ERR,17 ("This SMS is only for New Classes"), ERR,19 (date
  >= class actual start date), and ERR,21 (duplicate of ERR,23) are not referenced by
  active code; their checks are superseded by the rules in BR-007.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability (definition) |
|---|---|---|
| SGMCLS | Read | Not found (staging mirror of BIBASSRC) |
| SGMCLJ | Read | Not found |
| SGMCLJL1 | Read (logical) | Not found |
| SGMCCU | Read | Not found |
| TBLSTR | Read | Not found (JDA Store Table) |
| STCMSX | Read | Not found |
| SSTMTML2 | Read | Not found |
| SSTMSX | Read | Not found |
| SSTMST | Read | Not found |
| SSTHHYL1 | Read | Not found |
| MKTSMT | Read | Not found |
| MKTSTE | Read (SETLL/READ, subroutine GETPHN) | Not found |
| OPTIONE | Read (chain key 0183) | Not found |
| OPTIONS | Read (chain key 8220) | Not found |
| SGMOPN / SGMOPD | Read (subroutine CHKOPN, operation hours) | Not found |
| INVCAL | Read (CHAIN, day code of the commencement date) | Not found |
| MENUCTL | Read | Available (CTLSRC) |
| WRKLBL / WRKLBLL1 / WRKFIL | Update | Not found (work files) |

### A.2 Programs

| Program | Availability |
|---|---|
| SST876 / SST876CL | This module (staged) |
| SGM580 | Available (staged in _SUBPROGRAMS per README) |
| MBRGET | Available (staged in _SUBPROGRAMS per README) |
| ADDMBR | Available (staged in _SUBPROGRAMS per README) |
| ZAPMBR | Available (staged in _SUBPROGRAMS per README) |
| ADDLFMBR | Available (CTLSRC) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| DAT512 | Available (CTLSRC; staged as placeholder) |
| SGM525 | Available (staged in _SUBPROGRAMS) |
| DAT506 | Available (staged in _SUBPROGRAMS) |
| TBLF04 | Available (CTLSRC) |
| SGM602 | Available (staged folder SGM602_Class_Master_Enquiry) |
| SGM601 | Available (staged in _SUBPROGRAMS per README) |
| SGM527 | Available (staged in _SUBPROGRAMS per README) |
| SST509 | Available (staged in _SUBPROGRAMS) |
| GETALP | Available (staged in _SUBPROGRAMS per README) |
| SST895 | Not found |
| SST862 | Not found |
| CHKMBL | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SST876FM | This module (staged) |

### A.4 Printer Files

None.

### A.5 Summary

3 source files staged (CLP, RPG, DSPF); 19 program dependencies of which 16 are
available in staging and 3 are Not found (SST895, SST862, CHKMBL); 21 database file
dependencies of which only MENUCTL is confirmed available; no printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SST876CL.CLP | 53 | 01_SOURCE_FILE\SST876CL_To_Remind_New_Class_Commence\SST876CL.CLP |
| SST876.RPG | 1073 | 01_SOURCE_FILE\SST876CL_To_Remind_New_Class_Commence\SST876.RPG |
| SST876FM.DSPF | 216 | 01_SOURCE_FILE\SST876CL_To_Remind_New_Class_Commence\SST876FM.DSPF |

Full text is in the staged source folder listed above.

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 functional specification rebuilt from staged source (S608 batch) |

---

## Appendix D: Program Call Matrix

### D.1 SST876CL.CLP

| CALL Target | Purpose | Staged? |
|---|---|---|
| SGM580 | Auth gate (SCH, level 1, PRGNM 'SST876') | Available |
| MBRGET | Work member name | Available |
| ADDMBR | Create WRKLBL and WRKFIL members | Available |
| ADDLFMBR | Create WRKLBLL1 member | Available (CTLSRC) |
| SST876 | Main program (9 parameters) | This module |
| SST895 | SMS send/log (6 parameters, on OK) | Not found |
| ZAPMBR | Zero the three work members | Available |

### D.2 SST876.RPG

| CALL Target | Purpose | Where in Flow | Staged? |
|---|---|---|---|
| DATE10 | Current date (with century) | Initialisation | Available (CTLSRC) |
| DAT507 | YMD/DMY conversions (many call sites) | Initialisation, defaults, date validation | Available (CTLSRC) |
| SGM525 | Calendar-date validity check (DDMMYYYY) | Screen 1, date validation (line 363) | Available |
| DAT506 | Year-range check, message from options | Screen 1, date validation (line 373) | Available |
| DAT512 | Century + YYMMDD split (calendar key) | Screen 1, date validation (line 389) | Available (CTLSRC) |
| SGM602 | Class search (default school scope) | Screen 1, Cmd02 | Available |
| SGM527 | Cross-school authority | Screen 1, class validation | Available |
| SST862 | School contact selection | Screen 1, Cmd03 / auto-offer | Not found |
| SGM601 | Class detail | Screen 1 Cmd05, Screen 2 Cmd03 | Available |
| SST509 | Age calculation | LDSFLE, per student with birth date | Available |
| CHKMBL | Mobile format check | LDSFLE (own number), GETHHY (household) | Not found |
| TBLF04 | Day-code description | Screen 1 context (day display) | Available (CTLSRC) |
| GETALP | (subroutine, calls GETALP program) | Class-not-found message | Available |

---

*End of SST876 Functional Specification (Business View v2.0)*
*All statements traced to local staged source: SST876.RPG, SST876CL.CLP, SST876FM.DSPF*
*Document standard: Business View v2 | December 2026*
