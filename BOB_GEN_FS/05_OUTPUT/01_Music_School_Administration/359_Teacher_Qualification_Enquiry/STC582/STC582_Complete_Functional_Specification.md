# Functional Specification — Teacher Qualification Enquiry (STC582)

**Module:** Teacher Qualification Enquiry  
**Program Group:** STC582CL → STC582  
**Menu Reference:** S No 359 — Group 18, Teacher Reports & Enquiries  
**Business Area:** Teacher Administration — Qualifications  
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

The **Teacher Qualification Enquiry** module provides a read-only view of the academic and professional qualifications held by teachers. Users enter a teacher number and teacher type to retrieve a paginated list of all recorded qualifications. Each qualification entry can be selected to view its full detail — including the awarding body's full name, qualification type, grade level, description, date obtained, and a complete audit trail showing who created and last updated the record.

The module supports both YMS (internal) and Non-YMS (external/franchise) teachers. Built-in search helpers allow users to look up teachers by name rather than memorising numeric IDs.

---

## 2. Scope and Objectives

**In Scope:**
- Display all qualifications for a given teacher by number and type
- Provide full detail view per qualification including audit information
- Teacher search helpers for YMS and Non-YMS staff
- Exam board/institution code lookup from the detail screen

**Out of Scope:**
- Adding, editing, or deleting qualification records (handled by a separate maintenance module)
- Printing or exporting the qualification list

---

## 3. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Reports & Enquiries | S No 359 | STC582CL |

The CL controller (STC582CL) passes control immediately to the RPG enquiry program (STC582) with default parameters. There is no program-level authority check in this module.

---

## 4. User Interface Description

### Screen STC582-1 — Teacher Qualification Enquiry (Entry and List)
*(green-screen title: 'Teacher Qualification Enquiry')*

**Purpose:** Entry point for the module. Accepts teacher number and type, then displays the qualification list as a subfile.

| Field / Element | Type | Description |
|-----------------|------|-------------|
| Teacher Number | Input | Numeric; identifies the teacher whose qualifications are to be listed |
| Teacher Type | Input | 1-character code; identifies YMS or Non-YMS category; "?" triggers lookup |
| Teacher Name | Display | Resolved from the teacher master; shown after a valid teacher is identified |
| Teacher Type Description | Display | Resolved from the Teacher Type reference table |
| Board | Subfile display | Exam board/institution code per qualification row |
| Level | Subfile display | Grade or level number |
| Type | Subfile display | Qualification type code |
| Description | Subfile display | Qualification description |
| Obtained Date | Subfile display | Date formatted as DD/MM/YYYY |
| Sel (Selection) | Input | Enter X to open the detail view for that qualification |

**Available Commands:**
- Cmd 01 = Return (exit module)
- Cmd 02 = Search YMS Teacher (opens STC501)
- Cmd 03 = Search Non-YMS Teacher (opens STC621)
- Roll Keys = Page through the qualification list

---

### Screen STC582-2 — Qualification Detail
*(green-screen title: 'Teacher Qualification Enquiry')*

**Purpose:** Shows all fields for a single selected qualification, plus audit information.

| Field | Description |
|-------|-------------|
| Teacher Number | Display — identifies the teacher |
| Teacher Name | Display — full name from master |
| Teacher Type | Display — single-character code |
| Exam Board / Institution | Display — code and resolved full institution name |
| Grade / Level Number | Display |
| Qualification Type | Display |
| Description | Display |
| Obtained Date | Display — formatted DD/MM/YYYY |
| Created By (User ID) | Display — user ID of record creator |
| Created By (Name) | Display — name from user master |
| Created Date | Display |
| Created Time | Display |
| Updated By (User ID) | Display |
| Updated By (Name) | Display — name from user master |
| Updated Date | Display |
| Updated Time | Display |

**Available Commands:**
- Cmd 01 = Return to qualification list
- Cmd 02 = Exam Board/Institution Search (opens SGM512)

---

## 5. Navigation and Screen Flow

```
Menu
  └─► STC582CL (CL entry)
        └─► STC582 (RPG)
              └─► STC582-1  [Entry / Subfile List]
                    ├─► Cmd 02 ──► STC501 (YMS Teacher Search) ──► return to STC582-1
                    ├─► Cmd 03 ──► STC621 (Non-YMS Teacher Search) ──► return to STC582-1
                    ├─► "?" in Type ──► TBLF03 lookup ──► return to STC582-1
                    ├─► X (select row) ──► STC582-2  [Qualification Detail]
                    │         ├─► Cmd 02 ──► SGM512 (Exam Board Search) ──► return to STC582-2
                    │         └─► Cmd 01 ──► return to STC582-1
                    └─► Cmd 01 ──► Exit
```

