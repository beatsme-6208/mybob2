# SST741 -- Individual Student Cert Printing

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S669 |
| Menu name | Individual Student Cert Printing |
| Internal screen title | Interactive Student Certificate Printing |
| Entry program (CLP) | SST741CL |
| Interactive program | SST741 |
| Display file | SST741FM |
| Batch report program | None -- no job is submitted by this module |
| Print programs called | SST709 (certificate types A and G), SST848CL (certificate type F); both Not found |
| Source staged folder | 01_SOURCE_FILE\SST741CL_Individual_Student_Cert_Printing |
| Document date | 2026-12-20 |
| Document standard | v2 Business View (Business Rules embedded in section 8, User Stories in section 9, ERD in section 9A) |

## Diagram Files

| Figure | File | Status | Mermaid source location in this document |
|---|---|---|---|
| fig1 process flow | diagrams/fig1_process_flow.jpg | not rendered in this markdown build | section 5.2 |
| fig2 component dependency | diagrams/fig2_component_graph.jpg | not rendered in this markdown build | section 20 |
| fig3 call hierarchy | diagrams/fig3_call_hierarchy.jpg | not rendered in this markdown build | section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | not rendered in this markdown build | section 2.2 of the embedded ERD document (section 9A) |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (full standalone Business Rules Wiki embedded)
9. User Stories (full standalone User Stories embedded)
9A. Embedded ERD (Business View) (full standalone ERD embedded)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

---

## 1. Executive Summary

Individual Student Cert Printing is the interactive function a school
administrator uses to raise a certificate printing request for one student who
has finished one class. The administrator types a student number, asks the
system to find that student's most recent class, chooses the certificate type
(A, G or F), the completion year and month and the course unit code, and then
presses one of two accept keys -- one to print the certificate in the student's
preferred name, one to print it in the student's NRIC name.

On acceptance the module writes a certificate request -- one header record and
one detail line -- and then calls, inside the same interactive job, the
certificate print program that belongs to the certificate type: SST709 for types
A and G, SST848CL for type F. Nothing is queued and no batch job is submitted;
this module is a data-entry and validation gate with a synchronous hand-over.

The module is strict. It refuses certificates for classes that have not
finished, for a printing month that is not the student's own completion month,
for course units that belong to a different certificate type, and for any
class/course-unit combination that does not match the class master. It also
determines the teacher to be shown on the certificate by finding the class
subject schedule that covered the printing month, with a fallback to the class's
last scheduled subject.

### 1.1 Source Files Analyzed

| File | Type | Lines | Role |
|---|---|---|---|
| SST741CL.CLP | CL program | 31 | Security gate and start-up; passes the school user number to the RPG |
| SST741.RPG | OPM RPG program | 539 | All screen handling, validation, certificate request creation, print hand-over |
| SST741FM.DSPF | Display file | 74 | One screen (SCRN1) with function keys Cmd 01, Cmd 02, Cmd 06, Cmd 07 |

No printer file, physical file or logical file DDS is staged with this module;
the record layouts of the two certificate files are known only from what the
program writes.

### 1.2 Scope

In scope:

- what the screen asks for and in which order it rejects bad input;
- every read, write and call the module performs;
- how the teacher number, the certificate number and the name print option are
  derived;
- what is written to the certificate header and detail files;
- the hand-over to the certificate print programs.

Out of scope (source Not found or owned by other modules):

- the certificate layout and spooling performed by SST709 and SST848CL;
- the class search internals beyond the parameter interface actually used;
- maintenance of the certificate type table, course units, classes and student
  class records;
- any later update, reprint or cancellation of a certificate request.

---

## 2. Program Overview

### 2.1 SST741CL.CLP (CL controller, 31 lines)

The controller is a standard school-module wrapper:

1. Declares working variables, including the user profile name, the required
   minimum user level (hard-coded 1), the program name constant 'SST741', the
   returned user number, the returned user level, a two-character cancel code,
   a store number and a special level.
2. `RTVUSRPRF RTNUSRPRF(&ASUSR)` -- gets the signed-in user profile.
3. `CALL PGM(SGM580)` with parameters: user group 'SCH', the user profile, the
   minimum level 1, the returned school user number, the returned user level,
   the program name 'SST741', the cancel code, the store number, the special
   level. SGM580 is the shared school authorisation checker.
4. `IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))` -- any non-OK result ends
   the controller without starting the business program.
5. `CALL PGM(SST741) PARM(&INNBR)` -- the business program receives the internal
   school user number only.

Auth pattern: **SGM580** with `USRGRP='SCH'` and `MINLVL=1`. The program name
passed is **its own name, SST741** -- there is no PRGNM quirk of the kind found
in SGM664CL, and the module does not use the GETUSR / USRGROUP=EDU variation
used by the IU family.

No job is submitted (`SBMJOB` does not appear), no message queue is polled
(`MSGJOBQ` does not appear) and no spooled file is opened.

### 2.2 SST741.RPG (interactive program, 539 lines)

Structure:

| Area | Lines | Content |
|---|---|---|
| H-spec header | 1-31 | Program name and modification history (22 Apr 2005 through 02 Nov 2010 and the 090919 marks) |
| F-specs | 32-46 | Display file SST741FM; MENUCTL; TBLSTR; SSTMSX; SSTCPH (add); SSTCPD (add); SSTMTM; SGMCLS; SGMCLJ; SGMCLJL1 renamed LASTSC; SGMCCU (re-enabled at line 44); SGMCCUL1 renamed LOGL1 |
| E-spec | 51 | Message table ERR: 1 entry per message, 20 messages, 60 characters each |
| SDS / DS | 53-63 | System data structure (QPROG, QPARMS, QJOBN, QUSER -- declared and never used); date overlay TEMDAT with sub-parts TEMMM (1-6) and TEMDD (7-8) |
| Entry plist | 66-67 | One parameter: the school user number (5,0) |
| Start-up | 69-94 | Read menu control record; DATE10; TIME; DAT507 to get today as YYYYMMDD; default hint text; key list for the student class |
| Main loop START | 96-366 | EXFMT, function key tests, validation chain, print hand-over, field reset |
| END | 368-370 | Set on LR and return |
| Subroutine GETTYP | 374-391 | Read the certificate type description from table SGUCTY through TBLF04 |
| Subroutine GETDSC | 395-414 | Read the course unit by short name and confirm its certificate type |
| Subroutine WRTREC | 418-508 | Write the certificate header and detail records, including the teacher lookup |
| Subroutine CONDTE | 512-515 | Convert subject start and end dates from YYYYMMDD to YYYYMM |
| Message table body | 518-539 | The 18 message texts |

Main-loop control is the usual OPM pattern: `EXFMT SCRN1` at the top of a
`START` tag, a `MOVEA` clearing cursor-positioning indicators 21-26, the message field cleared,
then one block per function key and finally the accept-time validation chain,
each failure ending in `GOTO START`.

### 2.3 SST741FM.DSPF (display file, 74 lines)

- One record format, `SCRN1`; `DSPSIZ(24 80 *DS3)`, `CHGINPDFT(CS)`, and the
  `PRINT` keyword on the file.
- Function keys compiled into the record: CF01, CF02, CF06, CF07.
- Titles: 'SST741' at row 1, the centred system name (menu control record) at
  row 1, 'Interactive Student Certificate Printing' at row 2 and the 78-character
  screen name (menu control record) at row 21.
- Clock: date at row 1 and time at row 2, both underlined in yellow.
- Error line: 60 characters at row 20, highlighted red.
- Key legend: 'Cmd 01 = Return' and 'Cmd 02 = Srch Student Class' at row 22 / 23
  column 2; 'Cmd 06 = Accept Print in Prefered Name' in pink at row 23 column 36
  (spelling as in source); 'Cmd 07 = Accept Print in NRIC Name' in red at row 22
  column 36.
- Input fields, each with a cursor-positioning indicator used to place the cursor on the field in error:
  certificate type (1 character, indicator 21), printing year/month (6 numeric
  with zero-suppression edit, indicator 22), course unit code (8 alphabetic,
  indicator 25), student number (8 numeric, indicator 23), class number (8
  numeric, indicator 24).
- Output fields: certificate type description in pink, student name, class
  course unit short code in blue, course unit number, student start date in
  day/month/year edit words.
- Note: the class number is an input field, so a value can be typed, but the
  student class start date is output only -- the class search is therefore
  unavoidable in practice.

---

## 3. Functional Specification

### 3.1 Purpose

To register a certificate printing request for a single student's completed
class, to validate that request against the class, course unit, student class
and certificate type data held by the school, and to start certificate printing
immediately in the same job.

### 3.2 Entry screen

The screen presents five questions to the administrator -- certificate type,
printing year/month, course unit code, student number, class number -- and shows
six answers that only the system can fill in: the certificate type description,
the student name, the class's course unit, the course unit number, the student
class start date and any error message.

On entry, the certificate type hint "'A','G' or 'F'" is already displayed in the
description position, and today's date and time are shown.

### 3.3 User commands

| Key | Business name | Behaviour |
|---|---|---|
| Cmd 01 | Return | Ends the program immediately (set on LR, return) |
| Cmd 02 | Srch Student Class | Requires a student number; calls SST604 in "individual" mode with flag 'I' to obtain the student's most recent class number and class start date; then reads the student name, validates the class, takes the class's course unit short code as the course unit code, converts the class start date to day/month/year and redisplays |
| Cmd 06 | Accept Print in Prefered Name | Runs the full validation chain, then writes the certificate request and marks it for preferred-name printing |
| Cmd 07 | Accept Print in NRIC Name | Same, marked for NRIC-name printing |
| Enter / any other key | Validate only | Runs the full validation chain; if everything passes, redisplays with no write |

### 3.4 What the module does with the entry

1. Validates certificate type, printing month, course unit, student, class,
   student class record, completion status and completion month -- see section
   10 for the full list.
2. If neither accept key was pressed, stops there and redisplays.
3. Otherwise, on the first accepted entry of the session, creates a certificate
   header: number = highest existing number plus one, printing year/month,
   certificate type, status 'A', request date, completion date from the student
   class record, request time and requesting school user number.
4. Creates one certificate detail line: store, class, student, course unit
   number, course unit short code, teacher number, class record count and the
   name print option 'P' (Cmd 06) or 'X' (Cmd 07).
5. Calls SST709 (types A, G) or SST848CL (type F) with the certificate number.
6. Clears all entry and derived fields and returns to the top of the screen.

### 3.5 Cancel behaviour

There is no separate cancel path inside the program: Cmd 01 leaves immediately
from any point of the screen loop, discarding whatever is on the screen. The only
other exit is the authorisation failure in the controller, which prevents the
screen from ever being shown. Because records are only written after all
validation, an early exit can never leave a partial certificate request -- the
header write and the detail write are adjacent in one subroutine with no
intervailing I/O, although a failure between them would leave an orphan header
(see observation O9).

---

## 4. Logical Application Structure

### 4.1 CL controller SST741CL (step sequence)

| Step | Statement | Purpose |
|---|---|---|
| 1 | DCL variables | Minimum level 1, program name 'SST741', zero defaults |
| 2 | RTVUSRPRF | Signed-in profile name |
| 3 | CALL SGM580 ('SCH', user, 1, user number, user level, 'SST741', cancel code, store, special level) | School authorisation and user-number lookup |
| 4 | IF cancel code NE 'OK' GOTO END | Access gate |
| 5 | CALL SST741 PARM(&INNBR) | Start the interactive program |
| 6 | ENDPGM | End |

### 4.2 Interactive program SST741 (structure)

| Block | Lines | Behaviour |
|---|---|---|
| Initialisation | 69-94 | Open, chain record 1 of and close MENUCTL (screen titles and required level); CALL DATE10 for today; TIME; CALL DAT507 to convert today to YYYYMMDD; load the type hint text; define the student class key list |
| START loop head | 96-99 | Tag, EXFMT SCRN1, MOVEA '000000' clears cursor-positioning indicators 21-26, clear the message field |
| Cmd 01 block | 101-104 | GOTO END |
| Cmd 02 block | 108-157 | Student number test; clear class and start date; CALL SST604 (student number, class number, start date, flag 'I'); if a class came back: student name, class existence, class course unit short code, start date conversion, GOTO START |
| Type validation | 161-193 | Not blank; one of A, G, F; description through GETTYP / TBLF04 |
| Dead type browse | 176-187 | TBLF03 "?" browse, unreachable because of the A/G/F test |
| Month validation | 197-249 | Not zero; build YYYYMM01; DAT507 YMD to DMY; SGM525 date-validity; DAT506 year range; DAT506 repeated |
| Course unit validation | 251-263 | Not blank; CHAIN LOGL1 (course unit by short name); EXSR GETDSC |
| Student validation | 265-282 | Student must exist; class without student is rejected |
| Start date validation | 284-289 | Must be non-zero, i.e. the search must have run |
| Student class validation | 291-332 | Convert the class start date; CHAIN SSTMTM on the three-part key; completion date must be non-zero; class master must exist; class course unit must equal the entered course unit; printing month must equal the completion month; start date re-derived for the detail write |
| Accept gate | 334-336 | If neither Cmd 06 nor Cmd 07, GOTO START (no write) |
| Write | 338 | EXSR WRTREC |
| Print hand-over | 340-350 | Type A or G: CALL SST709 with the certificate number; type F: CALL SST848CL |
| Reset | 352-366 | Clear the first-request flag, type, description, course unit code, short name, class course unit, student name, month, student number, class number, start date, course unit number and count; GOTO START |
| END | 368-370 | SETON LR, RETRN |
| GETTYP | 374-391 | Table lookup of the certificate type description |
| GETDSC | 395-414 | Course unit certificate type match; capture the course unit number; two failure messages |
| WRTREC | 418-508 | Header number generation and header write; detail loop over the class subject schedule to find the teacher; detail write; return the certificate number |
| CONDTE | 512-515 | Divide subject dates by 100 to compare at month level |

---

## 5. Process Flow

### 5.1 Main processing flow narrative

1. The controller checks that the signed-in user may use function SST741 in the
   school user group at level 1 or better. On any other result the module ends.
2. The RPG reads the menu control record for its titles, gets today's date with
   century, the clock time, and prepares the certificate type hint text.
3. The screen is displayed and waits.
4. Cmd 01 ends the program.
5. Cmd 02 requires a student number, then asks the student class enquiry
   program for that student's most recent class. If a class is returned, the
   screen is completed from the class master and course unit master and shown
   again; if no class is returned the program does not report it and falls
   through into the accept-time checks.
6. On any other key the accept-time validation chain runs in a fixed order:
   certificate type present, type is A, G or F, type exists in the certificate
   type table, printing month present, printing month is a real month, printing
   month within the configured year range, course unit present, course unit
   exists by short code, course unit belongs to the certificate type, student
   exists if given, class not given without student, class start date present,
   student class record found, class completed, class course unit equals the
   entered course unit, printing month equals the completion month.
7. A failure shows one message, places the cursor back on the offending field and redisplays.
8. If everything passes and neither accept key was pressed, the screen simply
   redisplays.
9. With an accept key, the certificate header is created if this is the first
   accepted entry of the session, the detail line is created with the teacher
   taken from the subject schedule covering the printing month, and the request
   is written.
10. The print program for the certificate type is called with the certificate
    number, in the same job.
11. All fields are cleared and the screen redisplays for the next student.

### 5.2 Process flow diagram

