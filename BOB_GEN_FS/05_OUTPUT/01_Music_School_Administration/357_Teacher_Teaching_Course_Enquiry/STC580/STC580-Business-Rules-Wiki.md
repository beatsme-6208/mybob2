# Teacher Teaching Course Enquiry

> **Module:** Teacher Teaching Course Enquiry (STC580) | **S No:** 357 | **v2 Business View** | **December 2026**

---

## 1. System Overview

**Purpose:** Allows users to view the list of courses a specific teacher is assigned to teach. Each row in the results shows the course unit description, course unit short name, the teacher's level for that course, the effective and end dates of the assignment, and the last updated details. The list can be filtered by assignment status (Active, Inactive, or all). No data is written or deleted.

**Programs:**

| Program | Type | Purpose |
|---|---|---|
| STC580CL | CL Controller | Calls STC580 directly (no auth check) |
| STC580 | RPG | Main enquiry; loads subfile of teacher-course assignment records |
| STC580FM | Display File | Green-screen interface: search panel (SCRN1) + subfile results (SCRN2) |

---

## 2. How to Access

| Menu | Option | Called Program |
|---|---|---|
| School Administration | S No 357 | STC580CL |

---

## 3. User Stories

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | View courses assigned to a teacher | P0 | BR-001, BR-002 |
| US-002 | Filter by assignment status | P1 | BR-003 |
| US-003 | Search for a teacher by number | P1 | BR-001 |

---

## 4. Business Rules

### BR-001: Teacher number required; must exist in teacher master

**Business Impact:**
- Pass: Teacher name shown; course list loaded.
- Fail: "Please enter valid teacher number." shown.

---

### BR-002: Status filter accepts Active, Inactive, or blank (all)

**Rule:** 'A' shows only courses where the end date is in the future (active assignments). 'I' shows only courses where the end date is 0 or past the system date (inactive assignments). Blank shows all.

**Business Impact:**
- Pass: List filtered accordingly.
- Fail: "Please enter valid status code." shown.

---

### BR-003: Status '?' prompt shows first valid status value

**Rule:** Entering '?' in the status field triggers a lookup of the first value in the SZSTSF reference table (TBLF03).

**Business Impact:**
- Pass: First valid status code is populated.

---

## 5. Process Flow

1. User opens the screen (green-screen title: 'Teacher Teaching Course Enquiry').
2. System defaults status to the first value in SZSTSF reference table.
3. User enters teacher number; optionally sets status filter.
4. System validates teacher and status; loads subfile from STCTCU file.
5. User can Roll Up to page forward; Cmd 01 to return; Cmd 02 to search teacher.

---

## 6. Validation Rules

| Rule | Field | Error |
|---|---|---|
| V-001 | Teacher Number | "Please enter valid teacher number." |
| V-002 | Status Code | "Please enter valid status code." |

---

## 7. Security and Authorisation

| Action | Required Access |
|---|---|
| Access module | Menu-level access only (no SGM580 in STC580CL) |

**Risk:** STC580CL does not call SGM580. Access is controlled by menu security only. Can also be called by STC565 (flag='I').

---

## 8. Data Entities

| Field | Description |
|---|---|
| Teacher Number | Unique teacher identifier |
| Teacher Name | Retrieved from teacher master |
| Status Filter | A = Active, I = Inactive, blank = All |
| Course Description | Full name of the course unit |
| Course Unit Short Name | Short alphanumeric code |
| Teacher Level | Numeric level of the teacher for the course |
| Effective Date | Date the teacher-course assignment became active |
| End Date | Date the teacher-course assignment ended |
| Last Updated By | User number who last updated the record |
| Last Updated Date | Date of last update |

---

## 9. Error Messages

| Message | When Shown |
|---|---|
| Please enter valid status code. | Status code not in SZSTSF reference table |
| Please enter valid teacher number. | Teacher# not found in teacher master |

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| STC501 | Teacher search popup (Cmd 02) | Available (SCSRC) |
| SST508 | Teacher name retrieval | Available (SCSRC) |
| TBLF03 | First value from SZSTSF table (for '?' prompt) | Available (CTLSRC) |
| TBLF04 | Validate status code against SZSTSF table | Available (CTLSRC) |
| DATE10 / DAT507 | Date utilities | Available (CTLSRC) |
| Teacher Course Assignment file | STCTCU -- teacher-course assignment records | Confirmed |
| Teacher Master | STCMST | Confirmed |
| Course Unit Master | SGMCCT -- course unit definitions | Confirmed |
| Reference Table | TBLFLDL1 -- default status value | Confirmed |
| Menu Control | MENUCTL | Confirmed |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know |
|---|---|
| No authorisation check | STC580CL does not call SGM580; access is menu-controlled only |
| Read-only module | No data written or deleted |

---

## 12. Considerations for Modernisation

1. Add authorisation check to STC580CL.
2. The status filter could be a dropdown in a modern UI.
3. Date range display (effective/end dates) could include a visual indicator for expiring assignments.

---

*End of STC580-Business-Rules-Wiki.md*
