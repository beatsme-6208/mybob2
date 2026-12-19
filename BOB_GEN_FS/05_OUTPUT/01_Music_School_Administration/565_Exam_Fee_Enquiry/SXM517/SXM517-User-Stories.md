# Examination Fee Enquiry
## User Stories

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Module:** Examination Fee Enquiry (SXM517CL / SXM517, menu S565)
> **Companion documents:** `SXM517-Business-Rules-Wiki.md`, `SXM517-ERD.md`,
> `SXM517-Complete-Functional-Specification.md`

---

## US-001 | View examination fees for an exam grade

As an **examination administration user**, I want to enter an exam grade code
and see the list of examination fee records for that grade, so that I can
check what fee applies for each exam record.

Acceptance Criteria:
- Given I open the module from the menu (after the authority check passes),
  when the first screen appears, then it shows the system name, the title
  "Examination Fee Enquiry", the system date and time, the Exam Grade Code
  and Exam Grade Status fields, and a subfile with 14 lines of exam fee
  records.
- Given I enter an exam grade code that exists and press CHG, when the new
  list loads, then it starts at the fee records of that exam grade and each
  line shows the fee start date, the fee end date, the exam grade code, the
  exam description, the fee amount and the record status.
- Given I enter an exam grade code that does not exist and press CHG, when
  the list loads, then it starts at the very first exam fee record overall.

## US-002 | Filter the list by exam grade status

As an **examination administration user**, I want to filter the displayed
exam fee records by exam grade status (default Active), so that I can focus
on active records, look at inactive records, or see everything.

Acceptance Criteria:
- Given the default status "A" is shown, when the list loads, then only
  records that are active (not inactive and not past their end date) are
  displayed.
- Given I set the status to "I" and press CHG, when the list loads, then
  inactive or ended records are displayed and still-active records are not.
- Given I clear the status to blank and press CHG, when the list loads, then
  all records are displayed.
- Given I set the status to any other character and press CHG, when the
  screen re-displays, then the message "Please key in A=Active, I-Inactive
  or Blank only !" is shown and the list is not re-loaded.

## US-003 | See the fee amount the way it is actually collected

As an **examination administration user**, I want the fee shown on each line
to reflect whether that exam record's fee is GST-inclusive, so that the
amount I see matches the amount that will actually be collected from the
student or the external party.

Acceptance Criteria:
- Given a record whose fee amount is not GST-inclusive (GST flag "N" or
  blank), when the line is displayed, then the fee shown is the sum of the
  exam fee, facilitator fee, missing fee and re-collection components plus
  the current GST rate applied to that sum.
- Given a record whose fee amount is GST-inclusive (GST flag "Y" or "A"),
  when the line is displayed, then the fee shown is the sum of the exam fee,
  facilitator fee, missing fee and re-collection components with no GST added.
- Given a record that has ended (its end date is before the system date),
  when the line is displayed, then its record status is shown with different
  line attributes from an active record.

## US-004 | Page through a long exam fee list

As an **examination administration user**, I want to press the rollup key to
see more lines when a list is longer than one screen, so that I can browse
the full list of fee records.

Acceptance Criteria:
- Given a list of fee records longer than 14 lines, when I press the rollup
  key, then the list reloads from the start of the positioned exam grade
  (the staged source re-runs the positioning routine; see Known Gaps in the
  business rules wiki).
- Given the rollup key, when the subfile has no more records, then the screen
  shows no lines.

## US-005 | Return to the menu cleanly

As an **examination administration user**, I want to press Cmd 01 to leave
the module, so that I can return to the menu without leaving a partial search
behind.

Acceptance Criteria:
- Given I am on the enquiry screen, when I press Cmd 01, then the internal
  search fields are reset (exam grade number and search date zeroed) and the
  program ends normally, returning to the menu.

## US-006 | Be stopped from using an invalid status entry

As an **examination administration user**, I want an on-screen message when I
enter an invalid exam grade status, so that I can correct my input without
guessing.

Acceptance Criteria:
- Given I enter a character that is not "A", "I" or blank in the Exam Grade
  Status field, when I confirm the screen, then the message "Please key in
  A=Active, I-Inactive or Blank only !" is shown in the message line.
- Given the error message is shown, when I correct the field to a valid value
  and re-confirm, then the message is cleared and the list is re-loaded.
