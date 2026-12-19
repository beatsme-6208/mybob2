# SST571 -- To Inform Urgent Matters By Sch
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location in This Doc |
|---|---|---|---|
| Fig 1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Fig 2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Fig 3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Fig 4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 12 / 9A.2 |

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

The To Inform Urgent Matters By Sch module (SST571 / SST571CL) lets an authorised school
user compose an urgent-matters SMS (a fixed template, pre-filled into a single editable
field), pick the school base and the SMS school contact, enter a Date From / Date To
period (the Date From must be on or after the system date -- no backdating), review the
list of students of the school's classes whose enrolment overlaps the period, select the
students, and hand the selected recipients to the shared SMS sending chain. The phone
used for each student is decided by the household age limit: students at or above the
limit must have a valid personal handphone, younger students fall back to a household
contact phone. The accepted students and the composed message are written to per-session
work files, and the controller calls the shared SMS sending program (SST951) with the
result.

### 1.1 Source Files Analyzed

| File | Type | Staged Path |
|---|---|---|
| SST571CL.CLP | CL Controller | 01_SOURCE_FILE\SST571CL_To_Inform_Urgent_Matters_By_Sch\SST571CL.CLP |
| SST571.RPG | Main screen RPG | 01_SOURCE_FILE\SST571CL_To_Inform_Urgent_Matters_By_Sch\SST571.RPG |
| SST571FM.DSPF | Display File | 01_SOURCE_FILE\SST571CL_To_Inform_Urgent_Matters_By_Sch\SST571FM.DSPF |

### 1.2 Scope

This specification covers the staged sources only. The internal behaviour of SST951 (the
SMS dispatcher), SST862 (school contact search), CHKMBL (mobile format check), SST509
(age computation), SGM526 (school search), SGM527 (school authority), SGM601 (class
info), SGM663 (student detail), SGM525/DAT506/DAT507/DAT512 (date utilities), and the
layouts of OPTIONS / OPTIONE / SGMCLSL2 / SGMCLJ / SGMCLML1 / SSTMTFL1 / SSTMTML2 /
INVCAL / SSTMSX / SSTMST / SSTHHYL1 / MKTSMT / MKTSTE / TBLSTR / WRK* is Unable to
determine from source code (not staged). The controller chain is documented at its
interface only.

---

## 2. Program Overview

### 2.1 SST571CL -- CL Controller

**Purpose:** Authenticate the School User and wrap the screen program with per-session
work files.

**Behaviour (from staged source):**
1. Declare message, work member, and access-level variables (&MSGTX1 256A, &MSGTX2 203A,
   &MINLVL = 1, &PRGNM = 'SST571').
2. Retrieve the IBM i user profile (RTVUSRPRF) and call SGM580 with program type 'SCH',
   minimum level 1, program name 'SST571'. If the returned code is not 'OK', go to ENDALL
   and end silently.
3. Obtain a work member name (MBRGET) and create members in WRKLBL, WRKLBLL1, WRKFIL,
   and WRKAUD (ADDMBR / ADDLFMBR); override the files to that member (OVRDBF,
   SHARE(*YES) on the first three).
4. Call the screen program SST571, passing the user number, default school, message
   headers, reference source, school, the two message segments, and the status.
5. If the returned status is 'OK', call SST951 (the shared SMS sender) with message
   source, type, school number, reference source, and the two message segments.
6. On exit (label END): remove all overrides (DLTOVR *ALL) and zero the four work
   members (ZAPMBR x4).

**Called by:** the menu / calling job. **Calls:** SGM580, MBRGET, ADDMBR, ADDLFMBR,
SST571, SST951, ZAPMBR.

**Observation:** two commented-out DCL lines remain in the controller (a 160-character
&MSGTXT variable, and a 230-character &*XT2H variable dated 16/7/24), and a commented-out
older variant of the SST571 call that passed &*XT2H. This controller prepares four work
files (the weekday audit file WRKAUD is added compared with the month-based siblings).

### 2.2 SST571 -- Main Screen RPG

**Purpose:** Three-stage screen program: compose the urgent message text (single field),
set up the school base, contact, and Date From / Date To period (future only), and
select the student recipients.

**Files:**
- SST571FM (CF, workstn, KINFDS INFDS) -- display file (SCRN0, SCRN1, SCRN2, SCRN3,
  SCRN4).
- MENUCTL, OPTIONS, OPTIONE, TBLSTR, INVCAL, SGMCLML1, SGMCLSL2, SGMCLJ (SGMCLJL1),
  SSTMSX, SSTMST, SSTHHYL1, SSTMTML2, SSTMTFL1, MKTSMT, MKTSTE (IF, disk) -- read-only.
- *STHHD (IF, disk) -- present but disabled (15122).
- WRKLBLL1 (UF, K, A), WRKFIL (UF, K, A), WRKAUD (UF, K, A) -- session work files.

**Subroutines:**
- LDSFLE -- load the subfile: normal classes (weekday gate) and active on-demand classes
  (session window).
- GETNSL -- read student-class records for a class and apply the period-overlap filter.
- GETPHN -- count/auto-fill the school's 'S'-type SMS contacts.
- GETMST -- look up the student name, compute the age (SST509), validate the personal
  handphone for adults; household fallback for younger students.
- GETHHY -- household contact fallback (first valid phone).
- GETTYP -- map the household contact type to the label (Father/Mother/Guardian).
- INTDTL -- initialise a subfile row.

**Key variables (business meaning):**
- CANCOD (status to controller: 'OK'/'NK'), YTXT2H (the editable message text),
  YTRNUM/YTRNAM (school base and name), WTEPHN (contact phone), TSNAM (name in SMS),
  VFRDT/VTODT (Date From / Date To, DMY display), WFRDT/WTODT (period in YMD),
  YDYFR/YDYTO (weekday literals), WMHTXT (preview), WMHTX1/WMHTX2 and MSGTX2 (message
  segments), WSYSD (system date), WBALN (SMS balance), WAGEL (household age limit),
  WCNT (selectable count), ZCNT (new writes on accept), YCMTYP ('N' = normal class,
  'D' = on-demand).

**Called by:** SST571CL. **Calls:** SGM526, SGM527, SST862, SGM601, SGM663, SGM525,
DAT506, DAT507, DAT512, DATE10, SST509, CHKMBL, plus the file chains/reads listed in
Appendix A.

### 2.3 SST571FM -- Display File

**Record formats:** SCRN0 (message text screen, marker "SST571-1"), SCRN1 (school/
contact/dates/preview, marker "SST571-2"), SCRN2 (subfile control, marker "SST571-3"),
SCRN3 (subfile row), SCRN4 (overlay: error line, command keys, Sel help).

**Command keys:** SCRN0: Cmd01, Cmd07. SCRN1: Cmd01, Cmd02 (Search School), Cmd03
(School Contact#, shown when indicator 62 is on). SCRN2: Cmd01, Cmd07 (Accept,
indicator 51), and ROLLUP(03) when indicator 55.

**Indicators used (business meaning):** 21 (return / error path), 22/23 (Date From /
Date To highlight), 50/51 (subfile display/empty + Cmd07), 55 (roll-up), 57 (row not
found), 61 (row not selectable), 62 (Cmd03 available), 68 (matching schedule found),
81 (preview message display).

---

## 3. Functional Specification

### 3.1 Startup Initialisation (before the loop)

1. Chain MENUCTL (key 1) for the screen header/footer.
2. Read the household age limit from OPTIONS (option 8220, field 52); if the record is
   missing the limit is 0 (every student treated as an adult).
3. Read the SMS balance from OPTIONE (option 0183, field 103); if the record is missing
   the balance is 0.
4. Obtain the system date (DATE10/DAT507, WSYSD) and the screen date.
5. Initialise the message headers: message source 'By Others', message type 'From
   School', reference source type 'C' (comment "C=Student").
6. Set the template number to 57 (hardcoded); chain MKTSMT and, if found, load the
   template text into the editable message field (YTXT2H) -- silent at startup.
7. Delete any existing records in the WRKLBLL1 and WRKFIL members (leftover cleanup).

### 3.2 Stage 1 -- SCRN0: Message Text

1. Display SCRN0 (preview + single 255-character text field, pre-filled from the
   template). Cmd01 sets status 'NK' and ends.
2. On Enter: the template must exist (else ERR,5) and be active -- status 'A' (else
   ERR,6); the message text must not be blank (else ERR,7, "Please enter your text.").
3. If the auto-resolved contact phone or name is still missing, SST862 is opened once
   for a choice.
4. On success the preview is assembled and the module moves to SCRN1.

### 3.3 Stage 2 -- SCRN1: School Base, Contact, Dates, Preview

1. Display SCRN1. Cmd01 clears the error line and returns to SCRN0. Cmd02 opens SGM526
   (authorised school search); a returned school is loaded with its TBLSTR name.
2. School validation: the School Base must not be zero (ERR,2), must exist in TBLSTR
   (ERR,3), and the user must be authorised for it (SGM527; ERR,1). On pass, Cmd03 is
   enabled (indicator 62) and the contact re-resolution flag is raised when the school
   changed.
3. Contact resolution (GETPHN): count MKTSTE rows of type 'S' for the school; exactly one
   auto-fills; otherwise SST862 opens for a choice. Cmd03 re-opens SST862. The phone
   (WTEPHN) must be present (ERR,10) and the name (TSNAM) must be present (ERR,18).