```mermaid
flowchart TD
    A[Menu option selected] --> B{School authorisation OK}
    B -->|No| Z[End module]
    B -->|Yes| C[Read menu control record and today date]
    C --> D[Display certificate entry screen]
    D --> E{Key pressed}
    E -->|Cmd 01| Z
    E -->|Cmd 02| F{Student number entered}
    F -->|No| D2[Message 02 and cursor placed] --> D
    F -->|Yes| G[Call SST604 for most recent class]
    G --> H{Class found}
    H -->|No| I[Fall through to accept checks - no message]
    H -->|Yes| J[Fill student name, class course unit, start date]
    J --> D
    E -->|Enter or other key| K[Run validation chain]
    I --> K
    K --> L{Any check failed}
    L -->|Yes| M[Show message, place cursor] --> D
    L -->|No| N{Accept key pressed}
    N -->|No| D
    N -->|Yes| O[Write certificate header]
    O --> P[Find teacher and write certificate detail]
    P --> Q{Certificate type}
    Q -->|A or G| R[Call SST709]
    Q -->|F| S[Call SST848CL]
    R --> T[Clear all entry fields]
    S --> T
    T --> D
```

---

## 6. Decision Logic

| Condition tested | True path | False path |
|---|---|---|
| Cancel code from the security program is not 'OK' | Controller ends | Business program runs |
| Cmd 01 pressed | Program ends | Continue |
| Cmd 02 pressed and student number is zero | Message 02, cursor placed on student number, redisplay | Call the class search |
| Class number returned by the search is not zero | Fill the screen from the class and course unit masters | Skip the fill, fall through to the accept checks |
| Class from the search is not on the class master | Message 07, cursor placed on student number and class number | Continue with the course unit fill |
| Certificate type blank | Message 08, cursor placed on type | Continue |
| Type is not A, not G and not F | Message 17, cursor placed on type | Continue |
| Type not found in table SGUCTY | Clear description, then message 08, cursor placed on type | Show the description |
| Printing month zero | Message 11, cursor placed on month | Build and validate the month |
| Built date is not a real date | Message 04, cursor placed on month | Continue |
| Year outside the configured range | Utility message, cursor placed on month | Continue |
| Course unit blank | Message 09, cursor placed on course unit | Look it up by short code |
| Course unit not found by short code | Message 01, cursor placed on course unit | Continue |
| Course unit certificate type differs from the entered type | Message 10, cursor placed on course unit | Capture the course unit number |
| Student number present but not on the student master | Message 06, cursor placed on student number | Show the student name |
| Student number zero and class number not zero | Message 03, cursor placed on student number and class number | Continue |
| Class start date zero | Message 15, cursor placed on type, month, student and class | Continue |
| Student class record found with a zero end date | Message 16, cursor placed on student, class and course unit | Continue |
| Class master read fails | Message 13 path is taken on the course unit comparison | -- |
| Class course unit differs from the entered course unit | Message 13, cursor placed on student, class and course unit | Continue |
| Printing month differs from the completion month | Message 14, cursor placed on month, student and class | Continue |
| Neither accept key pressed | Redisplay, nothing written | Write the certificate request |
| Certificate type is 'A' or 'G' after the write | CALL SST709 | Test for type 'F' |
| Certificate type is 'F' after the write | CALL SST848CL | No call |
| Subject start date equals subject end date | Skip that subject line | Test the end date |
| Subject end date is zero | Treat as 999999999 (still running) | Compare months |
| Printing month inside the subject period | Use that subject's teacher | Try the next subject |
| No subject covered the printing month | Read the last subject of the class in reverse date order | Use its teacher, or zero if none |

---

## 7. State Transitions

| State | Event | Next state |
|---|---|---|
| START-UP | Authorisation OK | SCREEN (awaiting input) |
| START-UP | Authorisation not OK | END (controller exits) |
| SCREEN (awaiting input) | Cmd 01 | END |
| SCREEN (awaiting input) | Cmd 02, student number blank | SCREEN (message 02, cursor on field) |
| SCREEN (awaiting input) | Cmd 02, class found | SCREEN (class, course unit and start date filled) |
| SCREEN (awaiting input) | Cmd 02, class returned but not on class master | SCREEN (message 07, cursor on fields) |
| SCREEN (awaiting input) | Enter or other key, validation failed | SCREEN (one message, cursor on field) |
| SCREEN (awaiting input) | Enter or other key, validation passed | SCREEN (re-display, nothing written) |
| SCREEN (awaiting input) | Cmd 06 or Cmd 07, validation passed | WRITE (header then detail) |
| WRITE | Detail written | PRINT_CALL (SST709 for A and G, SST848CL for F) |
| PRINT_CALL | Call returned or failed silently | SCREEN (all fields cleared) |
| WRITE | Certificate header written, first request of the session | WRITE (detail line) |

Status values written by this module: the certificate header status is always
'A' on creation. No other status is set here, and this module never changes a
status afterwards; what later happens to a certificate request is outside this
module (Unable to determine from source code).


## 8. Business Rules

# Individual Student Cert Printing

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Individual Student Cert Printing module
(menu S669: controller program SST741CL, interactive program SST741, screen
SST741FM) in plain business language. It is one of four module documents; the
others are the User Stories, the Entity Relationship Diagram and the Complete
Functional Specification.

The document answers one question for each rule: what does the system insist
on, allow, calculate or produce, in terms a business analyst, a school
administrator or a tester can check without reading the program.

Where the behaviour cannot be established from the available source, the text
says "Unable to determine from source code." rather than guessing.

---

## Metadata

| Field | Value |
|---|---|
| Module (S No) | S669 |
| Menu name | Individual Student Cert Printing |
| Controller program | SST741CL |
| Interactive program | SST741 |
| Display file (screen) | SST741FM |
| Class search helper | SST604 (Student Class Enquiry) |
| Certificate print program (types A and G) | SST709 -- source Not found |
| Certificate print program (type F) | SST848CL -- source Not found |
| Batch job submitted | None -- the certificate print program is called inside this job |
| Menu | Music School Administration |
| Source staged folder | 01_SOURCE_FILE\SST741CL_Individual_Student_Cert_Printing |
| Document standard | v2 Business View |
| Version | 2.0 |

---

## 1. What This Module Does

A student who finishes a class is entitled to a certificate. Before a
certificate can be produced, someone at the school must tell the system which
student, which class, which kind of certificate and for which completion month
this module registers that instruction.

The administrator:

1. opens the module from the Music School Administration menu;
2. types the student number and presses "Cmd 02" to have the system pick up the
   student's most recent class, its course unit and the class start date;
3. chooses the certificate type (A, G or F) and confirms the printed
   description that appears next to it;
4. types the printing year and month, and the course unit code being certified;
5. presses "Cmd 06" to print the certificate in the student's preferred name, or
   "Cmd 07" to print it in the student's NRIC (official) name.

The module then writes one certificate request (a header record plus one detail
line) into the certificate master and immediately starts the certificate
printing program for that request in the same job. The administrator can enter
the next student straight away: every accepted request is cleared off the
screen.

The module does not itself print anything and does not submit a batch job;
printing belongs to the certificate print program it calls.

---

## 2. Who Uses It and How They Get In

| Rule | Statement |
|---|---|
| BR-01 | Only a signed-in school user may open the module. The controller asks the school security program whether the signed-in user is allowed to use this function for the school user group, at the minimum user level the menu record carries for this program. |
| BR-02 | If the security check does not return "OK", the module stops immediately and the certificate screen is never shown. The user sees whatever message the security program displays; this module adds none of its own. |
| BR-03 | A user whose school user level is below the level required for this function therefore cannot reach the screen at all; there is no "read only" version of this module. |
| BR-04 | The signed-in user's internal school user number is passed into the module from the menu and is stored on the certificate request as "requested by". This is how the school can later see who raised a certificate printing request. |

The security check is done once, when the module starts. It is not repeated for
each certificate entered during the same session.

---

## 3. The Screen

### 3.1 Information shown

| Item on screen | What it is | Entered or filled in |
|---|---|---|
| System name / screen title | Taken from the menu control record | Fixed |
| System date, clock time | Today's date (with century) and the clock time when the module started | Fixed |
| Certificate Type | A, G or F | Entered by the user |
| Certificate Type description | The printed name of the certificate type | Filled in by the system from the certificate type table |
| Printing YYYYMM | The completion year and month being certified | Entered by the user |
| Course Unit Code | The short code of the course unit being certified | Entered by the user, or filled in by the class search |
| Course Unit number | The internal number of that course unit | Filled in by the system |
| Student Number | The student's number | Entered by the user |
| Student Name | The student's name as held on the student master | Filled in by the system |
| Class Number | The class being certified | Filled in by the class search |
| Course Unit of the class | The short code of the class's own course unit | Filled in by the system, shown in a highlighted colour |
| Student Start Date | The start date of that student's class | Filled in by the system |
| Error line | One red message line near the bottom of the screen | Set by the system |

### 3.2 Command keys

| Key label | Business name | Effect |
|---|---|---|
| Cmd 01 | Return | Leaves the module |
| Cmd 02 | Srch Student Class | Looks up the student's most recent class and fills in class number, course unit and start date |
| Cmd 06 | Accept Print in Prefered Name | Accepts the entry and asks for the certificate to be printed in the student's preferred name |
| Cmd 07 | Accept Print in NRIC Name | Accepts the entry and asks for the certificate to be printed in the student's NRIC (official) name |

Note on error wording: when a rule below says the cursor is "put back" on a field,
the screen shows that field in reverse image and places the cursor in it (the
display file uses a reverse-image and a cursor-placement attribute together). It
is a prompt to correct, not a read lock: the administrator can still move
elsewhere on the screen.

Cmd 06 is shown in pink and Cmd 07 in red on the screen: they are the two keys
that actually raise a printing request. Cmd 02 only fills the screen; pressing
Cmd 02 never prints anything.

---

## 4. Business Rules

### 4.1 Choosing the class

| Rule | Statement |
|---|---|
| BR-05 | The student number is required before the class search can run. If it is empty, the message "Student Number must not be blank !" is shown and the cursor is placed back on the student number field. |
| BR-06 | The class search always returns the student's most recent class only: the system clears any class number and start date already on the screen before the search, so a previously selected class cannot survive a new search. |
| BR-07 | If the student has a class, the system also reads and displays the student's name, the class's own course unit short code and the class start date, and returns to the top of the screen. Nothing is written to the certificate master by a search. |
| BR-08 | A class returned by the search must exist on the class master. If it does not, the message "Class number is not valid." is shown and the cursor is placed back on the student number and class number fields. |
| BR-09 | The class's course unit is looked up on the course unit master using the internal course unit number held on the class. The course unit short code found there is offered as the default value of the "Course Unit Code" field, and its internal number is displayed alongside it. |
| BR-10 | The class start date is displayed in day/month/year form. The internal storage format of dates in this module is year/month/day; only the displayed form changes. |
| BR-11 | If the student has no class at all, the search does not report that fact. The class number stays zero and the program continues into the normal accept-time checks, so the administrator sees a later message (typically about the course unit, the student/class combination or the blank start date) rather than "no class found". See gap G1. |

### 4.2 Certificate type

| Rule | Statement |
|---|---|
| BR-12 | The certificate type is mandatory. An empty type produces "Certificate Type not valid !" and puts the cursor back on the type field. |
| BR-13 | Only three certificate types are accepted on this screen: A, G and F. Any other letter produces "Certificate Type must be 'A','G' or 'F'." and puts the cursor back on the type field. |
| BR-14 | The printed description next to the type is taken from the school's certificate type table (table SGUCTY). If the letter is not held in that table the description is cleared and "Certificate Type not valid !" is shown, so a type cannot be used just because it is A, G or F -- it must also exist in the table. |
| BR-15 | The description is re-read from the table every time an entry is accepted, so a change to the certificate type table is picked up at once. |
| BR-16 | The type also decides which certificate printing program is started after the request is recorded: A and G go to one certificate printer, F goes to a different one. See BR-45 and BR-46. |

### 4.3 Printing year and month

| Rule | Statement |
|---|---|
| BR-17 | The printing year/month is mandatory: "Printing Year / Month must not be blank !". |
| BR-18 | It must be a real month. The system builds the first day of that month and asks the shared date validator whether that date exists; an impossible month produces "Year/Month must be in YYYYMM format.". |
| BR-19 | It must fall inside the school's configured valid financial/operating year range, which is held in the system options file and read by the shared year-range utility. An out-of-range year puts the cursor back on the year/month field and shows the utility's own message ("Year MUST be within .... and ...."). |
| BR-20 | The year/month must equal the month the student actually finished the class. The system compares it with the completion month held on the student's class record and, if they differ, shows "Student Class CompletionDate is different from Print YYYYMM!". This stops a certificate being raised for the wrong completion month. |

### 4.4 Course unit

| Rule | Statement |
|---|---|
| BR-21 | The course unit code is mandatory: "Course Unit must not be blank !". |
| BR-22 | The code entered must exist as a course unit short code in the course unit master; otherwise "Course Unit not exist, please check !" and the cursor is placed back on the course unit field. |
| BR-23 | The course unit must belong to the same certificate type as the one entered. If the course unit's own certificate type is different, "Course Unit Code not exist for Certificate Type !" is shown and the cursor is placed back on the course unit field. In other words, the certificate type drives which course units may be certified. |
| BR-24 | When the course unit passes these checks, its internal course unit number is remembered for the certificate detail line. |
| BR-25 | A course unit that exists on the course unit master but cannot be found a second time during the description check produces "Course Unit selected does not exist !" and the cursor is placed back on the student number field. This is a second, defensive lookup of the same course unit. |

### 4.5 Student and class

| Rule | Statement |
|---|---|
| BR-26 | If a student number is present it must exist on the student master (extended) file; otherwise "Student Record not exist, please check !" and the cursor is placed back on the student number field. |
| BR-27 | A class number may not be present without a student number: that combination produces "Student# and Class# must not be blank !" and puts the cursor back on both fields. |
| BR-28 | The student class start date must have been filled in, which in practice means the administrator must press Cmd 02 before accepting. A blank start date produces "Student Class Start Date must not be Blank !" and puts the cursor back on the type, year/month, student number and class number fields. |
| BR-29 | The student's class must exist on the student class (movement) record, keyed by student number, class number and class start date. If that record is found, its end date is used as the completion date for the certificate. |
| BR-30 | A class whose end date is still blank/zero has not finished, and no certificate may be raised for it: "Student Class has not completed, printing of cert not allow!". This rule was added on 02 Nov 2010 specifically to stop certificates being printed for classes still running. |
| BR-31 | The class named on the screen must exist on the class master at accept time as well as at search time; it is checked again. |
| BR-32 | The course unit of the class must be the same course unit the administrator entered. A mismatch produces "Student Class and Course Code is not correct, please check!" and puts the cursor back on the student number, class number and course unit fields. |

### 4.6 Note on the order of checking

The rules above are enforced strictly in the order written: blank certificate
type is reported before a blank printing month, which is reported before a
blank course unit, which is reported before a missing student, and so on. Only
one message is shown at a time, and the first failure stops the acceptance.

### 4.7 Deciding to print

| Rule | Statement |
|---|---|
| BR-33 | Validation alone never prints. If every check passes but neither Cmd 06 nor Cmd 07 was pressed, the program simply returns to the top of the screen with the entry still displayed. This lets the administrator (or a supervisor over their shoulder) see a fully valid entry without committing a certificate request. |
| BR-34 | Pressing Cmd 06 records the request as a certificate to be printed in the student's preferred name; the certificate detail line carries the marker "P". |
| BR-35 | Pressing Cmd 07 records the request as a certificate to be printed in the student's NRIC (official) name; the certificate detail line carries the marker "X". |
| BR-36 | One accepted acceptance creates exactly one certificate request. The screen then clears the certificate type, printing month, course unit, student, class, start date and name fields and returns to the top, ready for the next student. |

