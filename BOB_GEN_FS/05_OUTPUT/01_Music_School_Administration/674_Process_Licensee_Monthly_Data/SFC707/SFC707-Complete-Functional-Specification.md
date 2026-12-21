# Process Licensee Monthly Data - Complete Functional Specification

**Menu Function:** 674 - Process Licensee Monthly Data
**Primary Program:** SFC707
**Document Type:** Complete Functional Specification (Business View, v2 standard)
**Document Version:** 1.0
**Prepared From:** OPM RPG / CL / DDS source code only
**Analysis Date:** 2026-12-20

**Documents embedded in this specification**

| Section | Embedded document | Standalone copy |
|---|---|---|
| 8 | Business Rules Wiki | SFC707-Business-Rules-Wiki.md |
| 9 | User Stories | SFC707-User-Stories.md |
| 9A | Entity Relationship Document | SFC707-ERD.md |

**Source members analysed**

| Member | Type | Records | Location |
|---|---|---|---|
| SFC707CL | Control language controller | 83 | 01_SOURCE_FILE\SFC707CL_Process_Licensee_Monthly_Data\SFC707CL.CLP |
| SFC707 | OPM RPG fixed format panel program | 426 | 01_SOURCE_FILE\SFC707CL_Process_Licensee_Monthly_Data\SFC707.RPG |
| SFC707FM | Display file DDS | 102 | 01_SOURCE_FILE\SFC707CL_Process_Licensee_Monthly_Data\SFC707FM.DSPF |

No diagram image files are produced for this module. Every diagram is carried as
a text diagram block inside this document.

---

## Table of Contents