4. Date From validation: not zero (ERR,12); converted DMY -> YMD (DAT507 into WFRDT);
   valid date per SGM525 (ERR,13); in year range per DAT506 (its message shown, indicator
   22); the century + YMD (DAT512) are chained to INVCAL for the weekday literal (YDYFR);
   and the Date From must be on/after the system date (ERR,16, "Date from must be >=
   system date." -- no backdating in this module).
5. Date To validation: not zero (ERR,14); converted (DAT507 into WTODT); valid per
   SGM525 (ERR,15); in year range per DAT506 (indicator 23); not before Date From
   (ERR,17, "Date to must be >= date from."); weekday literal chained (YDYTO).
6. On a fully valid pass the weekday set is collected (3.4), the student subfile is
   loaded (LDSFLE, 3.5), and the balance gate applies; the message is reassembled.

### 3.4 Weekday Set Collection (WRKAUD)

After both dates validate: delete the existing WRKAUD records; position INVCAL at Date
From and read forward through Date To; for each calendar day, chain WRKAUD by weekday
name (DATDAY) -- if not found, write it. The result is the set of distinct weekdays
(e.g. Monday, Tuesday) occurring in the period.

### 3.5 Stage 3 -- SCRN2/SCRN3: Student Subfile and Selection

1. Normal classes (LDSFLE): position the class list (SGMCLSL2) by school. For each
   class, read its meeting schedules (SGMCLJ/SGMCLJL1): a schedule is eligible when its
   schedule end date is not before Date From, its schedule start date is not after Date
   To, and its start date is not equal to its end date. The class contributes students
   only if the schedule's meeting day of the week is in the WRKAUD weekday set. When a
   matching schedule is found, the class's students are listed once (GETNSL). Classes
   whose schedules do not position fall back to a direct chain with the same weekday
   check.
2. On-demand classes (LDSFLE): position SGMCLML1 by (class type 'D', school). A class
   contributes only if its status is 'A' (active). For each active on-demand class, the
   sessions (SSTMTFL1) with status 'W' or 'B' and a session start date within the period
   (on/after Date From and on/before Date To -- the window check is active, 20072) are
   listed as rows; the session start/end dates are shown (converted DMY), the row key
   holds the session number, and the row is marked on-demand (YCMTYP 'D').
3. Enrolment inclusion (GETNSL): a student-class record (SSTMTML2) is listed only if the
   enrolment start is not equal to the enrolment end, the enrolment start is not after
   Date To, and the enrolment end is zero or not before Date From. There is no
   GIRO/payment filter in this module; a student whose enrolment has ended is still
   listed when it overlaps the period.
4. Phone resolution (GETMST): the student name comes from SSTMSX. The age is computed
   from the birth date (SSTMST.SSBDAT) by SST509; a missing birth date gives age 0. If
   the age is on/after the household age limit (WAGEL), the personal handphone must be
   valid (not blank, '+65' prefix, CHKMBL) -- a failing own phone makes the row not
   selectable (no household fallback in this branch). If the age is below the limit,
   household contacts (GETHHY over SSTHHYL1 by household number) are read: the first
   contact with a valid phone selects the row, labelled Father/Mother/Guardian. Rows
   with a valid phone are pre-marked 'X', counted, and labelled by phone type
   (Student / Father / Mother / Guardian); rows without a valid phone are shown but not
   selectable (indicator 61).
5. Balance gate: if the selectable count exceeds the SMS balance, ERR,8 and the user
   stays on the school screen. If there are no selectable students, ERR,9.
6. On the selection screen: the subfile must not be empty (ERR,4). Sel accepts 'X'
   (count), 'I' (view: SGM601 for normal-class rows by class number; SGM663 for other
   rows by row key and class number), or blank; any other value clears the row (UPDAT)
   and shows "Pls use 'X' to select student." (ERR,11).
7. Cmd07 (Accept): a clean pass re-counts; any existing send-log records are deleted;
   for each 'X' row, the row key is chained against WRKLBLL1 (dedupe); if not already
   logged, a send-log record (WRKLBL: name, phone, school) and a message record (WRKFIL:
   row key, first segment WMHTX1, second segment MSGTX2) are written. If no 'X' rows
   remain, ERR,9. On success the sending school is returned, the status is set to 'OK',
   and the program ends.

### 3.6 Message Assembly

Segment 1 (WMHTX1) = the user-entered message text (YTXT2H, up to 255 characters).
Segment 2 (MSGTX2/WMHTX2, 203 characters) = template fragment (MSG11) + (name appeared
in SMS) + template fragment (MSG14) + (school contact phone) + trailing template
fragment (MSG16). The preview (WMHTXT, 459 characters) is the two segments
concatenated and refreshes after the contact is resolved and again before the send pass.

---

## 4. Logical Application Structure

```
Menu / calling job
   |
   +-- SST571CL (CL controller)
          |-- SGM580            (School User auth gate, type SCH, MINLVL 1)
          |-- MBRGET / ADDMBR / ADDLFMBR   (work members x4)
          |-- OVRDBF (WRKLBL, WRKLBLL1, WRKFIL, WRKAUD)
          |-- SST571 (RPG screen)
          |      |-- MENUCTL / OPTIONS / OPTIONE (read)
          |      |-- MKTSMT (chain 57)
          |      |-- TBLSTR (chain school)
          |      |-- SGM526 (Cmd02 school search)
          |      |-- SGM527 (school authority)
          |      |-- MKTSTE (GETPHN) + SST862 (contact search)
          |      |-- DAT507 / SGM525 / DAT506 / DAT512 (date validation)
          |      |-- INVCAL (weekday literals + period weekday set -> WRKAUD)
          |      |-- SGMCLSL2 -> SGMCLJ (normal classes + schedules, weekday gate)
          |      |-- SGMCLML1 -> SSTMTFL1 (on-demand classes + sessions, window active)
          |      |-- SSTMTML2 (enrolments, period overlap)
          |      |-- SSTMSX + SSTMST (name/phone/birthdate) + SST509 (age)
          |      |-- SSTHHYL1 (household fallback, younger students)
          |      |-- CHKMBL (mobile check)
          |      |-- SGM601 / SGM663 (Sel I view)
          |      |-- WRKLBL / WRKLBLL1 / WRKFIL (write/dedupe)
          |-- IF status = OK: SST951 (SMS dispatch)
          |-- DLTOVR *ALL
          +-- ZAPMBR x4
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SST571CL. SGM580 validates the School User (type 'SCH', minimum level
   1). On failure the program ends silently.
2. The controller creates the four per-session work members and calls SST571.
3. SST571 cleans the work files, loads the household age limit (OPTIONS 8220) and the
   SMS balance (OPTIONE 0183), loads template 57 into the message field, sets the
   message headers, and opens SCRN0.
4. The user edits the message text (Cmd01 returns without sending).
5. On SCRN1 the school base is confirmed or searched (Cmd02/SGM526), the contact is
   resolved (auto or SST862/Cmd03), and the Date From/Date To pair is validated
   (including the on/after-system-date guard); the distinct weekdays of the period are
   collected into WRKAUD, the student subfile loads (normal classes gated by the weekday
   set, active on-demand classes with in-period sessions, enrolments overlapping the
   period) with valid phones (own for adults, household for younger students)
   pre-selected.
6. On SCRN2/SCRN3 the user adjusts the 'X' marks (or views with 'I') and presses Cmd07;
   the selected students are written to WRKLBL/WRKFIL (deduped) and status 'OK' is
   returned.
7. The controller calls SST951 to dispatch the SMS, then removes overrides and zeroes
   the four work members.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: To Inform Urgent Matters By Sch] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Controller: create work members WRKLBL, WRKLBLL1, WRKFIL, WRKAUD, override files]
    D --> E[SST571: clear old work-file records, load template 57 text into the message field, load household age limit option, set screen date]
    E --> F[SCRN0: edit the message text, pre-filled from the template]
    F --> G{Cmd01}
    G -- yes --> H[Status NK, end, controller skips send]
    G -- no --> I{Template exists and active, text present, default school contact resolved}
    I -- no --> J[Error, redisplay SCRN0] --> F
    I -- yes --> K[SCRN1: School Base, contact, Date From and Date To, preview]
    K --> L{Cmd02 Search School}
    L -- yes --> M[Open authorised school search SGM526, load school] --> N
    K --> N{School entered, exists, authorised}
    N -- no --> O[Error: school invalid or not authorised] --> K
    N -- yes --> P[Resolve school contact: auto if one, else SST862 search; Cmd03 re-searches]
    P --> Q{Contact phone and name present}
    Q -- no --> R[Error: contact missing] --> K
    Q -- yes --> S{Date From and Date To entered, valid dates, in range, Date From on/after system date, Date To not before Date From}
    S -- no --> T[Error: date blank, invalid, out of range, too early, or inverted] --> K
    S -- yes --> U[Collect the distinct weekdays of the period from the calendar into WRKAUD]
    U --> V[Load subfile: normal classes whose scheduled day is in the period, active on-demand classes with in-period sessions, enrolments overlapping the period, own phone for adults and household fallback for younger students pre-selected X]
    V --> W{Selectable count fits SMS balance and greater than 0}
    W -- no --> X[Error: balance insufficient or no selectable student] --> K
    W -- yes --> Y[SCRN2/SCRN3: adjust Sel marks, I views class or student detail]
    Y --> Z{Sel values valid X, I or blank}
    Z -- no --> AA[Clear invalid Sel, show use X message] --> Y
    Z -- yes --> AB{Cmd07 Accept}
    AB -- no, Enter --> Y
    AB -- yes --> AC{Any X row}
    AC -- no --> Y
    AC -- yes --> AD[Clear old log records, write selected students to WRKLBL and WRKFIL, return school, status OK]
    AD --> AE[Controller: call SST951 with message headers and segments, then cleanup and zero members]
```

---

## 6. Decision Logic

| Decision | Condition | True Branch | False Branch |
|---|---|---|---|
| Auth gate (CLP) | SGM580 returns 'OK' | Prepare work files, run screen | End silently |
| Return (SCRN0) | Cmd01 | Status 'NK', end | Validate text |
| Template | MKTSMT 57 chained and status 'A' | Continue | ERR,5 / ERR,6 |
| Message text | YTXT2H not blank | Continue | ERR,7 |
| Contact auto-prompt | Phone or name still blank at startup | SST862 once | Continue |
| School zero | YTRNUM = 0 | ERR,2 | Existence check |
| School exists | TBLSTR chained | Authority check | ERR,3 |
| School authorised | SGM527 returns 'Y' | Enable Cmd03, resolve contact | ERR,1 |
| Contact count | Exactly one 'S'-type contact | Auto-fill | SST862 search |
| Contact phone | WTEPHN present | Name check | ERR,10 |
| Contact name | TSNAM present | Date From check | ERR,18 |
| Date From blank | VFRDT = 0 | ERR,12 | Format check |
| Date From valid | SGM525 passes | Year-range check | ERR,13 |
| Date From in range | DAT506 passes | System-date check | DAT506 message (ind 22) |
| Date From not backdated | WFRDT not before WSYSD | Date To check | ERR,16 |
| Date To blank | VTODT = 0 | ERR,14 | Format check |
| Date To valid | SGM525 passes | Year-range check | ERR,15 |
| Date To in range | DAT506 passes | Order check | DAT506 message (ind 23) |
| Date order | WTODT not before WFRDT | Weekday set + subfile | ERR,17 |
| Schedule window | SCJEDT not before WFRDT, SCJSDT not after WTODT, SCJSDT <> SCJEDT | Weekday check | Skip schedule |
| Schedule weekday | SCJDAY in WRKAUD set | List class students once | Skip class |
| On-demand class | SCMSTS = 'A' | Read sessions | Skip class |
| On-demand session | SFLSTS = 'W' or 'B' and SFLSDT in period (20072 window active) | List row | Skip row |
| Enrolment in period | Start <> end, start not after WTODT, end = 0 or not before WFRDT | Phone resolution | Skip student |
| Adult vs younger student | Computed age (SST509) on/after WAGEL | Own-phone check only | Household fallback |
| Own phone valid (adult) | Not blank, +65 prefix, CHKMBL pass | Pre-select 'X', label Student | Row not selectable |
| Household phone valid (younger) | First SSTHHYL1 contact passes checks | Select, label Father/Mother/Guardian | Row not selectable |
| Balance gate | Selectable count <= balance AND > 0 | Accept selection screen | ERR,8 / ERR,9 |
| Sel value | 'X' / 'I' / blank | Count / view / ignore | Clear row, ERR,11 |
| View branch (Sel I) | YCMTYP = 'N' | SGM601 by class number | SGM663 by row key + class |
| Accept | At least one 'X' row | Write work files, status 'OK' | ERR,9 |
| Dedupe | Row key found in WRKLBLL1 | Skip write | Write WRKLBL + WRKFIL |
| Send (CLP) | Status = 'OK' | Call SST951 | Skip send |

---

## 7. State Transitions

| From | Event | To |
|---|---|---|
| Menu | Auth pass | SCRN0 (text entry) |
| SCRN0 | Cmd01 | Ended (status 'NK', no send) |
| SCRN0 | Enter, validation fail | SCRN0 (error) |
| SCRN0 | Enter, validation pass | SCRN1 (setup) |
| SCRN1 | Cmd01 | SCRN0 |
| SCRN1 | Cmd02 | SGM526 search, back to SCRN1 |
| SCRN1 | Cmd03 | SST862 search, back to SCRN1 |
| SCRN1 | School/contact/dates valid | SCRN2/SCRN3 (selection) |
| SCRN2/3 | Cmd01 | SCRN1 |
| SCRN2/3 | Sel 'I' | SGM601 or SGM663, back to SCRN2/3 |
| SCRN2/3 | Cmd07, valid X rows | Ended (status 'OK', dispatch) |
| SCRN2/3 | Cmd07, no X rows | SCRN2/3 (ERR,9) |

---

## 8. Business Rules

The full business rules list is reproduced below (mirrors SST571-Business-Rules-Wiki.md).

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The CL controller
retrieves the IBM i user profile and calls SGM580 (program type 'SCH', minimum access
level 1, program name 'SST571') before preparing the work files and launching SST571. If
the check fails, the program ends silently with no message. The resolved school user
number, default school number, and access level are passed into the screen program.

Source: SST571CL.CLP lines 28-32, 47-49.

### BR-002: Access Level Minimum of 1 Required

The minimum access level required to use this module is 1, fixed in the controller
program. It cannot be changed without a source code change and recompile.

Source: SST571CL.CLP line 15.

### BR-003: The Message Uses a Hardcoded SMS Template (Number 57)

The module is locked to SMS template number 57 (hardcoded). At startup the full template
text is loaded silently into the editable message field; on the text screen pass and
again just before the preview assembly, the template must exist and be active (status
'A'), otherwise no message can be composed or sent.

Business Impact:
- Missing template: "Template Message does not exist."
- Inactive template: "Template Message is not active, not allow to send."

Note: the template number was changed from 33 to 57 in 150724 (see the RPG header).

Source: SST571.RPG lines 163-185, 207-221, 253-260.

### BR-004: The Message Text Is Pre-filled and Must Not Be Blank

The message field (255 characters, SCRN0, YTXT2H, labelled "Location, Date and Time:")
is pre-filled with the complete template text, so the user only types/adjusts the
specifics (for example a road name, date and time). On the text screen pass the field
must not be blank ("Please enter your text."). The field was extended from 227 to 255
characters in 150724.

Source: SST571.RPG lines 165-185, 223-229, and the RPG header (150724 change note).

### BR-005: The Full Message Is Assembled From the User Text and the Contact

The complete message is built as two segments: segment 1 = the user-entered text
(YTXT2H, up to 255 characters); segment 2 = (template fragment) + (name appeared in SMS)
+ (template fragment) + (school contact phone) + (trailing template fragment). The
preview (WMHTXT) is the two segments concatenated and refreshes after the contact is
resolved and before the send pass. The exact wording of the fragments is held in the
template record, not in this program.

Source: SST571.RPG lines 261-276 and 534-544.

### BR-006: The School Base Uses the Default School and Must Exist and Be Authorised

On the first pass the user's default school (from the SGM580 result) is used to
pre-resolve the contact. The School Base number (3 digits) must not be zero, must exist
in the School Master (TBLSTR), and the signed-in user must be authorised for it (SGM527).
Any failure is shown on the error line. Once a school passes validation, the Cmd03
(School Contact#) label is enabled.

Business Impact:
- Zero: "Please enter a valid school code."
- Not in School Master: "School code does not exist."
- Not authorised: "You are not authorised to send sms for this store."

Source: SST571.RPG lines 232-250 and 307-342.

### BR-007: Cmd02 Opens the Authorised School Search

Cmd02 (Search School) opens the authorised-school search program (SGM526) with the
signed-in user's internal user number. If a school is returned, it is loaded as the
School Base and the School Master name is displayed; the screen then refreshes (running
the full school validation).

Source: SST571.RPG lines 291-303.

### BR-008: The SMS School Contact Is Resolved Automatically or by Search

For the School Base, the module reads the SMS school contact file (MKTSTE) and counts
only contact rows of type 'S' (school contact). If the school has exactly one such
contact, the phone and name are filled automatically. If there are zero or several, the
school-contact search program (SST862) is opened and the user's choice is loaded. At
startup, if the auto-fill did not produce a phone or a name, SST862 is opened. The
contact phone and the "Name Appeared in SMS" must both be present before the date
validation runs:
- No phone: "Contact phone number not found.Pls check SMS school contact file."
- No name: "Store Name is blank, check School Contac# !"

Cmd03 (School Contact#), shown once a valid school is entered, opens the same search
again.

Source: SST571.RPG lines 232-250, 345-372, 375-384, GETPHN lines 825-843.

### BR-009: Date From Must Be Entered, Valid, In Range, and On/After the System Date

The Date From (8 digits, day-month-year) must not be zero, must be a valid date (checked
by the shared date validator SGM525), must be within the allowed year range (checked by
DAT506, which also supplies the specific range error message), and must be on or after
the system date (no backdating in this module -- the backdatable sibling module is
SST590). The day-of-week literal for the date is then read from the calendar file
(INVCAL) for display.

Business Impact:
- Blank date: "Date from must not be blank !"
- Invalid date: "Date from must be in YYYYMM format." (wording says YYYYMM; the check is
  a day-month-year format check -- a wording quirk in the source)
- Out-of-year-range: the message returned by DAT506 is shown.
- Before the system date: "Date from must be >= system date."

Source: SST571.RPG lines 389-441.

### BR-010: Date To Must Be Entered, Valid, In Range, and Not Before Date From

The Date To (8 digits, day-month-year) is validated the same way as Date From (non-zero,
valid date, year range) and must not be before Date From. The day-of-week literal for
the date is read from the calendar file for display.

Business Impact:
- Blank date: "Date to must not be blank !"
- Invalid date: "Date to must be in YYYYMM format."
- Out-of-year-range: the message returned by DAT506 is shown.
- Date To before Date From: "Date to must be >= date from."

Source: SST571.RPG lines 444-494.

### BR-011: The Distinct Weekdays of the Period Are Pre-loaded

After both dates validate, the module clears the session audit file (WRKAUD) and scans
the calendar file (INVCAL) from Date From through Date To, recording the set of distinct
weekday names (e.g. Monday, Tuesday...) that occur in the period. This set is used to
decide which normal-class schedules are active in the period. The weekday name is stored
in the WRKAUD record field WRKCEN.

Source: SST571.RPG lines 496-516.

### BR-012: Normal Classes Are Included When Their Scheduled Day Falls in the Period

For the school, each class (SGMCLSL2) has its meeting schedules read (SGMCLJL1, one or
more per class). A schedule is eligible only if its schedule end date is not before
Date From, its schedule start date is not after Date To, and its start date is not equal
to its end date. The class contributes students only if the schedule's meeting day of
the week is one of the weekdays that occur in the period (from BR-011). When a matching
schedule is found, the class's students are listed once (the first matching schedule
triggers the listing). Classes whose schedules do not position fall back to a direct
chain with the same weekday check.

Source: SST571.RPG LDSFLE lines 684-726.

### BR-013: On-Demand Classes Contribute Eligible Sessions

On-demand classes for the school (SGMCLML1, keyed by class type 'D' and school) are
included when the class is active (status 'A'). For each active on-demand class, the
session records (SSTMTFL1) with status 'W' or 'B' and a session start date within the
period (on/after Date From and on/before Date To) are listed as rows of that class. The
session start-date window check is ACTIVE in this module (20072). The session start/end
dates are shown on the subfile row (converted to day-month-year), the row key holds the
session number, and the row is marked as an on-demand row (class type 'D'). The
phone/name resolution for the row uses the session number as the lookup key; a row whose
lookup fails is shown but not selectable.

Source: SST571.RPG LDSFLE lines 729-774.

### BR-014: Enrolments Are Listed When They Overlap the Period

For a contributing normal class, each student-class record (SSTMTML2) is listed only
if: the enrolment start date is not equal to the enrolment end date, the enrolment start
date is not after Date To, and the enrolment end date is either zero or not before Date
From. A student who is currently inactive (quit or enrolment ended) is still listed when
the enrolment overlaps the chosen period. There is no GIRO/payment filter in this module.

Source: SST571.RPG GETNSL lines 780-821.

### BR-015: The Household Age Limit Decides Between Own Phone and Household Phone

The module reads the household age limit from the system options file (OPTIONS, option
8220, field 52); if the option record is missing, the limit is 0 (every student is
treated as an adult). For each student with a birth date (SSTMST), the age is computed by
the shared age program (SST509, birth date + system date); a missing birth date gives
age 0. If the student's age is on/after the household age limit, the student's OWN
handphone is used and must be valid for the row to be selectable (no household fallback
applies in this branch). If the student's age is below the limit, the module goes
directly to the household fallback (BR-017). The commented-out code around this block
shows the intent: "age >= household age limit, skip rec cos only allow parents HP" --
in the active code the adult branch validates the own phone instead of skipping.

Source: SST571.RPG lines 17, 40-41 (OPTIONS F-spec and I-spec, 16074), lines 118-122
(OPEN OPTIONS; CHAIN 8220; not found -> WAGEL = 0; field 52 -> WAGEL), GETMST lines
853-868 (AGE = 0; if SSBDAT <> 0 CALL SST509), lines 871-872 (comment + AGE IFGE WAGEL
active), line 919 (ELSE -> EXSR GETHHY).

### BR-016: A Valid Own Handphone Is Required for Adult Selection

For students whose computed age is on/after the household age limit (see BR-015; a
student with no birth date has age 0, which is an "adult" only when the limit is 0), the
personal handphone (from the student contact record) is checked: it must not be blank,
must start with '+' immediately followed by '+65' (the '+65' prefix is stripped before
the format check), and must pass the shared mobile-format program CHKMBL. Students that
pass are pre-marked 'X', counted, and shown with phone-type label "Student"; students
that fail are shown but not selectable (blank Sel, row highlighted).

Source: SST571.RPG GETMST lines 873-909. CHKMBL internals: Unable to determine from
source code (not staged).

### BR-017: Household Handphone Fallback for Younger Students

For students below the household age limit, the module reads the household contact
logical file (SSTHHYL1) by the student's household number (without using the student's
own phone). For each household contact it applies the same '+65' prefix and format
validation; the first household contact with a valid phone is used: the student becomes
selectable ('X'), is counted, and the phone-type label shows the contact's role (Father,
Mother, or Guardian). If no household contact is valid, the student remains not
selectable.

