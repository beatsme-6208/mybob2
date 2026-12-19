# LMS Course Unit Book Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the LMS Course
Unit Book Enquiry module (SGM735) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation
work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make
a definitive claim.

**DDS screen references:** SCRN1 (search + subfile control), SCRN2 (subfile rows), SCRN3
(command key line), SCRN4 (detail) -- confirmed from staged read of SGM735FM.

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

The LMS Course Unit Book Enquiry module allows users to look up the register of LMS Course
Unit Book records. Each record links a LMS course unit (identified by its LMS Course Unit
ID) to a book entry: a book number, a blueprint description, a start month, and a status
(active or inactive), plus audit information (last updated by, date and time). Users can
start at any LMS Course Unit ID, filter by status, page through the listing, and open a
detail screen that shows the linked course unit description, the book fields, the
translated status text, and the last update information.

The module also runs in a second, selection mode when called from an LMS Course Unit Book
maintenance program: the caller passes a non-'I' mode flag, the X selection key becomes
available, and selecting a row returns the chosen LMS Course Unit ID and book number back
to the calling program.

| Property | Value |
|---|---|
| Module Name | LMS Course Unit Book Enquiry |
| Module S No | S582 |
| Primary Program | SGM735 |
| Controller | SGM735CL |
| Screen File | SGM735FM |
| DDS Record Formats | SCRN1 (search + subfile control), SCRN2 (subfile rows), SCRN3 (command keys), SCRN4 (detail) |
| Primary Database File | SLMCCB -- LMS Course Unit Book register |
| Related Files | SLMCCT (LMS course unit register, for descriptions), SCHUSR (school user names), MENUCTL (screen header) |
| Business Area | Music School Administration -- LMS |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu as "LMS Course Unit
Book Enquiry". The exact menu option number was not confirmed from source code. The CL
wrapper (SGM735CL) performs no authentication call of its own; access is controlled by the
calling menu and IBM i object authority.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Music School Administration menu area |
| 3 | Select the LMS Course Unit Book Enquiry option |
| 4 | The CL wrapper passes blank search fields and the enquiry mode flag to SGM735 |
| 5 | The search and listing screen (SCRN1) opens with the Status field defaulted to Active |

---

## 3. User Stories

Full stories are in `SGM735-User-Stories.md`. Summary:

- US-001: Access the module from the menu
- US-002: Search and page through LMS Course Unit Book records
- US-003: Filter the listing by Active / Inactive / All
- US-004: View the full detail of an LMS Course Unit Book record
- US-005: Select a book record for a calling maintenance program (selection mode)

---

## 4. Business Rules

### BR-001: No In-Module Authentication Call

**Rule:** The CL wrapper SGM735CL contains no call to an authorisation program. Neither
SGM580 (school user check) nor any group/user check is performed inside this module.

**Detail:** SGM735CL declares the LMS Course Unit ID, book number, and mode flag
parameters and calls SGM735 directly. Access to the module is therefore enforced by the
calling menu and by IBM i object authority over the SGM735CL object.

Source: SGM735CL.CLP lines 1-12 (no SGM580/GETUSR call); S501-S600 instructions section 10.4.

---

### BR-002: Two Operating Modes -- Enquiry and Selection

**Rule:** The module operates in enquiry mode when the mode flag is 'I', and in selection
mode when the mode flag is any other value.

**Detail:** The CL wrapper used by the menu passes 'I' (enquiry). A calling maintenance
program calls SGM735 directly with a non-'I' flag; the RPG comment identifies this as the
"called by mtd program" case. In selection mode the X selection key is lit on the command
key line and selecting a row returns the chosen LMS Course Unit ID and book number to the
caller and exits.

**Business Impact:**
- From the menu the user can only view; nothing is returned.
- A maintenance program can reuse this same screen as a pick-list for LMS Course Unit Book records.

Source: SGM735.RPG lines 20-53 (mode flag handling); SGM735FM.DSPF line 92 (X key lit under maintenance indicator).

---

### BR-003: Status Filter Defaults to Active

**Rule:** When the screen opens, the Status field is preset to 'A' (Active), so the listing
shows active LMS Course Unit Book records by default.

**Detail:** The user may change the field to 'I' (Inactive) or leave it blank for all
records. The screen labels the options "(A-Active/I-Inactive/Blank For All-)". Changing
the value re-runs the search and reloads the listing.

