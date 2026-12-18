# Teacher Medical Reimbursement Enq
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teacher
Medical Reimbursement Enquiry module (STC818) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make
a definitive claim.

This module is a **read-only enquiry** over the teacher medical reimbursement entitlement
records. Each record captures, for a teacher and a process year/month, the entitlement
status, the entitlement date range, the average teaching hours (and the month range they
are computed over), the capping amount (and the previous capping amount), the teacher's
school base and course base, and created/updated audit fields. The user can search from a
teacher number or a "from" process month, filter by entitlement status, page through the
results, and open a detail screen for any record.

**No CLP wrapper is staged for this module.** STC818 is called directly (by the menu or a
job); authorisation is enforced by the calling menu and by IBM i object authority, plus the
record-level school-base authority check described in BR-007.

**DDS screen references:** SCRN1 (subfile control), SCRN2 (subfile), SCRN3 (overlay),
SCRN4 (detail) -- confirmed from local read of
01_SOURCE_FILE\STC818_Teacher_Medical_Reimbursement_Enquiry\STC818FM.dspf.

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

The Teacher Medical Reimbursement Enquiry module lets an authorised user browse teacher
medical reimbursement entitlement records and inspect any single record in detail.

Each entitlement record shows, at list level:

| # | Column | Meaning |
|---|---|---|
| 1 | Select | "I" marker entered by the user (temporary, not saved to any file) |
| 2 | Process Yr/Month | The process month the entitlement was generated for (YYYY/MM) |
| 3 | Teacher Number | The teacher the record belongs to |
| 4 | Teacher Name | The teacher's name resolved from the Teacher Master |
| 5 | Status | The entitlement status code |
| 6 | Start Date | Entitlement period start date |
| 7 | End Date | Entitlement period end date |
| 8 | Hrs | Average teaching hours for the period |
| 9 | Amount | Capping amount for the period |

The search can be scoped by:
- **Start From Teacher Number** -- browse the records of one teacher (entered directly or
  by choosing a teacher through the Search Teacher prompt), and
- **From Process Yr/Month** -- show records from that month onward, and
- **Selected Entitlement Status** -- filter by a status code (blank means all).

Selecting "I" on a row opens the detail screen (SCRN4), which adds the teacher's joined
and quit dates, the entitlement status description, the teaching-hours month range, the
school base and course base (numbers and names), the previous capping amount, and the
record's created date/time.

| Property | Value |
|---|---|
| Module Name | Teacher Medical Reimbursement Enq |
| Primary Program | STC818 (RPG; no CLP staged) |
| Screen File | STC818FM |
| DDS Record Formats | SCRN1 (subfile control), SCRN2 (subfile, 14 lines / 13 per page), SCRN3 (overlay), SCRN4 (detail) |
| Data Files | STCMRE (entitlement records, keyed by process month), STCMREL4 (same records keyed by teacher and month), STCMST (Teacher Master), TBLSTR (School Base table), SGMBSE (Course Base table), MENUCTL and MENUPRF (screen header / user number) |
| Business Area | Music School Administration -- Teacher |

---

## 2. How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu. The
exact menu option number was not confirmed from source code. **No CLP wrapper is staged for
this module**, so STC818 is called directly by the menu (or a job); authorisation is
enforced by the calling menu and by IBM i object authority, not by a controller program.
The record-level school-base authority check (BR-007) is enforced inside STC818 itself.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Teacher menu |
| 3 | Select the Teacher Medical Reimbursement Enquiry option |
| 4 | The list screen (SCRN1) opens, defaulted to the latest process month and status "Y" |

---

## 3. User Stories

- **US-001: Browse Entitlement Records** -- list the teacher medical reimbursement entitlement records from a chosen month.
- **US-002: Search a Specific Teacher** -- see the entitlement records of one teacher by number or via the teacher search.
- **US-003: Filter by Entitlement Status** -- show only records with a particular entitlement status.
- **US-004: View the Detail of a Record** -- open the full detail of any entitlement record.
- **US-005: Only See Schools I Am Authorised For** -- records for school bases the user is not authorised for are not shown.

Full stories, acceptance criteria, and user-interface notes are in the
`STC818-User-Stories.md` document.

---

## 4. Business Rules

