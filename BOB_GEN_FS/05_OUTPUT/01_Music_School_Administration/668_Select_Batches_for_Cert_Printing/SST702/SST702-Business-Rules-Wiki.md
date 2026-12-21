# Select Batches for Cert.Printing

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Select Batches for Cert.Printing module
(menu S668: controller program SST702CL, interactive program SST702, screen
file SST702FM) in plain business language. It is one of four module documents;
the companion documents are the User Stories, the ERD, and the Complete
Functional Specification (which embeds this wiki in full).

The module is the selection desk for student certificate printing. The user
opens a list of certificate batches (already built elsewhere in the system),
narrows it by starting batch number and by batch status, marks an action
against individual batches -- print the Attendance/Graduation certificate,
print the FSS certificate, or view the batch details -- and accepts. The
program then drives the certificate printing for every marked batch, one batch
after another, inside the user's own interactive session, and returns to the
list so the operator can continue.

Source basis: staged members SST702.RPG (348 lines), SST702CL.CLP (35 lines)
and SST702FM.DSPF (112 lines) in
01_SOURCE_FILE\SST702CL_Select_Batches_for_CertPrinting. No live system access
was used; wherever the staged source cannot prove a behaviour, the statement
reads exactly "Unable to determine from source code."

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation
13. Modification History

## 1. System Overview

The Select Batches for Cert.Printing menu lets an authorised school user work
through the queue of certificate batches that are ready to be printed. A batch
is a group of student certificates prepared under one batch number for one
school user, for one certificate type and one printing year and month. The
screen lists the batches, shows how many certificate records each batch
contains and who the batch belongs to, and lets the operator say what should
happen to each batch.

| Program | Type | Purpose |
|---|---|---|
| SST702CL | CL controller | School-user access check (SGM580, user group 'SCH', minimum level 1, program name 'SST702'); prepares the certificate print form for the job step (override of print file SST702IP: AFPDS, 66 lines x 132 columns, 6 lines per inch, zero front margin, overflow 66, form type 'Cert'); runs the screen program; ends |
| SST702 | Interactive RPG | The batch-selection screen: search the certificate batch header file by starting batch number and status, page the list, count the certificate records in each batch, look up the batch user's name, validate and act on the per-row action (print Attendance/Graduation, print FSS, view details) |
| SST702FM | Display file | Three screen portions: the batch list (subfile), the search page (title, start-from batch number, batch status, column captions) and the message/command footer |
| SST709 | Certificate print program (Attendance/Graduation) | Called once per batch marked X, with the batch number. Source not staged: content, spooled output and any status update are Unable to determine from source code |
| SST848CL | Certificate print controller (FSS) | Called once per batch marked F, with the batch number. Source not staged: Unable to determine from source code |
| SST549 | Batch detail viewer | Called when a batch is marked I, with the batch number, the print year/month and the certificate type. Source not staged: Unable to determine from source code |

The module itself **does not update, add or delete any business record**: the
batch master is read only. All state change (for example marking a batch as
processed) would have to be done by the called print programs, which are not
staged. No batch job is submitted by this module either: the certificates are
printed synchronously inside the interactive job, one batch at a time.

## 2. How to Access This Module

This module is offered as the menu option "Select Batches for Cert.Printing"
(S No 668) in the Music School Administration menu. Entry is protected by the
standard school-user access check (user group 'SCH', minimum access level 1,
program name 'SST702'); a user who fails the check is shown the shared
authorisation screen by the check program itself and the module never opens.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 668) | (option number not confirmed from source) | SST702CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SST702-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Certificate Batch Selection Screen | P0 | BR-001, BR-002, BR-020 |
| US-002 | Start the Batch List Where I Want and Filter by Status | P0 | BR-003, BR-004 |
| US-003 | Read Enough About Each Batch to Decide What to Print | P0 | BR-005, BR-006, BR-007, BR-008, BR-021 |
| US-004 | Page Through a Long Batch List | P1 | BR-005 |
| US-005 | Print the Attendance/Graduation Certificates of a Batch | P0 | BR-009, BR-010, BR-014, BR-015 |
| US-006 | Print the FSS Certificates of a Batch | P0 | BR-009, BR-011, BR-014 |
| US-007 | Look at the Certificates Inside a Batch Before Printing | P1 | BR-009, BR-012 |
| US-008 | Be Stopped from Reprinting a Batch That Is Already Done | P0 | BR-013 |
| US-009 | Accept the Marked Batches and Get a Fresh List | P0 | BR-015, BR-016, BR-017, BR-018 |
| US-010 | Leave the Screen Without Printing Anything | P0 | BR-019, BR-023 |

## 4. Business Rules

### BR-001: Entry is allowed only to an authorised school user

