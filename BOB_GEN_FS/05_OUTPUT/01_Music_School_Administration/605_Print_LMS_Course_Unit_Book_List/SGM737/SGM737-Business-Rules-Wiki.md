# Print LMS Course Unit Book List
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Print LMS
Course Unit Book List module (SGM737, called directly from the S605 menu) in plain
business language. This S605 set was copied+adapted from the S585 set: the S585 menu
invoked the report through the SBMPGM batch print driver (Parameter 1 = SGM737), while
the S605 menu calls SGM737 directly. The report's selection and processing logic is
identical under both entry points. It is intended for business stakeholders, system analysts,
testers, and anyone planning migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine
from source code" indicate areas where the source does not provide sufficient evidence to
make a definitive claim.

This module has **no interactive screens**. The user selects the menu option and the list
is printed. It is the book-register counterpart of the Print LMS Course Unit List module
(SGM734, S584), but it is a separately staged report program with its own data source,
fields, and printer file; it must not be assumed to behave identically to SGM734.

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

The Print LMS Course Unit Book List module produces a printed listing of the **entire**
LMS Course Unit Book register. There is no selection screen and no filtering: the report
prints every book record in ID order, showing the LMS Course Unit ID, the resolved course
unit description, the start month, the book number, the blueprint, and the status of each
book.

The S605 menu option calls SGM737 directly in the submitting user's job. (The related
S585 menu option instead calls the shared batch print driver program SBMPGM, naming
SGM737 as the program to run; the driver resolves the submitting user's job description,
job queue, and output queue, and then runs SGM737 either synchronously (interactive job
description) or as a background batch job. BR-010 to BR-013 document that driver
behaviour; it does not occur on the S605 direct-call path.)

| Property | Value |
|---|---|
| Module Name | Print LMS Course Unit Book List |
| Module S No | S605 |
| Report Program | SGM737 |
| Entry Driver | None -- S605 menu calls SGM737 directly (S585 menu used SBMPGM, Parameter 1 = SGM737) |
| Screen File | None (no interactive screens) |
| Primary Database File | SLMCCBL1 -- LMS Course Unit Book report source (read-only) |
| Related Files | SLMCCT (LMS course unit register, description lookup) |
| Printer File | SGM737RP |
| Business Area | Music School Administration -- LMS |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu as "Print LMS Course
Unit Book List". The exact menu option number was not confirmed from source code. The menu
option calls SGM737 directly (the S585 menu option called the batch print driver SBMPGM
with SGM737 as the named program). No authentication program call exists in the staged
entry point; access is enforced by the calling menu and IBM i object authority.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Music School Administration menu area |
| 3 | Select the Print LMS Course Unit Book List option |
| 4 | SGM737 runs in the submitting user's job (S585 path: the driver resolves the user's print environment first, then runs or submits SGM737) |
| 5 | SGM737 prints the full LMS Course Unit Book list to the user's output queue |
| 6 | The user returns to the menu |

---

## 3. User Stories

Full stories are in `SGM737-User-Stories.md`. Summary:

- US-001: Print the full LMS Course Unit Book list from the menu
- US-002: Have the print job routed to my standard print environment
- US-003: See the job confirmation after submission

---

## 4. Business Rules

### BR-001: No CLP Wrapper and No In-Module Authentication Call

**Rule:** The staged entry point for this module contains no CL wrapper and no call to an
authorisation program. The S605 menu calls SGM737 directly (the S585 menu used the shared
driver SBMPGM, which in turn ran SGM737); no staged program performs a school user or
group check.

**Detail:** Access to the module is therefore enforced by the calling menu and by IBM i
object authority over SGM737 (and over the driver for the S585 entry). No SGM580/GETUSR
pattern is assumed because no such call exists in the staged source.

Source: staged SGM737_Print_LMS_Course_Unit_Book_List folder contains SGM737.rpg only (no CLP); SGM737.rpg contains no CALL to any auth program; S601-S765 instructions section 10.4.

---

### BR-002: The Listing Covers the Entire Book Register, Unfiltered

**Rule:** The report lists every record in the LMS Course Unit Book report source
(SLMCCBL1), in ascending order, with no selection screen and no status filter.

**Detail:** The report program positions the file at the lowest value (SETLL *LOVAL) and
reads sequentially to the end of file, printing one detail line per record.

Source: SGM737.rpg lines 44-62 (SETLL *LOVAL SLMCCBL1; READS loop to *IN55; WRITEDETAIL per record).

