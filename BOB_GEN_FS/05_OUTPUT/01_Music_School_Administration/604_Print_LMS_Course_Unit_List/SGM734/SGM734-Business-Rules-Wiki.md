# Print LMS Course Unit List
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Print LMS
Course Unit List module (SGM734) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation
work.

**Entry point (S604):** The S604 menu option calls SGM734 directly. The same report is
also reachable under S584, where the menu invokes the shared batch print driver SBMPGM
naming SGM734 (Parameter 1 = SGM734). The selection and report logic is identical in both
entries; rules BR-009 to BR-012 describe the SBMPGM driver path (S584 entry) and do not
apply to the S604 direct entry.

**Provenance:** Copied+adapted from the S584 set (584_Print_LMS_Course_Unit_List); S-No
metadata and entry-point notes updated for S604.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make
a definitive claim.

This module has **no interactive screens**. The user selects the menu option and the list
is printed.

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

The Print LMS Course Unit List module produces a printed listing of the **entire** LMS
Course Unit register (SLMCCT). There is no selection screen and no filtering: the report
prints every LMS Course Unit record in the register, in ID order, showing the ID,
description, abbreviation, course unit reference, LMS class type, and status of each unit.

For the S604 menu option, the menu calls SGM734 directly in the calling job. (The S584
entry for the same report instead calls the shared batch print driver program SBMPGM,
naming SGM734 as the program to run; the driver resolves the submitting user's job
description, job queue, and output queue, and then runs SGM734 either synchronously or as
a background batch job -- see BR-009 to BR-012.)

| Property | Value |
|---|---|
| Module Name | Print LMS Course Unit List |
| Module S No | S604 |
| Report Program | SGM734 |
| Menu Entry | S604: direct call to SGM734 (no driver). S584 entry: SBMPGM batch print driver (Parameter 1 = SGM734) |
| Screen File | None (no interactive screens) |
| Primary Database File | SLMCCT -- LMS Course Unit register (read-only) |
| Printer File | SGM734RP |
| Business Area | Music School Administration -- LMS |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu as "Print LMS Course
Unit List". The exact menu option number was not confirmed from source code. For S604 the
menu option calls SGM734 directly; no batch print driver is in the entry path. (The S584
menu entry invokes the same report via the SBMPGM driver.) No authentication program call
exists in the staged entry point; access is enforced by the calling menu and IBM i object
authority.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Music School Administration menu area |
| 3 | Select the Print LMS Course Unit List option |
| 4 | SGM734 starts in the calling job and prints the full LMS Course Unit list to the output queue |
| 5 | The user returns to the menu |

---

## 3. User Stories

Full stories are in `SGM734-User-Stories.md`. Summary:

- US-001: Print the full LMS Course Unit list from the menu
- US-002: Have the print job routed to my standard print environment
- US-003: See the job confirmation after submission

---

## 4. Business Rules

### BR-001: No CLP Wrapper and No In-Module Authentication Call

**Rule:** The staged entry point for this module contains no CL wrapper and no call to an
authorisation program. The S604 menu calls SGM734 directly and the report performs no
school user or group check.

**Detail:** Access to the module is therefore enforced by the calling menu and by IBM i
object authority over SGM734. No SGM580/GETUSR pattern is assumed because no such call
exists in the staged source. (Under the S584 driver entry, the staged driver template
SBMPGM also performs no authorisation check.)

Source: staged SGM734_Print_LMS_Course_Unit_List folder contains SGM734.rpg only (no CLP); SGM734.rpg contains no CALL to any auth program; S601-S765 instructions section 10.4.

---

### BR-002: The Listing Covers the Entire Register, Unfiltered

**Rule:** The report lists every record in the LMS Course Unit register, in ascending ID
order, with no selection screen and no status filter.

**Detail:** The report program positions the file at the lowest value (SETLL *LOVAL) and
reads sequentially to the end of file, printing one detail line per record.

Source: SGM734.rpg lines 43-61 (SETLL *LOVAL SLMCCT; READS loop to *IN55; WRITEDETAIL per record).

---

### BR-003: Each Detail Line Carries Six Unit Attributes

**Rule:** Each printed line shows the LMS Course Unit ID, its description, its
abbreviation, its course unit reference, its LMS class type, and its status -- taken
directly from the register record.

**Detail:** No code-to-text translation is applied in the report program: the class type
and status are printed as stored codes. The exact column layout, headings, and captions of
the printed lines are defined in the report's output specification, which is not present
in the staged source (see BR-006 and Known Gaps).

Source: SGM734.rpg lines 47-58 (copy of the six register fields to the working fields used by the detail output).

---

### BR-004: The Report Header Is Written Before the Lines and on Every New Page

**Rule:** A report header is written before the first detail line, and again at the top of
every subsequent page (page-overflow re-write).