The controller takes the signed-in AS/400 user ID and runs the standard school
user authority check with user group 'SCH', minimum access level 1 and program
name 'SST702'. That check confirms the user exists in the user master and in
the school user master, that a user access level has been set, and -- when the
program 'SST702' has a program access level registered -- that the user's level
is at least that level. Only when the check returns 'OK' does the batch screen
run; on any other result the controller ends.

Source: SST702CL.CLP lines 13, 20-23 -- &PRGNM = 'SST702', RTVUSRPRF
RTNUSRPRF(&ASUSR), CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL
&PRGNM &CANCOD &STRNUM &SPELVL) with &MINLVL = 1, and IF &CANCOD *NE 'OK' THEN
GOTO CMDLBL(END); gate detail from SGM580.rpg lines 62-130 (user master, school
user master, user level, program level) and lines 136-138 (failure text shown
on the shared check screen, cancel code 'NO').

### BR-002: The certificate print form is prepared before the screen opens

Once the user is authorised, the controller overrides the print file SST702IP
for the job step: device type AFPDS, page size 66 lines by 132 columns, 6 lines
per inch, front margin 0, overflow at 66 lines, form type 'Cert'. The form type
'Cert' is the certificate stationery queue attribute, so any certificate output
produced during this run is laid out on the certificate form. The staged
selection program contains no output specification for SST702IP, so the override
can only be there for the certificate print programs that the screen calls
(which are not staged).

Source: SST702CL.CLP lines 29-31 -- OVRPRTF FILE(SST702IP) DEVTYPE(*AFPDS)
PAGESIZE(66 132) LPI(6) FRONTMGN(0 0) OVRFLW(66) FORMTYPE('Cert'), placed after
the authorisation gate and before CALL PGM(SST702). SST702.RPG lines 28-33
list no printer file. Which program prints through SST702IP: Unable to
determine from source code.

### BR-003: The list starts at the batch number the user supplies

The batch list is a search of the certificate batch master in batch-number
sequence, beginning at the batch number the user keys in the "Start From" field
on the search page. Leaving that field blank (which reads as zero) starts the
list at the very first batch. After a run has been printed, the same start
point is used again to rebuild the list.

Source: SST702.RPG line 54 (start-from initialised to zero), lines 171-179
(start-from SETLL against the batch header file, counters reset, subfile cleared
and reloaded), screen field at SST702FM.DSPF lines 82-86 ("Batch Number.:"
label at row 4, input field at row 4 column 19, zero-suppressed); lines 160-161
and 156 (list rebuilt from the same start point after accept).

### BR-004: The status filter decides which batches are listed

The "Batch Status" field selects the batches that appear: 'A' lists Active
batches, 'C' lists Completed batches, and a blank lists every batch regardless
of status. The field is pre-set to 'A' when the screen opens, so the operator
sees the outstanding work first. Any other entry is rejected with "Please key
in A=Active, C=Completed, Blanks=All Record !" and the field is shown in reverse
image with the cursor placed on it, so it is the first thing the operator sees.

Source: SST702.RPG line 57 (status default 'A'), lines 90-96 (reject unless the
status is 'A', 'C' or blank: message 02 to the error line, error indicator 22 on the status field,
screen re-displayed), lines 199-204 (a blank status accepts every batch;
otherwise the batch status must match the filter or the batch is skipped);
SST702FM.DSPF lines 76, 86-92 ("Batch Status.:" caption, 1-character input at
row 5 column 19, hint "( A=Active, C=Completed, Blank=All )", reverse-image and
cursor-position attributes under indicator 22).

### BR-005: The list is paged twelve batches at a time

The batch list holds twelve batches on the screen at once. The roll-up key (F3)
brings the next twelve batches from the point in the batch master where the
previous page stopped; each page of twelve is fetched, counted and named before
the screen is shown again. Once the end of the batch master has been reached the
roll-up key is switched off, so the operator cannot page past the last batch.

Source: SST702.RPG line 53 (page size 12), lines 184-247 (page-fill routine:
twelve iterations, one per displayed batch; batches excluded by the status
filter are skipped without using up a page position, lines 197-204; end-of-file
indicator 55 set by the read at line 195), lines 109-112 (roll-up key handler
loads the next page), line 242 (page-fill block closed when the end of the file
is reached); SST702FM.DSPF lines 39-40 (13 subfile slots, 12 displayed), line
42 (roll-up on key 03, suppressed while the end-of-file indicator is on), line
105 ("Roll Keys to Page").

### BR-006: Each listed batch shows the facts the operator needs to decide

For every batch on the list the screen shows the batch number, the certificate
type, the printing year and month, the batch status, the batch date taken from
the batch master, the number of certificate records the batch contains, the name
held against the batch's user number, the generation date and the generation
time. The certificate type is shown in red, the status in yellow, the record
count in pink and the user name in blue, so the decision fields stand out.