---

### BR-003: Each Detail Line Carries Six Book Attributes

**Rule:** Each printed line shows the LMS Course Unit ID, the course unit description, the
start month, the book number, the blueprint, and the status -- taken from the book record,
with the description resolved from the LMS Course Unit register.

**Detail:** The status and book codes are printed as stored; no code-to-text translation
is applied in the report program. The exact column layout, headings, and captions of the
printed lines are defined in the report's output specification, which is not present in
the staged source (see BR-007).

Source: SGM737.rpg lines 48-60 (copy of the book fields into WLBUSM, WLBMTH, WLBBKN, WLBBPD, WLBSTS, plus the resolved description).

---

### BR-004: The Description Is Resolved From the LMS Course Unit Register

**Rule:** For each book record, the report chains the LMS Course Unit register (SLMCCT)
with the book's LMS Course Unit ID to obtain the unit description for the line.

**Detail:** If the lookup fails, the description area of that line is left blank while the
rest of the line still prints.

Source: SGM737.rpg lines 55-56 (CHAIN SLMCCT by SLBUSM; load SLCDSC into WLCDSC only when the chain succeeds, i.e. not error 99).

---

### BR-005: The Report Header Is Written Before the Lines and on Every New Page

**Rule:** A report header is written before the first detail line, and again at the top of
every subsequent page (page-overflow re-write).

**Detail:** The overflow subroutine checks the page-end indicator after each detail line
and re-writes the header when a new page begins.

Source: SGM737.rpg line 43 (WRITEHEADER in PRTDTA), lines 35-39 (OVRFLW re-writes the header on overflow indicator 01).

---

### BR-006: A Report Footer Is Written at the End

**Rule:** A report footer is written after the last detail line.

Source: SGM737.rpg line 21 (WRITEFOOTER after PRTDTA).

---

### BR-007: The Report Layout Is Defined by the Printer File, Not Staged Here

**Rule:** The actual printed layout (header captions, column positions, footer text) is
defined by the output specifications of the report and the printer file SGM737RP. The
staged RPG references the output names WRITEHEADER, WRITEDETAIL, and WRITEFOOTER, but the
output specification section and the printer file definition are not staged in this module
folder.

**Detail:** The six values placed on each detail line are provable from the source
(BR-003); the visual layout is "Unable to determine from source code."

Source: SGM737.rpg references WRITEHEADER/WRITEDETAIL/WRITEFOOTER (lines 21, 37, 43, 61) with no O-spec section in the staged file; printer file SGM737RP not staged.

---

### BR-008: The Report Carries the Current Date and the User ID

**Rule:** The report initialisation fetches the current system date with century (via the
date utility DATE10) for use in the report, and the program reads the submitting user's
ID from the system display data structure (positions 254-263) for use in the report.

Source: SGM737.rpg lines 12-14 (USERID from SDS positions 254-263), lines 31-32 (INIT: CALL DATE10 into SCDATE).

---

### BR-009: The Report Header Text Is Loaded From the Menu Control File

**Rule:** At initialisation the report chains the shared menu control file (key 1, error
99 on failure) to obtain the header text (school name / screen title) for the report
header area.

Source: SGM737.rpg lines 28-30 (OPEN/CHAIN/CLOSE MENUCTL).

---

**Entry-point scope note:** BR-010 to BR-013 describe the SBMPGM batch print driver used
by the S585 menu entry (Parameter 1 = SGM737). The S605 menu calls SGM737 directly, so
these driver steps do not occur on the S605 path; the rules are retained because the same
report program is invoked through the driver from menu S585.

### BR-010: The Driver Runs the Report Synchronously When the Job Description Is INTERACT (S585 entry)

**Rule:** When the submitting user's resolved job description is 'INTERACT', the driver
calls the report program directly in the current (interactive) job instead of submitting a
batch job.

Source: SBMPGM.CLP (IF &JOBD *EQ 'INTERACT' CALL PGM(&NAME); &NAME = SGM737 for this module).

---

### BR-011: The Driver Submits a Background Job Otherwise

**Rule:** Otherwise, the driver submits the report as a background job: it builds the
request data 'CALL SGM737' and submits it with the resolved job description, job queue,
and output queue, with the library list taken from the job description and the message
queue set to the workstation.