### 4.8 What the certificate request contains

| Rule | Statement |
|---|---|
| BR-37 | The first accepted entry of a session opens a new certificate request header. The new certificate number is one higher than the highest number already on the certificate header file, or 1 if the file is empty. |
| BR-38 | The header records: the printing year/month, the certificate type, the status "A" (active / raised), the date the request was made, the completion date of the student's class, the time the request was made, and the school user number of the person who raised it. |
| BR-39 | The detail line records: the store the class belongs to, the class number, the student number, the internal course unit number, the course unit short code, the teacher to be shown on the certificate, the number of student class records counted for this student and class, and the preferred-name marker ("P", "X"). |

### 4.9 Working out the teacher to print

| Rule | Statement |
|---|---|
| BR-40 | The teacher printed on the certificate is the teacher of the class subject that was running in the printing month. The system walks through the class's subject timetables and takes the first subject whose period covers the printing month -- from the subject start month up to but not including the subject end month. |
| BR-41 | A subject whose start date and end date are the same is ignored: it is treated as a non-teaching line. |
| BR-42 | A subject with no end date is treated as still running, so an open-ended subject covers the printing month. |
| BR-43 | If no subject timetable covers the printing month, the system falls back to the last scheduled subject of the class (the class subject file read in reverse date order) and uses that teacher. |
| BR-44 | If the class has no usable subject record at all, the teacher number on the certificate detail line is zero. The certificate still prints; how a zero teacher is presented on the certificate is decided by the certificate print program, which is Unable to determine from source code. |

### 4.10 Handing over to the print program

| Rule | Statement |
|---|---|
| BR-45 | Immediately after the certificate request is written, a certificate type A or G causes the certificate print program SST709 to be called with the new certificate number. |
| BR-46 | A certificate type F causes the certificate print program SST848CL to be called with the new certificate number instead. This split was introduced on 19 Sep 2009; an earlier call to SST708CL for the same purpose is commented out in the source. |
| BR-47 | The call is made inside the administrator's own job. This module submits no batch job, so the administrator waits while the certificate printing runs, and any problem with the printer or the print program appears in their session. |
| BR-48 | Nothing in this module checks whether the print program succeeded. Once the request record is written the module treats the job as done; re-printing, cancellation or correction of a certificate is not offered here. |

---

## 5. Order in which the rules are applied

| Step | Check | Message if it fails |
|---|---|---|
| 1 | Cmd 01 pressed | none -- module ends |
| 2 | Cmd 02 pressed: student number present | 02 |
| 3 | Cmd 02 pressed: returned class exists on the class master | 07 |
| 4 | Certificate type present | 08 |
| 5 | Certificate type is A, G or F | 17 |
| 6 | Certificate type exists in the certificate type table | 08 |
| 7 | Printing year/month present | 11 |
| 8 | Printing year/month is a real month | 04 |
| 9 | Printing year/month inside the configured year range | utility message |
| 10 | Course unit present | 09 |
| 11 | Course unit exists by short code | 01 |
| 12 | Course unit belongs to the certificate type | 10 |
| 13 | Course unit still resolvable at description time | 05 |
| 14 | Student number exists on the student master | 06 |
| 15 | Class number not present without a student number | 03 |
| 16 | Student class start date filled in | 15 |
| 17 | Student class record found and completed | 16 |
| 18 | Class course unit equals the entered course unit | 13 |
| 19 | Printing year/month equals the class completion month | 14 |
| 20 | Cmd 06 or Cmd 07 pressed | none -- screen simply redisplays |
| 21 | Write header, write detail, call the print program | -- |

---

## 6. Error and help messages

Messages are held inside the program as a message table. Code 18 is not an
error: it is the default help text shown against the certificate type field
when the module starts.

| Code | Text shown on screen | When |
|---|---|---|
| 01 | Course Unit not exist, please check ! | Course unit short code not on the course unit master |
| 02 | Student Number must not be blank ! | Cmd 02 pressed with no student number |
| 03 | Student# and Class# must not be blank ! | Class number present but student number blank |
| 04 | Year/Month must be in YYYYMM format. | Printing month is not a real date |
| 05 | Course Unit selected does not exist ! | Course unit fails the second (defensive) lookup |
| 06 | Student Record not exist, please check ! | Student number not on the student master |
| 07 | Class number is not valid. | Class returned by the search is not on the class master |
| 08 | Certificate Type not valid ! | Type blank, or not held in the certificate type table |
| 09 | Course Unit must not be blank ! | Course unit blank |
| 10 | Course Unit Code not exist for Certificate Type ! | Course unit belongs to another certificate type |
| 11 | Printing Year / Month must not be blank ! | Printing month blank |
| 12 | Student Class selected is not ended, please check ! | Defined in the message table but never used -- see gap G4 |
| 13 | Student Class and Course Code is not correct, please check! | Class course unit differs from the entered course unit |
| 14 | Student Class CompletionDate is different from Print YYYYMM! | Printing month differs from the class completion month |
| 15 | Student Class Start Date must not be Blank ! | Cmd 02 was not used, so no class start date |
| 16 | Student Class has not completed, printing of cert not allow! | Class end date is blank/zero |
| 17 | Certificate Type must be 'A','G' or 'F'. | Type is not A, G or F |
| 18 | 'A','G' or 'F' | Default hint text beside the certificate type field at start-up |

---

## 7. Business terms used

| Term | Meaning in this module |
|---|---|
| Certificate type | A, G or F. The kind of certificate to be issued; each course unit on the course unit master carries the certificate type it belongs to. |
| Printing year/month | The completion month being certified, written as YYYYMM. |
| Course unit code | The short, human-readable code of a course unit (for example a grade or syllabus code); the long internal number is not used for typing. |
| Student class | One student's enrolment in one class, identified by student number, class number and class start date. Its end date is the completion date. |
| Completion date | The end date held on the student's own class record -- the date that student stopped attending, not the class's scheduled end date. |
| Preferred name | The name a student prefers to be addressed by; held on the student master (extended) record. |
| NRIC name | The official identity-card name of the student. |
| Certificate request | The pair of records this module writes: one certificate header plus one certificate detail line, identified by a certificate number. |
| Teacher number | The teacher printed on the certificate, taken from the class subject timetable that covered the printing month. |
| School user number | The internal number of the signed-in school user, recorded on the certificate request. |

---

## 8. Data this module touches

| Business object | Read / write | Use |
|---|---|---|
| Menu control record | Read once at start-up | Screen titles, and the user level required for this function |
| Student class enquiry helper | Called | Finds the student's most recent class |
| Student master (extended) | Read | Student name for the screen and the preferred-name source |
| Class master | Read | Confirms the class exists; gives the class's course unit and store |
| Course unit master | Read | Confirms the course unit and its certificate type; gives the short code |
| Course unit master by short code | Read | Finds a course unit from the code the administrator typed |
| Student class (movement) record | Read | Proves the student was in the class, gives the completion date |
| Class subject timetable | Read | Finds the teacher for the printing month |
| Class subject timetable in date order (reversed) | Read | Fallback teacher |
| Store master | Read | Store validity check on the class's store number |
| Certificate header | Read for the last number, and written | One header per certificate request |
| Certificate detail | Written | One line per certificate |
| Certificate type table | Read (through the shared table utilities) | Certificate type description and validity |
| System options | Read (through the shared year-range utility) | Valid year range for the printing month |

No record is ever updated or deleted by this module: certificate requests are
only ever added.

---

## 9. Known gaps, anomalies and business risks

| Ref | Finding | Business consequence |
|---|---|---|
| G1 | A class search that finds no class for the student reports nothing; the program continues into the accept-time checks. | The administrator is told about a blank start date or a course unit problem instead of "this student has no class", which is confusing and invites repeated searching. |
| G2 | The certificate number is taken as "highest number on the file plus one" with no lock. | If two administrators press accept at the same moment they can be given the same certificate number, and one certificate request can be written against the other's number. |
| G3 | A store number is checked against the store master and, if the store is missing, the internal store value is set to zero -- but the store value actually written to the certificate detail line is taken from the class master, so the outcome of the check is not visible anywhere. | A certificate can be raised for a class whose store no longer exists; the detail line still carries the original store number. |
| G4 | Message 12 ("Student Class selected is not ended, please check !") exists in the message table but no rule ever raises it. | Its job was taken over by message 16 when the not-completed rule was added in November 2010; the text has simply been left behind. Reports or training material that quote message 12 are out of date. |
| G5 | The certificate type help feature that would browse the certificate type table (pressing "?" in the type field) is unreachable: the "must be A, G or F" test is applied first and rejects "?" before the browse can run. | The on-screen help for certificate types is dead; users must know the three letters or ask someone. |
| G6 | The printing-month year-range check is performed twice in a row with identical inputs and no change in between. | No wrong result, but it is a second call to a shared utility for nothing, and it obscures which check produced a message. |
| G7 | Printing happens in the administrator's own interactive job. | A slow or hung certificate print program blocks the administrator's session; there is no queue and no way to see the job separately. |
| G8 | The success of the certificate print program is never tested. | If printing fails, the certificate request still exists with status "A" and nothing tells the administrator. There is no re-print or cancel function in this module. |
| G9 | The source contains lines whose sequence-number area (columns 1-5) carries debug marks, and one line whose comment column carries the character "A"; one of the two paired "not Cmd 06 and not Cmd 07" lines carries no operation at all. | The staged text is not a clean compiler-ready listing. The business intent of the paired lines is clear from the 19 Sep 2009 change note, but the exact compile-time behaviour of that pair is Unable to determine from source code. |
| G10 | The print programs for both branches (SST709 for types A and G, SST848CL for type F) and the certificate master file definitions are not available. | What the certificate itself looks like, where it is spooled, how many copies are printed and whether the request status is ever updated afterwards is Unable to determine from source code. |

---

## 10. Rule traceability

The table below lets a reviewer confirm each rule against the staged source. It
is the only technical part of this document; everything above it is business
language.

| Rule | Source location (staged file, line) |
|---|---|
| BR-01 to BR-04 | SST741CL.CLP lines 12-27 (security call with program name SST741, user group SCH, minimum level 1, cancel code test), line 29 (call to SST741 with the user number) |
| BR-05 | SST741.RPG 110-115 |
| BR-06 | SST741.RPG 117-125 |
| BR-07 | SST741.RPG 127-155 |
| BR-08 | SST741.RPG 131-136 |
| BR-09 | SST741.RPG 138-143 |
| BR-10 | SST741.RPG 145-151 |
| BR-11 | SST741.RPG 127-157 (fall-through when the returned class number is zero) |
| BR-12 | SST741.RPG 161-165 |
| BR-13 | SST741.RPG 167-174 |
| BR-14, BR-15 | SST741.RPG 188-193, subroutine GETTYP 374-391 |
| BR-16 | SST741.RPG 340-350 |
| BR-17, BR-18 | SST741.RPG 197-225 |
| BR-19 | SST741.RPG 227-235 (and the redundant repeat at 241-249) |
| BR-20 | SST741.RPG 315-321 |
| BR-21, BR-22 | SST741.RPG 251-261 |
| BR-23, BR-24 | SST741.RPG 395-406 |
| BR-25 | SST741.RPG 407-412 |
| BR-26 | SST741.RPG 265-274 |
| BR-27 | SST741.RPG 276-282 |
| BR-28 | SST741.RPG 284-289 |
| BR-29, BR-30 | SST741.RPG 299-305 |
| BR-31, BR-32 | SST741.RPG 307-313 |
| BR-33 | SST741.RPG 334-336 |
| BR-34, BR-35 | SST741.RPG 501-502 |
| BR-36 | SST741.RPG 352-366 |
| BR-37, BR-38 | subroutine WRTREC, SST741.RPG 418-435 |
| BR-39 | SST741.RPG 492-503 |
| BR-45, BR-46 | SST741.RPG 340-350 |
| BR-40 to BR-44 | subroutine WRTREC, SST741.RPG 444-490, subroutine CONDTE 512-515 |
| BR-47, BR-48 | SST741.RPG 340-350 (direct CALL, no result test, no job submission anywhere in the module) |
| Message table | SST741.RPG 518-538 |

---

## 11. Change history of this module

Taken from the program header. It explains several of the rules above.

