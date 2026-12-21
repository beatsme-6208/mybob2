# SXM669 -- Satellite Examiner Payment Reports
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

The following diagrams are to be saved separately in the `diagrams\` folder. Each section
below contains a placeholder showing exactly where each diagram should be inserted.

| Figure | File | Section | Description | Mermaid source |
|---|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5. Process Flow | Main process flow of SXM669 | Section 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20. Component Dependency Diagram | Components and their dependencies | Section 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19. Program Call Hierarchy | Program call hierarchy | Section 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.5 ERD Diagram | Entity relationship diagram | Section 12.5 |

Status of all figures: to be rendered separately (no images generated in this build).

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

SXM669 is the Satellite Examiner Payment Reports module (S698) of the Yamaha Music (Asia)
AS/400 Music School Administration System. It is an interactive, read-only selection
screen for the satellite (franchise) examination family. The user enters an exam period
(YYYYMM); the program lists the satellite exam codes from that period onward (one row per
distinct exam code, with exam number and description); the user marks the rows to report
with an 'X' (or uses Select All); and pressing Accept submits one background print job per
marked exam code. Each job runs the shared Examiner Fee Report program (SXM651, YMS and
Satellite variants) with the satellite site flag 999 on the centrally configured job
queue.

The module performs no data maintenance. It is the satellite counterpart of the YMS
Examiner Payment Reports module (SXM652); the two staged programs are identical except
for the program name, display file name, and the site flag passed to the report driver
(999 here, 0 in the YMS module).

No CLP wrapper is staged for this module: the RPG program is the direct entry point and
no in-program authorisation (SGM580/GETUSR) call exists in the staged entry path.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged | Purpose |
|---|---|---|---|---|
| SXM669.RPG | OPM RPG (fixed format) | 223 | Yes -- 01_SOURCE_FILE\SXM669_Satellite_Examiner_Payment_Reports\ | Selection screen, validation, batch submission |
| SXM669FM.DSPF | DDS Display File | 84 | Yes -- same folder | SCRN1 (header), SCRN2 (subfile), SCRN3 (overlay) |
| (entry CLP for S698) | CLP | - | Not found -- no CLP member in staged folder | Launch path: Unable to determine from source code |
| SXM651CL.CLP | CLP | 30 | Yes -- 01_SOURCE_FILE\SXM652_YMS_Examiner_Payment_Reports\ | Downstream batch report driver (job queue lookup + SBMJOB) |
| SXM651JQ.CLP | CLP | 14 | Yes -- same folder | Downstream print job driver (OVRPRTF + CALL SXM651) |
| SXM651.RPG | OPM RPG | 1123 | Yes -- same folder | Downstream Examiner Fee Report print program (YMS and Satellite) |

### 1.2 Scope

This document covers the SXM669 staged sources (RPG + DSPF) and the full downstream call
tree reachable from it: the report driver SXM651CL, the print driver SXM651JQ, the print
program SXM651, and the shared utilities DATE10, DAT507, SGM525, DAT506, MENU16, MENUCTL.
The detailed contents of the SXM651 report (layout, calculations) are documented in the
YMS Examiner Payment Reports module (SXM652/SXM651); this document covers the report only
to the extent reachable from S698 (parameters, print file overrides, job submission).
External dependencies are catalogued in Appendix A.

---

## 2. Program Overview

### 2.1 SXM669 -- Selection Screen and Batch Submission RPG

| Attribute | Value |
|---|---|
| Program Name | SXM669 |
| Program Type | OPM RPG (fixed-format RPG/400) |
| Lines | 223 (67 column-7 comment lines, 0 column-7 continuation lines) |
| Purpose | Exam period entry, satellite exam code selection, per-selection submission of the Examiner Fee Report to batch |
| Entry Parameters | None visible in source (no *ENTRY PLIST); the program is called directly (no CLP staged) |
| Subroutines | NEWOPT (reload the exam code list), LDSFLE (load the subfile) |
| Files Accessed | SXM669FM (display, control format SCRN3, subfile control SCRN2/SCRN1), SXMEPRL1 (read, keyed by exam period), SGMEXM (read, chain by exam number), MENUCTL (read, control record) |
| External Calls | DATE10 (system date), DAT507 (date conversion, twice), SGM525 (calendar-date validation), DAT506 (year-range validation), SXM651CL (batch report driver, once per selected exam code) |
| Data Maintenance | None -- read-only on all files |

### 2.2 SXM669FM -- Display File

| Attribute | Value |
|---|---|
| File Name | SXM669FM |
| File Type | DDS Display File |
| Lines | 84 |
| Record Formats | SCRN1 (subfile control header: title, date/time, exam period, list column header), SCRN2 (subfile rows: Sel, exam code, exam number, exam description), SCRN3 (overlay: command-key legends, error line, screen name) |
| Screen Title | "Generate Satellite Examiner Payment Rpt" (SCRN1, rows 1-2) |
| Subfile | SCRN2, 14 rows (SFLSIZ 14, SFLPAG 13), record-number field driven by the screen subfile locator |
| Command Keys | CF01 (Return), CF07 (Accept), CF06 (Select All); field-changed key CF02 (CHANGE) |
| Message Area | Row 24 (MSGLOC 24); program error line at row 21 (60 characters, red) |
| Last Modified | 2015-12-17 by TAYLH (TS comment in SXM669FM.DSPF) |

### 2.3 Entry Point (No CLP Staged)

No CLP member is staged in the module folder. The staged entry point is the RPG program
SXM669 itself, called directly by the calling menu or job. How the menu invokes the
program (command, parameters, job type): Unable to determine from source code. No
SGM580/GETUSR authorisation call exists in the staged entry path; access is enforced by
the calling menu and IBM i object authority.

### 2.4 Downstream Components (SXM651CL / SXM651JQ / SXM651)

| Attribute | SXM651CL | SXM651JQ | SXM651 |
|---|---|---|---|
| Type | CL | CL | OPM RPG |
| Lines | 30 | 14 | 1123 |
| Called by | SXM669 (once per selected exam code) | SXM651CL via SBMJOB (background) | SXM651JQ |
| Parameters | exam number (6-digit decimal), exam period (6-digit decimal), site flag (3-digit decimal; 999 from this module) | same three, character | same three, character |
| Function | Resolves the job queue name from menu control value 8228 via MENU16; submits SXM651JQ to that queue | Sets print overrides (SXM651RP: page size unlimited, 15 CPI; SXM651R2: page size unlimited, 10 CPI) and calls SXM651 | Examiner Fee Report, YMS and Satellite: reads the exam period and royalty/examiner files and prints on three printer files |
| Auth check | None | n/a (job) | None |

---

## 3. Functional Specification

### 3.1 Initialization

| Field | Description |
|---|---|
| Function | Program start-up |
| Processing | 1. Chain the MENUCTL control record (miss ignored) to obtain the system name and screen name shown on the screen. 2. Close MENUCTL. 3. Call DATE10 to retrieve the current system date with century. 4. Call DAT507 to convert the date to day-month-year order for the header display. |
| Files Used | MENUCTL (chain) |
| Programs Called | DATE10, DAT507 |

### 3.2 Main Screen Loop

| Field | Description |
|---|---|
| Function | Interactive selection loop |
| Trigger | Program start; re-entry after every error or submission pass |
| Processing | 1. Write the overlay (SCRN3: legends, error line, screen name). 2. Display the screen (EXFMT on the header record) and wait for input. 3. Clear the field-change indicators (period and Sel column) and the error line. 4. If Cmd01 (Return) is pressed, end the program. 5. Set the subfile record-number field to the current subfile position. 6. If Cmd06 (Select All) is pressed, walk the currently loaded rows (row 1 to the last loaded row) and mark each row 'X'. 7. Run the exam period validations (Section 3.3); on failure, redisplay. 8. If the exam period field was changed, reload the list (Section 3.4). 9. If the list is empty, show the no-records error and redisplay. 10. Validate the selection markers (Section 3.6, step 1); on failure, redisplay. 11. If Cmd07 (Accept) is pressed, run the submission pass (Section 3.6) and return to step 1. Otherwise return to step 1. |
| Programs Called | (validations per 3.3; submission per 3.6) |

### 3.3 Exam Period Validation

| Field | Description |
|---|---|
| Function | Validate the entered exam period before any processing |
| Processing | 1. If the period is blank/zero: error message 1 ("Exam Period must not be blank."), highlight the period field, redisplay. 2. Otherwise build the date YYYYMM01 (first day of the period month), convert it to day-month-year via DAT507. 3. Call SGM525 to validate the calendar date (month 01-12, valid day, leap-year aware). On failure: error message 2 ("Exam Period not valid."), highlight the period field, redisplay. 4. Call DAT506 to validate the year against the system-configured from/to range (system options control values 9911/9912). On failure: display the 34-character year-range message returned by DAT506, highlight the period field, redisplay. |
| Programs Called | DAT507, SGM525, DAT506 |
| Error Messages | 1, 2, and the dynamic year-range message |

### 3.4 Subfile Reload on Period Change (NEWOPT Subroutine)

| Field | Description |
|---|---|
| Function | Reload the exam code list when the exam period changes |
| Trigger | The exam period field was changed on the last key press |
| Processing | 1. Position the exam period file at the first record with exam period greater than or equal to the entered period (SETLL). 2. Reset the row counter. 3. Clear the subfile. 4. Write the header (to arm the subfile). 5. Clear the display/record indicators and run the load routine (LDSFLE). |
| Files Used | SXMEPRL1 (position) |

### 3.5 Subfile Load (LDSFLE Subroutine)

| Field | Description |
|---|---|
| Function | Build the selection list from the exam period file |
| Processing | Read the exam period file forward (from the SETLL position to end of file). For each record: skip records whose site/file identifier is zero (YMS records); skip records whose status is 'V'; when the exam code changes from the previously written row, write one subfile row carrying the exam code, the exam number, and the exam description (chained from the exam master by exam number; left blank on a chain miss). Increment the row counter per row written. After the loop, set the subfile record-number field and the last-loaded-row counter to the final row count. |
| Files Used | SXMEPRL1 (read), SGMEXM (chain per new exam code) |
| Notes | The load loop has no row-count guard; the subfile displays 14 rows (see BR-019). The load starts at the entered period and continues to the end of the file (period-onward list, BR-006). |

### 3.6 Accept Processing (Submission Pass)

| Field | Description |
|---|---|
| Function | Validate selection markers and submit one report job per selected exam code |
| Trigger | Cmd07 (Accept) pressed with a non-empty, valid list |
| Processing | 1. Selection-marker validation pass: walk every loaded row; if any row's Sel marker is neither 'X' nor blank, show error message 3 ("Please key in 'X' to select exam code."), underline the Sel column, update the row, and redisplay. 2. If Cmd07 was not pressed, redisplay. 3. Submission pass: walk loaded rows 1 to the last loaded row; for each row found whose Sel marker is 'X', call the batch report driver SXM651CL passing the row's exam number, the exam period, and the constant 999 (satellite site flag). 4. Return to the main screen loop. |
| Programs Called | SXM651CL (once per selected row) |
| Error Messages | 3 |

### 3.7 Downstream Batch Driver (SXM651CL / SXM651JQ / SXM651)

| Field | Description |
|---|---|
| Function | Background production of the Examiner Fee Report for one selected exam code |
| Trigger | CALL SXM651CL from the submission pass (synchronous call; the job is submitted asynchronously) |
| Processing | SXM651CL: look up menu control value 8228 via MENU16 to obtain the job queue name; submit SBMJOB CMD(CALL SXM651JQ PARM(exam number, period, site flag)) to that queue. SXM651JQ: override SXM651RP (page size unlimited, 15 characters per inch) and SXM651R2 (page size unlimited, 10 characters per inch); call SXM651 with the three parameters. SXM651: the Examiner Fee Report (YMS and Satellite) -- for the selected exam it reads the exam period records (filtered by the site flag: flag 999 processes satellite records, i.e. site/file identifier non-zero), joins the exam master and examiner/royalty detail files, and prints on printer files SXM651RP, SXM651R2, and SXM651R3. |
| Files Used | SXM651: SXMEPRL1, SGMEXM, STCMST, SXMTCH, SXMRYTL1, SXMERF, TBLSTR, SFCSTR, SGMGRDL2, MENUCTL (report-side details documented in the SXM652/SXM651 module) |
| Error Conditions | No job-completion check is performed by SXM669 or SXM651CL (BR-017) |

---

## 4. Logical Application Structure

- **Entry layer:** calling menu (launch mechanism Unable to determine from source code) ->
  SXM669 RPG directly (no CLP).
- **Presentation layer:** SXM669FM display file (SCRN1 header, SCRN2 subfile, SCRN3
  overlay); program-defined error line (4 messages) and field highlight/underline.
- **Application layer (SXM669):** initialization (menu control, date), main screen loop,
  exam period validation (3 shared utilities), list load (NEWOPT + LDSFLE subroutines),
  selection validation, submission pass.
- **Utility layer (shared):** DATE10 (date with century), DAT507 (date conversion),
  SGM525 (calendar-date validation), DAT506 (year-range validation via system options),
  MENU16 (menu control value lookup, used by SXM651CL).
- **Batch layer:** SXM651CL (job queue resolution + SBMJOB) -> SXM651JQ (print
  overrides) -> SXM651 (report program) -> printer files SXM651RP / SXM651R2 / SXM651R3.
- **Data layer:** SXMEPRL1 (exam period records, read), SGMEXM (exam master, read),
  MENUCTL (menu control, read), OPTIONX (system options, read by DAT506 only).

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu launches SXM669 directly (no CLP, no in-program auth). The program chains the
   menu control record, retrieves the current date (with century, converted to
   day-month-year), and displays the selection screen with an empty exam code list.
2. The user enters the Exam Period (YYYYMM) and presses Enter. The period is validated in
   three steps: not blank, valid calendar month (interpreted as the first day of the
   month), year within the system-configured range. Any failure shows the corresponding
   message, highlights the period field, and redisplays the screen.
3. On a valid period, the subfile is cleared and loaded from the exam period file:
   forward from the first record with period >= entered period to end of file, satellite
   records only (site/file identifier non-zero), status 'V' excluded, one row per
   distinct exam code with the exam description resolved from the exam master. If nothing
   loads, the no-records message is shown.
4. The user marks rows with 'X' (Cmd06 marks all loaded rows). Pressing Cmd07 first
   validates every marker (X or blank); an invalid marker shows the selection error and
   underlines the Sel column.
5. On a valid accept, each 'X' row triggers one call to SXM651CL with the exam number,
   the exam period, and the satellite flag 999. SXM651CL resolves the job queue from menu
   control value 8228 and submits the print job (SXM651JQ -> SXM651). The screen returns
   to the selection state; Cmd01 (F1) exits to the menu.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Satellite Examiner Payment Reports] --> B[SXM669 selection screen with exam code subfile]
    B --> C{Cmd01 Return pressed}
    C -->|yes| Z[Exit back to menu]
    C -->|no| D{Exam Period entered}
    D -->|blank| E[Error 1: Exam Period must not be blank]
    E --> B
    D -->|entered| F{Valid calendar month}
    F -->|no| G[Error 2: Exam Period not valid]
    G --> B
    F -->|yes| H{Year within configured range}
    H -->|no| I[Year range error message shown]
    I --> B
    H -->|yes| J{Exam Period changed}
    J -->|yes| K[Clear subfile and load satellite exam codes from period onward]
    K --> L{Any records loaded}
    J -->|no| L
    L -->|none| M[Error 4: No Records available for select]
    M --> B
    L -->|some| N{Cmd06 Select All pressed}
    N -->|yes| O[Mark every loaded row with X]
    N -->|no| P{Cmd07 Accept pressed}
    O --> P
    P -->|no| B
    P -->|yes| Q{Every loaded row marked X or blank}
    Q -->|invalid mark| R[Error 3: Please key in X to select exam code]
    R --> B
    Q -->|ok| S[For each row marked X: call SXM651CL with exam number, period, flag 999]
    S --> T[Resolve job queue from menu control value 8228]
    T --> U[SBMJOB: run SXM651JQ in background]
    U --> V[SXM651 prints Examiner Fee Report]
    S --> B
```