Source: SBMPGM.CLP (SBMJOB ... RQSDTA('CALL SGM737') INLLIBL(*JOBD) MSGQ(*WRKSTN)).

---

### BR-012: The Driver Resolves the Print Environment From the User's Setup

**Rule:** Before submitting, the driver reads the job name (positions 501-510) and the
optional job-queue override (positions 511-520) from the user data area (*LDA), and
resolves the user's job queue, job description, and output queue via GETQJ. When the job
name is absent, the program name (SGM737) is used.

Source: SBMPGM.CLP (RTVDTAARA *LDA 501-10 and 511-10; CALL GETQJ; override logic).

---

### BR-013: Job Confirmation Is Shown After Submission

**Rule:** After submitting the background job, the driver displays the standard
background-job message screen for the resolved job name.

Source: SBMPGM.CLP (CALL MSGJOBQ with the resolved job name).

---

### BR-014: The Report Uses a Book Report File, Not the Interactive Register Directly

**Rule:** The report reads the book data from the keyed report source SLMCCBL1, not from
the physical register SLMCCB used by the interactive enquiry module (SGM735).

**Detail:** The "L1" naming indicates a keyed (likely logical) file over the book
register; whether it applies any selection or ordering beyond the base register is
"Unable to determine from source code" (the file definition is not staged). This
distinction matters for migration: the printed population is whatever SLMCCBL1 exposes.

Source: SGM737.rpg line 9 (FSLMCCBL1 IF E K DISK); SGM737RP and the SLMCCBL1 definition not staged.

---

## 5. Process Flow

1. The user selects Print LMS Course Unit Book List from the menu. The S605 menu calls
   SGM737 directly.
   (S585 entry: the menu calls the batch print driver SBMPGM naming SGM737. SBMPGM reads
   the job name and job-queue override from the user data area (defaults to the program
   name), resolves the user's output queue, job description, and job queue via GETQJ, and
   applies any override. If the resolved job description is INTERACT, SBMPGM runs SGM737
   directly in the current job; otherwise it submits 'CALL SGM737' as a background job
   with the resolved environment, then shows the job message screen.)
2. SGM737 initialises: chains MENUCTL for the header text, fetches the current date via
   DATE10, and reads the submitting user ID.
3. SGM737 writes the report header, positions SLMCCBL1 at the first record, and reads
   every record in order, writing one detail line per record (re-writing the header on
   every page overflow). For each record the course unit description is resolved from
   SLMCCT; a failed lookup leaves the description blank.
4. SGM737 writes the report footer and ends. The printed list appears on the user's
   output queue.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu option Print LMS Course Unit Book List selected] --> B[S605 menu calls SGM737 directly]
  B -.-> S[S585 entry: menu calls SBMPGM driver naming SGM737]
  S --> C[Read job name and job queue override from user data area]
  C --> D[Resolve user output queue, job description, job queue via GETQJ]
  D --> E{Job description is INTERACT}
  E -- Yes --> F[Run SGM737 synchronously in the current job]
  E -- No --> G[Submit CALL SGM737 as background job to the resolved job queue]
  G --> H[Show background job message screen]
  B --> I[SGM737 initialises: menu header text, current date, user ID]
  F --> I
  G --> I
  I --> J[Write report header]
  J --> K[Position LMS Course Unit Book report file at first record]
  K --> L[Read next book record]
  L --> M{More records}
  M -- Yes --> N[Resolve course unit description from LMS Course Unit register]
  N --> O[Write detail line, check page overflow, re-write header on new page]
  O --> L
  M -- No --> P[Write report footer and end]