### BR-001: No CLP Wrapper -- Direct RPG Call

**Rule:** This module has no CL controller in the staged source. The RPG program STC818 is
invoked directly; entry authorisation is therefore enforced by the calling menu and IBM i
object authority, plus the per-record school-base check (BR-007).

Source: no STC818CL staged in 01_SOURCE_FILE\STC818_Teacher_Medical_Reimbursement_Enquiry\;
STC818.RPG is a plain *ENTRY program (no parameter list).

### BR-002: The List Defaults to the Latest Process Month and Status "Y"

**Rule:** When the program starts, it positions the entitlement table at the highest
possible month and reads backward to find the most recent process month on file. That
month becomes the default "From Process Yr/Month". The default entitlement status filter
is "Y". If the table is empty, the month defaults to zero (blank).

Source: STC818.RPG -- SETGT STCMRE *HIVAL; READP STCMRE; on a hit WMEPYM = XMEPYM =
SMEPYM; WMEETS = XMEETS = 'Y'.

### BR-003: The "From Process Yr/Mth" Is Validated Only When Entered

**Rule:** If the "From Process Yr/Mth" field is non-zero, it must be a valid YYYYMM month
(valid calendar month and within the accepted year range). Changing the month to a value
different from the current one re-positions the list at that month. A blank (zero) month
is allowed and simply means "no month filter" (the list runs from the table start).

**Business Impact:**
- Fail: Error "Process Yr/Mth must be in YYYYMM format." is shown on the list screen.

Source: STC818.RPG -- WMEPYM IFNE 0 -> build month date -> SGM525 (ERR,1) and DAT506
(year range); WMEPYM IFNE XMEPYM -> SETON 02, NEWOPT (re-position).

### BR-004: Search From Teacher Number Uses the Teacher Search Program

**Rule:** The "Cmd 02 = Search Teacher" key opens the shared teacher search program
(STC501). If the search returns a teacher number different from the current one, the
entitlement status filter is reset to blank (all statuses) and the list is re-positioned
to that teacher's records from the current process month.

Source: STC818.RPG -- KB (CF02): CALL STC501 with WTCNUM/QTCNUM; if WTCNUM NE XTCNUM:
MOVEL *BLANK WMEETS; SETON 02; EXSR NEWOPT.

### BR-005: Entitlement Status Filter -- Blank Means All, "?" Means Use the Default

**Rule:** The "Sel Entitlement Status" field accepts a single status character. Blank
means show all statuses. The field displays a "?" hint; when the user leaves it as "?",
the system looks up the default status value from the shared table "SMEETS" (via TBLF03)
and applies that value as the filter (and remembers it as the current filter). If no
default is configured, the filter stays as entered.

Source: STC818.RPG -- WMEETS IFEQ '?' -> TBLF03('SMEETS', *BLANKS); if a value is found
and differs from the current: WMEETS = XMEETS = value; re-position.

### BR-006: The List Shows Records From the Chosen Position Onward, Filtered by Status

**Rule:** The list is positioned (SETLL) at the chosen teacher/month combination (or at
the chosen month when no teacher is set) and displays records from that position in file
order, skipping any record whose entitlement status differs from the selected filter (a
blank filter shows everything). Each page holds 13 records (14-line subfile); the Roll key
(Cmd03) loads the next page.

Source: STC818.RPG -- NEWOPT (SETLL on KLIST WTCNUM/WMEPYM or on WMEPYM); LDSFLE skips on
WMEETS ANDNE SMEETS; SFLSIZ(14)/SFLPAG(13) in STC818FM; Cmd03 -> LDSFLE.

### BR-007: Record-Level School-Base Authority Check

**Rule:** For each record to be displayed, the system checks whether the logged-in user
has authority to access the school base associated with that record (the teacher's current
school base, taken from the teacher master as of the 09/12/2019 modification). If the user
does not have that authority, the record is silently skipped and not shown. There is no
error message for hidden records.

Source: STC818.RPG -- LDSFLE: CALL SGM527 PARM INUSR# / PARM STCSTR / OUTCD1; if OUTCD1
NE 'Y' GOTO READER (skip). Header comment 151217: "Check authority to access school base";
comment in code: "If user does not have sch access authority, not allow to view".

