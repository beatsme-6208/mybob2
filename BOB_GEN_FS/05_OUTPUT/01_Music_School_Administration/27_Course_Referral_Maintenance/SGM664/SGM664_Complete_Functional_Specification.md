# SGM664 - Course Referral Maintenance
## Complete Functional Specification

**Module:** SGM664  
**Menu Description:** Course Referral Maintenance  
**Primary Controller:** SGM664CL  
**Area:** Music School Administration  
**Document Version:** 1.0  
**Generated:** December 2026 (Session 27)  
**Source:** Live IBM i - BIBASSRC/SCSRC  

---

## 1. Executive Summary

Course Referral Maintenance (SGM664) manages Course-School Referral records (SGMCRF), which define the arrangement by which a course code is referred to a specific school from a given effective date. This module allows school staff to view, add, and navigate these referral records. Record maintenance (add/change) is delegated to SGM665 which is called on Cmd07 Accept or Cmd09 Add. The SGM664 screen primarily serves as a navigation and entry-point screen.

**Screen structure:**
- **SCRN1** (green-screen title: 'Course Referral Maintenance' inferred, program ID SGM664-1, DDS record format: SCRN1) - entry, navigation, and trigger screen.

**Important note:** SGM664CL passes PRGNM='SWS556' (not 'SGM664') to SGM580. This is intentional per the AGENTS.md rule (SGM664CL auth quirk).

---

## 2. System Context

| Item | Value |
|---|---|
| Program ID | SGM664 |
| Controller CLP | SGM664CL |
| Menu entry | Course Referral Maintenance |
| Author | TeeCH |
| Written date | 26 March 2010 |
| Source file | BIBASSRC/SCSRC |
| Lines of source | ~300 |

---

## 3. Source Files Inventory

| File | Type | Lines | Description |
|---|---|---|---|
| SGM664CL | CLP | 32 | Controller - auth via SGM580 (PRGNM='SWS556'), calls SGM664 |
| SGM664 | RPG OPM | ~300 | Course Referral Maintenance |
| SGM664FM | DDS DSPF | ~180 | SCRN1 (navigation + trigger) |

---

## 4. Authentication Quirk

SGM664CL calls SGM580 with PRGNM='SWS556' instead of 'SGM664'. This means the access check is performed against the SWS556 program entry in the school access control, not against SGM664. This is an intentional design decision documented in source, not an error.

---

## 5. Screen Flow

```
SGM664CL (auth via SGM580 with PRGNM='SWS556')
  |
  +-- SGM664 (Main Program)
       |
       +-- SCRN1: Course Referral Entry/Navigation
             |
             +-- Cmd01: Return
             +-- Cmd02: Search School --> calls TBL009
             +-- Cmd03: Search Course --> calls SGM507
             +-- Cmd04: Search Referral record --> calls SGM666
             +-- Cmd07: Accept (validate then call SGM665 for record maintenance)
             +-- Cmd09: Add New record (calls SGM665 directly with 'A' response)
             +-- Roll keys: Navigate SGMCRF
```

---

## 6. Screen Descriptions

### SCRN1
(green-screen ID SGM664-1, DDS record format: SCRN1)

Key input fields: Course Code (CCODE, 8A), School Number (SCH#, 6Y0), Effective Date (SDATE, 8Y0 DMY).

Command keys: Cmd01=Return, Cmd02=Search School (TBL009), Cmd03=Search Course (SGM507), Cmd04=Search Referral (SGM666), Cmd07=Accept, Cmd09=Add.

---

## 7. Business Rules

### BR-001: Authentication via SWS556 program key
SGM664CL authenticates using PRGNM='SWS556'. Access is controlled by the SWS556 entry in the school access level table, not SGM664.

### BR-002: Course code required and valid
Course code (CCODE) must not be blank (ERR,01). It must exist in SGMCCT via SGMCCTL1 (ERR,02). On success, the course number and description are auto-populated.

### BR-003: School required and valid
School number must be non-zero (ERR,3) and must exist in TBLSTR (ERR,4). School name auto-populated on success.

### BR-004: Effective date required, valid format, and valid business date
Effective date must be non-zero (ERR,5), must be valid DDMMYYYY (SGM525 check, ERR,6), and must pass the SST510 business date check. The date is converted from DMY to YMD (EFFDTE) for storage.

### BR-005: Duplicate referral record blocked
Before saving, the composite key (CRSNUM + SCH# + EFFDTE) is checked against SGMCRF. If a record already exists, ERR,08 is shown ('Record already exist, please check').

### BR-006: Actual maintenance delegated to SGM665
When validation passes on Cmd07 Accept (RESPON = blank, navigate to NXTACT), or Cmd09 sets RESPON='A' (add), SGM665 is called with the user number, response code, course number, school number, and effective date. SGM665 handles the actual write operation and any further editing. After SGM665 returns, SCRN1 is cleared and control returns to the navigation loop.

---

## 8. Error Messages (verbatim from source)

| Index | Text |
|---|---|
| ERR,01 | Course Code must not be blank ! |
| ERR,02 | Course Code not exist ! |
| ERR,3 | Store / School must not be blanks ! |
| ERR,4 | Store / School not exist, please check ! |
| ERR,5 | Effective Date must be entered ! |
| ERR,6 | Date format invalid, please check ! |
| ERR,7 | (SST510 message passed through) |
| ERR,08 | Record already exist, please check ! |

---

## 9. Database Files

| File | Type | Key | Access | Description |
|---|---|---|---|---|
| SGM664FM | DSPF | -- | CF | Display file |
| MENUCTL | PF | 1 | CHAIN | Screen header |
| TBLSTR | PF | STRNUM | CHAIN | Store/School master |
| SGMCRF | PF | CRSNUM+SCH#+EFFDTE | CHAIN/READ/READP | Course Referral File |
| SGMCCT | PF | SGCNUM | CHAIN | Course Master |
| SGMCCTL1 | LF | SGCSNM | CHAIN | Course Master by Short Name |

---

## 10. External Dependencies

| Program | Library | Status | Purpose |
|---|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available | Authentication (PRGNM='SWS556') |
| DAT508 | BIBASSRC/CTLSRC | Available (CTLSRC) | System date with century |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) | Date format conversion |
| TBL009 | Unknown | Not confirmed in BIBASSRC | School number lookup popup |
| SGM507 | BIBASSRC/SCSRC | Available | Course code search popup |
| SGM666 | BIBASSRC/SCSRC | Available | Course referral search popup |
| SGM525 | BIBASSRC/SCSRC | Available | Date validity check |
| SST510 | BIBASSRC/SCSRC | Available | Business date validation |
| SGM665 | BIBASSRC/SCSRC | Available | Course referral record maintenance (actual write) |

---

## 11. Known Gaps

- TBL009 (school number popup used in Cmd02) source was not confirmed in BIBASSRC. This may be from an external system.
- SGM665 is the actual maintenance program for SGMCRF writes. SGM664 serves only as the entry/navigation shell.

---

## 12. Diagram Index

| Figure | Filename | Description |
|---|---|---|
| Fig 1 | diagrams/fig1_process_flow.jpg | SCRN1 process flow |
| Fig 2 | diagrams/fig2_component_graph.jpg | Component graph |
| Fig 3 | diagrams/fig3_call_hierarchy.jpg | Call hierarchy |
| Fig 4 | diagrams/fig4_erd.jpg | ERD |

---

## 13. Process Flow Diagram

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 14. Component Graph Diagram

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 15. Call Hierarchy Diagram

![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

---

## 16. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)