Source: SGM735.RPG line 28 (MOVEL 'A' ZSTS); SGM735FM.DSPF lines 74-78; SGM735.RPG lines 134-137 (status filter).

---

### BR-004: Search Starts at the Entered LMS Course Unit ID and Lists Onward

**Rule:** The listing is a key-positioned browse on the LMS Course Unit ID: it starts at
the ID the user typed (or at the very first record if the ID field is blank) and lists
every matching record from that point onward.

**Detail:** There is no "less than" or "equals only" behaviour. Entering a blank ID lists
the whole register from the first record. Records are shown 15 per page and the user pages
with the roll keys.

Source: SGM735.RPG line 119 (SETLL SLMCCB from entered ID); SGM735.RPG lines 127-164 (page loading); SGM735FM.DSPF lines 28-29 (SFLSIZ 15 / SFLPAG 14).

---

### BR-005: Each Row Shows the Linked Course Unit Description

**Rule:** The Description column on each listing row is not stored on the book record. It
is resolved by looking up the LMS Course Unit register (SLMCCT) with the LMS Course Unit
ID on the row.

**Detail:** If the lookup fails, the description area of that row is left blank while the
rest of the row still displays.

Source: SGM735.RPG lines 151-152 (chain SLMCCT by row LMS Course Unit ID; load description on success).

---

### BR-006: Book Records Carry Number, Blueprint, Start Month, and Status

**Rule:** Each LMS Course Unit Book record shows a book number (2 digits), a blueprint
description (up to 40 characters), a start month (2 digits), and a status.

**Detail:** The start month and book number together identify the book entry for a course
unit; the blueprint is the free-text description of the book material.

