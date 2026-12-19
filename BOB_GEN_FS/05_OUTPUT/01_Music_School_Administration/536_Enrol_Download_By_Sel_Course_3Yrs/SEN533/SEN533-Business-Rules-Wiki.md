# Enrol Download By Sel Course(3Yrs)
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Enrol
Download By Sel Course(3Yrs) module (SEN533) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

The module lets an authorised user select an "as at" month and optionally a future run
date/time, then submits a background batch job that extracts three years of enrolment
data for a fixed set of group-class course codes, converts the result to CSV, and
e-mails it to a preconfigured recipient.

All rules are traced directly to source code. Statements marked "Unable to determine
from source code" indicate areas where the source does not provide sufficient evidence
to make a definitive claim.

**Staged source files:** SEN533.RPG (interactive program), SEN533CL.CLP (CL controller),
SEN533JQ.CLP (batch job program), SEN533FM.DSPF (selection screen SCRN1).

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

The Enrol Download By Sel Course(3Yrs) module produces a monthly enrolment data extract
covering a 3-year (36-month) period for a fixed list of group-class course codes. The
user supplies only the "as at" month (YYYYMM); the period from and period to are computed
automatically (as at month minus 35 months to the as at month). The user may also
schedule the job for a later date and time.

On acceptance, a background job (SEN533JQ) runs the three extraction programs
(SEN534, SEN535, SEN536), builds a CSV file, and e-mails the CSV as an attachment to a
system-configured recipient via an FTP transfer to the mail server.

| Property | Value |
|---|---|
| Module Name | Enrol Download By Sel Course(3Yrs) |
| Primary Program | SEN533 |
| Controller | SEN533CL |
| Batch Program | SEN533JQ |
| Screen File | SEN533FM (record format SCRN1) |
| Working Files | WRKERP / WRKERPL1 (CSV work data), WORKF999 (message work data) |
| Business Area | Music School Administration (enrolment data downloads) |

---

## 2. How to Access This Module

This module is accessed from the enrolment download menu. The exact menu option number
was not confirmed from source code. Access requires a registered School User account
with access level 1 or higher, and the user must have an e-mail address registered in
the employee master.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the enrolment download menu |
| 3 | Select the Enrol Download By Sel Course(3Yrs) option |
| 4 | The system checks School User registration (minimum level 1) and e-mail address |
| 5 | If authorised, the selection screen (SCRN1) opens |

---

## 3. User Stories

- US-001: Secure access to the enrol download module
- US-002: Select the report month and review the computed period
- US-003: Submit the extract for immediate processing
- US-004: Schedule the extract for a later date and time
- US-005: Receive the extracted enrolment data by e-mail
- US-006: Be protected against invalid month and run-date entries

Full stories are in SEN533-User-Stories.md.

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SEN533CL) calls SGM580 with USRGRP 'SCH', minimum level
1, and PRGNM 'SEN533' before showing any screen. If the check does not return 'OK', the
program ends and the user returns to the calling menu.

Source: SEN533CL.CLP lines 37-41.

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum School User access level is 1 (hardcoded in the controller).

Source: SEN533CL.CLP line 12 (&MINLVL VALUE(1)).

### BR-003: User Must Have an E-mail Address in the Employee Master

**Rule:** Before the selection screen is accepted, the system verifies that the current
user has an e-mail address in the employee master. If not, error "You do not have email
address in employee master." is shown and the user stays on the selection screen.

Source: SEN533.RPG lines 49-55 (SGM670 call) and 68-72 (error loop); ERR entry 08.

### BR-004: As At Month Is Mandatory

**Rule:** The "As At Month" (YYYYMM) field must not be blank when selections are
accepted (Cmd 07). Error "As at month must not be blank." is shown.

Source: SEN533.RPG lines 75-79 (WREPYM check); ERR entry 01.

### BR-005: As At Month Must Be a Valid YYYYMM Month

**Rule:** The As At Month must be a real month: it is converted to a full date
(first of month) and validated for format (via SGM525) and year range (via DAT506).
Format failure shows "As at month must be in YYYYMM format." (ERR,2); a year-range
failure shows the message returned by the date utility.

Source: SEN533.RPG lines 80-112.