---

## 6. Decision Logic

| # | Decision | Condition (business terms) | True outcome | False outcome |
|---|---|---|---|---|
| D1 | Return key | Cmd01 (F1) pressed | End program, return to menu | Continue |
| D2 | Period present | Exam period blank or zero | Error 1, highlight period, redisplay | Continue validation |
| D3 | Calendar month valid | Period month forms a valid calendar date (SGM525) | Error 2, highlight period, redisplay | Continue validation |
| D4 | Year in range | Year within configured from/to range (DAT506) | Year-range message, highlight period, redisplay | Continue |
| D5 | Period changed | Exam period field changed on this key press | Reload the list (NEWOPT) | Use current list |
| D6 | List non-empty | At least one row loaded | Continue | Error 4, redisplay |
| D7 | Markers valid | Every loaded row marked 'X' or blank | Continue | Error 3, underline Sel column, redisplay |
| D8 | Accept pressed | Cmd07 pressed | Run submission pass | Redisplay |
| D9 | Row selected | Row's Sel marker = 'X' | Submit SXM651CL job for the row | Skip row |
| D10 | Satellite record | Exam period record site/file identifier non-zero | Consider record | Skip record |
| D11 | Status not excluded | Record status not 'V' | Consider record | Skip record |
| D12 | New exam code | Exam code differs from the previously written row | Write subfile row | Skip record |

---

## 7. State Transitions

The module has one screen with the following logical states:

| State | Meaning | Enter from |
|---|---|---|
| S0 Initial | Screen shown, list empty (program start) | start |
| S1 List ready | List loaded for the current period, no selection yet | S0/S1/S2/S3/S4 after a valid period (re)load or after submission |
| S2 Period error | A validation message is shown, period field highlighted | S0/S1 |
| S3 Selection error | An invalid marker message is shown, Sel column underlined | S1 |
| S4 No records | No-records message shown | S0/S1 after a period reload |

Transitions: S0/S1 -> S2 on any period validation failure; S0/S1/S2 -> S1 on a valid
period reload with records loaded; S0/S1 -> S4 on an empty reload; S4 -> S1 on a valid
period reload; S1 -> S3 on an invalid marker at accept; S3 -> S1 after correction; S1 ->
S1 on accept (one job per 'X' row, screen redisplayed with markers cleared only by a new
reload -- existing 'X' marks remain until the list is reloaded); S0/S1 -> exit on Cmd01.
Note: after a successful submission the rows retain their 'X' marks; the user can press
Cmd07 again and the same rows would be resubmitted (no auto-clear of markers in source).

---


## 8. Business Rules

# Satellite Examiner Payment Reports
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
Satellite Examiner Payment Reports module (S698, program SXM669) in plain business
language. It is intended for business stakeholders, system analysts, testers, and anyone
planning migration or modernisation work.

The module is a selection screen for the satellite (franchise) examination family. The
user enters an exam period, the system lists the satellite exam codes from that period
onward, the user marks the exam codes to be reported with an 'X', and pressing Accept
submits one background print job per selected exam code. The report itself is produced by
the downstream batch driver SXM651CL, which submits SXM651JQ to a job queue; SXM651JQ
calls the print program SXM651 (Examiner Fee Report, YMS and Satellite variant).

**Entry point note:** No CLP (control language wrapper) is staged for this module. The
staged entry point is the RPG program SXM669 itself, called directly (no SGM580/GETUSR
authorisation call exists in the staged entry path). How the calling menu launches the
program: Unable to determine from source code.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make
a definitive claim.

**Source basis:** 01_SOURCE_FILE\SXM669_Satellite_Examiner_Payment_Reports\ (SXM669.RPG,
223 lines; SXM669FM.DSPF, 84 lines). Downstream SXM651CL/SXM651JQ/SXM651 sources were read
from the staged YMS Examiner Payment Reports module folder
(01_SOURCE_FILE\SXM652_YMS_Examiner_Payment_Reports\).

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

The Satellite Examiner Payment Reports module supports the payment of examiners at
satellite (franchise) examination centres. After satellite exam results and royalty
details have been generated for an exam period (companion module S696,
Gen Satellite Examiner/Royalty Dtl), an authorised user selects an exam period, picks the
satellite exam codes to report, and submits the Examiner Fee Report for each selected exam
as a background print job.

This module is the satellite counterpart of the YMS Examiner Payment Reports module
(program SXM652). The two staged sources are byte-identical except for the program name,
the display file name, and the report driver call: this module (SXM669) calls SXM651CL
with satellite site flag 999, while the YMS module (SXM652) calls the same driver with
flag 0. The flag tells the report program which site records to include (0 = YMS head
office records only; 999 = satellite records).

