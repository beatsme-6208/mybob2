# Re-print School Credit Note
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Re-print School Credit Note** module
(menu S637, program SPM877 / controller SPM877CL). Every story is traceable to the
staged source (`SPM877CL.CLP`, `SPM877.RPG`, `SPM877FM.DSPF`). Acceptance criteria are
written to be testable against the documented behaviour. Where behaviour could not be
traced from source, the story says: "Unable to determine from source code."

## Metadata

| Item | Value |
|---|---|
| Module | S637 -- Re-print School Credit Note |
| Primary Program | SPM877 |
| Controller | SPM877CL |
| Menu | S637 Re-print School Credit Note |
| Access Level | School user, minimum level 1 (SGM580 group 'SCH', program name 'SPM865') |
| Source Files | SPM877CL.CLP (27L), SPM877.RPG (289L), SPM877FM.DSPF (119L) |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authorised entry to the module |
| Epic 2: Finding the Credit Note | US-002, US-003, US-004 | Entry, validation, comment |
| Epic 3: Reviewing the Credit Note | US-005, US-006 | Header and line detail display |
| Epic 4: Re-printing the Credit Note | US-007, US-008 | Status gate and confirmed print |
| Epic 5: Navigation | US-009, US-010 | Line list toggle and exit |

## How to Access This Module

Menu S637 "Re-print School Credit Note" runs controller SPM877CL. After the
school-user authorisation check (SGM580, group 'SCH', minimum level 1, program name
'SPM865' -- as coded) succeeds, the controller runs SPM877, which shows the entry
screen (green-screen title: 'Re-print School Credit Note') with the date/time banner,
the credit note number entry field and the command keys at the bottom of the screen.

| Menu | Option | Called Program |
|---|---|---|
| S637 Re-print School Credit Note | (menu option number per Menu and Programs reference) | SPM877CL |

## Epic 1: Access and Security

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can view and re-print school
credit notes.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I sign on and select the menu option, when the controller runs, it obtains my
  user profile and calls the school authority check (SGM580, group 'SCH', minimum
  level 1, program name 'SPM865' as coded).
- Then, if the check does not return 'OK', the controller ends immediately and no
  screen is shown.
- Then, on success, the module screen appears.
Business rules covered: BR-001.
Notes for Business Owners: the program name used in the check is 'SPM865' (School
Debit Note Creation), not 'SPM877'. Access to this module therefore follows the access
record for SPM865; confirm with the business owner whether this is intended.

## Epic 2: Finding the Credit Note

### US-002 | Find a credit note by entering or searching its number
As a **school administration user**, I want to enter a credit note number or pick one
through the Credit Note Enquiry, so that I can reach the note I need to re-print
quickly.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given the entry screen, when I enter a credit note number and confirm, that note is
  loaded.
