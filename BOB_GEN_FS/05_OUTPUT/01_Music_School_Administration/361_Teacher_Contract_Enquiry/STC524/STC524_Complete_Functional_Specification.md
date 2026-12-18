# Functional Specification — Teacher Contract Enquiry (STC524)

**Module:** Teacher Contract Enquiry  
**Program Group:** STC524CL → STC524  
**Menu Reference:** S No 361 — Group 18, Teacher Reports & Enquiries  
**Business Area:** Teacher Administration — Contracts  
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

The **Teacher Contract Enquiry** module provides a read-only view of teacher contract records. Users with School Administration access (level 1 or above) can search for contracts by starting teacher number and filter by contract status (Active, Inactive, or All). An optional teacher name search helper is available. The list shows each contract's type, start date, and end date. Selecting a contract opens a full detail screen showing the contract type description, dates, and a complete audit trail of who created and last updated the record.

The module supports the administrative need to view contractual engagement terms for teachers without risk of accidental modification.

---

## 2. Scope and Objectives

**In Scope:**
- Authority check on entry (SCH, level 1 via SGM580)
- Display filtered teacher contract list with Active/Inactive/All status filter
- YMS teacher name search helper
- Full contract detail view with audit trail and contract type description

**Out of Scope:**
- Adding, editing, or deleting contract records (handled by Teacher Contract Maintenance, S No 303)
- Non-YMS teacher contract viewing

---

## 3. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Reports & Enquiries | S No 361 | STC524CL |

The CL controller (STC524CL) calls SGM580 to verify the user is a valid SCH user at level 1 or above. If authorised, STC524 is called with teacher number starting at 99999 (RPG uses this to show all teachers on initial load) and blank contract type/effective date.

---

## 4. User Interface Description

### Screen STC524 — Search Teacher Contract (Entry and List)
*(green-screen title: 'Search Teacher Contract')*

**Purpose:** Entry and browse screen. User sets filters and browses the contract list subfile.

| Field / Element | Type | Description |
|-----------------|------|-------------|
| Start at Teacher Number | Input | Numeric; positions the list at this teacher number |
| Show Records with Status | Input | "A" = Active (default), "I" = Inactive, Blank = All |
| Teacher Name | Display | Resolved name of the teacher at the starting number |
| Sel (Selection) | Input | "X" = open full detail view |
| Teacher Number | Subfile display | Teacher's numeric identifier |
| Teacher Name | Subfile display | Assembled full name from master |
| Contract Type | Subfile display | 1-character contract type code |
| Start Date | Subfile display | Contract start date (DD/MM/YYYY) |
| End Date | Subfile display | Contract end date (DD/MM/YYYY) |

**Available Commands:**
- Cmd 01 = Return (exit module)
- Cmd 02 = Search Teacher by name (opens STC501)
- Roll Keys = Page through records

---

### Screen STC524-2 — Teacher Contract Details
*(green-screen title: 'Teacher Contract Details')*

**Purpose:** Full detail view for a selected contract record.

| Field | Description |
|-------|-------------|
| Teacher Number | Display — identifier |
| Teacher Name | Display — full name from master |
| Teacher Contract Type | Display — 1-character code |
| Contract Type Description | Display — from STNCNT reference table |
| Contract Start Date | Display — formatted DD/MM/YYYY |
| Contract Expired Date | Display — formatted DD/MM/YYYY |
| Creation By (User ID) | Display |
| Creation By (Name) | Display — from user master |
| Creation Date/Time | Display |
| Updated By (User ID) | Display |
| Updated By (Name) | Display — from user master |
| Updated Date/Time | Display |

**Available Commands:**
- Cmd 01 = Return to list

---

## 5. Navigation and Screen Flow

```
Menu
  └─► STC524CL (CL — SGM580 auth check)
        └─► STC524 (RPG)
              └─► STC524 List Screen  [Search Teacher Contract]
                    ├─► Cmd 02 ──► STC501 (YMS Teacher Search) ──► return to list
                    ├─► X (select row) ──► STC524-2  [Teacher Contract Details]
                    │         └─► Cmd 01 ──► return to list
                    └─► Cmd 01 ──► Exit
```

---

## 6. Screen Flow Diagram

```mermaid
flowchart TD
    A([Menu: S No 361]) --> B[STC524CL\nCL Entry\nSGM580 Auth Check]
    B -->|Not authorised| Z([Exit])
    B -->|Authorised| C[STC524 List Screen\nSearch Teacher Contract]
    C -->|Cmd 02| D[STC501\nYMS Teacher Search]
    D -->|Teacher selected| C
    C -->|X selection| E[STC524-2\nTeacher Contract Details]
    E -->|Cmd 01| C
    C -->|Cmd 01| F([Exit])
```

*Diagram placeholder: diagrams\fig2_STC524_ScreenFlow.jpg*

---

## 7. Business Rules Summary