| Property | Value |
|---|---|
| Module Name | Satellite Examiner Payment Reports |
| S No | S698 |
| Primary Program | SXM669 (OPM RPG, 223 lines) |
| Controller | None -- no CLP in staged source; the RPG is the direct entry point |
| Screen File | SXM669FM (SCRN1 selection header, SCRN2 exam code subfile, SCRN3 overlay) |
| Primary Database File | SXMEPRL1 -- Exam Period records (satellite exam codes by exam period) |
| Related Files | SGMEXM (Exam Master), MENUCTL (menu control) |
| Report Driver (downstream) | SXM651CL -> SXM651JQ -> SXM651 (Examiner Fee Report, YMS and Satellite) |
| Business Area | Music School Administration -- Examination, Satellite (franchise) |

---

## 2. How to Access This Module

The module appears in the menu under the text "Satellite Examiner Payment Reports". No CLP
is staged for this module, so the program SXM669 is called directly by the calling menu or
job. How exactly the menu invokes the program (command, parameters, job type): Unable to
determine from source code.

No authorisation program (SGM580, GETUSR, or any other) is called anywhere in the staged
entry path (neither SXM669 nor the downstream batch driver SXM651CL performs an
in-program authority check). Access is enforced by the calling menu and by IBM i object
authority on the program and its database files.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that contains "Satellite Examiner Payment Reports" |
| 3 | Select the option; the selection screen (SCRN1/SCRN2) opens directly |
| 4 | Enter the exam period and select exam codes |
| 5 | Press Cmd07 (Accept) to submit the reports to batch |

---

## 3. User Stories

Full stories with acceptance criteria are in SXM669-User-Stories.md.

1. US-001 -- Open the Satellite Examiner Payment Reports selection screen
2. US-002 -- List satellite exam codes for an exam period
3. US-003 -- Select exam codes for reporting
4. US-004 -- Submit examiner payment reports to batch
5. US-005 -- Leave the module

---

## 4. Business Rules

### BR-001: No In-Program Authorization Check

**Rule:** No authorisation check is performed by this module or by its batch report
driver. The staged entry point (SXM669) contains no SGM580/GETUSR call, no CLP wrapper is
staged, and the downstream driver SXM651CL also performs no authority check before
submitting the job.

**Business Impact:**
- Access depends entirely on the calling menu and IBM i object authority. Any user who can
  reach the menu option and run the program can submit the reports.
- For comparison, the sibling satellite module S696 (SXM670CL) does gate its entry with
  SGM580 (school user group, minimum level 1). This module does not.

**Source:** SXM669.RPG (no CALL to any auth program); no CLP member in staged folder; SXM651CL.CLP (no SGM580/GETUSR).

### BR-002: Screen Displays the Current System Date and Time

**Rule:** The selection screen header displays the current system date (with century) and
the current time, retrieved when the program starts.

**Business Impact:**
- The date shown is a system date with the century included, converted to day-month-year
  order for display by a shared date conversion utility.
- The time is provided by the display file itself (DDS time keyword) and updates as the
  screen redisplayed.

**Source:** SXM669.RPG lines 36-44 (CALL DATE10, CALL DAT507); SXM669FM.DSPF SCRN1 (SCDATE at row 1, TIME at row 2).

### BR-003: Exam Period Is Required

**Rule:** The Exam Period field (6 numeric digits, YYYYMM) must not be blank or zero when
the user tries to proceed (Enter, Cmd06, or Cmd07).

**Business Impact:**
- Fail: the message "Exam Period must not be blank." is shown in the error line and the
  Exam Period field is highlighted; the screen redisplayed for re-entry.

**Source:** SXM669.RPG lines 70-74 (PERIOD = 0 check, error message 1, field highlight, redisplay).

### BR-004: Exam Period Must Be a Valid Calendar Month

**Rule:** The entered Exam Period is interpreted as the first day of a month: the 6-digit
YYYYMM value is extended to YYYYMM01 and validated as a real calendar date (month 01-12,
valid day, leap-year aware).

**Business Impact:**
- A value such as 201613 (month 13) is rejected as not a valid date.
- Fail: the message "Exam Period not valid." is shown and the Exam Period field is
  highlighted.

**Source:** SXM669.RPG lines 75-97 (build YYYYMM01, convert via DAT507, call SGM525 calendar-date validation, error message 2).

### BR-005: Exam Period Year Must Be Within the System-Configured Range

**Rule:** After the calendar-date check passes, the year of the Exam Period is checked
against a from/to year range maintained in the system options file (control values 9911
and 9912) by a shared year-range validation utility.

**Business Impact:**
- Fail: the 34-character error message produced by the year-range utility (which names the
  allowed year range) is shown in the error line, and the Exam Period field is highlighted.
- The allowed range is data-driven (system options), not hardcoded in this module.

**Source:** SXM669.RPG lines 98-107 (CALL DAT506 with the DMY-converted date; error flag and 34-char message passed back).

### BR-006: Changing the Exam Period Re-Queries the Exam List

**Rule:** When the user changes the Exam Period field and presses Enter, the exam code
list (subfile) is cleared and reloaded from the exam period file, starting at the first
record whose exam period is greater than or equal to the entered period and continuing to
the end of the file.

**Business Impact:**
- The list is not limited to the single entered period; it also includes records for all
  later periods present in the file from the entered period onward.
- The first row of the reloaded list becomes row 1 of the subfile.

**Source:** SXM669.RPG lines 112-114 (field-changed indicator triggers NEWOPT), lines 164-175 (NEWOPT: SETLL at entered period, clear subfile, load), lines 179-214 (LDSFLE: SETLL + READ E forward to end of file).

### BR-007: Only Satellite Exam Period Records Are Listed

**Rule:** Only exam period records whose site/file identifier is non-zero are listed.
Records with a zero site/file identifier (YMS head office records) are skipped.

**Business Impact:**
- A YMS (head office) exam never appears in this satellite selection list.
- The same site/file identifier distinction is applied downstream: the report run from
  this module is flagged 999 and the report program processes satellite records
  (site/file identifier non-zero), whereas the YMS twin module passes 0 and processes only
  site/file identifier 0 records.

**Source:** SXM669.RPG lines 189-208 (record skipped unless site/file identifier is non-zero); SXM651.RPG lines 320-326 (report filter compares record site/file identifier against the passed flag).

### BR-008: Records With Status 'V' Are Excluded From the List

**Rule:** Exam period records whose status flag is 'V' are excluded from the selection
list (in addition to the site/file identifier rule in BR-007).

**Business Impact:**
- The business meaning of status 'V' is Unable to determine from source code (the SXMEPRL1
  file definition is not staged); the module's behaviour is that such records are not
  offered for selection.

**Source:** SXM669.RPG lines 191-193 (status = 'V' -> skip record).

### BR-009: One List Row Per Distinct Exam Code

**Rule:** The subfile displays one row per distinct exam code in the loaded range. When
the exam code changes from one file record to the next, a new row is written; multiple
file records sharing the same exam code do not produce additional rows.

**Business Impact:**
- The exam number and exam code shown on a row come from the first file record of that
  exam code in the load range.

**Source:** SXM669.RPG lines 195-207 (new row written when exam code differs from the previously written exam code).

### BR-010: Exam Description Resolved From the Exam Master

**Rule:** The Exam Description shown on each list row is looked up in the Exam Master
file using the exam number. If the exam master lookup fails, the description is left
blank on that row.

**Business Impact:**
- A list row can legitimately show an exam code with a blank description (unknown exam
  number in the exam master). The row is still selectable.

**Source:** SXM669.RPG lines 199-200 (chain exam master by exam number; on miss, description remains blank).

### BR-011: At Least One Record Must Be Loaded

**Rule:** If the (re)query of the exam period file returns no records, the screen shows an
error instead of an empty selectable list.

**Business Impact:**
- Fail: the message "No Records available for select, please check." is shown; the user
  must change the exam period and press Enter again.

**Source:** SXM669.RPG lines 170-172 (no-records indicator set), lines 120-124 (error message 4 and redisplay).

### BR-012: Selection Requires an Explicit 'X' Marker

**Rule:** An exam code is only reported when its list row carries an 'X' in the Sel
column. A blank Sel column means the row is not selected and is skipped. Pressing Cmd06
(Select All) marks every currently loaded row with 'X' automatically.

**Business Impact:**
- The user must explicitly mark rows (or use Cmd06). Unmarked rows are silently skipped at
  accept time.
- Cmd06 marks only the rows currently loaded in the subfile, not records beyond them.

**Source:** SXM669.RPG lines 57-66 (Cmd06 loop marks each loaded row 'X' and updates it), lines 145-155 (accept loop calls the report driver only for rows whose Sel column = 'X').

### BR-013: Invalid Selection Markers Are Rejected

**Rule:** At accept time, if any loaded row carries a selection marker that is neither
blank nor 'X', the accept is rejected and the user must correct the entry.

**Business Impact:**
- Fail: the message "Please key in 'X' to select exam code." is shown and the Sel column
  is underlined; the screen redisplayed for correction.

**Source:** SXM669.RPG lines 129-141 (validation pass over all loaded rows; invalid marker -> error message 3, underline, redisplay).

### BR-014: Accept Submits One Batch Report Job per Selected Exam Code

**Rule:** Pressing Cmd07 (Accept) with valid selection markers submits the examiner
payment report for every selected exam code: one call to the batch report driver
(SXM651CL) per selected row, passing the exam number, the exam period, and the satellite
site flag 999.

**Business Impact:**
- Selecting N exam codes creates N independent background jobs.
- The screen returns to the selection state after submission; the user can change the
  period and submit again.

**Source:** SXM669.RPG lines 143-155 (accept path: for each loaded row, if Sel = 'X' CALL SXM651CL with exam number, exam period, 999).

### BR-015: Reports Run as Background Jobs on the Configured Job Queue

**Rule:** The batch report driver does not print directly. It resolves a job queue name
from a menu control value (control value number 8228 via the shared menu lookup utility
MENU16) and submits the print driver SXM651JQ to that job queue.

**Business Impact:**
- The target job queue is centrally configured (menu control value 8228), not hardcoded in
  this module.
- Each job runs the print driver, which sets print file overrides (SXM651RP: page size
  unlimited, 15 characters per inch; SXM651R2: page size unlimited, 10 characters per
  inch) and then calls the SXM651 print program with the exam number, period, and flag.

**Source:** SXM651CL.CLP (MENU16 lookup of control value 8228; SBMJOB to the returned queue); SXM651JQ.CLP (OVRPRTF overrides; CALL SXM651).

