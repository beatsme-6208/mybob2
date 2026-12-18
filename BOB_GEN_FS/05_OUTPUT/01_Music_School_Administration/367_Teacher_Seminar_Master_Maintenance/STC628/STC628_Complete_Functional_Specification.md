# Functional Specification — Teacher Seminar Master Maintenance (STC628)

**Module:** Teacher Seminar Master Maintenance  
**Program Group:** STC628CL → STC628  
**Menu Reference:** S No 367 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Seminars  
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

The **Teacher Seminar Master Maintenance** module allows authorised Education (EDU) group users to create and maintain seminar master records. A seminar master defines a seminar event that is referenced by teacher seminar assignment processes. Users generate a new system-assigned seminar number, then populate the seminar's description, requestor, speaker, location, associated course, and event dates. All fields are validated before the record is saved.

New seminars are created in "Work" (W) status. The module also supports searching for existing Work-status seminars and updating their details. If a user creates a new seminar number but exits before saving, the Work-status record is automatically deleted.

---

## 2. Scope and Objectives

**In Scope:**
- Authority check on entry (EDU group, level C via GETUSR)
- System-assigned seminar number generation
- Full seminar detail entry with field-level validation
- Search helpers for location, requestor, speaker, and course
- Save (Cmd 07 = Accept) with comprehensive validation
- Cancel/delete for newly created Work-status seminars

**Out of Scope:**
- Seminar assignment to teachers (handled by STC631)
- Status progression beyond "Work" status
- Seminar reporting or enquiry (handled by STC637)

---

## 3. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 367 | STC628CL |

The CL controller (STC628CL) calls GETUSR to verify the user is an EDU group member at minimum level C. If the check fails (ABORT = 'NO'), the module exits. If authorised, STC628 is called with no parameters.

---

## 4. User Interface Description

### Screen STC628-1 — Teacher Seminar Master (Entry)
*(green-screen title: 'Teacher Seminar Master')*

**Purpose:** Entry screen. User enters or searches for a seminar number, or generates a new one.

| Field / Element | Type | Description |
|-----------------|------|-------------|
| Seminar Number | Input | Numeric; enter an existing number or leave at zero for new |
| Description | Display | Auto-populated after a valid seminar number is loaded |

**Available Commands:**
- Cmd 01 = Return (exit module)
- Cmd 03 = Seminar Search (opens STC630)
- Cmd 07 = Accept (at this screen, no effect unless a number is loaded)
- Cmd 09 = New Seminar Number (generates next available number via STC629)

---

### Screen STC628-2 — Teacher Seminar Master (Detail / Maintenance)
*(green-screen title: 'Teacher Seminar Master')*

**Purpose:** Full maintenance screen for a seminar record.

| Field | Type | Description |
|-------|------|-------------|
| Seminar Number | Display | System-assigned; read-only |
| Description | Input | Free-text seminar name/title; mandatory |
| Seminar Requestor | Input | Teacher number; mandatory; name resolved from master |
| Seminar Speaker | Input | Teacher number; name resolved from master |
| Seminar Location | Input | Location/store code; mandatory; name resolved |
| Seminar Course | Input | Course number; mandatory; course name resolved |
| Seminar Start Date | Input | DD/MM/YYYY; mandatory; must be a valid date |
| Seminar End Date | Input | DD/MM/YYYY; mandatory; must be after start date |
| Created By | Display | EDU user ID of creator |
| Created Date | Display | Date of creation |
| Updated By | Display | EDU user ID of last updater |
| Updated Date | Display | Date of last update |

**Available Commands:**
- Cmd 01 = Return (exits; deletes Work record if newly created)
- Cmd 03 = Store/Location Search (opens TBL009)
- Cmd 04 = Requestor Search (opens STC501)
- Cmd 05 = Speaker Search (opens STC501)
- Cmd 06 = Course Search (opens SGM507)
- Cmd 07 = Accept (validate and save)

---

## 5. Navigation and Screen Flow

```
Menu
  └─► STC628CL (CL — GETUSR EDU/C auth check)
        └─► STC628 (RPG)
              └─► STC628-1  [Seminar Master Entry]
                    ├─► Cmd 03 ──► STC630 (Seminar Search) ──► return to STC628-1
                    ├─► Cmd 09 ──► STC629 (New Number) ──► STC628-2 [Seminar Detail]
                    │         ├─► Cmd 03 ──► TBL009 (Location Search) ──► return
                    │         ├─► Cmd 04 ──► STC501 (Requestor Search) ──► return
                    │         ├─► Cmd 05 ──► STC501 (Speaker Search) ──► return
                    │         ├─► Cmd 06 ──► SGM507 (Course Search) ──► return
                    │         ├─► Cmd 07 ──► Validate & Save ──► return to STC628-1
                    │         └─► Cmd 01 ──► Delete new Work record ──► STC628-1
                    └─► Cmd 01 ──► Exit
```

