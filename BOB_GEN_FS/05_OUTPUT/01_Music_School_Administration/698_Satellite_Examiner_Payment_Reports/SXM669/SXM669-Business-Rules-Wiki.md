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