### BR-016: Satellite Site Flag 999 Distinguishes This Module From the YMS Twin

**Rule:** This module passes the constant 999 as the third parameter (site/file flag) to
the shared report driver. The YMS twin module (SXM652) passes 0. The report program uses
the flag to decide which site records to include.

**Business Impact:**
- One shared report program serves both YMS and satellite; the flag value selects the
  population. Changing the flag in this module would silently switch the report to the
  YMS population.
- With flag 999, the report processes all satellite records (site/file identifier
  non-zero) for the selected exam, not only a single specific site identifier.

**Source:** SXM669.RPG line 152 (PARM 999); SXM652.RPG line 155 (PARM 0); SXM651.RPG lines 48, 320-326 (flag handling, change-barred 171215 modification "Chg to print both YMS and Satellite").

### BR-017: No Job Completion Feedback From This Screen

**Rule:** After submission, the program does not check whether the batch jobs ran,
printed, or failed (no message queue check such as MSGJOBQ in this path).

**Business Impact:**
- The user gets no confirmation of successful printing from this screen. Job results must
  be checked in the job queue or print output.

**Source:** SXM669.RPG lines 149-153 (plain CALL, no status inspection); SXM651CL.CLP (SBMJOB only, no MSGJOBQ).

### BR-018: Cmd01 (F1) Exits the Module

**Rule:** Pressing Cmd01 (Return) on the selection screen ends the program and returns
the user to the calling menu.

**Business Impact:**
- No confirmation is requested; nothing is written to any file by this module (the module
  is read-only apart from marking selection columns on the display subfile).

**Source:** SXM669.RPG lines 52-53 (Cmd01 -> END tag), lines 157-159 (END: set end-of-program indicator and return).

### BR-019: Subfile Capacity Is 14 Rows; the Load Loop Has No Explicit Cap

**Rule:** The selection subfile is defined to hold 14 rows. The load loop reads the exam
period file to the end of the loaded range with no explicit stop at the subfile capacity.

**Business Impact:**
- Rows beyond the 14-row subfile capacity cannot be displayed or selected (writes past the
  subfile size are not shown). If the loaded range contains more than 14 distinct exam
  codes, only the first rows are selectable.
- This is a potential operational limitation, not a validated limit in the code.

**Source:** SXM669FM.DSPF (SFLSIZ 14, SFLPAG 13); SXM669.RPG lines 186-214 (load loop runs until end of file, no row-count guard).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Satellite Examiner Payment Reports] --> B[SXM669 selection screen with exam code subfile]
    B --> C{Cmd01 Return pressed}
    C -->|yes| Z[Exit back to menu]
    C -->|no| D{Exam Period entered}
    D -->|blank| E[Error 1: Exam Period must not be blank]
    E --> B
    D -->|entered| F{Valid calendar month}
    F -->|no| G[Error 2: Exam Period not valid]
    G --> B
    F -->|yes| H{Year within configured range}
    H -->|no| I[Year range error message shown]
    I --> B
    H -->|yes| J{Exam Period changed}
    J -->|yes| K[Clear subfile and load satellite exam codes from period onward]
    K --> L{Any records loaded}
    J -->|no| L
    L -->|none| M[Error 4: No Records available for select]
    M --> B
    L -->|some| N{Cmd06 Select All pressed}
    N -->|yes| O[Mark every loaded row with X]
    N -->|no| P{Cmd07 Accept pressed}
    O --> P
    P -->|no| B
    P -->|yes| Q{Every loaded row marked X or blank}
    Q -->|invalid mark| R[Error 3: Please key in X to select exam code]
    R --> B
    Q -->|ok| S[For each row marked X: call SXM651CL with exam number, period, flag 999]
    S --> T[Resolve job queue from menu control value 8228]
    T --> U[SBMJOB: run SXM651JQ in background]
    U --> V[SXM651 prints Examiner Fee Report]
    S --> B