---

## 6. Screen Flow Diagram

```mermaid
flowchart TD
    A([Menu: S No 359]) --> B[STC582CL\nCL Entry Point]
    B --> C[STC582-1\nTeacher Qualification Enquiry\nEntry / Subfile List]
    C -->|Cmd 02| D[STC501\nYMS Teacher Search]
    C -->|Cmd 03| E[STC621\nNon-YMS Teacher Search]
    C -->|'?' in Type| F[TBLF03\nType Lookup]
    D -->|Teacher selected| C
    E -->|Teacher selected| C
    F -->|Type selected| C
    C -->|X selection| G[STC582-2\nQualification Detail]
    G -->|Cmd 02| H[SGM512\nExam Board Search]
    H -->|Board selected| G
    G -->|Cmd 01| C
    C -->|Cmd 01| I([Exit])
```

*Diagram placeholder: diagrams\fig2_STC582_ScreenFlow.jpg*

---

## 7. Business Rules Summary

| Rule ID | Description | Impact if Violated |
|---------|-------------|-------------------|
| BR-001 | Teacher number must match a master record | Error shown; list not loaded |
| BR-002 | Teacher type must not be blank | Error shown; processing stops |
| BR-003 | Teacher type must be a valid code | Error shown; processing stops |
| BR-004 | All qualifications for the teacher/type are listed in the subfile | No data shown if no qualifications on record |
| BR-005 | Detail view shows complete qualification information | No edit available; display only |
| BR-006 | Detail view includes full audit trail | Missing if user/record not found in master |
| BR-007 | Cmd 02 opens YMS teacher search helper | Teacher number auto-filled on selection |
| BR-008 | Cmd 03 opens Non-YMS teacher search helper | Teacher number auto-filled on selection |
| BR-009 | "?" in Teacher Type opens the type lookup helper | Type code auto-filled on selection |

---

## 8. User Stories (Embedded)

### US-001 — Enter Teacher to View Qualifications
**As a** school administrator or HR staff member,  
**I want to** enter a teacher number and type to load their qualifications,  
**so that** I can review what academic credentials are on record.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given valid inputs, the qualification list loads in the subfile.
- Given an invalid teacher number, error *"Please enter valid teacher number."* is shown.
- Given a blank teacher type, error *"Teacher type must be entered."* is shown.
- Given an invalid type, error *"Teacher type is not valid."* is shown.

---

### US-002 — Browse the Qualification List
**As a** school administrator or HR staff member,  
**I want to** see all qualifications for a teacher in a scrollable list,  
**so that** I can scan credentials at a glance.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Subfile rows show: Board, Level, Type, Description, Obtained Date.
- Roll keys page through records.
- Empty subfile shown if no qualifications exist.

---

### US-003 — View Full Qualification Detail
**As a** HR staff member,  
**I want to** select a qualification to view complete details and audit history,  
**so that** I can verify accuracy and see who recorded the qualification.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Entering X on a row opens the detail screen with all fields.
- Audit trail shows created-by and updated-by IDs, names, dates, and times.
- Cmd 01 returns to the list; Cmd 02 opens exam board search.

---

### US-004 — Search for a YMS Teacher
**As a** school administrator,  
**I want to** search for a YMS teacher by name using Cmd 02,  
**so that** I can locate the correct teacher without knowing the number.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Cmd 02 opens YMS teacher search helper.
- Selecting a teacher auto-fills teacher number; type defaults to YMS.

---

### US-005 — Search for a Non-YMS Teacher
**As a** school administrator,  
**I want to** search for a Non-YMS teacher using Cmd 03,  
**so that** I can find external teachers quickly.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Cmd 03 opens Non-YMS teacher search helper.
- Selecting a teacher auto-fills teacher number; type defaults to Non-YMS.

---

### US-006 — Look Up Teacher Type Using "?"
**As a** school administrator,  
**I want to** type "?" in Teacher Type to open a code lookup,  
**so that** I do not need to memorise teacher type codes.

**Priority:** P2 | **Confidence:** High

**Acceptance Criteria:**
- Entering "?" in Teacher Type opens the lookup helper.
- Selected type is auto-filled.

---

## 9. Validation Rules

