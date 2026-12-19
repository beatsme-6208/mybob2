# To Tchr On Urgent Matters -SchBase
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the To Tchr On
Urgent Matters -SchBase module (SST575) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lets an authorised school user compose an urgent-matters SMS (location, date and
time text based on a fixed message template), pick the school base and the SMS school
contact, review the list of teachers at that base who have a valid handphone, select the
teachers, and hand the selected recipients to the shared SMS sending chain.

**DDS screen references:** SCRN0 (message text entry), SCRN1 (school base / contact /
preview plus subfile header), SCRN2 (subfile control), SCRN3 (subfile row), SCRN4 (overlay:
error line, command keys, Sel help) -- confirmed from local read of
01_SOURCE_FILE\SST575CL_To_Tchr_On_Urgent_Matters_SchBase\SST575FM.DSPF.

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

The To Tchr On Urgent Matters -SchBase module (screen title "To Inform Teacher Urgent
Matters-SchBase") is a three-stage screen flow:

1. **Stage 1 (SCRN0):** the message text is pre-filled from a fixed SMS template
   (template number 33, hardcoded); the user edits/enters the "Location, Date and Time"
   portion.
2. **Stage 2 (SCRN1):** the user enters/validates the School Base, the SMS school contact
   (phone + the name that appears in the SMS), and sees the full preview of the message.
   The subfile of teachers at that base is loaded (teachers with a valid handphone are
   pre-selected).
3. **Stage 3 (SCRN2/SCRN3):** the user adjusts the Sel marks and presses Cmd07 (Accept);
   the selected teachers are written to the per-session work files and returned to the
   controller, which then calls the SMS sending program.

The screen carries the notice: "Please be reminded that all SMS sent will be logged. You
are responsible for the message contents sent."

| Property | Value |
|---|---|
| Module Name | To Tchr On Urgent Matters -SchBase |
| Primary Program | SST575 |
| Controller | SST575CL |
| Screen File | SST575FM (record formats SCRN0, SCRN1, SCRN2, SCRN3, SCRN4) |
| Primary Database Files | STCMSTL6 (teacher master list), MKTSMT (SMS template), MKTSTE (SMS school contact) |
| Related Files | MENUCTL, GLCNTL, OPTIONE, TBLSTR, WRKLBLL1/WRKLBL, WRKFIL, WRKAUD |
| Business Area | Music School Administration -- Teacher / SMS |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu. The exact menu option
number was not confirmed from source code. Access requires a registered School User account
with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers To Tchr On Urgent Matters -SchBase |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, program type 'SCH', minimum level 1, program name 'SST575') |
| 5 | The controller prepares four per-session work-file members and the message text entry screen (SCRN0) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SST575-User-Stories.md.

- **US-001:** Secure access to the teacher urgent-matters SMS
- **US-002:** Compose the urgent message text from the fixed template
- **US-003:** Choose the school base and the SMS school contact
- **US-004:** Review and select the teachers to receive the SMS
- **US-005:** Accept and hand the selected teachers to the SMS sending chain
- **US-006:** Return without sending

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module. The CL
controller retrieves the IBM i user profile and calls SGM580 (program type 'SCH', minimum
access level 1, program name 'SST575') before preparing the work files and launching
SST575. If the check fails, the program ends silently with no message.

Source: SST575CL.CLP lines 27-31 (RTVUSRPRF, CALL SGM580 PARM 'SCH' ... 'SST575', IF
&CANCOD *NE 'OK' GOTO ENDALL).

---

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum access level required to use this module is 1, fixed in the
controller program. It cannot be changed without a source code change and recompile.

Source: SST575CL.CLP line 14 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

---

### BR-003: The Message Uses a Hardcoded SMS Template (Number 33)

**Rule:** The module is locked to SMS template number 33 (hardcoded in the program header
and the code). At startup the template text is loaded; the template must exist and must be
active (status 'A'), otherwise no message can be composed or sent.

**Business Impact:**
- Missing template: "Template Message does not exist."
- Inactive template: "Template Message is not active, not allow to send."

