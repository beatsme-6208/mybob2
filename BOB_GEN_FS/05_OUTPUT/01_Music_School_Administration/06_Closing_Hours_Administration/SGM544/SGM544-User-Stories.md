# Closing Hours Information Maintenance
## User Stories

**Module:** Closing Hours Information Maintenance
**Primary Program:** SGM544CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026
**Document Standard:** Business View v2 (BUSINESS_VIEW_PROMPT.md)

---

## 1. Document Purpose

This document describes the user stories for the Closing Hours Information Maintenance module. The module allows school staff to record when a school location is closed for specific periods, by entering or maintaining records that define the closing hour code, the start and end dates and times, the type of closure, and an optional remark.

---

## 2. User Roles

| Role | Description |
|---|---|
| School Administrator | The primary user who creates, updates, and maintains closing hour records |
| Operations Manager | May review or delete historical closing hour records; also triggers the print report |
| Closing Hour Code Owner | Responsible for creating the header codes in a separate module before this module can reference them |

---

## 3. Epic Summary

| Epic | Title | Stories |
|---|---|---|
| EP-01 | Record Maintenance | US-001, US-002, US-003 |
| EP-02 | Record Navigation and Search | US-004, US-005, US-008 |
| EP-03 | Reference Data Selection | US-006 |
| EP-04 | Reporting | US-007 |

---

## 4. User Stories

---

### US-001: Enter a New Closing Hour Record

**Epic:** EP-01 Record Maintenance
**Priority:** P0 (Critical)
**Business Rules:** BR-001 to BR-006, BR-007 to BR-011, BR-013, BR-016, BR-017

**As a** School Administrator,
**I want to** create a new closing hour record for a specific period,
**So that** the school calendar accurately reflects when the location will be closed.

**Acceptance Criteria:**

| # | Criterion |
|---|---|
| AC-01 | On Screen 1, I must enter a Closing Hour Code, a Start Date, and a Start Time before the system accepts my entry. |
| AC-02 | The Closing Hour Code I enter must exist in the closing hour header list. If not, the system shows an error and I must correct it or search for a valid code. |
| AC-03 | The Start Date must be a valid calendar date in DDMMYYYY format. The system rejects invalid dates (such as 31/02/YYYY) and dates outside the acceptable year range. |
| AC-04 | The Start Time must be between 08:00 and 20:30. |
| AC-05 | After accepting Screen 1, the system takes me to Screen 2 where I enter the End Date, End Time, Closing Type, and an optional Remark. |
| AC-06 | The End Date must be on or after the Start Date. |
| AC-07 | The End Time must be between 08:30 and 21:00 and must not be before the Start Time. |
| AC-08 | The Closing Type must be selected from the valid reference list. |
| AC-09 | On successful save, the new record appears in the closing hours detail file and is retrievable by search. |

**Notes:** A tentative record is written when Screen 1 is accepted. If the job ends abnormally before Screen 2 is accepted or cancelled, this record may be left as an orphan with no end date or time.

---

### US-002: Update an Existing Closing Hour Record

**Epic:** EP-01 Record Maintenance
**Priority:** P0 (Critical)
**Business Rules:** BR-002, BR-007 to BR-011, BR-016, BR-017

**As a** School Administrator,
**I want to** update the details of an existing closing hour record,
**So that** I can correct or adjust the end date, end time, closing type, or remark if circumstances change.

**Acceptance Criteria:**

| # | Criterion |
|---|---|
| AC-01 | I can retrieve an existing record by entering its code, start date, and start time on Screen 1 and pressing Cmd 07, or by using the detail search popup (Cmd 03). |
| AC-02 | The existing end date, end time, closing type, and remark are pre-populated on Screen 2. |
| AC-03 | I can change the end date, end time, closing type, and remark. The start date and start time (which form part of the record key) cannot be changed in this module. |
| AC-04 | All validations for end date, end time, and closing type apply on save (same as US-001). |
| AC-05 | If the record is locked by another user, the system displays a lock warning (DEV500) and offers me the option to retry or cancel. |

---

### US-003: Delete a Closing Hour Record

**Epic:** EP-01 Record Maintenance
**Priority:** P1 (High)
**Business Rules:** BR-012, BR-013

**As an** Operations Manager,
**I want to** delete a closing hour record that was entered in error or is no longer needed,
**So that** the closing hours calendar does not contain incorrect or stale entries.

**Acceptance Criteria:**

| # | Criterion |
|---|---|
| AC-01 | The Cmd 24 (Delete) option is only visible and active on Screen 2 when the record's start date is strictly after today's date. |
| AC-02 | Pressing Cmd 24 immediately deletes the record and returns to Screen 1. |
| AC-03 | Records with a start date on or before today cannot be deleted through this module. |
| AC-04 | Pressing Cmd 01 (Cancel) on Screen 2 for a newly created record removes the tentative record and returns to Screen 1 with all fields cleared. |

**Notes:** Records with past start dates are permanently locked from deletion within this module. Administrative intervention (DFU or equivalent) is required to remove them.

---

### US-004: Search for a Closing Hour Code

**Epic:** EP-02 Record Navigation and Search
**Priority:** P1 (High)
**Business Rules:** BR-014

**As a** School Administrator,
**I want to** search for a closing hour code using a popup list,
**So that** I do not need to remember or type the exact code from memory.

