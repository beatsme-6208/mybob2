# LMS Course Unit ID Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the LMS Course
Unit ID Enquiry module (SGM733) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make a
definitive claim.

**DDS screen references:** SCRN1 (search + listing), SCRN2 (subfile rows), SCRN3 (command
key line), SCRN4 (detail) -- confirmed from staged read of SGM733FM.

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

The LMS Course Unit ID Enquiry module allows users to look up the register of LMS Course
Unit IDs. Each LMS Course Unit links one Yamaha course unit (identified by an abbreviation)
to an LMS class type, carries a status (active or inactive), and holds audit information
(last updated by, date and time). Users can start at any ID, filter by status, page through
the listing, and open a detail screen that shows the linked course unit description and the
translated class type and status text.

The module also runs in a second, selection mode when called from an LMS Course Unit
maintenance program: the caller passes a non-'I' mode flag, the X selection key becomes
available, and selecting a row returns the chosen LMS Course Unit ID back to the calling
program.

| Property | Value |
|---|---|
| Module Name | LMS Course Unit ID Enquiry |
| Module S No | S581 |
| Primary Program | SGM733 |
| Controller | SGM733CL |
| Screen File | SGM733FM |
| DDS Record Formats | SCRN1 (search + subfile control), SCRN2 (subfile rows), SCRN3 (command keys), SCRN4 (detail) |
| Primary Database File | SLMCCT -- LMS Course Unit register |
| Related Files | SGMCCUL1 (course unit master), SCHUSR (school user names), MENUCTL (screen header) |
| Business Area | Music School Administration -- LMS |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu as "LMS Course Unit ID
Enquiry". The exact menu option number was not confirmed from source code. The CL wrapper
(SGM733CL) performs no authentication call of its own; access is controlled by the calling
menu and IBM i object authority.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Music School Administration menu area |
| 3 | Select the LMS Course Unit ID Enquiry option |
| 4 | The CL wrapper passes a blank LMS Course Unit ID and the enquiry mode flag to SGM733 |
| 5 | The search and listing screen (SCRN1) opens with the Status field defaulted to Active |

---

## 3. User Stories

Full stories are in `SGM733-User-Stories.md`. Summary:

- US-001: Access the module from the menu
- US-002: Search and page through LMS Course Unit IDs
- US-003: Filter the listing by Active / Inactive / All
- US-004: View the full detail of an LMS Course Unit
- US-005: Select an LMS Course Unit ID for a calling maintenance program (selection mode)

---

## 4. Business Rules

### BR-001: No In-Module Authentication Call

**Rule:** The CL wrapper SGM733CL contains no call to an authorisation program. Neither
SGM580 (school user check) nor any group/user check is performed inside this module.

**Detail:** SGM733CL declares the LMS Course Unit ID and mode flag parameters and calls
SGM733 directly. Access to the module is therefore enforced by the calling menu and by IBM
i object authority over the SGM733CL object.

**Business Impact:**
- Only users who can reach the menu option (and have use authority on SGM733CL) can run this module.
- There is no second, module-level security gate.

Source: SGM733CL.CLP lines 1-11 (no SGM580/GETUSR call); S501-S600 instructions section 10.4.

---

### BR-002: Two Operating Modes -- Enquiry and Selection

**Rule:** The module operates in enquiry mode when the mode flag is 'I', and in selection
mode when the mode flag is any other value.

**Detail:** The CL wrapper used by the menu passes 'I' (enquiry). A calling maintenance
program calls SGM733 directly with a non-'I' flag; the RPG comment identifies this as the
"called by mtd program" case. In selection mode the X selection key is lit on the command
key line and selecting a row returns the selected LMS Course Unit ID to the caller and
exits.

**Business Impact:**
- From the menu the user can only view; nothing is returned.
- A maintenance program can reuse this same screen as a pick-list for LMS Course Unit IDs.

Source: SGM733.RPG lines 20-52 (mode flag handling); SGM733FM.DSPF line 93 (X key lit under maintenance indicator).

---

### BR-003: Status Filter Defaults to Active

**Rule:** When the screen opens, the Status field is preset to 'A' (Active), so the listing
shows active LMS Course Units by default.

**Detail:** The user may change the field to 'I' (Inactive) or leave it blank for all
records. The screen labels the options "(A-Active/I-Inactive/Blank For All-)". Changing
the value re-runs the search and reloads the listing.

Source: SGM733.RPG line 27 (MOVEL 'A' ZSTS); SGM733FM.DSPF lines 75-79; SGM733.RPG lines 132-135 (status filter).

---

### BR-004: Search Starts at the Entered ID and Lists Onward

**Rule:** The listing is a key-positioned browse: it starts at the LMS Course Unit ID the
user typed (or at the very first record if the ID field is blank) and lists every matching
record from that point onward.

**Detail:** There is no "less than" or "equals only" behaviour. Typing an ID lists that ID
plus all higher IDs. Entering a blank ID lists the whole register from the first record.
Records are shown 15 per page and the user pages with the roll keys.