1. [Module Overview](#1-module-overview)
2. [Architecture](#2-architecture)
3. [What The Function Does](#3-what-the-function-does)
4. [Screen Specification](#4-screen-specification)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [Sequence Of Operations](#7-sequence-of-operations)
8. [Embedded Business Rules Wiki](#8-embedded-business-rules-wiki)
9. [Embedded User Stories](#9-embedded-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports Produced](#15-reports-produced)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security And Audit](#18-security-and-audit)
19. [Call Hierarchy](#19-call-hierarchy)
20. [Component Dependency](#20-component-dependency)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A - Dependency Inventory](#appendix-a---dependency-inventory)
- [Appendix B - Source Listings](#appendix-b---source-listings)
- [Appendix C - Document And Prompt Version History](#appendix-c---document-and-prompt-version-history)
- [Appendix D - Program Call Matrix](#appendix-d---program-call-matrix)

---

## 1. Module Overview

### 1.1 Purpose

Process Licensee Monthly Data is the monthly release point for a licensee's
royalty and payroll cycle. The user names a licensee, confirms the month, says
whether the run is a trial or an actual run, optionally defers it to a scheduled
time, and the system submits the batch job that performs the real work.

The function itself changes nothing. It is a gate: it proves that the run is
permitted, that the input data exists, that the month has not already been run,
and that the payroll cut-off has not passed, and only then does it release a job
to the batch subsystem.

### 1.2 Business context

The screen states the consequence in plain words: submitting this process
submits teacher payroll, royalty, teacher teaching hour and enrolment count
processing, and that if the run produces an error listing, processing is
stopped. Because a single accepted keystroke drives four money related
processes, the function is deliberately built as validate-then-submit with every
safety test performed before the job is queued.

The monthly cycle around this function is:

| Stage | Performed by | Visible in this module |
|---|---|---|
| Capture of the licensee monthly detail records | Another function, outside this module | Only its result is checked: the data must exist |
| Release of the monthly run | This function | The whole of this specification |
| Payroll, royalty, teaching hour and enrolment processing | Batch program SFC702JQ | Only the submission is visible |
| Recording that the licensee month has been processed | SFC702JQ, writing the processed log | Only the re-run guard is visible |

---

## 2. Architecture

### 2.1 Controller - SFC707CL

The controller is a plain sequential CL program with two labels, BEGIN and END.
Its responsibilities are:

| Step | What it does | Source lines |
|---|---|---|
| 1 | Retrieve the signed-on user profile | 28 |
| 2 | Call the common security program SGM580 for program SFC707 in system SCH at minimum level 1, receiving the user's licensee number, user level, sequence number, special level and a return code | 30-37 |
| 3 | Leave the function immediately when the security return code is not "OK" | 39 |
| 4 | Call the panel program SFC707 with seven parameters | 49-50 |
| 5 | Leave the function when the panel returns the cancel key "KA" | 52 |
| 6 | Resolve the submission queue by calling MENU16 with option 8228 | 56-61 |
| 7 | Convert the numeric answers into character form for the submit command | 63-67 |
| 8 | Submit job SFC702JQ, scheduled when a date and time were supplied, immediate otherwise | 69-79 |
| 9 | Call MSGJOBQ to show the standard queued message naming SFC702JQ | 82 |

The controller carries one commented-out call to SFC707 from before the licensee
selection change, with the obsolete parameter list and a date stamp of 11/03/20.

Authorisation pattern: this module uses the standard SGM580 pattern with
PRGNM='SFC707'. There is no program name cross-naming quirk, and the GETUSR
variant used by the SGM672 family is not used here.

### 2.2 Panel program - SFC707

A 426 record OPM RPG fixed format program. Its specification breakdown:

| Specification | Records | Content |
|---|---|---|
| H | 17 | Program header and change history, all commented |
| F | 7 | One display file and six input only database files |
| E | 3 | One error message list definition and 17 message entries |
| I | 17 | Program status data structure and three work data structures |
| C | 362 | Calculation specifications, of which 129 records are comment records |

It opens no output file and contains no write, update, delete or setll style
output operation. Its only effects are the display file and the parameters it
returns.

Entry parameter list:

| Position | Parameter | Type | Business meaning |
|---|---|---|---|
| 1 | INNUMB | packed 5,0 | The licensee number attached to the signed-on user, supplied by the security program |
| 2 | CMDKEY | character 2 | The key the user finished with: KA for cancel, KG for accept |
| 3 | FID | packed 3,0 | The licensee number to process; supplied by the caller and used as the default |
| 4 | YYMM | packed 6,0 | The processing month; forced to the current month by this program |
| 5 | XRUNDT | numeric | The scheduled run date, dd/mm/yyyy |
| 6 | XRUNTM | numeric | The scheduled run time, hhmmss |
| 7 | OPT | character 1 | Processing option, 1 for trial, 2 for actual |

### 2.3 Display file - SFC707FM

One display-only format, SCRN1, 24 rows by 80 columns, with KEEP, CF07, CF01,
ROLLUP and ROLLDOWN specified at format or file level. The PRINT keyword is
present at file level but the file contains no print format, so printed output
is not used.

### 2.4 Downstream batch program - SFC702JQ

Submitted by the controller. Its source is not present in this repository, so
its internal behaviour is not documented here; see Appendix A and section 13 of
the Business Rules Wiki.

---

## 3. What The Function Does

| Question | Answer from source |
|---|---|
| Who starts it | A user holding the required level for program SFC707 in system SCH |
| What is entered | One licensee number, one processing option, optionally a run date and run time |
| What is decided | Whether a monthly licensee run may be released for that licensee |
| What is written | Nothing |
| What is started | One batch job, SFC702JQ, immediately or at a scheduled date and time |
| How often | Once per licensee per month, guarded by the processed log |
| What stops it | Missing data, a completed run, the payroll cut-off day, an unauthorised or unknown licensee, an invalid schedule, or an incomplete option |
| How the user knows it worked | The standard job queue message naming SFC702JQ |

---

## 4. Screen Specification

Screen SFC707FM, format SCRN1.

| Row | Column | Kind | Content |
|---|---|---|---|
| 1 | 2 | Literal | SFC707 |
| 1 | 18 | Output | CTLCTR, the centred system caption, reverse image |
| 1 | 65 | Literal | Date: |
| 1 | 71 | Output | SCDATE, today, highlighted, edited with a date word mask |
| 2 | 18 | Literal | "Process Licensee Data      -" |
| 2 | 65 | Literal | Time: |
| 2 | 71 | Output | TIME, the current clock |
| 4 | 7 | Literal | "Licensee Id.........:" |
| 4 | 29 | Input | WFID, numeric 3, edit code 4 |
| 4 | 36 | Output | WFDSC, the licensee name, 40 characters |
| 6 | 7 | Literal | "Licensee Data Yr/Mth:" |
| 6 | 29 | Input | YYMM, numeric 6, edit code Z |
| 6 | 36 | Literal | "(yyyymm)" |
| 8 | 7 | Literal | "Processing Option...:" |
| 8 | 29 | Input | OPT, character 1 |
| 8 | 36 | Literal | "(1=Trial, 2=Actual Processing)" |
| 10 | 14 | Literal | "To Set Schedule Date/Time", underlined, pink |
| 11 | 14 | Literal | "Run At Date.:" |
| 11 | 28 | Input | XXRUND, numeric 8, edited as a date |
| 11 | 39 | Literal | "(dd/mm/yyyy)" |
| 12 | 14 | Literal | "Run At Time.:" |
| 12 | 28 | Input | XRUNTM, numeric 6, edited as a time |
| 12 | 37 | Literal | "(hh:mm:ss)" |
| 14 | 8 | Literal | "Note: Please note that by Submitting this process, you are SUBMITTING" , blue |
| 15 | 14 | Literal | "Teacher Payroll,Royalty,Teacher Teaching Hour and Enrolment count" , blue |
| 16 | 14 | Literal | "process." , blue |
| 17 | 14 | Literal | "This program will produce error listing if there is any and" , pink |
| 18 | 14 | Literal | "processing will be stopped. Please refer to your listing for more" , pink |
| 19 | 14 | Literal | "information" , pink |
| 20 | 11 | Output | ERROR, 60 characters, red |
| 21 | 2 | Output | CTLSCR, the menu footer caption, underlined |
| 22 | 2 | Literal | "Cmd 01 = Return" |
| 22 | 65 | Literal | "Cmd 07 = Accept", red |

Field protection: every input field is highlighted and reversed, driven by the
validation indicator for that field, so the field that failed is visibly the
field the user must fix.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User selects menu option 674] --> B[Controller retrieves signed-on user]
    B --> C[Security program SGM580 for SFC707 in system SCH]
    C --> D{Return code is OK}
    D -->|No| E[Function ends, nothing submitted]
    D -->|Yes| F[Call panel program SFC707]
    F --> G[Read menu control captions]
    G --> H[Establish today, clock and current month]
    H --> I[Force the processing month to the current month]
    I --> J{Payroll calendar row exists for the current month}
    J -->|No| K[Block with message 12 and latch the panel]
    J -->|Yes| L{Today has reached the payroll day}
    L -->|Yes| M[Block with message 13 and latch the panel]
    L -->|No| N[Look up licensee name for the incoming licensee]
    N --> O[Display SCRN1]
    K --> O
    M --> O
    O --> P{Key pressed}
    P -->|F1| Q[Return cancel key KA, no job]
    P -->|F7| R[Run the validation chain]
    P -->|Other| O
    R --> S{Payroll latch is set}
    S -->|Yes| O
    S -->|No| T{Licensee entered, in range, authorised, known}
    T -->|No| O
    T -->|Yes| U{Month valid and not future}
    U -->|No| O
    U -->|Yes| V{Option is 1 or 2}
    V -->|No| O
    V -->|Yes| W{Run date and time both zero}
    W -->|Yes| Y[Skip the schedule checks]
    W -->|No| X{Date and time valid and in the future}
    X -->|No| O
    X -->|Yes| Y
    Y --> Z{Already processed for this month}
    Z -->|Yes| O
    Z -->|No| AA{Monthly detail data exists}
    AA -->|No| O
    AA -->|Yes| AB[Return accept key KG]
    AB --> AC[Resolve batch queue from option 8228]
    AC --> AD{Schedule supplied}
    AD -->|Yes| AE[Submit job SFC702JQ as a scheduled job]
    AD -->|No| AF[Submit job SFC702JQ immediately]
    AE --> AG[Show job queued message]
    AF --> AG
    AG --> AH[Function ends]
    Q --> AH
    E --> AH
```

---

## 6. Decision Logic

### 6.1 Decision table

Conditions are evaluated in this order after the panel is answered with F7. The
first failed row stops the pass and redisplays the panel.

| Order | Condition | Result when true | Message | Field flagged |
|---|---|---|---|---|
| 1 | F1 was pressed | Return "KA", no submission | None | None |
| 2 | Payroll calendar missing, latched | Refuse | 12 | Month |
| 3 | Payroll day reached, latched | Refuse | 13 | Month |
| 4 | Licensee number is zero | Refuse | 14 | Licensee |
| 5 | Licensee number is 100 or more | Refuse | 17 | Licensee |
| 6 | No authorisation row for user and licensee | Refuse | 16 | Licensee |
| 7 | Licensee not on the licensee master | Refuse | 15 | Licensee |
| 8 | Month resolves to zero | Refuse | 01 | Month |
| 9 | Month is not a real first day of a month | Refuse | 06 | Month |
| 10 | Month year outside the supported range | Refuse | Utility text | Month |
| 11 | Month later than the current month | Refuse | 07 | Month |
| 12 | Option is blank | Refuse | 09 | Option |
| 13 | Option is neither 1 nor 2 | Refuse | 10 | Option |
| 14 | Both run date and run time are zero | Jump to the processed test | None | None |
| 15 | Run date zero while a run time is present | Refuse | 02 | Run date |
| 16 | Run date is not a valid calendar date | Refuse | 02 | Run date |
| 17 | Run date year outside the supported range | Refuse | Utility text | Run date |
| 18 | Run date earlier than today | Refuse | 03 | Run date |
| 19 | Run date given but run time is zero | Refuse | 04 | Run time |
| 20 | Run time below zero or above 235959 | Refuse | 05 | Run time |
| 21 | Run time minutes above 59 | Refuse | 05 | Run time |
| 22 | Run time seconds above 59 | Refuse | 05 | Run time |
| 23 | Run date is today and run time has already passed | Refuse | 05 | Run time |
| 24 | A processed row exists for licensee and month | Refuse | 08 | Month |
| 25 | No status A detail row for licensee and month | Refuse | 11 | Month |
| 26 | All tests passed | Return "KG", submit the job | None | None |

### 6.2 Field flag map

The panel uses one flag per input field to highlight the field that failed. The
map below is the technical counterpart of the "Field flagged" column above.

| Flag | Field highlighted | Raised by | Reset |
|---|---|---|---|
| 21 | Licensee Data Yr/Mth | Messages 01, 06, 07, 08, 11, 12, 13 | Cleared at the start of every pass |
| 22 | Run At Date | Messages 02, 03 and the year range utility text | Cleared at the start of every pass |
| 23 | Run At Time | Messages 04 and 05 | Cleared at the start of every pass |
| 24 | Processing Option | Messages 09 and 10 | Cleared at the start of every pass |
| 25 | Licensee Id | Messages 14, 15, 16, 17 | Cleared at the start of every pass |
| 19 | Not displayed | Payroll calendar missing latch | Never reset once set |
| 20 | Not displayed | Payroll cut-off latch | Never reset once set |

Flags 19 and 20 are the mechanism that makes the payroll cut-off block permanent
for the session; see section 23.

---

## 7. Sequence Of Operations

Line numbers refer to SFC707.RPG unless the step says CLP.

| No | Step | Source |
|---|---|---|
| 1 | CLP: declare variables, including the program name constant "SFC707" and minimum level 1 | CLP 4-24 |
| 2 | CLP: retrieve the signed-on user profile | CLP 28 |
| 3 | CLP: call SGM580 with system "SCH" and program "SFC707" | CLP 30-37 |
| 4 | CLP: stop unless the return code is "OK" | CLP 39 |
| 5 | RPG: entry parameter list | 45-52 |
| 6 | RPG: build the authorisation key from the user licensee number and the licensee | 54-56 |
| 7 | RPG: chain MENUCTL record 1 and take the centred system caption | 59-62 |
| 8 | RPG: call DATGET for the system date | 66-67 |
| 9 | RPG: call DAT508 to attach the century, then take the clock | 69-73 |
| 10 | RPG: call DAT507 to reformat the date, giving the current month and day | 75-85 |
| 11 | RPG: force the processing month to the current month | 83 |
| 12 | RPG: clear the two payroll latches | 89 |
| 13 | RPG: chain SGMTRD on the current month; missing row sets the calendar latch and message 12 | 90-96 |
| 14 | RPG: clear the cut-off latch; today at or past the payroll day sets the latch and message 13 | 98-103 |
| 15 | RPG: default the run date to today and the run time to zero | 105-107 |
| 16 | RPG: copy the incoming licensee into the screen field and read its name | 109-112 |
| 17 | RPG: START label - display SCRN1 | 114-115 |
| 18 | RPG: clear field flags 21 to 27 and the error line | 116-117 |
| 19 | RPG: F1 pressed - return "KA" and stop | 119-122 |
| 20 | RPG: re-raise the latched payroll messages 12 and 13 | 125-136 |
| 21 | RPG: licensee must be present, 99 or less, authorised and known | 139-164 |
| 22 | RPG: month must be non-zero, a real month, in range, not future | 168-212 |
| 23 | RPG: option must be present and be 1 or 2 | 214-225 |
| 24 | RPG: when a schedule is present, validate the date, the year, the time and the same-day clock test | 229-333 |
| 25 | RPG: SKIP label, clear the processed flag | 335-337 |
| 26 | RPG: chain SFLPRD on month and licensee; found means refuse with message 08 | 352-363 |
| 27 | RPG: chain SFRDTLL2 on status A, month and licensee; not found means refuse with message 11 | 365-398 |
| 28 | RPG: only F7 leaves the panel; any other finish redisplays | 400 |
| 29 | RPG: return "KG" and set on the last record indicator | 402-405 |
| 30 | CLP: stop when the panel returned "KA" | CLP 52 |
| 31 | CLP: call MENU16 with option 8228 to resolve the batch queue | CLP 56-61 |
| 32 | CLP: convert the numeric answers to character | CLP 63-67 |
| 33 | CLP: submit SFC702JQ, scheduled when both schedule values are present, immediate otherwise | CLP 69-79 |
| 34 | CLP: call MSGJOBQ naming the job | CLP 82 |

---




## 8. Embedded Business Rules Wiki

The following is the complete content of SFC707-Business-Rules-Wiki.md, embedded verbatim.

---

# Process Licensee Monthly Data - Business Rules Wiki

**Menu Function:** 674 - Process Licensee Monthly Data
**Primary Program:** SFC707
**Document Type:** Business Rules Wiki (Business View)
**Document Version:** 1.0
**Prepared From:** OPM RPG / CL / DDS source code only

---

## Table of Contents

1. [Document Control](#1-document-control)
2. [Module Summary](#2-module-summary)
3. [Who Uses This Module](#3-who-uses-this-module)
4. [The Screen At A Glance](#4-the-screen-at-a-glance)
5. [Functional Flow](#5-functional-flow)
6. [Business Rules](#6-business-rules)
7. [Validation Rules](#7-validation-rules)
8. [Data Read And Data Written](#8-data-read-and-data-written)
9. [Batch Submission And Scheduling Rules](#9-batch-submission-and-scheduling-rules)
10. [Error Message Catalogue](#10-error-message-catalogue)
11. [Known Defects, Dead Logic And Quirks](#11-known-defects-dead-logic-and-quirks)
12. [Rule To Source Traceability](#12-rule-to-source-traceability)
13. [Open Items - Unable To Determine From Source](#13-open-items--unable-to-determine-from-source)

---

## 1. Document Control

| Item | Value |
|---|---|
| Menu function | 674 - Process Licensee Monthly Data |
| Menu prompt text | "Process Licensee Data" |
| Controller program | SFC707CL (control language controller) |
| Panel program | SFC707 (OPM RPG, 426 source records) |
| Screen | SFC707FM, format SCRN1 |
| Batch program submitted | SFC702JQ (source not available in the repository) |
| Written by | TeeCH, 17 Jan 2011 |
| Last header modification | TAYLH, 20/03/11 series of change markers, newest marker 11030 |
| Legacy system id used for security | SCH |
| Business view standard | BUSINESS_VIEW_PROMPT v2 |
| Analysis basis | Static source review; no live IBM i access performed |
| Source records analysed | SFC707CL.CLP 83 lines; SFC707.RPG 426 lines; SFC707FM.DSPF 102 lines |

Change markers carried in the source sequence-number area and the matching
entries in the program header history:

| Marker in source | Header history entry | What the change introduced |
|---|---|---|
| 24045 | 240415 TAYLH - Check rec processed or no rec exist | The "already processed" test and the "detail data must exist" test |
| 16067 | 160617 TAYLH - Chk teacher payroll proc date > run date | The payroll cut-off test and forcing of the processing month |
| 10101 / 10108 | 101018 TAYLH - Chg LID to <= 99 from 5 | Licensee number ceiling raised from 5 to 99 (see dead logic) |
| 11030 | 110320 TAYLH - Allow user to select ID to process | Licensee Id prompt, licensee master and user authorisation reads |

Note: the marker to history mapping is inferred. The markers carry the first
five digits of the change dates recorded in the program header, and the source
lines carrying each marker match the description of that change.

---

## 2. Module Summary

This function is the monthly trigger for the licensee royalty and payroll
cycle. The user names one licensee and confirms the month, chooses whether the
run is a trial or an actual run, and the system submits a batch job that
performs the real work.

The panel itself changes nothing in the database. It exists to make sure that
a licensee monthly run is only allowed when it is safe to run it, and then to
place the request on the correct batch queue.

What the function guarantees before it releases a job:

- the person is entitled to run that licensee;
- the licensee exists and the run is for the current month;
- the monthly licensee detail data has already been captured for that
  licensee and month;
- the licensee has not already been processed for that month;
- the teacher payroll cut-off day for the current month has not yet arrived;
- if the run is to be deferred, the requested run date and time are real and
  are in the future.

The warning block on the screen states plainly what the submitted job does:
"by Submitting this process, you are SUBMITTING Teacher Payroll, Royalty,
Teacher Teaching Hour and Enrolment count process. This program will produce
error listing if there is any and processing will be stopped."

---

## 3. Who Uses This Module

| Role | How they reach it | What they do |
|---|---|---|
| Music school administration officer | Menu option 674 | Starts the monthly licensee run for the licensees they are responsible for |
| Licensing or royalty supervisor | Menu option 674 | Runs the trial pass first, then the actual pass |
| Security administrator | Not used directly | Maintains the licensee authorisation list that decides which user may run which licensee |

Access rules enforced at entry:

- the user must hold the minimum security level required for program SFC707 in
  the SCH system;
- the user must be linked to the licensee they are trying to process.

The licence check is performed against the user's own licensee number, which
is supplied by the common security program when the function starts.

---

## 4. The Screen At A Glance

Screen SFC707FM, format SCRN1, 24 rows by 80 columns.

| Screen label | Field | Entry | Format | Notes |
|---|---|---|---|---|
| Licensee Id.........: | WFID | Required | numeric, up to 3 digits, zero suppressed | Row 4. The licensee description appears beside it once the licensee is recognised |
| Licensee Data Yr/Mth: | YYMM | Displayed, not honoured | numeric, 6 digits, yyyymm | Row 6. Always overwritten with the current month |
| Processing Option...: | OPT | Required | one character | Row 8. "1=Trial, 2=Actual Processing" |
| Run At Date.: | XXRUND | Optional | numeric 8, shown as dd/mm/yyyy | Row 11 |
| Run At Time.: | XRUNTM | Optional | numeric 6, shown as hh:mm:ss | Row 12 |
| (error line) | ERROR | Output only | 60 characters, red | Row 20 |
| (menu captions) | CTLCTR, CTLSCR | Output only | text | System banner and menu footer text |
| Date / Time | SCDATE, TIME | Output only | today, current clock | Rows 1 and 2 |

Function keys as the program actually behaves:

| Key | Program effect |
|---|---|
| F1 | Cancel. Returns to the controller, which stops and submits nothing |
| F7 | Accept. Returns control to the controller, which submits the batch job |
| F3, F12, Enter | No exit. The screen is revalidated and redisplayed |

Screen legends carried on the panel: "Cmd 01 = Return" at row 22 and
"Cmd 07 = Accept" at row 22 in red. Only the Accept key has the effect the
legend implies; see section 11.

---

## 5. Functional Flow

1. The user selects menu option 674.
2. The controller asks the system who the signed-on user is and calls the
   common security program for program SFC707 in system SCH with a minimum
   level of 1. If the security program does not return "OK", the function ends
   and nothing is submitted.
3. The panel program starts. It reads the menu control record to obtain the
   banner and footer captions, then establishes today's date and the current
   month.
4. The processing month is forced to the current month. Whatever the user
   types into "Licensee Data Yr/Mth" is replaced on every pass.
5. Before the first display the panel checks the teacher payroll cut-off for
   the current month. If no payroll calendar row exists for the month, or
   today's day of the month has already reached the payroll processing day,
   the panel is blocked with the matching message.
6. The licensee number handed over by the security program is looked up on the
   licensee master so the licensee description can be shown next to the prompt.
7. SCRN1 is displayed and the user fills in the licensee, the option, and
   optionally a run date and time, then presses F7.
8. Entry keys are reset and the response is validated in this order:
   cancel key, payroll cut-off latch, licensee identity and authorisation,
   month, processing option, schedule date and time, already-processed test,
   detail-data-exists test.
9. Any failed check writes one message to the red error line, highlights the
   responsible field and redisplays the panel. The user corrects and retries.
10. On F7 the panel program returns "accept" to the controller.
11. The controller resolves the batch queue name from the job queue options
    table using option 8228.
12. The controller submits job SFC702JQ to that queue. When a run date and a
    run time were both supplied the job is submitted as a scheduled job;
    otherwise it is submitted to run immediately.
13. The controller calls the standard "job submitted" message program naming
    job SFC702JQ, and the function ends.

---

## 6. Business Rules

Rules are stated in business language. The "Enforced by" column names the
component that enforces the rule; the exact source positions are in section 12.

### BR-001 Function level access control

A user may only open this function if the common security program returns "OK"
for program SFC707 under system id SCH at minimum level 1. When the check does
not return "OK" the function closes silently and no batch job is submitted.
Enforced by: controller.

### BR-002 A user may only run licensees they are linked to

The user is only permitted to process a licensee for which an authorisation
row exists for that user's licensee number and the licensee entered on the
screen. Otherwise the run is refused with "You are not authorised to access
this Id.Pls check." Enforced by: panel.

### BR-003 The licensee must be identified

A licensee number must be entered. A blank or zero licensee is refused with
"Licensee Id must be entered." Enforced by: panel.

### BR-004 Licensee numbers are limited to two significant digits

An entered licensee number of 100 or more is refused with "Licenseee Id must
be <=99." Enforced by: panel.

### BR-005 The licensee must exist on the licensee master

The entered licensee number must exist on the licensee master. If it does not,
the run is refused with "Licensee Id not valid Id." When it does exist, the
licensee description is fetched and shown on the panel so the user can see
whom they are about to run. Enforced by: panel.

### BR-006 The run month is the current month, always

The month the run applies to is taken from the system date. The "Licensee Data
Yr/Mth" value the user enters is overwritten with the current month before it
is used or validated. There is therefore no way to process a month other than
the current month from this screen. Enforced by: panel.

### BR-007 The month must not be a future month

A month later than the current month is refused with "Year/Month must not be
for FUTURE month !". Under BR-006 this can never trigger. Enforced by: panel.

### BR-008 The month must be a real year and month

The month value is turned into the first day of that month and tested as a
calendar date; an impossible value is refused with "Year/Month must be in
YYYYMM format." A year outside the supported century range is refused with the
standard date utility message. Under BR-006 these can never trigger.
Enforced by: panel, using the shared date utilities.

### BR-009 The licensee detail data must already exist

The run is only allowed when monthly licensee detail data already exists for
the licensee and month. The panel looks for a record carrying the "A" status
for that licensee and month in the licensee royalty detail ledger. If none is
found the run is refused with "Licensee Yr/Mth data does not exist.Not allow
to process." Enforced by: panel.

### BR-010 A licensee may be processed only once per month

If the licensee is already recorded as processed for that month, the run is
refused with "Licensee Yr/Mth data had already processed, please check !" This
is the re-run guard that protects a completed month from being run twice.
Enforced by: panel.

### BR-011 Processing must be declared as trial or actual

The processing option is mandatory and must be either 1 or 2. A blank is
refused with "Please specify processing option !"; any other value is refused
with "Please specify 1=Trial processing, 2=Actual Processing." The option value
is passed to the batch job, which is expected to run in trial mode (report
only) or actual mode. Enforced by: panel.

### BR-012 A run cannot be started after the payroll cut-off day

The current month must have a teacher payroll and royalty processing calendar
row. If it does not, the run is refused with "Teacher payroll process date rec
not found in table." If today's day of the month has reached or passed the
payroll processing day recorded for the current month, the run is refused with
"Not allow to process after teacher payroll procss date." Enforced by: panel.

### BR-013 Scheduling is all or nothing

A run date and run time may be supplied to defer the run. A run date with no
run time is refused with "Run at Time can only be 0 if the Run at Date is
blank." Leaving both blank means the job is submitted to run immediately.
Enforced by: panel and controller.

### BR-014 A scheduled run date must be a real, current or future date

The run date must be a valid calendar date in dd/mm/yyyy form and within the
supported year range, and it must not be earlier than today. Today is allowed.
Failures return "Invalid Run at Date entered.", the standard year range message,
or "Run at Date cannot be before Current Date." Enforced by: panel, using the
shared date utilities.

### BR-015 A scheduled run time must be a real clock time and in the future

The run time must be present, within 000000 to 235959, with minutes and
seconds of 59 or less. When the run date is today, the run time must not be
earlier than the current clock time. Failures return "Run at Time can only be
0 if the Run at Date is blank.", "Invalid Run at Time entered." Enforced by:
panel.

### BR-016 Accepting submits one batch job to the licensed batch queue

Pressing F7 submits a single job named SFC702JQ to the batch queue resolved
from the job queue options table for option 8228. The job is passed the user's
licensee number, the licensee number, the month and the processing option.
Enforced by: controller.

### BR-017 Scheduling is expressed to the queue, not to the job

When both a run date and a run time are supplied, they are applied as the
submitted job's scheduled date and time. They are not passed to the batch
program itself. Enforced by: controller.

### BR-018 Cancelling submits nothing

Pressing F1 returns a cancel key. The controller stops at that point and does
not resolve a queue or submit a job. Enforced by: panel and controller.

### BR-019 The user is told what was submitted

After the submit, the controller calls the standard job-queue message program
naming job SFC702JQ so the user sees that the request has been queued.
Enforced by: controller.

### BR-020 This function never updates data directly

The panel opens every database file for input only. It writes no records and
updates no records. All updates to payroll, royalty, teaching hour and
enrolment data are made by the submitted batch job. Enforced by: panel.

---

## 7. Validation Rules

Every rejection is shown as one message on the red error line at row 20, and
the field responsible is highlighted and reversed. The panel then waits for the
user again. Only the first failing check is reported.

| No | Check | Trigger | Message | Field marked |
|---|---|---|---|---|
| V01 | Month not zero | Month resolves to zero | 01 Licencee Data Yr/Mth cannot be blank ! | Month |
| V02 | Run date present when run time given | Run date zero and run time not zero | 02 Invalid Run at Date entered. | Run date |
| V03 | Run date is a valid calendar date | Shared date check rejects the date | 02 Invalid Run at Date entered. | Run date |
| V04 | Run date year within supported range | Shared year range check rejects the year | Utility supplied text | Run date |
| V05 | Run date not in the past | Run date earlier than today | 03 Run at Date cannot be before Current Date. | Run date |
| V06 | Run time present when run date given | Run time zero while run date is not zero | 04 Run at Time can only be 0 if the Run at Date is blank. | Run time |
| V07 | Run time within a day | Run time below 0 or above 235959 | 05 Invalid Run at Time entered. | Run time |
| V08 | Run time minutes valid | Minutes part greater than 59 | 05 Invalid Run at Time entered. | Run time |
| V09 | Run time seconds valid | Seconds part greater than 59 | 05 Invalid Run at Time entered. | Run time |
| V10 | Same-day run time in the future | Run date is today and run time is earlier than the clock | 05 Invalid Run at Time entered. | Run time |
| V11 | Month format valid | Shared date check rejects the first day of the month | 06 Year/Month must be in YYYYMM format. | Month |
| V12 | Month not in the future | Month later than the current month | 07 Year/Month must not be for FUTURE month ! | Month |
| V13 | Month not already processed | Processed record exists for that licensee and month | 08 Licensee Yr/Mth data had already processed, please check ! | Month |
| V14 | Option supplied | Option blank | 09 Please specify processing option ! | Option |
| V15 | Option valid | Option not 1 and not 2 | 10 Please specify 1=Trial processing, 2=Actual Processing. | Option |
| V16 | Detail data exists | No "A" status record for licensee and month | 11 Licensee Yr/Mth data does not exist.Not allow to process. | Month |
| V17 | Payroll calendar row exists | No calendar row for the current month | 12 Teacher payroll process date rec not found in table. | Month |
| V18 | Before payroll cut-off | Today's day of month reached the payroll day | 13 Not allow to process after teacher payroll procss date. | Month |
| V19 | Licensee entered | Licensee number zero | 14 Licensee Id must be entered. | Licensee |
| V20 | Licensee number in range | Licensee number 100 or more | 17 Licenseee Id must be <=99. | Licensee |
| V21 | Licensee authorised for this user | No authorisation row for user and licensee | 16 You are not authorised to access this Id.Pls check. | Licensee |
| V22 | Licensee exists | Licensee not on the licensee master | 15 Licensee Id not valid Id. | Licensee |

Rules V01, V11, V12 and V13 are reached only after the month has been forced
to the current month, so in practice V13 is the only one of them that can be
seen; see section 11.

---

## 8. Data Read And Data Written

### 8.1 Files opened

Every file is opened for input only. None is updated, added to, or deleted
from by this function.

| File | Role in this function | Access | Key used |
|---|---|---|---|
| SFC707FM | The panel itself | Display file | format SCRN1 |
| MENUCTL | System banner and menu footer captions | Read | record 1 |
| SGMTRD | Teacher payroll and royalty processing days per month | Read | processing yr/mth = current month |
| SFLPRD | Record of licensee months already processed | Read | month plus licensee |
| SFRDTLL2 | Licensee royalty detail ledger - proves monthly data exists | Read | status plus month plus licensee |
| SFCMST | Licensee master - supplies the licensee description | Read | licensee number |
| SFRUAL | Which user may run which licensee | Read | user licensee number plus licensee |

### 8.2 Files written

None. The panel writes nothing. The downstream job SFC702JQ performs the
updates to payroll, royalty, teaching hour and enrolment data; its behaviour
cannot be described from the material available in this repository.

### 8.3 Commitment control

No commitment control, commit or rollback statement is used anywhere in this
function. Because the panel writes nothing, there is nothing in this function
to roll back. Whether the submitted batch job runs under commitment control
cannot be determined from source code available here.

### 8.4 Re-run behaviour

The function is protected against a double actual run by the already-processed
test (BR-010): once the monthly run for a licensee has recorded its processed
flag, the panel refuses a second submission for that licensee and month.

---

## 9. Batch Submission And Scheduling Rules

| Aspect | Behaviour from source |
|---|---|
| Submitted job name | SFC702JQ |
| Program called by the job | SFC702JQ |
| Parameters passed | user licensee number, licensee number, month yyyymm, processing option |
| Job queue | resolved at run time by looking up option 8228 in the job queue options table |
| Immediate submission | used when run date and run time are both zero |
| Scheduled submission | used when both a run date and a run time are supplied |
| Scheduling mechanism | scheduled date and scheduled time attributes of the submitted job |
| Confirmation to the user | standard job-queue message program called with the job name SFC702JQ |
| Effect of a failing submit | Unable to determine from source code. The controller has no error handling statement after the submit command |
| What the batch job does | Not traceable here. The panel warning states it runs teacher payroll, royalty, teacher teaching hour and enrolment count processing and that an error listing stops processing |

---

## 10. Error Message Catalogue

The message text is reproduced exactly as it appears in the source, including
its original spelling.

| Id | Text as written in source | Raised when |
|---|---|---|
| 01 | Licencee Data Yr/Mth cannot be blank ! | Month resolves to zero |
| 02 | Invalid Run at Date entered. | Run time given with no run date, or the date is not a valid calendar date |
| 03 | Run at Date cannot be before Current Date. | Run date earlier than today |
| 04 | Run at Time can only be 0 if the Run at Date is blank. | Run date supplied but run time is zero |
| 05 | Invalid Run at Time entered. | Run time out of range, bad minutes, bad seconds, or a same-day time already passed |
| 06 | Year/Month must be in YYYYMM format. | Month does not resolve to a real first day of a month |
| 07 | Year/Month must not be for FUTURE month ! | Month later than the current month |
| 08 | Licensee Yr/Mth data had already processed, please check ! | The licensee is already recorded as processed for that month |
| 09 | Please specify processing option ! | Processing option left blank |
| 10 | Please specify 1=Trial processing, 2=Actual Processing. | Processing option is neither 1 nor 2 |
| 11 | Licensee Yr/Mth data does not exist.Not allow to process. | No monthly licensee detail data for that licensee and month |
| 12 | Teacher payroll process date rec not found in table. | The current month has no payroll processing calendar row |
| 13 | Not allow to process after teacher payroll procss date. | Today has reached the payroll processing day for the current month |
| 14 | Licensee Id must be entered. | Licensee number is zero |
| 15 | Licensee Id not valid Id. | Licensee number is not on the licensee master |
| 16 | You are not authorised to access this Id.Pls check. | The user is not linked to that licensee |
| 17 | Licenseee Id must be <=99. | Licensee number is 100 or more |

---

## 11. Known Defects, Dead Logic And Quirks

These findings come from the source as written.

1. **The month prompt is decorative.** The value typed into "Licensee Data
   Yr/Mth" is overwritten with the current month before it is used. The field
   is still displayed as an updatable, highlighted field, so a user can enter a
   month and believe it was accepted.
2. **Three month validations cannot fire.** The blank-month, month-format and
   future-month tests all run after the month has been set to the current
   month, so messages 01, 06 and 07 are unreachable through normal use.
3. **The payroll cut-off latch cannot be cleared.** The cut-off test is
   performed once, before the panel is first displayed, and its result is held
   in indicators. Those indicators are never reset, and after every redisplay
   the same two messages are reissued. Once the cut-off has been reached, or
   the month has no calendar row, the user can never accept from that session,
   whatever they type.
4. **The cut-off check messages are reported against the month field.** Both
   cut-off messages highlight the month field rather than any field the user
   can act on.
5. **F3 does not return.** The screen legend says "Cmd 01 = Return" and the
   format does capture F3, but the program never tests the F3 indicator.
   Pressing F3 falls through the validation chain and the panel is simply
   redisplayed. Only F1 and F7 leave the panel.
6. **Return key asymmetry.** The panel returns "KG" on accept and "KA" on
   cancel; the controller only tests for "KA". Any return value other than
   "KA" causes a job to be submitted. With the source as written only "KG" and
   "KA" are returned, so the behaviour is correct, but the logic relies on that
   assumption rather than testing for the accept key.
7. **Dead code retained from earlier releases.** The old scan of the processed
   file and the old scan of the royalty detail ledger, which tested licensee
   ranges of 5 and 99, are commented out and have been replaced by direct keyed
   reads. The commented blocks remain in the program and are recorded here as
   required by the source analysis standard.
8. **Validation order is unusual.** The licensee checks run before the month
   and option checks, so a user who has not yet filled in the licensee sees a
   licensee error first even when other fields are also empty.
9. **Both licensee messages point at the same field.** An unknown licensee and
   an unauthorised licensee highlight the licensee field, which is correct, but
   the two conditions are reported by different messages with similar wording.
10. **The schedule year-range message is truncated.** The date utility returns a
    34 character explanation into a 60 character error line, so the utility's
    own wording is shown rather than one of this program's numbered messages.
11. **Typographical errors in messages.** Message 01 spells the word with an
    "i" and message 17 spells it with three "e" characters; message 13 shortens
    "process" to "procss". The texts are reproduced exactly as they appear in
    the source.
12. **The screen legend for the option is offset from the prompt.** The
    "Processing Option...:" legend sits at column 29 while the "(1=Trial,
    2=Actual Processing)" help text starts at column 36, leaving the input cell
    visually detached from its help text.

---

## 12. Rule To Source Traceability

| Rule | Source location |
|---|---|
| BR-001 | SFC707CL.CLP lines 30-37, 39 |
| BR-002 | SFC707.RPG lines 54-56, 149-154 |
| BR-003 | SFC707.RPG lines 139-142 |
| BR-004 | SFC707.RPG lines 144-147 |
| BR-005 | SFC707.RPG lines 109-112, 155-163 |
| BR-006 | SFC707.RPG line 83 |
| BR-007 | SFC707.RPG lines 208-212 |
| BR-008 | SFC707.RPG lines 173-205 |
| BR-009 | SFC707.RPG lines 365-369, 393-398 |
| BR-010 | SFC707.RPG lines 337, 352-363 |
| BR-011 | SFC707.RPG lines 214-225 |
| BR-012 | SFC707.RPG lines 89-103, 125-136 |
| BR-013 | SFC707.RPG lines 229-240; SFC707CL.CLP lines 76-82 |
| BR-014 | SFC707.RPG lines 242-294 |
| BR-015 | SFC707.RPG lines 298-333 |
| BR-016 | SFC707CL.CLP lines 56-61, 76-79 |
| BR-017 | SFC707CL.CLP lines 63-75 |
| BR-018 | SFC707.RPG lines 119-122; SFC707CL.CLP line 52 |
| BR-019 | SFC707CL.CLP line 82 |
| BR-020 | SFC707.RPG lines 18-24 |
| V01 | SFC707.RPG lines 168-171 |
| V02 | SFC707.RPG lines 236-239 |
| V03 | SFC707.RPG lines 244-257 |
| V04 | SFC707.RPG lines 262-270 |
| V05 | SFC707.RPG lines 272-294 |
| V06 | SFC707.RPG lines 298-302 |
| V07 | SFC707.RPG lines 304-309 |
| V08 | SFC707.RPG lines 311-318 |
| V09 | SFC707.RPG lines 320-324 |
| V10 | SFC707.RPG lines 326-333 |
| V11 | SFC707.RPG lines 187-195 |
| V12 | SFC707.RPG lines 208-212 |
| V13 | SFC707.RPG lines 352-363 |
| V14 | SFC707.RPG lines 214-218 |
| V15 | SFC707.RPG lines 220-225 |
| V16 | SFC707.RPG lines 365-398 |
| V17 | SFC707.RPG lines 90-96 |
| V18 | SFC707.RPG lines 98-103, 132-136 |
| V19 | SFC707.RPG lines 139-142 |
| V20 | SFC707.RPG lines 144-147 |
| V21 | SFC707.RPG lines 149-154 |
| V22 | SFC707.RPG lines 155-163 |

---

## 13. Open Items - Unable To Determine From Source

| Item | Why it cannot be answered |
|---|---|
| What the batch job actually processes | SFC702JQ source is not present in this repository. The screen note is the only description available |
| What trial mode does differently from actual mode | The option value is passed to SFC702JQ; the difference in behaviour is inside that program |
| Structure of SFLPRD, SFRDTLL2, SFCMST, SFRUAL | No DDS source for these files exists in this repository; field meanings are inferred from how this program uses them |
| Whether the batch job is commit-controlled | Determined inside SFC702JQ |
| Where the licensee error listing produced by the batch job is sent | Determined inside SFC702JQ |
| Whether option 8228 resolves to a queue dedicated to licensee processing | The job queue options table data is not available; only the lookup call is visible |
| Which menu the user is offered this function from | Menu data is not part of the source analysed |
| Whether a prior menu function generates the "A" status licensee detail data | The generating program is outside the scope of this module |

---

## 9. Embedded User Stories

The following is the complete content of SFC707-User-Stories.md, embedded verbatim.

---

# Process Licensee Monthly Data - User Stories

**Menu Function:** 674 - Process Licensee Monthly Data
**Primary Program:** SFC707
**Document Type:** User Stories With Acceptance Criteria
**Document Version:** 1.0
**Prepared From:** OPM RPG / CL / DDS source code only

Every story below is derived from behaviour that is present in the source. No
story has been invented to fill a gap. Where the source leaves a question open,
it is listed in the final section rather than written as a story.

---

## Table of Contents

1. [How To Read These Stories](#1-how-to-read-these-stories)
2. [Epic Overview](#2-epic-overview)
3. [Epic 1 - Controlled Entry To The Function](#3-epic-1---controlled-entry-to-the-function)
4. [Epic 2 - Naming The Licensee To Run](#4-epic-2---naming-the-licensee-to-run)
5. [Epic 3 - Protecting The Monthly Cycle](#5-epic-3---protecting-the-monthly-cycle)
6. [Epic 4 - Choosing What Kind Of Run And When](#6-epic-4---choosing-what-kind-of-run-and-when)
7. [Epic 5 - Submitting The Job And Knowing It Was Accepted](#7-epic-5---submitting-the-job-and-knowing-it-was-accepted)
8. [Story To Rule Traceability](#8-story-to-rule-traceability)
9. [Stories This Module Does Not Satisfy](#9-stories-this-module-does-not-satisfy)

---

## 1. How To Read These Stories

| Field | Meaning |
|---|---|
| Story | The standard user story statement |
| Priority | Must, Should or Could, judged from how central the behaviour is to the function |
| Basis | The business rule identifier from the Business Rules Wiki for this module |
| Acceptance criteria | Given, When, Then statements that can be checked against the program as written |

Actors used in these stories:

| Actor | Meaning in the source |
|---|---|
| Administration officer | The signed-on user who opens menu option 674 |
| Security system | The common security program called by the controller at start up |
| Batch scheduler | The queue that holds the submitted job until its scheduled time |

---

## 2. Epic Overview

| Epic | Theme | Stories |
|---|---|---|
| 1 | Controlled entry to the function | US-001 to US-003 |
| 2 | Naming the licensee to run | US-004 to US-008 |
| 3 | Protecting the monthly cycle | US-009 to US-013 |
| 4 | Choosing what kind of run, and when | US-014 to US-018 |
| 5 | Submitting the job and knowing it was accepted | US-019 to US-022 |

---

## 3. Epic 1 - Controlled Entry To The Function

### US-001 Only permitted staff can open the function

**As an** administration officer, **I want** the menu option to refuse me unless
I hold the right for this program, **so that** licensee monthly runs cannot be
started by staff who are not authorised to start them.

- **Priority:** Must
- **Basis:** BR-001
- **Acceptance criteria**
  - Given I do not hold the minimum level required for program SFC707 in system
    SCH, When I select the menu option, Then the function ends and no screen and
    no batch job appears.
  - Given I hold the required level, When I select the menu option, Then the
    processing screen is displayed.
  - Given the security check does not return "OK", When the controller receives
    the result, Then it stops before any submission can happen.

### US-002 I can only run the licensees I am linked to

**As an** administration officer, **I want** the system to check that the
licensee I name is one of mine, **so that** I cannot run another licensee's
royalty cycle.

- **Priority:** Must
- **Basis:** BR-002
- **Acceptance criteria**
  - Given I am linked to licensee 12, When I enter licensee 12 and press F7,
    Then the authorisation check passes.
  - Given I am linked to licensee 12, When I enter licensee 30 and press F7,
    Then the panel shows "You are not authorised to access this Id.Pls check.",
    the licensee field is highlighted, and no job is submitted.

### US-003 I can see whose cycle I am about to run

**As an** administration officer, **I want** the licensee name to appear beside
the number I type, **so that** I can see I have picked the right licensee before
the run starts.

- **Priority:** Should
- **Basis:** BR-005
- **Acceptance criteria**
  - Given I enter a valid licensee number and press F7, When the panel is
    redisplayed or the run proceeds, Then the licensee description from the
    licensee master is shown on the same line as the licensee number.
  - Given the licensee number is not on the licensee master, When I press F7,
    Then the description line is cleared and the unknown licensee message is
    shown.

---

## 4. Epic 2 - Naming The Licensee To Run

### US-004 The licensee number is mandatory

**As an** administration officer, **I want** to be told when I have not named a
licensee, **so that** I never submit a run with no subject.

- **Priority:** Must
- **Basis:** BR-003
- **Acceptance criteria**
  - Given the licensee number is blank or zero, When I press F7, Then the panel
    shows "Licensee Id must be entered.", the licensee field is highlighted, and
    the panel waits for me again.

### US-005 Only real licensee numbers are accepted

**As an** administration officer, **I want** out-of-range licensee numbers
rejected, **so that** a typing mistake cannot start a meaningless run.

- **Priority:** Must
- **Basis:** BR-004
- **Acceptance criteria**
  - Given I enter 100 or more as the licensee number, When I press F7, Then the
    panel shows "Licenseee Id must be <=99." and no job is submitted.
  - Given I enter a number between 1 and 99, When I press F7, Then this check
    passes and the later licensee checks are applied.

### US-006 An unknown licensee is refused

**As an** administration officer, **I want** a licensee number that does not
exist refused, **so that** the batch job is never started for a licensee that
has no records.

- **Priority:** Must
- **Basis:** BR-005
- **Acceptance criteria**
  - Given the licensee number is not on the licensee master, When I press F7,
    Then the panel shows "Licensee Id not valid Id." and no job is submitted.

### US-007 The run month is the current month

**As an** administration officer, **I want** the run to be tied to the current
month, **so that** I cannot accidentally re-run a closed period.

- **Priority:** Must
- **Basis:** BR-006
- **Acceptance criteria**
  - Given today is in March 2020, When I press F7 with any value in the month
    field, Then the run that is submitted is for 202003 regardless of what I
    typed.
  - Given I type a month other than the current month, When I press F7, Then
    the submitted job still carries the current month.

### US-008 The month must not be a future month

**As an** administration officer, **I want** a future month rejected, **so that**
a run is never scheduled against data that does not exist yet.

- **Priority:** Could
- **Basis:** BR-007, BR-008
- **Acceptance criteria**
  - Given the month value resolves to a month later than the current month,
    When the panel validates it, Then "Year/Month must not be for FUTURE month
    !" is shown.
  - Given the month value does not resolve to a real first day of a month, When
    the panel validates it, Then "Year/Month must be in YYYYMM format." is
    shown.
  - Note: because of BR-006 the month is always the current month, so in the
    delivered program these two criteria cannot be reached from the keyboard.

---

## 5. Epic 3 - Protecting The Monthly Cycle

### US-009 A licensee can only be processed once per month

**As an** administration officer, **I want** a second attempt for a licensee and
month blocked, **so that** payroll and royalty figures are not produced twice.

- **Priority:** Must
- **Basis:** BR-010
- **Acceptance criteria**
  - Given the licensee is already recorded as processed for the month, When I
    press F7, Then the panel shows "Licensee Yr/Mth data had already processed,
    please check !" and no job is submitted.
  - Given the licensee is not recorded as processed, When I press F7, Then this
    check passes.

### US-010 The data must be there before the run

**As an** administration officer, **I want** the run blocked when the monthly
licensee detail data has not been captured, **so that** the batch job never runs
against an empty month.

- **Priority:** Must
- **Basis:** BR-009
- **Acceptance criteria**
  - Given no accepted licensee detail record exists for that licensee and month,
    When I press F7, Then the panel shows "Licensee Yr/Mth data does not
    exist.Not allow to process." and no job is submitted.
  - Given the detail data exists, When I press F7, Then this check passes.

### US-011 No run after the payroll cut-off day

**As a** royalty supervisor, **I want** licensee processing blocked once the
teacher payroll day for the month has arrived, **so that** payroll and royalty
numbers stay consistent.

- **Priority:** Must
- **Basis:** BR-012
- **Acceptance criteria**
  - Given the current month has no payroll processing calendar row, When the
    panel opens, Then "Teacher payroll process date rec not found in table." is
    shown and the panel can never be accepted.
  - Given the payroll processing day for the current month is the 20th and today
    is the 20th or later, When the panel opens, Then "Not allow to process after
    teacher payroll procss date." is shown and the panel can never be accepted.
  - Given the payroll processing day is the 20th and today is the 19th, When I
    complete the panel and press F7, Then this check does not stop the run.

### US-012 The cut-off block is stated to the user

**As an** administration officer, **I want** to be told why I cannot run, **so
that** I know whether to wait, to fix data, or to go to another function.

- **Priority:** Should
- **Basis:** BR-012, section 11 of the Business Rules Wiki
- **Acceptance criteria**
  - Given the cut-off test has failed once, When I press F7 again after any
    correction, Then the same cut-off message is shown again and the panel stays
    blocked for this session.
  - Note: the panel gives no way to continue past a failed cut-off check, and
    no message text explains what to do next.

### US-013 Nothing on this screen changes data

**As an** administration officer, **I want** the panel to only validate and
request, **so that** I can leave the screen midway without leaving partial
results behind.

- **Priority:** Must
- **Basis:** BR-020
- **Acceptance criteria**
  - Given I open the panel, complete it and press F1, When the function ends,
    Then no database record has been added, changed or removed by this function.
  - Given the panel reports a validation failure, When I leave with F1, Then no
    repair of any kind is needed, because nothing was written.

---

## 6. Epic 4 - Choosing What Kind Of Run And When

### US-014 I must say whether this is a trial or an actual run

**As an** administration officer, **I want** to choose trial or actual
processing explicitly, **so that** I can test a licensee month before committing
it.

- **Priority:** Must
- **Basis:** BR-011
- **Acceptance criteria**
  - Given the option is blank, When I press F7, Then the panel shows "Please
    specify processing option !" and no job is submitted.
  - Given the option is not 1 and not 2, When I press F7, Then the panel shows
    "Please specify 1=Trial processing, 2=Actual Processing." and no job is
    submitted.
  - Given the option is 1 or 2, When I press F7, Then the value is passed to the
    submitted job unchanged.

### US-015 I can defer the run to a later date and time

**As a** royalty supervisor, **I want** to schedule the run for a quiet time,
**so that** the month end work does not compete with daytime counter activity.

- **Priority:** Must
- **Basis:** BR-013, BR-016, BR-017
- **Acceptance criteria**
  - Given I supply both a run date and a run time and press F7, When the
    controller submits the job, Then the job is submitted with that scheduled
    date and scheduled time and does not start immediately.
  - Given I leave both blank and press F7, When the controller submits the job,
    Then the job is submitted to run immediately.

### US-016 A deferred run must name both a date and a time

**As a** royalty supervisor, **I want** half-specified schedules rejected, **so
that** I never think a run is deferred when it will in fact run at once.

- **Priority:** Must
- **Basis:** BR-013
- **Acceptance criteria**
  - Given I enter a run date and leave the run time zero, When I press F7, Then
    the panel shows "Run at Time can only be 0 if the Run at Date is blank.".
  - Given I enter a run time and leave the run date zero, When I press F7, Then
    the panel shows "Invalid Run at Date entered.".

### US-017 A deferred run cannot be in the past

**As a** royalty supervisor, **I want** past dates and past times rejected, **so
that** I am not left waiting for a job that will never be released.

- **Priority:** Must
- **Basis:** BR-014, BR-015
- **Acceptance criteria**
  - Given the run date is earlier than today, When I press F7, Then the panel
    shows "Run at Date cannot be before Current Date.".
  - Given the run date is today and the run time is earlier than the current
    clock time, When I press F7, Then the panel shows "Invalid Run at Time
    entered.".
  - Given the run date is today and the run time is later than the current clock
    time, When I press F7, Then the schedule is accepted.
  - Given the run time is greater than 235959, or has more than 59 minutes or 59
    seconds, When I press F7, Then the panel shows "Invalid Run at Time
    entered.".
  - Given the run date is not a real calendar date, When I press F7, Then the
    panel shows "Invalid Run at Date entered.".
  - Given the run date year is outside the supported range, When I press F7,
    Then the date utility's own message is shown on the error line.

### US-018 The screen tells me what I am committing to

**As an** administration officer, **I want** the panel to state plainly what the
submitted job will do, **so that** I do not press Accept without understanding
the consequences.

- **Priority:** Should
- **Basis:** Screen text of SFC707FM, format SCRN1
- **Acceptance criteria**
  - Given the panel is displayed, When I look at rows 10 to 19, Then the panel
    states that submitting the process submits teacher payroll, royalty, teacher
    teaching hour and enrolment count processing, and that an error listing
    stops processing.
  - Given the panel is displayed, When I look at row 8, Then the option help
    text reads "(1=Trial, 2=Actual Processing)".

---

## 7. Epic 5 - Submitting The Job And Knowing It Was Accepted

### US-019 Accepting submits exactly one job

**As an** administration officer, **I want** Accepting the panel to submit the
processing job, **so that** the licensee month is actually processed.

- **Priority:** Must
- **Basis:** BR-016
- **Acceptance criteria**
  - Given every validation has passed, When I press F7, Then exactly one job
    named SFC702JQ is submitted, carrying my licensee number, the licensee
    number, the month and the processing option.
  - Given every validation has passed, When the job is submitted, Then it is
    placed on the batch queue resolved from option 8228 of the job queue options
    table.

### US-020 Cancelling submits nothing

**As an** administration officer, **I want** a way to back out, **so that** I can
leave the panel when I have changed my mind.

- **Priority:** Must
- **Basis:** BR-018
- **Acceptance criteria**
  - Given the panel is displayed, When I press F1, Then the controller stops,
    no queue is resolved and no job is submitted.
  - Given the panel is displayed, When I press F3, Then the panel does not exit;
    the response is validated and the panel is redisplayed.

### US-021 I am told the job has been queued

**As an** administration officer, **I want** confirmation that my request was
accepted, **so that** I do not submit the run a second time.

- **Priority:** Should
- **Basis:** BR-019
- **Acceptance criteria**
  - Given the job has been submitted, When the function ends, Then the standard
    job-queue message is shown naming job SFC702JQ.

### US-022 Mistakes are explained one at a time, at the field

**As an** administration officer, **I want** each problem pointed at the field
that caused it, **so that** I can correct it without guessing.

- **Priority:** Should
- **Basis:** Section 7 validation rules V01 to V22
- **Acceptance criteria**
  - Given one or more fields are invalid, When I press F7, Then exactly one
    message is shown on the red error line and the responsible field is
    highlighted and reversed.
  - Given I correct the field and press F7 again, When another field fails,
    Then that field's message replaces the previous one and any earlier
    highlight is cleared.

---

## 8. Story To Rule Traceability

| Story | Title | Rule | Source location |
|---|---|---|---|
| US-001 | Only permitted staff can open the function | BR-001 | SFC707CL.CLP 30-39 |
| US-002 | I can only run the licensees I am linked to | BR-002 | SFC707.RPG 54-56, 149-154 |
| US-003 | I can see whose cycle I am about to run | BR-005 | SFC707.RPG 109-112, 155-163 |
| US-004 | The licensee number is mandatory | BR-003 | SFC707.RPG 139-142 |
| US-005 | Only real licensee numbers are accepted | BR-004 | SFC707.RPG 144-147 |
| US-006 | An unknown licensee is refused | BR-005 | SFC707.RPG 155-163 |
| US-007 | The run month is the current month | BR-006 | SFC707.RPG 83 |
| US-008 | The month must not be a future month | BR-007, BR-008 | SFC707.RPG 173-212 |
| US-009 | A licensee can only be processed once per month | BR-010 | SFC707.RPG 337, 352-363 |
| US-010 | The data must be there before the run | BR-009 | SFC707.RPG 365-369, 393-398 |
| US-011 | No run after the payroll cut-off day | BR-012 | SFC707.RPG 89-103, 125-136 |
| US-012 | The cut-off block is stated to the user | BR-012 | SFC707.RPG 89-103, 125-136 |
| US-013 | Nothing on this screen changes data | BR-020 | SFC707.RPG 18-24 |
| US-014 | Trial or actual must be chosen | BR-011 | SFC707.RPG 214-225 |
| US-015 | I can defer the run | BR-013, BR-016, BR-017 | SFC707.RPG 229-232; SFC707CL.CLP 63-79 |
| US-016 | A deferred run must name both date and time | BR-013 | SFC707.RPG 236-240, 298-302 |
| US-017 | A deferred run cannot be in the past | BR-014, BR-015 | SFC707.RPG 242-333 |
| US-018 | The screen tells me what I am committing to | Screen text | SFC707FM.DSPF 51-91 |
| US-019 | Accepting submits exactly one job | BR-016 | SFC707CL.CLP 56-79 |
| US-020 | Cancelling submits nothing | BR-018 | SFC707.RPG 119-122; SFC707CL.CLP 52 |
| US-021 | I am told the job has been queued | BR-019 | SFC707CL.CLP 82 |
| US-022 | Mistakes are explained one at a time | V01-V22 | SFC707.RPG 114-398 |

---

## 9. Stories This Module Does Not Satisfy

These are legitimate user needs that the delivered program does not meet. They
are recorded as gaps, not as implemented behaviour.

| Gap | Observed behaviour | Evidence |
|---|---|---|
| I want to process a month other than the current month | The month field is accepted visually but its value is always replaced by the current month | SFC707.RPG line 83 |
| I want F3 to take me back to the menu | F3 is captured but never acted on; the panel is simply redisplayed | SFC707FM.DSPF line 16; no F3 test in SFC707.RPG |
| I want to leave the panel once the cut-off has blocked me | Once the cut-off check has fired the panel stays blocked for the whole session; the only exit is F1 | SFC707.RPG 89-103, 116, 125-136 |
| I want the batch result on my screen | Only a "job submitted" message is shown; the outcome of the run is not reported back | SFC707CL.CLP 76-82 |
| I want to see or cancel a job I have already scheduled | This function offers no way to list or cancel a submitted job | No such code in SFC707CL.CLP |
| I want to run a whole group of licensees at once | Only one licensee per submission is accepted | SFC707FM.DSPF line 97; SFC707.RPG 139-163 |
| I want to know where the error listing produced by the run goes | Not shown by this function and not determinable from available source | SFC702JQ source unavailable |

---

## 9A. Embedded ERD (Business View)

The following is the complete content of SFC707-ERD.md, embedded verbatim.

---

# Process Licensee Monthly Data - Entity Relationship Diagram

**Menu Function:** 674 - Process Licensee Monthly Data
**Primary Program:** SFC707
**Document Type:** Entity Relationship Document (Business View)
**Document Version:** 1.0
**Prepared From:** OPM RPG / CL / DDS source code only

---

## Table of Contents

1. [Purpose And Scope](#1-purpose-and-scope)
2. [Entity Overview](#2-entity-overview)
3. [Entity Relationship Diagram](#3-entity-relationship-diagram)
4. [Entity Definitions](#4-entity-definitions)
5. [Relationships And Cardinality](#5-relationships-and-cardinality)
6. [Key Design Notes](#6-key-design-notes)
7. [Data Gaps And Missing Definitions](#7-data-gaps-and-missing-definitions)
8. [Diagram Index And Version History](#8-diagram-index-and-version-history)

---

## 1. Purpose And Scope

This document describes the data that the Process Licensee Monthly Data
function reads. The function is a submission gate: it reads seven files to
decide whether a monthly licensee run may be released to the batch queue, and
it writes nothing.

The diagram therefore models the read side of the monthly licensee cycle -
who the licensee is, who may run it, whether the month's data exists, whether
the month has already been run, and whether the payroll cut-off has passed.

The files that the submitted batch job SFC702JQ writes are outside the scope of
this document because that program's source is not available in this repository.

Two of the file definitions shown here come from DDS source that is present in
this repository (MENUCTL and SGMTRD, and the job queue options file as seen
through MENU16). The remaining four have no DDS in this repository; their
content is inferred from how this program uses them and is marked accordingly.

---

## 2. Entity Overview

| Entity | Physical file | Business meaning | Key used by this module | Access | Definition source |
|---|---|---|---|---|---|
| System menu control | MENUCTL | Supplies the banner and footer captions shown on every screen | Record number 1 | Read | DDS available |
| Job queue options | OPTIONS | Maps a menu option number to the batch queue that job submissions should use | Option 8228 | Read, through program MENU16 | Inferred from MENU16 |
| Licensee master | SFCMST | The licensee trading names on the system | Licensee number | Read | Inferred from usage |
| User licensee authorisation | SFRUAL | Which licensee a user is linked to, and therefore allowed to run | User licensee number plus licensee number | Read | Inferred from usage |
| Payroll and royalty calendar | SGMTRD | The payroll and royalty processing day for each processing month | Processing yr/mth | Read | DDS available |
| Licensee month processed log | SFLPRD | Proof that a licensee has already been processed for a month | Month plus licensee | Read | Inferred from usage |
| Licensee royalty detail ledger | SFRDTLL2 | The captured monthly licensee detail records that a run works from | Status plus month plus licensee | Read | Inferred from usage |

There is no entity that this function writes.

Two further boxes appear in the diagram for completeness. They are not physical
files and hold no rows: PANEL is the panel SCRN1 together with the values it
collects, and BATCHJOB is the request the controller places on the batch queue.
They are drawn because the values the user enters are what travel from the
screen into the submitted job, and that movement is the whole point of the
function.

---

## 3. Entity Relationship Diagram

```mermaid
erDiagram
    MENUCTL ||--|{ PANEL : "supplies banner and footer text"
    OPTIONS ||--o{ BATCHJOB : "supplies the target batch queue"
    SFCMST ||--o{ SFRUAL : "is authorised to users"
    SFCMST ||--o{ SFRDTLL2 : "owns monthly detail rows"
    SFCMST ||--o{ SFLPRD : "is processed month by month"
    SGMTRD ||--o{ SFLPRD : "sets the cut-off day"

    MENUCTL {
        char CTLNAM "system name"
        char CTLCTR "system name centred"
        char CTLSHT "short name"
        char CTLSCR "screen name"
        char CTLUS1 "fastpath user 01"
    }
    OPTIONS {
        dec CTLQS "menu option number"
        char CTLQDS "description"
        char CTLQST "status"
        char CTLQNV "queue name value"
        char CTLQED "queue element descriptor"
        char CTLQAL "resolved queue name"
    }
    SFCMST {
        dec WFID "licensee number"
        char SFFRDS "licensee name"
    }
    SFRUAL {
        dec INNUMB "user licensee number"
        dec WFID "licensee number"
    }
    SGMTRD {
        dec SGMYMN "processing yr mth"
        dec SGMPRD "payroll processing day"
        dec SGMRYD "royalty processing day"
        char SGMDSC "description"
        dec SGMCDT "creation date"
        dec SGMUDT "updated date"
    }
    SFLPRD {
        dec YYMM "processing yr mth"
        dec WFID "licensee number"
    }
    SFRDTLL2 {
        char STATUS "record status"
        dec YYMM "processing yr mth"
        dec WFID "licensee number"
    }
    PANEL {
        dec WFID "licensee id on screen"
        char WFDSC "licensee name on screen"
        dec YYMM "licensee data yr mth"
        char OPT "processing option"
        dec XXRUND "run at date"
        dec XRUNTM "run at time"
        char ERROR "error line"
    }
    BATCHJOB {
        dec INNUMB "user licensee number"
        dec FID "licensee number"
        dec YYMM "processing yr mth"
        char OPT "processing option"
    }
```

---

## 4. Entity Definitions

### 4.1 System menu control - MENUCTL

| Field | Length | Business meaning | Known to this module |
|---|---|---|---|
| CTLNAM | 40 | System name | Read and used to build a caption |
| CTLCTR | 40 | System name, centred | Displayed at the top of the panel |
| CTLSHT | 10 | Short system name | Not used |
| CTLSCR | 78 | Screen footer caption | Displayed at the bottom of the panel |
| CTLUS1 to CTLUS5 | 10 each | Fastpath commands | Not used |

The program chains the first record of the file. If that record is not found,
indicator 99 is left set and no caption is loaded; the panel is still displayed.

Definition source: DDS member MENUCTL, available in this repository.

### 4.2 Job queue options - OPTIONS

| Field | Length | Business meaning | Known to this module |
|---|---|---|---|
| CTLQS | 4 | Menu option number used as the lookup key | Value 8228 is requested |
| CTLQDS | 60 | Description of the queue entry | Passed through by the controller |
| CTLQST | 1 | Status of the entry | Passed through by the controller |
| CTLQNV | 103 | Queue name value | Passed through by the controller |
| CTLQED | 1 | Queue element descriptor | Passed through by the controller |
| CTLQAL | 10 | Resolved queue name | Returned and used as the submission queue |

This file is not opened by the panel program. It is opened by program MENU16,
which the controller calls to translate option 8228 into a batch queue name.

Definition source: inferred from the file and parameter declarations in the
available copy of MENU16. No DDS for OPTIONS exists in this repository.

### 4.3 Licensee master - SFCMST

| Field | Business meaning | Known to this module |
|---|---|---|
| Licensee number | The licensee's number; keyed access | Read, supplied from the screen |
| SFFRDS | The licensee name | Read and displayed on the panel |

The panel chains this file twice with the same key: once before the first
display, so the licensee name appears with the panel, and once during
validation, where a missing record produces "Licensee Id not valid Id."

Definition source: no DDS in this repository. Field meaning inferred from usage
only.

### 4.4 User licensee authorisation - SFRUAL

| Field | Business meaning | Known to this module |
|---|---|---|
| User licensee number | The licensee number attached to the signed-on user by the security program | Key part |
| Licensee number | The licensee the user wants to run | Key part |

One row per user-licensee pairing. The panel chains the pair and refuses the run
with "You are not authorised to access this Id.Pls check." when the pair is not
present. Nothing else in the row is read by this module, so the remaining
attributes of this file cannot be described from source.

Definition source: no DDS in this repository.

### 4.5 Payroll and royalty calendar - SGMTRD

| Field | Length | Business meaning | Known to this module |
|---|---|---|---|
| SGMYMN | 6,0 | Processing year and month, the file key | Read as the current month |
| SGMPRD | 2,0 | Payroll processing day of the month | Read; used as the cut-off day |
| SGMRYD | 2,0 | Royalty processing day of the month | Not used by this module |
| SGMDSC | 60 | Description | Not used |
| SGMCDT, SGMCTI, SGMCID | 8, 6, 5 | Creation date, time and user | Not used |
| SGMUDT, SGMUTI, SGMUID | 8, 6, 5 | Update date, time and user | Not used |

File text carried in the DDS: "Teacher Payroll/Royalty Processing Dates File".

Definition source: DDS member SGMTRD, available in this repository.

### 4.6 Licensee month processed log - SFLPRD

| Field | Business meaning | Known to this module |
|---|---|---|
| Processing month | The month that was processed | Key part, supplied by the panel |
| Licensee number | The licensee that was processed | Key part, supplied by the panel |
| Licensee identifier | A licensee grouping value | Named in commented-out code only; not used by live logic |

The panel chains month plus licensee. A found record means the licensee has
already been processed and the run is refused with message 08.

Definition source: no DDS in this repository. The live logic only needs the
key, so nothing further can be stated. The commented-out block that used to read
this file sequentially refers to a licensee identifier field, which is
documented in the Functional Specification but not modelled here as a confirmed
attribute.

### 4.7 Licensee royalty detail ledger - SFRDTLL2

| Field | Business meaning | Known to this module |
|---|---|---|
| STATUS | Record status; this module looks for the value "A" | Key part, set by the program |
| Processing month | The month the detail belongs to | Key part, the forced current month |
| Licensee number | The licensee the detail belongs to | Key part, from the screen |
| Licensee identifier | A licensee grouping value | Named in commented-out code only |

The panel chains status "A" plus month plus licensee. A missing record means the
monthly data has not been captured and the run is refused with message 11.

Definition source: no DDS in this repository.

---

## 5. Relationships And Cardinality

| From | To | Kind | Business reading | How the link is made in code |
|---|---|---|---|---|
| SFCMST | SFRUAL | one to many | A licensee may be authorised to several users | Both keyed by licensee number |
| SFCMST | SFRDTLL2 | one to many | A licensee has many monthly detail rows | Keyed by licensee number and month |
| SFCMST | SFLPRD | one to many | A licensee is processed once per month, giving one processed row per month | Keyed by licensee number and month |
| SGMTRD | SFLPRD | one to many | One calendar row for a month governs every licensee run recorded for that month | Both addressed by the current month |
| SFRUAL | PANEL | one to one | The entered licensee must match one authorisation row for the user | Chained by user number and licensee |
| MENUCTL | PANEL | one to many | One control record captions every panel | Chain of record 1 |
| OPTIONS | BATCHJOB | one to many | One queue option serves many submitted jobs | MENU16 chains option 8228 |
| SGMTRD | PANEL | one to one | The current month's calendar row decides whether the panel can be accepted | Chained by the current month |

Absolute cardinalities for rows that are not read by this module cannot be
stated from source. The table describes only the links this program exercises.

---

## 6. Key Design Notes

1. **Read-only gate.** Every file in this module is opened input only. There is
   no output file, no update, no add and no delete. The design puts all writing
   in the submitted batch program.
2. **The month is not user data.** The panel forces the current month onto the
   month field before validation. Any entity access keyed on month therefore
   always uses the system month, never a user supplied value.
3. **Two different notions of "already processed".** Presence of a row in
   SFLPRD means the run has already happened; presence of a status "A" row in
   SFRDTLL2 means the input data exists. Both must be true in opposite
   directions before a job is released: detail data must exist and the processed
   log must not exist.
4. **Authorisation is a pairing, not a level.** SFRUAL decides whether a user
   may run a licensee. It carries no privilege level, so authorisation is all or
   nothing per user and licensee.
5. **The calendar row is mandatory, not optional.** A month with no SGMTRD row
   blocks every licensee run for that month, because the program cannot evaluate
   the cut-off.
6. **The cut-off is evaluated once.** The calendar read happens before the panel
   is first shown, and its outcome is latched; see the defect notes in the
   Business Rules Wiki.
7. **No file level joins.** Every relationship is walked by a keyed chain from
   the program. There is no join, no subfile and no read of a related record
   list in this module.
8. **Two files are shared infrastructure.** MENUCTL and OPTIONS are used by the
   whole menu system, not by this module alone.

---

## 7. Data Gaps And Missing Definitions

| Item | Status | Effect on this document |
|---|---|---|
| DDS for SFCMST | Not found in this repository | Only the licensee number and the name field SFFRDS can be shown |
| DDS for SFRUAL | Not found in this repository | Only the two key fields can be shown |
| DDS for SFLPRD | Not found in this repository | Only the key fields can be shown; the file likely carries more processing attributes |
| DDS for SFRDTLL2 | Not found in this repository | Only the three key fields can be shown; the ledger detail columns are unknown |
| DDS for OPTIONS | Not found in this repository | Field list inferred from MENU16 parameter declarations |
| Files written by SFC702JQ | Not traceable | The write side of the licensee monthly cycle is not modelled anywhere in this document |
| Where the error listing of a failed run is written | Unable to determine from source code | The error listing entity is not modelled |

---

## 8. Diagram Index And Version History

### 8.1 Diagram index

| Figure | Content | Presented in |
|---|---|---|
| ER-1 | Entity relationship diagram of the files read by this module | Section 3, and section 9A of the Functional Specification |
| ER-2 | Data flow from screen to submitted job | Section 13 of the Functional Specification |
| ER-3 | Component and dependency graph | Sections 19 and 20 of the Functional Specification |

No image files are produced for this module; all diagrams are carried as text
diagram blocks inside the documents.

### 8.2 Version history

| Version | Date | Author | Change |
|---|---|---|---|
| 1.0 | 2026-12-20 | Reverse engineering from source | First issue. Entities derived from the file declarations and keyed reads in SFC707, and from the MENU16 call in SFC707CL |

---

## 10. Validation Rules

The complete catalogue with message text is in section 7 and section 10 of the
embedded Business Rules Wiki. This section restates the rules as a technical
summary of how each is implemented.

| No | Rule | Implementation | Cost of the check |
|---|---|---|---|
| V01 | Month not zero | Compare against zero | None, internal |
| V02 | Run time present implies run date present | Compare run date against zero | None, internal |
| V03 | Run date is a real calendar date | CALL DAT505 to build the internal date, then CALL IDATE to validate it | Two program calls |
| V04 | Run date year within the supported range | CALL DAT506, which also returns its own explanatory text | One program call |
| V05 | Run date not earlier than today | CALL DATCHG to the internal format, then compare century and date | One program call |
| V06 | Run date present implies run time present | Compare run time against zero | None, internal |
| V07 | Run time within a day | Compare against 0 and 235959 | None, internal |
| V08 | Minutes part valid | Divide the time by 100 and compare with 59 | None, internal |
| V09 | Seconds part valid | Copy the low order digits and compare with 59 | None, internal |
| V10 | Same day implies future time | Take the system clock and compare | None, internal |
| V11 | Month is a real month | Build the first day of the month, CALL DAT507 to reformat, CALL SGM525 to validate | Two program calls |
| V12 | Month year in range | CALL DAT506 | One program call |
| V13 | Month not in the future | Compare against the current month | None, internal |
| V14 | Option present | Compare against blank | None, internal |
| V15 | Option is 1 or 2 | Two comparisons | None, internal |
| V16 | Month not already processed | Chain SFLPRD on month plus licensee | One read |
| V17 | Monthly detail data exists | Chain SFRDTLL2 on status plus month plus licensee | One read |
| V18 | Payroll calendar row exists | Chain SGMTRD on the current month, once, before the first display | One read |
| V19 | Before the payroll cut-off day | Compare today's day of the month with the payroll day | None, internal |
| V20 | Licensee entered | Compare against zero | None, internal |
| V21 | Licensee within range | Compare against 100 | None, internal |
| V22 | Licensee authorised for the user | Chain SFRUAL on user licensee plus licensee | One read |
| V23 | Licensee exists | Chain SFCMST on the licensee number, twice | Two reads |

Seven of the twenty three rules depend on a shared utility program rather than
logic inside this module. Those utilities are listed in Appendix A.

---

## 11. Business Objects

| Business object | Realised as | What this module knows about it |
|---|---|---|
| Licensee | Licensee master record | Its number and its name |
| Licensee monthly data set | Rows of the royalty detail ledger for one month and one licensee | Only whether an accepted row exists |
| Monthly processing run | The submitted batch job | Its name, its queue, its schedule and its four parameters |
| Processing attempt | Nothing persistent | The panel keeps no log of attempts, accepted or refused |
| Payroll cut-off day | One field of the payroll calendar row for the month | The day number, used as a limit |
| Royalty cut-off day | Another field of the same calendar row | Not used by this module |
| User to licensee entitlement | Authorisation row pairing a user with a licensee | Only its presence or absence |
| Processed month record | Row of the licensee month processed log | Only its presence or absence |
| Error listing from a run | Produced by the batch job | Referred to by the screen note; not visible to this module |
| Trial result | Result of running with option 1 | Not visible to this module |

---

## 12. Database Analysis

| File | Purpose here | Read pattern | Volume touched per pass | Written |
|---|---|---|---|---|
| MENUCTL | Screen captions | Chain of record 1, once at start up | 1 record | No |
| SGMTRD | Payroll cut-off | Chain on the current month, once at start up | 1 record | No |
| SFCMST | Licensee name and existence | Chain on the licensee number, once at start up and once per validation pass | 1 to 2 records | No |
| SFRUAL | Entitlement | Chain on user plus licensee, once per pass | 1 record | No |
| SFLPRD | Re-run guard | Chain on month plus licensee, once per pass | 1 record | No |
| SFRDTLL2 | Data existence guard | Chain on status plus month plus licensee, once per pass | 1 record | No |
| OPTIONS | Submission queue | Read by MENU16 on option 8228, once after acceptance | 1 record | No |

Observations:

1. No file is opened for output anywhere in the module. There is no output
   specification in the RPG.
2. All database access is single-record keyed access. There is no range read, no
   sequential read and no subfile.
3. The licensee master is read twice with the same key: once to prepare the
   caption before the first display and once during validation to decide whether
   the licensee exists.
4. Reads that decide a business outcome are repeated on every panel pass. For a
   user who presses F7 several times, the same four files are re-read each time.
5. The two guard files, the processed log and the royalty detail ledger, have no
   DDS in this repository, so only their key parts can be stated with certainty.

---

## 13. Data Flow

```mermaid
flowchart LR
    U[Signed-on user] -->|licensee, option, schedule| P[Panel SCRN1]
    P -->|read| M[MENUCTL captions]
    P -->|read| C[SFCMST licensee master]
    P -->|read| A[SFRUAL entitlement]
    P -->|read| T[SGMTRD payroll calendar]
    P -->|read| D[SFRDTLL2 monthly detail]
    P -->|read| L[SFLPRD processed log]
    P -->|key and answers| K[Controller SFC707CL]
    K -->|option 8228| Q[OPTIONS queue table]
    Q -->|queue name| K
    K -->|submit with schedule| J[Batch job SFC702JQ]
    J -->|writes| X[Payroll, royalty, teaching hour and enrolment data]
    X -.->|next month only| P
```

Notes on the flow:

1. The flow is one directional. Nothing comes back from the batch job to this
   function.
2. The only path from the panel to the batch subsystem is the accept key.
3. The dashed link shows that the effect of a run is visible to this function
   only later, when the processed log already contains the month.

---

## 14. User Interface Analysis

| Aspect | Finding |
|---|---|
| Screen count | One, format SCRN1 |
| Navigation keys offered | F1 cancel, F7 accept |
| Return key | Legend promises "Cmd 01 = Return"; the program does not act on F3, so the legend is wrong |
| Help | No help text, no help key handling, no program help reference |
| Rollup and rolldown | Specified at file level but the format has no subfile, so they have no effect |
| Print | File level PRINT keyword with no print format, so print screen is unavailable in practice |
| Error presentation | One red 60 character line at row 20, one message at a time |
| Field level feedback | The failing field is reversed and highlighted |
| Colour use | White captions, yellow date, option and clock, cyan input fields, blue and pink warning block, red error line and accept legend |
| Blank handling | Input fields are all binary numeric or single character; blanks collapse to zero, and zero is what the checks test |
| Long values | The licensee field accepts three digits although the business ceiling is two digits, so a three digit entry is rejected by message 17 rather than by the field |
| Warning content | Rows 14 to 19 explain, in two colours, what the submission does and that an error listing stops processing |
| Repeat protection | None at the user interface level; the processed log is what prevents a real second run |

---

## 15. Reports Produced

This function produces no report and spools no output.

| Item | Finding |
|---|---|
| Print files | None |
| Screen print | Not usable, no print format is defined |
| Reports from the submitted job | The screen note says an error listing is produced; where it goes cannot be determined from available source |
| Journaling of this function | None |

---

## 16. External Interfaces

| Interface | Direction | Detail |
|---|---|---|
| Job submission | Out | A batch job named SFC702JQ is submitted to the queue resolved from option 8228 |
| Scheduled execution | Out | The submitted job carries the scheduled date and time when both were supplied |
| Security program | In | SGM580 supplies the user's licensee number, level, sequence number and a return code |
| Menu captions | In | MENUCTL record 1 |
| Job queue message | Out | MSGJOBQ is called to present the queued message |
| Date utilities | In | DATGET, DAT505, DAT506, DAT507, DAT508, DATCHG, IDATE, SGM525 |
| Program to program calls | In and out | Only the seven parameter interface described in section 2.2 |
| No outbound service, no network call, no data queue, no SQL | - | None of these appear in the source |

---

## 17. Error Handling

| Layer | Behaviour |
|---|---|
| Panel validation failures | One message on the red line, the responsible field flagged, panel redisplayed. No logging, no history |
| Database read failure | Not handled. A file that cannot be opened or a record that cannot be read leaves an indicator set; only the not-found case is tested. A hard input-output error would escape to the controller and then to the menu |
| Controller errors | No monitor statement and no escape message handling. A failing queue lookup or submit would end the function with an error presented by the system |
| Batch job failure | Outside this module. The screen note tells the user that an error listing stops processing |
| Recovery | None needed in this module, because it writes nothing |
| Latched failure | The payroll cut-off failure cannot be cleared from the panel; the user must leave with F1 and return on a day that is still within the cut-off, or the calendar row must be corrected |

---

## 18. Security And Audit

| Control | Implementation |
|---|---|
| Function level access | SGM580, system "SCH", program "SFC707", minimum level 1, called by the controller before the panel is reached |
| Data level access | SFRUAL pairing of the user's licensee number with the entered licensee number |
| Enforcement point | Both checks happen before any submission; neither can be bypassed from the panel |
| Separation of duty | A user can only submit runs for their own licensees; the payroll cut-off applies to everyone equally |
| Trial before actual | The option field lets a user prove a month with option 1 before committing option 2 |
| Audit trail in this module | None. The panel records no evidence of who attempted what, and nothing is journaled |
| Audit trail outside this module | The submitted job carries the submitting user profile, and the batch program writes the processed log; both are outside the source available here |
| Password or credential handling | None in this module |

---

## 19. Call Hierarchy

```mermaid
flowchart TD
    MENU[Menu option 674] --> CLP[SFC707CL controller]
    CLP --> SGM580[SGM580 security check]
    CLP --> RPG[SFC707 panel program]
    RPG --> MENUCTLF[(MENUCTL)]
    RPG --> DATGET[DATGET system date]
    RPG --> DAT508[DAT508 add century]
    RPG --> DAT507[DAT507 reformat date]
    RPG --> DAT505[DAT505 expand date]
    RPG --> IDATE[IDATE validate date]
    RPG --> DAT506[DAT506 validate year]
    RPG --> DATCHG[DATCHG convert date]
    RPG --> SGM525[SGM525 validate date]
    RPG --> SGMTRDF[(SGMTRD)]
    RPG --> SFCMSTF[(SFCMST)]
    RPG --> SFRUALF[(SFRUAL)]
    RPG --> SFLPRDF[(SFLPRD)]
    RPG --> SFRDTLL2F[(SFRDTLL2)]
    RPG --> FM[SFC707FM SCRN1]
    CLP --> MENU16[MENU16 resolve job queue]
    MENU16 --> OPTIONSF[(OPTIONS)]
    CLP --> SBMJOB[Submit job SFC702JQ]
    SBMJOB --> JOB[SFC702JQ batch program]
    CLP --> MSGJOBQ[MSGJOBQ queued message]
```

---

## 20. Component Dependency

```mermaid
flowchart TD
    subgraph Panel layer
        FM[SFC707FM display file]
        RPG[SFC707 panel logic]
    end
    subgraph Controller layer
        CLP[SFC707CL]
    end
    subgraph Shared services
        SEC[SGM580 security]
        QRY[MENU16 queue lookup]
        MSG[MSGJOBQ message]
        DT[Date utilities DATGET DAT505 DAT506 DAT507 DAT508 DATCHG IDATE SGM525]
    end
    subgraph Data read only
        DB1[(MENUCTL)]
        DB2[(SGMTRD)]
        DB3[(SFCMST)]
        DB4[(SFRUAL)]
        DB5[(SFLPRD)]
        DB6[(SFRDTLL2)]
        DB7[(OPTIONS)]
    end
    subgraph Batch layer
        JOB[SFC702JQ]
    end
    CLP --> SEC
    CLP --> RPG
    CLP --> QRY
    CLP --> MSG
    CLP --> JOB
    RPG --> FM
    RPG --> DT
    RPG --> DB1
    RPG --> DB2
    RPG --> DB3
    RPG --> DB4
    RPG --> DB5
    RPG --> DB6
    QRY --> DB7
```

---

## 21. Logical Architecture

| Layer | Component | Responsibility | Failure behaviour |
|---|---|---|---|
| Menu | Option 674 | Present the function | Not in scope |
| Controller | SFC707CL | Authorise, call the panel, submit, inform | Stops on a failed authorisation; no other handling |
| Presentation | SFC707FM SCRN1 | Collect five values, display one message | None of its own |
| Application | SFC707 | Enforce the twenty six decision rules, return one key | Redisplay on any failure |
| Shared services | Security, date utilities, queue lookup, message | Provide checks and text | Any failure surfaces as an unhandled error |
| Data | Seven read only files | Supply facts | Missing records are treated as a business answer, not as an error |
| Batch | SFC702JQ | Do the work | Outside this module |

The architecture is a classic two tier panel plus controller plus batch design.
Nothing in the panel is reusable; everything reusable has been pushed into the
shared utilities.

---

## 22. Diagram Index

| Figure | Type | Section | Content |
|---|---|---|---|
| 1 | Flowchart | 5 | Full process flow from menu selection to job submission |
| 2 | Entity relationship diagram | 9A | Files read by this module and their relationships |
| 3 | Data flow diagram | 13 | Movement of values between user, panel, files and batch job |
| 4 | Call hierarchy | 19 | Every program and file this module touches |
| 5 | Component dependency | 20 | Layered dependency view |
| 6 | Logical architecture | 21 | Table, not a diagram, for completeness |

All diagrams are text diagram blocks. No image files are generated for this
module.

---

## 23. Technical Observations

### 23.1 Comment column audit

Every record of SFC707.RPG was classified by column 7 only, in line with the
fixed format parsing rule for this repository.

| Class | Records |
|---|---|
| Total records | 426 |
| Column 7 blank, therefore active code | 297 |
| Column 7 asterisk, therefore comment | 129 |
| Column 7 minus, therefore commented out code | 0 |

Marks that appear in the sequence number area, columns 1 to 5, are change
markers, not comments. They include the numeric markers 11030, 16067, 24045,
10108 and 11030 plus the vertical bar mark. Records carrying such a mark with a
blank column 7 are active code and have been documented as behaviour, not as
dead logic. A question mark or replacement character in column 1 of the header
records is an artifact of the character conversion of the staged copy, not a
comment marker.

### 23.2 The forced month makes three validations unreachable

At line 83 the current month is copied over the processing month. The month is
then validated for zero, format, year range and future values at lines 168 to
212. Since the value at that point is always the current month, messages 01, 06
and 07 can never be produced from user input. The month field on the screen is
still an updatable field, which is misleading.

### 23.3 The payroll cut-off latch

The cut-off is evaluated once, at lines 89 to 103, before the panel is displayed
for the first time. Its outcome is remembered in indicators 19 and 20. After
every display, lines 125 to 136 turn those latches into messages 12 and 13 and
send the user back to the panel. The reset at line 116 clears indicators 21 to 27
only, so indicators 19 and 20 are never cleared. Consequence: once a month has
no calendar row, or the cut-off day has arrived, no keystroke combination can be
accepted in that session.

### 23.4 The F3 return key is captured but ignored

The format codes CF01 and CF07 and the legend says "Cmd 01 = Return", but no
test of indicator 03 exists in the program. Only the cancel key at line 119 and
the accept test at line 400 leave the panel. Pressing F3 runs the validation
chain and redisplays.

### 23.5 Return key asymmetry between panel and controller

The panel returns "KA" for cancel and "KG" for accept. The controller tests only
for "KA" at CLP line 52 and submits for any other value. The behaviour is correct
today because those are the only two values the panel can return, but the
controller would submit on an unexpected return value.

### 23.6 Commented out code retained in production

Recorded here as required by the source analysis standard.

| Lines | What was removed and replaced |
|---|---|
| 338 to 351 | The old sequential scan of the processed log, which read every record for the month and tested a licensee identifier against 3, 5 and 99 |
| 356 to 359 | A nested loop around the found record test |
| 370 to 392 | The old sequential scan of the royalty detail ledger, which used a key list of status, month and a fixed licensee identifier value of 3, and tested a licensee identifier against 3, 5 and 99 |
| CLP 46 to 47 | The earlier call to SFC707, without the licensee parameter, stamped 11/03/20 |

These match the header change "Chg LID to <= 99 from 5" and the change that
introduced the direct keyed reads.

### 23.7 Message numbering inconsistency

The message list uses two digit identifiers. Most of the program refers to them
without the leading zero, for example message 01 as ERR,1 and message 02 as
ERR,2, while messages 09 and 10 are referred to as ERR,09 and ERR,10. The
identifiers themselves are consistent; only the reference style differs.

### 23.8 Utility message length mismatch

At lines 262 to 267 the year range utility is called with a 34 character message
field, and its text is then copied into the 60 character error line. This is the
only place in the program where a message that is not one of the seventeen
defined messages can reach the screen.

### 23.9 Both licensee identity messages use the same field flag

Messages 14, 15, 16 and 17 all raise indicator 25. This is correct behaviour but
means four different problems are presented with the same visual emphasis.

### 23.10 Spelling carried forward from source

Message 01 reads "Licencee", message 13 reads "procss" and message 17 reads
"Licenseee". These are reproduced exactly in every document of this set. They
should not be corrected silently if the messages are ever regenerated.

### 23.11 Performance

A single accept costs six file reads, eight utility program calls and one panel
write, all before the job is submitted. Nothing is cached between passes. For an
interactive user correcting several fields the same reads repeat, but the load is
small and there is no performance concern evident in the design.

### 23.12 Portability and structure notes

1. The program is OPM RPG, fixed format, with the calculation specifications
   using the free form conditional mnemonics available in OPM rather than modern
   structured syntax throughout; both styles appear.
2. The error messages are compiled into the program as an extended indicator
   list rather than held in message files, so message changes require a recompile.
3. No named constants are used for the queue option 8228 or the job name, which
   appear as literals in the controller.
4. The display file uses REFFLD references to MENUCTL for the two caption
   fields, which is why the caption fields are only correct after the MENUCTL
   chain succeeds.


## Appendix A - Dependency Inventory

Availability marks follow the classification used across this repository:
"Available" means the source is present in this repository; "Available (CTLSRC)"
means the object lives in BIBASSRC/CTLSRC and is treated as always available;
"Not found" means it was searched for and is absent.

### A.1 Programs

| Dependency | Called by | Purpose | Availability | Source seen in this repository |
|---|---|---|---|---|
| SGM580 | SFC707CL | Common security check; supplies the user's licensee number and the return code | Available | _SUBPROGRAMS\SGM580.rpg, also copies in two module folders |
| SFC707 | SFC707CL | The panel program itself | Available | This module |
| SFC707FM | SFC707 | Display file for the panel | Available | This module |
| MENU16 | SFC707CL | Translate a menu option into a job queue name | Available (CTLSRC) | SST930_Print_Student_IU_Transaction\MENU16.rpg |
| MSGJOBQ | SFC707CL | Show the standard "job queued" message | Available (CTLSRC) | _SUBPROGRAMS\MSGJOBQ\MSGJOBQ.CLP |
| SFC702JQ | Submitted by SFC707CL | The batch program that performs the licensee monthly processing | Not found | Absent from the repository |
| DATGET | SFC707 | Return the system date | Available | _SUBPROGRAMS\DATGET.clp |
| DAT508 | SFC707 | Attach the century to a date | Available | _SUBPROGRAMS\DAT508.rpg |
| DAT507 | SFC707 | Reformat a date between formats | Available (CTLSRC) | _SUBPROGRAMS\DAT507.rpg |
| DAT505 | SFC707 | Expand or contract a date between six and eight digits | Available | _SUBPROGRAMS\DAT505.rpg |
| IDATE | SFC707 | Validate a date | Available | _SUBPROGRAMS\IDATE.rpg |
| DAT506 | SFC707 | Validate the year of a date and return explanatory text | Available | _SUBPROGRAMS\DAT506.rpg |
| DATCHG | SFC707 | Convert a date between internal formats | Available | _SUBPROGRAMS\DATCHG.rpg |
| SGM525 | SFC707 | Validate a date format | Available | _SUBPROGRAMS\SGM525.rpg |

### A.2 Files

| File | Used by | Purpose | Availability | Definition source |
|---|---|---|---|---|
| MENUCTL | SFC707, and every panel in the system | Menu and banner captions | Available | _SUBPROGRAMS\MENUCTL.pf |
| OPTIONS | MENU16 | Menu option to job queue mapping | Not found | Field list inferred from MENU16 |
| SGMTRD | SFC707 | Teacher payroll and royalty processing days | Available | _SUBPROGRAMS\SGMTRD.pf |
| SFCMST | SFC707 | Licensee master | Not found | No DDS in the repository |
| SFRUAL | SFC707 | User to licensee authorisation | Not found | No DDS in the repository |
| SFLPRD | SFC707 | Licensee month processed log | Not found | No DDS in the repository |
| SFRDTLL2 | SFC707 | Licensee royalty detail ledger | Not found | No DDS in the repository |

### A.3 Missing dependencies and their consequence

| Missing item | Consequence for this specification |
|---|---|
| SFC702JQ | The actual monthly processing cannot be documented. What trial mode does differently, what the error listing contains, where it is spooled, and whether the run is commit controlled are all unknown |
| SFCMST | The licensee master attributes, its key length and its other status fields are unknown |
| SFRUAL | Whether the authorisation file carries levels, effective dates or expiry is unknown |
| SFLPRD | What the processed log stores beyond its key, for example who ran it and when, is unknown |
| SFRDTLL2 | The composition of the monthly licensee detail is unknown, so the data this run consumes cannot be described |
| OPTIONS | Which physical queue option 8228 resolves to is unknown |

---

---

## Appendix B - Source Listings

The three listings below are the complete staged copies of the members that make up
this function. Two changes have been made and nothing else: a line number gutter has
been added so that the line references used throughout this specification can be
checked, and any byte that the character conversion of the staged copy could not
represent has been shown as a question mark so that this document stays plain ASCII.
Trailing blanks have been removed and a source line that is blank is shown as its
gutter number with nothing after it. Every column position before the last non blank
character is preserved exactly, which matters because fixed format RPG and DDS are
column sensitive.

### B.1 SFC707CL.CLP - controller

Control language controller, 83 records.

```
   1 | /*===================================================================*/
   2 |              PGM
   3 | 
   4 |              DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
   5 |              DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
   6 |              DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
   7 |              DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
   8 |              DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
   9 |              DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
  10 |              DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC707')
  11 |              DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
  12 |              DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
  13 |              DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
  14 |              DCL        VAR(&YYMM) TYPE(*DEC) LEN(6 0)
  15 |              DCL        VAR(&YYMMC) TYPE(*CHAR) LEN(6)
  16 |              DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
  17 | 
  18 |              DCL        VAR(&FID) TYPE(*DEC) LEN(3 0)
  19 |              DCL        VAR(&FIDC) TYPE(*CHAR) LEN(3)
  20 |              DCL        VAR(&OPT) TYPE(*CHAR) LEN(1)
  21 | 
  22 |              DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
  23 |              DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
  24 |              DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
  25 |              DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
  26 |              DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
  27 |              DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)
  28 | 
  29 |              DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
  30 |              DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
  31 |              DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
  32 |              DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)
  33 | 
  34 | 
  35 | /*===================================================================*/
  36 | /*  Retrieve School User ID                                          */
  37 | /*===================================================================*/
  38 |              RTVUSRPRF  RTNUSRPRF(&ASUSR)
  39 |              CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
  40 |                           &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
  41 |              IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
  42 | /*                                                                   */
  43 | /*===================================================================*/
  44 | /*   Call initial program                                            */
  45 | /*===================================================================*/
  46 |  /***        CALL       PGM(SFC707) PARM(&INNBR &KEY1 &YYMM +
  47 |                           &XRUNDT &XRUNTM &OPT)           11/03/20  **/
  48 | 
  49 |              CALL       PGM(SFC707) PARM(&INNBR &KEY1 &FID &YYMM +
  50 |                           &XRUNDT &XRUNTM &OPT)
  51 | 
  52 |              IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
  53 |       /*************************************************************/
  54 |       /****  Get Option Value to determine the Name of the JOBQ ****/
  55 |       /*************************************************************/
  56 |              CHGVAR     VAR(&CTLQS) VALUE(8228)
  57 | 
  58 |              CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
  59 |                           &CTLQNV &CTLQED &CTLQAL)
  60 | 
  61 |              CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)
  62 | 
  63 |              CHGVAR     VAR(&INNBRC) VALUE(&INNBR)
  64 |              CHGVAR     VAR(&FIDC) VALUE(&FID)
  65 |              CHGVAR     VAR(&YYMMC) VALUE(&YYMM)
  66 |              CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
  67 |              CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
  68 | 
  69 |              /** to submit job as batch job **/
  70 | 
  71 |              IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
  72 |                           THEN(SBMJOB CMD(CALL PGM(SFC702JQ) +
  73 |                           PARM(&INNBRC &FIDC &YYMMC &OPT)) +
  74 |                           JOB(SFC702JQ) JOBQ(&JOBQ) +
  75 |                           SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))
  76 | 
  77 |              ELSE       CMD(SBMJOB CMD(CALL PGM(SFC702JQ) +
  78 |                           PARM(&INNBRC &FIDC &YYMMC &OPT)) +
  79 |                           JOB(SFC702JQ) JOBQ(&JOBQ))
  80 | 
  81 |              CALL       PGM(MSGJOBQ) PARM('SFC702JQ')
  82 | 
  83 |  END:        ENDPGM
```

### B.2 SFC707.RPG - panel program

OPM RPG fixed format panel program, 426 records. Column 7 blank means the record is active code.

```
   1 |     ?H****************************************************************
   2 |     ?H* Program Name : SFC707                                        *
   3 |     ?H* Written By   : TeeCH                                         *
   4 |     ?H* Written Date : 17 Jan 2011                                   *
   5 |     ?H* Description  : Process Monthly Licencee Data                 *
   6 |     ?H*--------------------------------------------------------------*
   7 |     ?H* MODIFIED By  : TeeCH                                         *
   8 |     ?H* MODIFIED ON  : 06 Oct 2011                                   *
   9 |     ?H* Description  : Added Class# field                            *
  10 |     ?H*--------------------------------------------------------------*
  11 |     ?H* Date     Name     Description                                *
  12 |     ?H* 240415  TAYLH    Check rec processed or no rec exist         *
  13 |     ?H* 200516  TAYLH    Add fields in SFLPRD                        *
  14 |     ?H* 160617  TAYLH    Chk teacher payroll proc date > run date    *
  15 |     ?H* 101018  TAYLH    Chg LID to <= 99 from 5                     *
  16 |     ?H* 110320  TAYLH    Allow user to select ID to process          *
  17 |     ?H*--------------------------------------------------------------*
  18 |      FSFC707FMCF  E                    WORKSTN
  19 |      FMENUCTL IF  E                    DISK
  20 | 16067FSGMTRD  IF  E           K        DISK
  21 |      FSFLPRD  IF  E           K        DISK
  22 | 24045FSFRDTLL2IF  E           K        DISK
  23 | 11030FSFCMST  IF  E           K        DISK
  24 | 11030FSFRUAL  IF  E           K        DISK
  25 |     ?F*******************************************************
  26 |      E                    ERR     1  20 60               ERROR MESSAGE
  27 |     ?E*******************************************************
  28 |      I           SDS
  29 |      I*           PROGRAM DATA STRUCTURE
  30 |      I                                     *PROGRAM QPROG                 Screen
  31 |      I                                     *PARMS   QPARMS                Number
  32 |      I                                      244 253 QJOBN                 System
  33 |      I                                      254 263 QUSER                 System
  34 |     ?I***** Input Specification ***************************************
  35 |      I            DS
  36 |      I                                        1   60YYMM1
  37 |      I                                        1   40INYY1
  38 |      I                                        5   60INMM1
  39 |     ?I** DATE - YYYYMMDD
  40 |      I            DS
  41 |      I                                        1   80TEMDAT
  42 |      I                                        1   60TEMMM
  43 |      I                                        7   80TEMDD
  44 |      I*=====================================================================
  45 |      C           *ENTRY    PLIST
  46 |      C                     PARM           INNUMB  50
  47 |      C                     PARM           CMDKEY  2
  48 | 11030C                     PARM           FID     30
  49 |      C                     PARM           YYMM    60
  50 |      C                     PARM           XRUNDT
  51 |      C                     PARM           XRUNTM
  52 |      C                     PARM           OPT     1
  53 |      C*
  54 | 11030C           KUAL1     KLIST
  55 |   |  C                     KFLD           INNUMB
  56 | 11030C                     KFLD           WFID
  57 |      C*
  58 |      C*
  59 |      C           1         CHAINMENUCTL              99
  60 |      C*
  61 |      C                     MOVEL*BLANKS   XGFNAM 40
  62 |      C                     MOVELCTLNAM    XGFNAM
  63 |      C*
  64 |     ?C* Get the screen system date with the century inclusive
  65 |     ?C*
  66 |      C                     CALL 'DATGET'
  67 |      C                     PARM 0         QDATE   60       system date
  68 |     ?C*
  69 |      C                     Z-ADD0         XCENT   10       system cent
  70 |      C                     Z-ADD0         XDATE   60       system date
  71 |      C                     CALL 'DAT508'
  72 |      C                     PARM           SCDATE           With Century
  73 |      C                     TIME           TTIME   60
  74 |      C*
  75 |      C                     CALL 'DAT507'
  76 |      C                     PARM SCDATE    INDATE  80
  77 |      C                     PARM 'DMY'     INFORM  3
  78 |      C                     PARM 'YMD'     OTFORM  3
  79 |      C                     PARM           OTDATE  80
  80 |      C                     Z-ADDOTDATE    CURDTE  80       System Date
  81 |      C*
  82 |      C                     MOVELCURDTE    CURYM   60
  83 | 16067C                     Z-ADDCURYM     YYMM
  84 | 16067C                     Z-ADD0         CURDY   20
  85 |   |  C                     MOVE CURDTE    CURDY
  86 |   |  C*
  87 |   |  C*To Retrieve Processing Date from SGMTRD
  88 |   |  C*
  89 |   |  C                     SETOF                     1921
  90 |   |  C           CURYM     CHAINSGMTRD               87
  91 |   |  C  N87                Z-ADDSGMPRD    PDAY    20
  92 |   |  C   87                DO
  93 |   |  C                     SETON                     1921
  94 |   |  C                     MOVELERR,12    ERROR
  95 |   |  C                     GOTO START
  96 |   |  C                     ENDDO
  97 |   |  C*
  98 |   |  C                     SETOF                     2021
  99 |   |  C           CURDY     IFGE PDAY
 100 |   |  C                     SETON                     2021
 101 |   |  C                     MOVELERR,13    ERROR
 102 |   |  C                     GOTO START
 103 | 16067C                     ENDIF
 104 |      C*
 105 |      C                     Z-ADDSCDATE    XXRUND           run at date
 106 |      C                     Z-ADD0         XRUNTM           run at time
 107 |      C                     Z-ADDQDATE     XRUNDT  60       run at date
 108 |      C*
 109 | 11030C                     Z-ADDFID       WFID
 110 |   |  C                     MOVEL*BLANK    WFDSC
 111 |   |  C           WFID      CHAINSFCMST               98
 112 | 11030C  N98                MOVELSFFRDS    WFDSC
 113 |  ?   C*
 114 |  ?   C           START     TAG
 115 |      C                     EXFMTSCRN1
 116 |      C                     MOVEA'0000000' *IN,21
 117 |      C                     MOVEL*BLANKS   ERROR
 118 |      C*
 119 |      C   KA                DO
 120 |      C                     MOVE 'KA'      CMDKEY
 121 |      C                     GOTO END
 122 |      C                     ENDDO                           KA
 123 | 16067C*
 124 |   |  C* Teacher payroll process date rec not found,
 125 |   |  C           *IN19     IFEQ '1'
 126 |   |  C                     SETON                     21
 127 |   |  C                     MOVELERR,12    ERROR
 128 |   |  C                     GOTO START
 129 |   |  C                     ENDIF
 130 |   |  C*
 131 |   |  C* Teacher payroll process date <= System date,
 132 |   |  C           *IN20     IFEQ '1'
 133 |   |  C                     SETON                     21
 134 |   |  C                     MOVELERR,13    ERROR
 135 |   |  C                     GOTO START
 136 | 16067C                     ENDIF
 137 |      C*
 138 |     ?C* Validate Satellite Id
 139 | 11030C           WFID      IFEQ 0
 140 |   |  C                     MOVELERR,14    ERROR
 141 |   |  C                     SETON                     25
 142 |   |  C                     GOTO START
 143 |   |  C                     ELSE
 144 |   |  C           WFID      IFGE 100
 145 |   |  C                     MOVELERR,17    ERROR
 146 |   |  C                     SETON                     25
 147 |   |  C                     GOTO START
 148 |   |  C                     ENDIF
 149 |   |  C           KUAL1     CHAINSFRUAL               98
 150 |   |  C   98                DO
 151 |   |  C                     MOVELERR,16    ERROR
 152 |   |  C                     SETON                     25
 153 |   |  C                     GOTO START
 154 |   |  C                     ENDDO
 155 |   |  C           WFID      CHAINSFCMST               98
 156 |   |  C  N98                MOVELSFFRDS    WFDSC
 157 |   |  C  N98                Z-ADDWFID      FID
 158 |   |  C   98                DO
 159 |   |  C                     MOVEL*BLANK    WFDSC
 160 |   |  C                     MOVELERR,15    ERROR
 161 |   |  C                     SETON                     25
 162 |   |  C                     GOTO START
 163 |   |  C                     ENDDO
 164 | 11030C                     ENDIF
 165 |  ?   C*
 166 |     ?C*
 167 |     ?C* Validate Process Yr/Mth
 168 |      C           YYMM      IFEQ *ZERO
 169 |      C                     MOVELERR,1     ERROR
 170 |      C                     SETON                     21
 171 |      C                     GOTO START
 172 |      C                     ELSE
 173 |      C                     Z-ADD0         TEMDAT
 174 |      C                     Z-ADD0         TEMMM
 175 |      C                     Z-ADD0         TEMDD
 176 |      C                     Z-ADDYYMM      TEMMM
 177 |      C                     Z-ADD01        TEMDD
 178 |      C                     Z-ADDTEMDAT    XYYMM   80        YMD
 179 |      C                     Z-ADD0         ZYYMM   80        DMY
 180 |      C                     CALL 'DAT507'
 181 |      C                     PARM XYYMM     INDATE  80
 182 |      C                     PARM 'YMD'     INFORM  3
 183 |      C                     PARM 'DMY'     OTFORM  3
 184 |      C           ZYYMM     PARM           OTDATE  80        DMY
 185 |      C*
 186 |     ?C*  In valid DDMMYYYY format
 187 |      C                     MOVEL*BLANKS   ERRFDT
 188 |      C                     CALL 'SGM525'
 189 |      C                     PARM ZYYMM     INDATE  80       DMY
 190 |      C                     PARM           ERRFDT  1
 191 |      C           ERRFDT    IFEQ 'Y'
 192 |      C                     MOVELERR,6     ERROR
 193 |      C                     SETON                     21
 194 |      C                     GOTO START
 195 |      C                     ENDIF
 196 |     ?C*  in valid year range
 197 |      C                     MOVEL*BLANKS   ERRFDT
 198 |      C                     CALL 'DAT506'
 199 |      C                     PARM ZYYMM     INDATE  80       DMY
 200 |      C                     PARM           ERRFDT  1
 201 |      C                     PARM           ERROR
 202 |      C           ERRFDT    IFEQ 'Y'
 203 |      C                     SETON                     21
 204 |      C                     GOTO START
 205 |      C                     ENDIF
 206 |      C                     ENDIF                           WFRMTH<>0
 207 |      C*
 208 | 16067C           YYMM      IFGT CURYM
 209 |   |  C                     MOVELERR,7     ERROR
 210 |   |  C                     SETON                     21
 211 |   |  C                     GOTO START
 212 | 16067C                     ENDIF
 213 |      C*
 214 |      C           OPT       IFEQ *BLANK
 215 |      C                     MOVELERR,09    ERROR
 216 |      C                     SETON                     24
 217 |      C                     GOTO START
 218 |      C                     ENDIF
 219 |      C*
 220 |      C           OPT       IFNE '1'
 221 |      C           OPT       ANDNE'2'
 222 |      C                     MOVELERR,10    ERROR
 223 |      C                     SETON                     24
 224 |      C                     GOTO START
 225 |      C                     ENDIF
 226 |     ?C*
 227 |     ?C** to skip validation if run at date & time are zero
 228 |     ?C*
 229 |      C           XXRUND    IFEQ 0
 230 |      C           XRUNTM    ANDEQ0
 231 |      C                     GOTO SKIP
 232 |      C                     ENDIF                           xxrund=0
 233 |     ?C*
 234 |     ?C** to validate run at date
 235 |     ?C*
 236 |      C           XXRUND    IFEQ 0
 237 |      C                     SETON                     22
 238 |      C                     MOVELERR,2     ERROR
 239 |      C                     GOTO START
 240 |      C                     ELSE                            xxrund<>0
 241 |     ?C*
 242 |      C                     Z-ADD0         XRUNCN  10       run at cent
 243 |      C                     Z-ADD0         XRUNDT  60       run at date
 244 |      C                     CALL 'DAT505'
 245 |      C                     PARM 0         XRUNCN           run at cent
 246 |      C                     PARM 0         XRUNDT           run at date
 247 |      C                     PARM           XXRUND           run at date
 248 |     ?C*
 249 |      C                     CALL 'IDATE'
 250 |      C                     PARM           XRUNDT           run at date
 251 |      C                     PARM *BLANK    ERRYN   1        error y/n?
 252 |      C                     PARM 'SYS'     XNFORM           in format
 253 |      C           ERRYN     IFEQ 'Y'
 254 |      C                     SETON                     22
 255 |      C                     MOVELERR,2     ERROR
 256 |      C                     GOTO START
 257 |      C                     ENDIF                           erryn='y'
 258 |      C                     ENDIF                           xxrund=0
 259 |     ?C*
 260 |     ?C** to validate run at date year
 261 |     ?C*
 262 |      C                     CALL 'DAT506'
 263 |      C                     PARM           XXRUND           run at date
 264 |      C                     PARM *BLANK    XERROR  1        error y/n?
 265 |      C                     PARM *BLANK    ERRMSG 34        error msg
 266 |      C           XERROR    IFEQ 'Y'
 267 |      C                     MOVELERRMSG    ERROR
 268 |      C                     SETON                     22
 269 |      C                     GOTO START
 270 |      C                     ENDIF                           xerror='y'
 271 |     ?C*
 272 |      C                     Z-ADD0         SCHCEN  10       run at cent
 273 |      C                     Z-ADD0         SCHDAT  60       run at date
 274 |      C                     CALL 'DATCHG'
 275 |      C                     PARM XRUNDT    XNDATE  60       in date
 276 |      C                     PARM 'SYS'     XNFORM  3        in format
 277 |      C                     PARM 'YMD'     OTFORX  3        out format
 278 |      C           SCHDAT    PARM 0         OTDATX  60       out date
 279 |      C           SCHCEN    PARM 0         OTCENT  10       out century
 280 |     ?C*
 281 |     ?C** to validate run at date <= current date
 282 |     ?C*
 283 |      C           SCHCEN    IFLT XCENT
 284 |      C                     SETON                     22
 285 |      C                     MOVELERR,3     ERROR
 286 |      C                     GOTO START
 287 |      C                     ENDIF                           schcen<xcent
 288 |     ?C*
 289 |      C           SCHCEN    IFEQ XCENT
 290 |      C           SCHDAT    ANDLTXDATE
 291 |      C                     SETON                     22
 292 |      C                     MOVELERR,3     ERROR
 293 |      C                     GOTO START
 294 |      C                     ENDIF                           schcen=xcent
 295 |     ?C*
 296 |     ?C** to validate run at time
 297 |     ?C*
 298 |      C           XRUNTM    IFEQ 0
 299 |      C                     SETON                     23
 300 |      C                     MOVELERR,4     ERROR
 301 |      C                     GOTO START
 302 |      C                     ENDIF                           xruntm=0
 303 |     ?C*
 304 |      C           XRUNTM    IFLT 0
 305 |      C           XRUNTM    ORGT 235959
 306 |      C                     SETON                     23
 307 |      C                     MOVELERR,5     ERROR
 308 |      C                     GOTO START
 309 |      C                     ENDIF                           xruntm<0
 310 |     ?C*
 311 |      C           XRUNTM    DIV  100       XMINUT  20       minutes
 312 |      C                     Z-ADDXRUNTM    XSECND  20       seconds
 313 |     ?C*
 314 |      C           XMINUT    IFGT 59
 315 |      C                     SETON                     23
 316 |      C                     MOVELERR,5     ERROR
 317 |      C                     GOTO START
 318 |      C                     ENDIF                           xminut>59
 319 |     ?C*
 320 |      C           XSECND    IFGT 59
 321 |      C                     SETON                     23
 322 |      C                     MOVELERR,5     ERROR
 323 |      C                     GOTO START
 324 |      C                     ENDIF                           xsecnd>59
 325 |     ?C*
 326 |      C                     TIME           QTIME   60       system time
 327 |      C           SCHCEN    IFEQ XCENT
 328 |      C           SCHDAT    ANDEQXDATE
 329 |      C           XRUNTM    ANDLTQTIME
 330 |      C                     SETON                     23
 331 |      C                     MOVELERR,5     ERROR
 332 |      C                     GOTO START
 333 |      C                     ENDIF                           schcen=xcent
 334 |     ?C*
 335 |     ?C           SKIP      TAG
 336 |      C*
 337 | 24045C                     SETOF                     12
 338 |   |  C***        YYMM      CHAINSFLPRD               98
 339 | 24055C**N98                DO
 340 | 11030C** 24055   YYMM      SETLLSFLPRD
 341 |   |  C**   |     YYMM      READESFLPRD                   98
 342 |   |  C**   |     *IN98     DOWEQ'0'
 343 | 11030C** 24055   SFLLID    IFGE 3
 344 |   |  C** 10108   SFLLID    ANDLE5
 345 |   |  C** 10108   SFLLID    ANDLE99
 346 |   |  C*                    SETON                     12
 347 |   |  C*                    LEAVE
 348 |   |  C*                    ENDIF
 349 |   |  C*          YYMM      READESFLPRD                   98
 350 | 11030C**10108              ENDDO
 351 |   |  C*
 352 |   |  C           KPRDL1    KLIST
 353 |   |  C                     KFLD           YYMM
 354 |   |  C                     KFLD           WFID
 355 |   |  C           KPRDL1    CHAINSFLPRD               98
 356 |   |  C*
 357 |   |  C* If payroll details found
 358 |   |  C  N98                DO
 359 | 11030C***12  24045         DO
 360 |      C                     MOVELERR,8     ERROR
 361 |      C                     SETON                     21
 362 |      C                     GOTO START
 363 |      C                     ENDDO
 364 |      C*
 365 | 24045C           KDTLL2    KLIST
 366 |   |  C                     KFLD           STATUS
 367 | 24045C                     KFLD           YYMM
 368 | 11030C                     KFLD           WFID
 369 | 24045C                     MOVEL'A'       STATUS  1
 370 | 24045C*
 371 | 11030C** 24045   KDTLL3    KLIST
 372 |   |  C*                    KFLD           STATUS
 373 |   |  C*                    KFLD           YYMM
 374 |   |  C*                    KFLD           FRFID
 375 | 11030C** 24045             Z-ADD3         FRFID   30
 376 |   |  C*
 377 |   |  C** 24045             SETOF                     13
 378 |   |  C** 24045   KDTLL3    SETLLSFRDTLL2
 379 |   |  C*          KDTLL2    READESFRDTLL2                 98
 380 |   |  C*          *IN98     DOWEQ'0'
 381 | 24045C*          SFRLID    IFGE 3
 382 | 10108C***        SFRLID    ORLE 5
 383 | 10108C**         SFRLID    ORLE 99
 384 | 24045C**                   SETON                     13
 385 |   |  C**                   LEAVE
 386 |   |  C**                   ENDIF
 387 |   |  C***        KDTLL2    READESFRDTLL2                 98
 388 |   |  C***24045             ENDDO
 389 |   |  C*
 390 |   |  C* If Rec do not exist for process
 391 | 11030C**N13 24045          DO
 392 |      C*
 393 | 11030C           KDTLL2    CHAINSFRDTLL2             98
 394 | 11030C   98                DO
 395 |      C                     MOVELERR,11    ERROR
 396 |      C                     SETON                     21
 397 |      C                     GOTO START
 398 |      C                     ENDDO
 399 |     ?C*
 400 |      C  NKG                GOTO START
 401 |     ?C*
 402 |      C                     MOVE 'KG'      CMDKEY
 403 |      C*
 404 |      C           END       TAG
 405 |      C                     SETON                     LR
 406 |      C*
 407 |      O* T A B L E S
 408 |      O*=====================================================================
 409 | **
 410 |      Licencee Data Yr/Mth cannot be blank !                 01
 411 |                 Invalid Run at Date entered.                02
 412 |          Run at Date cannot be before Current Date.         03
 413 |    Run at Time can only be 0 if the Run at Date is blank.   04
 414 |                Invalid Run at Time entered.                 05
 415 |            Year/Month must be in YYYYMM format.             06
 416 |    Year/Month must not be for FUTURE month !                07
 417 |   Licensee Yr/Mth data had already processed, please check !08
 418 |  Please specify processing option !                         09
 419 |  Please specify 1=Trial processing, 2=Actual Processing.    10
 420 |  Licensee Yr/Mth data does not exist.Not allow to process.  11
 421 |  Teacher payroll process date rec not found in table.       12
 422 |  Not allow to process after teacher payroll procss date.    13
 423 |  Licensee Id must be entered.                               14
 424 |  Licensee Id not valid Id.                                  15
 425 |  You are not authorised to access this Id.Pls check.        16
 426 |  Licenseee Id must be <=99.                                 17
```

### B.3 SFC707FM.DSPF - display file

Display file DDS, one format, 102 records.

```
   1 |      A*%%TS  SD  20200311  083805  TAYLH       REL-V7R3M0  5770-WDS
   2 |      A*  91/05/15  09:42:41    VINCENT     REL-R03M00  5728-PW1
   3 |      A*            13:19:47    QPGMR       REL-R08M00  5714-UT1
   4 |      A*%%EC
   5 |      A                                      DSPSIZ(24 80 *DS3)
   6 |      A                                      CHGINPDFT
   7 |      A                                      MSGLOC(24)
   8 |      A                                      PRINT
   9 |      A                                      ROLLUP(88)
  10 |      A                                      ROLLDOWN(89)
  11 |      A*  91/05/15  09:42:41    VINCENT     REL-R03M00  5728-PW1
  12 |      A*            13:19:47    QPGMR       REL-R08M00  5714-UT1
  13 |      A          R SCRN1
  14 |      A*%%TS  SD  20200311  082638  TAYLH       REL-V7R3M0  5770-WDS
  15 |      A                                      CF07
  16 |      A                                      CF01
  17 |      A                                      KEEP
  18 |      A                                  2  2'SFC707'
  19 |      A                                      COLOR(WHT)
  20 |      A            CTLCTR    R        O  1 18REFFLD(CTLCTR MENUCTL)
  21 |      A                                      DSPATR(RI)
  22 |      A                                      COLOR(WHT)
  23 |      A                                  2 18'       Process Licensee Data      -
  24 |      A                                            '
  25 |      A                                      DSPATR(RI)
  26 |      A                                      COLOR(WHT)
  27 |      A            CTLSCR    R        O 21  2REFFLD(CTLSCR MENUCTL)
  28 |      A                                      COLOR(WHT)
  29 |      A                                      DSPATR(UL)
  30 |      A                                  1 65'Date:'
  31 |      A                                      COLOR(WHT)
  32 |      A                                  2 65'Time:'
  33 |      A                                      COLOR(WHT)
  34 |      A                                  2 71TIME
  35 |      A                                      COLOR(YLW)
  36 |      A            SCDATE         8Y 0O  1 71DSPATR(HI)
  37 |      A                                      COLOR(YLW)
  38 |      A                                      EDTWRD('  /  /    ')
  39 |      A                                 22  2'Cmd 01 = Return'
  40 |      A                                      COLOR(WHT)
  41 |      A            ERROR         60A  O 20 11COLOR(RED)
  42 |      A                                  6  7'Licensee Data Yr/Mth:'
  43 |      A                                      COLOR(WHT)
  44 |      A            YYMM           6Y 0B  6 29
  45 |      A  21                                  DSPATR(RI)
  46 |      A  21                                  DSPATR(PC)
  47 |      A                                      COLOR(TRQ)
  48 |      A                                      EDTCDE(Z)
  49 |      A                                 22 65'Cmd 07 = Accept'
  50 |      A                                      COLOR(RED)
  51 |      A                                 10 14'To Set Schedule Date/Time'
  52 |      A                                      DSPATR(UL)
  53 |      A                                      COLOR(PNK)
  54 |      A                                 11 14'Run At Date.:'
  55 |      A                                      COLOR(WHT)
  56 |      A                                 12 14'Run At Time.:'
  57 |      A                                      COLOR(WHT)
  58 |      A            XXRUND         8Y 0B 11 28EDTWRD('  /  /    ')
  59 |      A                                      COLOR(TRQ)
  60 |      A  22                                  DSPATR(RI)
  61 |      A  22                                  DSPATR(PC)
  62 |      A            XRUNTM         6Y 0B 12 28EDTWRD('  :  :  ')
  63 |      A                                      COLOR(TRQ)
  64 |      A  23                                  DSPATR(RI)
  65 |      A  23                                  DSPATR(PC)
  66 |      A                                 11 39'(dd/mm/yyyy)'
  67 |      A                                      COLOR(WHT)
  68 |      A                                 12 37'(hh:mm:ss)'
  69 |      A                                      COLOR(WHT)
  70 |      A                                  6 36'(yyyymm)'
  71 |      A                                      COLOR(WHT)
  72 |      A                                 14  8'Note: Please note that by Submitti-
  73 |      A                                      ng this process, you are SUBMITTING'
  74 |      A                                      COLOR(BLU)
  75 |      A                                 15 14'Teacher Payroll,Royalty,Teacher Te-
  76 |      A                                      aching Hour and Enrolment count'
  77 |      A                                      COLOR(BLU)
  78 |      A                                 16 14'process.'
  79 |      A                                      COLOR(BLU)
  80 |      A                                 17 14'This program will produce error li-
  81 |      A                                      sting if there is any and'
  82 |      A                                      COLOR(PNK)
  83 |      A                                 18 14'processing will be stopped. Please-
  84 |      A                                       refer to your listing for more'
  85 |      A                                      COLOR(PNK)
  86 |      A                                 19 14'information'
  87 |      A                                      COLOR(PNK)
  88 |      A                                  8  7'Processing Option...:'
  89 |      A                                      COLOR(WHT)
  90 |      A                                  8 36'(1=Trial, 2=Actual Processing)'
  91 |      A                                      COLOR(PNK)
  92 |      A            OPT            1A  B  8 29COLOR(YLW)
  93 |      A  24                                  DSPATR(RI)
  94 |      A  24                                  DSPATR(PC)
  95 |      A                                  4  7'Licensee Id.........:'
  96 |      A                                      COLOR(WHT)
  97 | 11030A            WFID           3Y 0B  4 29EDTCDE(4)
  98 |   |  A  25                                  DSPATR(RI)
  99 |   |  A                                      DSPATR(UL)
 100 |   |  A  25                                  DSPATR(PC)
 101 |   |  A                                      COLOR(BLU)
 102 | 11030A            WFDSC         40A  O  4 36
```

---

## Appendix C - Document And Prompt Version History

| Version | Date | Document set | Basis |
|---|---|---|---|
| 1.0 | 2026-12-20 | Business Rules Wiki, User Stories, ERD, Complete Functional Specification | Business View prompt standard v2, applied to the three staged source members only |

Prompt and standard references used:

| Reference | Use |
|---|---|
| 00_PROMPTS\BUSINESS_VIEW_PROMPT.md | Document standard v2: menu name as title, business prose, no field names or indicator numbers in narrative sections |
| 00_PROMPTS\GUIDED_WORKFLOW.md | Three phase workflow: analyse, document, verify |
| S601_S765_DOC_BUILD_INSTRUCTIONS.md | Batch build rules for this run, including the embedded document requirement and the ASCII and line ending constraints |
| AGENTS.md | Fixed format parsing rule, dependency availability classification, output folder layout |

Constraints honoured in this document set:

| Constraint | How it was met |
|---|---|
| ASCII only | All four files contain only characters in the range 32 to 126 plus line feeds |
| No byte order mark | Files written as plain ASCII |
| Line feed only | No carriage return characters in any delivered file |
| No image files | All diagrams are text diagram blocks |
| No guessing | Unknowns are stated as "Unable to determine from source code" or listed in Appendix A.3 |
| Embedded documents | Sections 8, 9 and 9A carry the three standalone documents verbatim |

---

## Appendix D - Program Call Matrix

Rows call the columns. A blank cell means no direct call.

| Caller | SGM580 | SFC707 | MENU16 | MSGJOBQ | SFC702JQ | DATGET | DAT508 | DAT507 | DAT505 | DAT506 | DATCHG | IDATE | SGM525 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| SFC707CL | Yes | Yes | Yes | Yes | Submit | - | - | - | - | - | - | - | - |
| SFC707 | - | - | - | - | - | Yes | Yes | Yes | Yes | Yes | Yes | Yes | Yes |
| MENU16 | - | - | - | - | - | - | - | - | - | - | - | - | - |

Notes:

1. SFC702JQ is reached by a submit command, not by a call, which is why the cell
   reads "Submit".
2. MENU16 reads the OPTIONS file directly and calls nothing.
3. SFC707 calls DAT506 twice, once for the month and once for the run date, and
   calls DAT507 twice, once at start up and once for the month check.
4. The commented out call from the controller to SFC707 with the older parameter
   list is not counted.

---

*End of specification.*