```

1. The user opens the module from the menu; SXM669 starts directly (no CLP, no in-program
   authorisation). The header shows the current date and time; the exam code subfile is
   initially empty.
2. The user enters the Exam Period (YYYYMM) and presses Enter.
   - Blank period: error 1, period field highlighted.
   - Invalid month: error 2, period field highlighted.
   - Year outside the configured range: the year-range error message is shown, period
     field highlighted.
   - Valid: the subfile is cleared and loaded with satellite exam codes (one row per
     distinct exam code, exam number, and exam description).
   - No records: error 4.
3. The user marks the rows to report with 'X' (or presses Cmd06 to mark all loaded rows).
4. The user presses Cmd07 (Accept).
   - Any row with a marker that is neither blank nor 'X': error 3, Sel column underlined.
   - Otherwise, for each 'X' row the batch report driver is called with the exam number,
     the exam period, and the satellite flag 999. Each call submits one background job to
     the configured job queue.
5. The screen returns to the selection state. Cmd01 (F1) exits to the menu.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Exam Period | Must not be blank or zero | "Exam Period must not be blank." + period field highlighted |
| V-002 | SCRN1 | Exam Period | Must be a valid calendar month (YYYYMM interpreted as YYYYMM01) | "Exam Period not valid." + period field highlighted |
| V-003 | SCRN1 | Exam Period | Year must be within the system-configured from/to year range | Year-range error message (34 chars, from the validation utility) + period field highlighted |
| V-004 | SCRN2 | Sel column (all loaded rows, at Accept) | Marker must be 'X' or blank | "Please key in 'X' to select exam code." + Sel column underlined |
| V-005 | SCRN1/SCRN2 | Loaded record set | At least one record must be loaded for the entered period | "No Records available for select, please check." |

---

## 7. Data Entities

### Exam Period Record (SXMEPRL1)

**Purpose:** The selection source. One record per exam code per exam period per site.
Maintained by other modules (for example the satellite exam schedule and monthly data
modules); this module reads it only.

| Business Field Name | Description | Rule in this module |
|---|---|---|
| Exam Period | 6-digit numeric exam period in year-month order (YYYYMM) | Search key; the list is loaded from the first record with period >= entered period |
| Site/File Identifier | Numeric identifier distinguishing YMS (0) from satellite (non-zero) | Records with 0 are excluded from the list |
| Status | 1-character status flag | Records with status 'V' are excluded from the list |
| Exam Code | 8-character exam code | Displayed; one list row per distinct code |
| Exam Number | 6-digit numeric exam number | Displayed; used to resolve the description and passed to the report |

### Exam Master (SGMEXM)

**Purpose:** Master of exams. Used here for a single lookup: exam number to exam name.

| Business Field Name | Description |
|---|---|
| Exam Number | Numeric exam identifier (lookup key used by this module) |
| Exam Name | Exam description shown in the list (40 characters) |

### Menu Control (MENUCTL)

**Purpose:** Shared screen control file. Provides the system name and screen name shown
in the screen header and message area.

| Business Field Name | Description |
|---|---|
| System Name (centered) | Shown at the top of the selection screen |
| Screen Name | Shown in the lower message area |

### Examiner Payment Report (derived print output)

**Purpose:** The batch print output produced by the downstream SXM651 program for each
selected exam code (three print files: SXM651RP, SXM651R2, SXM651R3). Not a database
entity; generated per job.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM651CL | Batch report driver: resolves job queue (MENU16, control value 8228) and submits SXM651JQ | Available (staged in 01_SOURCE_FILE\SXM652_YMS_Examiner_Payment_Reports\) |
| SXM651JQ | Print job driver: print file overrides, calls SXM651 (called by SXM651CL, not directly) | Available (staged in 01_SOURCE_FILE\SXM652_YMS_Examiner_Payment_Reports\) |
| SXM651 | Examiner Fee Report print program, YMS and Satellite variants (called by SXM651JQ, not directly) | Available (staged in 01_SOURCE_FILE\SXM652_YMS_Examiner_Payment_Reports\) |
| DATE10 | Retrieve current system date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD to DMY and DMY to YMD) | Available (CTLSRC) |
| SGM525 | Calendar-date validation (month range, days-in-month, leap year) | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS) |
| DAT506 | Year range validation against system options (control values 9911/9912) | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS) |
| MENU16 | Menu control value lookup (used by SXM651CL to resolve the job queue) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXM669FM | Display | Selection screen (SCRN1 header, SCRN2 subfile, SCRN3 overlay); staged with the module |
| SXMEPRL1 | Read (SETLL/READ E, keyed by Exam Period) | Selection source; file definition not staged -- fields observed from program usage |
| SGMEXM | Read (chain by Exam Number) | Description lookup; file definition not staged |
| MENUCTL | Read (chain, control record) | Screen titles; definition staged (MENUCTL.pf) |
| OPTIONX | Read by DAT506 only | System options holding the year range (control values 9911/9912); not accessed directly by SXM669 |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged entry path -- no CLP is staged and SXM669 performs no SGM580/GETUSR call. Access is enforced by the calling menu and IBM i object authority. |
| Batch driver gate | SXM651CL performs no authority check before submitting the print job (contrast: the sibling S696 driver SXM670CL gates with SGM580, school user group, minimum level 1). |
| Access level | Not applicable -- no in-program level check. |
| Record locking | None required -- the module is read-only on all database files. |
| Data sensitivity | The reports contain examiner fee/payment information for satellite centres; the absence of an in-program authority gate relies entirely on menu and object authority. |

---

## 10. Error Messages

All error messages are defined inline in the program (message IDs 1-4, up to 60
characters) and placed on the screen error line by moving the compiled message text into
the display field.

| ID | Message Text | When Shown |
|---|---|---|
| 1 | "Exam Period must not be blank." | Exam Period is blank or zero when proceeding (Enter, Cmd06, or Cmd07) |
| 2 | "Exam Period not valid." | Exam Period is not a valid calendar month |
| 3 | "Please key in 'X' to select exam code." | A loaded row carries a selection marker that is neither blank nor 'X' at Accept |
| 4 | "No Records available for select, please check." | The query for the entered exam period returns no records |

> **Note:** A fifth, dynamically generated message can appear: the year-range error
> message produced by DAT506 (34 characters, naming the configured allowed year range).
> It is not one of the four program-defined messages above.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No in-program authorization anywhere in the path | Neither SXM669 nor the batch driver SXM651CL checks user authority. Anyone with object authority and menu access can submit the reports. | BR-001 |
| No CLP staged for the module | The exact menu launch mechanism (command, parameters, job type) cannot be documented from source. | Entry point |
| Subfile capacity vs load loop | The load loop has no row-count guard while the subfile holds 14 rows; with more than 14 distinct exam codes in the loaded range, later codes cannot be selected. | BR-019 |
| List is not limited to the entered period | SETLL loads records from the entered period to the end of the file; the user can see and select exam codes from later periods. | BR-006 |
| No job completion feedback | The screen does not confirm that submitted jobs ran or printed. | BR-017 |
| Missing file definitions | SXMEPRL1 and SGMEXM physical file definitions are not staged; keys, edit checks, and field meanings beyond program usage are "Unable to determine from source code." | BR-004, BR-010 |
| Status 'V' meaning unknown | The business meaning of the excluded status value is not defined in the staged sources. | BR-008 |
| Cut-and-paste family drift | SXM669 (this module) and SXM678 (S697, Satellite Exam Fee Collection Rpt) are near-identical programs differing only in program name, display file name, and the report driver call (SXM651CL vs SXM654CL). Any future fix to one must be mirrored to the other. No cross-calls exist between the two. | Maintenance |

---

## 12. Considerations for Modernisation

1. **Add an authority gate.** Introduce a standard SGM580 (or equivalent) check, either in
   a CLP wrapper or in the RPG entry path, consistent with sibling modules such as SXM670CL.
2. **Stage and document the launch CLP.** The menu entry should be wrapped so the launch
   path (parameters, job type) is auditable.
3. **Cap the subfile load.** Stop loading at the subfile capacity (14 rows) or paginate
   the list, so that every loadable exam code is selectable.
4. **Decide whether the list should be period-scoped.** If only the entered period should
   be listed, change the forward read to a range check; otherwise document the
   from-period-onward behaviour as intended.
5. **Provide job submission feedback.** Confirm job submission (job name/queue) on screen
   or check job completion before returning to the selection screen.
6. **Replace external date utilities.** DATE10, DAT507, SGM525, and DAT506 are shared
   legacy utilities; native RPG date data types and built-ins remove four external
   dependencies.
7. **Consolidate the twin programs.** SXM669 and SXM678 (and their YMS twins SXM652/SXM653)
   share the same selection logic; a single parameterised selection program would remove
   the drift risk.

---

*End of SXM669 Business Rules Wiki (Business View v2.0)*
*Business rules traced to local source: 01_SOURCE_FILE\SXM669_Satellite_Examiner_Payment_Reports\SXM669.RPG, SXM669FM.DSPF; downstream: 01_SOURCE_FILE\SXM652_YMS_Examiner_Payment_Reports\SXM651CL.CLP, SXM651JQ.CLP, SXM651.RPG*
*Document standard: Business View v2 | December 2026*


---

## 9. User Stories

# Satellite Examiner Payment Reports
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the Satellite Examiner Payment Reports module
(S698, program SXM669) in plain business language. Every acceptance criterion is
traceable to the staged source (SXM669.RPG, SXM669FM.DSPF, and the downstream staged
sources SXM651CL.CLP / SXM651JQ.CLP / SXM651.RPG). Where the source cannot prove a
behaviour, the story says so explicitly.

The module is a read-only selection screen: it never creates, updates, or deletes any
business record. Its only effect is submitting background print jobs (one per selected
exam code) that produce the Examiner Fee Report for satellite exam centres.

---

## Metadata

| Item | Value |
|---|---|
| Module | S698 -- Satellite Examiner Payment Reports |
| Primary Program | SXM669 (OPM RPG, 223 lines) |
| Controller | None -- no CLP staged; the RPG is the direct entry point |
| Menu | Menu option text "Satellite Examiner Payment Reports"; menu number and launch command: Unable to determine from source code |
| Access Level | No in-program check; enforced by the calling menu and IBM i object authority |
| Source Files | SXM669.RPG (223 lines), SXM669FM.DSPF (84 lines); downstream: SXM651CL.CLP (30 lines), SXM651JQ.CLP (14 lines), SXM651.RPG (1123 lines) |

---

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access the module | US-001 |
| Epic 2: Select the exams to report | US-002, US-003 |
| Epic 3: Submit the reports | US-004, US-005 |

---

## How to Access This Module

The module is a menu option labelled "Satellite Examiner Payment Reports". No CLP is
staged, so the RPG program is launched directly by the calling menu (launch details:
Unable to determine from source code). There is no sign-on or authority screen in the
staged entry path.

---

## Epic 1: Access the module

### US-001 | Open the Satellite Examiner Payment Reports selection screen

**As a** examination administration user,
**I want to** open the Satellite Examiner Payment Reports screen from the menu,
**so that** I can choose an exam period and the satellite exam codes to include in the
examiner payment report.

#### Acceptance Criteria

- Selecting the menu option opens the selection screen directly (no intermediate
  confirmation or authorisation screen appears in the staged path).
- The screen header shows the current system date (day-month-year) and the current time.
- The screen shows a one-line legend: Cmd 01 = Return, Cmd 06 = Select All, Cmd 07 =
  Accept, and "Select with an 'X'".
- An Exam Period entry field (6 numeric digits, YYYYMM) is shown with an underline.
- A selection list (subfile) with the column header "Sel  Exam Code/#  Exam Description"
  is shown below; it is empty until an exam period is entered.
- The system name (centered) is shown at the top and the screen name in the lower area.

#### User Interface

**Screen:** Satellite Examiner Payment Reports (green-screen title: "Generate Satellite
Examiner Payment Rpt", DDS record formats: SCRN1 header + SCRN2 subfile + SCRN3 overlay).

---

## Epic 2: Select the exams to report

### US-002 | List satellite exam codes for an exam period

**As a** examination administration user,
**I want to** enter an exam period and see the list of satellite exam codes for it,
**so that** I can pick exactly which exams the examiner payment report should cover.

#### Acceptance Criteria

- I enter a 6-digit exam period (YYYYMM) and press Enter.
- If the field is blank, the message "Exam Period must not be blank." is shown and the
  period field is highlighted.
- If the value is not a valid calendar month (for example month 13), the message "Exam
  Period not valid." is shown and the period field is highlighted.
- If the year is outside the system-configured year range, the year-range error message
  (naming the allowed range) is shown and the period field is highlighted.
- For a valid period, the list is loaded with one row per distinct exam code: the exam
  code (8 characters), the exam number (shown as a 4-digit number), and the exam
  description (in pink) resolved from the exam master (blank if the exam master lookup
  fails).
- Only satellite exam period records (site/file identifier non-zero) are listed; records
  with status 'V' are excluded.
- The list starts at the first record with period greater than or equal to the entered
  period and continues to the end of the loaded range.
- If no records are found, the message "No Records available for select, please check."
  is shown.
- Changing the period and pressing Enter again clears and reloads the list.
- The list holds 14 rows; exam codes beyond the subfile capacity cannot be shown or
  selected.

#### User Interface

**Screen:** Satellite Examiner Payment Reports (DDS record formats: SCRN1 + SCRN2).
Exam Period field at row 4; list column header at row 6; list rows from row 7; error line
at row 21 (red).

---

### US-003 | Select exam codes for reporting

**As a** examination administration user,
**I want to** mark the exam codes to include in the report,
**so that** only the marked exams are processed.

#### Acceptance Criteria

- I type 'X' in the Sel column of each row I want to include; rows I leave blank are
  skipped at accept time.
- Pressing Cmd06 (Select All) marks every currently loaded row with 'X' automatically.
- If I type any character other than 'X' or blank in a Sel column and then press Cmd07,
  the message "Please key in 'X' to select exam code." is shown and the Sel column is
  underlined; nothing is submitted until I correct the entry.

#### User Interface

**Screen:** Satellite Examiner Payment Reports (DDS record format SCRN2 subfile). Sel
column at the left of each row; Cmd06 legend in green at the bottom.

---

## Epic 3: Submit the reports

### US-004 | Submit examiner payment reports to batch

**As a** examination administration user,
**I want to** submit the examiner payment report for all selected exam codes,
**so that** the fee report for satellite examiners is printed without blocking my work.

#### Acceptance Criteria

- With at least one row marked 'X', I press Cmd07 (Accept).
- For each marked row, one background job is submitted carrying the exam number, the exam
  period, and the satellite site flag (999).
- Each job runs on the centrally configured job queue (menu control value 8228).
- Each job applies the standard print overrides (SXM651RP: unlimited page size, 15
  characters per inch; SXM651R2: unlimited page size, 10 characters per inch) and runs the
  Examiner Fee Report print program.
- The screen returns to the selection state immediately; I can change the period and
  submit again.
- The screen gives no confirmation that the jobs completed successfully (job results must
  be checked in the job queue or print output).
- No data file is created, updated, or deleted by this module.

#### User Interface

**Screen:** Satellite Examiner Payment Reports (DDS record formats: SCRN1/SCRN2/SCRN3).
Cmd07 (Accept) legend in green at the bottom.

---

### US-005 | Leave the module

**As a** examination administration user,
**I want to** exit the selection screen,
**so that** I can return to the menu without side effects.

#### Acceptance Criteria

- Pressing Cmd01 (Return / F1) ends the module and returns to the calling menu.
- No confirmation is requested and no data is changed on exit.

#### User Interface

**Screen:** Satellite Examiner Payment Reports (DDS record format SCRN3 overlay). Cmd01
(Return) legend at the bottom.

---

## Known Gaps and Business Risks

- **No in-program authorization.** Neither the selection program nor the batch report
  driver checks user authority; access relies on the calling menu and IBM i object
  authority. Reports contain examiner fee/payment information for satellite centres.
- **No CLP staged.** The exact menu launch mechanism cannot be documented from source.
- **14-row subfile without a load cap.** With more than 14 distinct exam codes in the
  loaded range, later codes cannot be selected.
- **List is period-onward, not period-only.** The loaded range runs from the entered
  period to the end of the file; exam codes from later periods can appear and be selected.
- **No job completion feedback.** Submission success of each background job is not
  verified on screen.
- **Missing file definitions.** SXMEPRL1 and SGMEXM definitions are not staged; field
  meanings beyond program usage are Unable to determine from source code.

---

## Considerations for Modernisation

1. Add a standard authority check (for example SGM580) at entry, consistent with sibling
   modules.
2. Paginate or cap the exam code list at the subfile capacity so every record is
   selectable.
3. Scope the list to the entered exam period (or document the from-period-onward
   behaviour as intended).
4. Confirm job submission on screen (job name and queue) or check completion before
   returning to the selection screen.
5. Consolidate this screen with its three near-identical twins (SXM652 YMS examiner
   payment, SXM669 this module, SXM678 satellite fee collection, SXM653 YMS fee
   collection) into one parameterised selection screen.

---

*End of SXM669 User Stories (Business View v2.0)*
*Document standard: Business View v2 | December 2026*


---

## 9A. Embedded ERD (Business View)

# Satellite Examiner Payment Reports
## Entity Relationship Diagram (Business View)

> **Module:** Satellite Examiner Payment Reports (SXM669)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (staged programs), BIBASSRC/CTLSRC (shared utilities, menu control file)
> **Physical Files:** SXM669FM (display), SXMEPRL1 (exam period records), SGMEXM (exam master), MENUCTL (menu control)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)
7. [Diagram File Index](#diagram-file-index)
8. [Version History](#version-history)

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Period Record | SXMEPRL1 | Exam Period (6-digit YYYYMM; full key not visible -- file definition not staged) | Selection source: one row per distinct exam code, satellite records only, status 'V' excluded |
| Exam Master | SGMEXM | Exam Number (chain key used by this module; full key not visible -- file definition not staged) | Description lookup: exam number to exam name |
| Menu Control | MENUCTL | Control record (keyless chain) | Screen titles (system name centered, screen name) |
| Examiner Payment Report | (derived print output -- no physical file for this module) | Exam code + exam period per job | Downstream batch print produced by SXM651 (print files SXM651RP / SXM651R2 / SXM651R3) |

Display file SXM669FM is a screen definition (SCRN1/SCRN2/SCRN3), not a business entity;
it is documented in Section 3.5 for completeness.

---

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD (Business View)**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER ||--o{ EXAM_PERIOD_RECORD : "has exam period records"
    EXAM_PERIOD_RECORD ||--o| EXAMINER_PAYMENT_REPORT : "selected records feed"

    EXAM_MASTER {
        int ExamNumber
        string ExamName
    }

    EXAM_PERIOD_RECORD {
        int ExamPeriod
        int SiteFileIdentifier
        string Status
        string ExamCode
        int ExamNumber
    }

    MENU_CONTROL {
        string SystemName
        string CenteredTitle
        string ScreenName
    }

    EXAMINER_PAYMENT_REPORT {
        string ExamCode
        int ExamNumber
        int ExamPeriod
        int SiteFlag
    }
```