Source: SGM733.RPG line 117 (SETLL SLMCCT from entered ID); SGM733.RPG lines 125-160 (page loading); SGM733FM.DSPF lines 29-30 (SFLSIZ 15 / SFLPAG 14).

---

### BR-005: Detail Screen Resolves the Parent Course Unit

**Rule:** The detail screen shows the course unit description and unit number by looking up
the course unit master with the abbreviation stored on the LMS Course Unit record.

**Detail:** If the course unit master lookup fails, the description and unit number areas
remain blank but the rest of the detail still displays.

Source: SGM733.RPG lines 176-178 (chain course unit master by abbreviation, load description and unit number on success).

---

### BR-006: Class Type and Status Codes Are Translated to Text

**Rule:** The LMS class type code and the status code are converted to human-readable text
using the shared table lookup utility.

**Detail:** The class type is translated from table partition SLCCTY and the status from
table partition SZSTSF. If a code has no matching table entry, the text area stays blank
instead of showing the raw code.

Source: SGM733.RPG lines 180-191 (class type via table lookup, partition SLCCTY); lines 193-205 (status via table lookup, partition SZSTSF).

---

### BR-007: Last-Updated-By Name Resolved From the School User Register

**Rule:** The "Last Updated By" name on the detail screen is looked up in the school user
register using the user number stored on the LMS Course Unit record.

**Detail:** If the user number no longer exists in the register, the name area is left
blank. The detail still shows the numeric user number and the date and time.

Source: SGM733.RPG lines 216-218 (chain school user register; load name only when found).

---

### BR-008: Last-Updated Date Stored Year-First, Displayed Day-First

**Rule:** The last updated date is stored internally as an 8-digit numeric value in
year-month-day order and displayed on the detail screen as a day/month/year date.

Source: SGM733.RPG lines 208-212 (date format conversion YMD to DMY before display).

---

### BR-009: The Module Is Read-Only

**Rule:** This module never creates, updates, or deletes any database record. It reads the
LMS Course Unit register, the course unit master, the school user register and the menu
control file only.

Source: SGM733.RPG file specifications (all F-specs are read-oriented; no write/update/delete operations anywhere in the source).

---

### BR-010: Invalid Selection Marks Are Silently Cleared

**Rule:** On the listing, only 'I' (enquiry mode) or 'X' (selection mode) in the Sel column
has an effect. Any other value is cleared from the row and the listing is re-displayed,
with no error message.

Source: SGM733.RPG lines 92-99 (SEL neither X nor I nor blank, in enquiry mode, is blanked and the subfile updated).

---

### BR-011: Detail Screen Returns to the Same Listing

**Rule:** From the detail screen (SCRN4), Cmd01 returns to the listing screen with the
search position and subfile contents preserved. The selection mark on the viewed row has
already been cleared when the detail was opened.

Source: SGM733.RPG lines 82-85 (selection mark blanked before detail), lines 98-103 (return to listing screen after processing).

---

### BR-012: Screen Header Text Comes From the Menu Control File

**Rule:** The school name and screen title areas in the screen header are retrieved from
the shared menu control file at program start, before any screen is shown.

Source: SGM733.RPG lines 31-33 (open, chain key 1, close menu control file).

---

## 5. Process Flow

1. The user selects LMS Course Unit ID Enquiry from the menu; SGM733CL passes a blank LMS
   Course Unit ID and the mode flag 'I' to SGM733.
2. SGM733 reads the screen header from the menu control file, obtains the current system
   date, and sets the operating mode from the flag ('I' means enquiry mode).
3. The search position is set to the entered LMS Course Unit ID (first record if blank) and
   one page of matching records is loaded into the subfile. Records are filtered by the
   status selection: Active by default, Inactive, or all when blank.
4. The listing screen shows up to 15 rows: Sel, ID, Description, Abbreviation, Course Unit,
   Class Type, Status.
5. The user can:
   - Cmd01: end the module.
   - Change the ID or Status and re-enter: the listing is re-loaded from the new position.
   - Mark a row 'I' and enter (enquiry mode): the detail screen opens for that unit.
   - Mark a row 'X' and enter (selection mode only): the module returns the selected LMS
     Course Unit ID to the calling maintenance program and ends.
6. The detail screen shows: Course Unit ID, description, abbreviation, course unit, course
   unit number, LMS class type and its text, status and its text, last updated by
   (number and name), last updated date and time.
