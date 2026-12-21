# Re-print School Debit Note
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Re-print School Debit Note** module
(menu S636, program SPM876 / controller SPM876CL). Every story is traceable to the
staged source (`SPM876CL.CLP`, `SPM876.RPG`, `SPM876FM.DSPF`). Acceptance criteria
are written to be testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S636 -- Re-print School Debit Note |
| Primary Program | SPM876 |
| Controller | SPM876CL |
| Menu | S636 Re-print School Debit Note (calling menu/option number not stated in the menu CSV) |
| Access Level | School user, minimum level 1 (SGM580 group 'SCH', program name 'SPM865') |
| Source Files | SPM876CL.CLP (27L), SPM876.RPG (297L), SPM876FM.DSPF (134L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access and Security | US-001, US-002 |
| Epic 2: Finding a Debit Note | US-003, US-004, US-005 |
| Epic 3: Reviewing the Debit Note | US-006, US-007 |
| Epic 4: Re-printing the Debit Note | US-008, US-009, US-010 |

## How to Access This Module

Menu S636 "Re-print School Debit Note" runs controller SPM876CL. After the
school-user authorisation check (SGM580, group 'SCH', minimum level 1, program name
'SPM865') succeeds, the user sees a single screen titled
"Re-Print School Debit Note -" (green-screen title: 'Re-Print School Debit Note -')
with the system date/time banner, the debit note number entry field, the debit note
summary (school, customer, batch, student count, status, re-print count, totals) and
the command line.

## Epic 1: Access and Security

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can re-print school debit notes.
Priority: P0 | Confidence: High
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, group 'SCH', minimum level 1, program name 'SPM865' -- the debit
  note creation program name, as passed in the controller source).
- If the check does not return 'OK', the controller ends immediately and no screen
  is shown.
- Business Rules Covered: BR-001.
- Notes for Business Owners: access is effectively gated on the debit note creation
  program authorisation ('SPM865'), not on 'SPM876'; see Known Gaps.

### US-002 | Have my user identity applied automatically to any re-print
As a **school administration user**, I want the system to know who I am and to stamp
my user on the debit note when I re-print, so that there is an audit trail of who
re-printed what.
Priority: P1 | Confidence: High
Acceptance criteria:
- The system looks up my signed-in user ID in the menu user file and uses the
  resulting internal user number (zero when I have no menu user record).
- When a re-print is confirmed, my user number together with the current date and
  time is written to the debit note header.
- Business Rules Covered: BR-002, BR-011.

## Epic 2: Finding a Debit Note

### US-003 | Locate a debit note by number or by searching
As a **school administration user**, I want to enter a debit note number directly or
open a search to find it, so that I can target the correct debit note quickly.
Priority: P0 | Confidence: High
Acceptance criteria:
- I can type the debit note number into the debit note field.
- Cmd 02 opens the School Debit Note Enquiry (SPM868) in search mode starting from
  zero; if I select a debit note there, its number is loaded here; if I return
  without selecting, the screen is redisplayed with my previous value.
- Business Rules Covered: BR-008.
- User Interface: main screen (green-screen title: 'Re-Print School Debit Note -'),
  Key Entry mode; fields visible: Date, Debit Note#, Batch #, Customer #/name,
  School code/name, status, re-print count, No. of students, total/outstanding/void
  amounts; action keys: Cmd 01 End, Cmd 02 Search Debit Note (plus Cmd 03/Cmd 08,
  see US-007/US-009).

### US-004 | Be told when a debit note number is missing or does not exist
As a **school administration user**, I want a clear message when the debit note
number is missing or invalid, so that I do not act on the wrong or no debit note.
Priority: P0 | Confidence: High
Acceptance criteria:
- If the debit note field is empty/zero when I press Enter, the message "Debit Note
  # must be entered." is shown and the debit note field is highlighted.
- If the number does not resolve to a debit note, the message "Debit Note # is not
  valid." is shown and I stay on the screen to correct it.
- Business Rules Covered: BR-003, BR-004.

### US-005 | Only see debit notes I am authorised for (cross-school check)
As a **school administration user**, I want debit notes from schools I am not
authorised for to be blocked, so that I cannot view or re-print another school's
debit notes.
Priority: P0 | Confidence: High
Acceptance criteria:
- For the loaded debit note, my school access authority is checked against the
  school that owns the debit note (program SGM527).
- If I am not authorised, the message "You are not authorised to view this debit
  note." is shown and the debit note cannot be used.
- The check is repeated on every screen pass, not only when the debit note changes.
- Business Rules Covered: BR-005.

## Epic 3: Reviewing the Debit Note

