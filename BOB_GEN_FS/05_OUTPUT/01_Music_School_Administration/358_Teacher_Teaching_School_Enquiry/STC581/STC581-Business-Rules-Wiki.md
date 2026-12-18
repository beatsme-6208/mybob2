# Teacher Teaching School Enquiry

> **Module:** Teacher Teaching School Enquiry (STC581) | **S No:** 358 | **v2 Business View** | **December 2026**

---

## 1. System Overview

**Purpose:** Allows users to view the list of schools a specific teacher is assigned to teach at. Each row shows the course unit description and short name, school short code, effective and end dates of the assignment, and last-updated details. The list can be filtered by assignment status (Active, Inactive, or all). No data is written or deleted.

**Programs:**

| Program | Type | Purpose |
|---|---|---|
| STC581CL | CL Controller | Calls STC581 directly (no auth check) |
| STC581 | RPG | Main enquiry; loads subfile of teacher-school assignment records |
| STC581FM | Display File | Green-screen: search panel (SCRN1) + subfile results (SCRN2) |

---

## 2. How to Access

| Menu | Option | Called Program |
|---|---|---|
| School Administration | S No 358 | STC581CL |

---

## 3. User Stories

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | View schools a teacher is assigned to | P0 | BR-001, BR-002 |
| US-002 | Filter by assignment status | P1 | BR-003 |
| US-003 | Search for a teacher by number | P1 | BR-001 |

---

## 4. Business Rules

### BR-001: Teacher number required; must exist in teacher master

**Business Impact:**
- Pass: Teacher name shown; school list loaded.
- Fail: "Please enter valid teacher number." shown.

---

### BR-002: Status filter accepts Active, Inactive, or blank (all)

**Rule:** 'A' shows only school assignments where the end date is in the future. 'I' shows assignments where the end date is 0 or past. Blank shows all.

**Business Impact:**
- Pass: List filtered accordingly.
- Fail: "Please enter valid status code." shown.

---

### BR-003: Status '?' prompt shows first valid status value

**Rule:** Entering '?' in the status field triggers TBLF03 to retrieve the first value from the SZSTSF reference table.

---

## 5. Process Flow

1. User opens the screen (green-screen title: 'Teacher Teaching School Enquiry').
2. System defaults status to the first value in SZSTSF reference table.
3. User enters teacher number; optionally sets status filter.
4. System validates teacher and status; loads subfile from STCTSC file.
5. For each record, the school short code is retrieved from TBLSTR; dates are converted for display.
6. User can Roll Up; Cmd 01 returns; Cmd 02 searches teacher.

---

## 6. Validation Rules

| Rule | Field | Error |
|---|---|---|
| V-001 | Teacher Number | "Please enter valid teacher number." |
| V-002 | Status Code | "Please enter valid status code." |

---

## 7. Security and Authorisation

**Risk:** STC581CL does not call SGM580. Access is menu-controlled only. Can also be called by STC565 (flag='I').

---

## 8. Data Entities

| Field | Description |
|---|---|
| Teacher Number | Unique teacher identifier |
| Teacher Name | Retrieved from teacher master |
| Status Filter | A = Active, I = Inactive, blank = All |
| Course Description | Course unit name (shown in list) |
| Course Unit Short Name | Short code for the course unit |
| School Short Code | Short identifier for the school |
| Effective Date | Date the teacher-school assignment started |
| End Date | Date the teacher-school assignment ended |
| Last Updated By | User number who last updated the record |
| Last Updated Date | Date of last update |

---

## 9. Error Messages

| Message | When Shown |
|---|---|
| Please enter valid status code. | Status code not in SZSTSF table |
| Please enter valid teacher number. | Teacher# not found in teacher master |

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| STC501 | Teacher search popup | Available (SCSRC) |
| SST508 | Teacher name retrieval | Available (SCSRC) |
| TBLF03 / TBLF04 | Reference table lookup / validation | Available (CTLSRC) |
| DATE10 / DAT507 | Date utilities | Available (CTLSRC) |
| Teacher School Assignment file | STCTSC -- teacher-school records | Confirmed |
| Teacher Master | STCMST | Confirmed |
| Course Unit Master | SGMCCT | Confirmed |
| School Store Table | TBLSTR -- school short codes | Confirmed |
| Reference Table | TBLFLDL1 | Confirmed |
| Menu Control | MENUCTL | Confirmed |

---

## 11. Known Gaps

| Area | What Business Needs to Know |
|---|---|
| No auth check | STC581CL does not call SGM580 |
| Read-only module | No data written or deleted |

---

## 12. Considerations for Modernisation

1. Add authorisation check to STC581CL.
2. School filter could be a dropdown in a modern UI.

---

*End of STC581-Business-Rules-Wiki.md*