| Rule | Field or Condition | Behaviour on Failure |
|------|--------------------|----------------------|
| Teacher number must exist in master | Teacher Number | Error message shown; list not loaded |
| Teacher type must not be blank | Teacher Type | Error message shown |
| Teacher type must be in reference table | Teacher Type | Error message shown |
| Selection field must be "X" | Sel column | Non-X values are cleared; row not processed |

---

## 10. Error Messages

| Message | Trigger Condition |
|---------|-------------------|
| Please enter valid teacher number. | Teacher number not found in YMS or Non-YMS master (depending on type) |
| Teacher type must be entered. | Teacher Type field is blank |
| Teacher type is not valid. | Teacher type code is not in the STCTTY reference table |

---

## 11. External Program and File Dependencies

| Program or File | Type | Purpose |
|-----------------|------|---------|
| STC501 | Called program | YMS teacher search popup (Cmd 02 on entry screen) |
| STC621 | Called program | Non-YMS teacher search popup (Cmd 03 on entry screen) |
| SGM512 | Called program | Exam board/institution search popup (Cmd 02 on detail screen) |
| TBLF03 | Utility | Single-value table lookup (Teacher Type "?" entry) |
| TBLF04 | Utility | Code-to-description table lookup (Teacher Type description) |
| ARR004 | Utility | Name assembly — combines first/last/other name into display name |
| DAT507 | Utility | Date format conversion (YMD ↔ DMY) |
| DATE10 | Utility | Returns current system date with century |
| Teacher Master (YMS) | File | Validates YMS teacher number; provides name fields |
| Teacher Master (Non-YMS) | File | Validates Non-YMS teacher number; provides name fields |
| Qualification Records | File (primary) | All qualification entries keyed by teacher number and type |
| Qualification Records (logical) | Logical file | Keyed access path used for subfile loading |
| Exam Board / Institution Table | File | Resolves exam board code to full institution name |
| User Master | File | Resolves user IDs to display names (audit trail) |
| Menu Control | File | Provides school/centre code and screen control header |

---

## 12. Security and Authorization

| Action | Required Access | Notes |
|--------|----------------|-------|
| Access the module | Menu access only | No program-level authority check in STC582CL or STC582 |
| View qualification list | Read-only | No write operations available |
| View qualification detail | Read-only | Includes audit trail (created-by/updated-by) |

> **Risk:** This module does not implement a programmatic access control check. Any user who can reach the Teacher Reports & Enquiries menu can view all teacher qualifications and their associated audit history. Business should confirm whether menu-level security alone is sufficient, or whether a dedicated authority check (such as SGM580) should be added.

---

## 13. Data Entities

| Entity | Business Description |
|--------|---------------------|
| Teacher (YMS) | Internal YMS teacher record — provides teacher number, type, and full name |
| Teacher (Non-YMS) | External/franchise teacher record — same fields, separate master file |
| Teacher Qualification | Core record: one row per qualification per teacher; keyed by teacher, board, grade, and type |
| Exam Board / Institution | Reference — maps board code to full institution name |
| Teacher Type | Reference table — maps type code to description; validated on entry |
| User Master | System user record — maps user ID to display name for audit fields |
| Menu Control | Provides school/centre code and screen-heading control data |

---

## 14. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Stories |
|------|-----------------------------|-----------------|
| No program-level authority check | Any menu-authorised user can view all teacher qualifications. Consider adding a dedicated access control check. | All |
| Read-only module | Qualification maintenance is not available here. Changes must be made through the dedicated maintenance module. | US-002, US-003 |
| Non-YMS teacher qualification maintenance | External teacher qualification records must be maintained in the Non-YMS master. If that master is incomplete, searches will fail. | US-005 |
| Blank institution name | If an exam board code has no entry in the institution table, the institution name on the detail screen is blank. | US-003 |
| Blank audit user name | If a user ID in created-by/updated-by fields is not in the user master, the name is blank. The ID remains visible. | US-003 |

---

## 15. Considerations for Modernisation

1. Add a program-level authority check (e.g. HR or teacher-admin role) before allowing access to qualification records.
2. Provide a print or export function for the full qualification list.
3. Integrate the qualification view into a broader teacher profile view rather than a standalone enquiry.
4. Enable filtering by qualification type, examining board, or date range.
5. Expose qualification data in a teacher self-service portal.
6. Automate validation that all exam board codes in qualification records resolve to a known institution.

---

*End of Functional Specification — STC582 Teacher Qualification Enquiry*
