# SST576 -- GIRO Student On Urgent Matters -Sch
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
| Fig 4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.8 / 9A.2 |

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

The GIRO Student On Urgent Matters -Sch module (SST576 / SST576CL) lets an authorised
school user compose an urgent-matters SMS to active GIRO students for a specified month.
The message frame is pre-filled from a fixed SMS template (number 33); the user enters the
editable text portion (e.g. a road name and period of road closure), confirms the school
base and the SMS school contact, enters the Active GIRO month, reviews the list of active
GIRO students (with household-phone fallback), adjusts the Sel marks, and accepts. The
accepted students and the composed message are written to per-session work files, and the
controller calls the shared SMS sending program (SST951) with the result.

### 1.1 Source Files Analyzed

| File | Type | Staged Path |
|---|---|---|
| SST576CL.CLP | CL Controller | 01_SOURCE_FILE\SST576CL_GIRO_Student_On_Urgent_MattersSch\SST576CL.CLP |
| SST576.RPG | Main screen RPG | 01_SOURCE_FILE\SST576CL_GIRO_Student_On_Urgent_MattersSch\SST576.RPG |
| SST576FM.DSPF | Display File | 01_SOURCE_FILE\SST576CL_GIRO_Student_On_Urgent_MattersSch\SST576FM.DSPF |

### 1.2 Scope

This specification covers the staged sources only. The internal behaviour of SST951 (the
SMS dispatcher), SST862 (school contact search), CHKMBL (mobile format check), SGM526
(school search), SGM527 (school authority), SGM601 (class info), SGM663 (student detail),
SGM525/DAT506 (date validators), and the layouts of SGMCLSL2 / SSTMTML2 / SSTPYM / SSTMSX /
SSTMST / SSTHHYL1 / MKTSMT / MKTSTE / TBLSTR / OPTIONE / WRK* is Unable to determine from
source code (not staged). The controller chain is documented at its interface only.

---

## 2. Program Overview

### 2.1 SST576CL -- CL Controller

**Purpose:** Authenticate the School User and wrap the screen program with per-session work
files.

**Behaviour (from staged source):**
1. Declare work member, message, and access-level variables (&MINLVL = 1, &PRGNM =
   'SST576', &TXT2H 230A default blank).
2. Retrieve the IBM i user profile (RTVUSRPRF) and call SGM580 with program type 'SCH',
   minimum level 1, program name 'SST576'. If the returned code is not 'OK', end silently.
3. Obtain a work member name (MBRGET) and create members in WRKLBL, WRKLBLL1, and WRKFIL
   (ADDMBR / ADDLFMBR); override the files to that member (OVRDBF).
4. Call the screen program SST576, passing the user number, default school, message header
   variables, the pre-fill header, and the status.
5. If the returned status is 'OK', call SST951 (the shared SMS sender) with message source,
   type, school number, reference source, and the two message segments.
6. On exit: remove all overrides (DLTOVR *ALL) and zero the three work members (ZAPMBR).

**Called by:** the menu / calling job. **Calls:** SGM580, MBRGET, ADDMBR, ADDLFMBR, SST576,
SST951, ZAPMBR.

**Observation:** one commented-out DCL line (a 160-character &MSGTXT variable) remains in
the controller. Unlike some sibling variants, this controller prepares only three work
files (no WRKAUD).

### 2.2 SST576 -- Main Screen RPG

**Purpose:** Three-stage screen program: compose the message text, set up the school base,
contact, and GIRO month, and select the student recipients.

**Files:**
- SST576FM (CF, workstn, KINFDS INFDS) -- display file (SCRN0, SCRN1, SCRN2, SCRN3, SCRN4).
- MENUCTL, OPTIONE, TBLSTR, SGMCLSL2, SSTMSX, SSTMST, SSTHHYL1, SSTMTML2, SSTPYM, MKTSMT,
  MKTSTE (IF, disk) -- read-only.
- *STHHD (IF, disk) -- present but disabled (column 7 '*', 15122).
- WRKLBLL1 (UF, K, A), WRKFIL (UF, K, A) -- session work files.

**Subroutines:**
- LDSFLE -- load the student subfile (class loop + GETNSL).
- GETNSL -- read student-class records for a class, apply the window + GIRO/payment filter.
- GETPHN -- count/auto-fill the school's 'S'-type SMS contacts.
- GETMST -- look up the student name and validate the personal handphone; household
  fallback.
- INTDTL -- initialise a subfile row.
- GETHHY -- household contact fallback (first valid phone).
- GETTYP -- map the household contact type to the label (Father/Mother/Guardian).

**Key variables (business meaning):**
- CANCOD (status to controller: 'OK'/'NK'), YTXT2H (editable text), YTRNUM/YTRNAM (school
  base and name), XTRNUM (last validated school), WTEPHN (contact phone), TSNAM (name in
  SMS), WFMTH (Active GIRO month YYYYMM), WFRDT/WTODT (processing window), WMHTXT (preview),
  WMHTX1/WMHTX2/MSGTX2 (message segments), WSYSD (system date), WBALN (SMS balance), WCNT
  (selectable count), ZCNT (new writes on accept), YCMTYP ('N' = normal class).

**Called by:** SST576CL. **Calls:** SGM526, SGM527, SST862, SGM601, SGM663, SGM525, DAT506,
DAT507, DATE10, CHKMBL, plus the file chains/reads listed in Appendix A.

### 2.3 SST576FM -- Display File

**Record formats:** SCRN0 (message text), SCRN1 (school/contact/month/preview), SCRN2
(subfile control), SCRN3 (subfile row), SCRN4 (overlay: error line, command keys, Sel help).

**Command keys:** Cmd01 = Return; Cmd02 = Search School; Cmd03 = School Contact# (shown
once a valid school is entered, indicator 62); Cmd07 = Accept (indicator 51 on the
selection screen).

**Indicators used (business meaning):** 21 (return/error path), 22 (month field highlight),
24 (contact field highlight), 29 (year-range error path), 49/50/51 (subfile
display/empty), 57 (row not found), 61 (row not selectable), 62 (Cmd03 available), 64
(SSTPYM chain found), 71 (accept pass).

---

## 3. Functional Specification

### 3.1 Startup Initialisation (before the loop)

1. Read the SMS balance from OPTIONE (option 0183, field 103); if the record is missing the
   balance is 0.
2. Call DATE10/DAT507 to obtain the system date (day-month-year -> year-month-day, WSYSD).
3. Set the default school (YTRNUM = the school from SGM580) and the first-contact flag
   (WFIRST = 'Y').
4. Set the template number to 33 (hardcoded); chain MKTSMT and, if found, load the template
   text and the editable portion (chars 28-227) into YTXT2H (silent at startup).
5. If the controller passed a non-blank pre-fill header (WTXT2H), load it as the entered
   text and jump straight to preview assembly (skipping SCRN0).
6. Delete any existing records in the WRKLBLL1 and WRKFIL members (leftover cleanup).

### 3.2 Stage 1 -- SCRN0: Message Text