Technical note: an earlier version read the household master (*STHHD) directly; that
chain is commented out (15122) and the household logical (SSTHHYL1) read replaced it.

Source: SST571.RPG line 919 (EXSR GETHHY in the age-below-limit branch), GETHHY lines
940-980, GETTYP lines 984-996, F-spec line 27 (15122F*STHHD disabled).

### BR-018: The SMS Balance Must Cover the Selectable Students

After the subfile is loaded, if the number of selectable (valid-handphone) students
exceeds the school's remaining SMS balance, "SMS bal qty is not sufficient for this
school to send message." is shown. If there are no selectable students at all, "There is
no record selected for SMS to be sent." is shown and the user stays on the school
screen.

Source: SST571.RPG lines 124-126 (balance from OPTIONE 0183 field 103; 0 if the record
is missing), lines 521-532 (WCNT IFGT WBALN -> ERR,8; WCNT IFEQ 0 -> ERR,9).

### BR-019: Sel Accepts X (Select) or I (View) Only

In the Sel column the user may key 'X' (select this student) or 'I' (view). 'I' opens
the class-information program (SGM601) for normal-class rows (by class number), or the
student-detail program (SGM663) for on-demand and other rows (by row key and class
number); a viewed row is not counted as selected. Any other non-blank value is cleared
on the row (the row is updated) and "Pls use 'X' to select student." is shown on the
next pass.