Source: SGM735.RPG lines 139-150 (row field loading); SGM735FM.DSPF lines 18-23 (row columns Mth, Book#, Blue Print, Status).

---

### BR-007: Detail Screen Resolves the Course Unit Description

**Rule:** The detail screen shows the course unit description by looking up the LMS Course
Unit register with the LMS Course Unit ID from the selected row.

**Detail:** If the lookup fails, the description area remains blank but the rest of the
detail still displays.

Source: SGM735.RPG lines 181-182 (chain SLMCCT; load description on success).

---

### BR-008: The Detail Must Match the Exact Row

**Rule:** When the detail screen opens, the program re-positions the register at the row's
LMS Course Unit ID and advances through the records until it finds the one that matches
all four row fields: the blueprint, the status, the start month, and the book number. The
detail is built only from that exact record.

**Detail:** Because several book records can share the same LMS Course Unit ID, matching on
all four fields guarantees the detail corresponds to the row the user marked.

Source: SGM735.RPG lines 170-177 (SETLL by LMS Course Unit ID, then READE matching blueprint, status, start month, book number).

---

### BR-009: Status Code Is Translated to Text

**Rule:** The status code on the detail screen is converted to human-readable text using
the shared table lookup utility.

**Detail:** The status is translated from table partition SZSTSF. If a code has no matching
table entry, the text area stays blank instead of showing the raw code.

Source: SGM735.RPG lines 188-200 (status via table lookup, partition SZSTSF).

---

### BR-010: Last-Updated-By Name Resolved From the School User Register

**Rule:** The "Last Updated By" name on the detail screen is looked up in the school user
register using the user number stored on the book record.

**Detail:** If the user number no longer exists in the register, the name area is left
blank. The detail still shows the numeric user number and the date and time.

Source: SGM735.RPG lines 211-213 (chain school user register; load name only when found).

---

### BR-011: Last-Updated Date Stored Year-First, Displayed Day-First

**Rule:** The last updated date is stored internally as an 8-digit numeric value in
year-month-day order and displayed on the detail screen as a day/month/year date.

Source: SGM735.RPG lines 203-207 (date format conversion YMD to DMY before display).

---

### BR-012: The Module Is Read-Only

**Rule:** This module never creates, updates, or deletes any database record. It reads the
LMS Course Unit Book register, the LMS Course Unit register, the school user register, and
the menu control file only.

Source: SGM735.RPG file specifications (all F-specs are read-oriented; no write/update/delete operations anywhere in the source).

---

### BR-013: Invalid Selection Marks Are Silently Cleared

**Rule:** On the listing, only 'I' (enquiry mode) or 'X' (selection mode) in the Sel column
has an effect. Any other value is cleared from the row and the listing is re-displayed,
with no error message.

Source: SGM735.RPG lines 93-100 (SEL neither X nor I nor blank, in enquiry mode, is blanked and the subfile updated).

---

### BR-014: Detail Screen Returns to the Same Listing

**Rule:** From the detail screen (SCRN4), Cmd01 returns to the listing screen with the
search position and subfile contents preserved. The selection mark on the viewed row has
already been cleared when the detail was opened.

Source: SGM735.RPG lines 82-86 (selection mark blanked before detail), lines 101-104 (return to listing screen after processing).

---

### BR-015: Screen Header Text Comes From the Menu Control File

**Rule:** The school name and screen title areas in the screen header are retrieved from
the shared menu control file at program start, before any screen is shown.

Source: SGM735.RPG lines 31-34 (open, chain key 1, close menu control file).

---

## 5. Process Flow

1. The user selects LMS Course Unit Book Enquiry from the menu; SGM735CL passes a blank
   LMS Course Unit ID, a zero book number, and the mode flag 'I' to SGM735.
2. SGM735 reads the screen header from the menu control file, obtains the current system
   date, and sets the operating mode from the flag ('I' means enquiry mode).
3. The search position is set to the entered LMS Course Unit ID (first record if blank)
   and one page of matching records is loaded into the subfile. Records are filtered by
   the status selection: Active by default, Inactive, or all when blank. The course unit
   description for each row is resolved from the LMS Course Unit register.
4. The listing screen shows up to 15 rows: Sel, LMS Course Unit ID, Description, Start
   Month, Book#, Blue Print, Status.
5. The user can:
   - Cmd01: end the module.
   - Change the ID or Status and re-enter: the listing is re-loaded from the new position.
   - Mark a row 'I' and enter (enquiry mode): the detail screen opens for that exact book
     record.
   - Mark a row 'X' and enter (selection mode only): the module returns the selected LMS
     Course Unit ID and book number to the calling maintenance program and ends.
6. The detail screen shows: LMS Course Unit ID, course unit description, book number,
   start month, blueprint, status and its text, last updated by (number and name), last
   updated date and time.
7. Cmd01 on the detail returns to the listing with the search position preserved.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu option LMS Course Unit Book Enquiry selected] --> B[SGM735CL passes blank ID, zero book number and mode flag to SGM735]
  B --> C{Mode flag is I for enquiry}
  C -- Yes --> D[Enquiry mode: I selection key only]
  C -- No --> E[Selection mode: X selection key also enabled]
  D --> F[Load screen header from menu control file]
  E --> F
  F --> G[Position LMS Course Unit Book register at entered ID]
  G --> H[Load one page of records into subfile, filtered by status, with course unit description]
  H --> I[Listing screen displayed]
  I --> J{User action}
  J -- Cmd01 End --> K[Exit module]
  J -- New ID or status and Enter --> H
  J -- I on a row in enquiry mode --> L[Detail screen: exact row match, course unit description, book fields, status, last updated info]
  J -- X on a row in selection mode --> M[Return selected LMS Course Unit ID and book number to caller and exit]
  L --> I