| Date | Author | Change | Rule affected |
|---|---|---|---|
| 22 Apr 2005 | TeeCH | Original program | Whole module |
| 25 Sep 2007 | -- | Retrieve by student number, class number and class start date | BR-06, BR-28, BR-29 |
| 26 Feb 2008 | -- | Recompile for a new field on the student master (extended) file | BR-26 |
| 09 Sep 2010 | -- | Completion date is now the student's actual end date, not the class's scheduled end date | BR-20 (an earlier line using the class's actual end date is still in the source, commented out) |
| 02 Nov 2010 | -- | Block printing when the class is not completed | BR-30, message 16 |
| 19 Sep 2009 (030919 / 090919 marks) | TAYLH | Allow printing by NRIC name or preferred name; add the name marker field to the certificate detail | BR-34, BR-35, BR-39, BR-40, BR-41 |

---

## 12. Version history of this document

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | First Business View v2 rewrite of module S669 from staged source |

## 9. User Stories

# Individual Student Cert Printing

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Individual
Student Cert Printing module (menu S669: controller program SST741CL,
interactive program SST741) from the point of view of the people who use it.
The stories are written in plain business language, grouped by theme, so that
business stakeholders, product owners and testers can review them without
knowing anything about the underlying system.

Each story uses the standard form: As a [role] I want to [do something] so that
[I gain a business outcome]. Acceptance criteria state what must be true for the
story to be considered complete, and reference the rule numbers used in the
Business Rules Wiki for this module.

---

## Metadata

| Field | Value |
|---|---|
| Module | Individual Student Cert Printing (S669) |
| Primary program | SST741 |
| Controller | SST741CL |
| Screen | SST741FM |
| Class search helper | SST604 (Student Class Enquiry) |
| Certificate print programs | SST709 (types A and G), SST848CL (type F) -- both Not found |
| Batch job | None: printing is started inside the administrator's own session |
| Menu | Music School Administration |
| Document standard | v2 Business View |
| Version | 2.0 |

---

## Roles used in these stories

| Role | Who that is in practice |
|---|---|
| School Administrator | Front-office or academic staff who raise certificate printing requests for students who have finished a class |
| Supervisor / Centre Manager | Reviews what will be printed before it is committed, and holds the higher user level needed by the function |
| Music School Administration menu owner | The security setup that decides which user levels may use the function |
| Student | The person the certificate is about; does not use the module |
| Auditor / back office | Uses the certificate request records later to see what was printed, when and by whom |

---

## Theme A -- Getting to the screen

### US-01 Open the certificate printing function as an authorised user

As a School Administrator I want to open Individual Student Cert Printing from
the Music School Administration menu so that I can register a certificate for a
student who has finished a class.

Acceptance criteria:

- Given I am signed in with a user level that the menu requires for this
  function, when I select the menu option, then the certificate screen is shown
  with today's date and the clock time and with the certificate type hint
  "'A','G' or 'F'" already displayed beside the type field.
- Given the screen is shown, when I look at the entry fields, then certificate
  type, printing year/month, course unit code and student number are all empty
  and waiting for me.
- The screen title and system name come from the menu control record, so the
  module is labelled the same way as the rest of the system.
- (BR-01, BR-04)

### US-02 Be kept out if I am not authorised

As the owner of the menu security I want only authorised school users to reach
this screen so that certificates cannot be raised by staff who are not allowed
to issue them.

Acceptance criteria:

- Given my user level is below the level the menu control record requires for
  this function, when I select the option, then the module ends without ever
  showing the certificate screen.
- Given the security check does not return "OK" for any reason (wrong user
  group, locked profile, level too low), when the module starts, then it stops
  immediately and no certificate data is read or written.
- The security check is done once at entry; I am not interrupted again between
  one certificate and the next.
- (BR-01, BR-02, BR-03)

### US-03 Leave the screen at any time

As a School Administrator I want to leave the module with one key press so that
I am not trapped on the screen when I have finished or made a mistake.

Acceptance criteria:

- Given the screen is displayed at any point, when I press "Cmd 01 = Return",
  then the module ends and I am back at the menu, whatever half-finished entry
  is on the screen.
- Nothing is written when I leave with "Cmd 01".
- (BR-33 in the sense that only Cmd 06 and Cmd 07 ever write data)

---

## Theme B -- Finding the student's class

### US-04 Have the system find the class for me

As a School Administrator I want to type only the student number and press
"Cmd 02 = Srch Student Class" so that the system tells me which class to
certificate instead of me hunting through paperwork.

Acceptance criteria:

- Given the student number is filled in, when I press Cmd 02, then the system
  returns the student's most recent class and shows the class number, the
  student's name, the class's own course unit and the class start date in
  day/month/year form.
- Given a previous search filled the class number and start date, when I search
  for a different student number, then those old values are cleared first, so I
  can never certificate yesterday's class by accident.
- Given the search succeeds, then the screen simply redisplays: no certificate
  is created by a search.
- Given the student number is empty, when I press Cmd 02, then I am told
  "Student Number must not be blank !" and the student number field is put back
  in front of me.
- (BR-05, BR-06, BR-07, BR-10)

### US-05 Have the course unit offered for me

As a School Administrator I want the course unit code of the class filled in for
me so that I do not have to remember which code belongs to which class.

Acceptance criteria:

- Given a class was found, when the screen redisplays, then the course unit code
  field already contains the short code of that class's course unit and the
  internal course unit number is shown next to it.
- Given the class exists but its course unit cannot be found on the course unit
  master, then no false code is offered: the field is not filled with a value
  that does not exist.
- (BR-09)

### US-06 Be told when the class reference is broken

As a School Administrator I want to know when the class the system found is not
a valid class so that I stop and fix the data rather than printing a wrong
certificate.

Acceptance criteria:

- Given the search returns a class number that is not on the class master, when
  the search completes, then I see "Class number is not valid." and both the
  student number and class number fields have the cursor put back on them.
- KNOWN GAP: given the student has no class at all, then the system does not say
  so; it continues into the normal checks and I get a later, less helpful
  message. Business owners should decide whether a clear "no class found"
  message is required in a replacement system.
- (BR-08, BR-11)

---

## Theme C -- Saying what certificate is wanted

### US-07 Choose a certificate type and see what it means

As a School Administrator I want to enter a certificate type and immediately see
its printed description so that I know I have chosen the right kind of
certificate.

Acceptance criteria:

- Given I type A, G or F, when the entry is processed, then the description held
  in the school's certificate type table appears beside the field.
- Given I type a letter that is not A, G or F, then I see "Certificate Type must
  be 'A','G' or 'F'." and the cursor is put back on the field.
- Given I leave the type empty, then I see "Certificate Type not valid !".
- Given the letter I typed is A, G or F but is not held in the certificate type
  table, then the description is cleared and I see "Certificate Type not valid
  !": a type must be maintained in the table, not merely be one of the three
  letters.
- (BR-12, BR-13, BR-14, BR-15)

### US-08 Say which completion month is being certified

As a School Administrator I want to state the printing year and month so that
the certificate records the month the student actually finished.

Acceptance criteria:

- Given I leave it empty, then I see "Printing Year / Month must not be blank !".
- Given I type something that cannot be a month, then I see "Year/Month must be
  in YYYYMM format.".
- Given I type a month outside the year range the school has configured, then
  the shared year-range message is shown and the cursor is put back on the field.
- (BR-17, BR-18, BR-19)

### US-09 Certificate the course unit that belongs to the certificate type

As a School Administrator I want the system to refuse a course unit that does
not belong to the certificate type I chose so that a grade certificate is never
printed as a graduation certificate.

Acceptance criteria:

- Given the course unit code is empty, then I see "Course Unit must not be
  blank !".
- Given the code is not a course unit short code in the course unit master, then
  I see "Course Unit not exist, please check !" and the cursor is put back on the field.
- Given the course unit exists but belongs to a different certificate type, then
  I see "Course Unit Code not exist for Certificate Type !" and the cursor is put back on
  the field.
- Given the course unit passes, then its internal number is carried through to
  the certificate detail record.
- (BR-21, BR-22, BR-23, BR-24, BR-25)

### US-10 Enter one certificate after another

As a School Administrator I want the screen to clear itself after each accepted
certificate so that I can process a list of students quickly.

Acceptance criteria:

- Given an entry has been accepted and the print program has been started, when
  the screen redisplays, then certificate type, description, printing month,
  course unit code and number, student number and name, class number, start date
  and count are all cleared.
- Given I want to work on the same student again, then I must search for the
  class again: nothing is remembered from the previous certificate.
- (BR-36)

---

## Theme D -- Guard rails that stop a wrong certificate

### US-11 Be forced to work from the real class record

As a Supervisor I want a certificate to be raisable only from a class the system
can actually find for that student so that made-up combinations cannot be
printed.

Acceptance criteria:

- Given the class start date has not been filled in by a search, when I try to
  accept, then I see "Student Class Start Date must not be Blank !" and the
  certificate type, printing month, student number and class number fields all
  have the cursor put back on them. In other words, I must use the search.
- Given a student number is given, it must exist on the student master,
  otherwise "Student Record not exist, please check !".
- Given a class number is present with no student number, then "Student# and
  Class# must not be blank !" and the cursor is put back on both fields.
- (BR-26, BR-27, BR-28, BR-29)

### US-12 Refuse certificates for classes that are still running

As a Supervisor I want the system to block a certificate when the student has
not finished the class so that certificates are never issued early.

Acceptance criteria:

- Given the student's class record has no end date, when I accept, then I see
  "Student Class has not completed, printing of cert not allow!" and the student
  number, class number and course unit fields have the cursor put back on them.
- Given the class has an end date, then that date is used as the completion date
  recorded on the certificate request.
- This control was introduced on 02 Nov 2010 specifically because certificates
  were being printed for classes that had not finished.
- (BR-29, BR-30)

### US-13 Refuse a class and course unit that do not match

As a Supervisor I want the course unit I certificate to be the course unit the
class actually belongs to so that the certificate describes what the student
really studied.

Acceptance criteria:

- Given the class's own course unit differs from the course unit code I entered,
  when I accept, then I see "Student Class and Course Code is not correct,
  please check!" and the student number, class number and course unit fields have the cursor put
  back on them.
- The class is checked again at accept time, not only when I searched, so class
  data changed between the search and the acceptance is still caught.
- (BR-31, BR-32)

### US-14 Refuse a certificate for the wrong completion month

As an Auditor I want the printing month to match the month the student actually
finished so that a certificate cannot be dated to suit convenience.

Acceptance criteria:

- Given the printing year/month differs from the completion month on the
  student's class record, when I accept, then I see "Student Class
  CompletionDate is different from Print YYYYMM!" and the printing month,
  student number and class number fields have the cursor put back on them.
- Given the two months are the same, then the acceptance continues.
- The completion month used is the student's own end date (change of 09 Sep
  2010), not the date the class was scheduled to finish -- so a student who
  finished early or late is certified for their own month.
- (BR-20)

### US-15 Check an entry before committing it

As a School Administrator I want a fully valid entry to stay uncommitted until I
press an accept key, so that a supervisor can confirm what is about to be
printed.

Acceptance criteria:

- Given every check passes but I have pressed neither "Cmd 06 = Accept Print in
  Prefered Name" nor "Cmd 07 = Accept Print in NRIC Name", then the screen is
  redisplayed exactly as it was and no certificate record is created.
- Given I then press an accept key, the entry is committed.
- (BR-33)

---

## Theme E -- Raising the printing request

### US-16 Print in the student's preferred name

As a School Administrator I want to raise a certificate in the name the student
prefers to be called so that the certificate is addressed the way the student
wants.

Acceptance criteria:

- Given the entry is valid, when I press "Cmd 06 = Accept Print in Prefered
  Name", then a certificate request is created whose detail line is marked as a
  preferred-name certificate.
- (BR-34, BR-37, BR-39)

### US-17 Print in the student's NRIC name

As a School Administrator I want to raise a certificate in the student's
official identity-card name so that formal certificates carry the legally
correct name.

Acceptance criteria:

- Given the entry is valid, when I press "Cmd 07 = Accept Print in NRIC Name",
  then a certificate request is created whose detail line is marked as an
  NRIC-name certificate.
- The two accept keys are the only way to create a certificate request; the
  marker decides which name the certificate program prints. How the certificate
  program obtains and lays out each name is Unable to determine from source
  code.
- (BR-35, BR-39)

### US-18 Have the certificate printing start straight away

As a School Administrator I want the certificate printing to begin as soon as I
commit the request so that I do not have to remember to run a second job.

Acceptance criteria:

- Given the certificate request is written, then the certificate print program
  for the chosen type is started immediately with the new certificate number:
  types A and G go to one print program, type F to another.
- No batch job is queued and no separate job number is shown to me: printing
  happens in my own session, and I wait for it.
- KNOWN GAP: if the print program fails, nothing in this module tells me and the
  request still stands; there is no re-print or cancel here.
- (BR-45, BR-46, BR-47, BR-48)

### US-19 Have the right teacher printed on the certificate

As a Supervisor I want the certificate to name the teacher who was actually
teaching that student in the completion month so that the certificate is
meaningful to the student and to external readers.

Acceptance criteria:

- Given the class has subject timetables, then the teacher taken is the one on
  the first subject whose period covers the printing month (from the subject
  start month up to but not including the subject end month).
- Given a subject's start and end dates are the same, then that subject is
  ignored.
- Given a subject has no end date, then it counts as still running and can be
  selected.
- Given no subject covers the printing month, then the teacher of the class's
  last scheduled subject is used instead.
- Given the class has no usable subject at all, then the teacher number is
  recorded as zero.
- (BR-40, BR-41, BR-42, BR-43, BR-44)

### US-20 Leave an audit trail of who raised what

As an Auditor I want every certificate request to record when it was raised and
by whom so that a disputed certificate can be traced.

Acceptance criteria:

- Given a certificate request is created, then its header records the printing
  year/month, the certificate type, the status "active", the date and time of
  the request, the completion date of the student's class and the school user
  number of the person who raised it.
- Given a certificate request is created, then its detail line records the
  store, the class, the student, the course unit number and short code, the
  teacher, the number of class records counted for that student and class, and
  the preferred-name marker.
- Given the certificate header file is empty, then the first certificate number
  issued is 1; otherwise it is one higher than the highest number already on the
  file.
- (BR-04, BR-37, BR-38, BR-39)

---

## Non-functional expectations

These are not stories a user would ask for, but they are properties of the
current module that a replacement must consciously keep or change.

| Ref | Expectation as it works today | Note for the business |
|---|---|---|
| N1 | Printing runs in the administrator's session; there is no queue and no job number. | A replacement should consider a queue so a hung printer does not freeze the front office. |
| N2 | Certificate numbers are taken as the highest number plus one with no lock. | Two administrators working at the same moment can be given the same number. |
| N3 | Requests are only ever added; this module never updates, cancels or deletes one. | Cancellation, if it exists, belongs elsewhere; Unable to determine from source code. |
| N4 | Only one message is shown at a time and the cursor is put back on the relevant field. | Good practice today, but a user with several errors on one entry has to make several passes. |
| N5 | A store validity check is performed on the class's store but its outcome is not used in what is written. | The check costs time without protecting the data. |
| N6 | The certificate type browse help (typing "?" in the type field) can never run. | Users must know that only A, G and F exist. |
| N7 | Message 12 in the message table is never raised. | Retired text; should not be quoted in training material. |

---

## Out of scope for this module

| Item | Handled by |
|---|---|
| Laying out and printing the certificate itself | SST709 (types A, G) and SST848CL (type F) -- source Not found |
| Deciding that a class is complete / changing class end dates | Student enrolment and movement maintenance modules |
| Maintaining certificate types and their descriptions | The certificate type table (SGUCTY), maintained elsewhere |
| Maintaining course units and which certificate type they belong to | Course unit maintenance modules |
| Re-printing, voiding or correcting an already-raised certificate | Unable to determine from source code |
| Bulk or end-of-month certificate runs for many students at once | Unable to determine from source code; this module raises one certificate per accepted entry |

---

## Traceability

| Story | Business rules |
|---|---|
| US-01 | BR-01, BR-04 |
| US-02 | BR-01, BR-02, BR-03 |
| US-03 | BR-33 |
| US-04 | BR-05, BR-06, BR-07, BR-10 |
| US-05 | BR-09 |
| US-06 | BR-08, BR-11 |
| US-07 | BR-12, BR-13, BR-14, BR-15 |
| US-08 | BR-17, BR-18, BR-19 |
| US-09 | BR-21, BR-22, BR-23, BR-24, BR-25 |
| US-10 | BR-36 |
| US-11 | BR-26, BR-27, BR-28, BR-29 |
| US-12 | BR-29, BR-30 |
| US-13 | BR-31, BR-32 |
| US-14 | BR-20 |
| US-15 | BR-33 |
| US-16 | BR-34, BR-37, BR-39 |
| US-17 | BR-35, BR-39 |
| US-18 | BR-45, BR-46, BR-47, BR-48 |
| US-19 | BR-40, BR-41, BR-42, BR-43, BR-44 |
| US-20 | BR-04, BR-37, BR-38, BR-39 |

---

## Version history of this document

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | First Business View v2 user story set for module S669, derived from staged source |

## 9A. Embedded ERD (Business View)

# Individual Student Cert Printing

## Entity Relationship Diagram (Business View)