**Detail:** The overflow subroutine checks the page-end indicator after each detail line
and re-writes the header when a new page begins.

Source: SGM734.rpg lines 42 (WRITEHEADER in PRTDTA), lines 34-39 (OVRFLW re-writes the header on overflow).

---

### BR-005: A Report Footer Is Written at the End

**Rule:** A report footer is written after the last detail line.

Source: SGM734.rpg line 20 (WRITEFOOTER after PRTDTA).

---

### BR-006: The Report Layout Is Defined by the Printer File, Not Staged Here

**Rule:** The actual printed layout (header captions, column positions, footer text) is
defined by the output specifications of the report and the printer file SGM734RP. The
staged RPG references the output names WRITEHEADER, WRITEDETAIL, and WRITEFOOTER, but the
output specification section and the printer file definition are not staged in this module
folder.

**Detail:** The six values placed on each detail line are provable from the source (BR-003);
the visual layout is "Unable to determine from source code."

Source: SGM734.rpg references WRITEHEADER/WRITEDETAIL/WRITEFOOTER (lines 20, 36, 42, 59) with no O-spec section in the staged file; printer file SGM734RP not staged.

---

### BR-007: The Report Carries the Current Date and the User ID

**Rule:** The report initialisation fetches the current system date (via the date utility)
for use in the report, and the program reads the submitting user's ID from the system
display data structure for use in the report.

Source: SGM734.rpg lines 26-32 (INIT: CALL DATE10 to SCDATE), lines 12-13 (USERID from SDS positions 254-263).

---

### BR-008: The Screen Header Is Loaded From the Menu Control File

**Rule:** At initialisation the report chains the shared menu control file (key 1) to
obtain the header text (school name / screen title) for the report header area.

Source: SGM734.rpg lines 27-29 (OPEN/CHAIN/CLOSE MENUCTL).

---

> **Entry-path note (S604):** The S604 menu option calls SGM734 directly, so the
> following driver rules (BR-009 to BR-012) describe the SBMPGM batch print driver path
> used by the S584 entry for the same report. They are retained for completeness; for the
> S604 direct entry the report runs in the menu's calling job and no background submission
> or driver confirmation occurs.

### BR-009: The Driver Runs the Report Synchronously When the Job Description Is INTERACT

**Rule:** When the submitting user's resolved job description is 'INTERACT', the driver
calls the report program directly in the current (interactive) job instead of submitting a
batch job.

Source: SBMPGM.CLP lines 40-43 (IF &JOBD *EQ 'INTERACT' CALL PGM(&NAME)).

---

### BR-010: The Driver Submits a Background Job Otherwise

**Rule:** Otherwise, the driver submits the report as a background job: it builds the
request data 'CALL SGM734' and submits it with the resolved job description, job queue,
and output queue, with the library list taken from the job description and the message
queue set to the workstation.

Source: SBMPGM.CLP lines 46-49 (SBMJOB JOB(&LDAD) JOBD(&JOBD) JOBQ(&JOBQ) OUTQ(&QUE) RQSDTA('CALL SGM734') INLLIBL(*JOBD) MSGQ(*WRKSTN)).

---

### BR-011: The Driver Resolves the Print Environment From the User's Setup

**Rule:** Before submitting, the driver reads the current user's job queue, job
description, and output queue via the shared job-resolution utility (GETQJ). An optional
job-queue override held in a user data area (positions 511-520 of the *LDA data area)
replaces the resolved queue when present. A job name override (positions 501-510) supplies
the job name; when absent, the program name (SGM734) is used.

Source: SBMPGM.CLP lines 28-35 (RTVDTAARA *LDA 501-10 and 511-10; CALL GETQJ; override logic).

---

### BR-012: Job Confirmation Is Shown After Submission

**Rule:** After submitting the background job, the driver displays the standard
background-job message screen for the submitted job (the job name resolved in BR-011).

Source: SBMPGM.CLP line 50 (CALL MSGJOBQ PARM(&LDAD)).

---

## 5. Process Flow

1. The user selects Print LMS Course Unit List from the menu. The S604 menu option calls
   SGM734 directly in the calling job. (S584 entry: the menu calls the SBMPGM driver,
   which reads the job name and job-queue override from the user data area, resolves the
   user's output queue, job description, and job queue via GETQJ, and then either runs
   SGM734 in the current job (INTERACT) or submits 'CALL SGM734' as a background job and
   shows the job message screen -- BR-009 to BR-012.)
2. SGM734 initialises: chains MENUCTL for the header text, fetches the current date via
   DATE10, and reads the submitting user ID.
3. SGM734 writes the report header, positions SLMCCT at the first record, and reads every
   record in order, writing one detail line per record (re-writing the header on every
   page overflow).
