# SST575 -- To Tchr On Urgent Matters -SchBase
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
| Fig 4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.7 / 9A.2 |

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

The To Tchr On Urgent Matters -SchBase module (SST575 / SST575CL) lets an authorised school
user compose an urgent-matters SMS to teachers at a chosen school base. The message frame
is pre-filled from a fixed SMS template (number 33); the user enters the "Location, Date
and Time" specifics, picks the School Base and the SMS school contact (auto or via search),
reviews the list of active teachers with valid handphones (pre-selected), adjusts the Sel
marks, and accepts. The accepted teachers and the composed message are written to
per-session work files, and the controller calls the shared SMS sending program (SST951)
with the result.

### 1.1 Source Files Analyzed

| File | Type | Staged Path |
|---|---|---|
| SST575CL.CLP | CL Controller | 01_SOURCE_FILE\SST575CL_To_Tchr_On_Urgent_Matters_SchBase\SST575CL.CLP |
| SST575.RPG | Main screen RPG | 01_SOURCE_FILE\SST575CL_To_Tchr_On_Urgent_Matters_SchBase\SST575.RPG |
| SST575FM.DSPF | Display File | 01_SOURCE_FILE\SST575CL_To_Tchr_On_Urgent_Matters_SchBase\SST575FM.DSPF |

### 1.2 Scope

This specification covers the staged sources only. The internal behaviour of SST951 (the
SMS dispatcher), SST862 (school contact search), CHKMBL (mobile format check), SGM526
(school search), SGM527 (school authority), and the layouts of STCMSTL6 / MKTSMT / MKTSTE /
TBLSTR / GLCNTL / OPTIONE / WRK* is Unable to determine from source code (not staged). The
controller chain is documented at its interface only.

---

## 2. Program Overview

### 2.1 SST575CL -- CL Controller

**Purpose:** Authenticate the School User and wrap the screen program with per-session work
files.

**Behaviour (from staged source):**
1. Declare work member, message, and access-level variables (&MINLVL = 1, &PRGNM =
   'SST575').
2. Retrieve the IBM i user profile (RTVUSRPRF) and call SGM580 with program type 'SCH',
   minimum level 1, program name 'SST575'. If the returned code is not 'OK', end silently.
3. Obtain work member names (MBRGET) and create members in WRKLBL, WRKLBLL1, WRKFIL, and
   WRKAUD (ADDMBR / ADDLFMBR); override the files to those members (OVRDBF).
4. Call the screen program SST575, passing the message text variables.
5. If the returned status is 'OK', call SST951 (the shared SMS sender) with message source,
   type 'SCH', the school number, source type 'A' (teacher), and the two message segments.
6. On exit: remove all overrides (DLTOVR *ALL) and zero the four work members (ZAPMBR).

**Called by:** the menu / calling job. **Calls:** SGM580, MBRGET, ADDMBR, ADDLFMBR, SST575,
SST951, ZAPMBR.

**Observation:** one commented-out DCL line (a 160-character &MSGTXT variable, dated
16/7/24) and a commented-out &*XT2H (230A) declaration remain in the controller; the active
declaration set passes the two 256/203-character text variables into the program.

### 2.2 SST575 -- Main Screen RPG

**Purpose:** Three-stage screen program: compose the message text, set up the school base
and contact, and select the teacher recipients.

**Files:**
- SST575FM (CF, workstn, KINFDS INFDS) -- display file (SCRN0, SCRN1, SCRN2, SCRN3, SCRN4).
- MENUCTL, GLCNTL, MKTSMT, MKTSTE, TBLSTR, OPTIONE, STCMSTL6 (IF, disk) -- read-only.
- WRKLBL (O), WRKLBLL1 (O/K, logical), WRKFIL (O), WRKAUD (O, unused in this program).

**Subroutines:**
- GETPHN -- reads the school contact file for the school; counts contacts and auto-fills
  phone/name when exactly one exists.
- SKSCR0 -- assembles the full message preview from the entered text plus template
  fragments and the contact block.