Source: SST702.RPG lines 195-240 (each batch header record read is written to
the list with the header values, the counted record number, the looked-up name
and the two converted dates); SST702FM.DSPF lines 11-34 (list columns and their
colours: batch number line 22, certificate type line 23, year and month line 24,
status line 26, record count line 27, name line 29, generation date line 17,
time line 30), lines 68-81 (the two caption rows "Batch / CertPrint / Bth
Classes / No of / Generation" and "Opt # Typ Yr/Mth Sts Date Recs Name Date
Time").

### BR-007: The record count shown for a batch is counted live from the certificate detail file

The "No of Recs" figure is not read from the batch header: when a batch is
placed on the list the program counts, at that moment, how many certificate
detail records exist for that batch number. A batch with no detail records is
still listed, with a blank count.

Source: SST702.RPG lines 206 (batch number keyed from the header record),
226-235 (locate and sequential read of the certificate detail file for that
batch number, adding one per record), 226 (count zeroed first), 239-240 (the
row, including the count, is written to the list).

### BR-008: The name column comes from the school user master, and an unknown user shows as blank

Each batch header carries a user number; the program looks that number up in the
school user master and shows the user name against the batch. If the number is
not found the name is left blank and the batch is still listed -- the operator
gets no error and no indication that the user number is unknown. A name longer
than the 18-character name column is cut to fit the column.

Source: SST702.RPG lines 222-224 (chained lookup of the school user master by
the header's user number, with indicator 97; name copied when found, blanked
when not found); 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf (file text 'School User
Master', key SCHNUM "User Number", SCHNAM "User Name" 30 characters);
SST702FM.DSPF line 29 (name column 18 characters at row 9 column 43). Whether
the stored user is the batch creator or the assigned operator is Unable to
determine from source code.

### BR-009: Only four things can be said about a listed batch

The per-row option accepts 'X' (print the Attendance/Graduation certificates of
this batch), 'F' (print the FSS certificates of this batch), 'I' (view the
certificates inside this batch) or blank (leave this batch alone). Anything
else is rejected with "Please key in X=Print A/G, F=FSS or I=VIEW Details." and
that row's option field is shown in reverse image with the cursor placed on it. Only rows the operator
actually changed are examined -- untouched rows are never tested.

Source: SST702.RPG lines 257-258 and 319 (read-changed scan of the list),
lines 265-273 (option must be 'I', 'X', 'F' or blank; otherwise message 01 to
the error line, error indicator 21 on the row's option field, row re-updated, screen re-displayed);
SST702FM.DSPF lines 14-16 (option column, reverse image plus cursor
position under indicator 21), lines 102-104 and 110-111 (footer legend "Opt : X -
Attendance/Graduation Cert", "F - FSS Cert, I - View Details").

### BR-010: Marking a batch X sends it to the Attendance/Graduation certificate print program

A row marked X is printed by calling program SST709 with the batch number, once
per marked batch, in list order. The staged source of SST709 is not available,
so what it produces (spooled certificate output, pages, and whether it marks the
batch as processed) is Unable to determine from source code. An earlier call to
SST708CL for the same purpose is present in the source but commented out -- the
2009 change replaced it with SST709.

Source: SST702.RPG lines 137-143 (loop over every row already loaded onto the
list; row fetched by number; when the option is X the program calls SST709 with
the batch number), lines 144-145 (commented-out call to SST708CL with the same
parameter, column 7 '*').

### BR-011: Marking a batch F sends it to the FSS certificate print controller

A row marked F is printed by calling program SST848CL with the batch number,
once per marked batch, in list order, alongside any X batches in the same
accept run. SST848CL is not staged: Unable to determine from source code.

Source: SST702.RPG lines 147-150 (when the option is F the program calls
SST848CL with the batch number), line 137 (same loop covers both option types).

### BR-012: Marking a batch I shows the batch details and clears the mark

A row marked I is passed to program SST549 with the batch number, the printing
year and month, and the certificate type, so the operator can see the
certificates inside the batch before deciding to print. The option mark is then
cleared from the row and written back to the list, so a row used for viewing
cannot be printed by accident on a later accept. The detail viewer is not
staged: Unable to determine from source code. Note that viewing happens as soon
as the key is pressed -- it does not have to wait for the accept key.

Source: SST702.RPG lines 303-311 (when the option is I: call SST549 with the
batch number, the year/month and the certificate type; option cleared; row
updated; screen re-displayed), line 122 (this validation routine runs on every
key press, before the accept key is tested at line 126).

### BR-013: A completed batch cannot be selected for Attendance/Graduation printing

Selecting X against a batch whose status is Completed is refused with
"Certification Batch already processed, SELECT is not allowed!"; the mark is
removed from that row and the screen is re-displayed, so the operator sees the
message against a cleared row. The same status test is **not** applied to the F
(FSS) option -- an FSS certificate can still be requested against a completed
batch (as-coded behaviour, reported as-is).

Source: SST702.RPG lines 275-282 (option X and status C: message 03, error
indicator 21, option blanked, row updated, screen re-displayed); no equivalent
status test exists for option F (lines 292-301 test the certificate type only).

### BR-014: The action must match the kind of certificate in the batch

X (Attendance/Graduation print) is refused against a batch whose certificate
type is 'F': "Not allow to print for certificate type ='F'." F (FSS print) is
refused against a batch whose certificate type is 'A' or 'G': "Not allow to
print for certificate type ='A'/'G'." In both cases the mark is removed from the
row, the row is updated and the screen is re-displayed. These two rules are the
2009 change (marked in the source) and they are what makes the X/F split on the
screen enforceable.

Source: SST702.RPG lines 284-291 (X with type F: message 06, error indicator 21,
option blanked, row updated, screen re-displayed) and lines 292-301 (F with type
A or G: message 07, same handling); the type letters A/G/F are given by the
screen legend (SST702FM.DSPF lines 102-104, 110-111: X is the
Attendance/Graduation certificate, F is the FSS certificate).

### BR-015: The keys are Cmd 01 to return, Cmd 02 to re-search, the roll-up key to page, and Cmd 05 to accept the print run

The screen footer states "Cmd 01 = Return" and "Cmd 05 = Accept Print". Cmd 01
closes the module. Cmd 02 (the change key) throws the list away and re-searches
the batch master using the start-from batch number and status filter currently
on the screen. The roll-up key pages forward. Cmd 05 is the only key that
releases the certificate printing for the marked batches. Cmd 05 also first runs
the same option validation that any key press runs, so an accept can never
dispatch a row that the validation would reject.

Source: SST702.RPG line 84 (Cmd 01 ends the program), lines 101-104 (change key
re-runs the search), lines 109-112 (roll-up loads the next page), line 122 (the
option check runs on every key), lines 126-158 (Cmd 05 block: refuse when
nothing is marked, otherwise dispatch and rebuild the list); SST702FM.DSPF lines
41, 43, 44 (Cmd 01, change key 02, Cmd 05 enabled) and lines 100, 107 (footer
texts "Cmd 01 = Return", "Cmd 05 = Accept Print").

### BR-016: Accepting with nothing marked for printing is refused

When Cmd 05 is pressed and no batch on the list has been marked X or F, the run
is refused with "You've not select any batch for printing !" and the option
column is shown in reverse image with the cursor placed on it. A limitation in the way the flag is maintained
means this message is only guaranteed while nothing at all has been accepted in
the session yet (see Known Gaps).

Source: SST702.RPG line 56 (flag initialised blank), lines 313-317 (flag set to
Y as soon as a row is validated with option X or F), lines 131-135 (accept with
the flag still blank: message 05, error indicator 21, screen re-displayed), lines
253-255 (the only reset of the flag is a test that assigns blank to the flag
only when it is already blank, i.e. no reset), line 156 (list rebuilt after
printing without resetting the flag).

### BR-017: After a print run the list is rebuilt, not closed

Once the marked batches have been dispatched, the program re-searches the batch
master with the same start-from batch number and status filter and re-displays
the list, so the operator can keep working through the queue without leaving the
screen. This replaced the original behaviour, which ended the program after one
print run (the old exit is still present in the source as a commented line). The
rebuild is what refreshes the status, the count and the dates of the batches
that were just printed.

Source: SST702.RPG lines 153-156 (end of the dispatch loop; the commented
"GOTO END" with column 7 '*' and the active "GOTO RLOAD" carrying the same 2009
change mark), lines 75-76 and 169-179 (rebuild the list from the start-from
batch number).

### BR-018: Validation looks only at changed rows; printing looks at every loaded row

When a key is pressed, only the rows the operator has altered are examined
against the option rules. Once Cmd 05 releases the run, the dispatch scan walks
every row currently held in the list -- including rows on earlier pages that were
paged past -- and prints each row whose option is X or F. The two mechanisms are
therefore deliberately different: the first is a change check, the second a full
sweep.

Source: SST702.RPG lines 257-258 and 319 (read-changed loop over the list),
lines 137-139 (full sweep: every loaded row fetched by its position in the list,
counter runs to the number of rows loaded) and lines 141, 147 (dispatch on X or
F).

### BR-019: The module changes no business record itself

The selection program reads the certificate batch master, the certificate
detail file, the school user master and the menu control record; it writes only
to its own screen. It never adds, updates or deletes a business record, and the
obsolete routine that once cleared a certificate work file (a file named WRKCER
in the commented code) is switched off. Whatever marks a batch as processed is
therefore done inside the print programs, which are not staged.

Source: SST702.RPG lines 28-33 (all four data files are input-only; the only
output operations are writes/updates to the display file at lines 79, 176, 240,
271, 280, 288, 297, 309 and the subfile control writes at 82, 178), lines
326-336 (the entire "clear work file" routine, which read and deleted records
from WRKCER, is commented out with column 7 '*'), lines 142, 148, 304 (the only
state-changing actions are calls to the three unstaged programs).

### BR-020: The identity and captions of the screen are supplied by shared system data

The screen shows the program reference 'SST702', the centred system name and the
screen name taken from the shared menu control record, and the current date and
time. The batch list itself is not filtered by who is running the program: the
internal user number supplied by the access check is received by the screen
program and then never used, so every user who passes the entry check sees every
batch in the file that matches the start-from number and the status filter.

Source: SST702.RPG lines 50-51 (the user number arrives as the single incoming
parameter and is never referenced again -- its only occurrence in the program is
the parameter definition), lines 60-62 (menu control record fetched at start),
lines 65-73 (system date), SST702FM.DSPF lines 52-56 (program reference and the
menu control system-name field at row 1), lines 98 and 57-66 (screen name from
menu control at row 22; date and time), lines 73-75 (the date field on the
screen).

### BR-021: Dates on the screen are day/month/year even though the batch master keeps them year/month/day

The batch date and the generation date stored in the batch master in
year/month/day order are converted to day/month/year for display, with the
familiar day/month/year edit words. The same shared date converter is used for
both columns, and the shared converter's own failure value (all nines) would be
displayed as-is if a stored date were unusable.

Source: SST702.RPG lines 208-221 (two date conversions from year/month/day to
day/month/year for the two date columns), lines 68-73 (a further conversion of
the system date whose result the program never uses), 01_SOURCE_FILE\
_SUBPROGRAMS\DAT507.rpg lines 13-38 (documented interface of the shared
converter and its failure value).

### BR-022: The certificate form is a print-time attribute, not a screen choice

Nothing on the screen lets the user choose a form, a page size or a printer: the
certificate form (form type 'Cert') and the 66 x 132 AFP layout are fixed by the
controller before the screen opens and stay in force for the whole job step. Any
printer actually used is whatever the overridden print file resolves to at run
time.

Source: SST702CL.CLP lines 29-31 (the single OVRPRTF, before CALL PGM(SST702),
with no DLTOVR and no printer/device selection); SST702.RPG contains no printer,
device or form handling; the effective device and queue for SST702IP: Unable to
determine from source code.

### BR-023: The printing happens in the user's session -- no batch job is submitted

This module does not queue anything for later: on Cmd 05 the certificate programs
are called directly, one batch after another, while the operator waits. There is
no job-queue lookup, no submit and no "job queued" confirmation message, unlike
the report-request modules elsewhere in the same menu family.

Source: SST702CL.CLP in full (no SBMJOB, no MENU16, no MSGJOBQ -- the controller
is 35 lines: authorisation, one OVRPRTF, one CALL); SST702.RPG lines 137-153
(per-batch CALL statements inside the accept loop).

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Select Batches for Cert.Printing" from the Music School
   Administration menu; the controller SST702CL starts.
2. The controller checks the user (SGM580, group 'SCH', minimum level 1, program
   'SST702'). On any result other than OK the shared authorisation screen shows
   the reason and the controller ends -- the batch screen never opens.
3. The controller prepares the certificate print form for the job step (print
   file SST702IP, form type 'Cert', 66 x 132, 6 lines per inch) and runs the
   screen program, passing the internal user number.
4. The screen program fetches the shared system captions, the current date, then
   searches the certificate batch master from the start-from batch number (blank
   = the first batch), keeping only batches that match the status filter
   ('A' active by default, 'C' completed, blank = all). For each of the first
   twelve batches it counts the certificate records in the detail file and looks
   up the batch user's name, then displays the list.
5. The operator may change the start-from batch number or the status filter and
   press Cmd 02 to re-search, or use the roll-up key for the next twelve
   batches. A status that is not A, C or blank is rejected with a message and the
   cursor is placed back on that field.
6. The operator types an option against individual batches: X to print the
   Attendance/Graduation certificates, F to print the FSS certificates, I to view
   the certificates inside the batch.
7. Any key press re-displays the screen and validates the changed rows: bad
   option letters, X on a completed batch, X on an FSS-type batch and F on an
   Attendance/Graduation-type batch are each refused with their own message and
   the offending row is cleared or highlighted. Marking I opens the batch details
   immediately and then clears the mark.
8. Cmd 05 (Accept Print) releases the run. If nothing has been marked X or F the
   run is refused with "You've not select any batch for printing !".
9. Otherwise every row currently held in the list is examined in turn: each X row
   calls the Attendance/Graduation certificate program (SST709) with the batch
   number and each F row calls the FSS certificate controller (SST848CL) with the
   batch number -- all inside the operator's own session.
10. The list is then rebuilt from the same start point and filter and the screen
    is redisplayed, so the operator can continue with the next batches.
11. Cmd 01 (Return) leaves the screen. Nothing is written back by this module, so
    returning changes nothing; the print form override ends with the job step.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Select Batches for Cert.Printing"] --> B["Controller SST702CL starts"]
    B --> C["Access check SGM580: group SCH, minimum level 1, program SST702"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["Shared authorisation screen shows the reason; module ends"]
    D -- "yes" --> F["Certificate print form prepared for the job step: print file SST702IP, form type Cert"]
    F --> G["Screen program starts: captions, date, status default Active, start from batch 0"]
    G --> H["Search batch master from the start-from number, keep batches matching the status filter"]
    H --> I["For each batch: count certificate records, look up the batch user name"]
    I --> J["Display up to 12 batches"]
    J --> K{"Key pressed"}
    K -- "Cmd 01 Return" --> Z["Leave the screen; nothing written by this module"]
    K -- "Cmd 02 Change" --> H
    K -- "Roll-up key" --> I
    K -- "Enter or Cmd 05" --> L{"Status filter is A, C or blank"}
    L -- "no" --> M["Message 02; status field highlighted"]
    M --> J
    L -- "yes" --> N{"Changed rows have a valid option and a legal combination"}
    N -- "no" --> O["Message 01, 03, 06 or 07; row cleared or highlighted"]
    O --> J
    N -- "view details marked" --> P["Details program SST549 called; mark cleared from the row"]
    P --> J
    N -- "yes" --> Q{"Cmd 05 Accept Print pressed"}
    Q -- "no" --> J
    Q -- "yes" --> R{"Any batch marked X or F"}
    R -- "no" --> S["Message 05: nothing selected for printing"]
    S --> J
    R -- "yes" --> T["Walk every loaded row"]
    T --> U["Row marked X: call SST709 with the batch number"]
    T --> V["Row marked F: call SST848CL with the batch number"]
    U --> W["Rebuild the batch list from the same start point"]
    V --> W
    W --> J
```

## 6. Validation Rules

All screen validations run inside the selection program. A failure writes the
message to the red error line at row 21, shows the offending field in reverse
image with the cursor on it (or clears the option mark), and re-displays the screen. Nothing is
dispatched until Cmd 05 passes every check.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Batch status must be Active, Completed or blank | Status filter on the search page | "Please key in A=Active, C=Completed, Blanks=All Record !"; the status field is shown in reverse image with the cursor on it; the search is not re-run |
| V2 | Row option must be X, F, I or blank | Option column of any changed row | "Please key in X=Print A/G, F=FSS or I=VIEW Details."; the row's option field is shown in reverse image with the cursor on it; the mark is left for the operator to correct |
| V3 | A completed batch cannot be marked X | Option X with batch status Completed | "Certification Batch already processed, SELECT is not allowed!"; the mark is removed from the row |
| V4 | X is not allowed for certificate type F | Option X with certificate type F | "Not allow to print for certificate type ='F'."; the mark is removed from the row |
| V5 | F is not allowed for certificate type A or G | Option F with certificate type A or G | "Not allow to print for certificate type ='A'/'G'."; the mark is removed from the row |
| V6 | Something must be marked before accepting a print run | Cmd 05 with no X or F on the list | "You've not select any batch for printing !"; the option column is shown in reverse image with the cursor on it (see BR-016 limitation) |
| V7 | Start-from batch number | numeric field, zero-suppressed | No in-program test exists: a number beyond the last batch simply yields an empty list (as-coded) |
| V8 | Batch must exist in the certificate batch master | start-from position and status filter | No message: an empty list is shown and the option rules are skipped |

Notes:
- Only rows the operator changed are tested by V2 to V5 (BR-018).
- V1 is re-tested on every key press, including Cmd 05, so a stale status value
  blocks an accept.
- The validation stops at the first failing row; the operator corrects it and
  presses the key again.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| Certificate batch (SSTCPH) | One record per certificate batch: batch number, certificate type, printing year and month, status, dates, user number | read only, in batch-number sequence from the start-from number; filtered by status |
| Certificate batch detail (SSTCPD) | The individual student certificate records inside each batch | read only, counted per batch to fill the "No of Recs" column |
| School user (SCHUSR, "School User Master") | The school user master: user number and user name | read only, one lookup per listed batch, to fill the Name column |
| Menu control (MENUCTL) | Shared system caption record: centred system name and screen name | read once at start; fills the two caption lines on the screen |
| Selection list page (record format SCRN2 of display file SST702FM) | The on-screen working list of batches with the operator's option marks | transient: built, re-read by position on accept, and rebuilt after the run; nothing survives the session |
| Print request (no physical file -- a call parameter) | The batch number handed to SST709 or SST848CL for each marked batch | created per marked row at accept time; nothing is written to disk by this module |
| Certificate print form (print file SST702IP) | The certificate output form prepared by the controller before the screen opens | overridden for the job step; no output specification exists in the staged program |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST702CL | School-user authority check (group 'SCH', minimum level 1, program 'SST702') | Available (staged, _SUBPROGRAMS) |
| SST702 | SST702CL | The batch-selection screen program (this module) | Available (SCSRC) -- staged with this module |
| DATE10 | SST702 | System date with century for the screen header | Available (CTLSRC; staged with real content) |
| DAT507 | SST702 (three calls) | Date format conversion (batch dates to day/month/year; system date conversion that the program never uses) | Available (CTLSRC; staged with real content) |
| SST549 | SST702 (per row marked I) | View the certificates inside a batch; parameters are the batch number, the printing year/month and the certificate type | Not found |
| SST709 | SST702 (per row marked X) | Print the Attendance/Graduation certificates of one batch (batch number parameter) | Not found |
| SST848CL | SST702 (per row marked F) | Print the FSS certificates of one batch (batch number parameter) | Not found |
| SST708CL | (call present in the source but commented out) | Earlier Attendance/Graduation print call, replaced by SST709 in the 2009 change | Not found (inactive in any case) |

### Database and Printer Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SSTCPH | SST702 | Certificate batch master, read in batch-number order | Not found (no file definition staged; layout inferred from use only) |
| SSTCPD | SST702 | Certificate batch detail, counted per batch | Not found (no file definition staged) |
| SCHUSR | SST702 | School user master, name lookup | Available (_SUBPROGRAMS -- SCHUSR.pf staged: "School User Master", key SCHNUM) |
| MENUCTL | SST702 | Caption record read once at start | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| SST702FM | SST702 | The display file: batch list, search page, message footer | Available (SCSRC) -- staged with this module |
| SST702IP | SST702CL (OVRPRTF only) | Certificate print form, 66 x 132 AFPDS, form type 'Cert' | Not found (no printer-file definition staged; no output specification in the staged RPG) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program name 'SST702' (SGM580) | The check also requires the user to exist in the user master and school user master and to have a user access level; where a program access level is registered for 'SST702' the user's level must reach it |
| See the batches | No further check | The internal user number reaches the screen program and is never used; there is no per-user, per-school or per-type filtering of the batch list in the staged source |
| Print a batch | No in-program authorisation beyond the entry check | Any user who can open the screen can dispatch printing for any listed batch; the print programs themselves are not staged, so any check inside them is Unable to determine from source code |
| Output control | Fixed by the controller | Form type 'Cert', 66 x 132, 6 lines per inch, zero front margin; no user choice of printer or form on the screen |

Risk note: this module triggers certificate production, i.e. documents that are
handed to students, but carries no approval step, no second-user control and no
record of who printed what -- the only trail would be inside the unstaged print
programs and the job log. Flagged in Known Gaps.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
brackets). The table has room for 15 messages; 7 are defined.

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | Please key in X=Print A/G, F=FSS or I=VIEW Details. | A changed row carries an option letter other than X, F, I or blank |
| 02 | Please key in A=Active, C=Completed, Blanks=All Record ! | The status filter holds something other than A, C or blank |
| 03 | Certification Batch already processed, SELECT is not allowed! | X marked against a batch whose status is Completed |
| 04 | These are not JMC courses, please check Certificate Type ! | Defined in the message table but never raised by the program (dead message) |
| 05 | You've not select any batch for printing ! | Cmd 05 accepted while no batch had been marked X or F (see BR-016) |
| 06 | Not allow to print for certificate type ='F'. | X marked against a batch of certificate type F |
| 07 | Not allow to print for certificate type ='A'/'G'. | F marked against a batch of certificate type A or G |

Note on the three messages that end with an exclamation mark (02, 03 and 04): in
the source table the final '!' sits in column 61, one column beyond the declared
60-character entry length (E-spec line 36: ERR, 15 entries of 60 characters), with
the entry number in column 62. The exclamation mark is shown here because it is
clearly the author's intended text; whether the compiler keeps or truncates
column 61 is Unable to determine from source code.

Other on-screen texts that carry information but are not messages: the red error
line is at row 21 (60 characters); the shared authorisation failure text is shown
by SGM580 on its own screen before this module opens.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| The three action programs are not staged | SST549 (view), SST709 (Attendance/Graduation print) and SST848CL (FSS print) are absent from staging. The certificate layout, the spooled output, the printer/form actually used, whether the batch is marked as processed afterwards, and any check they perform are all Unable to determine from source code. This is the single biggest documentation gap in the module. | BR-010, BR-011, BR-012, BR-019; US-005, US-006, US-007 |
| Batch master and detail file definitions not staged | SSTCPH and SSTCPD have no staged DDS. Field names used here come only from this program's usage; the full layout, the meaning of the batch date fields (which of the two stored dates is the closing date and which is the generation date), the full status set and the full certificate-type set are Unable to determine from source code. | BR-006, BR-007, BR-021 |
| No user-level scoping of the batch list | The user number from the access check is received and never used, so every authorised user can see and print every batch in the file. There is no per-school or per-user restriction in this module. | BR-020; US-001, US-005 |
| No print audit trail in this module | Nothing records which user dispatched which batch at what time; the module writes no record. Any trail depends on the unstaged print programs. | BR-019, BR-023; US-005, US-009 |
| The "nothing selected" guard is one-way | The flag that refuses an empty accept is never reset (the only reset in the source assigns blank to a flag that is already blank). Once anything has been accepted in a session, pressing Cmd 05 with nothing marked no longer shows the refusal message; the run just finds no marked row and rebuilds the list. As-coded behaviour, reported as-is. | BR-016; US-009 |
| Completed batches are only half protected | X is refused against a Completed batch but F is not, so FSS printing can be re-run against a batch already marked as processed. | BR-013; US-008 |
| Dead message 04 ("These are not JMC courses...") | The message is in the table but no code raises it, so an earlier business rule about JMC courses has been removed (or never wired in). What that rule was is Unable to determine from source code. | BR-009; US-005, US-006 |
| Print form override has no matching output in this program | The controller overrides print file SST702IP but the staged program has no printer file. The override exists for the benefit of the called print programs; if they print through another file the override is dead weight. Unable to determine from source code. | BR-002, BR-022 |
| Unknown user number on a batch shows as a blank name | The name lookup failure is silent, so a batch can be listed with no name and the operator has no signal that the batch carries an invalid user number. | BR-008; US-003 |
| Long printing runs block the session | All certificate programs run inside the interactive job, one batch at a time; a long selection keeps the operator waiting and any failure in a print program surfaces in the middle of the loop (no error handling exists in the staged source for that case). | BR-023; US-009 |
| Name column truncation | The user name is 30 characters in the master but 18 on the screen, so names are cut for display. | BR-008; US-003 |

## 12. Considerations for Modernisation

1. **Recover or replace SST549, SST709 and SST848CL first.** Without them the
   module's business value -- the certificates themselves -- cannot be specified
   or tested. Document the expected interface explicitly: batch number for the
   two print programs; batch number, printing year/month and certificate type for
   the detail viewer.
2. **Publish the batch master and detail layouts.** Reconstruct SSTCPH/SSTCPD
   DDS (or their modern equivalents) and settle the meaning of the two stored
   dates, the status values and the certificate-type values ('A', 'G', 'F' are
   provable; anything else is not).
3. **Decide the ownership model.** If certificate batches should be visible only
   to the school/user who owns them, implement the filter using the user number
   that the module already receives and discards.
4. **Add a print audit record.** Log user, batch, action and timestamp at accept
   time; today there is no record at all in this module.
5. **Make the "nothing selected" guard stateless.** Derive it by scanning the
   current list for X/F marks instead of using a session flag that is never
   reset.
6. **Extend the Completed-batch protection to the FSS option** (or document why
   FSS reprinting of a processed batch is legitimate), and remove or reinstate
   message 04.
7. **Move printing out of the interactive session** (a submitted job per run or
   per batch) so a long queue does not tie up a user, mirroring the pattern used
   by the listing modules of the same menu family.
8. **Retire the dead code**: the commented-out SST708CL call, the commented
   "clear work file" routine that names WRKCER, the commented exit after the
   print run, the unused date conversion of the system date, the unused
   year/month/day sub-fields, the unused "first time through" flag, the three
   hidden list columns the program never fills, and the eight unused message
   slots.
9. **Preserve the deliberate behaviours** when rebuilding: the 12-row paging with
   roll-up suppressed at the end of the file, the "view details clears the mark"
   safety, the X/F-versus-certificate-type enforcement, and the list rebuild after
   a print run so the operator can continue down the queue.

## 13. Modification History

From the program header comments and the in-code change marks (verbatim
dates/authors as recorded in the source):

| Date | Author | Note in the source | Where it shows in the code today |
|---|---|---|---|
| 24/07/2002 | Tee Chong Hong | Created; "Select Batches To Certificate Work File" | Program header; the work-file idea survives only as the commented-out clear routine and is no longer performed |
| 08/03/2004 | Tee Chong Hong | "Change printing to DDS format" | No printer file remains in this program; certificate output now belongs to the called programs |
| 16/02/2005 | Tee Chong Hong | "Change printing due to new certificate" | Same area; certificate layout is not in staged source |
| 04/02/2007 | Tee Chong Hong | "To eliminate printing of blank pages" | Not traceable in the staged program (no output specification remains) |
| 090919 (19 Sep 2009) | TAYLH | "Add field to SSTCPD" (H-spec note) | The 09099 change marks in the sequence area of 12 calculation lines: the F/FSS option and its rules (message 06/07), the call to SST709 replacing SST708CL, and the rebuild-instead-of-exit after a print run |

Commented-out code found in the program (column 7 '*', per the project rule all
noted, none of it active): the second call of the option-validation routine
inside the accept block; the call to SST708CL with its parameter; the exit after
the print run; the whole "clear work file" routine against WRKCER; and the nested
"flag already blank" test inside the option-check routine (line 315). The display file
carries only comment-marker lines (no commented-out field definitions). The
controller has one commented block header only -- no inactive logic.