### BR-006: Future Months Are Temporarily Allowed

**Rule:** A check that rejected an As At Month later than the system month was
commented out on 30/12/2024 ("Temporary allow future month"). As at this source version
the system month upper bound is NOT enforced; error message "As at month must be <=
system month." (ERR,3) is defined but not triggered.

Source: SEN533.RPG lines 113-118 (commented block, 30122 marker); ERR entry 03.

### BR-007: The Extract Covers a 36-Month (3-Year) Window

**Rule:** Period From is computed as the As At Month minus 35 months (with correct
year rollover), and Period To equals the As At Month. The window therefore spans 36
months. Both values are displayed on the screen (Period From..: / To) and are passed
to the batch job as the only selection parameters.

Source: SEN533.RPG lines 120-137 (WFRYM = WREPYM - 35 with month-borrow loop);
SEN533FM.DSPF lines 71-78 (Period From/To display fields).

### BR-008: The Jan 2020 Lower Bound Is Temporarily Disabled

**Rule:** A check that rejected a Period From earlier than January 2020 was commented
out on 06/02/2025 ("Allow to run b4 Jan 2020"). As at this source version no lower
bound is enforced; error "Period From cannot earlier than Jan 2020." (ERR,9) is defined
but not triggered.

Source: SEN533.RPG lines 139-144 (commented block, 06025 marker); ERR entry 09.

### BR-009: Run at Date Validation

**Rule:** If a Run at Date is entered it must be a valid calendar date (invalid date or
date with invalid year is rejected) and must not be earlier than the current date.
A Run at Date with a blank Run at Time is rejected by the time rule (BR-010).

Source: SEN533.RPG lines 156-214; ERR entries 04, 05.

### BR-010: Run at Time Validation

**Rule:** If a Run at Date is entered, the Run at Time must not be 0, must be between
00:00:00 and 23:59:59, and if the run date is today the time must be later than the
current system time.

Source: SEN533.RPG lines 216-253; ERR entries 06, 07.

### BR-011: Accept Submits a Background Job, Not an Inline Run

**Rule:** Pressing Cmd 07 does not run the extract in the user's session. The CL
controller submits job SEN533JQ to the batch job queue configured under menu option
8228 (retrieved via MENU16), then displays the job-queue status via MSGJOBQ.

Source: SEN533CL.CLP lines 44-76.

### BR-012: Immediate or Scheduled Run

**Rule:** If no Run at Date was entered, the job is submitted to run immediately. If a
valid Run at Date and Time were entered, the job is submitted with that schedule
(SCDDATE/SCDTIME).

Source: SEN533CL.CLP lines 63-76.

### BR-013: Batch Job Works on Dedicated Working-File Members

**Rule:** The batch job creates a uniquely named member (via MBRGET), adds it to the
working files WRKERP and WORKF999 and to the logical file WRKERPL1, and overrides
those files to the new member with SHARE(*YES). No other user's download can share or
disturb this run's data.

Source: SEN533JQ.CLP lines 45-51.

### BR-014: The Batch Runs Three Extraction Programs in Sequence

**Rule:** The batch job calls SEN534, then SEN535, then SEN536 in that order. SEN534
and SEN535 receive the period from/to month; SEN536 receives a report title. The
detailed selection and calculation logic of these three programs is not staged, so
their exact behaviour is: Unable to determine from source code.

Source: SEN533JQ.CLP lines 53-55.

### BR-015: Result Is Converted to CSV and E-mailed

**Rule:** After the extraction programs fill the working files, DEV567 converts the
working data to CSV, DEV584 prepares the e-mail message and attachment details, DEV568
resolves the temporary stream-file names (option 36 = message file, option 37 = CSV
attachment file), and CPYTOIMPF copies the working file data to those stream files.

Source: SEN533JQ.CLP lines 59-87.

### BR-016: Mail Targets Come from System Configuration

**Rule:** The e-mail recipient and the attachment target are read from system
configuration options 200 and 214 via MENU55. The CSV attachment is then transferred
to the mail server by SMLFTPC1.

Source: SEN533JQ.CLP lines 96-115.

### BR-017: Missing Temporary Stream Skips Mail Transfer Safely