Source: SST571.RPG lines 575-601.

### BR-020: Cmd07 (Accept) Writes the Selected Students to the Work Files

Pressing Cmd07 (Accept) after a clean Sel validation first deletes any existing records
in the session log, then scans all subfile rows. For each 'X'-marked row not already
present in the session log (checked by row key against the work-file logical WRKLBLL1),
the module writes: (a) a send-log record with the student name, handphone, and school
(WRKLBL: WSNAME, WSADD1, WSPOST/WTRNUM); and (b) a message record with the row key, the
first message segment (WMHTX1, the user text), and the second message segment (MSGTX2,
the contact block) (WRKFIL: WFKYF1, WFDAF1, WFDAF2). Rows without 'X' are cleared on the
screen. If no 'X' rows remain, "There is no record selected for SMS to be sent." is
shown. On success the sending school number is returned to the controller and the status
is set to 'OK'.

Source: SST571.RPG lines 619-663 (line 662, the return of the entered text as a message
header, is commented out); line 551 (Z-ADD YTRNUM OUTSTR) sets the sending school.

### BR-021: The Controller Sends Via the Shared SMS Sender on Status OK

After SST571 returns, the controller continues only when the status is 'OK'. It then
calls the shared SMS sending program SST951 with the message source ('By Others'),
message type ('From School'), the school number (returned by the program), the reference
source type 'C' (initialised in the screen program, "C=Student"), and the two message
segments. On exit, all overrides are removed and the four work members (WRKLBLL1,
WRKLBL, WRKFIL, WRKAUD) are zeroed. The internal behaviour of SST951 is Unable to
determine from source code (not staged).

Source: SST571CL.CLP lines 47-58.

### BR-022: Cmd01 (Return) Exits Without Sending

Pressing Cmd01 (Return) on the text screen sets the status to 'NK' and ends the program;
pressing Cmd01 on the school or selection screens returns to the previous screen without
sending. The controller sees a status other than 'OK' and skips the SMS sending call
entirely.

Source: SST571.RPG lines 202-205, 287 and 562, and SST571CL.CLP line 50.

### BR-023: Leftover Work-File Records From a Previous Session Are Deleted

At startup the module positions at the first record of the session work files and deletes
any existing records in the WRKLBL (via its logical WRKLBLL1) and WRKFIL members. The
WRKAUD (weekday) member is cleared again, and re-loaded, each time the date pair passes
validation, and the session log is re-deleted again on the Accept pass. So each session
starts with an empty log even if the same member was reused.

Source: SST571.RPG lines 144-157, 496-501, and 619-625.

---

## 9. User Stories

The full user stories are reproduced below (mirrors SST571-User-Stories.md).

### US-001 | Secure Access to the Urgent-Matters SMS

**As a** system operator, **I want to** the module to verify that only registered School
Users with at least access level 1 can open this screen, **so that** only authorised
school staff can initiate urgent-matters SMS to students.

Acceptance criteria:
- Given a user profile without a registered School User account, or with an access level
  below 1, then selecting the menu option ends the program silently.
- Given a registered School User with access level 1 or higher, then the controller
  prepares the four per-session work-file members and the message text screen opens.
- The screen shows the notice that all SMS sent will be logged and the user is
  responsible for the message contents.

Business Rules Covered: BR-001, BR-002.

### US-002 | Compose the Urgent Message From the Fixed Template (Single Editable Field)

**As a** school administration user, **I want to** the message to be pre-filled from the
standard urgent-matters template into a single editable field, **so that** the urgent
SMS follows the standard wording and I only type the specifics (location, date and
time).

Acceptance criteria:
- The message field (255 characters, labelled "Location, Date and Time:") is pre-filled
  with the full text of SMS template number 57 (hardcoded).
- Missing template -> "Template Message does not exist."; inactive template -> "Template
  Message is not active, not allow to send."
- Blank message field -> "Please enter your text."
- The full message preview (user text + contact block) is shown and refreshes after the
  contact is resolved and before the send pass.

Business Rules Covered: BR-003, BR-004, BR-005.

### US-003 | Choose the School Base and the SMS School Contact

**As a** school administration user, **I want to** confirm the school to send from (my
default is loaded on the first pass) and have the correct school contact phone and name
used in the message, **so that** students receive an SMS that identifies the right school
and contact number.

Acceptance criteria:
- Zero School Base -> "Please enter a valid school code."; not in School Master -> "School
  code does not exist."; not authorised -> "You are not authorised to send sms for this
  store."
- Exactly one school-type contact -> phone and name auto-filled.
- No contact or several -> SST862 opens for a choice; Cmd03 re-opens the search.
- Missing phone -> "Contact phone number not found.Pls check SMS school contact file.";
  blank name -> "Store Name is blank, check School Contac# !"

Business Rules Covered: BR-006, BR-007, BR-008.

### US-004 | Enter the Date From / Date To Period (Present or Future Only)

**As a** school administration user, **I want to** specify a Date From and a Date To
(day-month-year) for the period of the urgent matter -- starting no earlier than today --
and have the system verify the dates, **so that** the recipient list covers exactly the
students enrolled during that upcoming period.

Acceptance criteria:
- Blank Date From -> "Date from must not be blank !"; invalid -> "Date from must be in
  YYYYMM format."; out of range -> the year-range message from the shared date check.
- Date From before the system date -> "Date from must be >= system date." (no
  backdating).
- Blank Date To -> "Date to must not be blank !"; invalid -> "Date to must be in YYYYMM
  format."; out of range -> the year-range message from the shared date check.
- Date To before Date From -> "Date to must be >= date from."
- Valid period -> the distinct weekdays of the period are collected and the student list
  is built for that period; the weekday of each date is echoed next to it.

Business Rules Covered: BR-009, BR-010, BR-011.

### US-005 | Review and Select the Students Enrolled in the Period

**As a** school administration user, **I want to** see the students enrolled in the
school's classes during the chosen period -- with each student's phone resolved by age
(own handphone for adults, household contact phone for younger students) -- pre-selected
where a valid number exists, **so that** I can adjust the recipient list before sending.

Acceptance criteria:
- The subfile lists students whose enrolment overlaps the period, from (a) normal
  classes whose scheduled meeting day occurs within the period, and (b) active on-demand
  classes with eligible sessions (status 'W' or 'B', session start date in the period).
- A student currently inactive but enrolled in the period is still listed (no
  GIRO/payment filter).
- A student at/above the household age limit must have a valid own handphone; a blank or
  invalid own phone makes the row not selectable (no household fallback for adults).
- A student below the household age limit is matched to the first valid household
  contact (labelled Father, Mother, or Guardian).
- No valid phone -> row shown but not selectable.
- Valid phone -> pre-marked 'X', counted, labelled Student / Father / Mother / Guardian.
- Selectable count exceeds the balance -> "SMS bal qty is not sufficient for this school
  to send message."; none selectable -> "There is no record selected for SMS to be sent."
- Sel 'I' opens the class information (normal classes) or the student detail, not
  counted.
- Any other Sel value is cleared with "Pls use 'X' to select student."

Business Rules Covered: BR-012, BR-013, BR-014, BR-015, BR-016, BR-017, BR-018.

### US-006 | Accept and Hand the Selected Students to the SMS Sending Chain

**As a** school administration user, **I want to** press Cmd07 to accept the selection
and have every selected student logged with the composed message, **so that** the SMS
chain can dispatch one SMS per selected student (or household contact).

Acceptance criteria:
- Cmd07 with at least one 'X' row -> a send-log record (name, handphone, school) and a
  message record (row key, user-text segment, contact-block segment) are written per
  selected student (deduped), and the sending school and status 'OK' are returned.
- Cmd07 with no 'X' rows -> "There is no record selected for SMS to be sent."
- Status 'OK' -> the controller calls SST951; the sender's internal behaviour is Unable
  to determine from source code (not staged).

Business Rules Covered: BR-019, BR-020, BR-021.

### US-007 | Return Without Sending

**As a** school administration user, **I want to** leave the module at any time without
sending, **so that** a changed mind costs nothing and nothing is logged.

Acceptance criteria:
- Cmd01 on the text screen -> status 'NK', program ends, controller skips the send.
- Cmd01 on the school screen -> error line cleared, step back to the text screen.
- Cmd01 on the selection screen -> step back to the school screen without sending.
- Any end without status 'OK' -> no SMS dispatched; the controller still removes the
  overrides and zeroes the four work members.