```

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| -- | (none) | No interactive input exists | This module has no screens and performs no input validation | -- |

---

## 7. Data Entities

### LMS Course Unit Book (SLMCCBL1)

**Purpose:** The report source for the book register. Each record is one book entry for an
LMS course unit: a start month, a book number, a blueprint, and a status. The report
prints every record unfiltered. The definition is not staged; the fields are listed from
the staged RPG usage. The "L1" naming indicates a keyed report/logical file over the book
register (the interactive module SGM735 uses the physical register SLMCCB directly).

| Business Field Name | Description |
|---|---|
| LMS Course Unit ID | 8-character LMS course unit identifier; the sort order of the report |
| Start Month | 2-digit month the book applies from |
| Book Number | 2-character book identifier |
| Blueprint | 40-character free-text description of the book material |
| Status | 1-character status code (printed as stored) |

### LMS Course Unit (SLMCCT)

**Purpose:** The register of LMS course units. Chained read-only by each book record's
LMS Course Unit ID to resolve the Description column; a failed lookup leaves it blank.

| Business Field Name | Description |
|---|---|
| LMS Course Unit ID | 8-character key used for the lookup |
| Description | 33-character description shown on the printed line |

### Menu Control (MENUCTL)

**Purpose:** Shared screen header store. Chained once at report start for the header text.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SBMPGM | Batch print driver (S585 menu entry point, Parameter 1 = SGM737; not in the S605 entry path) | Available (CTLSRC; staged in _SUBPROGRAMS as a source template) |
| GETQJ | Resolve user output queue / job description / job queue | Available (CTLSRC) |
| MSGJOBQ | Background job message screen | Available (CTLSRC) |
| DATE10 | Current system date with century | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SLMCCBL1 | Read (positioned at *LOVAL, sequential to EOF) | Book report source; entire population printed |
| SLMCCT | Read (chain) | Course unit description for each line |
| MENUCTL | Read (chain) | Report header text |
| SGM737RP | Printer file (output) | Report layout; not staged -- layout not provable |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None. No CLP wrapper is staged and no SGM580/GETUSR call exists in SGM737 or in the staged driver logic (S585 entry) |
| Access control | Enforced by the calling menu and IBM i object authority over SGM737 (and over the driver for the S585 entry) |
| Data access | Read-only on SLMCCBL1, SLMCCT, and MENUCTL; the report writes only to the printer file |
| Job environment | S605: the report runs in the submitting user's job. S585: the background job runs under the submitting user's profile, job description, job queue, and output queue resolved by the driver |

---

## 10. Error Messages

No error messages are defined in the staged SGM737 source. On the S585 driver path a
background job failure would be reported through the job log and the driver's job message
screen; the specific handling is "Unable to determine from source code" beyond the
driver's MSGJOBQ confirmation. On the S605 direct path any report failure is reported
through the calling job's log.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Report layout not staged | The staged RPG is missing its output specification section and the printer file SGM737RP is not staged. The exact printed columns, headings, and captions are "Unable to determine from source code." | BR-007 |
| Book report file not staged | SLMCCBL1 (the report's data source) is not defined in the staged source. Its key structure, and whether it filters or orders differently from the physical register SLMCCB, are "Unable to determine from source code." The printed population may differ from what the interactive enquiry shows. | BR-014 |
| No module-level auth call | Neither the staged entry point nor the report program calls an auth program. Confirm this is intentional for a print module; the menu and object authority are the only controls. | BR-001 |
| Unfiltered full register | The report always prints every book record, including inactive ones. There is no way to print only active books from this menu option. | BR-002 |
| Codes printed as-is | Status is printed as a stored code with no text translation; a reader must know the code meanings. | BR-003 |
| Description may print blank | If a book's LMS Course Unit has no record in SLMCCT, the line prints with a blank description; there is no flag or marker. | BR-004 |

---

## 12. Considerations for Modernisation

1. **Stage the complete report source.** Include the output specification section and the
   SGM737RP printer file (and the SLMCCBL1 definition) so the printed layout and the exact
   population are documented and migratable.
2. **Add an optional filter.** Offer an active-only (or ID-range) variant, or a quick
   selection prompt, so users are not forced to print the whole register.
3. **Translate codes in the report.** Reuse the shared table lookup to print status text
   alongside the code.
4. **Document the auth decision.** Record whether the absence of an auth call is the
   intended control for print modules, or add a standard gate.
5. **Replace the fixed-format driver pattern.** A modern batch design would use a single
   configured report service with named parameters rather than per-option generated
   driver programs.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Original document set for menu S585 (SBMPGM driver entry) |
| 2.1 | December 2026 | Copied+adapted from S585 set for menu S605; S-No metadata updated to S605; entry-point difference documented (S605 menu calls SGM737 directly; S585 menu used the SBMPGM driver, Parameter 1 = SGM737); report selection and processing logic unchanged |

---

*End of SGM737 Business Rules Wiki (Business View v2.1)*
*Business rules traced to staged source: 01_SOURCE_FILE\SGM737_Print_LMS_Course_Unit_Book_List\SGM737.rpg and 01_SOURCE_FILE\_SUBPROGRAMS\SBMPGM\SBMPGM.CLP (S585 driver entry)*
*Document standard: Business View v2 | December 2026*