> **Module:** Individual Student Cert Printing (SST741CL / SST741)
> **System:** Yamaha Music (Asia) AS/400 -- Music School Administration
> **Source Libraries:** BIBASSRC/SCSRC (program and screen), BIBASSRC/CTLSRC (shared utilities), records read from the school data files
> **Physical files read:** MENUCTL, SSTMSX, SSTMTM, SGMCLS, SGMCCU, SGMCCUL1, SGMCLJ, SGMCLJL1, TBLSTR, certificate type table SGUCTY, system options OPTIONX (via utilities)
> **Physical files written:** SSTCPH (certificate header), SSTCPD (certificate detail)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| USER | Resolved by the security program SGM580; no file read here | User ID / school user number | Signed-in user; entry access gate; the user number is stored on the certificate request |
| MENU_CONTROL | MENUCTL | Unable to determine from source code | Screen titles and the user level this function requires; read once at start-up |
| STUDENT | SSTMSX (student master, extended) | Student number | Supplies the student name shown on the screen and proves the student exists |
| STUDENT_CLASS | SSTMTM (student movement / class record) | Student number + class number + class start date | Proves the student was in the class; supplies the completion date |
| CLASS | SGMCLS (class master) | Class number | Confirms the class exists; supplies the class's course unit and store |
| COURSE_UNIT | SGMCCU (course unit master) | Course unit number | Confirms the class's course unit and supplies its short code |
| COURSE_UNIT_BY_CODE | SGMCCUL1 (course unit master keyed by short code) | Course unit short name | Finds a course unit from the code the user typed; checks its certificate type |
| CLASS_SUBJECT_SCHEDULE | SGMCLJ (class subject) | Class number + day + start date + start time | Supplies the teacher for the printing month |
| CLASS_SUBJECT_BY_DATE | SGMCLJL1 (class subject, reversed date order) | Class number + end date + start date | Fallback teacher: the class's last scheduled subject |
| STORE | TBLSTR (store master) | Store number | Validity check on the class's store number |
| CERTIFICATE_TYPE | SGUCTY code table, read through utilities TBLF03 / TBLF04 | Type code | Certificate type description and validity |
| SYSTEM_OPTIONS | OPTIONX, read through utility DAT506 | Unable to determine from source code | Valid year range for the printing month |
| CERTIFICATE_REQUEST | SSTCPH (certificate header) | Certificate number | One header record per accepted request; written, never updated |
| CERTIFICATE_REQUEST_LINE | SSTCPD (certificate detail) | Certificate number (plus student / class) | One detail line per accepted request; written, never updated |
| TEACHER | Not read by this module | Teacher number | Only the teacher number is copied onto the certificate line; the teacher master is never read |

---

## 2. ERD Diagrams

### 2.1 Master data read by the module

```mermaid
flowchart TD
    U[USER signed-in school user] --> MC[MENU_CONTROL menu titles and required user level]
    U --> SA[SCHOOL SECURITY CHECK program SGM580]
    SA --> SC[Certificate entry screen]
    SC -->|Cmd 02 class search| S604[STUDENT_CLASS_ENQUIRY helper program SST604]
    S604 --> ST[STUDENT]
    S604 --> CL[CLASS]
    SC --> ST
    SC --> CL
    CL --> CU[COURSE_UNIT]
    CU -->|short code lookup| CUC[COURSE_UNIT_BY_CODE]
    SC --> SCTY[CERTIFICATE_TYPE table SGUCTY]
    SC --> OPT[SYSTEM_OPTIONS valid year range]
    SC --> SCLS[STUDENT_CLASS movement record]
    CL --> CSS[CLASS_SUBJECT_SCHEDULE]
    CSS --> CSB[CLASS_SUBJECT_BY_DATE fallback]
    CL --> STR[STORE]
```

### 2.2 Entity relationship diagram -- logical view

```mermaid
erDiagram
    USER ||--o{ CERTIFICATE_REQUEST : "raises"
    STUDENT ||--o{ STUDENT_CLASS : "is enrolled in"
    CLASS ||--o{ STUDENT_CLASS : "contains"
    CLASS }o--|| COURSE_UNIT : "is taught as"
    COURSE_UNIT ||--o{ CERTIFICATE_REQUEST_LINE : "is certified for"
    CERTIFICATE_TYPE ||--o{ COURSE_UNIT : "classifies"
    CERTIFICATE_TYPE ||--o{ CERTIFICATE_REQUEST : "is type of"
    CERTIFICATE_REQUEST ||--o{ CERTIFICATE_REQUEST_LINE : "lists"
    CLASS ||--o{ CLASS_SUBJECT_SCHEDULE : "is timetabled by"
    STORE ||--o{ CLASS : "owns"
    STUDENT ||--o{ CERTIFICATE_REQUEST_LINE : "is named on"

    STUDENT {
        numeric student_number
        string student_name
        string preferred_name
    }
    STUDENT_CLASS {
        numeric student_number
        numeric original_class_number
        numeric current_class_number
        numeric current_start_date
        numeric current_end_date
    }
    CLASS {
        numeric class_number
        numeric store_number
        numeric course_unit_number
        numeric schedule_start_date
        numeric schedule_end_date
        numeric actual_start_date
        numeric actual_end_date
    }
    COURSE_UNIT {
        numeric course_unit_number
        string short_name
        numeric certificate_type
        string description
    }
    CLASS_SUBJECT_SCHEDULE {
        numeric class_number
        string day_code
        numeric subject_start_date
        numeric subject_end_date
        numeric subject_number
        numeric teacher_number
    }
    CERTIFICATE_REQUEST {
        numeric certificate_number
        numeric print_year_month
        string certificate_type
        string request_status
        numeric request_date
        numeric completion_date
        numeric request_time
        numeric requested_by_user
    }
    CERTIFICATE_REQUEST_LINE {
        numeric certificate_number
        numeric store_number
        numeric class_number
        numeric student_number
        numeric course_unit_number
        string course_unit_code
        numeric teacher_number
        numeric class_record_count
        string name_print_option
    }
```

### 2.3 Write path (what the module creates)

```mermaid
flowchart TD
    OK[All checks passed and Cmd 06 or Cmd 07 pressed] --> HN[Read highest certificate number on CERTIFICATE_REQUEST]
    HN --> HW[Write one CERTIFICATE_REQUEST header status A]
    HW --> DW[Write one CERTIFICATE_REQUEST_LINE detail]
    DW --> J{Certificate type}
    J -->|A or G| P1[Call print program SST709 with certificate number]
    J -->|F| P2[Call print program SST848CL with certificate number]
    P1 --> CL2[Screen fields cleared]
    P2 --> CL2
```

---

## 3. Entity Definitions

### 3.1 USER

The signed-in school user. The controller asks the school security program
whether this user may use function SST741 for the school user group at the
minimum level held on the menu control record. The user's internal school user
number is passed into the certificate program and written to the certificate
header as "requested by".

### 3.2 MENU_CONTROL

The single system control record. It supplies the system name, the centred
system name and the screen name shown on the certificate screen, and it carries
the user level this function requires. It is opened, read once (record 1) and
closed at start-up. The key layout of the file is Unable to determine from
source code because no key field is used by this program.

### 3.3 STUDENT (student master, extended)

Read by student number. Supplies the student name shown on the screen and the
existence test ("Student Record not exist, please check !"). The staged
definition holds the student number, the student name and the preferred name;
the preferred name is what the certificate print program uses when the request
was raised with "Cmd 06 = Accept Print in Prefered Name".

### 3.4 STUDENT_CLASS (student movement / class record)

Read by the three-part key student number, class number and class start date.
It is the authoritative proof that a particular student attended a particular
class, and its current end date is the completion date used for the certificate
and for the "class has not completed" rule. Staged fields include the original
class number, the current class number, the current start date, the current end
date and movement/transaction details.

### 3.5 CLASS (class master)

Read by class number, twice: once during the class search and again when the
request is accepted. Supplies the class's course unit number and the store
number that is written to the certificate detail line, and it is the entry point
to the class subject schedules.

### 3.6 COURSE_UNIT and COURSE_UNIT_BY_CODE

The course unit master read two ways: by internal number (to describe the
class's own course unit) and by short name (to resolve what the administrator
typed). The short-name read is the one that checks the certificate type: the
course unit's own certificate type must equal the type entered on the screen.
The short name is written to the certificate detail line as the course unit
code.

### 3.7 CLASS_SUBJECT_SCHEDULE and CLASS_SUBJECT_BY_DATE

The class's subject timetables. The module walks all subject lines of the class
to find the one whose period covers the printing month, and reads the same file
in reverse date order when no subject covers the month. Both reads supply only
the teacher number.

### 3.8 STORE

Read by the class's store number purely as a validity check. The outcome of the
check is not used in what is written; see gap G3 in the Business Rules Wiki.

### 3.9 CERTIFICATE_TYPE (code table SGUCTY)

A maintained code table rather than a file this module opens: it is read through
the shared table utilities. It gives the printed description shown beside the
certificate type field and it is the final validity test for the type. The
staged source also shows the same table being used by an unreachable "?" browse
(see gap G5).

### 3.10 SYSTEM_OPTIONS

Not opened by this module; the shared year-range utility reads the options and
returns the from-year and to-year used to police the printing month, together
with the message text shown when the year is out of range.

### 3.11 CERTIFICATE_REQUEST (certificate header, file SSTCPH)

One record per accepted entry. Fields the module writes, in business terms:
certificate number, printing year/month, certificate type, status (always "A"
when created), request date, the student's class completion date, request time
and the requesting school user number. No DDS for this file is staged, so the
full record layout, any additional maintained-by/last-changed fields and any
later status values are Unable to determine from source code.

### 3.12 CERTIFICATE_REQUEST_LINE (certificate detail, file SSTCPD)

One record per accepted entry, carrying the certificate number of its header.
Fields the module writes: store number, class number, student number, course
unit number, course unit short code, teacher number, the count of student class
records found for that student and class, and the name print option -- "P" when
printed in the preferred name, "X" when printed in the NRIC name. As with the
header, the full record layout is Unable to determine from source code; the
field above for the name print option was added by the 19 Sep 2009 change.

### 3.13 TEACHER

Not an entity this module reads. Only the teacher number from the subject
schedule is copied forward. Whether the certificate print program resolves that
number into a name, and from which file, is Unable to determine from source
code.

---

## 4. Relationship Descriptions

| Relationship | Cardinality | Business meaning |
|---|---|---|
| USER raises CERTIFICATE_REQUEST | one user, many requests | Every request carries the school user number of the person who raised it |
| STUDENT is enrolled in STUDENT_CLASS | one student, many class records | A student can appear in many classes over time; the certificate is for one of them |
| CLASS contains STUDENT_CLASS | one class, many students | A class is made up of student enrolments |
| CLASS is taught as COURSE_UNIT | many classes, one course unit | Many classes over time teach the same course unit |
| COURSE_UNIT classifies CERTIFICATE_TYPE | many course units, one type | A course unit belongs to exactly one certificate type; this drives the "Course Unit Code not exist for Certificate Type" rule |
| COURSE_UNIT is certified for CERTIFICATE_REQUEST_LINE | one course unit, many certificate lines | The same course unit is certified again and again |
| CERTIFICATE_REQUEST lists CERTIFICATE_REQUEST_LINE | one header, one or more lines | As written by this module, one acceptance creates exactly one line; whether other programs add lines to the same header is Unable to determine from source code |
| CLASS is timetabled by CLASS_SUBJECT_SCHEDULE | one class, many subject lines | Subject periods carry the teacher used on the certificate |
| STORE owns CLASS | one store, many classes | The store on the certificate line comes from the class |
| STUDENT is named on CERTIFICATE_REQUEST_LINE | one student, many lines | The line is for one student; the name itself is resolved by the print program |

---

## 5. Key Design Notes

1. **Dates are numeric, internal format year/month/day.** The screen shows
   day/month/year; conversion is done by the shared date utility every time a
   date crosses the screen boundary.
2. **The printing month is the join key of the whole module.** It must match the
   student's completion month, and it selects which subject timetable supplies
   the teacher. A wrong month therefore fails twice -- once as a rejection, once
   as a wrong teacher.
3. **The student class key is three parts.** Student number, class number and
   class start date. This is why the class search must be run before an entry can
   be accepted: the start date cannot be typed.
4. **Certificate numbers come from the data, not from a generator.** The highest
   existing number is read and one is added; there is no sequence object and no
   lock.
5. **Two alternate views of the same master.** SGMCCUL1 (course unit by short
   name) and SGMCLJL1 (class subject in reverse date order) are logical files
   over SGMCCU and SGMCLJ; in the logical model they are the same entities as
   their base tables, used for a different access path.
6. **Only inserts.** Both certificate files are write-only for this module -- no
   update, no delete, no read-back after writing.
7. **The certificate type table is shared.** The same SGUCTY table also holds the
   certificate type on every course unit master record, so a type code change is
   felt in two places at once.
8. **No teacher, printer or output entity in this module.** Everything about the
   physical certificate is downstream of the two print programs.

---

## 6. Known Gaps and Migration Notes

| Ref | Gap | Migration note |
|---|---|---|
| E1 | No DDS is staged for SSTCPH or SSTCPD, so the certificate master layout is known only from what this program writes. | Recover the record layout from the live file before designing a replacement; assume at least the fields listed in 3.11 and 3.12. |
| E2 | SST709 and SST848CL, which consume the records written here, are Not found. | The consumer contract (which fields drive which part of the certificate, and whether status is later updated) is Unable to determine from source code. |
| E3 | The name print option is a single character with values "P" and "X"; no other value is ever written. | Treat "X" as NRIC name, not as a delete or exclusion flag, when migrating. |
| E4 | The store validity check has no effect on the written data. | Either enforce it properly or drop it; keeping it as-is gives false assurance. |
| E5 | Certificate number generation is unguarded. | Replace with a real sequence or apply a lock during a rewrite. |
| E6 | The count written on the detail line counts student class records for student + class + start date, which for a single class is normally one; its intended business meaning is not documented in the source. | Confirm with the business before migrating; it is displayed as "number of certificates" in some print layouts. Unable to determine from source code. |
| E7 | SSTMTM is shared with the student movement modules; this module only reads it. | A change to the movement key (for example, allowing several start dates for the same class) breaks this module's three-part key. |
| E8 | The certificate type "?" browse implies the table browse utility can return codes one at a time; only the description lookup path is live. | If a replacement offers type selection, use a list of A / G / F with descriptions rather than reviving the dead browse. |

---

## 7. Diagram File Index

| Figure | Business content | Mermaid source in this document | Status |
|---|---|---|---|
| fig1 | Master data read by the module | section 2.1 | Mermaid only -- no image rendered in this markdown build |
| fig2 | Entity relationship diagram, logical view | section 2.2 | Mermaid only -- no image rendered in this markdown build |
| fig3 | Write path after acceptance | section 2.3 | Mermaid only -- no image rendered in this markdown build |

---

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | First Business View v2 ERD for module S669, derived from staged program source and staged DDS |
## 10. Validation Rules

| No | Rule | Message | Cursor placed on | Source lines |
|---|---|---|---|---|
| V01 | Cancel code from the security program must be 'OK' | none in this module | -- | SST741CL.CLP 21-23 |
| V02 | Cmd 02 requires a student number | 02 Student Number must not be blank ! | student number (cursor-positioning indicator 23) | RPG 110-115 |
| V03 | A class returned by the search must exist on the class master | 07 Class number is not valid. | student number, class number | RPG 131-136 |
| V04 | Certificate type must not be blank | 08 Certificate Type not valid ! | certificate type | RPG 161-165 |
| V05 | Certificate type must be A, G or F | 17 Certificate Type must be 'A','G' or 'F'. | certificate type | RPG 167-174 |
| V06 | Certificate type must exist in table SGUCTY | 08 Certificate Type not valid ! | certificate type | RPG 188-193, 374-391 |
| V07 | Printing year/month must not be zero | 11 Printing Year / Month must not be blank ! | printing month | RPG 197-200 |
| V08 | The first day of that month must be a real date (SGM525) | 04 Year/Month must be in YYYYMM format. | printing month | RPG 202-225 |
| V09 | The year must lie inside the configured range (DAT506, OPTIONX 9911 / 9912) | DAT506 text "Year MUST be within yyyy and yyyy." | printing month | RPG 227-235 |
| V10 | The same year-range check is repeated with identical inputs | as V09 | printing month | RPG 241-249 (redundant -- see O6) |
| V11 | Course unit code must not be blank | 09 Course Unit must not be blank ! | course unit code | RPG 251-254 |
| V12 | Course unit code must exist in the course unit master by short name | 01 Course Unit not exist, please check ! | course unit code | RPG 256-261 |
| V13 | The course unit's certificate type must equal the entered type | 10 Course Unit Code not exist for Certificate Type ! | course unit code | RPG 395-406 |
| V14 | Defensive re-read of the course unit inside GETDSC | 05 Course Unit selected does not exist ! | student number | RPG 407-412 |
| V15 | A student number given must exist on the student master (extended) | 06 Student Record not exist, please check ! | student number | RPG 265-274 |
| V16 | A class number may not be present without a student number | 03 Student# and Class# must not be blank ! | student number, class number | RPG 276-282 |
| V17 | The student class start date must be filled (search must have run) | 15 Student Class Start Date must not be Blank ! | certificate type, printing month, student number, class number | RPG 284-289 |
| V18 | The student class record must exist and its end date must not be zero | 16 Student Class has not completed, printing of cert not allow! | student number, class number, course unit | RPG 299-305 |
| V19 | The class course unit must equal the entered course unit | 13 Student Class and Course Code is not correct, please check! | student number, class number, course unit | RPG 307-313 |
| V20 | Printing year/month must equal the completion month of the student class | 14 Student Class CompletionDate is different from Print YYYYMM! | printing month, student number, class number | RPG 315-321 |
| V21 | An accept key (Cmd 06 / Cmd 07) must be pressed to write anything | none | -- | RPG 334-336 |
| V22 | A subject line with equal start and end dates is not usable as a teacher source | none (line skipped) | -- | RPG 462-464 |

