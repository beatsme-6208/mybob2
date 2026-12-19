# School SMS Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the School SMS Enquiry module (S595, SST864), written in
plain business language. Acceptance criteria are traceable to the staged
source (SST864CL.CLP, SST864.RPG, SST864FM.DSPF).

## Metadata

| Item | Value |
|---|---|
| Module | S595 -- School SMS Enquiry |
| Primary Program | SST864 |
| Controller | SST864CL (bare wrapper -- passes store number; no auth call) |
| Menu | School SMS area -- exact menu option number not confirmed from source code |
| Access Level | Menu + object authority; in-program school scoping via SCHUALL1 (290212) |
| Source Files | 01_SOURCE_FILE\SST864CL_School_SMS_Enquiry\ (SST864CL.CLP, SST864.RPG, SST864FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Defaults and criteria | US-001, US-002 |
| Epic 2: Authorisation | US-003 |
| Epic 3: Drill-down and exit | US-004, US-005 |

---

## Epic 1: Defaults and criteria

### US-001 | As a school user, I see the SMS message batches for my default
school

So that I can review what has been sent or scheduled to my school.

**Acceptance criteria**
1. When no store is passed in, my default school (from my authorised-school
   record) is used; the store name is displayed.
2. The send-date window defaults to today; with an empty history it
   collapses to the last send date in the file.
3. The list shows, per batch: store number, message text (first 38
   characters), scheduled send date, reference number and status.
4. The list is paged (12 rows per page) and roll keys load further pages in
   send-date order.

Trace: SST864.RPG initialisation (MENUPRF, SCHUALL1, TBLSTR, READP
MKTSMHL2); SCRNSZ = 12; LDSFLE row build.

### US-002 | As a school user, I filter the list by school, status, mobile,
reference and student/payer type

So that I can find a specific message quickly.

**Acceptance criteria**
1. The school can be changed via Cmd 02 (school search popup) and must be a
   valid school when entered.
2. The send date from/to are required, must be valid DD/MM/YYYY dates, in a
   valid year range, and from must be on or before to.
3. An entered status must be a valid status code ("Status is invalid.");
   blank or '?' means all statuses.
4. An entered mobile number or reference number restricts the list to
   batches containing matching message details.
5. An entered student/payer type must be a valid code ("Student/Payer type
   does not exist."); type '1' keeps only student-source ('C') details,
   type '0' keeps only non-student-source details.
6. Cmd 04 displays the valid status codes.

Trace: SST864.RPG SCR01 validation (ERR,1/2/4-9; TBLF03/TBLF04 'SMHSTS',
'STTYPE'); LDSFLE match tests (27090/02110C/26092).

---

## Epic 2: Authorisation

### US-003 | As a school user, I only see batches for schools I am
authorised for

So that I cannot read SMS history of other schools.

**Acceptance criteria**
1. Each candidate batch is checked against my authorised-school records
   (user number + store number); unauthorised schools are excluded
   (amendment 290212).
2. If a specific school is entered, only that school's batches are listed;
   otherwise all my authorised schools are listed.
3. A user without an internal number has no authorised-school rows and sees
   no batches.

Trace: SST864.RPG LDSFLE (29022 KEYSTR chain on SCHUALL1; 16050C commented
SGM527 block); MENUPRF initialisation.

---

## Epic 3: Drill-down and exit

### US-004 | As a school user, I open the detail of a selected message
batch

So that I can see the individual messages in the batch.

**Acceptance criteria**
1. Marking a row 'I' opens the per-batch detail view (SST865) for that
   batch.
2. The selection mark is cleared after the detail view returns.
3. No row action changes any data -- the module is read-only.

Trace: SST864.RPG READC loop (SEL = 'I' -> CALL SST865); no write
operations in source.

### US-005 | As a school user, I return to the menu without changing
anything

So that the enquiry leaves no side effects.

**Acceptance criteria**
1. Cmd 01 on the criteria screen returns to the menu.
2. The program performs no writes at all (no file updates in the staged
   source).

Trace: SST864.RPG END tag (LR); no U-file specs.
