# Teacher Deployable Hours Enquiry

> **Module:** Teacher Deployable Hours Enquiry (STC839) | **S No:** 356 | **v2 Business View** | **December 2026**

---

## 1. System Overview

**Purpose:** Allows authorised school administration users to view the individual deployable class schedule records for a specific teaching month. Each record shows a teacher, their course base, the class day, school/franchise location, peak/non-peak status, start and end time, and the number of teaching hours. The enquiry can be filtered by teacher number, franchise ID, school number, and start time. When called by another programme (e.g. STC836), a specific record can be selected with 'X' to return details to the caller. When called standalone (teacher# = 99999), the display is view-only with no selection.

**Programs:**

| Program | Type | Purpose |
|---|---|---|
| STC839CL | CL Controller | Auth check (SGM580 / SCH / level 1); calls STC839 |
| STC839 | RPG | Main enquiry; loads subfile of deployable class records |
| STC839FM | Display File | Green-screen interface: search panel (SCRN1) + results list (SCRN2) |

---

## 2. How to Access

| Menu | Option | Called Program |
|---|---|---|
| School Administration | S No 356 | STC839CL |

---

## 3. User Stories

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | View deployable class records for a month | P0 | BR-001, BR-002 |
| US-002 | Filter by teacher number | P1 | BR-003 |
| US-003 | Select a record to return to the calling screen | P1 | BR-004 |
| US-004 | Search for a teacher by number | P1 | BR-003 |

---

## 4. Business Rules

### BR-001: Teaching month is required and must be a valid YYYYMM value

**Business Impact:**
- Pass: Deployable class records for that month are shown.
- Fail: "Please enter valid month." shown; list not loaded.

---

### BR-002: Month must be in YYYYMM format

**Business Impact:**
- Fail: "Year/Month must be in YYYYMM format." shown.

---

### BR-003: Teacher number filter narrows results to a single teacher

**Rule:** If a teacher number is entered, only deployable records for that teacher are shown. Teacher name is retrieved and displayed.

**Business Impact:**
- Pass: Results filtered to that teacher.

---

### BR-004: 'X' selection returns the selected record to the calling programme

**Rule:** When called by another programme (e.g. STC836) with a teacher number passed in, 'X' against a row sets the return parameters (teacher#, year/month, day, franchise ID, school number, start time) and exits. When called standalone (teacher# = 99999), selection is not permitted.

**Business Impact:**
- Pass: Calling programme receives the selected record.
- Fail: N/A (no-op when standalone).

---

### BR-005: Pay type indicator is shown for each record (mod 25103)

**Rule:** Since modification 25103, the pay type (Fixed Pay or Commission Pay) is retrieved via STC884 and shown as a text indicator on the search header.

**Business Impact:**
- Pass: User can see whether the teacher is on fixed or commission pay.

---

## 5. Process Flow

1. User opens the screen (green-screen title: 'Teacher Deployable Hrs Enquiry').
2. If called from another programme with a pre-set teacher number, the teacher record is loaded automatically.
3. User may set month and optional teacher number filter; validates inputs.
4. System loads deployable class records from the teacher deployment file.
5. For each record, the system looks up the class day description, school/franchise name from the reference tables.
6. User can enter 'X' to select a record (only when called by another programme).
7. User presses Cmd 01 to return; Cmd 02 to search for a teacher.

---

## 6. Validation Rules

| Rule | Field | Error |
|---|---|---|
| V-001 | Teaching Month (zero) | "Please enter valid month." |
| V-002 | Teaching Month format | "Year/Month must be in YYYYMM format." |

---

## 7. Security and Authorisation

| Action | Required Access |
|---|---|
| Access module | School domain (SCH), minimum level 1 (SGM580) |

---

## 8. Data Entities

| Field | Description |
|---|---|
| Teaching Month | YYYYMM -- the month of the deployment record |
| Teacher Number | Unique teacher identifier |
| Teacher Name | Retrieved from teacher master |
| Pay Type | Fixed Pay or Commission Pay (from mod 25103) |
| Course Base Short Name | Short code for the course base |
| Class Day | Day of the week for the class (from day code table) |
| School or Franchise Short Name | Identifying code for the school or franchise |
| Peak or Non-Peak | P (peak), N (non-peak), S (Saturday/Sunday) |
| Start Time | Scheduled class start time |
| End Time | Scheduled class end time |
| Teaching Hours | Number of hours for the class |

---

## 9. Error Messages

| Message | When Shown |
|---|---|
| Please enter valid month. | Teaching month is zero/blank |
| Year/Month must be in YYYYMM format. | Month is not a valid YYYYMM value |

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| STC501 | Teacher search popup | Available (SCSRC) |
| STC884 | Teacher pay type lookup (mod 25103) | Available (inferred) |
| SST508 | Teacher name retrieval | Available (SCSRC) |
| TBLF04 | Day code description lookup | Available (CTLSRC) |
| DATE10 / DAT507 | Date utilities | Available (CTLSRC) |
| SGM525 / DAT506 | Date validation | Available (SCSRC / CTLSRC) |
| Teacher Deployment Hours LF | Deployable class schedule records | Confirmed (STCTDHL4) |
| Teacher Master | Teacher profile | Confirmed (STCMST) |
| Course Base Master | Course base definitions | Confirmed (SGMBSE) |
| School Store Table | School short names | Confirmed (TBLSTR) |
| Franchise School file | Franchise school short names | Confirmed (SFCSTR) |
| Menu Control | System control | Confirmed (MENUCTL) |
| Menu User Profile | User profile | Confirmed (MENUPRF) |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know |
|---|---|
| Selection only available when called by programme | When accessed standalone, 'X' selection has no effect. Users should be aware this is an enquiry-only screen in standalone mode. |
| Read-only module (standalone) | No data written or deleted. |

---

## 12. Considerations for Modernisation

1. The dual-mode behaviour (selectable when called; view-only standalone) could be made explicit in a modern UI with a clear "Select" button.
2. The day code description lookup could be pre-loaded as a dropdown.

---

*End of STC839-Business-Rules-Wiki.md*
