# Functional Specification — Teacher Letter Of Appointment Enquiry (STC654)

**Module:** Teacher Letter Of Appointment Enquiry  
**Program Group:** STC654CL → STC654  
**Menu Reference:** S No 360 — Group 18, Teacher Reports & Enquiries  
**Business Area:** Teacher Administration — Letter of Appointment  
**Document Version:** 1.0  
**Generated:** December 2026  
**AS/400 Files Downloaded:** None (all source pre-staged)  
**Prepared By:** Bob (AI-assisted reverse engineering)  

---

## Table of Contents

1. Module Overview
2. Scope and Objectives
3. How to Access
4. User Interface Description
5. Navigation and Screen Flow
6. Screen Flow Diagram
7. Business Rules Summary
8. User Stories (embedded)
9. Validation Rules
10. Error Messages
11. External Program and File Dependencies
12. Security and Authorization
13. Data Entities
14. Known Gaps and Business Risks
15. Considerations for Modernisation

---

## 1. Module Overview

The **Teacher Letter Of Appointment Enquiry** module provides a read-only view of the Letters of Appointment (LA) held against teachers. A Letter of Appointment is a contractual document that defines the teacher's engagement terms, including the effective date, end date, LA signed date, and contracted peak and non-peak teaching hours.

Users can search by starting teacher number or look up a teacher by name. The resulting list shows a summary of all LA records. Selecting a row with "I" opens a full detail screen that includes teacher employment dates (joined/quit), all LA dates, contracted hours, and an audit trail showing who created and last updated the record.

The module runs exclusively in enquiry (read-only) mode when accessed from the menu. The same RPG program supports a maintenance-call mode (used by the separate maintenance module), but the menu entry forces enquiry mode.

---

## 2. Scope and Objectives

**In Scope:**
- Display Letter of Appointment summary list for all teachers (or from a starting number)
- YMS teacher name search helper
- Full LA detail view with employment dates and audit trail

**Out of Scope:**
- Adding, editing, or deleting LA records (handled by Teacher Letter of Appointment Maintenance, S No 304)
- Printing or exporting LA records

---

## 3. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Reports & Enquiries | S No 360 | STC654CL |

The CL controller passes flag `'I'` (enquiry) to STC654, which disables the "X" selection and enforces read-only view-detail mode.

---

## 4. User Interface Description

### Screen STC654 — Teacher Letter of Appointment Search (Entry and List)
*(green-screen title: 'Search for Teacher Letter Of Appointment')*

**Purpose:** Entry point. User optionally enters a starting teacher number, then browses the LA subfile list.

| Field / Element | Type | Description |
|-----------------|------|-------------|
| Start at Teacher Number | Input | Numeric; positions the list at this teacher number |
| Sel (Selection) | Input | "I" = view full detail; "X" not available in enquiry mode |
| Teacher Number | Subfile display | Teacher's numeric identifier |
| Teacher Name | Subfile display | Assembled full name from master |
| Eff Date (LA Effective Date) | Subfile display | Formatted DD/MM/YYYY |
| End Date (LA End Date) | Subfile display | Formatted DD/MM/YYYY |
| Peak Hours | Subfile display | Contracted peak teaching hours (2 decimal places) |
| Non-Peak Hours | Subfile display | Contracted non-peak teaching hours (2 decimal places) |
| Total Hours | Subfile display | Sum of peak and non-peak (calculated; not stored) |

**Available Commands:**
- Cmd 01 = Return (exit module)
- Cmd 02 = Search Teacher by name (opens STC501)
- Roll Keys = Page through records

---

### Screen STC654-2 — Teacher Letter Of Appointment Details
*(green-screen title: 'Teacher Letter Of Appointment Details')*

**Purpose:** Full detail view for a selected LA record.

| Field | Description |
|-------|-------------|
| Teacher Number | Display — identifier |
| Teacher Name | Display — full name from master |
| Teacher Joined Date | Display — formatted DD/MM/YYYY |
| Teacher Quit Date | Display — formatted DD/MM/YYYY (blank if still active) |
| LA Effective Date | Display |
| LA End Date | Display |
| LA Signed Date | Display — date the LA was physically signed |
| Peak Hours | Display — contracted peak hours |
| Non-Peak Hours | Display — contracted non-peak hours |
| Created By (User ID) | Display |
| Created By (Name) | Display — from user master |
| Creation Date | Display |
| Creation Time | Display |
| Updated By (User ID) | Display |
| Updated By (Name) | Display — from user master |
| Updated Date | Display |
| Updated Time | Display |

**Available Commands:**
- Cmd 01 = Return to list

---

## 5. Navigation and Screen Flow

```
Menu
  └─► STC654CL (CL entry — flag 'I')
        └─► STC654 (RPG — enquiry mode)
              └─► STC654 List Screen  [Search for Teacher Letter Of Appointment]
                    ├─► Cmd 02 ──► STC501 (YMS Teacher Search) ──► return to list
                    ├─► I (select row) ──► STC654-2  [Teacher Letter Of Appointment Details]
                    │         └─► Cmd 01 ──► return to list
                    └─► Cmd 01 ──► Exit
```

---

## 6. Screen Flow Diagram

```mermaid
flowchart TD
    A([Menu: S No 360]) --> B[STC654CL\nCL Entry\nFlag = 'I']
    B --> C[STC654 List Screen\nSearch for Teacher\nLetter Of Appointment]
    C -->|Cmd 02| D[STC501\nYMS Teacher Search]
    D -->|Teacher selected| C
    C -->|I selection| E[STC654-2\nTeacher Letter Of\nAppointment Details]
    E -->|Cmd 01| C
    C -->|Cmd 01| F([Exit])
```