---

## 3. Entity Definitions

### 3.1 Exam Period Record (SXMEPRL1)

Exam period records drive the selection list. One record exists per exam code per exam
period per site. This module reads the file (SETLL at the entered exam period, then read
forward to end of file). The file definition is not staged; fields below are those
observed in program usage.

| Field | Type (observed) | Business meaning |
|---|---|---|
| Exam Period (PERIOD) | 6-digit numeric (YYYYMM) | Exam period; search key for the selection list |
| Site/File Identifier (SXPFID) | numeric | 0 = YMS head office record; non-zero = satellite record. Zero records are excluded from this module's list; the downstream report compares this field against the passed site flag (999 for satellite, 0 for YMS) |
| Status (SXPSTS) | 1-character | Status flag; records with 'V' are excluded from the list (business meaning of 'V': Unable to determine from source code) |
| Exam Code (SXPEXC) | 8-character | Exam code shown on the list; the list shows one row per distinct code |
| Exam Number (SXPEXN) | 6-digit numeric | Exam number shown on the list; used to resolve the description and passed to the report |
| Examiner (SXPEXR) | numeric | Used by the downstream report SXM651 (records without an examiner are skipped there); not used by SXM669 itself |
| Syllabus Flag (SXPSYL) | 1-character | Used by the downstream report SXM651 (values 'A' and 'B' recognised there); not used by SXM669 itself |

### 3.2 Exam Master (SGMEXM)

Master of exams, maintained by other examination modules. This module performs a single
lookup: chain by exam number to obtain the exam name. The file definition is not staged;
fields below are those observed in program usage (SXM669 and downstream SXM651).

| Field | Type (observed) | Business meaning |
|---|---|---|
| Exam Number | 6-digit numeric | Chain key used by this module |
| Exam Name (SXMNAM) | 40-character | Exam description shown on the list; left blank when the chain misses |
| Short Name (SXMSNM) | character | Used by the downstream report SXM651 only; not used by SXM669 |

### 3.3 Menu Control (MENUCTL)

Shared control file used by the menu/screen framework. Chained once at program start
(keyless chain of the control record). Definition is staged (MENUCTL.pf).

| Field | Type | Business meaning |
|---|---|---|
| System Name (CTLNAM) | 40-character | System name |
| Centered Title (CTLCTR) | 40-character | Shown centered at the top of the screen (REFFLD on SCRN1) |
| Short Name (CTLSHT) | 10-character | Short system name |
| Screen Name (CTLSCR) | 78-character | Shown in the lower screen area (REFFLD on SCRN3) |

### 3.4 Examiner Payment Report (derived)

Not a stored entity. For every selected exam code, one background job runs SXM651 and
produces the Examiner Fee Report on three printer files (SXM651RP, SXM651R2, SXM651R3).
The job carries the exam number, the exam period, and the site flag (999 from this
module). The report's layout and contents are documented in the YMS Examiner Payment
Reports module (SXM652/SXM651).

| Field (job parameter) | Type | Business meaning |
|---|---|---|
| Exam Number | 6-digit numeric | Selected exam code's exam number |
| Exam Period | 6-digit numeric (YYYYMM) | Exam period entered on the selection screen |
| Site Flag | 3-digit numeric | 999 from this module (satellite); 0 from the YMS twin module |

### 3.5 Selection Screen (SXM669FM)

Display file with three record formats (24 x 80):

- SCRN1 -- subfile control: title "Generate Satellite Examiner Payment Rpt", Date and
  Time, Exam Period input (row 4), list column header (row 6), subfile size 14 rows.
- SCRN2 -- subfile rows: Sel marker (3 chars), Exam Code (8), Exam Number (shown 4
  digits), Exam Description (40, pink).
- SCRN3 -- overlay: Cmd 01 = Return, Cmd 06 = Select All, Cmd 07 = Accept legends,
  "Select with an 'X'", error line (row 21, red, 60 chars), screen name.

---

## 4. Relationship Descriptions