7. Cmd01 on the detail returns to the listing with the search position preserved.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu option LMS Course Unit ID Enquiry selected] --> B[SGM733CL passes blank ID and mode flag to SGM733]
  B --> C{Mode flag is I for enquiry}
  C -- Yes --> D[Enquiry mode: I selection key only]
  C -- No --> E[Selection mode: X selection key also enabled]
  D --> F[Load screen header from menu control file]
  E --> F
  F --> G[Position LMS Course Unit register at entered ID]
  G --> H[Load one page of records into subfile, filtered by status]
  H --> I[Listing screen displayed]
  I --> J{User action}
  J -- Cmd01 End --> K[Exit module]
  J -- New ID or status and Enter --> H
  J -- I on a row in enquiry mode --> L[Detail screen: unit ID, description, course unit, class type, status, last updated info]
  J -- X on a row in selection mode --> M[Return selected LMS Course Unit ID to caller and exit]
  L --> I
```

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Sel column | Must be I, X (selection mode only), or blank | Any other value is silently cleared and the listing re-displayed |
| V-002 | SCRN1 | Status field | A, I, or blank (blank means all) | Other values cause the status filter to exclude every record (no matching status), so the listing appears empty |
| V-003 | SCRN1 | LMS Course Unit ID | Free entry; blank is valid | Blank seeks to the first record; no existence check is performed |

---

## 7. Data Entities

### LMS Course Unit (SLMCCT)

**Purpose:** The central read-only register of this module. Each record is one LMS Course
Unit link: an ID, a description, an abbreviation, the parent course unit reference, the LMS
class type, a status, and audit fields.

| Business Field Name | Description | Rule |
|---|---|---|
| LMS Course Unit ID | 8-character unique identifier | Search key; displayed in row and detail |
| Description | 33-character description of the unit | Shown in listing row and detail |
| Abbreviation | 8-character abbreviation | Shown in listing row and detail |
| Course Unit Reference | 8-character abbreviation of the parent course unit | Used to resolve description and unit number on the detail screen |
| LMS Class Type | 10-character class type code | Translated to text via shared table partition SLCCTY |
| Status | 1-character status (A active / I inactive) | Filter field; translated via table partition SZSTSF |
| Last Updated Date | Date of the most recent update (stored year-first) | Displayed day-first on the detail |
| Last Updated Time | Time of the most recent update | Displayed on the detail |
| Last Updated By | School user number of the last updater | Name resolved from the school user register |

### Course Unit Master (SGMCCUL1)

**Purpose:** Master list of course units. Used read-only on the detail screen to resolve
the description and unit number for the course unit referenced by an LMS Course Unit.

| Business Field Name | Description |
|---|---|
| Course Unit Abbreviation | Reference key used by this module (8 characters) |
| Course Unit Description | 40-character description shown on the detail |
| Unit Number | 6-digit unit number shown on the detail |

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
| SLMCCT | Read (positioned and sequential) | Primary register; no updates |
| SGMCCUL1 | Read (chain) | Course unit description and number on detail |
| SCHUSR | Read (chain) | Last-updated-by name on detail |
| MENUCTL | Read (chain) | Screen header text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged entry point. SGM733CL makes no SGM580 or GETUSR call |
| Access control | Enforced by the calling menu and IBM i object authority over SGM733CL |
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
| No module-level auth call | The CL wrapper does not call SGM580 or GETUSR. Anyone with object use authority on SGM733CL who can reach the menu can use the module. Confirm this is intentional against the house pattern used by most enquiry CLPs. | BR-001 |
| Blank status = unfiltered listing | Leaving Status blank lists active and inactive units together; business users may not expect this. | BR-003 |
| No ID existence check | Typing a non-existent ID silently lists from the first record at or after it; there is no "not found" message. | BR-004 |
| Translation gaps show blanks | If a class type code or status code has no entry in the shared table partitions, the detail shows blank text instead of the code, which can be misread as "no value". | BR-006 |
| Detail silently skipped when record missing | If the selected row no longer exists in the register when the detail opens, no detail screen is shown and no message is displayed. | BR-011 |

---

## 12. Considerations for Modernisation

1. **Add a standard auth gate or document the exemption.** Most CLP wrappers in this
   system call SGM580. Either add the gate to SGM733CL or formally record that the menu
   plus object authority is the intended control.
2. **Add a not-found message.** When the entered ID matches nothing, show an explicit
   message instead of silently re-listing from the first record.
3. **Replace external date utilities.** DAT507/DAT508 are shared OPM utilities; a modern
   RPG IV / ILE implementation can use built-in date data types.
4. **Centralise code translation.** Class type and status text depend on shared table
   partitions (SLCCTY, SZSTSF); a modern UI should load these as pick-lists and fall back
   to showing the raw code when no text exists.
5. **Keep selection mode as a reusable pick-list.** The enquiry/selection dual mode is a
   useful pattern; a modern design would expose it as a standard "lookup" service used by
   the maintenance programs.

---

*End of SGM733 Business Rules Wiki (Business View v2.0)*
*Business rules traced to staged source: 01_SOURCE_FILE\SGM733CL_LMS_Course_Unit_ID_Enquiry\ (SGM733.RPG, SGM733CL.CLP, SGM733FM.DSPF)*
*Document standard: Business View v2 | December 2026*