---

## 6. Screen Flow Diagram

```mermaid
flowchart TD
    A([Menu: S No 367]) --> B[STC628CL\nCL Entry\nGETUSR EDU/C Auth]
    B -->|Not authorised| Z([Exit])
    B -->|Authorised| C[STC628-1\nSeminar Master Entry]
    C -->|Cmd 03| D[STC630\nSeminar Search]
    D -->|Selected| C
    C -->|Cmd 09 New| E[STC629\nNew Seminar Number]
    E --> F[STC628-2\nSeminar Master Detail]
    C -->|Existing seminar loaded| F
    F -->|Cmd 03| G[TBL009 Location Search]
    F -->|Cmd 04| H[STC501 Requestor Search]
    F -->|Cmd 05| I[STC501 Speaker Search]
    F -->|Cmd 06| J[SGM507 Course Search]
    G & H & I & J -->|Return| F
    F -->|Cmd 07 Valid| K[Save Seminar\nReturn to STC628-1]
    K --> C
    F -->|Cmd 07 Invalid| L[Show Error\nRemain on STC628-2]
    L --> F
    F -->|Cmd 01 New record| M[Delete Work Record]
    M --> C
    F -->|Cmd 01 Existing| C
    C -->|Cmd 01| N([Exit])
```

*Diagram placeholder: diagrams\fig2_STC628_ScreenFlow.jpg*

---

## 7. Business Rules Summary

| Rule ID | Description | Impact if Violated |
|---------|-------------|-------------------|
| BR-001 | GETUSR authority check — EDU group, level C | Module exits |
| BR-002 | Cmd 09 generates a new system-assigned seminar number | Seminar creation not possible without it |
| BR-003 | Seminar description cannot be blank | Error shown; record not saved |
| BR-004 | Requestor must be a valid teacher (not zero, found in master) | Error shown; record not saved |
| BR-005 | Speaker must be found in Teacher Master if entered | Error shown; record not saved |
| BR-006 | Location must be non-zero and found in reference table | Error shown; record not saved |
| BR-007 | Course must be non-zero and found in course table | Error shown; record not saved |
| BR-008 | Start and end dates must be valid; start must precede end | Error shown; record not saved |
| BR-009 | Seminar number must exist; Cmd 03 provides search | Error if number not found |
| BR-010 | Only Work-status seminars can be edited | Error if not Work status |
| BR-011 | Cmd 01 on new unsaved record deletes the Work record | Cleans up orphaned seminar numbers |

---

## 8. User Stories (Embedded)

### US-001 — Access Control for EDU Users
**As an** education staff member,  
**I want to** be validated as an EDU group user before accessing seminar maintenance,  
**so that** only authorised staff can create or modify seminar records.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:** GETUSR check: EDU group, level C. Not authorised → silent exit. Authorised → entry screen shown.

---

### US-002 — Generate a New Seminar Number
**As an** education staff member,  
**I want to** press Cmd 09 to get a new seminar number,  
**so that** I can create a new seminar with a system-assigned identifier.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:** Cmd 09 assigns next number; Work record created; detail screen opens. Cmd 01 from detail deletes Work record.

---

### US-003 — Enter Seminar Details
**As an** education staff member,  
**I want to** enter all required seminar attributes on the detail screen,  
**so that** the seminar record is complete before saving.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:** All mandatory fields validated. Search helpers available via Cmd 03/04/05/06. Names resolved and displayed.

---

### US-004 — Search for an Existing Seminar
**As an** education staff member,  
**I want to** search for a seminar using Cmd 03,  
**so that** I can retrieve and update existing seminar records.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:** Cmd 03 opens STC630. Work-status seminars load for editing. Non-Work-status seminars show error.

---

### US-005 — Accept (Save) the Seminar Record
**As an** education staff member,  
**I want to** press Cmd 07 to validate and save the seminar,  
**so that** it is confirmed and available for seminar assignments.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:** All validations pass → saved. Any failure → error shown; not saved.

---

### US-006 — Cancel / Delete a Work-Status Seminar
**As an** education staff member,  
**I want to** press Cmd 01 to discard a newly created seminar before saving,  
**so that** unwanted seminar numbers are cleaned up.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:** Cmd 01 on new unsaved record → Work record deleted. Cmd 01 on existing record → return without delete.

---

## 9. Validation Rules