- **EXAM_MASTER ||--o{ EXAM_PERIOD_RECORD ("has exam period records").** One exam (exam
  number) can appear in many exam period records (one per period, per site). This module
  uses the exam number only to resolve the description shown on the list.
- **EXAM_PERIOD_RECORD ||--o| EXAMINER_PAYMENT_REPORT ("selected records feed").** For
  each list row the user marks with 'X', one report job is submitted carrying that row's
  exam number and the entered exam period. A report job can therefore aggregate multiple
  satellite exam period records for the same exam (the downstream program re-queries the
  exam period file itself for the selected exam).
- **MENU_CONTROL** is referenced by the screen (keyless control-record chain at start);
  it is not a business relationship to the other entities and is shown in the diagram as
  a standalone entity.

---

## 5. Key Design Notes

1. **Site/file identifier is the YMS/satellite discriminator.** The same exam period
   file (SXMEPRL1) holds both YMS (identifier 0) and satellite (identifier non-zero)
   records. This module filters to satellite records at list time and passes the flag 999
   downstream so the report applies the same filter.
2. **The selection list is a view, not a stored table.** Rows are built at load time by
   collapsing the exam period file to one row per distinct exam code; the Sel marker
   exists only in the display subfile and is never written back to SXMEPRL1.
3. **Read-only module.** No write, update, or delete is performed on any physical file.
4. **Forward read from the entered period.** SETLL positions at the first record with
   period >= entered period and the load loop reads to end of file; the list is therefore
   period-onward, not period-only.
5. **Subfile capacity 14 rows.** The load loop has no row-count guard; rows beyond the
   capacity cannot be displayed or selected.

---

## 6. Known Gaps and Migration Notes

- **SXMEPRL1 and SGMEXM definitions are not staged.** Full key structures, field lengths
  beyond usage, and edit checks are Unable to determine from source code. The exam period
  key is assumed to include the exam period field (observed SETLL/READE keying); the
  complete key is not proven.
- **Downstream files** used by SXM651 (STCMST, SXMTCH, SXMRYTL1, SXMERF, TBLSTR, SFCSTR,
  SGMGRDL2) are outside this module's scope and documented in the YMS Examiner Payment
  Reports module (SXM652/SXM651).
- **Status 'V'** business meaning is not defined in staged sources.
- For migration, the selection logic (period-onward forward read, distinct-code
  collapsing, satellite filter) should be re-specified explicitly; the current behaviour
  is an implicit consequence of the read loop.

---

## Diagram File Index

| Figure | File | Section |
|---|---|---|
| Figure 4 | `diagrams/fig4_erd.jpg` | Section 2 (ERD Diagrams) |

---

## Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD generated from staged source (SXM669.RPG, SXM669FM.DSPF) and downstream staged sources (SXM651CL, SXM651JQ, SXM651) |

---

*End of SXM669 Entity Relationship Diagram (Business View v2.0)*
*Document standard: Business View v2 | December 2026*


---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Exam Period | Must not be blank or zero | Message 1 "Exam Period must not be blank." + period field highlighted |
| V-002 | SCRN1 | Exam Period | Must be a valid calendar month (YYYYMM interpreted as YYYYMM01) | Message 2 "Exam Period not valid." + period field highlighted |
| V-003 | SCRN1 | Exam Period | Year within the system-configured from/to range (DAT506, options 9911/9912) | Year-range error message (34 chars) + period field highlighted |
| V-004 | SCRN2 | Sel column (all loaded rows, at Accept) | Marker must be 'X' or blank | Message 3 "Please key in 'X' to select exam code." + Sel column underlined |
| V-005 | SCRN1/SCRN2 | Loaded record set | At least one record loaded for the entered period | Message 4 "No Records available for select, please check." |

---

## 11. Business Objects

| Object | Description |
|---|---|
| Exam Period | 6-digit year-month (YYYYMM) entered by the user; interpreted as the first day of the month for validation; used as the search key for the exam period file and passed to the report |
| Exam Code Row | One list row: exam code (8 chars), exam number (6 digits), exam description (40 chars, from the exam master), Sel marker (3 chars, 'X' or blank) |
| Selection Marker | The user's 'X' flag on a row; stored only in the display subfile, never in a database file |
| Report Request | The per-row submission parameters: exam number, exam period, satellite site flag 999 |
| Job Queue Reference | The background job queue resolved from menu control value 8228; target of each SBMJOB |
| Examiner Fee Report | The printed output of one batch job (three printer files) for one selected exam code |

---

## 12. Database Analysis

### 12.1 SXMEPRL1 -- Exam Period Records

Access: read only (SETLL keyed on exam period, then read forward to end of file).
File definition not staged; fields observed from program usage:

| Field | Type (observed) | Usage in SXM669 |
|---|---|---|
| Exam Period (PERIOD) | 6-digit numeric YYYYMM | SETLL/READE key (search key) |
| Site/File Identifier (SXPFID) | numeric | Filter: zero (YMS) records skipped |
| Status (SXPSTS) | 1-character | Filter: 'V' records skipped |
| Exam Code (SXPEXC) | 8-character | Distinct-code collapsing; shown on the row |
| Exam Number (SXPEXN) | 6-digit numeric | Shown on the row; exam master lookup key; passed to the report |
| Examiner (SXPEXR), Syllabus Flag (SXPSYL) | - | Used only by downstream SXM651, not by SXM669 |

Key structure: exam period is the observed access key; the full key is Unable to
determine from source code (definition not staged).

### 12.2 SGMEXM -- Exam Master

Access: read only (chain by exam number per new distinct exam code). File definition not
staged; fields observed: exam number (chain key), exam name SXMNAM (40 chars, shown on
the row; blank on chain miss), short name SXMSNM (downstream SXM651 only).

### 12.3 MENUCTL -- Menu Control

Access: read only (keyless chain of the control record at start, then close).
Definition staged (MENUCTL.pf): CTLNAM 40, CTLCTR 40 (shown centered on SCRN1), CTLSHT
10, CTLSCR 78 (shown on SCRN3), plus fast-path user fields (CTLUS1-CTLUS5).

### 12.4 SXM669FM -- Display File

Display file (not a data store). Record formats SCRN1 (SFLCTL header), SCRN2 (SFL rows),
SCRN3 (overlay). Subfile SCRN2: 14 rows, KEEP, overlay control, record-number field
driven by the DDS subfile locator. See Section 14 for field layout.

### 12.5 ERD Diagram

> **Figure 4 -- ERD (Business View)**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER ||--o{ EXAM_PERIOD_RECORD : "has exam period records"
    EXAM_PERIOD_RECORD ||--o| EXAMINER_PAYMENT_REPORT : "selected records feed"

    EXAM_MASTER {
        int ExamNumber
        string ExamName
    }

    EXAM_PERIOD_RECORD {
        int ExamPeriod
        int SiteFileIdentifier
        string Status
        string ExamCode
        int ExamNumber
    }

    MENU_CONTROL {
        string SystemName
        string CenteredTitle
        string ScreenName
    }

    EXAMINER_PAYMENT_REPORT {
        string ExamCode
        int ExamNumber
        int ExamPeriod
        int SiteFlag
    }
```

---

## 13. Data Flow

| Step | From | To | Data |
|---|---|---|---|
| 1 | User | SXM669 (SCRN1) | Exam Period (YYYYMM) |
| 2 | SXM669 | DATE10 / DAT507 / SGM525 / DAT506 | Period value; validation results back |
| 3 | SXMEPRL1 | SXM669 | Exam period records (period >= entered period, forward) |
| 4 | SGMEXM | SXM669 | Exam name per distinct exam code |
| 5 | SXM669 | SXM669FM (SCRN2) | One row per distinct exam code + Sel marker |
| 6 | User | SXM669 (SCRN2) | 'X' markers (or Cmd06) |
| 7 | SXM669 | SXM651CL | Per selected row: exam number, exam period, 999 |
| 8 | SXM651CL | MENU16 | Control value number 8228; job queue name back |
| 9 | SXM651CL | Job queue (SBMJOB) | Job: CALL SXM651JQ PARM(exam number, period, 999) |
| 10 | SXM651JQ | SXM651 | Same three parameters + print overrides |
| 11 | SXM651 | SXMEPRL1 / SGMEXM / STCMST / SXMTCH / SXMRYTL1 / SXMERF / TBLSTR / SFCSTR / SGMGRDL2 | Report data (filtered by site flag) |
| 12 | SXM651 | SXM651RP / SXM651R2 / SXM651R3 | Examiner Fee Report pages |

No data flows out of SXM669 to any database file (read-only module).

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection Header (SFLCTL)

24 x 80. Subfile control for SCRN2 (14 rows), command keys CF01/CF07/CF06, field-change
key CF02 on the period field.

| Field (business name) | Type | Position | Attributes |
|---|---|---|---|
| System name (centered) | 40-char display | row 1, col 20 | Reference to MENUCTL centered-title field; white |
| Date | 8-digit numeric display | row 1, col 71 | Current system date (day-month-year); yellow, highlighted; edit word "  /  /    " |
| Time | auto time display | row 2, col 71 | Current time; yellow |
| Title | text | rows 1-2, cols 20-64 | "Generate Satellite Examiner Payme-nt Rpt" |
| Exam Period | 6-digit numeric input | row 4, col 19 | Underlined; edit code Z; highlighted (reverse video) while a period error is shown; label "Exam Period..: ( YYYYMM )" |
| List column header | text | row 6, col 3 | "Sel  Exam Code/#        Exam Description" (underlined) |
| Subfile record number | 4-digit display | - | Driven by the DDS subfile locator |

### 14.2 SCRN2 -- Exam Code Rows (SFL)

| Field (business name) | Type | Column | Attributes |
|---|---|---|---|
| Sel marker | 3-char input | 3 | Underlined while a selection error is shown |
| Exam Code | 8-char display | 8 | - |
| Exam Number | 6-digit numeric display | 18 | Shown as 4 digits (edit code 4); blue |
| Exam Description | 40-char display | 26 | Pink; blank when the exam master lookup fails |

### 14.3 SCRN3 -- Overlay

| Item | Type | Position | Attributes |
|---|---|---|---|
| Screen name | 78-char display | row 22, col 2 | Reference to MENUCTL screen-name field; white |
| Legend "Cmd 01 = Return" | text | row 23, col 2 | White |
| Legend "Cmd 07 = Accept" | text | row 23, col 33 | Green |
| Legend "Cmd 06 = Select All" | text | row 24, col 2 | White |
| "Select with an 'X'" | text | row 24, col 33 | Blue |
| Error line | 60-char display | row 21, col 11 | Red; carries the four program messages and the dynamic year-range message |

---

## 15. Reports

The module itself produces no report. For each selected exam code it submits one batch
job that produces the Examiner Fee Report (YMS and Satellite) via SXM651:

| Attribute | Value |
|---|---|
| Report name (source comment) | "Print Examiner Fee Report (YMS and Satellite)" |
| Submission | One SBMJOB per selected row; job queue from menu control value 8228 |
| Job parameters | Exam number (6 digits), exam period (YYYYMM), site flag (999 = satellite) |
| Print overrides | SXM651RP: page size unlimited, 15 characters per inch; SXM651R2: page size unlimited, 10 characters per inch; SXM651R3: no override in the staged driver |
| Printer files | SXM651RP, SXM651R2, SXM651R3 (all staged with the SXM652 module) |
| Population | Satellite exam period records (site/file identifier non-zero) for the selected exam; full layout and calculations documented in the SXM652/SXM651 module |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Called From | Parameters | Purpose | Staged |
|---|---|---|---|---|
| DATE10 | SXM669 | date (8 digits, with century) out | System date with century | Yes (CTLSRC utility) |
| DAT507 | SXM669 (twice) | in-date 80, in-format, out-format, out-date 80 | Date format conversion (header date DMY->YMD; period date YMD->DMY) | Yes (CTLSRC utility) |
| SGM525 | SXM669 | in-date 80 (DDMMYYYY), error flag 1 | Calendar-date validity (month range, days in month, leap year) | Yes (_SUBPROGRAMS) |
| DAT506 | SXM669 | in-date 80 (DDMMYYYY), error flag 1, error message 34 | Year range validation against system options (9911/9912) | Yes (_SUBPROGRAMS) |
| SXM651CL | SXM669 | exam number 60, period 60, site flag 30 (=999) | Submit the Examiner Fee Report job | Yes (SXM652 module folder) |
| MENU16 | SXM651CL | control value number 8228, values out | Job queue name lookup | Yes (CTLSRC utility) |
| SXM651JQ | SXM651CL (SBMJOB) | exam number, period, site flag (character) | Print overrides + report call | Yes (SXM652 module folder) |
| SXM651 | SXM651JQ | exam number, period, site flag (character) | Examiner Fee Report (YMS and Satellite) | Yes (SXM652 module folder) |

### 16.2 Display Files

| Display File | Formats | Used By |
|---|---|---|
| SXM669FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 (overlay) | SXM669 |

---

## 17. Error Handling

- **Program-defined messages:** four messages (IDs 1-4) are defined inline in the
  program's message area and compiled into a message text array (E-spec error block,
  message IDs 1-15, 60-character display). Each error path moves the applicable message
  text into the 60-character red error line (row 21), arms the field highlight/underline
  indicator, and redisplayed the screen for re-entry.
  - Message 1: period blank/zero.
  - Message 2: period not a valid calendar month.
  - Message 3: invalid selection marker at accept.
  - Message 4: no records loaded for the period.
- **Dynamic message:** the year-range failure shows the 34-character message produced by
  DAT506 (naming the configured allowed range).
- **Field emphasis:** period errors highlight the Exam Period field; the selection error
  underlines the Sel column of the subfile.
- **No CL error handler** is defined in the staged sources; unhandled runtime errors
  follow standard IBM i error handling (message to the job message queue, program ends).
- **No job-completion check:** submitted batch jobs are not verified (BR-017).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry authorization | None in the staged entry path -- no CLP staged, no SGM580/GETUSR call in SXM669. Access enforced by the calling menu and IBM i object authority. |
| Batch driver authorization | SXM651CL performs no authority check (contrast: sibling SXM670CL gates with SGM580, school user group, minimum level 1). |
| Data sensitivity | Examiner fee/payment data for satellite centres; exposure governed by menu and object authority only. |
| Record locking | None -- read-only module. |
| Audit | No audit fields are written by this module. |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Calling menu - launch mechanism not staged] --> S698[SXM669 selection program]
    S698 --> D10[DATE10]
    S698 --> D507[DAT507]
    S698 --> G525[SGM525]
    S698 --> D506[DAT506]
    S698 --> C651[SXM651CL batch report driver]
    C651 --> M16[MENU16 job queue lookup]
    C651 -->|SBMJOB background| JQ[SXM651JQ print driver]
    JQ --> R51[SXM651 Examiner Fee Report]
```

| Level | Program | Role |
|---|---|---|
| 0 | Calling menu | Launches SXM669 (mechanism not staged) |
| 1 | SXM669 | Selection screen and submission |
| 2 | DATE10, DAT507, SGM525, DAT506 | Date and validation utilities |
| 2 | SXM651CL | Batch report driver |
| 3 | MENU16 | Job queue lookup (called by SXM651CL) |
| 3 | SXM651JQ | Print job driver (background job) |
| 4 | SXM651 | Examiner Fee Report print program |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu: Satellite Examiner Payment Reports] --> P[SXM669 selection program]
    P --> F1[SXM669FM display file]
    P --> D1[DATE10]
    P --> D2[DAT507]
    P --> V1[SGM525 date validation]
    P --> V2[DAT506 year range validation]
    P --> E1[SXMEPRL1 exam period file]
    P --> E2[SGMEXM exam master]
    P --> MC[MENUCTL menu control]
    P --> C[SXM651CL batch report driver]
    C --> M16[MENU16 job queue lookup]
    C --> J[SXM651JQ print driver]
    J --> R[SXM651 Examiner Fee Report]
    R --> P1[SXM651RP print file]
    R --> P2[SXM651R2 print file]
    R --> P3[SXM651R3 print file]
    V2 --> OX[OPTIONX system options]
```

---

## 21. Logical Architecture

- **Presentation:** OPM RPG interactive program with a DDS display file (header +
  subfile + overlay), program-defined error line, and indicator-driven field emphasis.
- **Application:** single mainline plus two subroutines (list reload, list load);
  three-stage period validation via shared utilities; per-row batch submission.
- **Batch:** CL driver chain (queue lookup -> SBMJOB -> print overrides -> report
  program) running asynchronously on a centrally configured job queue.
- **Data:** three read-only physical files (exam period records, exam master, menu
  control) plus system options via a utility; no data maintenance anywhere in the path.
- **Configuration points:** job queue (menu control value 8228), year range (system
  options 9911/9912), site flag constant (999 in source).

---

## 22. Diagram Index

| Figure | File | Section | Status |
|---|---|---|---|
| Figure 1 -- Process Flow | `diagrams/fig1_process_flow.jpg` | 5.2 | To be rendered separately |
| Figure 2 -- Component Dependency | `diagrams/fig2_component_graph.jpg` | 20 | To be rendered separately |
| Figure 3 -- Call Hierarchy | `diagrams/fig3_call_hierarchy.jpg` | 19 | To be rendered separately |
| Figure 4 -- ERD | `diagrams/fig4_erd.jpg` | 12.5 | To be rendered separately |

---

## 23. Technical Observations

### 23.1 Code Complexity

SXM669 is a compact 223-line OPM program: one mainline plus two subroutines (NEWOPT,
LDSFLE). Complexity is low; the logic is a classic indicator-driven subfile selection
loop. The downstream report program SXM651 (1123 lines) is the only sizeable component
in the path and belongs to the SXM652 module's scope.

### 23.2 Notable Patterns

- **Shared message pattern:** E-spec error block with a compiled message text array;
  errors are raised by moving the message text into the screen error line and redisplaying
  (no message-file I/O).
- **Subfile selection pattern:** Sel column with 'X'/blank semantics, Select-All command
  key, marker validation pass before the action pass -- the same pattern used across the
  SXM exam family.
- **Twin-program pattern:** SXM669 and SXM678 (S697) are byte-identical apart from four
  lines (program-name header, Yamaha requirement header, display file F-spec, and the
  report driver CALL: SXM651CL vs SXM654CL). No cross-calls between the two.
- **Site flag pattern:** one shared report program (SXM651) serves YMS and satellite
  callers; the caller passes 0 or 999 to select the population (change-barred 171215
  modification in SXM651).

### 23.3 Missing Documentation

- No CLP is staged for S698; the menu launch mechanism is Unable to determine from
  source code.
- Physical file definitions for SXMEPRL1, SGMEXM, and OPTIONX are not staged; key
  structures and edit checks beyond program usage are Unable to determine from source
  code.
- The business meaning of exam period record status 'V' is not defined in staged sources.
- Report layout/contents of SXM651 are documented in the SXM652/SXM651 module, not here.

### 23.4 Commented-out / Removed Code

- Column-7 ground truth (verified): 223 lines, 67 column-7 '*' comment lines, 0 column-7
  '-' continuation/commented-out lines. There is no change-bar-commented-out code in
  SXM669 itself to record.
- Change marks: one active code line (the END tag line) carries a '?' change mark in the
  sequence-number area (columns 1-6, column 7 blank) -- an active line flagged by a prior
  change process, not commented-out code.
- No '-' (commented-out) code was found; nothing silently ignored.
- Related observation: the downstream SXM651 contains change-barred (171215) commented
  code (the pre-change YMS-only site filter) -- recorded here for traceability; it belongs
  to the SXM652 module's documentation scope.

---

## Appendix A: Dependency Inventory

Availability marks: Available = source confirmed in BIBASSRC/SCSRC (staged locally);
Available (CTLSRC) / Available (MMSRC) = confirmed in that source file; Not found =
searched all staged BIBASSRC source mirrors -- absent.

### A.1 Database Files

| File | Availability | Notes |
|---|---|---|
| SXMEPRL1 (Exam Period Records) | Not found | Physical file definition not staged; usage fully traceable from SXM669/SXM651 program code |
| SGMEXM (Exam Master) | Not found | Physical file definition not staged; usage traceable from program code |
| MENUCTL (Menu Control) | Available (CTLSRC) | MENUCTL.pf staged |
| OPTIONX (System Options) | Not found | Read only by the DAT506 utility (year range 9911/9912); not accessed directly by SXM669 |
| STCMST, SXMTCH, SXMRYTL1, SXMERF, TBLSTR, SFCSTR, SGMGRDL2 | Not found | Downstream SXM651 report files; outside S698's direct scope (SXM652 module) |

### A.2 Programs

| Program | Availability | Notes |
|---|---|---|
| SXM651CL (batch report driver) | Available | Staged in 01_SOURCE_FILE\SXM652_YMS_Examiner_Payment_Reports\ |
| SXM651JQ (print job driver) | Available | Staged in the same folder |
| SXM651 (Examiner Fee Report) | Available | Staged in the same folder |
| MENU16 (menu control value lookup) | Available (CTLSRC) | Called by SXM651CL |
| DATE10 (system date with century) | Available (CTLSRC) | |
| DAT507 (date format conversion) | Available (CTLSRC) | |
| SGM525 (calendar-date validation) | Available | Staged in 01_SOURCE_FILE\_SUBPROGRAMS\ |
| DAT506 (year range validation) | Available | Staged in 01_SOURCE_FILE\_SUBPROGRAMS\ |
| SGM580 (school user authority check) | Available (SCSRC) | Not called by this module (reference: sibling SXM670CL uses it) |
| Entry CLP for S698 | Not found | No CLP member in the staged module folder; launch mechanism Unable to determine from source code |

### A.3 Display Files

| File | Availability | Notes |
|---|---|---|
| SXM669FM | Available | Staged with the module (SCRN1/SCRN2/SCRN3) |

### A.4 Printer Files

| File | Availability | Notes |
|---|---|---|
| SXM651RP | Available | Staged with the SXM652 module; used by downstream SXM651 |
| SXM651R2 | Available | Staged with the SXM652 module; used by downstream SXM651 |
| SXM651R3 | Available | Staged with the SXM652 module; used by downstream SXM651 |

### A.5 Summary

- Direct dependencies of SXM669: 8 programs (5 Available, 1 Available (CTLSRC) x3 --
  MENU16/DATE10/DAT507), 1 display file (Available), 3 database files (1 Available
  (CTLSRC) MENUCTL, 2 Not found).
- Downstream (SXM651CL chain): 4 programs (all Available), 3 printer files (all
  Available).
- Not found: entry CLP, SXMEPRL1 definition, SGMEXM definition, OPTIONX, and the seven
  downstream SXM651 report files (outside S698's direct scope).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM669.RPG | 223 | 01_SOURCE_FILE\SXM669_Satellite_Examiner_Payment_Reports\SXM669.RPG |
| SXM669FM.DSPF | 84 | 01_SOURCE_FILE\SXM669_Satellite_Examiner_Payment_Reports\SXM669FM.DSPF |
| SXM651CL.CLP | 30 | 01_SOURCE_FILE\SXM652_YMS_Examiner_Payment_Reports\SXM651CL.CLP |
| SXM651JQ.CLP | 14 | 01_SOURCE_FILE\SXM652_YMS_Examiner_Payment_Reports\SXM651JQ.CLP |
| SXM651.RPG | 1123 | 01_SOURCE_FILE\SXM652_YMS_Examiner_Payment_Reports\SXM651.RPG |
| MENUCTL.pf | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| SGM525.rpg, DAT506.rpg, DAT507.rpg, DATE10.rpg | staged | 01_SOURCE_FILE\_SUBPROGRAMS\ |

Full text of every file is in the staged source folders listed above; no text is
reproduced in this document.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 standard (00_PROMPTS\BUSINESS_VIEW_PROMPT.md) as bound by S601_S765_DOC_BUILD_INSTRUCTIONS.md (sections 1-8 of S401_S450_DOC_BUILD_INSTRUCTIONS.md). S No S698, menu "Satellite Examiner Payment Reports". |

---

## Appendix D: Program Call Matrix

| Calling File | CALL Target | Purpose | Where Staged |
|---|---|---|---|
| SXM669.RPG | DATE10 | System date with century (header) | _SUBPROGRAMS (CTLSRC utility) |
| SXM669.RPG | DAT507 | Date format conversion (twice: header date, period date) | _SUBPROGRAMS (CTLSRC utility) |
| SXM669.RPG | SGM525 | Calendar-date validation of the period | _SUBPROGRAMS |
| SXM669.RPG | DAT506 | Year range validation of the period | _SUBPROGRAMS |
| SXM669.RPG | SXM651CL | Submit Examiner Fee Report job (exam number, period, 999) -- once per selected row | SXM652 module folder |
| SXM651CL.CLP | MENU16 | Resolve job queue from control value 8228 | CTLSRC utility |
| SXM651CL.CLP | SXM651JQ | SBMJOB: background print job | SXM652 module folder |
| SXM651JQ.CLP | SXM651 | Run the report after print overrides | SXM652 module folder |

---

*End of SXM669 Complete Functional Specification (Business View v2.0)*
*Document standard: Business View v2 | December 2026*