## 11. Business Objects

| Object | Main attributes used | Lifetime in this module |
|---|---|---|
| Certificate request header | certificate number, printing year/month, certificate type, status 'A', request date, completion date, request time, requesting user | created once per accepted entry; never read back or updated |
| Certificate request line | certificate number, store, class, student, course unit number, course unit short code, teacher number, class record count, name print option | created once per accepted entry; never updated |
| Student class (enrolment) | student number, class number, start date, end date (completion date) | read only; supplies completion status and month |
| Class | class number, store, course unit, scheduled and actual dates | read only |
| Course unit | course unit number, short name, certificate type, description | read only |
| Class subject schedule | class, day, start date, end date, subject, teacher | read only |
| Certificate type | code, description | read only, through the table utilities |
| Student | student number, name, preferred name | read only; names are consumed by the print programs |
| Store | store number | read only, as a validity check whose result is unused |

## 12. Database Analysis

| File | Type | Usage in SST741 | Key used | DDS staged |
|---|---|---|---|---|
| SST741FM | Display file | EXFMT SCRN1, function keys, cursor locks | -- | yes |
| MENUCTL | Physical, read-only | Open / CHAIN record 1 / CLOSE at start-up | relative record 1 | yes (record layout staged) |
| TBLSTR | Physical, read-only (keyed) | CHAIN on the class store number | store number | yes |
| SSTMSX | Physical, read-only (keyed) | CHAIN on student number, twice | student number | yes |
| SSTCPH | Physical, read and append | SETGT *HIVAL + READP for the highest certificate number; WRITE header | certificate number | no |
| SSTCPD | Physical, append | WRITE detail line | Unable to determine from source code | no |
| SSTMTM | Physical, read-only (keyed) | CHAIN student + class + start date, twice | three-part key | yes |
| SGMCLS | Physical, read-only (keyed) | CHAIN class number, three times | class number | yes |
| SGMCLJ | Physical, read-only (keyed) | SETLL + READE loop over the class's subject lines | class number | yes |
| SGMCLJL1 (renamed LASTSC) | Logical over SGMCLJ, dates descending | CHAIN fallback for the last subject | class number, end date, start date | yes |
| SGMCCU | Physical, read-only (keyed) | CHAIN the class's course unit number | course unit number | yes (originally commented at line 36, re-enabled at line 44) |
| SGMCCUL1 (renamed LOGL1) | Logical over SGMCCU keyed by short name | CHAIN the typed course unit code, twice | course unit short name | yes |
| OPTIONX | Physical | Read by DAT506, not by this program | control values 9911 / 9912 | no |
| SGUCTY | Code table | Read by TBLF03 / TBLF04 | table name + code | no |

Fields written to SSTCPH: SCPNUM, SCPBYM, SCPTYP, SCPSTS, SCPDTE, SCPYMD,
SCPTIM, SCPBID. Fields written to SSTCPD: SCPSTR, SCPCLS, SCPSTD, SCPCUN,
SCPCOD, SCPTCH, SCPCNT, SCPPNM. The remaining fields of both records, if any,
are left at their compile-time defaults; the complete layout is Unable to
determine from source code because no DDS is staged for either file.

## 13. Data Flow

| Input | Source | Transformation | Output |
|---|---|---|---|
| School user number | SST741CL from SGM580 | passed unchanged as the only program parameter | certificate header requested-by field |
| Student number | typed | used as key for the student master and for the class search | certificate detail student number |
| Class number, class start date | SST604 | start date converted YMD to DMY for display, kept as YYYYMMDD internally | certificate detail class number |
| Certificate type | typed | description looked up in SGUCTY | certificate header type; selects the print program |
| Printing year/month | typed | expanded to the first day of the month, validated, compared with the completion month | certificate header printing month; selects the teacher |
| Course unit code | typed or defaulted from the class | resolved to the course unit master record | certificate detail course unit number and short code |
| Completion date | SSTMTM end date | left 6 digits taken as the completion month | certificate header completion date; compared with the printing month |
| Store number | SGMCLS | validity checked against TBLSTR (result unused) | certificate detail store number |
| Teacher number | SGMCLJ or SGMCLJL1 | subject period converted from YYYYMMDD to YYYYMM and compared with the printing month | certificate detail teacher number |
| Name print option | Cmd 06 / Cmd 07 | mapped to 'P' or 'X' | certificate detail name print option |
| Certificate number | SSTCPH highest number | plus one | certificate header and detail; passed to the print program |

## 14. User Interface Analysis

Schematic reconstruction from the display file row and column positions (the
screen is 24 rows by 80 columns):

```
SST741      <system name, centred, white>                    Date.: dd/mm/yyyy
    Interactive Student Certificate Printing                 Time.: hhmmss

    Certificate Type..: X  <type description, pink>
    Printing YYYYMM...: 000000
    Course Unit Code..: <code>          <course unit number, zero-suppressed>
    Student Number....: 00000000        <student name>
    Class Number......: 00000000        <class course unit short code, blue>
    Student Start Date: dd/mm/yyyy

    <error message, red, highlighted, 60 characters>
    <screen name from the menu control record>
    Cmd 01 = Return                      Cmd 07 = Accept Print in NRIC Name  (red)
    Cmd 02 = Srch Student Class          Cmd 06 = Accept Print in Prefered Name (pink)
```

| Field | Type | Attribute | Notes |
|---|---|---|---|
| Certificate Type | 1 alphabetic, input | cursor indicator 21 | single character A, G or F |
| Certificate Type description | 35 alphabetic, output | pink | filled from the certificate type table |
| Printing YYYYMM | 6 numeric, input | zero-suppressed, cursor indicator 22 | year and month of completion |
| Course Unit Code | 8 alphabetic, input | cursor indicator 25 | short code, defaulted by the class search |
| Course unit number | 6 numeric, output | zero-suppressed | internal number of the resolved course unit |
| Student Number | 8 numeric, input | zero-suppressed, cursor indicator 23 | the only mandatory typed field |
| Student Name | 40 alphabetic, output | -- | from the student master (extended) |
| Class Number | 8 numeric, input | zero-suppressed, cursor indicator 24 | normally filled by the search |
| Class course unit short code | 8 alphabetic, output | blue | shows what the class really teaches |
| Student Start Date | 8 numeric, output | day/month/year edit words | cannot be typed -- forces the search |
| Error message | 60 alphabetic, output | highlighted red | one message at a time |

Usability observations: the accept keys are the only coloured keys and are
deliberately different colours (pink preferred name, red NRIC name); the class
number being typeable invites a user to key a class directly, which then fails on
the blank start date rather than being prevented; the display file carries the
PRINT keyword, allowing a printable screen image, but the program never sets the
print-request indicators, so no spooled screen image is produced.

The error behaviour is a visual cue rather than a lock: each input field carries
a reverse-image and a cursor-placement attribute, so a rejected entry highlights
the field and puts the cursor in it, but the administrator can still move
elsewhere on the screen. The cursor-positioning indicators are cleared at the top
of every loop, so nothing stays highlighted once the entry is corrected.

## 15. Reports

The module produces no listing and no spooled file of its own. It creates
certificate request records and hands over to the certificate print programs,
whose output (certificate form, copies, destination, queue) is Unable to
determine from source code because neither SST709 nor SST848CL nor any printer
file is staged.

| Report | Produced by | Status |
|---|---|---|
| Individual student certificate (types A, G) | SST709 | Not found -- Unable to determine from source code |
| Individual student certificate (type F) | SST848CL | Not found -- Unable to determine from source code |
| Printable screen image | SST741FM PRINT keyword | available on the file but never requested by the program |

## 16. External Interfaces

| Called program | Interface | Purpose |
|---|---|---|
| SGM580 | user group 'SCH', user profile, minimum level 1, out user number, out user level, program name 'SST741', out cancel code, out store number, out special level | School authorisation and user-number lookup |
| DATE10 | returns today's date with century | screen date |
| DAT507 | date in, in format, out format, date out | date format conversion (YMD / DMY), four call sites |
| SST604 | student number in/out, class number out, class start date out, mode flag 'I' | find the student's most recent class |
| SGM525 | date DDMMYYYY in, error flag out | calendar validity of the printing month |
| DAT506 | date DDMMYYYY in, error flag out, 34-character message out | year inside the configured range held in OPTIONX values 9911 and 9912 |
| TBLF03 | table name 6, code out 6 | code-table browse; unreachable in this module |
| TBLF04 | table name 'SGUCTY', code in, description out 35, found flag out | certificate type description |
| SST709 | certificate number 8,0 | print certificate for types A and G |
| SST848CL | certificate number 8,0 | print certificate for type F |

There are no outbound data queues, no OPM service programs, no SQL, no
Open Format and no network interfaces.

## 17. Error Handling

- All validation errors are user-facing: one 60-character message on the red
  error line, the message taken from the program's own message table, and a
  cursor-positioning indicator that puts the cursor back on the offending field.
- Cursor-positioning indicators 21-26 are cleared at the top of every loop iteration, so
  no field stays flagged after a corrected entry.
- Database reads use return indicators (85, 86, 87, 88, 89, 96, 97, 98, 99) to
  drive the not-found branches; the reads on SSTCPH, SSTCPD, SGMCLJ and the two
  logical files are not protected by error indicators, so an I/O failure (record
  length change, file damaged, authority problem) dumps the job rather than
  showing a message.
- The DAT506 utility writes its own message directly into the module's message
  field, so an out-of-range year shows the utility text rather than one of the
  module's 18 messages.
- The result of the print program call is never tested. There is no feedback
  mechanism, no status update and no retry.
- There is no commit control: if the header write succeeded and the detail write
  failed, the header remains.

## 18. Security

| Aspect | Position |
|---|---|
| Entry control | Only through the school security program SGM580, user group 'SCH', minimum level 1, function name 'SST741', evaluated once at start-up |
| Data-level control | None: any user who reaches the screen may raise a request for any student in any store |
| Store restriction | The security program returns a store number, but this module ignores it: no store filter is applied to student, class or course unit reads |
| Segregation of duties | None. The same key both validates and commits; there is no supervisor approval step, although the "validate only" behaviour of the Enter key allows a visual second check |
| Audit | The certificate header records the requesting user number, the date and the time -- this is the only audit trail the module creates |
| Sensitive data | Student names and the preferred name are displayed in clear text; the screen is a normal 5250 screen with no masking and the PRINT keyword would allow a spooled screen image if a user requested one |

## 19. Program Call Hierarchy

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SST741CL controller]
    CLP --> SGM580[SGM580 school authorisation]
    CLP --> RPG[SST741 certificate entry program]
    RPG --> MENUCTL[MENUCTL control record]
    RPG --> DATE10[DATE10 system date]
    RPG --> DAT507[DAT507 date format conversion]
    RPG --> SST604[SST604 student class enquiry]
    RPG --> SGM525[SGM525 date validity check]
    RPG --> DAT506[DAT506 year range check]
    RPG --> TBLF04[TBLF04 table description lookup]
    RPG --> TBLF03[TBLF03 table code browse - unreachable]
    RPG --> SST709[SST709 print certificate types A and G]
    RPG --> SST848[SST848CL print certificate type F]
    DAT506 --> OPTIONX[OPTIONX system options]
    TBLF04 --> SGUCTY[SGUCTY certificate type table]
```

## 20. Component Dependency Diagram

```mermaid
flowchart TD
    U[Administrator] --> FM[SST741FM display file]
    FM --> P[SST741 program]
    P --> A1[MENUCTL]
    P --> A2[SSTMSX student master]
    P --> A3[SSTMTM student class]
    P --> A4[SGMCLS class master]
    P --> A5[SGMCCU and SGMCCUL1 course unit]
    P --> A6[SGMCLJ and SGMCLJL1 class subject]
    P --> A7[TBLSTR store master]
    P --> W1[SSTCPH certificate header]
    P --> W2[SSTCPD certificate detail]
    P --> C1[SST604 class search]
    P --> C2[shared date utilities DATE10 DAT507 SGM525 DAT506]
    P --> C3[TBLF04 table utility]
    P --> C4[SST709 and SST848CL print programs]
    C2 --> O1[OPTIONX options]
    C3 --> O2[SGUCTY certificate type table]
