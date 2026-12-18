# Business Rules Wiki — Teacher Seminar Master Inquiry (STC637)

**Module:** Teacher Seminar Master Inquiry  
**Program Group:** STC637CL → STC637  
**Menu Reference:** S No 372 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Seminars  
**Document Version:** 1.0  
**Generated:** December 2026  
**AS/400 Files Downloaded:** None (all source pre-staged)

---

## 1. System Overview

This module allows authorised Education (EDU) group users to view the full details of a seminar master record in read-only mode. Users enter or search for a seminar number; if found, the detail view (STC637-2) displays all seminar attributes including requestor, speaker, location, course, dates, and audit information. From the detail screen, users can also drill into the seminar's stock inquiry via STC638 (Cmd 03 = Detail Inquiry).

| Program | Type | Purpose |
|---------|------|---------|
| STC637CL | CL Controller | Entry point; validates EDU user at minimum level C via GETUSR; launches STC637 |
| STC637 | RPG Enquiry | Read-only seminar master detail view with stock inquiry drill-down |

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 372 | STC637CL |

---

## 3. Business Rules

### BR-001 — EDU User Authority Required
GETUSR checks EDU group at minimum level C.

### BR-002 — Seminar Number Must Not Be Zero and Must Exist
Error if zero: *"The Seminar number can not be zero."* Error if not found: *"The requested record is not available."*

### BR-003 — Any Seminar Status Is Viewable
Unlike the maintenance module (STC628), STC637 does not restrict viewing to Work-status seminars. Any seminar can be viewed regardless of status.

### BR-004 — Detail View Shows Full Seminar Information
The detail screen (STC637-2) shows: Seminar Number, Description, Requestor (number and name), Speaker (number and name), Location (code and name), Course (number and name), Start Date, End Date, Created By (ID, Date), Updated By (ID, Date). All fields are display-only.

### BR-005 — Drill-Down to Stock Inquiry (Cmd 03 on Detail Screen)
Pressing Cmd 03 from the detail screen opens STC638 (Teacher Seminar Stock Inquiry) for the same seminar, allowing the user to view the associated textbook requisition records.

---

## 4. Screen Description

### Screen STC637 — Teacher Seminar Inquiry (Entry)
*(green-screen title: 'Teacher Seminar Inquiry')*

| Field | Type | Description |
|-------|------|-------------|
| Seminar Number | Input | Enter known or use Cmd 03 to search |
| Description | Display | Auto-populated after valid seminar loaded |

**Commands:** Cmd 01 = Return, Cmd 03 = Seminar Search (STC630), Cmd 07 = Accept (loads detail)

### Screen STC637-2 — Teacher Seminar Master (Detail)
*(green-screen title: 'Teacher Seminar Master')*

All fields are display-only: Description, Requestor + Name, Speaker + Name, Location + Name, Course + Name, Start Date, End Date, Created By, Created Date, Updated By, Updated Date.

**Commands:** Cmd 01 = Return to entry, Cmd 03 = Detail Inquiry (opens STC638)

---

## 5. Validation Rules

| Rule | Condition | Failure |
|------|-----------|---------|
| Authority check | EDU user level C | Module exits |
| Seminar must not be zero | Seminar Number | Error shown |
| Seminar must exist | Seminar Number | Error shown |

---

## 6. Error Messages

| Message | When Shown |
|---------|-----------|
| The Seminar number can not be zero. | Zero seminar number |
| The requested record is not available. | Seminar not found |

---

## 7. External Interfaces

| Program or File | Purpose |
|-----------------|---------|
| GETUSR | Authority check — EDU group, level C |
| STC630 | Seminar search helper (Cmd 03 on entry screen) |
| STC638 | Seminar stock inquiry drill-down (Cmd 03 on detail screen) |
| Seminar Master (STCSEM) | Read-only source of all seminar attributes |
| Teacher Master (STCMST) | Resolves requestor and speaker names |
| Store/Location Reference (TBLSTR) | Resolves location name |
| Course Code Table (SGMCCT) | Resolves course name |
| Education User Master (EDUUSR) | EDU user lookup |

---

## 8. Known Gaps and Business Risks

| Area | What Business Needs to Know |
|------|-----------------------------|
| Read-only module | Seminar maintenance must be done via STC628. |
| All statuses viewable | Unlike maintenance, any seminar status can be viewed here. |

---

*End of Business Rules Wiki — STC637 Teacher Seminar Master Inquiry*
