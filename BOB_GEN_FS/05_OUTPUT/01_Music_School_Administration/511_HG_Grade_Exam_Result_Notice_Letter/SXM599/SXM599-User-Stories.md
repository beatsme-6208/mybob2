# HG Grade Exam Result Notice Letter
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **HG Grade Exam Result Notice Letter** module (S511, primary
program SXM599 with CLP wrapper SXM599CL). Roles are expressed in plain business terms.
Each acceptance criterion is testable and traceable to the staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S511 -- HG Grade Exam Result Notice Letter |
| Primary Program | SXM599 (panel) |
| Controller | SXM599CL (SGM580 authority check, then CALL SXM599) |
| Menu | HG Grade Exam Result Notice Letter (screen title "Print Examination Results Notification") |
| Access Level | SGM580 school-user check: user type 'SCH', minimum level 1, program reference 'SXM599' |
| Source Files | 01_SOURCE_FILE\SXM599_HG_Grade_Exam_Result_Notice_Letter\ (SXM599.RPG, SXM599CL.CLP, SXM599FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Choose the examination and period | US-001, US-002 |
| Epic 2: Select batches and collection dates | US-003, US-004 |
| Epic 3: Produce the result notices | US-005, US-006, US-007 |

## How to Access This Module

Menu: HG Grade Exam Result Notice Letter. After the CLP authority check passes, screen
SXM599 shows the exam code field (with resolved exam name), the exam period field
(YYYYMM), a subfile of batches (selection mark, batch number, school, exam date,
candidate count, From date, To date), and the command footer (Cmd01 Return, Cmd03 Srch
Exam, Cmd07 Accept; select with 'X', view detail with 'I').

## Epic 1: Choose the examination and period

### US-001 | Search for an examination code and see its name

As a school administration user,
I want to search for an exam code and have its name displayed,
So that I am certain I am working on the right examination.

Acceptance Criteria:
- Cmd03 opens the exam search and returns an exam code (BR-015).
- The exam name beside the code is resolved from the exam master; a blank or unknown
  code is rejected with the specific error and the name cleared (BR-002).
- Only exams present in the exam candidate register proceed further
  ("You have not select any item to print !") (BR-003).
- Exams whose category is not 'HG' are rejected with "Printing is only allowed for
  Yamaha Higher Grade Exam !" (BR-004).

### US-002 | List the printable batches for an exam and period with candidate counts

As a school administration user,
I want the screen to list, for my chosen exam and exam period, every printable batch
with its school, exam date and the number of confirmed candidates,
So that I know exactly which result notices will be produced.

Acceptance Criteria:
- A blank exam period is rejected with "Exam Period must not be blank !" (BR-005).
- Invalid period format is rejected with "Exam Period not valid, please check !"; an
  out-of-range year shows the validator's own text (BR-005).
- The list shows only confirmed ('C') batch rows whose schedule year-month equals the
  entered period (BR-006).
- Each line shows the candidate count = number of confirmed detail rows for that batch
  (BR-007), and the school short name (blank if the school cannot be resolved) (BR-006).

## Epic 2: Select batches and collection dates

### US-003 | Mark batches for printing, including Select All

As a school administration user,
I want to mark individual batches 'X' and 'I', or mark all at once,
So that I control which result notices are printed and how.

Acceptance Criteria:
- 'X' = batch print, 'I' = individual candidate view/print (screen help text).
- Cmd06 marks every line that has a batch number (lines with a zero batch number are
  not marked) (BR-008).
- Any other mark value is rejected with "Please key in 'X' to SELECT !" and the line
  is flagged; nothing is submitted (BR-009).
- Accept with no marks at all simply redisplays the screen (BR-012).

### US-004 | Key and validate per-batch collection dates

As a school administration user,
I want to key, on each marked batch line, the From and To dates of the collection
period, and be told immediately if they are wrong,
So that the notice letters carry the correct collection dates.

Acceptance Criteria:
- A marked line with a missing From date gives "Payment From Date cannot be blank !";
  a missing To date gives "Payment To Date cannot be blank !" (BR-010).
- Invalid calendar dates give "Invalid Date keyed in !"; out-of-range dates show the
  validator's own message (BR-010).
- A From date later than the To date gives "Payment From Date must be earlier than To
  Date !" (BR-011).
- Each failing line is flagged and the screen redisplayed; no printing is submitted.

## Epic 3: Produce the result notices

### US-005 | Submit batch printing for all 'X' marked batches

As a school administration user,
I want Accept to hand every 'X' marked batch to the batch print submission program with
its batch number and collection dates,
So that the full set of result notice letters is produced in the background.

Acceptance Criteria:
- For each 'X' line, SXM605CL is called with the line's batch number, From date and To
  date, in subfile order (BR-013).
- After the pass, the program returns to the menu (BR-013).
- The printed content itself is produced by the (not-staged) print program: Unable to
  determine from source code.

### US-006 | View/print the notice for an individual candidate

As a school administration user,
I want to mark a single batch line 'I' and, on Accept, have the individual print
program called for that batch with its collection dates,
So that I can view or print the notice for an individual candidate on demand.

Acceptance Criteria:
- The first 'I' line reached is handed to SXM606 with batch number, From date and To
  date; its 'I' mark is then cleared and the screen redisplayed, so 'I' lines are
  processed one at a time (BR-014).
- SXM606's own screen/print behaviour: Unable to determine from source code (program
  not staged).

### US-007 | Use the alternate print entries (by candidate number, by school)

As a school administration user,
I want direct print commands by candidate number (Cmd04) and by school (Cmd05),
So that I can produce notices without walking the batch list.

Acceptance Criteria:
- Cmd04 calls the print-by-candidate-number program SXM592 (BR-016).
- Cmd05 calls the print-by-school program SXM593 (BR-016).
- Neither command shows footer help text on the screen, and both programs are not
  staged: their behaviour is Unable to determine from source code.

## Known Gaps and Business Risks

- SXM505, SXM592, SXM593, SXM605CL and SXM606 are not in the source mirror; every
  statement about their internal behaviour is "Unable to determine from source code."
- File layouts for SXMSDHL2, SXMSDD, SXMECA, SGMEXML1 are not staged; behaviour
  statements rest on RPG usage only.
- No on-screen confirmation after batch submission; job outcomes are not reported back
  to the user.

## Considerations for Modernisation

- Recover or rebuild the five missing called programs before any migration.
- Replace per-line date keying with a single collection-period entry with per-line
  override.
- Add an on-screen confirmation / spool status for submitted print jobs.

---

*End of SXM599 User Stories -- Business View v2.0, module S511.*
