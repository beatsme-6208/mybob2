# Select Batches for Cert.Printing

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Select
Batches for Cert.Printing module (SST702CL / SST702) from the point of view of
the people who use it: the staff who work through the queue of student
certificate batches and release them for printing. Stories are written in plain
business language and grouped by theme so that business stakeholders, product
owners and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so
that [I get a business outcome]. Acceptance criteria state what must be true for
the story to be considered complete, and every criterion is traceable to the
staged source of this module.

A caution that applies to several stories below: the programs that actually
produce the certificates (SST549 for viewing, SST709 for Attendance/Graduation
printing, SST848CL for FSS printing) are not in the staged source set, so the
appearance of the printed certificate, the spooled output and any follow-up
update are recorded as "Unable to determine from source code."

---

## Metadata

| Field | Value |
|---|---|
| Module | Select Batches for Cert.Printing (S668) |
| Primary Program | SST702 |
| Controller | SST702CL |
| Screen File | SST702FM (batch list, search page, message footer) |
| Action programs (called, not staged) | SST549 (view details), SST709 (Attendance/Graduation print), SST848CL (FSS print) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Student certificates |
| Primary Users | School administration users who process student certificates (school user group, minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST702.RPG, SST702CL.CLP, SST702FM.DSPF (staged) |

---

## Story Map Overview

The 10 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic E1 -- Access | US-001 | Opening the batch selection screen, with the standard entry check and the certificate print form being prepared |
| Epic E2 -- Finding the batches | US-002, US-003, US-004 | Where the list starts, which statuses are listed, what the list tells the operator, paging through the queue |
| Epic E3 -- Choosing what to do with a batch | US-005, US-006, US-007 | Print Attendance/Graduation certificates, print FSS certificates, view the certificates inside a batch |
| Epic E4 -- Guard rails | US-008 | Being stopped from reprinting a batch that is already processed, and from mismatched actions |
| Epic E5 -- Accepting and leaving | US-009, US-010 | Accepting the marked batches and getting a refreshed list; leaving without printing |

---

## How to Access This Module

This module is reached from the Music School Administration menu as the option
"Select Batches for Cert.Printing" (S No 668; option number not confirmed from
source). Entry is protected by the standard school-user access check (user group
'SCH', minimum access level 1, program name 'SST702'); the shared check program
shows its own explanation if the user is not entitled, and the batch screen
never opens.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SST702CL |

---

## Epic E1 -- Access

---

### US-001 | Open the Certificate Batch Selection Screen

**As a** school administration user who processes student certificates,
**I want to** open the certificate batch selection screen from the menu,
**so that** I can work through the batches of student certificates that are
waiting to be printed.

**Priority:** P0 -- Must Have | **Confidence:** High (screen and entry logic are
in staged source; the certificate output itself is not)

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against the
  school user group with minimum access level 1 for program 'SST702'; the check
  also confirms that I exist in the user master and the school user master, that
  a user access level is set for me, and that my level reaches the program access
  level registered for 'SST702' if one exists.
- Given the check does not return OK, then the shared authorisation screen shows
  the reason and the module ends; the batch list is never opened.
- Given the check passes, then the certificate print form is prepared for my job
  before the screen opens: print file SST702IP on the certificate form, 66 lines
  by 132 columns, 6 lines per inch, zero front margin. I am not asked to choose a
  printer or a form at any point on the screen.
- Given the screen opens, then it shows my system name and screen name from the
  shared caption record, the reference 'SST702', the title "Select Batches For
  Certificates Printing", the current date and time, the "Start From" batch
  number field blank, and the "Batch Status" field pre-set to A (Active) with the
  hint "( A=Active, C=Completed, Blank=All )".
- Given the screen opens, then the batch list is filled immediately: up to 12
  batches, starting at the first batch when the start-from number is blank,
  showing only Active batches while the status filter is A.
- Given I am on the screen, then nothing is printed until I press Cmd 05 (Accept
  Print) with at least one batch marked.

**Business Rules Covered:** BR-001 (entry check), BR-002 (certificate print form
prepared), BR-020 (captions; no user-level filtering of the list) -- Business
Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Select Batches for Cert.Printing -- batch selection screen (record
formats SCRN1 search page + SCRN2 batch list + SCRN3 footer, 24 rows by 80
columns). Green-screen title: 'Select Batches For Certificates Printing'.

Row 1 shows the reference 'SST702' at column 2, the centred system name at
column 20 (reverse video) and "Date:" with the current date at columns 65/71.
Row 2 carries the title at column 20 and "Time:" with the current time. Row 3
labels "Start From:" in pink, row 4 the "Batch Number.:" field, row 5 the
"Batch Status.:" field with the A/C/blank hint. Rows 7-8 carry the column
captions. Row 21 is the red error line, row 22 the shared screen-name caption,
and rows 23-24 the footer: 'Cmd 01 = Return', 'Cmd 05 = Accept Print' (red), 'Opt
: X - Attendance/Graduation Cert', 'F - FSS Cert, I - View Details' (blue) and
'Roll Keys to Page' (green).

---

## Epic E2 -- Finding the batches

---

### US-002 | Start the Batch List Where I Want and Filter by Status

**As a** school administration user,
**I want to** tell the screen which batch number to start from and whether I want
Active batches, Completed batches or everything,
**so that** the list shows the part of the certificate queue I am working on
today.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I key a batch number in the "Start From" field and press Cmd 02 (the
  change key), then the list is rebuilt starting at that batch number and keeps
  only the batches that match the status currently in the "Batch Status" field.
- Given I leave the start-from field blank, then the list starts at the first
  batch in the file.
- Given I give a start-from number beyond the last batch, then the list is simply
  empty (there is no "batch not found" message).
- Given the status field holds A, then only Active batches are listed; given it
  holds C, then only Completed batches are listed; given I clear it, then every
  batch is listed whatever its status.
- Given the status field holds anything else, then "Please key in A=Active,
  C=Completed, Blanks=All Record !" is shown, the status field is shown in reverse
  image with the cursor placed on it, and the list is not rebuilt until I correct it.
- Given I have changed the start-from number or the status and accept a print
  run, then the same start point and filter are used to rebuild the list
  afterwards, so I can carry straight on.

**Business Rules Covered:** BR-003 (start-from search), BR-004 (status filter and
its validation), BR-017 (rebuild after a run) -- Business Rules Wiki section 4

#### User Interface

**Screen:** batch selection screen. "Start From:" at row 3 column 4 (pink);
"Batch Number.:" at row 4 column 4 with the numeric, zero-suppressed field at row
4 column 19; "Batch Status.:" at row 5 column 4 with the 1-character field at row
5 column 19 and the caption "( A=Active, C=Completed, Blank=All )" at column 21.
The status field is shown in reverse image, with the cursor placed on it, under
its error indicator.

---

### US-003 | Read Enough About Each Batch to Decide What to Print

**As a** school administration user,
**I want to** see, for each batch, its number, kind of certificate, printing
month, status, how many certificate records it holds and whose batch it is,
**so that** I only release the batches that should be printed now.

**Priority:** P0 -- Must Have | **Confidence:** High for the list itself; Low for
the exact business meaning of the stored dates (batch file layout not staged)

#### Acceptance Criteria

- Given a batch is listed, then it shows an option column I can type in, the
  batch number, the certificate type (red), the printing year and month, the
  batch status (yellow), a date taken from the batch record, the number of
  records, a name (blue), a generation date (yellow) and a generation time (red).
- Given the record count is shown, then it has been counted at that moment from
  the certificate detail records belonging to the batch -- not copied from a
  stored total -- so it reflects the batch as it stands.
- Given a batch contains no certificate records, then it is still listed, with a
  blank count.
- Given the name column, then it comes from the school user master for the user
  number held on the batch; given that user number is unknown, then the name is
  blank and the batch is still listed without any warning.
- Given a name is longer than the name column, then it is cut to the column width
  (18 characters).
- Given the two date columns, then the stored year/month/day dates are shown in
  day/month/year order.
- Given the exact business meaning of the two stored dates on the batch record
  (which one is the batch closing date and which one the generation date), then
  that is Unable to determine from source code, because the batch master layout
  is not staged.

**Business Rules Covered:** BR-006 (columns shown), BR-007 (live record count),
BR-008 (name lookup and blank on an unknown user), BR-021 (date presentation) --
Business Rules Wiki section 4

#### User Interface

**Screen:** batch list (subfile, row 9 layout, 12 rows displayed). Columns and
their on-screen positions: option (row 9 column 3, 1 character, the only
typeable column on a list row); batch number (column 5, zero-suppressed);
certificate type (column 14, red); year and month (column 17, zero-suppressed,
white); status (column 24, yellow); a date from the batch record (column 26,
dd/mm/yyyy); number of records (column 37, zero-suppressed, pink); name (column
43, 18 characters, blue); generation date (column 62, dd/mm/yyyy, yellow);
generation time (column 73, hh:mm:ss, red). The caption rows above read "Batch /
CertPrint / Bth Classes / No of / Generation" (row 7) and "Opt # Typ Yr/Mth Sts
Date Recs Name Date Time" (row 8, underlined). Three hidden list columns exist in
the screen definition that the program never fills; their purpose is Unable to
determine from source code.

---

### US-004 | Page Through a Long Batch List

**As a** school administration user,
**I want to** page forward through the batch list twelve batches at a time,
**so that** I can reach batches beyond the first screen without changing my
search.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given more batches match my search than fit on the screen, then the first twelve
  are shown and the roll-up key brings the next twelve.
- Given batches are skipped because of the status filter, then they do not use up
  a position on the page -- a page still holds twelve listed batches.
- Given I have reached the end of the batch file, then the roll-up key stops
  working, so I cannot page into an empty list.
- Given I have paged forward and then mark a batch on an earlier page, then that
  batch is still dispatched when I accept: the accept run covers every batch
  currently held in the list, not just the visible page.
- Given I press Cmd 02 instead, then the list is thrown away and rebuilt from the
  start-from number, so paging always restarts from the beginning of my search.

**Business Rules Covered:** BR-005 (12-row paging and roll-up rules), BR-018
(full-list sweep at accept) -- Business Rules Wiki section 4

#### User Interface

**Screen:** batch selection screen; the list occupies rows 9-20 (twelve rows)
inside a thirteen-slot subfile, with the subfile start position controlled by the
program. 'Roll Keys to Page' is shown in green at row 24 column 63. The roll-up
key is only available while the end of the batch file has not been reached.

---

## Epic E3 -- Choosing what to do with a batch

---

### US-005 | Print the Attendance/Graduation Certificates of a Batch

**As a** school administration user,
**I want to** mark a batch with X and accept,
**so that** the Attendance/Graduation certificates in that batch are produced on
the certificate form.

**Priority:** P0 -- Must Have | **Confidence:** Low for the certificate output
itself (SST709 is not staged), High for the selection and dispatch behaviour

#### Acceptance Criteria

- Given I type X against a batch whose certificate type is A or G and press Cmd 05
  (Accept Print), then the Attendance/Graduation certificate program (SST709) is
  called with that batch number, and is called again for every other batch marked
  X, in list order, inside my own session.
- Given I type X against a batch whose certificate type is F, then
  "Not allow to print for certificate type ='F'." is shown, the mark is removed
  from that row and the run does not start until I correct it.
- Given I type X against a batch that is already Completed, then the
  already-processed rule applies instead (see US-008).
- Given I type anything other than X, F, I or blank in the option column, then
  "Please key in X=Print A/G, F=FSS or I=VIEW Details." is shown and that row's
  option field is shown in reverse image with the cursor placed on it.
- Given the certificate program runs, then what is produced -- the certificate
  layout, the number of pages, the spooled file and whether the batch is marked
  processed afterwards -- is Unable to determine from source code, because SST709
  is not staged.
- Given my selection finishes, then the list is rebuilt from my start point and
  filter, so the printed batch either disappears from an Active-only list or shows
  its new status.

**Business Rules Covered:** BR-009 (valid options), BR-010 (X dispatches SST709),
BR-014 (type enforcement), BR-015 (accept key), BR-017 (rebuild) -- Business
Rules Wiki section 4

#### User Interface

**Screen:** batch list; the option column is the single-character field at row 9
column 3 (repeated on each of the twelve list rows) and the footer legend reads
"Opt : X - Attendance/Graduation Cert". 'Cmd 05 = Accept Print' is shown in red at
row 23 column 59.

---

### US-006 | Print the FSS Certificates of a Batch

**As a** school administration user,
**I want to** mark a batch with F and accept,
**so that** the FSS certificates of that batch are produced.

**Priority:** P0 -- Must Have | **Confidence:** Low for the certificate output
(SST848CL is not staged), High for the selection and dispatch behaviour

#### Acceptance Criteria

- Given I type F against a batch whose certificate type is F and press Cmd 05,
  then the FSS certificate program (SST848CL) is called with that batch number,
  once per marked batch, in list order, and may be mixed with X batches in the
  same accept run.
- Given I type F against a batch whose certificate type is A or G, then "Not allow
  to print for certificate type ='A'/'G'." is shown, the mark is removed from the
  row and the run does not start until I correct it.
- Given the batch is already Completed, then the source does not block the F
  option, so FSS printing can be released again for a processed batch
  (as-coded behaviour; whether that is intended is Unable to determine from source
  code).
- Given the FSS program runs, then its output and any update it performs are
  Unable to determine from source code (SST848CL is not staged).

**Business Rules Covered:** BR-009, BR-011 (F dispatches SST848CL), BR-014 (type
enforcement) -- Business Rules Wiki section 4

#### User Interface

**Screen:** batch list; same option column, footer legend "F - FSS Cert" (row 24
column 21). The screen gives no separate key, printer or form choice for FSS
printing.

---

### US-007 | Look at the Certificates Inside a Batch Before Printing

**As a** school administration user,
**I want to** mark a batch with I to see the certificates it contains,
**so that** I can confirm the batch is the right one before releasing it for
printing.

**Priority:** P1 -- Should Have | **Confidence:** Low (SST549 is not staged)

#### Acceptance Criteria

- Given I type I against a batch and press a key, then the batch detail program
  (SST549) is called with the batch number, the printing year and month and the
  certificate type, and I am shown whatever that program presents (Unable to
  determine from source code -- not staged).
- Given the detail program returns, then the I mark has been cleared from that row
  and written back to the list, so a batch I merely looked at cannot be printed by
  a later accept unless I mark it again.
- Given viewing happens as soon as I press the key -- it does not have to wait for
  Cmd 05 -- and I return to the same batch list, in the same position.
- Given I have typed I on a row and then accept with Cmd 05, then nothing is
  printed for that row (it is no longer marked X or F).

**Business Rules Covered:** BR-009, BR-012 (I dispatches SST549 and clears the
mark) -- Business Rules Wiki section 4

#### User Interface

**Screen:** batch list option column, footer legend "I - View Details" (row 24
column 21). The batch list stays on screen behind whatever the detail program
shows; the detail program's own screens are not staged.

---

## Epic E4 -- Guard rails

---

### US-008 | Be Stopped from Reprinting a Batch That Is Already Done

**As a** school administration user,
**I want to** be refused when I try to print Attendance/Graduation certificates
for a batch that has already been processed,
**so that** certificates are not produced twice for the same students.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark a Completed batch with X, then "Certification Batch already
  processed, SELECT is not allowed!" is shown on the red error line, the mark is
  removed from that row and the run does not start.
- Given the mark has been removed, then I must deliberately mark a different,
  Active batch (or switch the status filter) to make progress -- the message
  cannot be accepted through.
- Given I browse Completed batches on purpose (status filter C), then they are
  listed normally and I can still view their details with I.
- Given a Completed batch may still be printed with F, then that is as-coded and
  is a business risk to confirm (see Known Gaps).
- Given the rule depends on the batch status stored in the batch master, then how
  a batch reaches the Completed status is Unable to determine from source code
  (the print programs are not staged).

**Business Rules Covered:** BR-013 (Completed batches refuse X) -- Business Rules
Wiki section 4

#### User Interface

**Screen:** batch list; the offending row's option field is shown in
reverse image with the cursor placed on it, under the row-error indicator; the batch status column
(row 9 column 24, yellow) is the field the operator reads to see why.

---

## Epic E5 -- Accepting and leaving

---

### US-009 | Accept the Marked Batches and Get a Fresh List

**As a** school administration user,
**I want to** press one key to release all the batches I have marked and then see
an up-to-date list,
**so that** I can work steadily down the certificate queue without leaving the
screen.

**Priority:** P0 -- Must Have | **Confidence:** High for the run and the refresh;
Low for what the run actually prints

#### Acceptance Criteria

- Given at least one batch is marked X or F and every validation passes, then
  pressing Cmd 05 (Accept Print) dispatches the marked batches one after another,
  in list order, within my own session: X rows go to the Attendance/Graduation
  certificate program, F rows to the FSS certificate program.
- Given nothing on the list has been marked X or F, then the run is refused with
  "You've not select any batch for printing !" and the option column is
  shown in reverse image with the cursor on it. (Known limitation: this refusal is guaranteed only until
  the first successful selection in the session -- see Known Gaps.)
- Given the run completes, then the batch list is rebuilt from the same
  start-from batch number and status filter and redisplayed, so the operator sees
  the batches as they now stand and can continue marking; the module does not end
  after one run.
- Given the list is rebuilt, then the counts and names shown are taken again from
  the batch master, the detail file and the school user master.
- Given a print program fails part way through the run, then the staged source
  contains no handling for that case -- what the operator sees is Unable to
  determine from source code.
- Given the module accepted my run, then no batch job was submitted and no
  confirmation message about a queue appeared: everything happened interactively.

**Business Rules Covered:** BR-015 (Cmd 05 is the accept key), BR-016 (refuse an
empty accept), BR-017 (rebuild instead of exit), BR-018 (full-list dispatch
sweep), BR-023 (no batch submission) -- Business Rules Wiki section 4

#### User Interface

**Screen:** batch selection screen; 'Cmd 05 = Accept Print' (red) at row 23
column 59 is the only accept key; the error line (60 characters, red) is at row 21
column 11. There is no progress indication in the staged source while the
batches are being processed.

---

### US-010 | Leave the Screen Without Printing Anything

**As a** school administration user,
**I want to** press Cmd 01 to leave the screen,
**so that** I can back out of a selection I have changed my mind about without
affecting any batch.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 (Return) at any time, then the screen closes and control
  returns to the menu; no certificate program is called and nothing is printed.
- Given marks were already typed on rows before I pressed Cmd 01, then those marks
  are simply discarded: the module never writes to the batch master, the detail
  file or any other business file.
- Given nothing was cleaned up on exit, then that is correct for this module -- it
  creates no working records (the obsolete routine that once cleared a certificate
  work file is commented out and never runs).
- Given the certificate print form override was applied when I opened the module,
  then it belongs to my job step and ends with it; it is not carried into any other
  module.
- Given I pressed a function key that the screen does not define (for example the
  cancel key), then nothing happens (only Cmd 01, the change key, the roll-up key
  and Cmd 05 are defined or handled).

**Business Rules Covered:** BR-019 (no record is written by this module), BR-023
(no batch job), BR-015 (key set) -- Business Rules Wiki section 4

#### User Interface

**Screen:** batch selection screen; 'Cmd 01 = Return' at row 23 column 2. The
screen is defined with only three command keys plus the roll-up key; there is no
cancel key, which is why Cmd 01 is the only way out.

---

## Traceability

| Story | Business Rules | Main source evidence |
|---|---|---|
| US-001 | BR-001, BR-002, BR-020 | SST702CL.CLP lines 13, 20-23, 29-33; SST702.RPG lines 50-58, 60-73; SST702FM.DSPF lines 37-92 |
| US-002 | BR-003, BR-004, BR-017 | SST702.RPG lines 54, 57, 90-96, 101-104, 156, 171-179; SST702FM.DSPF lines 82-92 |
| US-003 | BR-006, BR-007, BR-008, BR-021 | SST702.RPG lines 195-240 (206, 208-224, 226-235); SCHUSR.pf; SST702FM.DSPF lines 11-34, 68-81 |
| US-004 | BR-005, BR-018 | SST702.RPG lines 53, 109-112, 137-139, 184-247; SST702FM.DSPF lines 39-42, 105 |
| US-005 | BR-009, BR-010, BR-014, BR-015 | SST702.RPG lines 126-143, 265-273, 284-291; SST702FM.DSPF lines 102-104, 107 |
| US-006 | BR-009, BR-011, BR-014 | SST702.RPG lines 137-150, 292-301; SST702FM.DSPF lines 110-111 |
| US-007 | BR-009, BR-012 | SST702.RPG lines 303-311 |
| US-008 | BR-013 | SST702.RPG lines 275-282 (and the absence of a status test at 292-301) |
| US-009 | BR-015, BR-016, BR-017, BR-018, BR-023 | SST702.RPG lines 126-160, 313-317; SST702CL.CLP (no SBMJOB) |
| US-010 | BR-015, BR-019, BR-023 | SST702.RPG lines 84, 162-164, 326-336; SST702FM.DSPF lines 41, 100 |

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Action programs not staged | SST549, SST709 and SST848CL are absent from the staged source set, so the certificate layout, the output destination, the record count printed and any status update or authorisation inside them cannot be documented. Stories US-005, US-006 and US-007 can be tested only up to the point of dispatch. | US-005, US-006, US-007, US-009 |
| Batch master / detail layouts not staged | SSTCPH and SSTCPD have no staged DDS; the meaning of the two stored dates, the full status set and the full certificate-type set are Unable to determine from source code. Acceptance criteria for the list columns are therefore stated as "as displayed", not as business definitions. | US-003, US-008 |
| No per-user or per-school restriction | The user number supplied by the entry check is discarded, so any authorised user can list and print every batch. | US-001, US-005, US-006 |
| No print audit trail | This module writes nothing: who printed which batch, and when, is not recorded by the screen program. | US-009, US-010 |
| Empty-accept guard is not reset | The flag behind "You've not select any batch for printing !" is never cleared (the only reset in the source is a no-op), so after the first successful selection an accept with nothing marked no longer warns; it simply prints nothing. As-coded behaviour, reported as-is. | US-009 |
| FSS printing is not protected against processed batches | Only the X option refuses a Completed batch; F does not. | US-006, US-008 |
| Dead message about JMC courses | Message 04 ("These are not JMC courses, please check Certificate Type !") exists but is never raised; the rule it belonged to is Unable to determine from source code. | US-005, US-006 |
| Print form override without a matching output | The controller prepares print file SST702IP with form type 'Cert', but the screen program has no output for it; the override can only serve the unstaged print programs. | US-001, US-009 |
| Silent name lookup failure | An unknown user number on a batch shows as a blank name with no warning. | US-003 |
| Printing blocks the session; no failure handling | Certificates are produced inside the interactive job, batch after batch, with no error handling in the staged source for a print program that fails mid-run. | US-009 |
| Undocumented hidden list columns | Three hidden columns exist in the list definition that the program never fills; purpose Unable to determine from source code. | US-003 |

---

## Considerations for Modernisation

1. **Settle the print interface first.** Agree what a "print batch" service must
   receive (batch number, action type) and return (pages produced, success or
   failure), so the missing SST709/SST848CL/SST549 behaviour is a documented
   contract rather than a guess.
2. **Keep the operator in control but make the queue asynchronous.** The
   dispatch-everything-in-my-session design should become a submitted run (one job
   per accepted batch or per accept) with a status the operator can watch, matching
   the pattern used by the report modules of the same menu.
3. **Use the user number the module already receives.** Add an ownership or
   school filter to the batch search, or record explicitly that all authorised
   users may print all batches.
4. **Record every accept.** Add an audit entry (user, batch, action, timestamp,
   result) -- today there is none.
5. **Fix the two one-way guard rails**: recompute "nothing selected" from the
   current list instead of a session flag, and decide whether the FSS option needs
   the same already-processed protection as the Attendance/Graduation option.
6. **Make the detail view a first-class feature.** It currently reuses the option
   column and silently clears itself; a modern screen would offer view and print
   as separate, non-destructive actions.
7. **Clean up before re-platforming**: dead message 04, the commented SST708CL
   call, the commented work-file clear routine (and the WRKCER file it names), the
   unused system-date conversion, the unused date sub-fields and flags, the three
   hidden list columns, and the eight empty message slots.

---

*Document standard: Business View v2 | Source session: December 2026*
*Screen references confirmed from local read of 01_SOURCE_FILE\SST702CL_Select_Batches_for_CertPrinting\SST702FM.DSPF*