### BR-008: Teacher Names Come from the Teacher Master; Unknown Teachers Show a Blank Name

**Rule:** Each record's teacher number is looked up in the Teacher Master. If found, the
teacher's name is built from the first/middle/last name fields (via the shared name
builder ARR004) and shown on the row and detail screen. If the teacher master has no such
number, the row is still shown but with a blank name.

Source: STC818.RPG -- LDSFLE: CHAIN STCMST on SMETCH (90 if not found, name left blank);
on hit CALL ARR004 (STFNAM, STLNAM, STONAM -> name).

### BR-009: The Detail Screen Resolves Names and Descriptions for Display

**Rule:** On the detail screen, the entitlement status character is expanded to its text
description (from the shared "SMEETS" table via TBLF04); the school base number is
expanded to its name (from the School Base table TBLSTR); the course base number is
expanded to its description (from the Course Base table SGMBSE). If a lookup fails, the
corresponding name/description is shown blank. Dates are stored as 8-digit numeric values
and converted for display.

Source: STC818.RPG -- DSPDTL: TBLF04('SMEETS', YMEETS); CHAIN SGMBSE on YMECBS (N92 ->
YMECBT = SGBBSD, i.e. blanked); CHAIN TBLSTR on YMESBS (N92 -> YMESBT = STRNAM, i.e.
blanked); DAT507 conversions for join/quit/created dates.

### BR-010: The Module Is Read-Only

**Rule:** STC818 does not create, change, or delete anything in any data file. The only
records it updates are the temporary in-screen select markers, which are cleared when
processed; no update is ever written to a disk file.

Source: STC818.RPG F-spec -- all disk files opened IF E (inquiry); UPDAT acts on SCRN2
subfile only.

### BR-011: Only "I" Has an Effect on a List Row

**Rule:** Marking a row with "I" (View Details) opens the detail screen for that record
and clears the marker. Any other character entered in the Select column is cleared without
action. (The screen defines an "X - Select Rec" prompt, but the program never activates
it -- see Technical Observations in the Functional Specification.)

Source: STC818.RPG -- mainline: SEL IFEQ 'I' -> EXSR DSPDTL; SEL IFNE *BLANK -> clear.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[STC818 starts - no CLP wrapper] --> B[Read MENUCTL header; resolve user number via MENUPRF]
    B --> C[Get system date via DAT508 and derive current month]
    C --> D[Find latest process month in STCMRE; default month and status Y]
    D --> E[NEWOPT: position file and load subfile]
    E --> F[Display SCRN1 list with SCRN3 overlay]
    F --> G{Cmd 01 Return?}
    G -- Yes --> H[Exit]
    G -- No --> I{Cmd 02 Search Teacher?}
    I -- Yes --> J[CALL STC501 teacher search]
    J --> K{Teacher number changed?}
    K -- Yes --> L[Reset status to all, re-position list by teacher and month]
    L --> F
    K -- No --> F
    I -- No --> M{From Process Yr/Mth entered?}
    M -- Yes --> N{Valid YYYYMM?}
    N -- No --> O[Show error on SCRN1]
    O --> F
    N -- Yes --> P{Month changed?}
    P -- Yes --> Q[Re-position list at that month]
    Q --> F
    P -- No --> F
    M -- No --> R{Status is ? default lookup?}
    R -- Yes --> S[TBLF03 lookup of default SMEETS value; re-position if applied]
    S --> F
    R -- No --> T{Cmd 03 Roll?}
    T -- Yes --> U[Load next page]
    U --> F
    T -- No --> V{Any I marked on a row?}
    V -- Yes --> W[DSPDTL: open detail SCRN4, clear marker]
    W --> X[Look up status description, school base name, course base name]
    X --> Y{Cmd 01 on detail?}
    Y -- Yes --> F
    Y -- No --> Y
    V -- No --> Z[Clear any other markers, re-display]
    Z --> F
    E -.for each row.--> AA[SGM527 school base authority check; skip if not authorised]
    AA -.-> AB[CHAIN STCMST for teacher name; ARR004 name build]
