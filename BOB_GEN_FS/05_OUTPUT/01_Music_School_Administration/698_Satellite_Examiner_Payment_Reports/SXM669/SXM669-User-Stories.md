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