### US-006 | See the debit note summary (school, customer, batch, status, counts, totals)
As a **school administration user**, I want the debit note summary displayed before
I decide to re-print, so that I can confirm it is the right document.
Priority: P0 | Confidence: High
Acceptance criteria:
- After a valid, authorised debit note is loaded, the screen shows: batch number,
  customer number and customer name (business name where present, otherwise the name
  built from the customer's name parts), school code and school name, number of
  students, debit note status, current re-print count, and the debit note total
  amount, outstanding amount and void amount.
- The per-line detail subfile is displayed once a debit note with detail lines is
  loaded (detail-loaded flag): each row shows the line sequence, student number and
  name, invoice number/sequence, year/month reference, item amount, outstanding
  amount, class and course unit, void amount and line status flag.
- The totals are accumulated from the detail lines (item amount plus GST per line
  into the debit note total; outstanding and void amounts from the per-line invoice
  lookups).
- Business Rules Covered: BR-006, BR-007.
- User Interface: main screen (green-screen title: 'Re-Print School Debit Note -'),
  Detail mode; the detail area on the screen shows line headers (Seq, Student
  #/Name, Invoice#/Seq, Item Amt, Class, O/S Amt, Void Amt, Sts) and the rows are
  populated for each detail line of the loaded debit note.

### US-007 | View the related credit note for the debit note
As a **school administration user**, I want to open the related credit note from the
same screen, so that I can compare the debit and credit documents before re-printing.
Priority: P1 | Confidence: Medium
Acceptance criteria:
- Cmd 03 opens the credit note view program (SPM875) with the current debit note
  number; when I return, the debit note screen is redisplayed.
- The internals of the credit note view are "Unable to determine from source
  code." (SPM875 is not staged).
- Business Rules Covered: BR-009, BR-012 (the Cmd 03 key is displayed once a debit
  note with detail lines is loaded; otherwise the command can be entered at the
  command line).

## Epic 4: Re-printing the Debit Note

### US-008 | Re-print only a debit note in the required status
As a **school administration user**, I want re-printing to be refused for debit
notes that are not in the required status, so that only appropriate documents can be
re-issued.
Priority: P0 | Confidence: High
Acceptance criteria:
- Cmd 08 (Confirm Re-Print) on a debit note whose status is not 'C' produces the
  message "Debit Note's status is not 'C', not allow to reprint." and nothing is
  printed.
- No header update or print call occurs in that case.
- Business Rules Covered: BR-010.
- Notes for Business Owners: 'C' is the "Created" status written by the debit note
  creation program (SPM865, module S631); other post-creation statuses are not
  defined in this module's source.

### US-009 | Confirm a re-print and see that it was printed
As a **school administration user**, I want one Confirm action to re-issue the debit
note and give me a confirmation, so that re-printing is a single controlled step
with an audit trail.
Priority: P0 | Confidence: High
Acceptance criteria:
- Cmd 08 on a 'C' debit note increments the re-print count by 1, stamps the header
  with the current date, time and my user number, and saves the header.
- The print program (SPM869CL) is then called with the debit note number; its
  printing behaviour is "Unable to determine from source code." (SPM869CL is not
  staged).
- The confirmation message "Debit Note printed." is shown, and the screen resets
  with the summary re-loaded (new re-print count visible).
- Business Rules Covered: BR-011, BR-002.
- Notes for Business Owners: the "Debit Note printed." message is shown after the
  print program call returns; the module does not surface print failures.

### US-010 | Leave the module without re-printing anything
As a **school administration user**, I want to end the session at any point without
re-printing, so that a mistaken selection cannot be issued.
Priority: P1 | Confidence: High
Acceptance criteria:
- Cmd 01 (End) terminates the module without any re-print and without any update to
  the debit note header.
- Business Rules Covered: BR-013.

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Print program not staged | SPM869CL (the actual printer) is not in the staged source; print layout, printer routing and failure handling are "Unable to determine from source code." The on-screen "Debit Note printed." is shown regardless of print outcome. | US-009 |
| Credit note view not staged | SPM875 is not staged; the related credit note view behaviour is "Unable to determine from source code." | US-007 |
| Auth program name quirk | SGM580 is called with program name 'SPM865' (creation program), so access is tied to debit note creation authorisation; intent is "Unable to determine from source code." | US-001 |
| Invoice columns depend on the invoice detail file | The per-line year/month, outstanding and void columns are filled only when the invoice line (invoice number + sequence) is found in the invoice detail file (SPMIVD); a line without a matching invoice line shows zero in those columns and adds nothing to the outstanding/void totals. | US-006 |
| Status 'C' gate | Re-print requires status 'C'; the business meaning of 'C' is owned by the debit note creation family (SPM865, S631), not this module. | US-008 |
| User identity fallback | Users with no menu user record end up with user number zero, which is used in the school-authority check and would be stamped on the header. | US-002 |

## Considerations for Modernisation

1. Align the SGM580 program-name parameter with the module's own name, or make the
   shared 'SPM865' gate explicit configuration.
2. Give the leftover 'Cmd 06 = Toggle' hint a handler or remove it (the display file
   conditions it on the detail-loaded flag and references a command field,
   SFLDROP(CF06), that is not defined on SCRN1).
3. Surface the real print outcome from SPM869CL (success/failure, printer used)
   instead of an unconditional confirmation.
4. Pass the authorisation results from the controller to the main program instead of
   re-deriving the user from the menu user file, so the audit stamp always reflects
   the authorised identity.
5. Document the debit note status model (meaning of 'C') jointly with the debit note
   creation and re-print modules.