```

1. STC818 starts (called directly -- no CLP). It reads the header, resolves the internal
   user number, gets the system date, and finds the latest process month in the table.
2. **NEWOPT** positions the file (by teacher + month, or by month alone) and **LDSFLE**
   loads the subfile: for each row it applies the school-base authority check (skipping
   unauthorised rows) and resolves the teacher's name.
3. SCRN1 is displayed.
4. **Cmd01 (Return):** exit.
5. **Cmd02 (Search Teacher):** STC501 opens; a changed teacher number re-positions the
   list and resets the status filter to all.
6. **Changed From Process Yr/Mth:** validated (ERR,1 if invalid) and the list
   re-positioned.
7. **Status = "?":** the default status is looked up (TBLF03) and applied.
8. **Cmd03 (Roll):** next page of the subfile.
9. **"I" on a row:** the detail screen (SCRN4) opens with the resolved names and
   descriptions; Cmd01 returns to the list.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | From Process Yr/Mth | Valid YYYYMM calendar month (SGM525) | "Process Yr/Mth must be in YYYYMM format." |
| V-002 | SCRN1 | From Process Yr/Mth | Year within accepted range (DAT506) | Message supplied by the date utility |

Blank (zero) months are allowed (no filter). The teacher number and status fields are not
format-validated beyond their DDS edit codes.

---

## 7. Data Entities

### Teacher Medical Reimbursement Entitlement Record (STCMRE / STCMREL4)

**Purpose:** One record per teacher per process month, holding the entitlement outcome of
the medical reimbursement run. STCMRE is the table keyed by process month; STCMREL4
carries the same records keyed by teacher number and process month (used for teacher
searches). Read-only for this module.

| Business Field Name | Description |
|---|---|
| Process Year/Month | The process month the entitlement was generated for (YYYYMM) |
| Teacher Number | The teacher the record belongs to (5 digits) |
| Entitlement Status | Single-character status code (e.g. "Y"); blank filter shows all |
| Capping Amount | The capping amount for the period (numeric 5,2) |
| Previous Capping Amount | The capping amount from the previous period (numeric 5,2) |
| Entitlement From Date | Start date of the entitlement period (stored YYYYMMDD) |
| Entitlement To Date | End date of the entitlement period (stored YYYYMMDD) |
| Average Teaching Hours | Average teaching hours over the measured period (numeric 2,0) |
| Teaching Hrs From Month | Start month of the hours-measurement period (YYYYMM) |
| Teaching Hrs To Month | End month of the hours-measurement period (YYYYMM) |
| Teacher School Base | The teacher's current school base (3 digits, from teacher master) |
| Teacher Course Base | The teacher's current course base (3 digits) |
| Teacher Joined Date | The teacher's joined date (stored YYYYMMDD) |
| Teacher Quit Date | The teacher's quit date (stored YYYYMMDD) |
| Created Date | When the record was created (stored YYYYMMDD) |
| Created Time | When the record was created (HHMMSS) |

### Teacher Master (STCMST)

**Purpose:** Register of teacher records. Read-only. Chained by the teacher number to
resolve the teacher's name (first/middle/last name) for display.

| Business Field Name | Description |
|---|---|
| Teacher Number | Key -- 5-digit teacher number |
| First Name (Surname) | Part of the displayed name (12 characters) |
| Middle or Last Name | Part of the displayed name (16 characters) |
| Last or Maiden Name | Part of the displayed name (16 characters) |
| Joined Date | The teacher's joined date |
| Quit Date | The teacher's quit date |
| School Base | The teacher's current school base |
| Course Base | The teacher's current course base |

### School Base (TBLSTR)

**Purpose:** Register of school bases. Read-only. Chained by the school base number to
display the base name on the detail screen.

| Business Field Name | Description |
|---|---|
| Store Number (School Base) | Key -- 3-digit base number |
| Store Name (School Base Name) | The base name (30 characters); shown blank if no match |

### Course Base (SGMBSE)

**Purpose:** Register of course bases. Read-only. Chained by the course base number to
display the base description on the detail screen.

| Business Field Name | Description |
|---|---|
| Course Base Number | Key -- 3-digit base number |
| Course Base Description | The base description (40 characters); shown blank if no match |

### User Profile (MENUPRF)

**Purpose:** Resolves the logged-in IBM i user id to the internal user number used in the
school-base authority check. Read-only.

| Business Field Name | Description |
|---|---|
| Internal User Number | Resolved from the logged-in user id; zero if not found |

### System Control (MENUCTL)

**Purpose:** Supplies the centred system name and the screen footer title. Read-only.

| Business Field Name | Description |
|---|---|
| System Name Centred | Shown at the top of SCRN1/SCRN4 |
| Screen Title | Shown in the SCRN3/SCRN4 footer |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| STC501 | Teacher search (Cmd02) | Available (staged) |
| SGM527 | School-base authority check per displayed record | Available (staged) |
| ARR004 | Build the teacher's display name from the three name fields | Available (staged) |
| TBLF03 | Look up the default entitlement status value (table "SMEETS") | Available (staged / MMSRC) |
| TBLF04 | Resolve the entitlement status code to its text description | Available (staged / MMSRC) |
| DAT508 | Retrieve the system date with century (displayed top-right) | Available (staged) |
| DAT507 | Date format conversion (YMD to DMY) for display | Available (CTLSRC) |
| SGM525 | Validate a DD/MM/YYYY date (process month check) | Available (staged) |
| DAT506 | Validate a date's year range (process month check) | Available (staged) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCMRE | Read (keyed, by process month) | Entitlement records; SETGT/READP for the latest month, SETLL for positioning |
| STCMREL4 | Read (keyed, by teacher and month) | Same records, teacher-keyed; used when a teacher number is set |
| STCMST | Read (chained) | Teacher name resolution |
| TBLSTR | Read (chained) | School base name on the detail screen |
| SGMBSE | Read (chained) | Course base description on the detail screen |
| MENUCTL | Read | Screen header (system name, footer) |
| MENUPRF | Read | Resolve internal user number for the authority check |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | No CLP staged; no SGM580 call in the RPG. Entry access is enforced by the calling menu and IBM i object authority |
| Record-level access | SGM527 school-base authority check for every row; unauthorised rows are silently skipped (BR-007) |
| Record locking | None -- all file access is read-only inquiry |
| Write protection | Enforced structurally: every file is opened inquiry-only |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 5 elements, 60 characters
each). Only the first is defined.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Process Yr/Mth must be in YYYYMM format." | From Process Yr/Mth fails the SGM525 month check |
| ERR,2-5 | (blank) | -- |

The message is shown in the error field on the list screen (SCRN3 row 21, red) with the
process month field highlighted (reverse image + cursor).

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No CLP wrapper staged | The controller (if any exists in production) was not staged; menu option number and any pre-call logic are Unknown. | BR-001 |
| Silent row hiding | Rows the user is not authorised for are skipped without any indication; a user may see fewer records than exist and have no explanation. | BR-007 |
| No upper bound on the process month | The month is validated as a calendar month only; a future month is accepted and simply yields a shorter/empty list (no comparison with the system month, although the system month is computed at start-up). | BR-003 |
| Entitlement record table definitions not staged | STCMRE.pf / STCMREL4.pf are not in this batch; field evidence is from program and screen usage. | BR-006 |
| "X - Select Rec" prompt is inert | The overlay defines an "X - Select Rec" prompt but the program never enables it; an "X" entered is silently cleared. | BR-011 |
| Teacher name blank on missing master record | If a teacher number has no Teacher Master record, the row shows a blank name with no warning. | BR-008 |

---

## 12. Considerations for Modernisation

1. **Stage the controller.** Locate and document any CL wrapper/menu entry for STC818 so
   the full access chain is known.

2. **Make hidden rows explainable.** When the school-base authority check hides records,
   consider a summary line ("N records hidden -- no access") instead of silent omission.

3. **Validate the process month fully.** Add the not-in-future check (the system month is
   already computed at start-up) and reject or warn on a future "from" month.

4. **Stage the entitlement table definitions.** STCMRE/STCMREL4 .pf files should be added
   to the source inventory.

5. **Remove the inert "X" prompt.** Either implement row selection or remove the prompt to
   avoid user confusion.

6. **Use native date types.** Dates are stored as 8-digit numerics; a modern
   implementation would use date data types and remove the DAT507 conversions.

---

*End of STC818 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC818_Teacher_Medical_Reimbursement_Enquiry\STC818FM.dspf*
*Business rules traced to local source: STC818.RPG (no CLP staged)*
*Document standard: Business View v2 | December 2026*