```

## 21. Logical Architecture

| Layer | Components | Comment |
|---|---|---|
| Presentation | SST741FM single 24x80 screen, function keys, colour and cursor-positioning indicators | No subfile, no paging, no second screen |
| Application / control | SST741CL (access gate, launch) and the main loop of SST741 | One interactive session equals one program call; no state is kept between sessions |
| Domain logic | the validation chain, the teacher-selection rules, the certificate numbering rule | All in-line in one program; no shared business service |
| Data access | direct OPM file I/O against twelve files, two alternate-key logical files | No journaling or locking is requested by this program |
| Integration | ten program calls, of which four are shared utilities and two are print hand-overs | Synchronous, in-job, no queue |
| Downstream | SST709 and SST848CL | Source Not found |

The module is a single-program monolith in the classic OPM style: presentation,
validation, numbering and hand-over all live in one 539-line program with four
subroutines.

## 22. Diagram Index

| Figure | Section | Content |
|---|---|---|
| Process flow | 5.2 | End-to-end from menu selection to cleared screen |
| Decision coverage | 6 | Condition / true / false table |
| State transitions | 7 | Screen states and write states |
| Master data read diagram | 9A, ERD section 2.1 | What the module reads and calls |
| Entity relationship diagram | 9A, ERD section 2.2 | Logical entities and attributes |
| Write path diagram | 9A, ERD section 2.3 | Header and detail creation and the print hand-over |
| Program call hierarchy | 19 | Controller, program and every called program |
| Component dependency | 20 | Files and services by layer |

No image files are produced in this markdown build; the mermaid source above is
the deliverable and can be rendered later with mermaid.ink using the standard
rules (no question marks or parentheses inside labels).

## 23. Technical Observations

| Ref | Observation |
|---|---|
| O1 | Staged SST741.RPG is 23,926 bytes, 539 lines, CRLF line endings, no byte-order mark. It contains 65 bytes above decimal 127, exactly one on each of 65 lines: at column 5 (the last position of the sequence-number area) on lines 1-31, 48, 49, 50, 52, 59, 73, 106, 158, 159, 160, 166, 175, 194, 196, 215, 226, 237, 239, 240, 371, 372, 373, 392, 393, 394, 415, 416, 417, 509, 510, 511 and 516, and at column 1 on lines 96 and 368, which are the START and END tag lines. Every affected position is inside the sequence-number area, which OPM ignores, so no factor, operation code or result field is touched and the documented behaviour is unaffected. They are rendered as "?" in Appendix B so this document stays pure ASCII. |
| O2 | Column 7 census: 143 comment lines ('*' in column 7) and zero continuation lines ('-' in column 7). Every other mark in columns 1-6 (for example '03099', '09099' and the '|' debug marks) sits on lines whose column 7 is blank and is therefore ACTIVE code, not a comment. |
| O3 | Lines 139-140 are commented out (C***). The active pair that replaced them, lines 141-142, carries the '|' mark in the sequence-number area and clears / fills the class course unit short code. |
| O4 | SGMCCU is declared twice: line 36 is commented out ('F*GMCCU') and line 44, prefixed '03099', is the active declaration. Line 44 is real code; the file is in use. |
| O5 | Lines 334-336 are the 090919 accept gate. Line 334 ('03099C**NKG GOTO START') is commented out. Line 335 is active but carries only condition indicators ('NKF', not Cmd 06) with no operation code; line 336 is active, carries 'A' in column 7 (not a valid position-7 entry) with indicators 'NNKG' and the operation GOTO START. The business intent, confirmed by the 090919 change note, is "if neither Cmd 06 nor Cmd 07 was pressed, redisplay without writing". Whether the OPM compiler treats the pair as one statement is Unable to determine from source code. |
| O6 | The DAT506 year-range call is made twice with identical parameters and no change in between (lines 228-235 and 242-249, the second under the comment "Validate Year and month TOOM"). The second call is redundant. |
| O7 | The certificate type "?" browse (lines 176-187, TBLF03) can never run: line 167 already rejects any type that is not A, G or F, and '?' fails that test first. Dead code. |
| O8 | Unused items: the system data structure fields QPROG, QPARMS, QJOBN, QUSER (lines 55-58); the current month field CURYM (line 87); the store lookup result SNUM (lines 452-454) -- the store on the detail line comes from the class master instead; the teacher name field TNAME (line 489), which is cleared but never written. |
| O9 | Certificate numbering is SETGT *HIVAL, READP and add one (lines 421-424) with no lock, no OCCUR and no duplicate-key protection on the write. Two simultaneous acceptances can obtain the same certificate number. |
| O10 | The header is written only when the "first request" flag is blank (line 420), and that flag is cleared at the end of every accepted entry (line 352) -- so exactly one header plus one detail line is created per acceptance, even though the detail write sits inside a read loop over the student class record. |
| O11 | Message 12 is defined in the message table (line 532) but no ERR,12 reference exists anywhere in the program. It is retired text superseded by message 16. |
| O12 | The line beginning the message table (line 520) contains only '**' with column 7 blank; it is a stray artifact between the O-spec banner and the first message. |
| O13 | The class start date is converted from YMD to DMY twice for display (lines 145-151 and 291-297) and the student class key date is re-derived from SSMCSD before writing (lines 323-329, 323 assigns SDATE). The same conversion is therefore performed three times per acceptance. |
| O14 | The 2010 change from the class's scheduled end date to the student's own end date is visible in the source: line 430 writes SSMCED to the header completion date and line 431 keeps the superseded 'Z-ADDSCLAED SCPYMD' as a comment. |
| O15 | The display file has the PRINT keyword (line 5) but the program never sets the print indicators, so the printable-screen capability is configured and unused. |
| O16 | The class number field is an input field while the class start date is output only. The design intends the search to be mandatory, and the "start date must not be blank" rule (message 15) is what actually enforces it. |
| O17 | SST604 is called with mode flag 'I'. The staged SST604 source shows mode 'M' allows the student number to be changed, 'S' selects another path and the selection return happens when the flag is not 'M'; 'I' is therefore the "pick a class for this student" mode, and no message is returned to SST741 when nothing is found -- which is the root cause of gap G1. |

## Appendix A: Dependency Inventory

| Dependency | Kind | Availability | Where confirmed |
|---|---|---|---|
| SST741CL | CL controller (this module) | Available | 01_SOURCE_FILE\SST741CL_Individual_Student_Cert_Printing\SST741CL.CLP |
| SST741 | RPG program (this module) | Available | 01_SOURCE_FILE\SST741CL_Individual_Student_Cert_Printing\SST741.RPG |
| SST741FM | Display file (this module) | Available | 01_SOURCE_FILE\SST741CL_Individual_Student_Cert_Printing\SST741FM.DSPF |
| SGM580 | Program, school authorisation | Available (CTLSRC family; staged with real content) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM580.rpg, SGM580FM.dspf |
| DATE10 | Program, system date | Available (CTLSRC) | 01_SOURCE_FILE\_SUBPROGRAMS\DATE10.rpg |
| DAT507 | Program, date format conversion | Available (CTLSRC) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg |
| SGM525 | Program, date validity | Available (staged with real content) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg |
| DAT506 | Program, year range check | Available (staged with real content) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg |
| TBLF03 | Program, code table browse | Available (MMSRC) | 01_SOURCE_FILE\_SUBPROGRAMS\TBLF03.rpg |
| TBLF04 | Program, code table description | Available (MMSRC) | 01_SOURCE_FILE\_SUBPROGRAMS\TBLF04.rpg |
| SST604 | Program, student class enquiry | Available (staged with real content, 49,948 bytes) | 01_SOURCE_FILE\SST604_Student_Class_Enquiry\SST604.rpg |
| SST709 | Program, certificate print for types A and G | Not found | searched 01_SOURCE_FILE recursively and _SUBPROGRAMS inventory |
| SST848CL | Program, certificate print for type F | Not found | searched 01_SOURCE_FILE recursively and _SUBPROGRAMS inventory |
| SST708CL | Program, superseded certificate print (commented out) | Not found | searched 01_SOURCE_FILE recursively |
| MENUCTL | File, system control record | Available (record layout staged) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| SSTMSX | File, student master extended | Available (record layout staged) | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\SSTMSX.pf |
| SSTMTM | File, student class / movement | Available (record layout staged) | 01_SOURCE_FILE\_SUBPROGRAMS\SSTMTM.pf |
| SGMCLS | File, class master | Available (record layout staged) | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCLS.pf |
| SGMCCU | File, course unit master | Available (record layout staged) | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCU.pf |
| SGMCCUL1 | File, course unit by short name | Available (record layout staged) | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCUL1.lf |
| SGMCLJ | File, class subject | Available (record layout staged) | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCLJ.pf |
| SGMCLJL1 | File, class subject by date | Available (record layout staged) | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCLJL1.lf |
| TBLSTR | File, store master | Available (record layout staged) | 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf |
| SSTCPH | File, certificate header | Not found (record layout unknown) | searched 01_SOURCE_FILE recursively |
| SSTCPD | File, certificate detail | Not found (record layout unknown) | searched 01_SOURCE_FILE recursively |
| OPTIONX | File, system options (used by DAT506) | Not found | searched 01_SOURCE_FILE recursively |
| SGUCTY | Code table (used by TBLF03 / TBLF04) | Not found | searched 01_SOURCE_FILE recursively |

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Bytes | Staged path |
|---|---|---|---|
| SST741CL.CLP | 31 | 1655 | 01_SOURCE_FILE\SST741CL_Individual_Student_Cert_Printing\SST741CL.CLP |
| SST741.RPG | 539 | 23926 | 01_SOURCE_FILE\SST741CL_Individual_Student_Cert_Printing\SST741.RPG |
| SST741FM.DSPF | 74 | 4231 | 01_SOURCE_FILE\SST741CL_Individual_Student_Cert_Printing\SST741FM.DSPF |

### B.2 Reproduction Notes

- The listings below are the complete staged files, reproduced line for line.
- Fixed-format columns are preserved; a monospaced font is required to read the
  RPG and DDS columns correctly.
- The staged RPG contains 65 bytes above decimal 127 (migration corruption), one on
  each of 65 lines and always inside the sequence-number area in columns 1-5, which
  OPM ignores. Those bytes appear as "?" here so that this document stays pure
  ASCII; no character inside a factor, operation code or result field is affected.
- Marks in columns 1-5 such as 03099 and 09099, and the "|" debug marks in the
  sequence-number area, are change markers left by the programmers. They do NOT
  comment a line out: only "*" in column 7 comments a line out in OPM RPG.
- The staged files use CRLF line endings; the listings here are shown as plain lines.

### B.3 SST741CL.CLP (31 lines)

```text
/*===================================================================*/
             PGM

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST741')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Business Table                                                  */
/*===================================================================*/

             CALL       PGM(SST741) PARM(&INNBR)

 END:        ENDPGM
```


### B.4 SST741.RPG (539 lines)

```text
    ?H*****************************************************************
    ?H*  PROGRAM NAME  :  SST741                                      *
    ?H*  DESCRIPTION   :  Interactive Student Certificate Printing    *
    ?H*  DATE WRITTEN  :  22/04/2005                                  *
    ?H*  WRITTEN BY    :  TeeCH                                       *
    ?H*-------------------------------------------------------------- *
    ?H*  Modified Date : 25 Sept 2007                                 *
    ?H*  Modified By   : TeeCH                                        *
    ?H*  Description   : To retrieve records with std#,cls# and Class *
    ?H*                  start date to avoid record with same Cls#.   *
    ?H*--------------------------------------------------------------*
    ?H* Modified On  : 26 Feb 2008                                   *
    ?H* Modified By  : TeeCH                                         *
    ?H* Description  : Compile due to new field added in SSTMSX      *
    ?H*--------------------------------------------------------------*
    ?H* Modified On  : 09 Sep 2010                                   *
    ?H* Modified By  : TeeCH                                         *
    ?H* Description  : As this is interactive printing, the student  *
    ?H*                course COMPLETION date will take student      *
    ?H*                actual end date instead of class actual end   *
    ?H*                date.                                         *
    ?H*--------------------------------------------------------------*
    ?H* Modified On  : 02 Nov 2010                                   *
    ?H* Modified By  : TeeCH                                         *
    ?H* Description  : Not allow printing of certificate if student  *
    ?H*                class is not COMPLETED.                       *
    ?H*--------------------------------------------------------------*
    ?H* Date    Name   Description                                   *
    ?H* 030919  TAYLH  Allow to print by NRIC or Prefered Name       *
    ?H* 090919  TAYLH  Add field to SSTCPD                           *
    ?H*****************************************************************
     FSST741FMCF  E                    WORKSTN
     FMENUCTL IF  E                    DISK                           UC
     FTBLSTR  IF  E           K        DISK
     FSSTMSX  IF  E           K        DISK
     F*GMCCU  IF  E           K        DISK
     FSSTCPH  IF  E           K        DISK                      A
     FSSTCPD  O   E           K        DISK                      A
     FSSTMTM  IF  E           K        DISK
     FSGMCLS  IF  E           K        DISK
     FSGMCLJ  IF  E           K        DISK
     FSGMCLJL1IF  E           K        DISK
     F            RSGMCLJ                           KRENAMELASTSC
03099FSGMCCU  IF  E           K        DISK
     FSGMCCUL1IF  E           K        DISK
     F            RSGMCCU                           KRENAMELOGL1
     C*
    ?F*****************************************************************
    ?F******Calculation Specifications*********************************
    ?F*****************************************************************
     E                    ERR     1  20 60               ERROR MESSAGE
    ?E*******************************************************
     I           SDS
     I*           PROGRAM DATA STRUCTURE
     I                                     *PROGRAM QPROG                 Screen
     I                                     *PARMS   QPARMS                Number
     I                                      244 253 QJOBN                 System
     I                                      254 263 QUSER                 System
    ?I** DATE - YYYYMMDD
     I            DS
     I                                        1   80TEMDAT
     I                                        1   60TEMMM
     I                                        7   80TEMDD
     I*=====================================================================
     C*
     C           *ENTRY    PLIST
     C                     PARM           INNUMB  50
     C*
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
     C*
    ?C* Get the screen system date with the century inclusive
     C*
     C                     CALL 'DATE10'
     C                     PARM           SYSDAT           With Century
     C*
     C                     TIME           TTIME   60
     C*
     C                     CALL 'DAT507'
     C                     PARM SYSDAT    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CURDTE  80       System Date
     C*
     C                     MOVELCURDTE    CURYM   60
03099C                     MOVEL*BLANK    CERTXT
03099C                     MOVELERR,18    CERTXT
     C*
     C           KEYSST    KLIST
     C                     KFLD           STD#
     C                     KFLD           CLS#
     C                     KFLD           CDTE
     C*
?    C           START     TAG
     C                     EXFMTSCRN1
     C                     MOVEA'000000'  *IN,21
     C                     MOVEL*BLANKS   ERROR  60
     C*
     C   KA                DO
     C*
     C                     GOTO END
     C                     ENDDO                           KA
     C*
    ?C*Cmd 02 = Search Student Class
     C*
     C   KB                DO
     C*
     C           STD#      IFEQ *ZERO
     C                     MOVEL*BLANK    SNAME
     C                     MOVELERR,02    ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDIF
     C*
     C                     MOVEL'I'       FLG     1
     C                     Z-ADD0         CLS#    80
     C                     Z-ADD0         CDTE    80
     C*
     C                     CALL 'SST604'
     C                     PARM           STD#
     C                     PARM           CLS#
     C                     PARM           CDTE
     C                     PARM           FLG
     C*
     C           CLS#      IFNE 0
     C                     MOVEL*BLANKS   SNAME
     C           STD#      CHAINSSTMSX               96
     C  N96                MOVELSSNAME    SNAME
     C           CLS#      CHAINSGMCLS               89
     C   89                DO
     C                     MOVELERR,7     ERROR
     C                     SETON                     2324
     C                     GOTO START
     C                     ENDDO
     C  N89                DO
03099C           SGUNUM    CHAINSGMCCU               88
  |  C***        CUNIT     CHAINLOGL1                88
  |  C***88                MOVEL*BLANKS   SGUSNM
  |  C   88                MOVEL*BLANKS   CRSUNT
  |  C  N88                MOVELSGUSNM    CRSUNT
03099C  N88                MOVELSGUSNM    CUNIT
     C*
     C                     CALL 'DAT507'
     C                     PARM CDTE      INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CURDTX  80       System Date
     C                     Z-ADDCURDTX    RDATE
     C*
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C*
     C                     ENDDO
    ?C*
    ?C*  Validate Certificate Type
    ?C*
     C           CTYPE     IFEQ *BLANK
     C                     MOVELERR,8     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
    ?C*
03099C           CTYPE     IFNE 'A'
  |  C           CTYPE     ANDNE'G'
  |  C           CTYPE     ANDNE'F'
  |  C                     MOVEL*BLANK    CERTXT
  |  C                     MOVELERR,17    ERROR
  |  C                     SETON                     21
  |  C                     GOTO START