| Rule ID | Description | Impact if Violated |
|---------|-------------|-------------------|
| BR-001 | SGM580 authority check required (SCH, level 1) | Module exits without showing data |
| BR-002 | Start teacher number positions the list | No impact if zero — all records shown |
| BR-003 | Status filter — A (Active), I (Inactive), Blank (All); defaults to A | Incorrect records shown if logic fails |
| BR-004 | Subfile shows contract type, start date, end date per row | Name blank if teacher not in master |
| BR-005 | Detail screen shows full contract plus contract type description | Display only; no edit |
| BR-006 | Detail screen includes audit trail (created/updated by) | Name blank if user not in master |
| BR-007 | Cmd 02 opens YMS teacher search; status filter cleared to blank | List reloads from selected teacher |
| BR-008 | Contract type code resolved to description from reference table | Description blank if code not found |

---

## 8. User Stories (Embedded)

### US-005 — Authority Check on Entry
**As a** school administrator or HR staff member,  
**I want to** be validated before accessing contract records,  
**so that** teacher contract data is protected.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- SGM580 check: SCH user level 1 or above.
- Not authorised → silent exit.
- Authorised → enquiry screen shown.

---

### US-001 — Search for Teacher Contract Records
**As a** school administrator,  
**I want to** enter a starting teacher number and status filter to position the list,  
**so that** I find relevant contracts efficiently.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Start teacher number positions the list.
- Status "A" shows Active; "I" shows Inactive; Blank shows all.
- Default status on entry is "A".

---

### US-002 — Browse the Contract List
**As a** school administrator,  
**I want to** browse the filtered contract list,  
**so that** I can scan contract types and dates.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Subfile columns: Teacher Number, Name, Contract Type, Start Date, End Date.
- Roll keys page through records.

---

### US-003 — View Full Contract Detail
**As a** HR staff member,  
**I want to** select a contract to view full details and audit history,  
**so that** I can verify contractual terms and see who recorded them.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- "X" selection opens STC524-2 with all fields.
- Contract type code and description shown.
- Audit trail: created-by and updated-by IDs, names, dates, times.
- Cmd 01 returns to list.

---

### US-004 — Search for a Teacher by Name
**As a** school administrator,  
**I want to** search by teacher name using Cmd 02,  
**so that** I find contracts without memorising the teacher number.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Cmd 02 opens STC501.
- Selecting a teacher reloads list from that teacher with status cleared (all contracts shown).
- Cancelling leaves list unchanged.

---

## 9. Validation Rules

| Rule | Field or Condition | Behaviour on Failure |
|------|--------------------|----------------------|
| Authority check | SGM580 — SCH, level 1 | Module exits |
| Teacher number for name | Teacher Number | Name blank if not in master |
| Status filter | A / I / Blank | Invalid values treated as blank |
| Selection field | Sel — must be "X" | Non-X values cleared silently |

---

## 10. Error Messages

No explicit error messages are defined in STC524. The authority check failure causes silent exit via STC524CL.

---

## 11. External Program and File Dependencies

| Program or File | Type | Purpose |
|-----------------|------|---------|
| SGM580 | Called program | Authority check — SCH, level 1 |
| STC501 | Called program | YMS teacher name search popup (Cmd 02) |
| SST508 | Utility | Name assembly (first/last/other → display name) |
| DAT507 | Utility | Date format conversion (YMD ↔ DMY) |
| DATE10 | Utility | Returns current system date with century |
| TBLF04 | Utility | Resolves contract type code to description (STNCNT table) |
| Teacher Contract Records | File (primary) | All teacher contract records |
| Teacher Master (YMS) | File | Retrieves teacher name |
| User Master | File | Resolves user IDs to display names |
| Menu Control | File | Provides school/centre code and screen heading |

---

## 12. Security and Authorization

| Action | Required Access | Notes |
|--------|----------------|-------|
| Access the module | SGM580 — SCH, level 1 | Enforced by STC524CL |
| View contract list | Read-only | No write operations |
| View contract detail | Read-only | Includes contractual terms and audit trail |

> **Note:** Level 1 is the base School Administration access level. Business should confirm that this is an appropriate gate for viewing contractual data.

---

## 13. Data Entities

| Entity | Business Description |
|--------|---------------------|
| Teacher Master | YMS teacher record — provides name fields |
| Teacher Contract | Core record — one per contract term per teacher; holds type, dates, and audit trail |
| Contract Type Reference | Maps type codes to descriptions (STNCNT table) |
| User Master | Maps user IDs to display names for audit fields |
| Menu Control | Provides school/centre code and screen-heading control data |

---

## 14. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Stories |
|------|-----------------------------|-----------------|
| Level 1 access scope | All SCH level 1 users can view all teacher contracts. Business should confirm acceptable. | US-005 |
| Read-only module | Contract maintenance is not available here (S No 303). | All |
| Derived Active/Inactive status | Status is not stored; it is calculated from end date vs current date at runtime. Zero end date = Active. | US-001, US-002 |
| Teacher name blank | Blank if teacher number has no master record. | US-002, US-003 |
| Audit user name blank | Blank if user removed from user master. | US-003 |
| Contract type description blank | Blank if code not found in STNCNT reference table. | US-003 |

---

## 15. Considerations for Modernisation

1. Consider role-based access to separate HR and school admin contract views.
2. Store contract status as a maintained field for consistency and performance.
3. Provide a print or export option for the contract list.
4. Add a date-range filter to identify expiring contracts.
5. Implement proactive expiry notifications.
6. Surface contract records within a broader teacher profile view.

---

*End of Functional Specification — STC524 Teacher Contract Enquiry*
