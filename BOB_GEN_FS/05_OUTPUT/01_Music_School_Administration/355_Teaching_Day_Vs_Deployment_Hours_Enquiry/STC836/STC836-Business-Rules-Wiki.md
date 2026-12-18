# Teaching Day Vs Deployment Hours Enquiry

> **Module:** Teaching Day Vs Deployment Hours Enquiry (STC836) | **S No:** 355 | **v2 Business View** | **December 2026**

---

## 1. System Overview

**Purpose:** Allows authorised school administration users to compare, for a specific teaching month and school base (or individual teacher), the actual teaching hours versus the deployable hours across each day of the week (Mon-Sun). The module presents three rows per record: potential teaching hours (pink), actual deployable hours (green), and teaching hours with actual students (white), plus a licensee-hour column. Users can drill down with 'S' (view school detail) or 'F' (view teacher fee code), and use Cmd 02/03/04 to search for a school base, course base, or course code.

**Programs:**

| Program | Type | Purpose |
|---|---|---|
| STC836CL | CL Controller | Auth check (SGM580 / SCH / level 1); passes school number |
| STC836 | RPG | Main enquiry; loads subfile of teacher rows with 3-row display pattern |
| STC836FM | Display File | Green-screen interface with subfile + folded display (Cmd 06 = toggle) |

---

## 2. How to Access

| Menu | Option | Called Program |
|---|---|---|
| School Administration | S No 355 | STC836CL |

---

## 3. User Stories

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | View teaching day vs deployment hours for a school | P0 | BR-001, BR-002, BR-003 |
| US-002 | Filter by course base | P1 | BR-004 |
| US-003 | Filter by course code | P1 | BR-005 |
| US-004 | Filter by individual teacher | P1 | BR-006 |
| US-005 | Toggle expanded view | P1 | BR-007 |
| US-006 | Drill down to school detail | P1 | BR-008 |
| US-007 | Drill down to teacher fee code | P1 | BR-009 |

---

## 4. Business Rules

### BR-001: Teaching month must be a valid YYYYMM value

**Business Impact:**
- Pass: Results loaded for the specified month.
- Fail: Error shown; list not loaded.

---

### BR-002: School base (teacher school number) is the primary filter

**Rule:** The school base number identifies which school's teacher assignments are shown. It defaults to the school number from the user's authorisation profile.

**Business Impact:**
- Pass: Results filtered to the specified school.
- Fail: "School Number not found." error shown.

---

### BR-003: Course base filter narrows results to teachers assigned to a specific course base

**Business Impact:**
- Pass: Results filtered to the specified course base.
- Fail: Error shown if course base not found.

---

### BR-004: Course code filter narrows results to teachers assigned to a specific course

**Business Impact:**
- Pass: Results filtered to the specified course code.

---

### BR-005: Individual teacher filter narrows results to a single teacher

**Business Impact:**
- Pass: Only that teacher's rows are shown.

---

### BR-006: Cmd 06 toggles the folded/expanded display

**Rule:** The subfile has a fold feature (SFLFOLD). Cmd 06 toggles between the compact 3-row view and an expanded view.

**Business Impact:**
- Pass: Display mode switches; data unchanged.

---

### BR-007: 'S' selection opens school detail for the selected teacher

**Rule:** Entering 'S' against a teacher row calls STC837 for that teacher's school detail.

**Business Impact:**
- Pass: School detail shown.

---

### BR-008: 'F' selection opens teacher fee code view

**Rule:** Entering 'F' against a row calls STC857 to show the teacher's fee code.

**Business Impact:**
- Pass: Teacher fee code screen shown.

---

## 5. Process Flow

1. User opens the screen (green-screen title: 'Teaching Days Vs Deployment Hrs Enquiry').
2. System defaults school base from user profile; sets teaching month to current month; sets date range.
3. User may change month, school base, course base, course code, or individual teacher number.
4. System loads a subfile where each teacher occupies 3 rows: potential hours, deployable hours, actual hours with students.
5. User can toggle the display with Cmd 06 (fold/expand).
6. 'S' drills down to STC837; 'F' drills down to STC857.
7. Cmd 01 returns; Cmd 02 searches school base; Cmd 03 searches course base; Cmd 04 searches course code.

---

## 6. Validation Rules

| Rule | Field | Error |
|---|---|---|
| V-001 | Teaching Month | Invalid YYYYMM |
| V-002 | School Base | Not found in school base file |
| V-003 | Course Base | Not found in course base file |
| V-004 | Course Code | Not found in course code master |

---

## 7. Security and Authorisation

| Action | Required Access |
|---|---|
| Access module | School domain (SCH), minimum level 1 (SGM580) |

---

## 8. Data Entities

| Field | Description |
|---|---|
| Teaching Month | YYYYMM -- the month for which deployment hours are compared |
| School Base Number | Numeric identifier for the teacher's school assignment |
| Course Base Number | Numeric identifier for a course base group |
| Course Code | Short alphanumeric code for a course unit |
| Teacher Number | Unique teacher identifier |
| Teacher Name | Teacher's full name |
| Potential Teaching Hours (Mon-Sun) | Hours per day if fully deployed |
| Deployable Hours (Mon-Sun) | Actual deployable hours per day |
| Hours with Actual Students (Mon-Sun) | Hours per day where students are confirmed |
| Licensee Indicator | Column showing licensee assignment flag |
| Total Hours | Sum across all days for the row |

---

## 9. Error Messages

| Message | When Shown |
|---|---|
| (Unable to determine specific messages from source -- validated via indicator-based branching) | Various field validation failures |

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| STC501 | Teacher search popup (via Cmd within enquiry) | Available (SCSRC) |
| STC837 | School detail drill-down (S selection) | Available (inferred) |
| STC857 | Teacher fee code view (F selection) | Available (inferred) |
| SST508 | Teacher name retrieval | Available (SCSRC) |
| DATE10 / DAT507 | Date utilities | Available (CTLSRC) |
| Teacher Deployment Hours LF | Teaching deployment records | Confirmed (STCTDHL4) |
| Teacher Teaching Days LF | Teaching day records | Confirmed (STCTDYL4) |
| Teacher Master | Teacher profile | Confirmed (STCMST) |
| Course Unit Master | Course unit definitions | Confirmed (SGMCCT L1) |
| Course Base Master | Course base definitions | Confirmed (SGMBSE) |
| School Store Table | School short names | Confirmed (TBLSTR) |
| Reference Table Extended | Additional table values | Confirmed (TBLSTX) |
| Menu User Profile | User school number default | Confirmed (MENUPRF) |
| Leave Application | Licensee hours | Confirmed (STCLAP) |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know |
|---|---|
| Complex 3-row subfile pattern | Each teacher produces 3 subfile rows; screen may be hard to read without the toggle (Cmd 06) |
| Read-only module | No data written or deleted |

---

## 12. Considerations for Modernisation

1. The 3-row per teacher display could be replaced with a expandable row in a modern grid.
2. The day-by-day comparison (Mon-Sun) is a good candidate for a heatmap visualisation.
3. The toggle (Cmd 06) could be replaced with a show/hide details control.

---

*End of STC836-Business-Rules-Wiki.md*