03099C                     ENDIF
    ?C*
     C           CTYPE     IFEQ '?'
     C                     MOVEL'SGUCTY'  TBLNAM
     C                     MOVEL*BLANKS   TBLVAL
     C                     CALL 'TBLF03'
     C                     PARM           TBLNAM  6
     C                     PARM           TBLVAL  6
     C           TBLVAL    IFNE *BLANK
     C                     MOVELTBLVAL    CTYPE
     C                     ELSE
     C                     MOVEL*BLANK    CTYPE
     C                     ENDIF
     C                     ENDIF
     C                     EXSR GETTYP
     C           TBLYN     IFNE 'Y'
     C                     MOVELERR,8     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
    ?C*
     C** Validate Year and month FROM
    ?C*
     C           CYYMM     IFEQ *ZERO
     C                     MOVELERR,11    ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ELSE
     C                     Z-ADD0         TEMDAT
     C                     Z-ADD0         TEMMM
     C                     Z-ADD0         TEMDD
     C                     Z-ADDCYYMM     TEMMM
     C                     Z-ADD01        TEMDD
     C                     Z-ADDTEMDAT    XYYMM   80        YMD
     C                     Z-ADD0         ZYYMM   80        DMY
     C                     CALL 'DAT507'
     C                     PARM XYYMM     INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C           ZYYMM     PARM           OTDATE  80        DMY
     C*
    ?C*  In valid DDMMYYYY format
     C*
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'SGM525'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C           ERRFDT    IFEQ 'Y'
     C                     MOVELERR,4     ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDIF
    ?C*in valid year range
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     22
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF                           WFRMTH<>0
    ?C*
     C** Validate Year and month TOOM
    ?C*  in valid year range
    ?C*
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     22
     C                     GOTO START
     C                     ENDIF
     C*
     C           CUNIT     IFEQ *BLANKS
     C                     MOVELERR,9     ERROR
     C                     SETON                     25
     C                     GOTO START
     C                     ELSE
     C           CUNIT     CHAINLOGL1                97
     C   97                DO
     C                     MOVELERR,01    ERROR
     C                     SETON                     25
     C                     GOTO START
     C                     ENDDO
     C                     EXSR GETDSC
     C                     ENDIF
     C*
     C           STD#      IFNE 0
     C                     MOVEL*BLANKS   SNAME
     C           STD#      CHAINSSTMSX               98
     C  N98                MOVELSSNAME    SNAME
     C   98                DO
     C                     MOVELERR,6     ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C*
     C           STD#      IFEQ 0
     C           CLS#      ANDNE0
     C                     MOVEL*BLANKS   SNAME
     C                     MOVELERR,03    ERROR
     C                     SETON                     2324
     C                     GOTO START
     C                     ENDIF
     C*
     C           RDATE     IFEQ 0
     C                     MOVELERR,15    ERROR
     C                     SETON                     212223
     C                     SETON                     24
     C                     GOTO START
     C                     ENDIF
     C*
     C                     CALL 'DAT507'
     C                     PARM CDTE      INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CURDTX  80       System Date
     C                     Z-ADDCURDTX    RDATE
     C*
     C           KEYSST    CHAINSSTMTM               87
     C  N87                DO
     C           SSMCED    IFEQ 0
     C                     MOVELERR,16    ERROR
     C                     SETON                     232425
     C                     GOTO START
     C                     ENDIF
     C*
     C           CLS#      CHAINSGMCLS               85
     C  N85                DO
     C           SGUNUM    IFNE UNIT#
     C                     MOVELERR,13    ERROR
     C                     SETON                     232425
     C                     GOTO START
     C                     ENDIF
     C*
     C                     MOVELSSMCED    EDATE   60
     C*
     C           CYYMM     IFNE EDATE
     C                     MOVELERR,14    ERROR
     C                     SETON                     222324
     C                     GOTO START
     C                     ENDIF
     C*
     C                     Z-ADDSSMCSD    SDATE   80
     C                     CALL 'DAT507'
     C                     PARM SSMCSD    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    RDATE
     C*
     C                     ENDDO
     C                     ENDDO
     C*
03099C**NKG                GOTO START
  |  C  NKF
03099CANNKG                GOTO START
     C*
     C                     EXSR WRTREC
     C*
09099C           SCPTYP    IFEQ 'A'
  |  C           SCPTYP    OREQ 'G'
  |  C                     CALL 'SST709'
  |  C                     PARM           B#      80
  |  C***                  CALL 'SST708CL'
  |  C***                  PARM           B#      80
  |  C                     ENDIF
  |  C           SCPTYP    IFEQ 'F'
  |  C                     CALL 'SST848CL'
  |  C                     PARM           B#      80
09099C                     ENDIF
     C*
     C                     MOVEL*BLANKS   FIRST
     C                     MOVEL*BLANKS   CTYPE
     C                     MOVEL*BLANKS   CERTXT
     C                     MOVEL*BLANKS   CUNIT
     C                     MOVEL*BLANKS   SGUSNM
03099C                     MOVEL*BLANKS   CRSUNT
     C                     MOVEL*BLANKS   SNAME
     C                     Z-ADD0         CYYMM
     C                     Z-ADD0         STD#
     C                     Z-ADD0         CLS#
     C                     Z-ADD0         RDATE
     C                     Z-ADD0         SGUNUM
     C                     Z-ADD0         CERT#
     C*                                                                -----
     C                     GOTO START
     C*                                                                -----
?    C           END       TAG
     C                     SETON                     LR
     C                     RETRN
    ?C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
    ?C** Get Student/payer type description                          **
    ?C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C           GETTYP    BEGSR
     C                     MOVEL*BLANK    TBLYN
     C                     MOVEL*BLANK    TBLVAL
     C                     MOVEL*BLANK    TBLDSC
     C                     MOVELCTYPE     TBLVAL
     C                     CALL 'TBLF04'
     C                     PARM 'SGUCTY'  TBLNAM
     C                     PARM           TBLVAL
     C                     PARM           TBLDSC 35
     C                     PARM           TBLYN   1
     C*
     C           TBLYN     IFEQ 'Y'
     C                     MOVELTBLDSC    CERTXT
     C                     ELSE
     C                     MOVEL*BLANK    CERTXT
     C                     ENDIF
     C*
     C                     ENDSR
    ?C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
    ?C** Get Item Description                                        **
    ?C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C           GETDSC    BEGSR
     C*
     C           CUNIT     CHAINLOGL1                99
     C  N99                DO
     C           SGUCTY    IFEQ CTYPE
     C                     Z-ADDSGUNUM    UNIT#   60
     C                     ELSE
     C                     MOVELERR,10    ERROR
     C                     SETON                     25
     C                     GOTO START
     C                     ENDIF
     C                     ENDDO
     C*
     C   99                DO
     C                     MOVELERR,5     ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDDO
     C*
     C                     ENDSR
    ?C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
    ?C** Insert records to Certificate Header/Detail                 **
    ?C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C           WRTREC    BEGSR
     C*
     C           FIRST     IFEQ *BLANK
     C           *HIVAL    SETGTSSTCPH
     C                     READPSSTCPH              N    56
     C   56                Z-ADD1         SCPNUM
     C  N56      SCPNUM    ADD  1         SCPNUM
     C                     Z-ADDCYYMM     SCPBYM
     C                     MOVELCTYPE     SCPTYP
     C                     MOVEL'Y'       FIRST   1
     C                     MOVEL'A'       SCPSTS
     C                     Z-ADDCURDTE    SCPDTE
     C                     Z-ADDSSMCED    SCPYMD
     C*                    Z-ADDSCLAED    SCPYMD
     C                     TIME           SCPTIM
     C                     Z-ADDINNUMB    SCPBID
     C                     WRITERSSTCPH
     C                     ENDIF
     C*
     C           SSTCLS    KLIST
     C                     KFLD           STD#
     C                     KFLD           CLS#
     C                     KFLD           SDATE
     C*
     C*Create detail records
     C*
     C                     Z-ADD0         CERT#
     C           SSTCLS    CHAINSSTMTM               86
     C  N86                DO
     C*
     C           CERT#     ADD  1         CERT#   80
     C*
     C           CLS#      CHAINSGMCLS               99
     C  N99                DO
     C                     Z-ADDSTRNUM    SNUM    30
     C           STRNUM    CHAINTBLSTR               89
     C   89                Z-ADD0         SNUM
     C           CLS#      SETLLSGMCLJ
     C           SUBJEC    TAG
     C           CLS#      READESGMCLJ                   98
     C           *IN,98    DOWEQ'0'
     C*
     C*Skip record when Startdte=Enddte
     C*
     C           SCJSDT    IFEQ SCJEDT
     C                     GOTO SUBJEC
     C                     ENDIF
     C*
     C           SCJEDT    IFEQ 0
     C                     Z-ADD999999999 SCJEDT
     C                     ENDIF
     C*
     C                     EXSR CONDTE
     C*
     C           CYYMM     IFGE XCJSDT
     C           CYYMM     ANDLEXCJEDT
     C                     Z-ADDSCJTCH    TCHNUM  50
     C                     GOTO NEXT
     C                     ELSE
     C                     GOTO SUBJEC
     C                     ENDIF
     C                     ENDDO
     C                     ENDDO                           END OF SGMCLS
     C*
     C*Not found, get last schedule
     C*
     C           CLS#      CHAINLASTSC               89
     C  N89                Z-ADDSCJTCH    TCHNUM  50
     C  N89                GOTO NEXT
     C   89                DO
     C                     Z-ADD0         TCHNUM
     C                     MOVEL*BLANK    TNAME  40
     C                     ENDDO
     C*
     C           NEXT      TAG
     C*
     C                     Z-ADDSTRNUM    SCPSTR
     C                     Z-ADDCLS#      SCPCLS
     C                     Z-ADDSSNUMB    SCPSTD
     C                     Z-ADDSGUNUM    SCPCUN
     C                     MOVELSGUSNM    SCPCOD
     C                     Z-ADDTCHNUM    SCPTCH
     C                     Z-ADDCERT#     SCPCNT
09099C   KF                MOVEL'P'       SCPPNM
09099C   KG                MOVEL'X'       SCPPNM
     C                     WRITERSSTCPD
     C                     ENDDO
     C*
     C                     Z-ADDSCPNUM    B#      80
     C*
     C                     ENDSR
    ?C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
    ?C* To convert pay item YYYYMM to YYYYMMDD
    ?C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C           CONDTE    BEGSR
     C           SCJSDT    DIV  100       XCJSDT  60
     C           SCJEDT    DIV  100       XCJEDT  60
     C                     ENDSR
    ?C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C*
     O* T A B L E S
     O*=====================================================================
**
          Course Unit not exist, please check !             01
              Student Number must not be blank !            02
          Student# and Class# must not be blank !           03
         Year/Month must be in YYYYMM format.               04
           Course Unit selected does not exist !            05
             Student Record not exist, please check !       06
            Class number is not valid.                      07
            Certificate Type not valid !                    08
               Course Unit must not be blank !              09
     Course Unit Code not exist for Certificate Type !      10
      Printing Year / Month must not be blank !             11
     Student Class selected is not ended, please check !    12
 Student Class and Course Code is not correct, please check!13
Student Class CompletionDate is different from Print YYYYMM!14
      Student Class Start Date must not be Blank !          15
Student Class has not completed, printing of cert not allow!16
Certificate Type must be 'A','G' or 'F'.                    17
'A','G' or 'F'                                              18
*****************************************************************
```


### B.5 SST741FM.DSPF (74 lines)

```text
     A*%%TS  SD  20190904  150431  TAYLH       REL-V7R3M0  5770-WDS
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT(CS)
     A                                      PRINT
    ?A*****************************************************************
     A          R SCRN1
     A*%%TS  SD  20190904  150431  TAYLH       REL-V7R3M0  5770-WDS
     A                                      CF01
     A                                      CF07
     A                                      CF02
     A                                      CF06
     A                                  1  2'SST741'
     A                                      COLOR(WHT)
     A            CTLCTR        40A  O  1 18DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 63'Date.:'
     A                                      COLOR(WHT)
     A                                  2 18'Interactive Student Certificate Pr-
     A                                      inting'
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 63'Time.:'
     A                                      COLOR(WHT)
     A                                  2 70TIME
     A                                      DSPATR(UL)
     A                                      COLOR(YLW)
     A            ERROR         60A  O 20 11DSPATR(HI)
     A                                      COLOR(RED)
     A            CTLSCR        78A  O 21  2COLOR(WHT)
     A                                 22  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A                                 22 36'Cmd 07 = Accept Print in NRIC Name'
     A                                      COLOR(RED)
     A            SYSDAT         8Y 0O  1 70DSPATR(UL)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A            CYYMM          6Y 0B  7 34EDTCDE(Z)
     A  22                                  DSPATR(RI)
     A  22                                  DSPATR(PC)
     A                                  5 14'Certificate Type..:'
     A                                      COLOR(WHT)
     A                                  7 14'Printing YYYYMM...:'
     A                                      COLOR(WHT)
     A                                 11 14'Student Number....:'
     A                                      COLOR(WHT)
     A                                 13 14'Class Number......:'
     A                                      COLOR(WHT)
     A            STD#           8Y 0B 11 34EDTCDE(Z)
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A            CTYPE          1A  B  5 34
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A            SNAME         40A  O 11 43
     A            CRSUNT         8A  O 13 43COLOR(BLU)
     A            CERTXT        35A  O  5 38COLOR(PNK)
     A            SGUNUM         6Y 0O  9 43EDTCDE(Z)
     A            CLS#           8Y 0B 13 34EDTCDE(Z)
     A  24                                  DSPATR(RI)
     A  24                                  DSPATR(PC)
     A                                  9 14'Course Unit Code..:'
     A                                      COLOR(WHT)
     A            CUNIT          8A  B  9 34
     A  25                                  DSPATR(RI)
     A  25                                  DSPATR(PC)
     A                                 23  2'Cmd 02 = Srch Student Class'
     A                                      COLOR(WHT)
     A                                 15 14'Student Start Date:'
     A                                      COLOR(WHT)
     A            RDATE          8Y 0O 15 34EDTWRD('  /  /    ')
     A                                 23 36'Cmd 06 = Accept Print in Prefered -
     A                                      Name'
     A                                      COLOR(PNK)
```
## Appendix C: Prompt Version History

| Version | Date | Prompt / standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md) + S401-S450 shared standard (sections 1-8) + S601-S765 batch rules (sections 9-11); markdown-only build (no images, no docx) |

## Appendix D: Program Call Matrix

| Caller | Callee | When | Parameters | Failure handling |
|---|---|---|---|---|
| Menu | SST741CL | menu option selected | none | -- |
| SST741CL | SGM580 | once, before the business program | 'SCH', user profile, 1, user number, user level, 'SST741', cancel code, store number, special level | cancel code not 'OK' ends the controller |
| SST741CL | SST741 | only when authorised | school user number | -- |
| SST741 | MENUCTL | once at start-up | CHAIN relative record 1 | not indicated; record 1 is assumed to exist |
| SST741 | DATE10 | once at start-up | system date with century | none |
| SST741 | DAT507 | start-up, after the class search, at accept time, before the detail write | date in, in format, out format, date out | none |
| SST741 | SST604 | Cmd 02 | student number, class number, class start date, flag 'I' | no not-found signal returns to this module |
| SST741 | TBLF03 | dead code path ("?" type browse) | table name, code | unreachable |
| SST741 | TBLF04 | every accept | 'SGUCTY', code, description, found flag | not found gives message 08 |
| SST741 | SGM525 | every accept | date DDMMYYYY, error flag | invalid gives message 04 |
| SST741 | DAT506 | twice every accept | date DDMMYYYY, error flag, message | out of range shows the utility message |
| SST741 | SST709 | after the write, type A or G | certificate number | result never tested |
| SST741 | SST848CL | after the write, type F | certificate number | result never tested |
| SST741 | SST708CL | never -- call commented out (lines 344-345) | certificate number | superseded by SST848CL |