| Rule | Field | Behaviour on Failure |
|------|-------|----------------------|
| Authority check | EDU user, level C | Module exits |
| Seminar number non-zero | Seminar Number | Error shown |
| Seminar record must exist | Seminar Number | Error shown |
| Seminar must be Work status | Seminar Status | Error shown; detail not opened |
| Description not blank | Description | Error shown |
| Requestor not zero | Requestor | Error shown |
| Requestor in Teacher Master | Requestor | Error shown |
| Speaker in Teacher Master | Speaker | Error shown |
| Location not zero | Location | Error shown |
| Location in reference table | Location | Error shown |
| Course not zero | Course | Error shown |
| Course in course table | Course | Error shown |
| Start date valid | Start Date | Error shown |
| End date valid | End Date | Error shown |
| Start date before end date | Start/End Date | Error shown |

---

## 10. Error Messages

| Message | Trigger Condition |
|---------|-------------------|
| The Seminar number can not be zero. | Seminar number is zero on entry screen |
| The requested record is not available. | Seminar number not found |
| This is a new record. Use CMD-1 to bypass record Add. | Seminar number does not exist; about to create |
| The seminar is not in 'WORK' status | Seminar found is not in Work status |
| The requestor cannot be zero. | Requestor field is zero |
| The requestor cannot be found in Teacher Master | Requestor number not in Teacher Master |
| The seminar description cannot be blank. | Description field is blank on accept |
| The speaker cannot be found in Teacher Master | Speaker number not in Teacher Master |
| The location cannot be zero ! | Location field is zero |
| The location cannot be found ! | Location code not in reference table |
| The course cannot be zero ! | Course field is zero |
| The course cannot be found ! | Course number not in course table |
| Invalid Start Date ! | Start date is not a valid calendar date |
| Invalid End Date ! | End date is not a valid calendar date |
| Start Date must be less than End Date ! | Start date ≥ end date |

---

## 11. External Program and File Dependencies

| Program or File | Type | Purpose |
|-----------------|------|---------|
| GETUSR | Called program | Authority check — EDU group, level C |
| STC629 | Called program | Assigns next available seminar number |
| STC630 | Called program | Seminar search helper (Cmd 03 on entry screen) |
| STC501 | Called program | YMS Teacher search (Cmd 04 Requestor, Cmd 05 Speaker) |
| TBL009 | Called program | Store/Location search helper (Cmd 03 on detail screen) |
| SGM507 | Called program | Course search helper (Cmd 06 on detail screen) |
| DATCHG | Utility | Date format conversion |
| DAT505 | Utility | Date century extraction |
| IDATE | Utility | Date validity check |
| SST508 | Utility | Name assembly |
| Seminar Master (STCSEM) | File (update) | Primary seminar data file |
| Teacher Master (STCMST) | File | Validates requestor and speaker |
| Store/Location Reference (TBLSTR) | File | Validates location code |
| Course Code Table (SGMCCT) | File | Validates course number |
| Education User Master (EDUUSR) | File | Provides EDU user number |
| Menu Control | File | Provides school/centre code and screen heading |
| Menu User Profile (MENUPRF) | File | Provides current user's system profile mapping |
| Inventory Date (INVDAT) | File | Provides current inventory/system date |

---

## 12. Security and Authorization

| Action | Required Access | Notes |
|--------|----------------|-------|
| Access the module | GETUSR — EDU group, level C | Enforced by STC628CL |
| Create seminar | EDU level C | Seminar number generated and Work record created |
| Edit seminar | EDU level C + Work status | Work-status check in RPG |
| Delete Work-status seminar | EDU level C | Only during creation (Cmd 01 from detail) |

---

## 13. Data Entities

| Entity | Business Description |
|--------|---------------------|
| Seminar Master | Core entity; one record per seminar; holds all seminar attributes and audit trail |
| Teacher Master | Provides requestor and speaker names |
| Location Reference | Maps location codes to venue names |
| Course Code Table | Maps course numbers to course descriptions |
| Education User Master | Maps system user to EDU user number for audit recording |
| Menu Control | Provides school/centre code and screen heading |

---

## 14. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Stories |
|------|-----------------------------|-----------------|
| Work-status dependency | Only Work-status seminars are editable. Business should document and implement the full lifecycle (Work → Active → Closed). | US-002, US-004, US-005 |
| Speaker not mandatory | The program allows a zero or missing speaker without a mandatory error. Business should confirm if speaker is always required. | US-003 |
| Delete only before acceptance | No delete path for accepted seminars. Business should clarify how to void a finalised seminar. | US-006 |
| No browse list on entry screen | Users must know the seminar number or search. No overview list is available from this module. | US-004 |

---

## 15. Considerations for Modernisation

1. Document and implement a full seminar lifecycle (Work → Active → Closed/Cancelled).
2. Make the speaker field mandatory if business policy requires a speaker for all seminars.
3. Add an explicit void/cancel function for accepted seminars with appropriate authorisation.
4. Provide a browse list of all seminars on the entry screen.
5. Add conflict-checking for double-bookings of venue and speaker.
6. Integrate seminar creation into a broader teacher development management platform.

---

*End of Functional Specification — STC628 Teacher Seminar Master Maintenance*