**Rule:** If the message stream file does not exist (CPYTOIMPF message CPF2817), the
job skips the FTP/e-mail step and proceeds directly to cleanup. The job does not fail
abnormally.

Source: SEN533JQ.CLP lines 89, 117.

### BR-018: Working Members Are Always Removed

**Rule:** On normal or early exit, the batch job removes all database overrides and
deletes the three working members (WORKF999, WRKERPL1, WRKERP) created for the run.

Source: SEN533JQ.CLP lines 117-120.

### BR-019: Extract Scope Is a Fixed Group-Class Course List

**Rule:** The selection screen displays the fixed course-code scope for this module:
APPLE/NMW/MW/YJCN/JNC/ANC and JSACN/SSACN/NJAC/NAXC/YNP, labelled "Group Class".
YNP was added on 01/07/2025. The user cannot change this list on the screen; the
filtering itself is performed inside the non-staged extraction programs (SEN534/535/
536), so the exact application of the list is: Unable to determine from source code.

Source: SEN533FM.DSPF lines 79-86 (labels); SEN533.RPG header (010725 "Add YNP").

---

## 5. Process Flow

1. The user selects the module; SGM580 checks School User registration (level 1+).
   Failure ends the module silently.
2. The selection screen (SCRN1) opens showing the system date, the As At Month field,
   Period From/To fields, and optional Run at Date/Time fields.
3. The user enters the As At Month (and optionally a Run at Date/Time) and presses
   Cmd 07 (Accept Selections).
4. The system validates: e-mail address present, As At Month not blank, valid YYYYMM
   month, valid run date/time. Any failure shows an error on the screen.
5. On success, Period From and Period To are computed (36-month window ending at the
   As At Month) and displayed.
6. The CL controller submits batch job SEN533JQ to the configured job queue,
   immediately or at the requested schedule, and displays the job-queue status.
7. In the background, the job creates private working members, runs SEN534, SEN535,
   SEN536 to build the extract, converts it to CSV, copies it to temporary stream
   files, transfers the message and CSV to the mail server, and e-mails the attachment
   to the configured recipient.
8. The job removes all overrides and working members when finished.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu selection] --> B[SGM580 school user check MINLVL 1]
    B -->|fail| Z1[Return to menu silently]
    B -->|pass| C[SCRN1 selection screen]
    C --> D[User enters As At Month and optional Run at Date/Time]
    D --> E{Cmd 01 Return?}
    E -->|yes| Z2[End module]
    E -->|no| F{Validations pass?}
    F -->|no| G[Show error on SCRN1]
    G --> D
    F -->|yes| H[Compute Period From = month - 35, Period To = month]
    H --> I{Run at Date entered?}
    I -->|no| J[SBMJOB SEN533JQ to job queue from MENU16 option 8228]
    I -->|yes| K[SBMJOB SEN533JQ with SCDDATE and SCDTIME]
    J --> L[MSGJOBQ status display]
    K --> L
    L --> Z3[User session ends]
    J --> M[Batch: create working members via MBRGET/ADDMBR]
    K --> M
    M --> N[OVRDBF WRKERP/WRKERPL1/WORKF999]
    N --> O[CALL SEN534 then SEN535 then SEN536]
    O --> P[DEV567 convert to CSV]
    P --> Q[DEV584 prepare email, DEV568 resolve stream files]
    Q --> R[CPYTOIMPF message and CSV to stream files]
    R --> S{Stream file exists?}
    S -->|no CPF2817| V
    S -->|yes| T[MENU55 options 200/214 mail targets, SMLFTPC1 FTP to mail server]
    T --> V[DLTOVR all, ZAPMBR working members]
    V --> Z4[Batch job ends]