*Diagram placeholder: diagrams\fig2_STC654_ScreenFlow.jpg*

---

## 7. Business Rules Summary

| Rule ID | Description | Impact if Violated |
|---------|-------------|-------------------|
| BR-001 | Start teacher number positions the list | No impact if zero — all records shown |
| BR-002 | Enquiry mode enforced — only "I" selection valid | "X" selection silently ignored |
| BR-003 | Subfile shows teacher name, LA dates, peak/non-peak/total hours | Name blank if teacher not in master |
| BR-004 | Detail screen shows full LA record including employment dates | Display-only; no edit |
| BR-005 | Detail screen includes audit trail (created/updated by) | Name blank if user not in master |
| BR-006 | Cmd 02 opens YMS teacher search helper | List reloads from selected teacher |

---

## 8. User Stories (Embedded)

### US-001 — Search for Letter of Appointment Records
**As a** school administrator or HR staff member,  
**I want to** enter a starting teacher number to position the LA list,  
**so that** I can find records for a specific teacher efficiently.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Starting teacher number positions the list at that teacher.
- Zero shows all records from the beginning.
- Empty subfile if no records exist at or after the starting number.

---

### US-002 — Browse the Letter of Appointment List
**As a** school administrator or HR staff member,  
**I want to** browse a scrollable LA summary list,  
**so that** I can scan key appointment terms at a glance.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Subfile columns: Teacher Number, Name, Eff Date, End Date, Peak Hours, Non-Peak Hours, Total Hours.
- Roll keys page through records.
- Only "I" selection valid in enquiry mode.

---

### US-003 — View Full Letter of Appointment Detail
**As a** HR staff member,  
**I want to** view complete LA details including employment dates and audit history,  
**so that** I can verify contractual terms and see who recorded the appointment.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- "I" selection opens STC654-2 with all fields.
- Audit trail shows created-by and updated-by IDs, names, dates, and times.
- Cmd 01 returns to the list.

---

### US-004 — Search for a Teacher by Name
**As a** school administrator,  
**I want to** search for a teacher by name using Cmd 02,  
**so that** I can find their LA records without memorising the teacher number.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Cmd 02 opens STC501 YMS teacher search.
- Selecting a teacher reloads the list from that teacher's records.
- Cancelling the search leaves the list unchanged.

---

## 9. Validation Rules

| Rule | Field or Condition | Behaviour on Failure |
|------|--------------------|----------------------|
| Teacher number for name lookup | Teacher Number (subfile/detail) | Name field blank if not in master |
| Selection field must be "I" | Sel column (enquiry mode) | Non-I values cleared; no action |

---

## 10. Error Messages

No explicit error messages are defined in this module. Invalid selections are silently cleared.

---

## 11. External Program and File Dependencies

| Program or File | Type | Purpose |
|-----------------|------|---------|
| STC501 | Called program | YMS teacher name search popup (Cmd 02) |
| ARR004 | Utility | Name assembly (first/last/other → display name) |
| DAT507 | Utility | Date format conversion (YMD ↔ DMY) |
| DAT508 | Utility | Returns current system date with century |
| Letter of Appointment Records | File (primary) | All LA records keyed by teacher number and effective date |
| Teacher Master (YMS) | File | Retrieves teacher name, joined date, quit date |
| User Master | File | Resolves user IDs to display names (audit fields) |
| Menu Control | File | Provides school/centre code and screen heading |

---

## 12. Security and Authorization

| Action | Required Access | Notes |
|--------|----------------|-------|
| Access the module | Menu access only | No program-level authority check |
| View LA list | Read-only | No write operations available |
| View LA detail | Read-only | Includes contractual hours and audit trail |

> **Risk:** No programmatic authority check. Any menu-authorised user can view all LA records including contractual hours. Business should confirm menu security is sufficient or add a dedicated access control check for HR-sensitive data.

---

## 13. Data Entities

| Entity | Business Description |
|--------|---------------------|
| Teacher Master | YMS teacher record — provides name, joined date, and quit date |
| Letter of Appointment | Core record — one per teacher per effective date; holds LA terms and audit trail |
| User Master | Maps user IDs to display names for audit fields |
| Menu Control | Provides school/centre code and screen-heading control data |

---

## 14. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Stories |
|------|-----------------------------|-----------------|
| No program-level authority check | Any menu-authorised user can view all LA records. Business should consider adding access control. | All |
| Read-only module | LA maintenance is not available here (see S No 304). | All |
| Dual-mode design | STC654 supports both enquiry and maintenance modes. Changes to the program affect both use cases. | US-002 |
| Teacher name blank | Name column is blank if teacher number has no master record. | US-002, US-003 |
| Audit user name blank | Name blank if user has been removed from user master. | US-003 |

---

## 15. Considerations for Modernisation

1. Add a program-level access control check for HR-sensitive LA data.
2. Provide a print or export option for LA history.
3. Integrate LA records into a broader teacher profile view.
4. Add date-range filtering for appointments effective within a given period.
5. Implement proactive expiry alerts when an LA end date is approaching.
6. Separate the dual-mode (enquiry/maintenance) program into distinct components.

---

*End of Functional Specification — STC654 Teacher Letter Of Appointment Enquiry*