```

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Sel column | Must be I, X (selection mode only), or blank | Any other value is silently cleared and the listing re-displayed |
| V-002 | SCRN1 | Status field | A, I, or blank (blank means all) | Other values cause the status filter to exclude every record, so the listing appears empty |
| V-003 | SCRN1 | LMS Course Unit ID | Free entry; blank is valid | Blank seeks to the first record; no existence check is performed |

---

## 7. Data Entities

### LMS Course Unit Book (SLMCCB)

**Purpose:** The central read-only register of this module. Each record is one book entry
for a LMS course unit: a book number, a blueprint, a start month, a status, and audit
fields.

| Business Field Name | Description | Rule |
|---|---|---|
| LMS Course Unit ID | 8-character LMS course unit identifier | Search key; part of the row key; displayed in row and detail |
| Start Month | 2-digit month (numeric) | Part of the row identity; shown in listing and detail |
| Book Number | 2-character book identifier | Part of the row identity; shown in listing and detail; returned to caller in selection mode |
| Blueprint | 40-character free-text description of the book | Shown in listing row and detail |
| Status | 1-character status (A active / I inactive) | Filter field; translated via table partition SZSTSF |
| Last Updated Date | Date of the most recent update (stored year-first) | Displayed day-first on the detail |
| Last Updated Time | Time of the most recent update | Displayed on the detail |
| Last Updated By | School user number of the last updater | Name resolved from the school user register |

### LMS Course Unit (SLMCCT)

**Purpose:** The register of LMS Course Unit links. Used read-only here to resolve the
Description column on the listing rows and on the detail screen from the LMS Course Unit
ID.

| Business Field Name | Description |
|---|---|
| LMS Course Unit ID | 8-character key used for the lookup |
| Description | 33-character description shown in the Description column |

### School User (SCHUSR)

**Purpose:** Register of school users. Used read-only to resolve the last-updated-by user
number into a display name on the detail screen.

| Business Field Name | Description |
|---|---|
| User Number | 5-digit key |
| User Name | Display name shown as Last Updated By |

### Menu Control (MENUCTL)

**Purpose:** Shared screen header store. Chained once at start for the header text.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DAT508 | Retrieve screen system date | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY to YMD, YMD to DMY) | Available (CTLSRC) |
| TBLF04 | Shared table value-to-description lookup | Available (MMSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SLMCCB | Read (positioned and sequential) | Primary register; no updates |
| SLMCCT | Read (chain) | Course unit description for rows and detail |
| SCHUSR | Read (chain) | Last-updated-by name on detail |
| MENUCTL | Read (chain) | Screen header text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged entry point. SGM735CL makes no SGM580 or GETUSR call |
| Access control | Enforced by the calling menu and IBM i object authority over SGM735CL |
| Data access | Read-only throughout; no database writes are possible from this module |
| Selection mode | The same screens can be driven by a calling maintenance program with a non-'I' mode flag; that program is the authority boundary in that case |

---

## 10. Error Messages

The module defines no error message table. There are no user-facing error messages in the
staged source; invalid input is handled by re-displaying the listing with the offending
value cleared.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No module-level auth call | The CL wrapper does not call SGM580 or GETUSR. Anyone with object use authority on SGM735CL who can reach the menu can use the module. Confirm this is intentional against the house pattern used by most enquiry CLPs. | BR-001 |
| Blank status = unfiltered listing | Leaving Status blank lists active and inactive book records together; business users may not expect this. | BR-003 |
| No ID existence check | Typing a non-existent LMS Course Unit ID silently lists from the first record at or after it; there is no "not found" message. | BR-004 |
| Duplicate rows share an ID | Several book records can share one LMS Course Unit ID, so the detail must match all four row fields to be sure it shows the right record. A future redesign that drops any one of these fields from the row would break that guarantee. | BR-008 |
| Translation gaps show blanks | If a status code has no entry in the shared table partition, the detail shows blank text instead of the code, which can be misread as "no value". | BR-009 |
| Detail silently skipped when no match | If no register record matches the four row fields when the detail opens, no detail screen is shown and no message is displayed. | BR-008 |

---

## 12. Considerations for Modernisation

1. **Add a standard auth gate or document the exemption.** Most CLP wrappers in this
   system call SGM580. Either add the gate to SGM735CL or formally record that the menu
   plus object authority is the intended control.
2. **Add a not-found message.** When the entered ID matches nothing, show an explicit
   message instead of silently re-listing from the first record.
3. **Make the book identity explicit.** Store and display a single business key (or a
   clearly labelled combination of start month + book number) so the "which book did I
   just view" question is answered by design rather than by a four-field match.
4. **Centralise code translation.** Status text depends on shared table partitions
   (SZSTSF); a modern UI should load these as pick-lists and fall back to showing the raw
   code when no text exists.
5. **Keep selection mode as a reusable pick-list.** The enquiry/selection dual mode is a
   useful pattern; a modern design would expose it as a standard "lookup" service used by
   the maintenance programs.

---

*End of SGM735 Business Rules Wiki (Business View v2.0)*
*Business rules traced to staged source: 01_SOURCE_FILE\SGM735CL_LMS_Course_Unit_Book_Enquiry\ (SGM735.RPG, SGM735CL.CLP, SGM735FM.DSPF)*
*Document standard: Business View v2 | December 2026*