- Given the entry screen, when I press Cmd 02 (Search Credit Note#), the Credit Note
  Enquiry (SPM872) opens in a selection mode (mode flag 'M' as coded).
- Then, if the enquiry returns a credit note number, the note's header and line detail
  are loaded and shown.
- Then, if the enquiry returns nothing, I stay on the entry screen with my previous
  number.
Business rules covered: BR-009.
User interface: 'Re-print School Credit Note' entry screen (green-screen title:
'Re-print School Credit Note'), key entry mode, Credit Note# field; action key
Cmd 02 = Search Credit Note#.

### US-003 | Be told when a credit note is invalid or outside my authority
As a **school administration user**, I want a clear message when the note I entered
does not exist or is not in a school I may access, so that I never view or re-print a
note I should not touch.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given no credit note number is entered, when I confirm, the message "Credit Note #
  must be entered." is shown.
- Given a credit note number that does not exist, when I confirm, the message
  "Credit Note # is not valid." is shown.
- Given a valid credit note owned by a school I am not authorised for, when I confirm,
  the message "You are not authorised to view this credit note." is shown and the note
  is not displayed or printed.
Business rules covered: BR-003, BR-004, BR-005.

### US-004 | View the comment on the credit note
As a **school administration user**, I want to view any comment recorded on the
selected credit note, so that I can check the background before re-printing.
Priority: P1 | Confidence: Medium
Acceptance criteria:
- Given a loaded credit note, when I press Cmd 03 (Comment), program SPM874 opens with
  the note number and the comment is shown.
- Then, when I finish viewing, I return to the entry screen with the same note.
Business rules covered: BR-010.
Notes for Business Owners: SPM874 is not staged; the exact comment display is
"Unable to determine from source code."

## Epic 3: Reviewing the Credit Note

### US-005 | See the credit note header details
As a **school administration user**, I want to see the customer, store, status,
re-print count and total of the selected credit note, so that I can confirm it is the
right note before re-printing.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given a valid note, when it is loaded, the screen shows: credit note number, status,
  customer number and customer name (business name, or the formatted personal name
  when no business name exists), store number and store name, re-print count and the
  credit note total amount.
- Then, the values always reflect the current file contents: the header is rebuilt
  after a search and after each confirmed re-print.
Business rules covered: BR-012, BR-013, BR-014, BR-015.
User interface: 'Re-print School Credit Note' entry screen (green-screen title:
'Re-print School Credit Note'), display-only header fields.

### US-006 | See the original debit note line detail and the total
As a **school administration user**, I want the line list showing what the credit note
reverses -- student, class, invoice, debit note, item year-month, item amount and
credit amount -- so that I can verify the note before another copy goes out.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given a loaded note, when the screen refreshes, each credit note line appears with:
  line sequence, student number and name, class number and course unit name, invoice
  number, debit note number, item year-month, item amount (with GST) and credit amount
  (with GST).
- Then, the Credit Note Total Amt equals the sum of the line credit amounts including
  GST.
- Then, if the original debit note line for a credit line is missing, the row is still
  shown without the debit-side details; if a student, class, course unit or invoice
  lookup fails, that part of the row is blank.
Business rules covered: BR-011, BR-012.
User interface: 'Re-print School Credit Note' entry screen (green-screen title:
'Re-print School Credit Note'), subfile of up to 6 displayed rows with roll keys to
page.

## Epic 4: Re-printing the Credit Note

### US-007 | Be blocked from re-printing a credit note that is not in status 'C'
As a **school administration user**, I want re-printing blocked unless the note's
status is 'C', so that incomplete or closed notes are never re-issued in error.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given a loaded note whose status is not 'C', when I press Cmd 08 (Confirm
  Re-print), the message "Credit Note's status is not 'C', not allow to reprint." is
  shown and nothing is printed and the re-print count is unchanged.
- Given a loaded note whose status is 'C', when I press Cmd 08, the re-print proceeds.
Business rules covered: BR-006.
Notes for Business Owners: the business meaning of status 'C' is not defined in this
module's source (Unable to determine from source code).

### US-008 | Confirm the re-print and have it recorded on the note
As a **school administration user**, I want one Confirm action to print the note and
record who re-printed it and when, so that every paper copy is accounted for.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given a status-'C' note, when I press Cmd 08 (Confirm Re-print): the re-print count
  is increased by 1; the note is stamped with today's date, the current time and my
  user number; the header is saved; and the credit note print program (SPM870CL) is
  called with the note number.
- Then, when printing returns, the message "Credit Note printed." is shown and the
  screen refreshes with the incremented re-print count.
Business rules covered: BR-007, BR-008.
Notes for Business Owners: SPM870CL is not staged; the printed output itself is
"Unable to determine from source code." There is no limit on the re-print count.

## Epic 5: Navigation

### US-009 | Toggle the line-detail list on and off
As a **school administration user**, I want to hide and restore the line list, so that
I can see the header clearly or focus on the lines.
Priority: P2 | Confidence: Medium
Acceptance criteria:
- Given the line list on screen, when I press Cmd 06 (Toggle), the line rows are
  removed from the display.
- Then, when the note detail is next refreshed (after a Cmd 02 search or a confirmed
  re-print), the rows are rebuilt and shown again.
Business rules covered: BR-016.

### US-010 | Return out of the module without changing anything
As a **school administration user**, I want to leave the module at any point without
side effects, so that a mistaken entry cannot cause a print.
Priority: P1 | Confidence: High
Acceptance criteria:
- Given any point in the module, when I press Cmd 01 (Return), the module ends.
- Then, no file is changed unless a re-print was previously confirmed in this session.
Business rules covered: BR-017.

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Print program not staged | SPM870CL produces the actual paper copy; its output is not traceable from the staged source | US-008 |
| Comment program not staged | SPM874 (Cmd 03) is not staged; comment display not traceable | US-004 |
| Authorisation keyed to SPM865 | The SGM580 gate uses program name 'SPM865', not 'SPM877'; access to this menu follows the SPM865 access record | US-001 |
| User number derivation | The internal user number used in the cross-school check is derived irregularly and may be zero in practice | US-003 |
| Status 'C' undefined | What 'C' means (and when a note reaches it) is not defined in this module | US-007 |
| No re-print limit or extra approval | Every confirmed re-print increments the count with no cap | US-008 |

## Considerations for Modernisation

1. Fix or document the SGM580 program name ('SPM865' vs 'SPM877') and centralise menu
   access control.
2. Rebuild the cross-school check to always use the real internal user number.
3. Model the credit note status lifecycle explicitly (meaning of 'C', allowed
   re-print states).
4. Add a re-print audit log (who, when, copy number) beyond the header stamp, and
   consider limits or approval for repeated re-prints.
5. Offer electronic re-issuance (PDF / email) instead of paper-only.
6. Embed the credit note search and comment view on the main screen to reduce context
   switches.