1. Display SCRN0. Cmd01 sets status 'NK' and ends.
2. On Enter: the template must exist (else ERR,5) and be active -- status 'A' (else ERR,6);
   the entered text must not be blank (else ERR,7, "Please enter road name & period of road
   closure.").
3. If the auto-resolved contact phone or name is still missing, SST862 is opened once for a
   choice.
4. On success the preview is assembled (SKSCR0) and the module moves to SCRN1.

### 3.3 Stage 2 -- SCRN1: School Base, Contact, GIRO Month, Preview

1. Display SCRN1. Cmd01 returns to SCRN0. Cmd02 opens SGM526 (authorised school search); a
   returned school is loaded with its TBLSTR name.
2. School validation: the School Base must not be zero (ERR,2), must exist in TBLSTR
   (ERR,3), and the user must be authorised for it (SGM527; ERR,1). On pass, Cmd03 is
   enabled (indicator 62) and the contact re-resolution flag is raised when the school
   changed.
3. Contact resolution (GETPHN): count MKTSTE rows of type 'S' for the school; exactly one
   auto-fills; otherwise SST862 opens for a choice. Cmd03 re-opens SST862. The phone
   (WTEPHN) must be present (ERR,10) and the name (TSNAM) must be present (ERR,14).
4. Active GIRO month validation: not zero (ERR,12); valid month per SGM525 (ERR,13); in
   year range per DAT506 (its message shown, indicator 29). The window is then computed:
   WFRDT = WTODT = month 1st (YMD), WTODT += 30 days.
5. On a fully valid pass the student subfile is loaded (3.4) and the balance gate applies
   (3.5); the message preview is reassembled.

### 3.4 Stage 3 -- SCRN2/SCRN3: Student Subfile and Selection

1. LDSFLE: for the school, position the class list (SGMCLSL2). A class is processed only if
   its start date is not equal to its end date and its start date is not after the window
   end. Per class, GETNSL reads SSTMTML2 forward.
2. Enrolment inclusion: the sequence is not zero, the enrolment start is not equal to the
   enrolment end, the enrolment start is not after the window end, and the enrolment end is
   zero or not before the window start.
3. GIRO/payment filter: chain SSTPYM by (student number, sequence). Found -> skip. Not
   found -> include only when the GIRO month is within the payment period (SSPSDT <= month,
   and SSPEDT = 0 or >= month); otherwise skip. (Business meaning of SSTPYM: Unable to
   determine from source code.)
4. Phone resolution (GETMST): the student name comes from SSTMSX. The personal handphone
   (SSTMST.SSPAGR) must not be blank, must start with '+' followed by '+65' (prefix
   stripped for the check), and must pass CHKMBL. Passing rows are pre-marked 'X', counted,
   and labelled "Student". Failing rows fall back to household contacts (GETHHY over
   SSTHHYL1 by household number): the first contact with a valid phone selects the row,
   labelled Father/Mother/Guardian. Rows with no valid phone are shown but not selectable.
5. Balance gate: if the selectable count exceeds the SMS balance, ERR,8 and the user stays
   on the school screen. If there are no selectable students, ERR,9.
6. On the selection screen: the subfile must not be empty (ERR,4). Sel accepts 'X' (count),
   'I' (view: SGM601 for normal-class rows by class number; SGM663 for other rows by
   student number and class number), or blank; any other value clears the row (UPDAT) and
   shows "Pls use 'X' to select student." (ERR,11).
7. Cmd07 (Accept): a clean pass re-counts; for each 'X' row, the student number is chained
   against WRKLBLL1 (dedupe); if not already logged, a send-log record (WRKLBL: name,
   phone, school) and a message record (WRKFIL: student number, first segment, contact
   segment) are written. If no 'X' rows remain, ERR,9. On success the entered text is
   returned, status is 'OK', and the program ends.

---

## 4. Logical Application Structure

```
Menu / calling job
   |
   +-- SST576CL (CL controller)
          |-- SGM580            (School User auth gate, type SCH, MINLVL 1)
          |-- MBRGET / ADDMBR / ADDLFMBR   (work members x3)
          |-- OVRDBF (WRKLBL, WRKLBLL1, WRKFIL)
          |-- SST576 (RPG screen)
          |      |-- MENUCTL / OPTIONE (read)
          |      |-- MKTSMT (chain 33)
          |      |-- TBLSTR (chain school)
          |      |-- SGM526 (Cmd02 school search)
          |      |-- SGM527 (school authority)
          |      |-- MKTSTE (GETPHN) + SST862 (contact search)
          |      |-- SGM525 / DAT506 / DAT507 (month validation)
          |      |-- SGMCLSL2 (class loop)
          |      |-- SSTMTML2 (enrolments) + SSTPYM (GIRO/payment filter)
          |      |-- SSTMSX + SSTMST (name/phone) + SSTHHYL1 (household fallback)
          |      |-- CHKMBL (mobile check)
          |      |-- SGM601 / SGM663 (Sel I view)
          |      |-- WRKLBL / WRKLBLL1 / WRKFIL (write/dedupe)
          |-- IF status = OK: SST951 (SMS dispatch)
          |-- DLTOVR *ALL
          +-- ZAPMBR x3
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SST576CL. SGM580 validates the School User (type 'SCH', minimum level 1).
   On failure the program ends silently.
2. The controller creates the three per-session work members and calls SST576.
3. SST576 cleans the work files, loads template 33, pre-fills the default school, sets the
   system date, and opens SCRN0 (skipped if a pre-fill header was passed).
4. The user enters the editable text (Cmd01 returns without sending).
5. On SCRN1 the school base is confirmed or searched (Cmd02/SGM526), the contact is
   resolved (auto or SST862/Cmd03), and the Active GIRO month is validated; the window is
   computed and the student subfile loads with valid phones (personal or household)
   pre-selected.
6. On SCRN2/SCRN3 the user adjusts the 'X' marks (or views with 'I') and presses Cmd07;
   the selected students are written to WRKLBL/WRKFIL (deduped) and status 'OK' is
   returned.
7. The controller calls SST951 to dispatch the SMS, then removes overrides and zeroes the
   three work members.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: GIRO Student On Urgent Matters -Sch] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Controller: create work members WRKLBL, WRKLBLL1, WRKFIL, override files]
    D --> E[SST576: clear old work-file records, load template 33, default school pre-filled, set screen date]
    E --> F[SCRN0: enter text, e.g. road name and period of road closure]
    F --> G{Cmd01}
    G -- yes --> H[Status NK, end, controller skips send]
    G -- no --> I{Template exists and active, text present}
    I -- no --> J[Error, redisplay SCRN0] --> F
    I -- yes --> K[SCRN1: School Base, contact, Active GIRO month, preview]
    K --> L{Cmd02 Search School}
    L -- yes --> M[Open authorised school search SGM526, load school] --> N
    K --> N{School entered, exists, authorised}
    N -- no --> O[Error: school invalid or not authorised] --> K
    N -- yes --> P[Resolve school contact: auto if one, else SST862 search; Cmd03 re-searches]
    P --> Q{Contact phone and name present}
    Q -- no --> R[Error: contact missing] --> K
    Q -- yes --> S{Active GIRO month entered, valid format, in year range}
    S -- no --> T[Error: month blank or invalid] --> K
    S -- yes --> U[Compute window: month 1st to month 1st plus 30 days]
    U --> V[Load subfile: classes at school, active enrolments, GIRO/payment filter, valid handphone or household fallback pre-selected X]
    V --> W{Selectable count fits SMS balance and greater than 0}
    W -- no --> X[Error: balance insufficient or no selectable student] --> K
    W -- yes --> Y[SCRN2/SCRN3: adjust Sel marks, I views class or student detail]
    Y --> Z{Sel values valid X, I or blank}
    Z -- no --> AA[Clear invalid Sel, show use X message] --> Y
    Z -- yes --> AB{Cmd07 Accept}
    AB -- no, Enter --> Y
    AB -- yes --> AC{Any X row}
    AC -- no --> Y
    AC -- yes --> AD[Write selected students to WRKLBL and WRKFIL, status OK]
    AD --> AE[Controller: call SST951 with message headers and segments, then cleanup and zero members]
```

---

## 6. Decision Logic

| Decision | Condition | True Branch | False Branch |
|---|---|---|---|
| Auth gate (CLP) | SGM580 returns 'OK' | Prepare work files, run screen | End silently |
| Pre-fill header | WTXT2H not blank | Skip SCRN0, assemble preview | Open SCRN0 |
| Return (SCRN0) | Cmd01 | Status 'NK', end | Validate text |
| Template | MKTSMT 33 chained and status 'A' | Continue | ERR,5 / ERR,6 |
| Text | YTXT2H not blank | Continue | ERR,7 |
| Contact auto-prompt | Phone or name still blank at startup | SST862 once | Continue |
| School zero | YTRNUM = 0 | ERR,2 | Existence check |
| School exists | TBLSTR chained | Authority check | ERR,3 |
| School authorised | SGM527 returns 'Y' | Enable Cmd03, resolve contact | ERR,1 |
| Contact count | Exactly one 'S'-type contact | Auto-fill | SST862 search |
| Contact phone | WTEPHN present | Name check | ERR,10 |
| Contact name | TSNAM present | Month check | ERR,14 |
| Month blank | WFMTH = 0 | ERR,12 | Format check |
| Month valid | SGM525 passes | Year-range check | ERR,13 |
| Month in range | DAT506 passes | Compute window | DAT506 message (ind 29) |
| Class in window | SCLASD <> SCLAED AND SCLASD <= WTODT | Read enrolments | Skip class |
| Enrolment in window | Seq <> 0, start <> end, start <= WTODT, end = 0 or >= WFRDT | Payment filter | Skip student |
| Payment record | SSTPYM chained (found) | Skip student | Period check |
| Payment period | SSPSDT <= month AND (SSPEDT = 0 OR >= month) | Include student | Skip student |
| Personal phone valid | Not blank, +65 prefix, CHKMBL pass | Pre-select 'X', label Student | Household fallback |
| Household phone valid | First SSTHHYL1 contact passes checks | Select, label Father/Mother/Guardian | Row not selectable |
| Balance gate | Selectable count <= balance AND > 0 | Accept selection screen | ERR,8 / ERR,9 |
| Sel value | 'X' / 'I' / blank | Count / view / ignore | Clear row, ERR,11 |
| View branch (Sel I) | YCMTYP = 'N' | SGM601 by class number | SGM663 by student + class |
| Accept | At least one 'X' row | Write work files, status 'OK' | ERR,9 |
| Dedupe | Student number found in WRKLBLL1 | Skip write | Write WRKLBL + WRKFIL |
| Send (CLP) | Status = 'OK' | Call SST951 | Skip send |

---

## 7. State Transitions

| From | Event | To |
|---|---|---|
| Menu | Auth pass | SCRN0 (text entry) or SCRN1 (pre-fill path) |
| SCRN0 | Cmd01 | Ended (status 'NK', no send) |
| SCRN0 | Enter, validation fail | SCRN0 (error) |
| SCRN0 | Enter, validation pass | SCRN1 (setup) |
| SCRN1 | Cmd02 | SGM526 search, back to SCRN1 |
| SCRN1 | Cmd03 | SST862 search, back to SCRN1 |
| SCRN1 | School/contact/month valid | SCRN2/SCRN3 (selection) |
| SCRN2/3 | Cmd01 | SCRN1 |
| SCRN2/3 | Sel 'I' | SGM601 or SGM663, back to SCRN2/3 |
| SCRN2/3 | Cmd07, valid X rows | Ended (status 'OK', dispatch) |
| SCRN2/3 | Cmd07, no X rows | SCRN2/3 (ERR,9) |

---

## 8. Business Rules

The full business rules list is reproduced below (mirrors SST576-Business-Rules-Wiki.md).

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The CL controller
retrieves the IBM i user profile and calls SGM580 (program type 'SCH', minimum access level
1, program name 'SST576') before preparing the work files and launching SST576. If the
check fails, the program ends silently with no message. The resolved school user number,
default school number, and access level are passed into the screen program.

Source: SST576CL.CLP lines 28-32, 42-44.

### BR-002: Access Level Minimum of 1 Required

The minimum access level required to use this module is 1, fixed in the controller program.
It cannot be changed without a source code change and recompile.

Source: SST576CL.CLP line 15.

### BR-003: The Message Uses a Hardcoded SMS Template (Number 33)

The module is locked to SMS template number 33 (hardcoded). At startup the template text is
loaded silently; on the text screen pass and again just before the preview assembly, the
template must exist and be active (status 'A'), otherwise no message can be composed or
sent.

Business Impact:
- Missing template: "Template Message does not exist."
- Inactive template: "Template Message is not active, not allow to send."

Source: SST576.RPG lines 137-156, 178-192, 224-230.

### BR-004: The User Enters the Editable Text Portion of the Message

The fixed template provides the frame of the message; the editable portion (template
characters 28-227) is shown on SCRN0 (field YTXT2H, 227 characters). The user must enter
text here; a blank text is rejected with "Please enter road name & period of road closure."
(the error text names the expected content).

Source: SST576.RPG lines 155-156, 167, 196-200.

### BR-005: The Full Message Is Assembled From Template Fragments and the Contact

The complete message is built as two segments: segment 1 = (the entered text) + (template
characters 228-246); segment 2 = (template fragment: contact-name portion) + (name appeared
in SMS) + (template fragment: contact-phone portion) + (school contact phone) + (trailing
template fragment). The preview (WMHTXT) is the two segments concatenated and refreshes
after the contact is resolved and before the send pass.

Source: SST576.RPG lines 231-248, 420-430.

### BR-006: The School Base Is Pre-filled and Must Exist and Be Authorised

The user's default school (from the SGM580 result) is pre-filled. The School Base number
(3 digits) must not be zero, must exist in the School Master (TBLSTR), and the signed-in
user must be authorised for it (SGM527). Once a school passes validation, the Cmd03
(School Contact#) label is enabled.

Business Impact:
- Zero: "Please enter a valid school code."
- Not in School Master: "School code does not exist."
- Not authorised: "You are not authorised to send sms for this store."

Source: SST576.RPG lines 133, 278-313.

### BR-007: Cmd02 Opens the Authorised School Search

Cmd02 (Search School) opens the authorised-school search program (SGM526) with the signed-in
user's internal user number. If a school is returned, it is loaded as the School Base and
the School Master name is displayed; the screen then refreshes (running the full school
validation).

Source: SST576.RPG lines 262-274.

### BR-008: The SMS School Contact Is Resolved Automatically or by Search

For the School Base, the module reads the SMS school contact file (MKTSTE) and counts only
contact rows of type 'S'. If the school has exactly one such contact, the phone and name
are filled automatically. If there are zero or several, the school-contact search program
(SST862) is opened and the user's choice is loaded. At startup, if the auto-fill did not
produce a phone or a name, SST862 is opened before the first display. The contact phone and
the "Name Appeared in SMS" must both be present before the student list loads:
- No phone: "Contact phone number not found.Pls check SMS school contact file."
- No name: "Store Name is blank, check School Contac# !"

Cmd03 (School Contact#), shown once a valid school is entered, opens the same search again.

Source: SST576.RPG lines 211-221, 315-331, 345-355, GETPHN lines 643-661.

### BR-009: The Active GIRO Month Must Be Entered, Valid, and In Range

The Active GIRO month (6 digits, YYYYMM) must not be zero, must be a valid month (checked
by SGM525), and must be within the allowed year range (checked by DAT506, which also
supplies the specific range error message). From the month, the processing window is
computed: Date From = Date To = the first day of that month (YMD), then Date To is advanced
by 30 days.

Business Impact:
- Blank month: "Active month not be blank."
- Invalid month: "Active month must be YYYYMM format."
- Out-of-year-range: the message returned by DAT506 is shown.

Source: SST576.RPG lines 359-402.

### BR-010: The Subfile Is Built From the School's Classes

The class list for the school (SGMCLSL2, positioned by school number) drives the subfile. A
class is processed only if its class start date is not equal to its class end date and its
class start date is not after the window end date. Students are then read per class from
the student-class registration file (SSTMTML2).

Source: SST576.RPG lines 562-573 and GETNSL lines 588-590.

### BR-011: Only Currently Active Student Enrolments Are Listed

For each class, a student-class record is listed only if: the enrolment sequence is not
zero, the enrolment start date is not equal to the enrolment end date, the enrolment start
date is not after the window end date, and the enrolment end date is either zero or not
before the window start date. The enrolment start/end dates are shown on the subfile row
(converted to day-month-year for display).

Source: SST576.RPG lines 591-609, 611-622.

### BR-012: The GIRO / Payment Filter Decides Which Students Are In Scope

For each active enrolment, the module chains the payment file (SSTPYM) by student number
and sequence. If a payment record IS found, the student is skipped. If no payment record is
found, the student is included only when the Active GIRO month falls within the enrolment's
payment period (payment start date not after the month, and payment end date either zero or
not before the month); otherwise the student is skipped. The exact business meaning of
SSTPYM is Unable to determine from source code (SSTPYM not staged); the reading "students
with a payment record for the month are already paid and are excluded" is the most
consistent interpretation.

Source: SST576.RPG lines 599-609.

### BR-013: A Valid Student Handphone Is Required for Selection

Each student's handphone (from the student contact record) is checked: it must not be blank,
must start with '+' immediately followed by '+65' (the '+65' prefix is stripped before the
format check), and must pass the shared mobile-format program CHKMBL. Students that pass
are pre-marked 'X', counted, and shown with phone-type label "Student"; students that fail
are shown but not selectable (blank Sel, row highlighted).

Source: SST576.RPG GETMST lines 680-716. CHKMBL internals: Unable to determine from source
code (not staged).

### BR-014: Household Handphone Fallback for Students Without a Valid Phone

If a student has no valid personal handphone, the module reads the household contact logical
file (SSTHHYL1) by the student's household number. For each household contact it applies
the same '+65' prefix and format validation; the first household contact with a valid phone
is used: the student becomes selectable ('X'), is counted, and the phone-type label shows
the contact's role (Father, Mother, or Guardian). If no household contact is valid, the
student remains not selectable.

Technical note: an earlier version read the household master (*STHHD) directly; that chain
is commented out (15122) and the household logical (SSTHHYL1) read replaced it.

Source: SST576.RPG lines 718-724, GETHHY lines 744-784, GETTYP lines 788-800, F-spec line 21.

### BR-015: The SMS Balance Must Cover the Selectable Students

After the subfile is loaded, if the number of selectable (valid-handphone) students exceeds
the school's remaining SMS balance, "SMS bal qty is not sufficient for this school to send
message." is shown. If there are no selectable students at all, "There is no record selected
for SMS to be sent." is shown and the user stays on the school screen.

Source: SST576.RPG lines 96-98, 407-418.

### BR-016: Sel Accepts X (Select) or I (View) Only

In the Sel column the user may key 'X' (select) or 'I' (view). 'I' opens the class-
information program (SGM601) for normal-class rows (by class number), or the student-detail
program (SGM663) for other rows (by student number and class number); a viewed row is not
counted as selected. Any other non-blank value is cleared on the row (the row is updated)
and "Pls use 'X' to select student." is shown on the next pass.

Source: SST576.RPG lines 464-487.

### BR-017: Cmd07 (Accept) Writes the Selected Students to the Work Files

Pressing Cmd07 (Accept) after a clean Sel validation scans all subfile rows. For each
'X'-marked row not already present in the session log (checked by student number against
WRKLBLL1), the module writes: (a) a send-log record with the student name, handphone, and
school (WRKLBL); and (b) a message record with the student number, the first message
segment, and the contact segment (WRKFIL). If no 'X' rows remain, "There is no record
selected for SMS to be sent." is shown. On success the entered text is returned as the
message header and the status is set to 'OK'.

Source: SST576.RPG lines 505-541.

### BR-018: The Controller Sends Via the Shared SMS Sender on Status OK

After SST576 returns, the controller continues only when the status is 'OK'. It then calls
the shared SMS sending program SST951 with the message source ('By Others'), message type
('From School'), the school number (returned by the program), the reference source type
'C' (initialised in the screen program, "C=Student"), and the two message segments. On exit, all overrides are removed and the three work members
(WRKLBLL1, WRKLBL, WRKFIL) are zeroed. The internal behaviour of SST951 is Unable to
determine from source code (not staged).

Source: SST576CL.CLP lines 42-52.

### BR-019: Cmd01 (Return) Exits Without Sending

Pressing Cmd01 (Return) on the text screen sets the status to 'NK' and ends the program;
pressing Cmd01 on the school or selection screens returns to the previous screen. The
controller sees a status other than 'OK' and skips the SMS sending call entirely.

Source: SST576.RPG lines 173-176, 258, 448 and SST576CL.CLP line 45.

### BR-020: Leftover Work-File Records From a Previous Session Are Deleted

At startup the module positions at the first record of the session work files and deletes
any existing records in the WRKLBL (via its logical WRKLBLL1) and WRKFIL members, so each
session starts with an empty log even if the same member was reused.

Source: SST576.RPG lines 117-129.

### BR-021: A Pre-filled Text Header Skips the Text Screen

The controller declares a pre-fill header variable (&TXT2H, 230 characters, default blank).
If a non-blank value is passed in, the program loads it as the entered text and jumps
straight to the preview-assembly/school stage, skipping the text entry screen (and its
template-existence and blank-text checks). With the default blank value the normal text
screen flow applies.

Source: SST576CL.CLP line 13 and SST576.RPG lines 158-161.

---

## 9. User Stories

The full user stories are reproduced below (mirrors SST576-User-Stories.md).

### US-001 | Secure Access to the GIRO-Student Urgent-Matters SMS

**As a** system operator, **I want to** the module to verify that only registered School
Users with at least access level 1 can open this screen, **so that** only authorised school
staff can initiate urgent-matters SMS to students.

Acceptance criteria:
- Given a user profile without a registered School User account, or with an access level
  below 1, then selecting the menu option ends the program silently.
- Given a registered School User with access level 1 or higher, then the controller prepares
  the per-session work-file members and the message text screen opens with the default
  school pre-filled.
- The screen shows the notice that all SMS sent will be logged and the user is responsible
  for the message contents.

Business Rules Covered: BR-001, BR-002.

### US-002 | Compose the Urgent Message Text From the Fixed Template

**As a** school administration user, **I want to** the message frame to be pre-filled from
the standard urgent-matters template, with an editable text portion for the specific details
(for example a road name and period of road closure), **so that** the urgent SMS follows the
standard wording and I only type the specifics.

Acceptance criteria:
- The message frame is loaded from SMS template number 33 (hardcoded) and the editable text
  field (SCRN0, 227 characters) is shown.
- Missing template -> "Template Message does not exist."; inactive template -> "Template
  Message is not active, not allow to send."
- Blank text -> "Please enter road name & period of road closure."
- A non-blank pre-filled header skips the text screen and assembles the preview directly
  (template-existence and blank-text checks bypassed on this path).

Business Rules Covered: BR-003, BR-004, BR-021.

### US-003 | Choose the School Base and the SMS School Contact

**As a** school administration user, **I want to** confirm the school to send from (my
default is pre-filled) and have the correct school contact phone and name used in the
message, **so that** students receive an SMS that identifies the right school and contact
number.

Acceptance criteria:
- Zero School Base -> "Please enter a valid school code."; not in School Master -> "School
  code does not exist."; not authorised -> "You are not authorised to send sms for this
  store."
- Exactly one school-type contact -> phone and name auto-filled.
- No contact or several -> SST862 opens for a choice; Cmd03 re-opens the search.
- Missing phone -> "Contact phone number not found.Pls check SMS school contact file.";
  blank name -> "Store Name is blank, check School Contac# !"

Business Rules Covered: BR-005, BR-006, BR-007, BR-008.

### US-004 | Set and Validate the Active GIRO Month

**As a** school administration user, **I want to** specify the month for which GIRO students
are being reminded, and have the system verify the month, **so that** the recipient list
covers exactly the right enrolment window.

Acceptance criteria:
- Blank month -> "Active month not be blank."
- Invalid month -> "Active month must be YYYYMM format."
- Out-of-year-range -> the year-range message from the shared date check.
- Valid month -> the window is the first day of that month through the first day plus 30
  days, and the student list is built for that window.

Business Rules Covered: BR-009.

### US-005 | Review and Select the Active GIRO Students to Receive the SMS

**As a** school administration user, **I want to** see the active GIRO students for the
chosen month -- with a household phone shown when a student has no valid personal handphone
-- pre-selected where a valid number exists, **so that** I can adjust the recipient list
before sending.

Acceptance criteria:
- The subfile lists students whose enrolment overlaps the window and who pass the GIRO/
  payment filter (the exact business meaning of the payment filter is Unable to determine
  from source code).
- A student without a valid personal phone is matched to the first valid household contact
  (labelled Father, Mother, or Guardian).
- No valid phone -> row shown but not selectable.
- Valid phone -> pre-marked 'X', counted, labelled Student / Father / Mother / Guardian.
- Selectable count exceeds the balance -> "SMS bal qty is not sufficient for this school to
  send message."; none selectable -> "There is no record selected for SMS to be sent."
- Sel 'I' opens the class information (normal classes) or the student detail, not counted.
- Any other Sel value is cleared with "Pls use 'X' to select student."

Business Rules Covered: BR-010, BR-011, BR-012, BR-013, BR-014, BR-015, BR-016.

### US-006 | Accept and Hand the Selected Students to the SMS Sending Chain

**As a** school administration user, **I want to** press Cmd07 to accept the selection and
have every selected student logged with the composed message, **so that** the SMS chain can
dispatch one SMS per selected student (or household contact).

Acceptance criteria:
- Cmd07 with at least one 'X' row -> a send-log record (name, handphone, school) and a
  message record (student number, segments) are written per selected student (deduped), and
  status 'OK' is returned.
- Cmd07 with no 'X' rows -> "There is no record selected for SMS to be sent."
- Status 'OK' -> the controller calls SST951; the sender's internal behaviour is Unable to
  determine from source code (not staged).

Business Rules Covered: BR-017, BR-018.

### US-007 | Return Without Sending

**As a** school administration user, **I want to** leave the module at any time without
sending, **so that** a changed mind costs nothing and nothing is logged.

Acceptance criteria:
- Cmd01 on the text screen -> status 'NK', program ends, controller skips the send.
- Cmd01 on the school or selection screens -> steps back without sending.
- Any end without status 'OK' -> no SMS dispatched; the controller still removes the
  overrides and zeroes the three work members.

Business Rules Covered: BR-019, BR-020.

---

## 9A. Embedded ERD (Business View)

The full ERD content is embedded below (mirrors SST576-ERD.md).

### 9A.1 Entity Overview

Eleven database files are accessed by the SST576 module. Eight are read-only reference or
configuration files; three are per-session work files. The household master *STHHD appears
in the F-spec but is disabled (15122) and not accessed at runtime.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| SMS Template Master | MKTSMT | SCSRC (inferred) | Template number (33 used) | Supplies the fixed message frame (status must be 'A') |
| School Master | TBLSTR | CTLSRC/MMSRC | School number | Validates the School Base and supplies the school name |
| SMS School Contact | MKTSTE | SCSRC (inferred) | School number (sequential read) | School-type contacts; phone + name shown in the SMS |
| Class List | SGMCLSL2 | SCSRC (inferred) | School number (positioned) | Classes at the school that drive the student list |
| Student-Class Registration | SSTMTML2 | SCSRC (inferred) | Class number (positioned) | Per-class student enrolments with dates and payment period |
| Payment Record | SSTPYM | SCSRC (inferred) | Student number + sequence (chained) | GIRO/payment filter (found -> student skipped) |
| Student Master | SSTMSX | SCSRC (inferred) | Student number | Student name |
| Student Contact | SSTMST | SCSRC (inferred) | Student number | Student's personal handphone |
| Household Contact | SSTHHYL1 | SCSRC (inferred) | Household number (positioned) | Household phone fallback with contact role |
| System Options (SMS Balance) | OPTIONE | SCSRC (inferred) | Option number (0183) | Supplies the school SMS balance (field at position 103) |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| Session Send Log | WRKLBL / WRKLBLL1 | -- | Multi-member (member per run) | Per-recipient send-log records; dedupe key (student number) |
| Session Message File | WRKFIL | -- | Multi-member (member per run) | Per-recipient message records (student number + segments) |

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
    CLASS_LIST {
        numeric ClassNumber PK
        numeric SchoolNumber FK
        date ClassStartDate
        date ClassEndDate
    }
    STUDENT_CLASS_REG {
        numeric StudentNumber
        numeric Sequence
        numeric ClassNumber FK
        numeric HouseholdNumber
        date EnrolStart
        date EnrolEnd
        date PaymentStart
        date PaymentEnd
    }
    PAYMENT_RECORD {
        numeric StudentNumber
        numeric Sequence
    }
    STUDENT_MASTER {
        numeric StudentNumber PK
        string StudentName
    }
    STUDENT_CONTACT {
        numeric StudentNumber FK
        string Handphone
        numeric HouseholdNumber
    }
    HOUSEHOLD_CONTACT {
        numeric HouseholdNumber FK
        string Handphone
        string ContactType
    }
    SYSTEM_OPTIONS {
        numeric OptionNumber PK
        numeric SmsBalanceAtField103
    }
    SESSION_SEND_LOG {
        numeric StudentNumber
        string StudentName
        string Handphone
        numeric SchoolNumber
    }
    SESSION_MESSAGE_FILE {
        numeric StudentNumber
        string MessageSegment1
        string ContactSegment
    }
    SCHOOL_MASTER ||--o{ CLASS_LIST : "classes located at"
    SCHOOL_MASTER ||--o{ SMS_SCHOOL_CONTACT : "contacts registered for"
    CLASS_LIST ||--o{ STUDENT_CLASS_REG : "enrolments in class"
    STUDENT_CLASS_REG ||--o| PAYMENT_RECORD : "payment checked for"
    STUDENT_MASTER ||--o{ STUDENT_CLASS_REG : "enrolled in"
    STUDENT_MASTER ||--o| STUDENT_CONTACT : "contact record for"
    STUDENT_CONTACT }o--o{ HOUSEHOLD_CONTACT : "falls back to"
    SMS_TEMPLATE_MASTER ||--|| SESSION_MESSAGE_FILE : "frame assembled into"
    SYSTEM_OPTIONS ||--o{ SESSION_SEND_LOG : "balance checked for"
```

> **Rendering note:** the STUDENT_CLASS_REG to PAYMENT_RECORD relationship is an
> application-level chain (student number + sequence); a found record excludes the student
> from the list. STUDENT_CONTACT to HOUSEHOLD_CONTACT is an application-level fallback read
> by household number. All relationships are application-enforced, not database constraints.

### 9A.3 Entity Definitions

#### SMS Template Master (MKTSMT)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Template Number | (chain field) | Numeric | PK (inferred) | Hardcoded 33 in this module |
| Template Status | SMTSTS | Character 1 | -- | Must be 'A' (active), else no send |
| Template Text | SMTTXT | Character (long) | -- | Cut into message fragments |

Full record layout: Unable to determine from source code (not staged).

#### School Master (TBLSTR)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric 3,0 | PK | Validated as non-zero and present |
| School Name | STRNAM | Character 30 (inferred) | -- | Displayed next to the School Base field |

#### SMS School Contact (MKTSTE)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (position key) | Numeric 3,0 | K1 (inferred) | Position read from the school |
| Contact Type | STETYP | Character 1 | -- | Only 'S' rows counted |
| Contact Phone | STEPHN | Character 20 | -- | "Contact phone number not found" when blank |
| Contact Name | STENAM | Character 8 | -- | Becomes the "Name Appeared in SMS" |

#### Class List (SGMCLSL2)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | SCLNUM | Numeric (inferred) | PK | Key of the student-class registration read |
| School Number | (position key) | Numeric 3,0 | K1 (inferred) | The validated school |
| Class Start Date | SCLASD | Date (YMD 8) | -- | = SCLAED or > window end -> class skipped |
| Class End Date | SCLAED | Date (YMD 8) | -- | Compared with the class start |

Full layout: Unable to determine from source code.

#### Student-Class Registration (SSTMTML2)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (position key) | Numeric | K1 (inferred) | From the class list |
| Student Number | SSNUMB | Numeric 8,0 (inferred) | -- | Name/phone lookup key; dedupe key in session log |
| Sequence | SSPSEQ | Numeric | -- | Zero -> enrolment skipped; part of the payment key |
| Class | SSMCCL | Numeric (inferred) | -- | Carried to the subfile (hidden) and to SGM663 |
| Enrolment Start | SSMCSD | Date (YMD 8) | -- | Active-window filtering |
| Enrolment End | SSMCED | Date (YMD 8) | -- | Zero or >= window start = in window |
| Payment Period Start | SSPSDT | Numeric (YYYYMM) | -- | GIRO month must be >= this |
| Payment Period End | SSPEDT | Numeric (YYYYMM) | -- | Zero or >= GIRO month |
| Household Number | SSHHDN | Numeric (inferred) | -- | Key of the household contact fallback |

Full layout: Unable to determine from source code.

#### Payment Record (SSTPYM)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | (chain field) | Numeric | K1 | From the enrolment record |
| Sequence | (chain field) | Numeric | K2 | From the enrolment record |

Business meaning: Unable to determine from source code (file not staged). A found record
excludes the student from the list.

#### Student Master (SSTMSX)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | (chain field) | Numeric 8,0 | PK (inferred) | From the enrolment record |
| Student Name | SSNAME | Character 25 (inferred) | -- | Displayed on the subfile row |

#### Student Contact (SSTMST)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | (chain field) | Numeric 8,0 | PK (inferred) | From the enrolment record |
| Handphone | SSPAGR | Character 10 | -- | Validated: not blank, +65 prefix, CHKMBL format |
| Household Number | SSHHDN | Numeric (inferred) | -- | Used for the household fallback |

#### Household Contact (SSTHHYL1)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Household Number | (position key) | Numeric | K1 (inferred) | From the student |
| Contact Phone | SHYHPN | Character 10 (inferred) | -- | Validated: +65 prefix, CHKMBL format |
| Contact Type | SHYTYP | Character 1 | -- | F -> Father, M -> Mother, G -> Guardian |

Full layout: Unable to determine from source code.

#### System Options / SMS Balance (OPTIONE)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Option Number | (chain field) | Numeric | PK (inferred) | 0183 record is chained |
| School SMS Balance | CTLQNV (position 103) | Numeric (width inferred) | -- | Selectable student count must not exceed it; missing record treated as 0 |

Full record layout: Unable to determine from source code.

#### System Control (MENUCTL)

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Row 1 header |
| Screen Title | CTLSCR | Character 78 | Footer line |

Source: 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf (staged copy).

#### Session Work Files (WRKLBL/WRKLBLL1, WRKFIL)

| Business Entity | Physical File | Provable Fields | Notes |
|---|---|---|---|
| Session Send Log | WRKLBL (logical WRKLBLL1) | Student number (dedupe key), student name (WSNAME), handphone (WSADD1), school (WSPOST/WTRNUM) | One record per selected student |
| Session Message File | WRKFIL | Student number (WFKYF1), first message segment (WFDAF1), contact segment (WFDAF2) | One record per selected student |

Work-file definitions not staged: Unable to determine from source code.

### 9A.4 Relationship Descriptions

All relationships are application-enforced only. No database-level foreign key constraints
exist.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | School Master | Class List | TBLSTR -> SGMCLSL2 | One-to-many (app-level) | Confirmed | Classes are positioned by the validated school number. |
| R-002 | School Master | SMS School Contact | TBLSTR -> MKTSTE | One-to-many (app-level) | Confirmed | School-type ('S') contact rows are read; exactly one auto-fills, otherwise SST862 searches. |
| R-003 | Class List | Student-Class Registration | SGMCLSL2 -> SSTMTML2 | One-to-many (app-level) | Confirmed | Enrolments are positioned by class number; active-window filtering is in the program. |
| R-004 | Student-Class Registration | Payment Record | SSTMTML2 -> SSTPYM | One-to-zero/one (app-level) | Confirmed | Chain by student + sequence; a found record excludes the student (meaning Unable to determine from source code). |
| R-005 | Student Master | Student-Class Registration | SSTMSX -> SSTMTML2 | One-to-many (app-level) | Confirmed | The student name is looked up per enrolment. |
| R-006 | Student Master | Student Contact | SSTMSX -> SSTMST | One-to-zero/one (app-level) | Confirmed | The personal handphone is looked up per student. |
| R-007 | Student Contact | Household Contact | SSTMST -> SSTHHYL1 | One-to-many fallback (app-level) | Confirmed | When the personal phone is invalid, household contacts are read by household number; the first valid one is used (labelled Father/Mother/Guardian). |
| R-008 | SMS Template Master | Session Message File | MKTSMT -> WRKFIL | Application-level assembly | Confirmed | The template text is cut into fragments and reassembled per recipient message record. |
| R-009 | Student-Class Registration | Session Send Log | SSTMTML2 -> WRKLBL | One-to-zero/one (app-level) | Confirmed | A selected student writes one send-log record; duplicates are skipped via the WRKLBLL1 chain. |
| R-010 | System Options | Session Send Log | OPTIONE -> WRKLBL | Application-level check | Confirmed | The balance (option 0183) must cover the selectable student count before the selection screen is accepted. |
| R-011 | System Control | (all screens) | MENUCTL -> (screen header) | n/a (screen header) | Confirmed | Header/footer read at startup. No writes. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Read-heavy, session-write module | All master files are read-only; the only writes are to the per-session WRKLBL/WRKFIL members. |
| Work files are transient | The controller creates members per session, overrides the files to them, and zeroes them at the end. |
| Dedupe on student number | Before writing, the module chains the WRKLBLL1 logical by student number. |
| Template is a fixed number | Template 33 is hardcoded; the message frame cannot be varied from this screen. |
| Two-level phone resolution | Personal phone first; household contacts (by household number) as the fallback, with the contact role displayed. |
| Month-driven window | The GIRO month defines the processing window (month 1st to month 1st + 30 days). |
| Household master retired | The *STHHD F-spec is disabled (15122); the SSTHHYL1 logical read replaced the direct household chain. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1, program 'SST576' | Program ends silently, no screen |
| V-002 | SCRN0 | SMS template 33 | Must exist in the template master | "Template Message does not exist." |
| V-003 | SCRN0 | SMS template 33 | Must have status 'A' (active) | "Template Message is not active, not allow to send." |
| V-004 | SCRN0 | Editable text | Must not be blank | "Please enter road name & period of road closure." |
| V-005 | SCRN1 | School Base | Must not be zero | "Please enter a valid school code." |
| V-006 | SCRN1 | School Base | Must exist in the School Master | "School code does not exist." |
| V-007 | SCRN1 | School Base | User must be authorised (SGM527) | "You are not authorised to send sms for this store." |
| V-008 | SCRN1 | School contact phone | Must be present (auto or SST862) | "Contact phone number not found.Pls check SMS school contact file." |
| V-009 | SCRN1 | Name Appeared in SMS | Must be present | "Store Name is blank, check School Contac# !" |
| V-010 | SCRN1 | Active GIRO month | Must not be blank | "Active month not be blank." |
| V-011 | SCRN1 | Active GIRO month | Must be a valid YYYYMM month (SGM525) | "Active month must be YYYYMM format." |
| V-012 | SCRN1 | Active GIRO month | Must be in the allowed year range (DAT506) | Message returned by DAT506 |
| V-013 | SCRN1 | Selectable students vs balance | Count must be within the SMS balance and greater than 0 | "SMS bal qty is not sufficient..." or "There is no record selected for SMS to be sent." |
| V-014 | SCRN2 | Subfile rows | Must not be empty | "There is no record in the browse list. Please check." |
| V-015 | SCRN2 | Sel column | Only 'X', 'I', or blank allowed | Row cleared, "Pls use 'X' to select student." |
| V-016 | SCRN2 | Accept result | At least one 'X' row required | "There is no record selected for SMS to be sent." |

---

## 11. Business Objects

| Object | Business Meaning | Backing File |
|---|---|---|
| SMS Template | The fixed message frame (number 33) that seeds the urgent SMS | MKTSMT |
| School Base | The school the SMS is sent from; must be authorised for the user | TBLSTR |
| School Contact | The phone and name that appear in the SMS footer | MKTSTE |
| Active GIRO Month | The YYYYMM month that defines the recipient window | entered on SCRN1 (WFMTH) |
| Enrolment | A student-class registration record in the window | SSTMTML2 |
| Recipient Phone | The valid personal or household phone that receives the SMS | SSTMST / SSTHHYL1 |
| SMS Balance | The remaining sendable messages for the school | OPTIONE (0183, field 103) |
| Selected Recipient | An 'X'-marked student written to the session work files | WRKLBL / WRKFIL |

---

## 12. Database Analysis

### 12.1 MKTSMT -- SMS Template Master
Read-only; chained by template number 33. Status and text fragments used. Definition not
staged: Unable to determine from source code.

### 12.2 TBLSTR -- School Master
Read-only; chained by the school number. Validates existence, supplies the name.

### 12.3 MKTSTE -- SMS School Contact
Read positionally by school; only 'S'-type rows counted.

### 12.4 SGMCLSL2 -- Class List
Read positionally by school number. Class window filtering in the program.

### 12.5 SSTMTML2 -- Student-Class Registration
Read positionally by class number. Enrolment window + payment-period filtering in the
program.

### 12.6 SSTPYM -- Payment Record
Chained by (student number, sequence). GIRO/payment filter. Definition not staged: Unable
to determine from source code.

### 12.7 SSTMSX / SSTMST / SSTHHYL1 -- Student and Household Contacts
Chained by student number (name, personal phone); household contacts read positionally by
household number. Definitions not staged.

### 12.8 OPTIONE / MENUCTL / WRK*
OPTIONE: option 0183, field 103; missing record treated as 0. MENUCTL: header/footer.
WRKLBL (write) and WRKLBLL1 (chain/delete/position) per recipient; WRKFIL (write) per
recipient message. Definitions not staged: Unable to determine from source code.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`
> Mermaid source in Section 9A.2.

---

## 13. Data Flow

1. SGM580 resolves the School User (profile, school user number, default school, access
   level).
2. The controller creates the three work members and calls SST576 with the parameters.
3. SST576 reads OPTIONE (balance), sets the system date (DATE10/DAT507), pre-fills the
   default school, chains MKTSMT (template 33), and cleans the work files.
4. The user enters the editable text on SCRN0 (or a pre-fill header is loaded).
5. On SCRN1 the school is validated (TBLSTR, SGM527), the contact resolved (MKTSTE /
   SST862), and the GIRO month validated (SGM525, DAT506); the window is computed and the
   preview assembled.
6. The subfile is built: SGMCLSL2 (classes) -> SSTMTML2 (enrolments) -> SSTPYM (payment
   filter) -> SSTMSX/SSTMST (name/phone) -> SSTHHYL1 (household fallback) -> CHKMBL
   (format).
7. On Accept, the selected students are written to WRKLBL and WRKFIL (deduped by student
   number) and status 'OK' is returned.
8. The controller calls SST951 with the message headers and two segments, then cleans up.

---

## 14. User Interface Analysis

### 14.1 SCRN0 -- Message Text Screen

| Field | Business Meaning | Position (row/col) | Notes |
|---|---|---|---|
| CTLCTR | System name (centred) | 1/20 | From MENUCTL |
| WMHTXT | Message preview | 5/1 | O (459A), green |
| YTXT2H | Editable text portion | 12/1 | B (227A) |
| ERROR | Error line | 20/8 | O (68A) |
| CTLSCR | Screen footer | 21/2 | O (78A) |
| "Cmd 01 = Return" / "Cmd 07 = Accept" | Key labels | 22 | literals |
| "Note: Please be reminded that all..." | SMS-logging notice | 18/6 | literal |

### 14.2 SCRN1 -- School / Contact / Month / Preview

| Field | Business Meaning | Position (row/col) | Notes |
|---|---|---|---|
| WMHTXT | Full message preview | 5/1 | O (459A) |
| YTRNUM | School Base | 12/28 | B (3Y0) |
| YTRNAM | School name | 12/33 | O (30A) |
| "Student Active Month:" + WFMTH | Active GIRO month | 13/6, 13/28 | B (6Y0) |
| WTEPHN | Contact phone | 16/28 | O (20A) |
| TSNAM | Name Appeared in SMS | 16/72 | O (8A) |
| "Cmd 02 = Search School" | Opens SGM526 | 23/2 | literal |
| "Cmd 03 = School Contact#" | Opens SST862 | 22/34 | Shown when indicator 62 on |

### 14.3 SCRN2/SCRN3 -- Student Subfile

| Field | Business Meaning | Position (row/col) | Notes |
|---|---|---|---|
| YTRNUM / YTRNAM | School (echo) | 4/27, 4/32 | green / blue |
| "Student Active Month:" + WFMTH | Month (echo) | 5/3, 5/27 | green |
| WMHTXT | Preview (echo) | 6/1 | O (459A) |
| Sel | Selection mark | 14/2 | 'X', 'I', or blank |
| YSNUMB | Student number | 14/4 | O (8Y0) |
| YSNAME | Student name | 14/13 | O (25A), pink |
| YSMCSD | Enrolment start | 14/39 | O (8Y0, DMY display) |
| YSMCED | Enrolment end | 14/50 | O (8Y0, DMY display) |
| YSPAGR | Handphone | 14/61 | O (10A), red when invalid |
| YHPTYP | Phone-type label | 14/72 | Student / Father / Mother / Guardian |
| YCLNUM | Class (hidden) | -- | H |

Subfile: SFLSIZ 9, SFLPAG 8. Overlay (SCRN4): "Cmd 01 = Return", "Cmd 07 = Accept",
"Sel: I-View Class Details X-Sel", error line (row 22, red).

---

## 15. Reports

This module produces no printed reports. It writes session send-log and message records and
hands the send to SST951.

---

## 16. External Interfaces

### 16.1 Program Calls

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST576CL | School User auth gate (type 'SCH', MINLVL 1, program 'SST576') | Available (SCSRC) |
| MBRGET | SST576CL | Work member name | Available (_SUBPROGRAMS) |
| ADDMBR | SST576CL | Create work members | Available (_SUBPROGRAMS) |
| ADDLFMBR | SST576CL | Create logical work member | Available (_SUBPROGRAMS) |
| ZAPMBR | SST576CL | Zero work members | Available (_SUBPROGRAMS) |
| SST576 | SST576CL | Main screen program | This module |
| SST951 | SST576CL | Shared SMS sender (on status OK) | Not found |
| SGM526 | SST576 | Authorised school search (Cmd02) | Available (_SUBPROGRAMS) |
| SGM527 | SST576 | School access authority check | Available (_SUBPROGRAMS) |
| SST862 | SST576 | School contact search (auto-prompt / Cmd03) | Not found |
| SGM525 | SST576 | Date format validator (GIRO month) | Available (_SUBPROGRAMS) |
| DAT506 | SST576 | Year-range check (supplies range message) | Available (_SUBPROGRAMS) |
| SGM601 | SST576 | Class information (Sel 'I', normal class) | Not staged |
| SGM663 | SST576 | Student detail (Sel 'I', other classes) | Available (_SUBPROGRAMS) |
| CHKMBL | SST576 | Mobile number format check | Not found |
| DATE10 | SST576 | Current date with century | Available (CTLSRC) |
| DAT507 | SST576 | Date format conversion (YMD<->DMY) | Available (CTLSRC) |

### 16.2 Display Files

| Display File | Record Formats | Used By |
|---|---|---|
| SST576FM | SCRN0, SCRN1, SCRN2, SCRN3, SCRN4 | SST576 |

---

## 17. Error Handling

All error messages are stored in a compile-time array (ERR, 21 elements, 68 characters
each). The 14 messages used by this program:

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "You are not authorised to send sms for this store." | SGM527 rejects the entered school |
| ERR,2 | "Please enter a valid school code." | School Base is zero |
| ERR,3 | "School code does not exist." | School not found in the School Master |
| ERR,4 | "There is no record in the browse list. Please check." | Subfile has no rows on the selection screen |
| ERR,5 | "Template Message does not exist." | Template 33 missing |
| ERR,6 | "Template Message is not active, not allow to send." | Template 33 status not 'A' |
| ERR,7 | "Please enter road name & period of road closure." | Editable text blank |
| ERR,8 | "SMS bal qty is not sufficient for this school to send message." | Selectable student count exceeds the balance |
| ERR,9 | "There is no record selected for SMS to be sent." | No selectable/select 'X' student |
| ERR,10 | "Contact phone number not found.Pls check SMS school contact file." | School contact phone missing |
| ERR,11 | "Pls use 'X' to select student." | Sel holds a value other than X, I, or blank |
| ERR,12 | "Active month not be blank." | Active GIRO month zero |
| ERR,13 | "Active month must be YYYYMM format." | Month fails the SGM525 format check |
| ERR,14 | "Store Name is blank, check School Contac# !" | Name Appeared in SMS blank |

ERR,15 to ERR,21 are declared in the array (blank) and never assigned. The year-range check
uses the message returned by DAT506 itself, not an ERR entry.

CLP-level: an unauthorised SGM580 result ends the program silently; an RPG error aborts the
program and the controller still runs its cleanup (DLTOVR + ZAPMBR x3).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SST576CL with program type 'SCH' and MINLVL=1, program name 'SST576' |
| Access level | Hardcoded as 1 in SST576CL; requires a source change to modify |
| Per-school authority | SGM527 checked for the entered School Base (error 1); the Cmd02 search is restricted to authorised schools (SGM526 with the internal user number) |
| Write authority | The screen program writes only to the per-session WRKLBL/WRKFIL work files |
| Data sensitivity | Handphone numbers (personal and household) and free-text messages are handled; no master data is modified |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Program Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu / calling job] --> CL[SST576CL]
    CL --> SGM580
    CL --> MBR[MBRGET]
    CL --> ADD[ADDMBR]
    CL --> ADDL[ADDLFMBR]
    CL --> RPG[SST576]
    CL --> ZAP[ZAPMBR]
    CL --> SST951
    RPG --> SGM526
    RPG --> SGM527
    RPG --> SST862
    RPG --> SGM525
    RPG --> D506[DAT506]
    RPG --> D507[DAT507]
    RPG --> D10[DATE10]
    RPG --> SGM601
    RPG --> SGM663
    RPG --> CHK[CHKMBL]
```

### Hierarchy Table

| Caller | Callee | Purpose |
|---|---|---|
| Menu/calling job | SST576CL | Launch the module |
| SST576CL | SGM580 | School User auth gate |
| SST576CL | MBRGET / ADDMBR / ADDLFMBR | Create work members |
| SST576CL | SST576 | Run the screen |
| SST576CL | SST951 | Dispatch the SMS (on status OK) |
| SST576CL | ZAPMBR | Zero work members |
| SST576 | SGM526 | School search (Cmd02) |
| SST576 | SGM527 | School authority check |
| SST576 | SST862 | Contact search |
| SST576 | SGM525 / DAT506 | GIRO month validation |
| SST576 | DATE10 / DAT507 | Date handling |
| SST576 | SGM601 / SGM663 | Sel 'I' view |
| SST576 | CHKMBL | Mobile format check |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SST576CL --> SST576
    SST576CL --> SGM580
    SST576CL --> MBRGET
    SST576CL --> ADDMBR
    SST576CL --> ADDLFMBR
    SST576CL --> ZAPMBR
    SST576CL --> SST951
    SST576 --> SST576FM
    SST576 --> MENUCTL
    SST576 --> OPTIONE
    SST576 --> TBLSTR
    SST576 --> MKTSMT
    SST576 --> MKTSTE
    SST576 --> SGMCLSL2
    SST576 --> SSTMTML2
    SST576 --> SSTPYM
    SST576 --> SSTMSX
    SST576 --> SSTMST
    SST576 --> SSTHHYL1
    SST576 --> WRKLBL
    SST576 --> WRKLBLL1
    SST576 --> WRKFIL
    SST576 --> SGM526
    SST576 --> SGM527
    SST576 --> SST862
    SST576 --> SGM525
    SST576 --> DAT506
    SST576 --> DAT507
    SST576 --> DATE10
    SST576 --> SGM601
    SST576 --> SGM663
    SST576 --> CHKMBL
```

---

## 21. Logical Architecture

- **Presentation:** A five-format 5250 display file (SCRN0 text, SCRN1 setup, SCRN2/3
  subfile, SCRN4 overlay) driven by EXFMT with command-key routing.
- **Application:** One OPM RPG program (SST576) with a three-stage screen flow and seven
  subroutines (LDSFLE, GETNSL, GETPHN, GETMST, INTDTL, GETHHY, GETTYP).
- **Services:** Shared auth (SGM580), school search/authority (SGM526/SGM527), contact
  search (SST862), date utilities (DATE10/DAT507/SGM525/DAT506), mobile check (CHKMBL),
  detail views (SGM601/SGM663), and a shared SMS dispatcher (SST951).
- **Data:** Eleven read/reference files and three per-session work files prepared by the
  controller.
- **Cross-cutting:** SGM580 authentication gate; per-school authority (SGM527); SMS balance
  gate; month-driven processing window.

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

The module is the most complex of this module family (three-stage screen flow, ~820 lines
of calculation, seven subroutines, an 11-file read set). The main subtleties are the
month-driven window computation, the class/enrolment/payment inclusion chain, and the
two-level phone resolution with the household fallback.

### 23.2 Notable Patterns

- **Per-session work-file member pattern:** the controller creates and zeroes three members
  per run (MBRGET/ADDMBR/ADDLFMBR/OVRDBF/ZAPMBR).
- **Hardcoded template number:** template 33 is fixed; no selection.
- **Dedupe by student number:** the WRKLBLL1 chain prevents duplicate send-log/message
  records across repeated Accepts.
- **Best-effort balance read:** a missing OPTIONE 0183 record silently becomes balance 0.
- **Pre-fill path:** a non-blank &TXT2H from the controller bypasses the text screen (and
  its checks).

### 23.3 Missing Documentation

- The internal logic of SST951 (dispatcher), SST862 (contact search), and CHKMBL (formats)
  is not documented from source (not staged).
- The layouts of SGMCLSL2, SSTMTML2, SSTPYM, SSTMSX, SSTMST, SSTHHYL1, MKTSMT, MKTSTE,
  TBLSTR, OPTIONE, and the WRK* files are not staged.
- The business meaning of the SSTPYM payment filter is not derivable from the staged
  sources.

### 23.4 Commented-out / Removed Code

- F-spec line 21: the *STHHD household-master file spec is disabled (15122); the GETMST
  subroutine retains commented-out lines from the *STHHD chain version, and GETHHY/GETTYP
  are the 15122 replacement reading SSTHHYL1.
- GETMST lines 666-678: commented-out 15122 lines that previously marked a student
  not-selectable when the SSTMST record was missing; the current code falls through to the
  household fallback instead.
- SST576CL contains a commented-out DCL line for a 160-character &MSGTXT variable.
- The RPG header notes the 151222 change: "Chg read from *STHHY for household HP#".

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| MKTSMT | Read (chain 33) | Not staged | Template |
| TBLSTR | Read (chain) | Not staged | School master |
| MKTSTE | Read (position, type 'S') | Not staged | School contacts |
| SGMCLSL2 | Read (position) | Not staged | Class list |
| SSTMTML2 | Read (position) | Not staged | Enrolments |
| SSTPYM | Read (chain) | Not staged | Payment filter |
| SSTMSX | Read (chain) | Not staged | Student name |
| SSTMST | Read (chain) | Not staged | Student phone |
| SSTHHYL1 | Read (position) | Not staged | Household contacts |
| OPTIONE | Read (chain 0183) | Not staged | SMS balance |
| MENUCTL | Read (chain key 1) | Available (CTLSRC) | Header/footer |
| *STHHD | (disabled F-spec, not used) | -- | Retired 15122 |
| WRKLBL | Write (log) | Not staged | Per-session send log |
| WRKLBLL1 | Read/chain/delete | Not staged | Logical over WRKLBL |
| WRKFIL | Write (messages) | Not staged | Per-session messages |

### A.2 Programs

| Program | Availability | Role |
|---|---|---|
| SST576 | This module | Main screen |
| SST576CL | This module | Controller |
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
| SST951 | Not found | SMS dispatcher |
| SST862 | Not found | Contact search |
| CHKMBL | Not found | Mobile format check |

### A.3 Display Files

| Display File | Availability |
|---|---|
| SST576FM | This module (staged) |

### A.4 Printer Files

None.

### A.5 Summary

- 15 database files listed (1 staged as CTLSRC, 1 disabled, 13 not staged).
- 18 programs (2 this module, 11 available, 3 not found / not staged).
- 1 display file.
- 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Type | Staged Path |
|---|---|---|
| SST576CL.CLP | CL | 01_SOURCE_FILE\SST576CL_GIRO_Student_On_Urgent_MattersSch\SST576CL.CLP |
| SST576.RPG | RPG | 01_SOURCE_FILE\SST576CL_GIRO_Student_On_Urgent_MattersSch\SST576.RPG |
| SST576FM.DSPF | DSPF | 01_SOURCE_FILE\SST576CL_GIRO_Student_On_Urgent_MattersSch\SST576FM.DSPF |

Full text is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 |

---

## Appendix D: Program Call Matrix

### D.1 SST576CL (7 called programs)

| Call Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Auth gate | SCSRC |
| MBRGET | Work member name | _SUBPROGRAMS |
| ADDMBR | Create work members | _SUBPROGRAMS |
| ADDLFMBR | Create logical member | _SUBPROGRAMS |
| SST576 | Main screen | This module |
| SST951 | Dispatch SMS (on OK) | Not found |
| ZAPMBR | Zero work members | _SUBPROGRAMS |

### D.2 SST576 (12 active external calls)

| Call Target | Purpose | Where Staged |
|---|---|---|
| SGM526 | School search (Cmd02) | _SUBPROGRAMS |
| SGM527 | School authority | _SUBPROGRAMS |
| SST862 | Contact search | Not found |
| SGM525 | Month format check | _SUBPROGRAMS |
| DAT506 | Year-range check | _SUBPROGRAMS |
| DAT507 | Date conversion | CTLSRC |
| DATE10 | Current date | CTLSRC |
| SGM601 | Class info (Sel I) | Not staged |
| SGM663 | Student detail (Sel I) | _SUBPROGRAMS |
| CHKMBL | Mobile check | Not found |
| 2.0 (S598) | December 2026 | Copied+adapted from S588 set (same program SST576 under two S Nos); S-No metadata updated |

### D.3 Summary Statistics

- Total distinct called programs: 17.
- Available: 13. Not found / not staged: 4 (SST951, SST862, CHKMBL, SGM601).

---

*End of SST576 Complete Functional Specification (Business View v2.0)*
*Document standard: Business View v2 | December 2026*