**Acceptance Criteria:**

| # | Criterion |
|---|---|
| AC-01 | On Screen 1, pressing Cmd 02 opens the SGM549 Closing Hour Code search popup. |
| AC-02 | After selecting a code, it is returned and filled into the code field on Screen 1. |
| AC-03 | The description for the selected code is retrieved and displayed next to the code field. |
| AC-04 | If I press Cmd 02 and then cancel the popup without selecting, the code field remains unchanged. |

---

### US-005: Search for a Closing Hour Detail Record

**Epic:** EP-02 Record Navigation and Search
**Priority:** P1 (High)
**Business Rules:** BR-015

**As a** School Administrator,
**I want to** search for a specific closing hour detail record using a popup,
**So that** I can quickly locate and update or view a specific closing period without manually navigating through all records.

**Acceptance Criteria:**

| # | Criterion |
|---|---|
| AC-01 | On Screen 1, pressing Cmd 03 opens the SGM550 Closing Hour Detail search popup. |
| AC-02 | Selecting a record returns the closing hour code, start date, and start time to Screen 1. |
| AC-03 | The system immediately loads the full detail record into Screen 2 for review or update. |
| AC-04 | If I cancel the popup without selecting, the form is unchanged. |

---

### US-006: Select a Closing Type Using the Reference Popup

**Epic:** EP-03 Reference Data Selection
**Priority:** P0 (Critical)
**Business Rules:** BR-016, BR-017

**As a** School Administrator,
**I want to** select the Closing Type from a valid reference list,
**So that** each closing hour record is categorised correctly and reports can be grouped by type.

**Acceptance Criteria:**

| # | Criterion |
|---|---|
| AC-01 | The Closing Type field is mandatory. The system rejects a blank value and shows an error. |
| AC-02 | The entered type is validated against the SCLTYP reference table. An unrecognised code produces an error. |
| AC-03 | Entering '?' in the Closing Type field opens the TBLF03 reference popup, allowing me to select a valid type interactively. |
| AC-04 | After selecting from the popup, the type code is filled into the field and the description is displayed next to it. |
| AC-05 | The description of the last valid closing type entered is retained and re-displayed if I return to the screen. |

---

### US-007: Print the Closing Hours Report

**Epic:** EP-04 Reporting
**Priority:** P2 (Standard)
**Business Rules:** BR-018

**As an** Operations Manager,
**I want to** print a report of all closing hour records,
**So that** I have a printed or spooled summary of the school's closing schedule for review or distribution.

**Acceptance Criteria:**

| # | Criterion |
|---|---|
| AC-01 | On Screen 1, pressing Cmd 05 triggers the batch print job for the closing hours report. |
| AC-02 | The batch job (SGM545) is submitted via the SBMPGM utility. |
| AC-03 | After submitting the job, the system returns to Screen 1 without leaving the maintenance session. |
| AC-04 | The report output appears as a spool file on the server when the job completes. |

---

### US-008: Navigate Records Using Roll Keys

**Epic:** EP-02 Record Navigation and Search
**Priority:** P2 (Standard)
**Business Rules:** BR-019

**As a** School Administrator,
**I want to** page through closing hour records using the Roll Up and Roll Down keys on Screen 1,
**So that** I can browse all existing records sequentially without opening the search popup.

**Acceptance Criteria:**

| # | Criterion |
|---|---|
| AC-01 | Pressing Roll Up on Screen 1 moves to the next closing hour detail record in the file. |
| AC-02 | Pressing Roll Down on Screen 1 moves to the previous closing hour detail record. |
| AC-03 | At the end of the file, Roll Up wraps to the beginning. At the start of the file, Roll Down wraps to the end. |
| AC-04 | After navigating, the code, start date (in DDMMYYYY display format), and start time are shown on Screen 1. |

---

## 5. Story Map

| Journey Step | EP-01 Maintenance | EP-02 Navigation | EP-03 Reference | EP-04 Reports |
|---|---|---|---|---|
| Access screen | US-001 | | | |
| Search for record | | US-004, US-005, US-008 | | |
| Enter / change record | US-001, US-002 | | US-006 | |
| Save / cancel | US-001, US-003 | | | |
| Print | | | | US-007 |

---

## 6. Known Gaps and Risks

| Gap | Affected Story | Business Risk |
|---|---|---|
| Tentative-write orphan on job crash | US-001 | Orphaned record with no end date remains in the closing hours file |
| Cannot delete past-dated records | US-003 | Records entered with wrong past dates require DFU intervention |
| Error messages say "Opening" instead of "Closing" | US-001, US-002 | Confusing for users (ERR,01 and ERR,02 source text typos) |
| No authentication (no SGM580) | US-001 to US-008 | Any user with menu access can delete or modify records |
| DATE10, DAT507, DAT506 not in BIBASSRC | US-001 | HIGH risk for modernisation/migration |
| *IN27 indicator never SET | US-001, US-002 | Remark field on Screen 2 is never highlighted on error |

---

## 7. AS/400 Files Downloaded This Session

**None.** All source files for SGM544CL, SGM544.rpg, and SGM544FM.dspf were already staged locally in `01_SOURCE_FILE\06_Closing_Hours_Administration\` prior to this session.