4. SGM734 writes the report footer and ends. The printed list appears on the user's
   output queue.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu option Print LMS Course Unit List selected] --> B[Menu calls SGM734 directly in the calling job]
  B --> I[SGM734 initialises: menu header text, current date, user ID]
  I --> J[Write report header]
  J --> K[Position LMS Course Unit register at first record]
  K --> L[Read next record]
  L --> M{More records}
  M -- Yes --> N[Write detail line, check page overflow, re-write header on new page]
  N --> L
  M -- No --> O[Write report footer and end]
```

> Note: for the S584 entry the flow between the menu and SGM734 is instead the SBMPGM
> driver path (user data area override, GETQJ resolution, INTERACT run or background
> submission, job message screen) as documented in BR-009 to BR-012.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| -- | (none) | No interactive input exists | This module has no screens and performs no input validation | -- |

---

## 7. Data Entities

### LMS Course Unit (SLMCCT)

**Purpose:** The only business data source. Each record is one LMS Course Unit: an ID, a
description, an abbreviation, the parent course unit reference, the LMS class type, and a
status. The report prints every record unfiltered.

| Business Field Name | Description |
|---|---|
| LMS Course Unit ID | 8-character unique identifier; the sort order of the report |
| Description | 33-character description of the unit |
| Abbreviation | 8-character abbreviation |
| Course Unit Reference | 8-character abbreviation of the parent course unit |
| LMS Class Type | 10-character class type code (printed as stored) |
| Status | 1-character status code (printed as stored) |

### Menu Control (MENUCTL)

**Purpose:** Shared screen header store. Chained once at report start for the header text.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SBMPGM | Batch print driver -- S584 entry only (Parameter 1 = SGM734); not in the S604 entry path | Available (CTLSRC; staged in _SUBPROGRAMS as a source template) |
| GETQJ | Resolve user output queue / job description / job queue (S584 driver path) | Available (CTLSRC) |
| MSGJOBQ | Background job message screen (S584 driver path) | Available (CTLSRC) |
| DATE10 | Current system date with century | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SLMCCT | Read (positioned at *LOVAL, sequential to EOF) | Entire register printed |
| MENUCTL | Read (chain) | Report header text |
| SGM734RP | Printer file (output) | Report layout; not staged -- layout not provable |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None. No CLP wrapper is staged and no SGM580/GETUSR call exists in SGM734 (nor in the staged driver template used by the S584 entry) |
| Access control | Enforced by the calling menu and IBM i object authority over SGM734 |
| Data access | Read-only on SLMCCT; the report writes only to the printer file |
| Job environment | S604: the report runs in the menu's calling job. S584 entry: the background job runs under the submitting user's profile, job description, job queue, and output queue resolved by the driver |

---

## 10. Error Messages

No error messages are defined in the staged SGM734 source. For the S604 direct entry, any
failure would be reported in the calling job's job log; for the S584 driver entry, a
background job failure would be reported through the job log and the job message screen.
The specific handling is "Unable to determine from source code" beyond the driver's
MSGJOBQ confirmation.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Report layout not staged | The staged RPG is missing its output specification section and the printer file SGM734RP is not staged. The exact printed columns, headings, and captions are "Unable to determine from source code." | BR-006 |
| No module-level auth call | Neither the staged entry point nor the report program calls an auth program. Confirm this is intentional for a print module; the menu and object authority are the only controls. | BR-001 |
| Unfiltered full register | The report always prints every LMS Course Unit, including inactive ones. There is no way to print only active units from this menu option. | BR-002 |
| Codes printed as-is | Class type and status are printed as stored codes with no text translation; a reader must know the code meanings. | BR-003 |
| Driver is a template in staging (S584 entry) | The staged SBMPGM member is the source template (with &NAME and other parameters); each menu option's generated driver behaves as documented in BR-009 to BR-012. The S604 entry does not use the driver. | BR-009, BR-010, BR-011 |

---

## 12. Considerations for Modernisation

1. **Stage the complete report source.** Include the output specification section and the
   SGM734RP printer file so the printed layout is documented and migratable.
2. **Add an optional filter.** Offer an active-only (or ID-range) variant, or a quick
   selection prompt, so users are not forced to print the whole register.
3. **Translate codes in the report.** Reuse the shared table lookup to print class type
   and status text alongside the codes.
4. **Document the auth decision.** Record whether the absence of an auth call is the
   intended control for print modules, or add a standard gate.
5. **Replace the fixed-format driver pattern.** A modern batch design would use a single
   configured report service with named parameters rather than per-option generated
   driver programs.

---

*End of SGM734 Business Rules Wiki (Business View v2.0)*
*Business rules traced to staged source: 01_SOURCE_FILE\SGM734_Print_LMS_Course_Unit_List\SGM734.rpg and 01_SOURCE_FILE\_SUBPROGRAMS\SBMPGM\SBMPGM.CLP (S584 driver path)*
*Provenance: copied+adapted from S584 set for S604 (direct menu call to SGM734)*
*Document standard: Business View v2 | December 2026*