Source: SST575.RPG lines 138-158 (Z-ADD 33 WMTNUM; CHAIN MKTSMT) and lines 181-195 (exists
and active checks, ERR,5 / ERR,6).

---

### BR-004: The User Edits the "Location, Date and Time" Portion of the Message

**Rule:** The fixed template provides the frame of the message; the first 27 characters of
the template plus characters 28-227 form the editable "Location, Date and Time" text shown
on the first screen (SCRN0). The user must enter text here; a blank text is rejected with
"Please enter message text."

Source: SST575.RPG lines 148-158 (MSG01 chars 1-27, MSG02 chars 28-227 of the template ->
YTXT2H), line 170 (EXFMT SCRN0), and lines 197-203 (YTXT2H IFEQ *BLANK -> ERR,7).

---

### BR-005: The Full Message Is Assembled From Template Fragments and the Contact

**Rule:** The complete message shown in the preview is built as: (the entered Location,
Date and Time text) + (template characters 228-246) + " " + (template fragment: contact
name + " " + "Contact phone:" style fragment + school contact phone + trailing fragment).
The preview refreshes whenever the contact changes, and again just before the send pass.
The exact wording of the fragments is held in the template record, not in this program.

Source: SST575.RPG lines 155-159 (template fragment split), lines 221-238 (SKSCR0 assembly),
and lines 363-373 (re-assembly before the send pass).

---

### BR-006: The School Base Must Be Entered, Must Exist, and Must Be Authorised

**Rule:** The School Base number (3 digits) must not be zero, must exist in the School
Master, and the signed-in user must be authorised for it (shared authority check). Any
failure is shown on the error line with the field highlighted.

**Business Impact:**
- Zero: "Please enter a valid school code."
- Not in School Master: "School code does not exist."
- Not authorised: "You are not authorised to send sms for this store."

Source: SST575.RPG lines 266-303 (YTRNUM IFEQ *ZERO -> ERR,2; CHAIN TBLSTR not found ->
ERR,3; CALL SGM527, OUTCD1 not 'Y' -> ERR,1).

---

### BR-007: Cmd02 Opens the Authorised School Search

**Rule:** Cmd02 (Search School) opens the authorised-school search program (SGM526) with the
signed-in user's internal user number. If a school is returned, it is loaded as the School
Base and the School Master name is displayed; the screen then refreshes (running the full
school validation).

Source: SST575.RPG lines 251-264 (KB -> ZTRNUM = *ZEROS; CALL SGM526 PARM INUSR#, ZTRNUM;
found -> YTRNUM; CHAIN TBLSTR -> YTRNAM; GOTO SCR01). The search screen layout is
documented from the staged SGM526 (available in _SUBPROGRAMS).

---

### BR-008: The SMS School Contact Is Resolved Automatically or by Search

**Rule:** For the School Base, the module reads the SMS school contact file: if the school
has exactly one contact, the phone and name are filled automatically. If there are zero or
several, the school-contact search program (SST862) is opened and the user's choice is
loaded. The contact phone and the "Name Appeared in SMS" must both be present before the
teacher list loads:

- No phone: "Contact phone number not found.Pls check SMS school contact file."
- No name: "Store Name is blank, check School Contac# !"