```

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Current user | E-mail address present in employee master (SGM670) | "You do not have email address in employee master." |
| V-002 | SCRN1 | As At Month (Cmd 07) | Must not be blank | "As at month must not be blank." |
| V-003 | SCRN1 | As At Month (Cmd 07) | Must be a valid YYYYMM month (SGM525) | "As at month must be in YYYYMM format." |
| V-004 | SCRN1 | As At Month (Cmd 07) | Year range valid (DAT506) | Message returned by date utility |
| V-005 | SCRN1 | As At Month (Cmd 07) | Must be <= system month (DISABLED since 30/12/2024) | Not enforced; ERR,3 defined but not shown |
| V-006 | SCRN1 | Period From (derived) | Must be >= Jan 2020 (DISABLED since 06/02/2025) | Not enforced; ERR,9 defined but not shown |
| V-007 | SCRN1 | Run at Date | Valid calendar date (DAT505/IDATE/DAT506) | "Invalid Run at Date entered." |
| V-008 | SCRN1 | Run at Date | Must not be before current date | "Run at Date cannot be before Current Date." |
| V-009 | SCRN1 | Run at Time | 0 only allowed when Run at Date blank | "Run at Time can only be 0 if the Run at Date is blank." |
| V-010 | SCRN1 | Run at Time | 00:00:00 to 23:59:59; later than now if today | "Invalid Run at Time entered." |

---

## 7. Data Entities

### Working CSV Data

**Purpose:** Batch-only working file that receives the extracted enrolment data from
SEN534/SEN535/SEN536 and is converted to CSV. Each run gets a private member.

| Business Field Name | Description | Rule |
|---|---|---|
| Member (private per run) | Isolated per batch job | Created by MBRGET/ADDMBR; deleted at job end (ZAPMBR) |

### Working CSV List

**Purpose:** Logical file over the working CSV data used by the extraction programs.
Same per-run member discipline as Working CSV Data.

| Business Field Name | Description | Rule |
|---|---|---|
| Member (private per run) | Isolated per batch job | Created/removed with the run |

### Working Message Data

**Purpose:** Batch-only working file holding the message text that is copied to the
temporary stream file before e-mail transfer.

| Business Field Name | Description | Rule |
|---|---|---|
| Member (private per run) | Isolated per batch job | Created/removed with the run |

### Menu Control

**Purpose:** System control file holding screen header captions (menu centre/
control strings).

### School User Preference

**Purpose:** Register used to resolve the IBM i user profile to the registered school
user number.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (USRGRP 'SCH', MINLVL 1) | Available |
| SGM670 | E-mail address existence check for current user | Available (staged) |
| SGM525 | Date format validity check (YYYYMM month) | Available (staged) |
| DAT507 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| DAT505 | Date conversion with century | Available (staged) |
| DAT506 | Year range validation | Available (staged) |
| DAT508 | System date with century | Available (staged) |
| DATGET | Retrieve system date | Available (staged) |
| DATCHG | Date format conversion SYS to YMD | Available (staged) |
| IDATE | Date validity check | Available (staged) |
| MENU16 | Read job-queue name from option 8228 | Available (staged) |
| MENU55 | Read mail target options 200/214 | Available (staged) |
| MSGJOBQ | Display job queue status message | Available (staged) |
| MBRGET | Generate unique work member name | Available (staged) |
| ADDMBR / ADDLFMBR | Create working members | Available (staged) |
| ZAPMBR | Delete working members | Available (staged) |
| SEN534 | Extraction program 1 (period parameters) | Not found |
| SEN535 | Extraction program 2 (period parameters) | Not found |
| SEN536 | Extraction program 3 (report title) | Not found |
| DEV567 | Working data to CSV conversion | Not found |
| DEV568 | Temporary stream file name resolution (opts 36/37) | Not found |
| DEV584 | E-mail message/attachment preparation | Not found |
| SMLFTPC1 | FTP transfer of message and attachment to mail server | Not found |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| MENUCTL | Read | Screen header data |
| MENUPRF | Read | User profile resolution |
| WRKERP | Read/Write (batch) | Working CSV data, private member per run |
| WRKERPL1 | Read (batch) | Logical file over WRKERP, private member per run |
| WORKF999 | Read/Write (batch) | Working message data, private member per run |

The enrolment source tables consumed by SEN534/SEN535/SEN536 are not visible from the
staged source of this module. Unable to determine from source code.

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 (USRGRP 'SCH', MINLVL 1, PRGNM 'SEN533') in SEN533CL |
| Access level | Hardcoded 1; requires source change to modify |
| E-mail prerequisite | SGM670 check blocks acceptance for users without an e-mail address |
| Per-run isolation | Batch job works only on private working-file members created for the run |
| Batch exposure | SEN533JQ runs as a batch job with the submitting user's authority; no additional auth inside the batch program |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 9 elements, 60 characters
each) in SEN533.RPG.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "As at month must not be blank." | As At Month blank on Cmd 07 | SCRN1 |
| ERR,2 | "As at month must be in YYYYMM format." | SGM525 format check fails | SCRN1 |
| ERR,3 | "As at month must be <= system month." | Defined but NOT shown (check disabled 30/12/2024) | SCRN1 |
| ERR,4 | "Invalid Run at Date entered." | Run at Date blank-with-time or invalid date | SCRN1 |
| ERR,5 | "Run at Date cannot be before Current Date." | Run at Date in the past | SCRN1 |
| ERR,6 | "Run at Time can only be 0 if the Run at Date is blank." | Run at Time 0 with a Run at Date | SCRN1 |
| ERR,7 | "Invalid Run at Time entered." | Out-of-range time, or past time on today | SCRN1 |
| ERR,8 | "You do not have email address in employee master." | SGM670 check fails | SCRN1 |
| ERR,9 | "Period From cannot earlier than Jan 2020." | Defined but NOT shown (check disabled 06/02/2025) | SCRN1 |

> **Note:** ERR,9 contains a grammatical error ("cannot earlier" should be "cannot be
> earlier"). Preserved verbatim as it appears in source.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Disabled month upper bound | The "as at month must be <= system month" check is temporarily off (since 30/12/2024). Users can request future months; the extract content for future months depends on the non-staged extraction programs. | BR-006 |
| Disabled 2020 lower bound | The Jan 2020 lower bound is temporarily off (since 06/02/2025). Requests for periods before 2020 are accepted and depend on data availability. | BR-008 |
| Extraction logic not staged | SEN534, SEN535, SEN536 (the actual extractors), DEV567/DEV568/DEV584 (CSV/e-mail builders) and SMLFTPC1 (mail transfer) are not in the staged source. Their exact behaviour is: Unable to determine from source code. | BR-014, BR-015, BR-016 |
| Hardcoded course-code scope | The group-class course list is fixed in the screen labels and the extractors; changing scope requires a program change. The 01/07/2025 addition of YNP shows this happens via code change. | BR-019 |
| No user-chosen recipient | The e-mail recipient comes from system options 200/214; the requesting user cannot choose the recipient. | BR-016 |
| CL controller quirk | In the scheduled-run branch the controller calls `CALL MSGJOBQ 'SEN533JQ '` without the PGM() keyword (CLP line 69), and the scheduled job is named SEN335JQ (transposition typo) while the immediate job is named SEN533JQ. See Technical Observations in the Functional Specification. | BR-011, BR-012 |

---

## 12. Considerations for Modernisation

1. **Re-enable or formalise the month bounds.** The two disabled validation checks
   (future month, pre-2020 period) were marked "temporary". A modern implementation
   should restore configurable bounds or record the business decision explicitly.

2. **Stage/locate the extractor programs.** SEN534/535/536, DEV567/568/584 and
   SMLFTPC1 are missing from the staging set; migration effort cannot be scoped
   without them.

3. **Make the course-code scope data-driven.** The fixed group-class course list is
   embedded in screen text and the extractors; moving it to a configuration table
   would avoid recompiles when codes are added (as happened with YNP).

4. **Allow recipient selection.** Letting the user choose (from an authorised list) the
   e-mail recipient would remove the single hardcoded mail target.

5. **Fix the controller defects.** Correct the missing PGM() on the scheduled-branch
   MSGJOBQ call and the SEN335JQ job-name typo for consistent job monitoring.

6. **Replace fixed-format date utilities.** DATGET/DATCHG/DAT505/DAT506/DAT507/DAT508
   calls can be replaced with native IBM i date handling.

7. **Consistent job naming.** Use one job name for immediate and scheduled runs so
   job-queue monitoring and status messages match.

---

*End of SEN533 Business Rules Wiki (Business View v2.0)*
*Business rules traced to local staged source: SEN533.RPG, SEN533CL.CLP, SEN533JQ.CLP, SEN533FM.DSPF*
*Document standard: Business View v2 | December 2026*