**Key variables (business meaning):**
- CANCOD (status returned to controller: 'OK' / 'NK' / blank), YTXT2H (editable "Location,
  Date and Time" text), YTRNUM/YTRNAM (school base and name), WTEPHN (contact phone), TSNAM
  (name shown in SMS), WMHTXT (full message preview), WSYSD (system date YMD), WCMP#
  (company number), WMTNUM (template number = 33), WBALN (SMS balance), WCNT (selectable
  teacher count), ZCNT (new writes on accept), WCMP# etc.

**Called by:** SST575CL. **Calls:** SGM526, SGM527, SST862, CHKMBL, DATE10, DAT507, plus
the file chains/reads listed in Appendix A.

### 2.3 SST575FM -- Display File

**Record formats:** SCRN0 (message text), SCRN1 (school/contact/preview, subfile header),
SCRN2 (subfile control), SCRN3 (subfile row), SCRN4 (overlay: error line, command keys,
Sel help).

**Command keys:** Cmd01 = Return; Cmd02 = Search School; Cmd03 = School Contact#; Cmd07 =
Accept.

**Indicators used (business meaning):** 71 (Accept/Send pass), 21 (return path), 22 (school
field highlight), 23 (contact field highlight), 49/50/51 (subfile display/empty), 61 (row
not selectable), 62 (Cmd03 available once a valid school is entered), 71 (accept pass),
plus standard subfile control indicators.

---

## 3. Functional Specification

### 3.1 Startup Initialisation (before the loop)

1. Read GLCNTL (first record) to obtain the company number (WCMP#).
2. Read the SMS balance from OPTIONE (option 0183, field 103); if the record is missing the
   balance is 0.
3. Position at the first record of the session work files and delete any existing records
   in the WRKLBLL1 and WRKFIL members (leftover cleanup).
4. Set the template number to 33 (hardcoded) and chain MKTSMT for the template text.
5. Call DATE10/DAT507 to obtain the system date (day-month-year -> year-month-day, WSYSD).
6. Blank the message preview and set the screen status.

### 3.2 Stage 1 -- SCRN0: Message Text

1. Split the template: the "Location, Date and Time" portion (template chars 28-227) is
   shown as editable text (YTXT2H); the leading frame (chars 1-27) and the trailing
   fragments (chars 228-246 plus the contact fragment) are held for assembly.
2. Display SCRN0. Cmd01 sets status 'NK' and ends.
3. On Enter: the template must exist (else ERR,5) and be active -- status 'A' (else ERR,6);
   the entered text must not be blank (else ERR,7).
4. On success the module moves to SCRN1 (school setup).

### 3.3 Stage 2 -- SCRN1: School Base, Contact, Preview

1. Display SCRN1. Cmd01 returns to SCRN0 (or ends, per the screen). Cmd02 opens SGM526
   (authorised school search) with the internal user number; a returned school is loaded
   and its name chained from TBLSTR.
2. School validation (on change/refresh): the School Base must not be zero (ERR,2), must
   exist in TBLSTR (ERR,3), and the user must be authorised for it (SGM527; ERR,1).
3. Contact resolution (GETPHN): read MKTSTE for the school; if exactly one contact exists
   the phone and name auto-fill; otherwise SST862 opens for a choice. Cmd03 re-opens
   SST862 (shown once a valid school is entered). The phone (WTEPHN) must be present
   (ERR,10) and the name (TSNAM) must be present (ERR,12).
4. On valid school + contact, load the teacher subfile (3.4) and check the balance gate
   (3.5); the message preview (SKSCR0) refreshes whenever the contact or text changes and
   again before the send pass.

### 3.4 Stage 3 -- SCRN2/SCRN3: Teacher Subfile and Selection

1. Position STCMSTL6 by (company number, school base) and read forward. A teacher is
   listed only if: join date on/before the system date, and quit date zero or on/after the
   system date.
2. Handphone validation per teacher: not blank, '+' must be followed by '+65' (prefix
   stripped for the check), and CHKMBL must pass. Failing rows are shown but not selectable
   (blank Sel, row highlighted, indicator 61). Passing rows are pre-marked 'X' and counted
   (WCNT).
3. Balance gate: if the selectable count exceeds the SMS balance, "SMS bal qty is not
   sufficient for this school to send message." (ERR,8) and the user stays on the school
   screen. If there are no selectable teachers, ERR,9 and the user stays on the school
   screen.
4. On the selection screen: the subfile must not be empty (ERR,4). Sel accepts 'X' or blank
   only; any other value clears the row (UPDAT) and shows "Pls use 'X' to select student."
   (ERR,11).
5. Cmd07 (Accept): a clean Sel pass re-counts; for each 'X' row, the teacher number is
   chained against WRKLBLL1 (dedupe); if not already logged, a send-log record (WRKLBL:
   name, phone, school) and a message record (WRKFIL: teacher number, first message segment,
   contact fragment) are written. If no 'X' rows remain, ERR,9. On success the message
   headers are returned, status is 'OK', and the program ends.

### 3.5 SKSCR0 Subroutine (Message Assembly)

Assembles the full preview: (entered Location, Date and Time text) + (template chars
228-246) + ' ' + (contact fragment: contact name + phone + trailing fragment). Called after
every contact change and immediately before the send pass.

---

## 4. Logical Application Structure

```
Menu / calling job
   |
   +-- SST575CL (CL controller)
          |-- SGM580            (School User auth gate, type SCH, MINLVL 1)
          |-- MBRGET / ADDMBR / ADDLFMBR   (work members x4)
          |-- OVRDBF (WRKLBL, WRKLBLL1, WRKFIL, WRKAUD)
          |-- SST575 (RPG screen)
          |      |-- MENUCTL / GLCNTL (read)
          |      |-- MKTSMT (chain 33)
          |      |-- TBLSTR (chain school)
          |      |-- SGM526 (Cmd02 school search)
          |      |-- SGM527 (school authority)
          |      |-- MKTSTE (GETPHN) + SST862 (contact search)
          |      |-- OPTIONE (balance)
          |      |-- STCMSTL6 (teacher subfile)
          |      |-- CHKMBL (mobile check)
          |      |-- WRKLBL / WRKLBLL1 / WRKFIL (write/dedupe)
          |      |-- DATE10 / DAT507 (date)
          |-- IF status = OK: SST951 (SMS dispatch)
          |-- DLTOVR *ALL
          +-- ZAPMBR x4
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SST575CL. SGM580 validates the School User (type 'SCH', minimum level 1).
   On failure the program ends silently.
2. The controller creates the four per-session work members and calls SST575.
3. SST575 cleans the work files, loads template 33, sets the system date, and opens SCRN0.
4. The user enters the Location, Date and Time text (Cmd01 returns without sending).
5. On SCRN1 the school base is entered or searched (Cmd02/SGM526), validated, and the
   contact is resolved (auto or SST862/Cmd03). The teacher subfile loads with valid
   handphones pre-selected; the balance gate applies.
6. On SCRN2/SCRN3 the user adjusts the 'X' marks and presses Cmd07; the selected teachers
   are written to WRKLBL/WRKFIL (deduped) and status 'OK' is returned.
7. The controller calls SST951 to dispatch the SMS, then removes overrides and zeroes the
   four work members.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: To Tchr On Urgent Matters -SchBase] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Controller: create work members WRKLBL, WRKLBLL1, WRKFIL, WRKAUD, override files]
    D --> E[SST575: clear old work-file records, load template 33, set screen date]
    E --> F[SCRN0: enter Location, Date and Time text]
    F --> G{Cmd01}
    G -- yes --> H[Status NK, end, controller skips send]
    G -- no --> I{Template exists and active, text present}
    I -- no --> J[Error, redisplay SCRN0] --> F
    I -- yes --> K[SCRN1: School Base, contact, message preview]
    K --> L{Cmd02 Search School}
    L -- yes --> M[Open authorised school search SGM526, load school] --> N
    K --> N{School entered, exists, authorised}
    N -- no --> O[Error: school invalid or not authorised] --> K
    N -- yes --> P[Resolve school contact: auto if one, else SST862 search; Cmd03 re-searches]
    P --> Q{Contact phone and name present}
    Q -- no --> R[Error: contact missing] --> K
    Q -- yes --> S[Load teacher subfile: active teachers, valid handphone pre-selected X]
    S --> T{Selectable count fits SMS balance and greater than 0}
    T -- no --> U[Error: balance insufficient or no selectable teacher] --> K
    T -- yes --> V[SCRN2/SCRN3: adjust Sel marks]
    V --> W{Sel values valid X or blank}
    W -- no --> X[Clear invalid Sel, show use X message] --> V
    W -- yes --> Y{Cmd07 Accept}
    Y -- no, Enter --> V
    Y -- yes --> Z{Any X row}
    Z -- no --> V
    Z -- yes --> AA[Write selected teachers to WRKLBL and WRKFIL, status OK]
    AA --> AB[Controller: call SST951 with message headers and segments, then cleanup and zero members]
```

---

## 6. Decision Logic

| Decision | Condition | True Branch | False Branch |
|---|---|---|---|
| Auth gate (CLP) | SGM580 returns 'OK' | Prepare work files, run screen | End silently |
| Return (SCRN0) | Cmd01 | Status 'NK', end | Validate text |
| Template | MKTSMT 33 chained and status 'A' | Continue | ERR,5 / ERR,6 |
| Text | YTXT2H not blank | Move to SCRN1 | ERR,7 |
| School zero | YTRNUM = 0 | ERR,2 | Existence check |
| School exists | TBLSTR chained | Authority check | ERR,3 |
| School authorised | SGM527 returns 'Y' | Load contact | ERR,1 |
| Contact count | Exactly one contact | Auto-fill | SST862 search |
| Contact phone | WTEPHN present | Name check | ERR,10 |
| Contact name | TSNAM present | Load subfile | ERR,12 |
| Teacher active | Join date <= system date AND quit date = 0 or >= system date | Add to subfile | Skip row |
| Handphone valid | Not blank, +65 prefix, CHKMBL pass | Pre-select 'X', count | Show, not selectable |
| Balance gate | Selectable count <= balance AND > 0 | Accept selection screen | ERR,8 / ERR,9 |
| Sel value | 'X' or blank | Count | Clear row, ERR,11 |
| Accept | At least one 'X' row | Write work files, status 'OK' | ERR,9 |
| Dedupe | Teacher number found in WRKLBLL1 | Skip write | Write WRKLBL + WRKFIL |
| Send (CLP) | Status = 'OK' | Call SST951 | Skip send |

---

## 7. State Transitions

| From | Event | To |
|---|---|---|
| Menu | Auth pass | SCRN0 (text entry) |
| SCRN0 | Cmd01 | Ended (status 'NK', no send) |
| SCRN0 | Enter, validation fail | SCRN0 (error) |
| SCRN0 | Enter, validation pass | SCRN1 (school setup) |
| SCRN1 | Cmd02 | SGM526 search, back to SCRN1 |
| SCRN1 | Cmd03 | SST862 search, back to SCRN1 |
| SCRN1 | School/contact valid | SCRN2/SCRN3 (selection) |
| SCRN2/3 | Cmd01 | SCRN1 (or ended) |
| SCRN2/3 | Cmd07, valid X rows | Ended (status 'OK', dispatch) |
| SCRN2/3 | Cmd07, no X rows | SCRN2/3 (ERR,9) |

---

## 8. Business Rules

The full business rules list is reproduced below (mirrors SST575-Business-Rules-Wiki.md).

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The CL controller
retrieves the IBM i user profile and calls SGM580 (program type 'SCH', minimum access level
1, program name 'SST575') before preparing the work files and launching SST575. If the check
fails, the program ends silently with no message.

Source: SST575CL.CLP lines 27-31.

### BR-002: Access Level Minimum of 1 Required

The minimum access level required to use this module is 1, fixed in the controller program.
It cannot be changed without a source code change and recompile.

Source: SST575CL.CLP line 14 (DCL &MINLVL ... VALUE(1)).

### BR-003: The Message Uses a Hardcoded SMS Template (Number 33)

The module is locked to SMS template number 33 (hardcoded). At startup the template text is
loaded; the template must exist and be active (status 'A'), otherwise no message can be
composed or sent.

Business Impact:
- Missing template: "Template Message does not exist."
- Inactive template: "Template Message is not active, not allow to send."

Source: SST575.RPG lines 138-158 and 181-195.

### BR-004: The User Edits the "Location, Date and Time" Portion of the Message

The fixed template provides the frame of the message; the editable "Location, Date and
Time" text is shown on SCRN0. The user must enter text here; a blank text is rejected with
"Please enter message text."

Source: SST575.RPG lines 148-158, 170, 197-203.

### BR-005: The Full Message Is Assembled From Template Fragments and the Contact

The complete message shown in the preview is built as: (the entered Location, Date and Time
text) + (template characters 228-246) + " " + (contact fragment: contact name + phone +
trailing fragment). The preview refreshes whenever the contact changes, and again just
before the send pass.

Source: SST575.RPG lines 155-159, 221-238 (SKSCR0), 363-373.

### BR-006: The School Base Must Be Entered, Must Exist, and Must Be Authorised

The School Base number (3 digits) must not be zero, must exist in the School Master (TBLSTR),
and the signed-in user must be authorised for it (SGM527).

Business Impact:
- Zero: "Please enter a valid school code."
- Not in School Master: "School code does not exist."
- Not authorised: "You are not authorised to send sms for this store."

Source: SST575.RPG lines 266-303.

### BR-007: Cmd02 Opens the Authorised School Search

Cmd02 (Search School) opens the authorised-school search program (SGM526) with the signed-in
user's internal user number. If a school is returned, it is loaded as the School Base and
the School Master name is displayed; the screen then refreshes (running the full school
validation).

Source: SST575.RPG lines 251-264.

### BR-008: The SMS School Contact Is Resolved Automatically or by Search

For the School Base, the module reads the SMS school contact file (MKTSTE): if the school
has exactly one contact, the phone and name are filled automatically. If there are zero or
several, the school-contact search program (SST862) is opened and the user's choice is
loaded. The contact phone and the "Name Appeared in SMS" must both be present before the
teacher list loads:
- No phone: "Contact phone number not found.Pls check SMS school contact file."
- No name: "Store Name is blank, check School Contac# !"

Cmd03 (School Contact#), shown once a valid school is entered, opens the same search again.

Source: SST575.RPG lines 305-345 and GETPHN subroutine lines 569-585.

### BR-009: The Teacher List Shows Active Teachers at the Base

The subfile is loaded from the teacher master list (STCMSTL6, keyed by company number and
school base). A teacher is listed only if: (a) the join date is not after the system date,
and (b) the quit date is zero or not before the system date. The company number comes from
the global control file (GLCNTL).

Source: SST575.RPG lines 90-92, 484-497, 501-508.

### BR-010: Only Teachers With a Valid Handphone Are Selectable (and Pre-Selected)

For each listed teacher, the mobile number must not be blank, must start with '+' followed
by '+65' (the +65 prefix is stripped for the check), and must pass the shared
mobile-format program CHKMBL. Teachers that fail are shown but marked not-selectable (blank
Sel, row highlighted); teachers that pass are pre-marked 'X' and counted. CHKMBL internals:
Unable to determine from source code (not staged).

Source: SST575.RPG lines 516-546.

### BR-011: The SMS Balance Must Cover the Selectable Teachers

After the subfile is loaded, if the number of selectable (valid-handphone) teachers exceeds
the school's remaining SMS balance, "SMS bal qty is not sufficient for this school to send
message." is shown. If there are no selectable teachers at all, "There is no record selected
for SMS to be sent." is shown and the user stays on the school screen.

Source: SST575.RPG lines 99-101, 350-361.

### BR-012: The Subfile Must Contain Rows Before Accept Is Processed

On the selection screen, if the subfile has no rows at all, the module re-displays with
"There is no record in the browse list. Please check." and does not accept.

Source: SST575.RPG lines 393-402.

### BR-013: Sel Accepts Only X or Blank

In the Sel column the user may key 'X' (select) or leave it blank. Any other value is
cleared on the row, the row is updated, and "Pls use 'X' to select student." is shown on the
next pass. Note: the overlay help text mentions "I-View Class Details", but the staged
program has no 'I' (view) branch for this module; 'I' is treated as an invalid value.

Source: SST575.RPG lines 404-430 and DSPF line 155.

### BR-014: Cmd07 (Accept) Writes the Selected Teachers to the Work Files

Pressing Cmd07 (Accept) after a clean Sel validation scans all subfile rows. For each
'X'-marked row not already present in the session log (checked by teacher number against
WRKLBLL1), the module writes: (a) a send-log record with the teacher name, handphone, and
school (WRKLBL); and (b) a message record with the teacher number, the first message
segment, and the contact fragment (WRKFIL). If no 'X' rows remain, "There is no record
selected for SMS to be sent." is shown. On success the status is set to 'OK'.

Source: SST575.RPG lines 435-475.

### BR-015: The Controller Sends Via the Shared SMS Sender on Status OK

After SST575 returns, the controller continues only when the status is 'OK'. It then calls
the shared SMS sending program SST951 with the message source ('By Others'), message type
('From School'), the school number (returned by the program), source type ('A' = teacher),
and the two message segments. On exit, all overrides are removed and the four work members
are zeroed. The internal behaviour of SST951 is Unable to determine from source code (not
staged).

Source: SST575CL.CLP lines 43-54 and SST575.RPG lines 85-87, 380.

### BR-016: Cmd01 (Return) Exits Without Sending

Pressing Cmd01 (Return) on the text screen sets the status to 'NK' and ends the program;
pressing Cmd01 on the selection screens returns to the school screen. The controller sees a
status other than 'OK' and skips the SMS sending call entirely.

Source: SST575.RPG lines 174-179, 246-248, 389-391 and SST575CL.CLP line 46.

### BR-017: Leftover Work-File Records From a Previous Session Are Deleted

At startup the module positions at the first record of the session work files and deletes
any existing records in the WRKLBL (via its logical) and WRKFIL members, so each session
starts with an empty log even if the same member was reused.

Source: SST575.RPG lines 119-132.

---

## 9. User Stories

The full user stories are reproduced below (mirrors SST575-User-Stories.md).

### US-001 | Secure Access to the Teacher Urgent-Matters SMS

**As a** system operator, **I want to** the module to verify that only registered School
Users with at least access level 1 can open this screen, **so that** only authorised school
staff can initiate urgent-matters SMS to teachers.

Acceptance criteria:
- Given a user profile without a registered School User account, or with an access level
  below 1, then selecting the menu option ends the program silently (return to the menu).
- Given a registered School User with access level 1 or higher, then the controller prepares
  the per-session work-file members and the message text screen (SCRN0) opens.
- Given any user reaches the screen, then the screen shows the notice that all SMS sent will
  be logged and the user is responsible for the message contents.

Business Rules Covered: BR-001, BR-002.

### US-002 | Compose the Urgent Message Text From the Fixed Template

**As a** school administration user, **I want to** the message frame to be pre-filled from
the standard urgent-matters template, with an editable "Location, Date and Time" portion,
**so that** the urgent SMS follows the standard wording and I only type the specifics.

Acceptance criteria:
- Given the module opens, then the message frame is loaded from SMS template number 33
  (hardcoded) and the editable text field (SCRN0) is shown.
- Given template 33 does not exist, then "Template Message does not exist." is shown.
- Given template 33 exists but is not active (status other than 'A'), then "Template Message
  is not active, not allow to send." is shown.
- Given the text is left blank, then "Please enter message text." is shown.

Business Rules Covered: BR-003, BR-004.

### US-003 | Choose the School Base and the SMS School Contact

**As a** school administration user, **I want to** pick the school base to send from and
have the correct school contact phone and name used in the message, **so that** teachers
receive an SMS that identifies the right school and contact number.

Acceptance criteria:
- Given the School Base is zero, then "Please enter a valid school code." is shown.
- Given the school is not in the School Master, then "School code does not exist." is shown.
- Given the user is not authorised for the school, then "You are not authorised to send sms
  for this store." is shown.
- Given the school has exactly one registered SMS contact, then the phone and name are
  filled automatically.
- Given the school has no contact or several contacts, then the contact search screen
  (SST862) opens and the user's choice loads; Cmd03 re-opens the search.
- Given the contact phone is missing, then "Contact phone number not found.Pls check SMS
  school contact file." is shown.
- Given the name to appear in the SMS is blank, then "Store Name is blank, check School
  Contac# !" is shown.
- Given Cmd02 is pressed, then the authorised-school search (SGM526) opens and a returned
  school loads with its name displayed.

Business Rules Covered: BR-005, BR-006, BR-007, BR-008.

### US-004 | Review and Select the Teachers to Receive the SMS

**As a** school administration user, **I want to** see all currently active teachers at the
chosen school base with their handphone numbers, pre-selected where the number is valid,
**so that** I can adjust the recipient list before sending.

Acceptance criteria:
- Given a valid school and contact, then the subfile lists teachers whose join date is not
  after the system date and whose quit date is zero or not before the system date.
- Given a teacher's handphone is blank, starts with '+' but not '+65', or fails the format
  check, then that row is shown but not selectable (blank Sel, highlighted).
- Given a teacher's handphone passes the format check, then the row is pre-marked 'X'.
- Given the selectable count exceeds the SMS balance, then "SMS bal qty is not sufficient
  for this school to send message." is shown.
- Given there are no selectable teachers, then "There is no record selected for SMS to be
  sent." is shown.
- Given a value other than 'X' or blank is keyed in Sel, then the value is cleared and "Pls
  use 'X' to select student." is shown.

Business Rules Covered: BR-009, BR-010, BR-011, BR-012, BR-013.

### US-005 | Accept and Hand the Selected Teachers to the SMS Sending Chain

**As a** school administration user, **I want to** press Cmd07 to accept the selection and
have every selected teacher logged with the composed message, **so that** the SMS chain can
dispatch one SMS per selected teacher.

Acceptance criteria:
- Given Cmd07 with at least one 'X' row, then for each selected teacher the module writes a
  send-log record (name, handphone, school) and a message record (teacher number, message
  segments, contact fragment) to the session work files, skips teachers already logged, and
  returns status 'OK'.
- Given Cmd07 with no 'X' rows, then "There is no record selected for SMS to be sent." is
  shown and nothing is written.
- Given the status returned is 'OK', then the controller calls the shared SMS sender
  (SST951) with the message headers and the composed text; the internal behaviour of the
  sender is Unable to determine from source code (not staged).

Business Rules Covered: BR-014, BR-015.

### US-006 | Return Without Sending

**As a** school administration user, **I want to** leave the module at any time without
sending, **so that** a changed mind costs nothing and nothing is logged.

Acceptance criteria:
- Given Cmd01 on the text screen, then the status is set to 'NK', the program ends, and the
  controller skips the SMS sending call.
- Given Cmd01 on the school or selection screens, then the module returns to the school
  screen (or ends) without sending.
- Given the program ends without status 'OK', then no SMS is dispatched and the controller
  still removes the file overrides and zeroes the four work members.

Business Rules Covered: BR-016, BR-017.

---

## 9A. Embedded ERD (Business View)

The full ERD content is embedded below (mirrors SST575-ERD.md).

### 9A.1 Entity Overview

Ten database files are accessed by the SST575 module.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| SMS Template Master | MKTSMT | SCSRC (inferred) | Template number (33 used) | Supplies the fixed message frame (status must be 'A') |
| School Master | TBLSTR | CTLSRC/MMSRC | School number | Validates the School Base and supplies the school name |
| SMS School Contact | MKTSTE | SCSRC (inferred) | School number (sequential read) | Supplies the contact phone and the name shown in the SMS |
| Teacher Master List | STCMSTL6 | SCSRC (inferred) | Company number + school base | Source of the teacher subfile (active teachers, handphone) |
| Global Company Control | GLCNTL | SCSRC (inferred) | (single record) | Supplies the company number (first key of the teacher list) |
| System Options (SMS Balance) | OPTIONE | SCSRC (inferred) | Option number (0183) | Supplies the school SMS balance (field at position 103) |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| Session Send Log | WRKLBL / WRKLBLL1 | -- | Multi-member (member per run) | Per-recipient send-log records; dedupe key (teacher number) |
| Session Message File | WRKFIL | -- | Multi-member (member per run) | Per-recipient message records (teacher number + two text segments) |
| Session Audit File | WRKAUD | -- | Multi-member (member per run) | Prepared by the controller; not used by the staged screen program |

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
        string ContactPhone
        string ContactName
    }
    GLOBAL_COMPANY_CONTROL {
        numeric CompanyNumber PK
    }
    TEACHER_MASTER_LIST {
        numeric TeacherNumber PK
        numeric CompanyNumber FK
        numeric SchoolBase FK
        date JoinDate
        date QuitDate
        string TeacherName
        string Handphone
    }
    SYSTEM_OPTIONS {
        numeric OptionNumber PK
        numeric SmsBalanceAtField103
    }
    SESSION_SEND_LOG {
        numeric TeacherNumber
        string TeacherName
        string Handphone
        numeric SchoolNumber
    }
    SESSION_MESSAGE_FILE {
        numeric TeacherNumber
        string MessageSegment1
        string MessageSegment2
    }
    SMS_TEMPLATE_MASTER ||--|| SESSION_MESSAGE_FILE : "frame assembled into"
    SCHOOL_MASTER ||--o{ SMS_SCHOOL_CONTACT : "contacts registered for"
    SCHOOL_MASTER ||--o{ TEACHER_MASTER_LIST : "teachers located at"
    GLOBAL_COMPANY_CONTROL ||--o{ TEACHER_MASTER_LIST : "company scope for"
    TEACHER_MASTER_LIST ||--o| SESSION_SEND_LOG : "selected teacher logged in"
    TEACHER_MASTER_LIST ||--o| SESSION_MESSAGE_FILE : "message prepared for"
    SYSTEM_OPTIONS ||--o{ SESSION_SEND_LOG : "balance checked for"
```

> **Rendering note:** the TEACHER_MASTER_LIST to SESSION_* relationships are
> application-enforced lookups (positioned read by company + school, then write to the
> session work files), not database relationships.

### 9A.3 Entity Definitions

#### SMS Template Master (MKTSMT)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Template Number | (chain field) | Numeric | PK (inferred) | Hardcoded 33 in this module |
| Template Status | SMTSTS | Character 1 | -- | Must be 'A' (active), else no send |
| Template Text | SMTTXT | Character (long) | -- | Cut into fragments (chars 1-27, 28-227 editable, 228-246, contact fragment) |

Full record layout: Unable to determine from source code (not staged).

#### School Master (TBLSTR)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric 3,0 | PK | Validated as non-zero and present |
| School Name | STRNAM | Character 30 (inferred) | -- | Displayed next to the School Base field |

#### SMS School Contact (MKTSTE)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (position key) | Numeric 3,0 | K1 (inferred) | Sequential read from the school |
| Contact Phone | STEPHN | Character 20 | -- | "Contact phone number not found" when blank |
| Contact Name | STENAM | Character (inferred) | -- | Becomes the "Name Appeared in SMS" |

#### Teacher Master List (STCMSTL6)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Company Number | (key field) | Numeric | K1 | From GLCNTL |
| School Base | (key field) | Numeric 3,0 | K2 | The entered/validated school |
| Teacher Number | STCNUM | Numeric (inferred) | -- | Used as the dedupe key in the session log |
| Teacher Name | STFNAM + STLNAM + STONAM | Character | -- | First + last + other name |
| Join Date | STJDAT | Date (YMD 8) | -- | Must be on or before the system date |
| Quit Date | STQDAT | Date (YMD 8) | -- | Zero or on/after the system date = active |
| Handphone | STPAGR | Character 10 | -- | Validated: not blank, +65 prefix, CHKMBL format |

Full layout: Unable to determine from source code (not staged).

#### Global Company Control (GLCNTL)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Company Number | WCMP# (read target) | Numeric (inferred) | -- | First key of the STCMSTL6 position |

Full layout: Unable to determine from source code.

#### System Options / SMS Balance (OPTIONE)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Option Number | (chain field) | Numeric | PK (inferred) | 0183 record is chained |
| School SMS Balance | CTLQNV (position 103) | Numeric (width inferred) | -- | Selectable teacher count must not exceed it; missing record treated as 0 |

Full record layout: Unable to determine from source code (not staged).

#### System Control (MENUCTL)

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Row 1 header |
| Screen Title | CTLSCR | Character 78 | Footer line |

Source: 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf (staged copy).

#### Session Work Files (WRKLBL/WRKLBLL1, WRKFIL, WRKAUD)

| Business Entity | Physical File | Provable Fields | Notes |
|---|---|---|---|
| Session Send Log | WRKLBL (logical WRKLBLL1) | Teacher number (dedupe key), teacher name, handphone, school | One record per selected teacher |
| Session Message File | WRKFIL | Teacher number (key), first message segment, contact fragment | One record per selected teacher |
| Session Audit File | WRKAUD | (none written by the screen program) | Prepared by the controller only |

Work-file definitions not staged: Unable to determine from source code.

### 9A.4 Relationship Descriptions

All relationships are application-enforced only. No database-level foreign key constraints
exist.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | School Master | SMS School Contact | TBLSTR -> MKTSTE | One-to-many (app-level) | Confirmed | For the validated school the module reads all contact rows; exactly one auto-fills, otherwise SST862 searches. |
| R-002 | School Master | Teacher Master List | TBLSTR -> STCMSTL6 | One-to-many (app-level) | Confirmed | Teachers are positioned by company + school base; active-window filtering is in the program. |
| R-003 | Global Company Control | Teacher Master List | GLCNTL -> STCMSTL6 | One-to-many (app-level) | Confirmed | The company number from the single control record is the first key of the teacher list. |
| R-004 | SMS Template Master | Session Message File | MKTSMT -> WRKFIL | Application-level assembly | Confirmed | The template text is cut into fragments and reassembled per recipient message record. |
| R-005 | Teacher Master List | Session Send Log | STCMSTL6 -> WRKLBL | One-to-zero/one (app-level) | Confirmed | A selected teacher writes one send-log record; duplicate teacher numbers are skipped via the WRKLBLL1 chain. |
| R-006 | Teacher Master List | Session Message File | STCMSTL6 -> WRKFIL | One-to-zero/one (app-level) | Confirmed | A selected teacher writes one message record (two text segments). |
| R-007 | System Options | Session Send Log | OPTIONE -> WRKLBL | Application-level check | Confirmed | The balance (option 0183) must cover the selectable teacher count before the selection screen is accepted. |
| R-008 | System Control | (all screens) | MENUCTL -> (screen header) | n/a (screen header) | Confirmed | Header/footer read at startup. No writes. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Read-heavy, session-write module | Master files are read-only; the only writes are to the per-session WRKLBL/WRKFIL members. |
| Work files are transient | The controller creates members per session, overrides the files to them, and zeroes them at the end. |
| Dedupe on teacher number | Before writing, the module chains the WRKLBLL1 logical by teacher number to avoid duplicate records. |
| Template is a fixed number | Template 33 is hardcoded; the message frame cannot be varied from this screen. |
| Balance gate before listing | The selectable teacher count is checked against the SMS balance before the selection screen is accepted. |
| Company scoping | The teacher list is scoped by the company number in the global control record. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1, program 'SST575' | Program ends silently, no screen |
| V-002 | SCRN0 | SMS template 33 | Must exist in the template master | "Template Message does not exist." |
| V-003 | SCRN0 | SMS template 33 | Must have status 'A' (active) | "Template Message is not active, not allow to send." |
| V-004 | SCRN0 | Location, Date and Time text | Must not be blank | "Please enter message text." |
| V-005 | SCRN1 | School Base | Must not be zero | "Please enter a valid school code." |
| V-006 | SCRN1 | School Base | Must exist in the School Master | "School code does not exist." |
| V-007 | SCRN1 | School Base | User must be authorised (SGM527) | "You are not authorised to send sms for this store." |
| V-008 | SCRN1 | School contact phone | Must be present (auto or SST862) | "Contact phone number not found.Pls check SMS school contact file." |
| V-009 | SCRN1 | Name Appeared in SMS | Must be present | "Store Name is blank, check School Contac# !" |
| V-010 | SCRN1 | Selectable teachers vs balance | Count must be within the SMS balance and greater than 0 | "SMS bal qty is not sufficient..." or "There is no record selected for SMS to be sent." |
| V-011 | SCRN2 | Subfile rows | Must not be empty | "There is no record in the browse list. Please check." |
| V-012 | SCRN2 | Sel column | Only 'X' or blank allowed | Row cleared, "Pls use 'X' to select student." |
| V-013 | SCRN2 | Accept result | At least one 'X' row required | "There is no record selected for SMS to be sent." |

---

## 11. Business Objects

| Object | Business Meaning | Backing File |
|---|---|---|
| SMS Template | The fixed message frame (number 33) that seeds the urgent SMS | MKTSMT |
| School Base | The school the SMS is sent from; must be authorised for the user | TBLSTR |
| School Contact | The phone and name that appear in the SMS footer | MKTSTE |
| Teacher | An active teacher at the base with (optionally valid) handphone | STCMSTL6 |
| SMS Balance | The remaining sendable messages for the school | OPTIONE (0183, field 103) |
| Selected Recipient | A 'X'-marked teacher written to the session work files | WRKLBL / WRKFIL |

---

## 12. Database Analysis

### 12.1 MKTSMT -- SMS Template Master
Read-only; chained by template number 33. Status and text fragments used. Definition not
staged: Unable to determine from source code.

### 12.2 TBLSTR -- School Master
Read-only; chained by the entered school number. Validates existence, supplies name.

### 12.3 MKTSTE -- SMS School Contact
Read sequentially by school number. Exactly-one auto-fill; otherwise SST862.

### 12.4 STCMSTL6 -- Teacher Master List
Read positionally (SETLL/READE) by company + school base. Active-window and handphone
filtering in the program.

### 12.5 GLCNTL -- Global Company Control
Read-only; first record supplies the company number.

### 12.6 OPTIONE -- System Options / SMS Balance
Read-only; option 0183, field 103; missing record treated as 0.

### 12.7 WRKLBL / WRKLBLL1 / WRKFIL / WRKAUD -- Session Work Files
WRKLBL (write) and WRKLBLL1 (chain/delete/position) per recipient; WRKFIL (write) per
recipient message; WRKAUD prepared but unused by the screen program. Definitions not staged:
Unable to determine from source code.

### 12.8 MENUCTL -- System Control
Read-only; header/footer. Source: 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`
> Mermaid source in Section 9A.2.

---

## 13. Data Flow

1. SGM580 resolves the School User (profile, school user number, access level).
2. The controller creates the four work members and calls SST575 with the text variables.
3. SST575 reads GLCNTL (company), OPTIONE (balance), cleans the work files, chains MKTSMT
   (template 33), and sets the system date.
4. The user enters the Location, Date and Time text on SCRN0.
5. On SCRN1 the school is validated (TBLSTR, SGM527) and the contact resolved (MKTSTE /
   SST862); the preview is assembled (SKSCR0).
6. The teacher subfile is built from STCMSTL6 (active window + handphone check via CHKMBL).
7. On Accept, the selected teachers are written to WRKLBL and WRKFIL (deduped by teacher
   number) and status 'OK' is returned.
8. The controller calls SST951 with the message headers and two segments, then cleans up.

---

## 14. User Interface Analysis

### 14.1 SCRN0 -- Message Text Screen

| Field | Business Meaning | Notes |
|---|---|---|
| YTXT2H | "Location, Date and Time" editable text | Must not be blank |
| "Cmd 01 = Return" | Return key label | Overlay |

### 14.2 SCRN1 -- School Base / Contact / Preview

| Field | Business Meaning | Notes |
|---|---|---|
| YTRNUM | School Base (3 digits) | Validated (non-zero, exists, authorised) |
| YTRNAM | School name | Chained from TBLSTR |
| WTEPHN | Contact phone | Auto-filled or via SST862 |
| TSNAM | Name Appeared in SMS | Must be present |
| WMHTXT | Full message preview | Refreshes on contact/text change |
| "Cmd 02 = Search School" | Opens SGM526 | Row 22 area |
| "Cmd 03 = School Contact#" | Opens SST862 | Shown once a valid school is entered |

### 14.3 SCRN2/SCRN3 -- Teacher Subfile

| Field | Business Meaning | Notes |
|---|---|---|
| Sel | Selection mark | 'X' or blank only |
| Teacher number | STCNUM | |
| Teacher name | First + last + other name | |
| Handphone | STPAGR | Highlighted red when invalid |

Help: "Cmd 01 = Return", "Cmd 07 = Accept". Overlay notice: "Please be reminded that all
SMS sent will be logged. You are responsible for the message contents sent."

---

## 15. Reports

This module produces no printed reports. It writes session send-log and message records and
hands the send to SST951.

---

## 16. External Interfaces

### 16.1 Program Calls

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST575CL | School User auth gate (type 'SCH', MINLVL 1, program 'SST575') | Available (SCSRC) |
| MBRGET | SST575CL | Work member name | Available (_SUBPROGRAMS) |
| ADDMBR | SST575CL | Create work members | Available (_SUBPROGRAMS) |
| ADDLFMBR | SST575CL | Create logical work member | Available (_SUBPROGRAMS) |
| ZAPMBR | SST575CL | Zero work members | Available (_SUBPROGRAMS) |
| SST575 | SST575CL | Main screen program | This module |
| SST951 | SST575CL | Shared SMS sender (on status OK) | Not found |
| SGM526 | SST575 | Authorised school search (Cmd02) | Available (_SUBPROGRAMS) |
| SGM527 | SST575 | School access authority check | Available (_SUBPROGRAMS) |
| SST862 | SST575 | School contact search (auto-prompt / Cmd03) | Not found |
| CHKMBL | SST575 | Mobile number format check | Not found |
| DATE10 | SST575 | Current date with century | Available (CTLSRC) |
| DAT507 | SST575 | Date format conversion (DMY -> YMD) | Available (CTLSRC) |

### 16.2 Display Files

| Display File | Record Formats | Used By |
|---|---|---|
| SST575FM | SCRN0, SCRN1, SCRN2, SCRN3, SCRN4 | SST575 |

---

## 17. Error Handling

All error messages are stored in a compile-time array (ERR, 21 elements, 68 characters
each). The 12 messages used by this program:

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "You are not authorised to send sms for this store." | SGM527 rejects the entered school |
| ERR,2 | "Please enter a valid school code." | School Base is zero |
| ERR,3 | "School code does not exist." | School not found in the School Master |
| ERR,4 | "There is no record in the browse list. Please check." | Subfile has no rows on the selection screen |
| ERR,5 | "Template Message does not exist." | Template 33 missing |
| ERR,6 | "Template Message is not active, not allow to send." | Template 33 status not 'A' |
| ERR,7 | "Please enter message text." | Location, Date and Time text blank |
| ERR,8 | "SMS bal qty is not sufficient for this school to send message." | Selectable teacher count exceeds the balance |
| ERR,9 | "There is no record selected for SMS to be sent." | No selectable/select 'X' teacher |
| ERR,10 | "Contact phone number not found.Pls check SMS school contact file." | School contact phone missing |
| ERR,11 | "Pls use 'X' to select student." | Sel holds a value other than X or blank |
| ERR,12 | "Store Name is blank, check School Contac# !" | Name Appeared in SMS blank |

ERR,13 to ERR,21 are declared in the array (blank) and never assigned.

CLP-level: an unauthorised SGM580 result ends the program silently; an RPG error aborts the
program and the controller still runs its cleanup (DLTOVR + ZAPMBR x4).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SST575CL with program type 'SCH' and MINLVL=1, program name 'SST575' |
| Access level | Hardcoded as 1 in SST575CL; requires a source change to modify |
| Per-school authority | SGM527 checked for the entered School Base (error 1); the Cmd02 search is restricted to authorised schools (SGM526 with the internal user number) |
| Write authority | The screen program writes only to the per-session WRKLBL/WRKFIL work files |
| Data sensitivity | Handphone numbers and free-text messages are handled; no master data is modified |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Program Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu / calling job] --> CL[SST575CL]
    CL --> SGM580
    CL --> MBR[MBRGET]
    CL --> ADD[ADDMBR]
    CL --> ADDL[ADDLFMBR]
    CL --> RPG[SST575]
    CL --> ZAP[ZAPMBR]
    CL --> SST951
    RPG --> SGM526
    RPG --> SGM527
    RPG --> SST862
    RPG --> CHK[CHKMBL]
    RPG --> D10[DATE10]
    RPG --> D507[DAT507]
```

### Hierarchy Table

| Caller | Callee | Purpose |
|---|---|---|
| Menu/calling job | SST575CL | Launch the module |
| SST575CL | SGM580 | School User auth gate |
| SST575CL | MBRGET | Work member name |
| SST575CL | ADDMBR / ADDLFMBR | Create work members |
| SST575CL | SST575 | Run the screen |
| SST575CL | SST951 | Dispatch the SMS (on status OK) |
| SST575CL | ZAPMBR | Zero work members |
| SST575 | SGM526 | School search (Cmd02) |
| SST575 | SGM527 | School authority check |
| SST575 | SST862 | Contact search |
| SST575 | CHKMBL | Mobile format check |
| SST575 | DATE10 / DAT507 | Date handling |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SST575CL --> SST575
    SST575CL --> SGM580
    SST575CL --> MBRGET
    SST575CL --> ADDMBR
    SST575CL --> ADDLFMBR
    SST575CL --> ZAPMBR
    SST575CL --> SST951
    SST575 --> SST575FM
    SST575 --> MENUCTL
    SST575 --> GLCNTL
    SST575 --> MKTSMT
    SST575 --> MKTSTE
    SST575 --> TBLSTR
    SST575 --> OPTIONE
    SST575 --> STCMSTL6
    SST575 --> WRKLBL
    SST575 --> WRKLBLL1
    SST575 --> WRKFIL
    SST575 --> WRKAUD
    SST575 --> SGM526
    SST575 --> SGM527
    SST575 --> SST862
    SST575 --> CHKMBL
    SST575 --> DATE10
    SST575 --> DAT507
```

---

## 21. Logical Architecture

- **Presentation:** A five-format 5250 display file (SCRN0 text, SCRN1 setup, SCRN2/3
  subfile, SCRN4 overlay) driven by EXFMT with command-key routing.
- **Application:** One OPM RPG program (SST575) with a three-stage screen flow and two
  subroutines (GETPHN, SKSCR0).
- **Services:** Shared auth (SGM580), school search/authority (SGM526/SGM527), contact
  search (SST862), mobile check (CHKMBL), date utilities (DATE10/DAT507), and a shared SMS
  dispatcher (SST951).
- **Data:** Six read-only reference files and four per-session work files prepared by the
  controller.
- **Cross-cutting:** SGM580 authentication gate; per-school authority (SGM527); SMS balance
  gate.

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

The module is medium-sized (three-stage screen flow, ~600 lines of calculation, two
subroutines). The main subtleties are the three-stage flow with the balance gate before the
selection screen, the per-row handphone validation with the +65 prefix stripping, and the
two-pass Sel handling (validate, then write with dedupe).

### 23.2 Notable Patterns

- **Per-session work-file member pattern:** the controller creates and zeroes four members
  per run (MBRGET/ADDMBR/ADDLFMBR/OVRDBF/ZAPMBR).
- **Hardcoded template number:** template 33 is fixed; no selection.
- **Dedupe by teacher number:** the WRKLBLL1 chain prevents duplicate send-log/message
  records across repeated Accepts.
- **Best-effort balance read:** a missing OPTIONE 0183 record silently becomes balance 0
  (no dedicated "record does not exist" error in this variant).

### 23.3 Missing Documentation

- The internal logic of SST951 (dispatcher), SST862 (contact search), and CHKMBL (formats)
  is not documented from source (not staged).
- The layouts of STCMSTL6, MKTSMT, MKTSTE, TBLSTR, GLCNTL, OPTIONE, and the WRK* files are
  not staged.

### 23.4 Commented-out / Removed Code

- SST575CL contains a commented-out DCL line for a 160-character &MSGTXT variable (dated
  16/7/24) and a commented-out &*XT2H (230A) declaration; the active set passes the 256/203
  text variables.
- The overlay help text references Sel 'I' (View Class Details), but no 'I' branch is
  implemented in this program; 'I' is rejected as an invalid Sel value.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| MKTSMT | Read (chain 33) | Not staged | Template |
| TBLSTR | Read (chain) | Not staged | School master |
| MKTSTE | Read (sequential) | Not staged | School contacts |
| STCMSTL6 | Read (position) | Not staged | Teacher list |
| GLCNTL | Read (first record) | Not staged | Company number |
| OPTIONE | Read (chain 0183) | Not staged | SMS balance |
| MENUCTL | Read (chain key 1) | Available (CTLSRC) | Header/footer |
| WRKLBL | Write (log) | Not staged | Per-session send log |
| WRKLBLL1 | Read/chain/delete | Not staged | Logical over WRKLBL |
| WRKFIL | Write (messages) | Not staged | Per-session messages |
| WRKAUD | (prepared, unused) | Not staged | Controller work file |

### A.2 Programs

| Program | Availability | Role |
|---|---|---|
| SST575 | This module | Main screen |
| SST575CL | This module | Controller |
| SGM580 | Available (SCSRC) | Auth gate |
| SGM526 | Available (_SUBPROGRAMS) | School search |
| SGM527 | Available (_SUBPROGRAMS) | School authority |
| MBRGET | Available (_SUBPROGRAMS) | Work member name |
| ADDMBR | Available (_SUBPROGRAMS) | Add work member |
| ADDLFMBR | Available (_SUBPROGRAMS) | Add logical member |
| ZAPMBR | Available (_SUBPROGRAMS) | Zero work member |
| DATE10 | Available (CTLSRC) | Current date |
| DAT507 | Available (CTLSRC) | Date conversion |
| SST951 | Not found | SMS dispatcher |
| SST862 | Not found | Contact search |
| CHKMBL | Not found | Mobile format check |

### A.3 Display Files

| Display File | Availability |
|---|---|
| SST575FM | This module (staged) |

### A.4 Printer Files

None.

### A.5 Summary

- 11 database files (1 staged as CTLSRC, 10 not staged).
- 14 programs (2 this module, 9 available, 3 not found).
- 1 display file.
- 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Type | Staged Path |
|---|---|---|
| SST575CL.CLP | CL | 01_SOURCE_FILE\SST575CL_To_Tchr_On_Urgent_Matters_SchBase\SST575CL.CLP |
| SST575.RPG | RPG | 01_SOURCE_FILE\SST575CL_To_Tchr_On_Urgent_Matters_SchBase\SST575.RPG |
| SST575FM.DSPF | DSPF | 01_SOURCE_FILE\SST575CL_To_Tchr_On_Urgent_Matters_SchBase\SST575FM.DSPF |

Full text is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 |

---

## Appendix D: Program Call Matrix

### D.1 SST575CL (7 called programs)

| Call Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Auth gate | SCSRC |
| MBRGET | Work member name | _SUBPROGRAMS |
| ADDMBR | Create work members | _SUBPROGRAMS |
| ADDLFMBR | Create logical member | _SUBPROGRAMS |
| SST575 | Main screen | This module |
| SST951 | Dispatch SMS (on OK) | Not found |
| ZAPMBR | Zero work members | _SUBPROGRAMS |

### D.2 SST575 (6 active external calls)

| Call Target | Purpose | Where Staged |
|---|---|---|
| SGM526 | School search (Cmd02) | _SUBPROGRAMS |
| SGM527 | School authority | _SUBPROGRAMS |
| SST862 | Contact search | Not found |
| CHKMBL | Mobile check | Not found |
| DATE10 | Current date | CTLSRC |
| DAT507 | Date conversion | CTLSRC |
| 2.0 (S597) | December 2026 | Copied+adapted from S587 set (same program SST575 under two S Nos); S-No metadata updated |

### D.3 Summary Statistics

- Total distinct called programs: 13.
- Available: 10. Not found: 3 (SST951, SST862, CHKMBL).

---

*End of SST575 Complete Functional Specification (Business View v2.0)*
*Document standard: Business View v2 | December 2026*