Cmd03 (School Contact#), shown once a valid school is entered, opens the same search again.

Source: SST575.RPG lines 305-345 (WFIRST/GETPHN; YPHCNT IFNE 1 -> CALL SST862; WTEPHN blank
-> ERR,10; TSNAM blank -> ERR,12; KC with indicator 62 -> CALL SST862) and GETPHN
subroutine lines 569-585 (count of contacts for the school; exactly one -> auto-fill).

---

### BR-009: The Teacher List Shows Active Teachers at the Base

**Rule:** The subfile is loaded from the teacher master list (keyed by company number and
school base). A teacher is listed only if: (a) the teacher's join date is not after the
system date, and (b) the teacher's quit date is zero or not before the system date. The
company number comes from the global control file.

Source: SST575.RPG lines 90-92 (READ GLCNTL -> WCMP#), lines 484-497 (KLIST WCMP# + YTRNUM;
SETLL/READE STCMSTL6), and lines 501-508 (STJDAT IFGT WSYSD skip; STQDAT IFNE 0 ANDLT
WSYSD skip).

---

### BR-010: Only Teachers With a Valid Handphone Are Selectable (and Pre-Selected)

**Rule:** For each listed teacher, the mobile number is checked: it must not be blank, must
start with '+' followed by '+65' (the +65 prefix is stripped for the check), and must pass
the shared mobile-format program CHKMBL. Teachers that fail are shown but marked
not-selectable (blank Sel, row highlighted); teachers that pass are pre-marked 'X' and
counted.

Source: SST575.RPG lines 516-546 (STPAGR blank -> indicator 61; FIRST# '+' and INI# '+65'
-> strip -> CHKMBL; ERRHP# 'Y' -> indicator 61; else SEL = 'X', WCNT +1). CHKMBL internals:
Unable to determine from source code (not staged).

---

### BR-011: The SMS Balance Must Cover the Selectable Teachers

**Rule:** After the subfile is loaded, if the number of selectable (valid-handphone)
teachers exceeds the school's remaining SMS balance, "SMS bal qty is not sufficient for
this school to send message." is shown. If there are no selectable teachers at all,
"There is no record selected for SMS to be sent." is shown and the user stays on the school
screen.

Source: SST575.RPG lines 350-361 (WCNT IFGT WBALN -> ERR,8; WCNT IFEQ 0 -> ERR,9) and lines
99-101 (balance from OPTIONE 0183 field 103; 0 if the record is missing).

---

### BR-012: The Subfile Must Contain Rows Before Accept Is Processed

**Rule:** On the selection screen, if the subfile has no rows at all ("no record in the
browse list") or no selectable rows, the module re-displays with the corresponding error
and does not accept.

Source: SST575.RPG lines 393-402 (*IN51 -> ERR,4; WCNT IFEQ 0 -> ERR,9).

---

### BR-013: Sel Accepts Only X or Blank

**Rule:** In the Sel column the user may key 'X' (select this teacher) or leave it blank.
Any other value is cleared on the row, the row is updated, and "Pls use 'X' to select
student." is shown on the next pass. Note: the overlay help text mentions "I-View Class
Details", but the staged program has no 'I' (view) branch for this module; 'I' is treated
as an invalid value.

Source: SST575.RPG lines 404-430 (first Sel validation pass: SEL 'X' -> count; SEL not 'X'
and not blank -> ERR,11, clear, UPDAT SCRN3) and DSPF line 155 (SCRN4 help label).

---

### BR-014: Cmd07 (Accept) Writes the Selected Teachers to the Work Files

**Rule:** Pressing Cmd07 (Accept) after a clean Sel validation scans all subfile rows. For
each 'X'-marked row not already present in the session log (checked by teacher number
against the work-file logical), the module writes: (a) a send-log record with the teacher
name, handphone, and school; and (b) a message record with the teacher number, the first
message segment, and the contact fragment. If no 'X' rows remain, "There is no record
selected for SMS to be sent." is shown. On success the message header is returned and the
status is set to 'OK'.

Source: SST575.RPG lines 435-475 (second loop: SEL 'X' -> WSNUMB CHAIN WRKLBLL1; not found
-> WRITER WRKLBL + WRITER WRKFIL + ZCNT; ZCNT IFEQ 0 -> ERR,9; CANCOD = 'OK').

---

### BR-015: The Controller Sends Via the Shared SMS Sender on Status OK

**Rule:** After SST575 returns, the controller continues only when the status is 'OK'. It
then calls the shared SMS sending program SST951 with the message source ('By Others'),
message type ('From School'), the school number (returned by the program), source type
('A' = teacher), and the two message segments. On exit, all overrides are removed and the
four work members are zeroed. The internal behaviour of SST951 is Unable to determine from
source code (not staged).

Source: SST575CL.CLP lines 43-54 (CALL SST575 ...; IF &CANCOD *NE 'OK' GOTO END; CALL
SST951 PARM ...; END: DLTOVR *ALL, ZAPMBR x4) and SST575.RPG lines 85-87, 380 (message
headers and OUTSTR).

---

### BR-016: Cmd01 (Return) Exits Without Sending

**Rule:** Pressing Cmd01 (Return) on the text screen sets the status to 'NK' and ends the
program; pressing Cmd01 on the selection screens returns to the school screen. The
controller sees a status other than 'OK' and skips the SMS sending call entirely.

Source: SST575.RPG lines 174-179 (KA on SCR00 -> CANCOD 'NK', GOTO END), lines 246-248 and
389-391 (KA -> GOTO SCR01), and SST575CL.CLP line 46.

---

### BR-017: Leftover Work-File Records From a Previous Session Are Deleted

**Rule:** At startup the module positions at the first record of the session work files and
deletes any existing records in the WRKLBL (via its logical) and WRKFIL members, so each
session starts with an empty log even if the same member was reused.

Source: SST575.RPG lines 119-132 (SETLL *LOVAL + READ + DELETE loops on WRKLBLL1 and
WRKFIL).

---

## 5. Process Flow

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

Narrative:

1. The user selects the module. SST575CL performs the SGM580 School User check (type 'SCH',
   minimum level 1). On failure the program ends silently.
2. The controller prepares the four per-session work-file members. SST575 clears any
   leftover work-file records, loads the fixed template 33, and opens the text screen.
3. The user enters the Location, Date and Time text (Cmd01 returns without sending).
4. On the school screen the user picks the School Base (directly or via Cmd02/SGM526), the
   contact is resolved (auto or via SST862/Cmd03), and the teacher subfile is loaded.
5. The user adjusts the 'X' marks on the selection screen and presses Cmd07; the selected
   teachers are written to the work files and the status 'OK' is returned.
6. The controller calls SST951 to dispatch the SMS and then cleans up the work members.

---

## 6. Validation Rules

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

## 7. Data Entities

### Teacher Master List (STCMSTL6)

**Purpose:** The primary read source for the teacher subfile; keyed by company number and
school base. Fields provable from this module's source: join date (STJDAT), quit date
(STQDAT), first name (STFNAM), last name (STLNAM), other name (STONAM), mobile number
(STPAGR), teacher number (STCNUM). Full layout: Unable to determine from source code (file
source not staged).

### SMS Template Master (MKTSMT)

**Purpose:** Register of SMS message templates. Read-only. This module uses only template
number 33: status (SMTSTS -- must be 'A') and the template text (SMTTXT, from which the
fragments are cut). Full layout: Unable to determine from source code.

### SMS School Contact (MKTSTE)

**Purpose:** Register of school SMS contacts; read by school number. Fields provable from
this module's source: contact phone (STEPHN), contact name (STENAM). (In the student
variants of this family a contact-type field is also filtered; in this program all contact
rows for the school are counted.) Full layout: Unable to determine from source code.

### School Master (TBLSTR)

**Purpose:** Register of schools/stores. Read-only. Validates the School Base (STRNUM),
displays the school name (STRNAM).

### Global Control (GLCNTL)

**Purpose:** Supplies the company number used as the first key of the teacher master list
list. Read-only, single control record.

### System Options (OPTIONE)

**Purpose:** Carries the school SMS balance (field at position 103 of option 0183).
Read-only. If the record is missing the balance is treated as 0 (no send possible).

### Global Company Control and User Control (MENUCTL / MENUPRF)

MENUCTL provides the screen header/footer. The internal user number for the authority
checks comes from the SGM580 controller parameters (the controller resolves the school user
number and passes it in).

### Work Files (WRKLBL/WRKLBLL1, WRKFIL, WRKAUD)

Multi-member session files prepared by the controller. WRKLBL holds the per-recipient
send-log records; WRKFIL holds the per-recipient message records; WRKAUD is prepared but
not used by the staged screen program. Definitions: Unable to determine from source code.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (type 'SCH', MINLVL=1, program 'SST575'), called by SST575CL | Available (SCSRC) |
| SST575 | Main screen program | This module |
| SST951 | Shared SMS sending program (controller, after status OK) | Not found |
| SGM526 | Authorised school search popup (Cmd02) | Available (staged in _SUBPROGRAMS per README) |
| SGM527 | School access authority check | Available (staged in _SUBPROGRAMS per README) |
| SST862 | SMS school contact search (auto-prompt and Cmd03) | Not found |
| CHKMBL | Mobile number format check | Not found |
| MBRGET | Obtain work-file member name (controller) | Available (staged in _SUBPROGRAMS per README) |
| ADDMBR | Add member to work file (controller) | Available (staged in _SUBPROGRAMS per README) |
| ADDLFMBR | Add member to logical work file (controller) | Available (staged in _SUBPROGRAMS per README) |
| ZAPMBR | Zero a work-file member (controller cleanup) | Available (staged in _SUBPROGRAMS per README) |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY to YMD) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCMSTL6 | Read (positioned by company + school) | Teacher subfile source; definition not staged |
| MKTSMT | Read (chain by template number 33) | Template text and status; definition not staged |
| MKTSTE | Read (sequential from school) | School contact resolution; definition not staged |
| TBLSTR | Read (chain by school) | School validation and name |
| GLCNTL | Read (sequential first record) | Company number |
| OPTIONE | Read (chain by option 0183) | SMS balance; definition not staged |
| MENUCTL | Read (chain key 1) | Screen header/footer |
| WRKLBLL1 | Read/position/delete + chain (dedupe) | Session log logical; definition not staged |
| WRKLBL | Write (send-log records) | Session log; definition not staged |
| WRKFIL | Write (message records) | Session message file; definition not staged |
| WRKAUD | (prepared by controller, unused in screen program) | Definition not staged |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SST575CL with program type 'SCH' and MINLVL=1, program name 'SST575' |
| Access level | Hardcoded as 1 in SST575CL; requires a source change to modify |
| Per-school authority | SGM527 checked for the entered School Base (error 1); the Cmd02 search is restricted to schools the user is authorised for (SGM526 with the internal user number) |
| Internal user number | Resolved by SGM580 in the controller and passed into the screen program |
| Write authority | The screen program writes only to the per-session WRKLBL/WRKFIL work files |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 10. Error Messages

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

> **Note:** ERR,13 to ERR,21 are declared in the array (blank) and never assigned.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| SMS sender not staged | SST951 (the actual dispatcher), SST862 (contact search), and CHKMBL are not in staging. What the SMS finally contains beyond the two segments, how delivery is confirmed, and how the balance is decremented cannot be documented. | BR-015, BR-008, BR-010 |
| Template locked to number 33 | The template number is hardcoded; changing the message wording requires a change to template 33 itself (or a source change). | BR-003 |
| Work-file definitions not staged | WRKLBL/WRKLBLL1/WRKFIL/WRKAUD layouts are absent; WRKAUD is prepared by the controller but never used by the screen program. | BR-014, BR-017 |
| Stale help text for Sel | The overlay says "Sel: I-View Class Details X-Sel Rec" but this program implements no 'I' view; 'I' is rejected as an invalid value. | BR-013 |
| Balance treated as 0 when the option record is missing | Unlike some siblings, a missing balance record silently becomes 0 (no dedicated "record does not exist" error here). | BR-011 |
| Minimum access level hardcoded | MINLVL=1 is a fixed value in the controller. | BR-002 |

---

## 12. Considerations for Modernisation

1. **Make the template selectable** (or configurable per school) instead of hardcoding
   number 33.
2. **Recover or rebuild the SMS chain** (SST951, SST862, CHKMBL) and the work-file
   definitions before migration.
3. **Align the Sel help text with the implemented behaviour** (remove the 'I' hint or
   implement the view).
4. **Decide the policy for a missing SMS balance record** (silent 0 vs explicit error).
5. **Replace shared date utilities** (DATE10, DAT507) with native date handling.
6. **Consolidate the work-file set** (WRKAUD is prepared but unused in this variant).

---

*End of SST575 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SST575CL_To_Tchr_On_Urgent_Matters_SchBase\SST575FM.DSPF*
*Business rules traced to local staged source: SST575.RPG, SST575CL.CLP, SST575FM.DSPF*
*Document standard: Business View v2 | December 2026*

*Provenance: S597 -- copied+adapted from S587 set (same program SST575 under two S Nos); S-No metadata updated*