- Re-entering the date pass -> leftover session work-file records are deleted first.

Business Rules Covered: BR-022, BR-023.

## 9A. Embedded ERD (Business View)

The full ERD content is embedded below (mirrors SST571-ERD.md).

### 9A.1 Entity Overview

Nineteen database files are accessed by the SST571 module. Fifteen are read-only
reference or configuration files; four are per-session work files. The household master
*STHHD appears in the F-spec but is disabled (15122) and is not accessed at runtime.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| SMS Template Master | MKTSMT | SCSRC (inferred) | Template number (57 used) | Supplies the fixed message frame and pre-fill (status must be 'A') |
| School Master | TBLSTR | CTLSRC/MMSRC | School number | Validates the School Base and supplies the school name |
| SMS School Contact | MKTSTE | SCSRC (inferred) | School number (sequential read) | School-type contacts; phone + name shown in the SMS |
| System Options (Age Limit) | OPTIONS | SCSRC (inferred) | Option number (8220 chained) | Household age limit (field at position 52) |
| Class List | SGMCLSL2 | SCSRC (inferred) | School number (positioned) | Normal classes at the school |
| Class Meeting Schedule | SGMCLJ (SGMCLJL1) | SCSRC (inferred) | Class number (positioned) | Meeting day-of-week and schedule window per class |
| On-Demand Class List | SGMCLML1 | SCSRC (inferred) | Class type 'D' + school (positioned) | Active on-demand classes |
| On-Demand Session | SSTMTFL1 | SCSRC (inferred) | On-demand class number (positioned) | Eligible sessions (status 'W' or 'B', start date in period) |
| Student-Class Registration | SSTMTML2 | SCSRC (inferred) | Class number (positioned) | Per-class student enrolments with dates |
| Calendar | INVCAL | SCSRC (inferred) | Century + year-month-day (chained) | Weekday literals; distinct weekday set of the period |
| Student Master | SSTMSX | SCSRC (inferred) | Student number | Student name |
| Student Contact | SSTMST | SCSRC (inferred) | Student number | Student's personal handphone and birth date (age) |
| Household Contact | SSTHHYL1 | SCSRC (inferred) | Household number (positioned) | Household phone fallback with contact role (younger students) |
| System Options (SMS Balance) | OPTIONE | SCSRC (inferred) | Option number (0183) | Supplies the school SMS balance (field at position 103) |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| Session Send Log | WRKLBL / WRKLBLL1 | -- | Multi-member (member per run) | Per-recipient send-log records; dedupe key (row key) |
| Session Message File | WRKFIL | -- | Multi-member (member per run) | Per-recipient message records (row key + two segments) |
| Session Weekday Audit | WRKAUD | -- | Multi-member (member per run) | Set of distinct weekday names occurring in the period |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SMS_TEMPLATE_MASTER {
        numeric TemplateNumber PK
        string TemplateStatus
        string TemplateText
    }
    SCHOOL_MASTER {
        numeric SchoolNumber PK
        string SchoolName
    }
    SMS_SCHOOL_CONTACT {
        numeric SchoolNumber FK
        string ContactType
        string ContactPhone
        string ContactName
    }
    AGE_LIMIT_OPTION {
        numeric OptionNumber PK
        numeric HouseholdAgeLimit
    }
    CLASS_LIST {
        numeric ClassNumber PK
        numeric SchoolNumber FK
    }
    CLASS_SCHEDULE {
        numeric ClassNumber FK
        date ScheduleStart
        date ScheduleEnd
        string MeetingDay
    }
    ONDEMAND_CLASS {
        numeric ClassNumber PK
        numeric SchoolNumber FK
        string ClassStatus
    }
    ONDEMAND_SESSION {
        numeric SessionNumber
        numeric OnDemandClassNumber FK
        string SessionStatus
        date SessionStart
        date SessionEnd
    }
    STUDENT_CLASS_REG {
        numeric StudentNumber
        numeric ClassNumber FK
        date EnrolStart
        date EnrolEnd
        numeric HouseholdNumber
    }
    CALENDAR {
        numeric Century
        numeric YearMonthDay PK
        string DayOfWeekLiteral
        string DayOfWeek
    }
    STUDENT_MASTER {
        numeric StudentNumber PK
        string StudentName
    }
    STUDENT_CONTACT {
        numeric StudentNumber FK
        string Handphone
        date BirthDate
    }
    HOUSEHOLD_CONTACT {
        numeric HouseholdNumber FK
        string Handphone
        string ContactType
    }
    BALANCE_OPTION {
        numeric OptionNumber PK
        numeric SmsBalanceAtField103
    }
    SESSION_SEND_LOG {
        numeric RowKey
        string StudentName
        string Handphone
        numeric SchoolNumber
    }
    SESSION_MESSAGE_FILE {
        numeric RowKey
        string MessageSegment1
        string MessageSegment2
    }
    SESSION_WEEKDAY_AUDIT {
        string Weekday
    }
    SCHOOL_MASTER ||--o{ CLASS_LIST : "normal classes located at"
    SCHOOL_MASTER ||--o{ ONDEMAND_CLASS : "on-demand classes located at"
    SCHOOL_MASTER ||--o{ SMS_SCHOOL_CONTACT : "contacts registered for"
    CLASS_LIST ||--o{ CLASS_SCHEDULE : "schedules per class"
    ONDEMAND_CLASS ||--o{ ONDEMAND_SESSION : "sessions per on-demand class"
    CLASS_LIST ||--o{ STUDENT_CLASS_REG : "enrolments in class"
    ONDEMAND_CLASS ||--o{ STUDENT_CLASS_REG : "enrolments in on-demand class"
    STUDENT_MASTER ||--o{ STUDENT_CLASS_REG : "enrolled in"
    STUDENT_MASTER ||--o| STUDENT_CONTACT : "contact record for"
    STUDENT_CONTACT }o--o{ HOUSEHOLD_CONTACT : "younger students fall back to"
    CALENDAR ||--o{ CLASS_SCHEDULE : "weekday matched for"
    CALENDAR ||--|| SESSION_WEEKDAY_AUDIT : "weekday set collected from"
    SMS_TEMPLATE_MASTER ||--|| SESSION_MESSAGE_FILE : "frame assembled into"
    BALANCE_OPTION ||--o{ SESSION_SEND_LOG : "balance checked for"
    AGE_LIMIT_OPTION ||--o{ HOUSEHOLD_CONTACT : "age gate for fallback"
```

### 9A.3 Entity Definitions

### SMS Template Master (MKTSMT)

Read-only; chained by template number 57. Status (SMTSTS, must be 'A') and text (SMTTXT,
pre-fills the message field and supplies the contact-block fragments). Definition not
staged: Unable to determine from source code.

### School Master (TBLSTR)

Read-only; chained by the school number (STRNUM, 3 digits). Validates existence,
supplies the name (STRNAM).

### SMS School Contact (MKTSTE)

Read positionally by school; only 'S'-type rows (STETYP) counted; phone (STEHN/STEPHN,
20A) and name (STENAM, 8A). Definition not staged.

### System Options -- Household Age Limit (OPTIONS)

Option 8220 chained; the household age limit is the control field at position 52
(CTLQNV); missing record -> limit 0. Definition not staged: Unable to determine from
source code.

### Calendar (INVCAL)

Chained by century + YMD for the entered dates (weekday literal DATLIT); scanned forward
over the period (weekday set -> WRKAUD, weekday in WRKCEN). Definition not staged.

### SGMCLSL2 / SGMCLJ -- Class List and Schedules

Read positionally by school number, then by class number. Schedule window + weekday-
membership filtering in the program. Definitions not staged.

### SGMCLML1 / SSTMTFL1 -- On-Demand Classes and Sessions

Read positionally by (type 'D', school), then by on-demand class number. Status gating
('A', 'W'/'B') and the session start-date window (20072, active) in the program.
Definitions not staged.

### SSTMTML2 -- Student-Class Registration

Read positionally by class number. Period-overlap filtering in the program (inactive
enrolments included when they overlap the period).

### SSTMSX / SSTMST / SSTHHYL1 -- Student and Household Contacts

Chained by student number (name SSNAME; personal phone SSPAGR; birth date SSBDAT);
household contacts read positionally by household number (phone SHYHPN, type SHYTYP
F/M/G). Definitions not staged.

### OPTIONE / MENUCTL / WRK*

OPTIONE: option 0183, field 103 (CTLQNV); missing record treated as 0. MENUCTL:
header/footer (CTLCTR, CTLSCR). WRKLBL (write: WSNUMB, WSNAME, WSADD1, WSPOST, WTRNUM)
and WRKLBLL1 (chain/delete/position) per recipient; WRKFIL (write: WFKYF1, WFDAF1,
WFDAF2) per recipient message; WRKAUD (write/read/chain/delete: WRKCEN) for the weekday
set. Definitions not staged: Unable to determine from source code.

### 9A.4 Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From | To | Physical Files | Type | Description |
|---|---|---|---|---|---|
| R-001 | School Master | Class List | TBLSTR -> SGMCLSL2 | One-to-many (app-level) | Normal classes positioned by the validated school number. |
| R-002 | Class List | Class Meeting Schedule | SGMCLSL2 -> SGMCLJ | One-to-many (app-level) | Schedules positioned by class number; period-overlap and weekday-membership filtering in the program. |
| R-003 | School Master | On-Demand Class List | TBLSTR -> SGMCLML1 | One-to-many (app-level) | On-demand classes positioned by type 'D' + school; only status 'A' contributes. |
| R-004 | On-Demand Class List | On-Demand Session | SGMCLML1 -> SSTMTFL1 | One-to-many (app-level) | Sessions positioned by on-demand class number; status 'W' or 'B' and start date in period (20072 window active). |
| R-005 | Class List | Student-Class Registration | SGMCLSL2 -> SSTMTML2 | One-to-many (app-level) | Enrolments positioned by class number; period-overlap filtering in the program (inactive enrolments included when they overlap the period). |
| R-006 | Calendar | Class Meeting Schedule | INVCAL -> SGMCLJ | Many-to-many (app-level set) | The schedule's meeting day must be in the period's weekday set (WRKAUD). |
| R-007 | Calendar | Session Weekday Audit | INVCAL -> WRKAUD | Many-to-one (app-level) | One WRKAUD record per distinct weekday found in the period. |
| R-008 | School Master | SMS School Contact | TBLSTR -> MKTSTE | One-to-many (app-level) | School-type ('S') contacts read for the school; exactly one auto-fills, otherwise SST862 searches. |
| R-009 | Student Master | Student-Class Registration | SSTMSX -> SSTMTML2 | One-to-many (app-level) | The student name is looked up per enrolment. |
| R-010 | Student Master | Student Contact | SSTMSX -> SSTMST | One-to-zero/one (app-level) | The personal handphone and birth date are looked up per student. |
| R-011 | Student Contact | Household Contact | SSTMST -> SSTHHYL1 | One-to-many fallback (app-level) | For students below the household age limit, the first valid household contact is used (labelled Father/Mother/Guardian). |
| R-012 | SMS Template Master | Session Message File | MKTSMT -> WRKFIL | Application-level assembly | The template pre-fills the message field; the user text plus contact block are written per message record. |
| R-013 | Student-Class Registration | Session Send Log | SSTMTML2 -> WRKLBL | One-to-zero/one (app-level) | A selected student writes one send-log record; duplicate row keys are skipped via the WRKLBLL1 chain. |
| R-014 | System Options (Balance) | Session Send Log | OPTIONE -> WRKLBL | Application-level check | The balance (option 0183) must cover the selectable student count. |
| R-015 | System Control | (all screens) | MENUCTL -> (screen header) | n/a (screen header) | Header/footer read at startup. No writes. |
| R-016 | System Options (Age Limit) | Household Contact | OPTIONS -> SSTHHYL1 | Application-level gate | The household fallback is attempted only when the computed age (SST509) is below the option value (8220); a missing record means limit 0. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Read-heavy, session-write module | All master files are read-only; the only writes are to the per-session WRKLBL/WRKFIL/WRKAUD members. |
| Work files are transient | The controller creates members per session, overrides the files to them, and zeroes them at the end. |
| Dedupe on row key | Before writing, the module chains the WRKLBLL1 logical by the row key (student number; session number for on-demand rows). |
| Template is a fixed number | Template 57 is hardcoded; the message frame cannot be varied from this screen. |
| Future-only date period | The Date From must be on/after the system date; the period drives the weekday-set collection, the class schedule filtering, and the enrolment inclusion window. |
| Weekday-set gate for normal classes | Normal-class students are listed only when the class has a schedule that overlaps the period AND meets on a weekday occurring in the period (WRKAUD). |
| On-demand session window active | Unlike the backdatable sibling module, the on-demand session start-date window check (20072) is active here. |
| Age-gated two-level phone resolution | Own handphone for students at/above the household age limit; household contacts (by household number) for younger students, with the contact role displayed. |
| Household master retired | The *STHHD F-spec is disabled (15122); the SSTHHYL1 logical read replaced the direct household chain. |

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1, program 'SST571' | Program ends silently, no screen |
| V-002 | SCRN0 | SMS template 57 | Must exist in the template master | "Template Message does not exist." |
| V-003 | SCRN0 | SMS template 57 | Must have status 'A' (active) | "Template Message is not active, not allow to send." |
| V-004 | SCRN0 | Message text | Must not be blank | "Please enter your text." |
| V-005 | SCRN1 | School Base | Must not be zero | "Please enter a valid school code." |
| V-006 | SCRN1 | School Base | Must exist in the School Master | "School code does not exist." |
| V-007 | SCRN1 | School Base | User must be authorised (SGM527) | "You are not authorised to send sms for this store." |
| V-008 | SCRN1 | School contact phone | Must be present (auto or SST862) | "Contact phone number not found.Pls check SMS school contact file." |
| V-009 | SCRN1 | Name Appeared in SMS | Must be present | "Store Name is blank, check School Contac# !" |
| V-010 | SCRN1 | Date From | Must not be blank | "Date from must not be blank !" |
| V-011 | SCRN1 | Date From | Must be a valid date (SGM525) | "Date from must be in YYYYMM format." |
| V-012 | SCRN1 | Date From | Must be in the allowed year range (DAT506) | Message returned by DAT506 |
| V-013 | SCRN1 | Date From | Must be on/after the system date | "Date from must be >= system date." |
| V-014 | SCRN1 | Date To | Must not be blank | "Date to must not be blank !" |
| V-015 | SCRN1 | Date To | Must be a valid date (SGM525) | "Date to must be in YYYYMM format." |
| V-016 | SCRN1 | Date To | Must be in the allowed year range (DAT506) | Message returned by DAT506 |
| V-017 | SCRN1 | Date pair | Date To must be on/after Date From | "Date to must be >= date from." |
| V-018 | SCRN1 | Selectable students vs balance | Count must be within the SMS balance and greater than 0 | "SMS bal qty is not sufficient..." or "There is no record selected for SMS to be sent." |
| V-019 | SCRN2 | Subfile rows | Must not be empty | "There is no record in the browse list. Please check." |
| V-020 | SCRN2 | Sel column | Only 'X', 'I', or blank allowed | Row cleared, "Pls use 'X' to select student." |
| V-021 | SCRN2 | Accept result | At least one 'X' row required | "There is no record selected for SMS to be sent." |

> **Note:** unlike the backdatable sibling module, this module enforces "Date from must
> be >= system date." (V-013, ERR,16 is active).

---

## 11. Business Objects

| Object | Business Meaning | Backing File |
|---|---|---|
| SMS Template | The fixed message frame (number 57) that seeds the urgent SMS | MKTSMT |
| School Base | The school the SMS is sent from; must be authorised for the user | TBLSTR |
| School Contact | The phone and name that appear in the SMS | MKTSTE |
| Message Period | The Date From / Date To pair (future only) that defines the recipient scope | entered on SCRN1 (VFRDT/VTODT) |
| Period Weekday Set | The distinct weekdays occurring in the period, used to gate normal classes | WRKAUD (from INVCAL) |
| Class Schedule | The meeting schedule of a normal class that qualifies it for the period | SGMCLJ |
| On-Demand Session | An eligible session of an active on-demand class (start date in period) | SSTMTFL1 |
| Enrolment | A student-class registration record overlapping the period (active or inactive) | SSTMTML2 |
| Household Age Limit | The option value that decides own-phone versus household-phone resolution | OPTIONS (8220, field 52) |
| Recipient Phone | The valid own or household phone that receives the SMS | SSTMST / SSTHHYL1 |
| SMS Balance | The remaining sendable messages for the school | OPTIONE (0183, field 103) |
| Selected Recipient | An 'X'-marked student written to the session work files | WRKLBL / WRKFIL |

---

## 12. Database Analysis

### 12.1 MKTSMT -- SMS Template Master
Read-only; chained by template number 57. Status and text used; pre-fills the message
field and supplies the contact-block fragments. Definition not staged: Unable to
determine from source code.

### 12.2 TBLSTR -- School Master
Read-only; chained by the school number. Validates existence, supplies the name.

### 12.3 MKTSTE -- SMS School Contact
Read positionally by school; only 'S'-type rows counted.

### 12.4 OPTIONS -- Household Age Limit
Chained by option 8220; the limit is field 52; missing record -> 0. Definition not
staged: Unable to determine from source code.

### 12.5 INVCAL -- Calendar
Chained by century + YMD for the entered dates (weekday literal); scanned forward over
the period (weekday set -> WRKAUD). Definition not staged: Unable to determine from
source code.

### 12.6 SGMCLSL2 / SGMCLJ -- Class List and Schedules
Read positionally by school number, then by class number. Schedule window + weekday-
membership filtering in the program. Definitions not staged.

### 12.7 SGMCLML1 / SSTMTFL1 -- On-Demand Classes and Sessions
Read positionally by (type 'D', school), then by on-demand class number. Status gating
('A', 'W'/'B') and the session start-date window (20072) active in the program.
Definitions not staged.

### 12.8 SSTMTML2 -- Student-Class Registration
Read positionally by class number. Period-overlap filtering in the program (inactive
enrolments included when they overlap the period).

### 12.9 SSTMSX / SSTMST / SSTHHYL1 -- Student and Household Contacts
Chained by student number (name, personal phone, birth date); household contacts read
positionally by household number. Definitions not staged.

### 12.10 OPTIONE / MENUCTL / WRK*
OPTIONE: option 0183, field 103; missing record treated as 0. MENUCTL: header/footer.
WRKLBL (write) and WRKLBLL1 (chain/delete/position) per recipient; WRKFIL (write) per
recipient message; WRKAUD (write/read/chain/delete) for the weekday set. Definitions not
staged: Unable to determine from source code.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`
> Mermaid source in Section 9A.2.

---

## 13. Data Flow

1. SGM580 resolves the School User (profile, school user number, default school, access
   level).
2. The controller creates the four work members and calls SST571 with the parameters.
3. SST571 reads OPTIONS (age limit) and OPTIONE (balance), sets the system date
   (DATE10/DAT507), initialises the message headers, chains MKTSMT (template 57) into
   the message field, and cleans the work files.
4. The user edits the message text on SCRN0.
5. On SCRN1 the school is validated (TBLSTR, SGM527), the contact resolved (MKTSTE /
   SST862), and the date pair validated (DAT507, SGM525, DAT506, DAT512, INVCAL,
   system-date guard); the weekday set is collected into WRKAUD and the preview
   assembled.
6. The subfile is built: SGMCLSL2 -> SGMCLJ (weekday gate) and SGMCLML1 -> SSTMTFL1
   (on-demand, window active); per contributing class SSTMTML2 (enrolments) ->
   SSTMSX/SSTMST (name/phone/birthdate) -> SST509 (age) -> CHKMBL (format) -> SSTHHYL1
   (household fallback for younger students).
7. On Accept, the selected students are written to WRKLBL and WRKFIL (deduped by row
   key) and status 'OK' is returned.
8. The controller calls SST951 with the message headers and two segments, then cleans
   up.

---

## 14. User Interface Analysis

### 14.1 SCRN0 -- Message Text Screen

| Field | Business Meaning | Position (row/col) | Notes |
|---|---|---|---|
| "SST571-1" | Module marker | 1/3 | literal |
| CTLCTR | System name (centred) | 1/20 | O (40A), from MENUCTL |
| "Date:" + SCDATE | Screen date | 1/65, 1/71 | O (8Y0, DMY display), yellow |
| "Send SMS To Inform Urgent Matters - By Sch" | Module title | 2/20 | literal |
| "Time:" + TIME | Screen time | 2/65, 2/71 | yellow |
| ERROR | Error line | 20/8 | O (68A), red |
| CTLSCR | Screen footer | 21/2 | O (78A) |
| "Note : Please be reminded that all SMS sent will be logged. You are responsible for the message contents sent." | SMS-logging notice | 18/6-19/6 | literal, pink |
| "The following message will be sent:" | Preview label | 4/1 | literal |
| WMHTXT | Message preview | 5/1 | O (459A), green |
| "Location, Date and Time:" | Text label | 11/1 | literal |
| YTXT2H | Message text (single field) | 12/1 | B (255A), underline, CHECK(LC) |
| "Cmd 01 = Return" / "Cmd 07 = Accept" | Key labels | 22/2, 22/65 | literals (green) |

### 14.2 SCRN1 -- School / Contact / Dates / Preview

| Field | Business Meaning | Position (row/col) | Notes |
|---|---|---|---|
| "SST571-2" | Module marker | 1/3 | literal |
| CTLCTR | System name (centred) | 1/20 | O (40A), from MENUCTL |
| "Date:" + SCDATE | Screen date | 1/65, 1/71 | yellow |
| "Send SMS To Inform Urgent Matters - By Sch" | Module title | 2/20 | literal |
| "Time:" + TIME | Screen time | 2/65, 2/71 | yellow |
| ERROR | Error line | 20/8 | O (68A), red |
| WMHTXT | Full message preview | 5/1 | O (459A), underline |
| YTRNUM | School Base | 12/28 | B (3Y0) |
| YTRNAM | School name | 12/33 | O (30A) |
| VFRDT | Date From | 13/28 | B (8Y0, DMY display) |
| YDYFR | Weekday of Date From | 13/39 | O (3A), pink |
| VTODT | Date To | 13/48 | B (8Y0, DMY display) |
| YDYTO | Weekday of Date To | 13/59 | O (3A), pink |
| WTEPHN | School Contact# (phone) | 16/28 | O (20A) |
| TSNAM | Name Appeared in SMS | 16/72 | O (8A) |
| "Cmd 01 = Return" | Return key | 22/2 | literal |
| "Cmd 02 = Search School" | Opens SGM526 | 23/2 | literal |
| "Cmd 03 = School Contact#" | Opens SST862 | 22/34 | Shown when indicator 62 on |
| "Cmd 07 = Accept" | Accept label | 22/65 | literal |

### 14.3 SCRN2/SCRN3 -- Student Subfile

| Field | Business Meaning | Position (row/col) | Notes |
|---|---|---|---|
| "SST571-3" | Module marker | 1/3 | literal |
| CTLCTR | System name (centred) | 1/18 | O, from MENUCTL |
| SCDATE / TIME | Screen date / time | 1/71, 2/71 | yellow |
| "Send SMS To Inform Urgent Matters - By Sch" | Module title | 2/18 | literal |
| YTRNUM / YTRNAM | School (echo) | 4/22, 4/27 | green / blue |
| "For the period...:" + VFRDT / "To" / VTODT | Period (echo) | 5/3, 5/22, 5/39, 5/43 | green, DMY display |
| YDYFR / YDYTO | Weekdays (echo) | 5/34, 5/55 | pink |
| WMHTXT | Preview (echo) | 6/1 | O (459A), yellow |
| Column headers | Sel / # / Name / Start Date / End Date / Phone / Phone type | 12/2, 13/2 | literals, underline |
| SEL | Selection mark | 14/2 | B (1A); N61 underline, 61 protect/colour |
| YSNUMB | Student number | 14/4 | O (8Y0), EDTCDE(Z), blue |
| YSNAME | Student name | 14/13 | O (25A), pink |
| YSMCSD | Enrolment/session start | 14/39 | O (8Y0, DMY display), green; hidden converter VSMCSD |
| YSMCED | Enrolment/session end | 14/50 | O (8Y0, DMY display), green; hidden converter VSMCED |
| YSPAGR | Handphone | 14/61 | O (10A), red |
| YHPTYP | Phone-type label | 14/72 | Student / Father / Mother / Guardian |
| QSNAME / YCLNUM / YCMTYP | (hidden) | -- | H: query name (44A), class (8S0), class type (1A) |

Subfile: SFLSIZ 9, SFLPAG 8. Overlay (SCRN4): CTLSCR (23/2), "Cmd 01 = Return" (24/2),
"Cmd 07 = Accept" (24/65, indicator 51), "Sel: I-View Class Details X-Sel Rec" (24/20),
error line (22/8, red).

> **Observation:** unlike the backdatable sibling module, the screen markers in this
> display file ("SST571-1", "SST571-2", "SST571-3") match the program name.

---

## 15. Reports

This module produces no printed reports. It writes session send-log, message, and
weekday-audit records and hands the send to SST951.

---

## 16. External Interfaces

### 16.1 Program Calls

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST571CL | School User auth gate (type 'SCH', MINLVL 1, program 'SST571') | Available (SCSRC) |
| MBRGET | SST571CL | Work member name | Available (_SUBPROGRAMS) |
| ADDMBR | SST571CL | Create work members | Available (_SUBPROGRAMS) |
| ADDLFMBR | SST571CL | Create logical work member | Available (_SUBPROGRAMS) |
| ZAPMBR | SST571CL | Zero work members | Available (_SUBPROGRAMS) |
| SST571 | SST571CL | Main screen program | This module |
| SST951 | SST571CL | Shared SMS sender (on status OK) | Not found |
| SGM526 | SST571 | Authorised school search (Cmd02) | Available (_SUBPROGRAMS) |
| SGM527 | SST571 | School access authority check | Available (_SUBPROGRAMS) |
| SST862 | SST571 | School contact search (auto-prompt / Cmd03) | Not found |
| SGM525 | SST571 | Date format validator (Date From / Date To) | Available (_SUBPROGRAMS) |
| DAT506 | SST571 | Year-range check (supplies range message) | Available (_SUBPROGRAMS) |
| DAT507 | SST571 | Date format conversion (DMY<->YMD) | Available (CTLSRC) |
| DAT512 | SST571 | Split date into century + YMD (calendar key) | Available (_SUBPROGRAMS) |
| DATE10 | SST571 | Current date with century | Available (CTLSRC) |
| SST509 | SST571 | Compute age from birth date and system date | Not staged |
| SGM601 | SST571 | Class information (Sel 'I', normal class) | Not staged |
| SGM663 | SST571 | Student detail (Sel 'I', on-demand/other) | Available (_SUBPROGRAMS) |
| CHKMBL | SST571 | Mobile number format check | Not found |

### 16.2 Display Files

| Display File | Record Formats | Used By |
|---|---|---|
| SST571FM | SCRN0, SCRN1, SCRN2, SCRN3, SCRN4 | SST571 |

---

## 17. Error Handling

All error messages are stored in a compile-time array (ERR, 21 elements, 68 characters
each; literals at lines 1003-1021). All 18 declared messages with text are used by this
program:

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "You are not authorised to send sms for this store." | SGM527 rejects the entered school |
| ERR,2 | "Please enter a valid school code." | School Base is zero |
| ERR,3 | "School code does not exist." | School not found in the School Master |
| ERR,4 | "There is no record in the browse list. Please check." | Subfile has no rows on the selection screen |
| ERR,5 | "Template Message does not exist." | Template 57 missing |
| ERR,6 | "Template Message is not active, not allow to send." | Template 57 status not 'A' |
| ERR,7 | "Please enter your text." | Message text blank |
| ERR,8 | "SMS bal qty is not sufficient for this school to send message." | Selectable student count exceeds the balance |
| ERR,9 | "There is no record selected for SMS to be sent." | No selectable/select 'X' student |
| ERR,10 | "Contact phone number not found.Pls check SMS school contact file." | School contact phone missing |
| ERR,11 | "Pls use 'X' to select student." | Sel holds a value other than X, I, or blank |
| ERR,12 | "Date from must not be blank !" | Date From zero |
| ERR,13 | "Date from must be in YYYYMM format." | Date From fails the SGM525 format check (wording quirk) |
| ERR,14 | "Date to must not be blank !" | Date To zero |
| ERR,15 | "Date to must be in YYYYMM format." | Date To fails the SGM525 format check (wording quirk) |
| ERR,16 | "Date from must be >= system date." | Date From before the system date |
| ERR,17 | "Date to must be >= date from." | Date To before Date From |
| ERR,18 | "Store Name is blank, check School Contac# !" | Name Appeared in SMS blank |

ERR,19 to ERR,21 are declared (blank) and never assigned. The year-range checks
(V-012, V-016) use the message returned by DAT506 itself, not an ERR entry. A separate
compile-time array (SRC, 4 elements, lines 999-1002) holds the phone-type labels
(Student, Father, Mother, Guardian).

CLP-level: an unauthorised SGM580 result ends the program silently; an RPG error aborts
the program and the controller still runs its cleanup (DLTOVR + ZAPMBR x4).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SST571CL with program type 'SCH' and MINLVL=1, program name 'SST571' |
| Access level | Hardcoded as 1 in SST571CL; requires a source change to modify |
| Per-school authority | SGM527 checked for the entered School Base (error 1); the Cmd02 search is restricted to authorised schools (SGM526 with the internal user number) |
| Write authority | The screen program writes only to the per-session WRKLBL/WRKFIL/WRKAUD work files |
| Data sensitivity | Handphone numbers (personal and household), birth dates (age), and free-text messages are handled; no master data is modified |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Program Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu / calling job] --> CL[SST571CL]
    CL --> SGM580
    CL --> MBR[MBRGET]
    CL --> ADD[ADDMBR]
    CL --> ADDL[ADDLFMBR]
    CL --> RPG[SST571]
    CL --> ZAP[ZAPMBR]
    CL --> SST951
    RPG --> SGM526
    RPG --> SGM527
    RPG --> SST862
    RPG --> SGM525
    RPG --> D506[DAT506]
    RPG --> D507[DAT507]
    RPG --> D512[DAT512]
    RPG --> D10[DATE10]
    RPG --> S509[SST509]
    RPG --> SGM601
    RPG --> SGM663
    RPG --> CHK[CHKMBL]
```

### Hierarchy Table

| Caller | Callee | Purpose |
|---|---|---|
| Menu/calling job | SST571CL | Launch the module |
| SST571CL | SGM580 | School User auth gate |
| SST571CL | MBRGET / ADDMBR / ADDLFMBR | Create work members |
| SST571CL | SST571 | Run the screen |
| SST571CL | SST951 | Dispatch the SMS (on status OK) |
| SST571CL | ZAPMBR | Zero work members |
| SST571 | SGM526 | School search (Cmd02) |
| SST571 | SGM527 | School authority check |
| SST571 | SST862 | Contact search |
| SST571 | SGM525 / DAT506 / DAT507 / DAT512 | Date validation and conversion |
| SST571 | DATE10 | Current date |
| SST571 | SST509 | Age computation |
| SST571 | SGM601 / SGM663 | Sel 'I' view |
| SST571 | CHKMBL | Mobile format check |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SST571CL --> SST571
    SST571CL --> SGM580
    SST571CL --> MBRGET
    SST571CL --> ADDMBR
    SST571CL --> ADDLFMBR
    SST571CL --> ZAPMBR
    SST571CL --> SST951
    SST571 --> SST571FM
    SST571 --> MENUCTL
    SST571 --> OPTIONS
    SST571 --> OPTIONE
    SST571 --> TBLSTR
    SST571 --> MKTSMT
    SST571 --> MKTSTE
    SST571 --> INVCAL
    SST571 --> SGMCLSL2
    SST571 --> SGMCLJ
    SST571 --> SGMCLML1
    SST571 --> SSTMTFL1
    SST571 --> SSTMTML2
    SST571 --> SSTMSX
    SST571 --> SSTMST
    SST571 --> SSTHHYL1
    SST571 --> WRKLBL
    SST571 --> WRKLBLL1
    SST571 --> WRKFIL
    SST571 --> WRKAUD
    SST571 --> SGM526
    SST571 --> SGM527
    SST571 --> SST862
    SST571 --> SGM525
    SST571 --> DAT506
    SST571 --> DAT507
    SST571 --> DAT512
    SST571 --> DATE10
    SST571 --> SST509
    SST571 --> SGM601
    SST571 --> SGM663
    SST571 --> CHKMBL
```

---

## 21. Logical Architecture

- **Presentation:** A five-format 5250 display file (SCRN0 text, SCRN1 setup, SCRN2/3
  subfile, SCRN4 overlay) driven by EXFMT with command-key routing.
- **Application:** One OPM RPG program (SST571) with a three-stage screen flow and seven
  subroutines (LDSFLE, GETNSL, GETPHN, GETMST, GETHHY, GETTYP, INTDTL).
- **Services:** Shared auth (SGM580), school search/authority (SGM526/SGM527), contact
  search (SST862), date utilities (DATE10/DAT507/DAT512/SGM525/DAT506), age (SST509),
  mobile check (CHKMBL), detail views (SGM601/SGM663), and a shared SMS dispatcher
  (SST951).
- **Data:** Fifteen read/reference files and four per-session work files prepared by the
  controller.
- **Cross-cutting:** SGM580 authentication gate; per-school authority (SGM527); SMS
  balance gate; future-only period with the weekday-set gate for normal classes;
  age-gated phone resolution.

---

## 22. Diagram Index

| Figure | File | Section |
|---|---|---|
| Process Flow | diagrams/fig1_process_flow.jpg | 5.2 |
| Component Dependency | diagrams/fig2_component_graph.jpg | 20 |
| Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | 19 |
| ERD | diagrams/fig4_erd.jpg | 9A.2 / 12 |

---

## 23. Technical Observations

### 23.1 Code Complexity

The module is the most complex of this module family (three-stage screen flow, 1021
lines of source including the literal arrays, seven subroutines, a 19-file read set).
The main subtleties are the date-period validation chain (including the system-date
guard), the weekday-set collection and normal-class gate, the on-demand class/session
inclusion path (window active), and the age-gated two-level phone resolution with the
household fallback.

### 23.2 Notable Patterns

- **Per-session work-file member pattern:** the controller creates and zeroes four
  members per run (MBRGET/ADDMBR/ADDLFMBR/OVRDBF/ZAPMBR).
- **Hardcoded template number:** template 57 is fixed; no selection.
- **Dedupe by row key:** the WRKLBLL1 chain prevents duplicate send-log/message records
  across repeated Accepts.
- **Best-effort option reads:** missing OPTIONS 8220 -> age limit 0; missing OPTIONE
  0183 -> balance 0.
- **Weekday-set caching in a work file:** the period's distinct weekdays are
  materialised in WRKAUD and reused per class schedule.
- **Age gate via a system option:** the household age limit (OPTIONS 8220) is the single
  switch between own-phone validation and the household fallback.

### 23.3 Missing Documentation

- The internal logic of SST951 (dispatcher), SST862 (contact search), CHKMBL (formats),
  and SST509 (age computation) is not documented from source (not staged).
- The layouts of SGMCLSL2, SGMCLJ, SGMCLML1, SSTMTFL1, SSTMTML2, INVCAL, SSTMSX,
  SSTMST, SSTHHYL1, MKTSMT, MKTSTE, TBLSTR, OPTIONS, OPTIONE, and the WRK* files are
  not staged.

### 23.4 Commented-out / Removed Code

- F-spec line 27: the *STHHD household-master file spec is disabled (15122); GETHHY/
  GETTYP are the 15122 replacement reading SSTHHYL1.
- GETMST line 916: the earlier household call is commented out (15074C*** 15122); the
  active call (line 919) sits in the age-below-limit branch.
- Preview line 263: a commented-out MOVEL MSG03:0 WMHTX1 (15074) from the two-portion
  layout.
- Accept path line 662: the line that would return the entered text as the message
  header is commented out.
- SST571CL contains commented-out DCL lines for a 160-character &MSGTXT variable and a
  230-character &*XT2H variable (16/7/24), and a commented-out older SST571 call variant
  that passed &*XT2H.
- RPG header change notes: 151222 "Chg read from *STHHY for household HP#"; 150724
  "Chg text length from 227 to 255, from msg text 33 to 57".
- The commented-out age block shows the intent "age >= household age limit, skip rec cos
  only allow parents HP"; the active code validates the adult's own phone instead of
  skipping the record.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| MKTSMT | Read (chain 57) | Not staged | Template |
| TBLSTR | Read (chain) | Not staged | School master |
| MKTSTE | Read (position, type 'S') | Not staged | School contacts |
| OPTIONS | Read (chain 8220) | Not staged | Household age limit |
| INVCAL | Read (chain + positioned scan) | Not staged | Calendar / weekday set |
| SGMCLSL2 | Read (position) | Not staged | Class list |
| SGMCLJ (SGMCLJL1) | Read (position) | Not staged | Class schedules |
| SGMCLML1 | Read (position, 'D' + school) | Not staged | On-demand classes |
| SSTMTFL1 | Read (position) | Not staged | On-demand sessions |
| SSTMTML2 | Read (position) | Not staged | Enrolments |
| SSTMSX | Read (chain) | Not staged | Student name |
| SSTMST | Read (chain) | Not staged | Student phone / birth date |
| SSTHHYL1 | Read (position) | Not staged | Household contacts |
| OPTIONE | Read (chain 0183) | Not staged | SMS balance |
| MENUCTL | Read (chain key 1) | Available (CTLSRC) | Header/footer |
| *STHHD | (disabled F-spec, not used) | -- | Retired 15122 |
| WRKLBL | Write (log) | Not staged | Per-session send log |
| WRKLBLL1 | Read/chain/delete | Not staged | Logical over WRKLBL |
| WRKFIL | Write (messages) | Not staged | Per-session messages |
| WRKAUD | Write/read/chain/delete (weekday set) | Not staged | Per-session weekday audit |

### A.2 Programs

| Program | Availability | Role |
|---|---|---|
| SST571 | This module | Main screen |
| SST571CL | This module | Controller |
| SGM580 | Available (SCSRC) | Auth gate |
| SGM526 | Available (_SUBPROGRAMS) | School search |
| SGM527 | Available (_SUBPROGRAMS) | School authority |
| SGM525 | Available (_SUBPROGRAMS) | Date format check |
| SGM601 | Not staged | Class info (Sel I) |
| SGM663 | Available (_SUBPROGRAMS) | Student detail (Sel I) |
| MBRGET | Available (_SUBPROGRAMS) | Work member name |
| ADDMBR | Available (_SUBPROGRAMS) | Add work member |
| ADDLFMBR | Available (_SUBPROGRAMS) | Add logical member |
| ZAPMBR | Available (_SUBPROGRAMS) | Zero work member |
| DATE10 | Available (CTLSRC) | Current date |
| DAT506 | Available (_SUBPROGRAMS) | Year-range check |
| DAT507 | Available (CTLSRC) | Date conversion |
| DAT512 | Available (_SUBPROGRAMS) | Century + YMD split |
| SST509 | Not staged | Age computation |
| SST951 | Not found | SMS dispatcher |
| SST862 | Not found | Contact search |
| CHKMBL | Not found | Mobile format check |

### A.3 Display Files

| Display File | Availability |
|---|---|
| SST571FM | This module (staged) |

### A.4 Printer Files

None.

### A.5 Summary

- 20 database files listed (1 staged as CTLSRC, 1 disabled, 18 not staged).
- 20 programs (2 this module, 13 available, 5 not found / not staged).
- 1 display file.
- 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Type | Staged Path |
|---|---|---|
| SST571CL.CLP | CL | 01_SOURCE_FILE\SST571CL_To_Inform_Urgent_Matters_By_Sch\SST571CL.CLP |
| SST571.RPG | RPG | 01_SOURCE_FILE\SST571CL_To_Inform_Urgent_Matters_By_Sch\SST571.RPG |
| SST571FM.DSPF | DSPF | 01_SOURCE_FILE\SST571CL_To_Inform_Urgent_Matters_By_Sch\SST571FM.DSPF |

Full text is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 |

---

## Appendix D: Program Call Matrix

### D.1 SST571CL (7 called programs)

| Call Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Auth gate | SCSRC |
| MBRGET | Work member name | _SUBPROGRAMS |
| ADDMBR | Create work members | _SUBPROGRAMS |
| ADDLFMBR | Create logical member | _SUBPROGRAMS |
| SST571 | Main screen | This module |
| SST951 | Dispatch SMS (on OK) | Not found |
| ZAPMBR | Zero work members | _SUBPROGRAMS |

### D.2 SST571 (12 active external calls)

| Call Target | Purpose | Where Staged |
|---|---|---|
| SGM526 | School search (Cmd02) | _SUBPROGRAMS |
| SGM527 | School authority | _SUBPROGRAMS |
| SST862 | Contact search | Not found |
| SGM525 | Date format check | _SUBPROGRAMS |
| DAT506 | Year-range check | _SUBPROGRAMS |
| DAT507 | Date conversion | CTLSRC |
| DAT512 | Century + YMD split | _SUBPROGRAMS |
| DATE10 | Current date | CTLSRC |
| SST509 | Age computation | Not staged |
| SGM601 | Class info (Sel I) | Not staged |
| SGM663 | Student detail (Sel I) | _SUBPROGRAMS |
| CHKMBL | Mobile check | Not found |
| 2.0 (S600) | December 2026 | Copied+adapted from S590 set (same program SST571 under two S Nos); S-No metadata updated |

### D.3 Summary Statistics

- Total distinct called programs: 18.
- Available: 13. Not found / not staged: 5 (SST951, SST862, CHKMBL, SGM601, SST509).

---

*End of SST571 Complete Functional Specification (Business View v2.0)*
*Document standard: Business View v2 | December 2026*
