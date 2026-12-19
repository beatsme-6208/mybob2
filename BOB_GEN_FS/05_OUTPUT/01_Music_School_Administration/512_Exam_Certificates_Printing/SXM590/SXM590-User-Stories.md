# Exam Certificates Printing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Exam Certificates Printing** module (S512, primary program
SXM590 with CLP wrapper SXM590CL). Roles are expressed in plain business terms. Each
acceptance criterion is testable and traceable to the staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S512 -- Exam Certificates Printing |
| Primary Program | SXM590 (panel) |
| Controller | SXM590CL (SGM580 authority check, then CALL SXM590) |
| Menu | Exam Certificates Printing (screen title "Examination Certificates Printing") |
| Access Level | SGM580 school-user check: user type 'SCH', minimum level 1, program reference 'SXM590' |
| Source Files | 01_SOURCE_FILE\SXM590_Exam_Certificates_Printing\ (SXM590.RPG, SXM590CL.CLP, SXM590FM.DSPF, SXM590IP.PRTF, SXM590RP.PRTF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Choose the examination and period | US-001, US-002 |
| Epic 2: Produce the certificates | US-003, US-004, US-005, US-006 |

## How to Access This Module

Menu: Exam Certificates Printing. After the CLP authority check passes, screen SXM590
shows the exam code field (with resolved exam name), the exam period field (YYYYMM), a
subfile of batches (selection mark, batch number, school, exam date, number of passed
candidates), and the command footer (Cmd01 Return, Cmd03 Srch Exam, Cmd04 Prt By Can#,
Cmd05 Prt By Sch, Cmd06 Select All, Cmd07 Accept; select with 'X', view detail with
'I').

## Epic 1: Choose the examination and period

### US-001 | Search for an examination code and see its name

As a school administration user,
I want to search for an exam code and have its name displayed,
So that I am certain I am working on the right examination.

Acceptance Criteria:
- Cmd03 opens the exam search and returns an exam code (BR-011).
- The exam name beside the code is resolved from the exam master; a blank or unknown
  code is rejected with the specific error and the name cleared (BR-002).
- There is no exam-category or registration restriction in this module (BR-004).

### US-002 | List the printable batches for an exam and period with passed-candidate counts

As a school administration user,
I want the screen to list, for my chosen exam and exam period, every printable batch
with its school, exam date and the number of passed candidates,
So that I know exactly which certificates will be produced.

Acceptance Criteria:
- A blank exam period is rejected with "Exam Period must not be blank !"; an invalid
  format is rejected with "Exam Period not valid, please check !"; an out-of-range
  year shows the validator's own text (BR-003).
- The list shows only confirmed ('C') batch rows whose schedule year-month equals the
  entered period (BR-005).
- Each line's count is the number of confirmed detail rows whose application result
  status is not blank, 'F' or 'Q' -- i.e. the passed candidates (BR-006).

## Epic 2: Produce the certificates

### US-003 | Mark batches for printing, including Select All

As a school administration user,
I want to mark individual batches 'X' and 'I', or mark all at once,
So that I control which certificates are printed and how.

Acceptance Criteria:
- 'X' = batch certificate print, 'I' = view/print batch detail (screen help text).
- Cmd06 marks every line that has a batch number (BR-007).
- Any other mark value is rejected with "Please key in X=SELECT and I=VIEW Detail only
  !" and the line is flagged; nothing is submitted (BR-008).
- Accept with no marks at all simply redisplays the screen (BR-010).

### US-004 | Submit batch certificate printing for all 'X' marked batches

As a school administration user,
I want Accept to hand every 'X' marked batch to the batch certificate submission
program,
So that the full set of certificates is produced for the batch.

Acceptance Criteria:
- For each 'X' line, SXM616CL is called with the batch number, in subfile order
  (BR-010).
- After the pass, the program returns to the menu (BR-010).
- The certificate content and spool layout follow the staged printer definitions
  (candidate name, grade description, result, result date on a 66 x 80 image page),
  while the printed job itself is produced by the (not-staged) print program: Unable
  to determine from source code (BR-013).

### US-005 | View/print certificate detail for a single batch

As a school administration user,
I want to mark a batch line 'I' and, on Accept, have the individual program called
with the batch, exam period, exam code, school name and passed-candidate count,
So that I can review or print the certificate detail for one batch at a time.

Acceptance Criteria:
- The first 'I' line reached is handed to SXM591 with all five values; its 'I' mark is
  then cleared and the screen redisplayed, so 'I' lines are processed one at a time
  (BR-009).
- SXM591's own screen/print behaviour: Unable to determine from source code (program
  not staged).

### US-006 | Use the alternate print entries (by candidate number, by school)

As a school administration user,
I want direct print commands by candidate number (Cmd04) and by school (Cmd05),
So that I can produce certificates without walking the batch list.

Acceptance Criteria:
- Cmd04 calls the print-by-candidate-number program SXM592 (BR-012).
- Cmd05 calls the print-by-school program SXM593 (BR-012).
- Both programs are not staged: their behaviour is Unable to determine from source code.

## Known Gaps and Business Risks

- SXM505, SXM591, SXM592, SXM593 and SXM616CL are not in the source mirror; every
  statement about their internal behaviour is "Unable to determine from source code."
- File layouts for SXMSDHL2, SXMSDD, SXMEAP, SGMEXML1 are not staged; behaviour
  statements rest on RPG usage only.
- The meaning of the result-status values 'F' and 'Q' in the passed-candidate filter
  is not documented in the staged source.

## Considerations for Modernisation

- Recover or rebuild the five missing called programs before any migration.
- Replace the fixed-position image certificate layout with a data-driven template.
- Add an on-screen confirmation / spool status for submitted print jobs.

---

*End of SXM590 User Stories -- Business View v2.0, module S512.*
