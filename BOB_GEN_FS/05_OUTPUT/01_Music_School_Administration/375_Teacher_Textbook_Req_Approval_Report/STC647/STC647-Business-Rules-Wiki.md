# Business Rules Wiki — Teacher Textbook Req Approval Report (STC647)

**Module:** Teacher Textbook Req Approval Report  
**Program Group:** STC647 (no CL controller — called directly)  
**Menu Reference:** S No 375 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Textbook Requisitions  
**Document Version:** 1.0  
**Generated:** December 2026  
**AS/400 Files Downloaded:** None (all source pre-staged)

---

## 1. System Overview

This module provides a print screen for generating the Teacher Textbook Requisition Approval Report for a specified seminar. Users enter or search for a seminar that is in Pending (P) status, review the seminar details (course, trainer, location), and press Cmd 07 to submit the print job via STC648. Users can also drill into the seminar stock inquiry (Cmd 05 → STC638) to review the requisition records before printing.

**Note:** This module has no CL controller. It is called directly by the menu. There is no programmatic authority check in STC647.

| Program | Type | Purpose |
|---------|------|---------|
| STC647 | RPG | Print prompt for Teacher Textbook Req Approval Report; calls STC648 to print |

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 375 | STC647 (no CL) |

---

## 3. Business Rules

### BR-001 — No Authority Check
STC647 has no CL controller and no programmatic authority check. Access is controlled by menu authority only.

### BR-002 — Seminar Must Be in Pending Status
The seminar must be in Pending (P) status to generate the approval report. If not found: *"Invalid Seminar Number !"* If not in Pending status: *"Seminar is not in pending status !"*

### BR-003 — Seminar Detail Shown Before Printing
The screen displays the seminar's course number and name, trainer number and name, and location number and name. These are resolved from the respective reference tables.

### BR-004 — Cmd 05 Drills into Seminar Stock Inquiry
Pressing Cmd 05 opens STC638 (inquiry mode) for the loaded seminar, allowing users to review the requisition records before printing.

### BR-005 — Cmd 07 Submits the Print Job
Pressing Cmd 07 calls STC648 with the seminar number to generate the approval report.

---

## 4. Screen Description

### Screen STC647 — Printing Of Teacher Purchase Approval Rpt
*(green-screen title: 'Printing Of Teacher Purchase Approval Rpt')*

| Field | Type | Description |
|-------|------|-------------|
| Seminar Number | Input | Enter known or use Cmd 03 to search |
| Course Number + Name | Display | Resolved from course table |
| Trainer Number + Name | Display | Resolved from teacher master |
| Location Number + Name | Display | Resolved from location reference |

**Commands:** Cmd 01 = Return, Cmd 03 = Seminar Search (STC630, Pending status filter), Cmd 05 = Seminar Detail (STC638), Cmd 07 = Print (STC648)

---

## 5. Validation Rules

| Rule | Condition | Failure |
|------|-----------|---------|
| Seminar must not be zero | Seminar Number | Program skips to start |
| Seminar must be found | Seminar Number | Error shown |
| Seminar must be Pending status | Seminar Status | Error shown |

---

## 6. Error Messages

| Message | When Shown |
|---------|-----------|
| Invalid Seminar Number ! | Seminar not found |
| Seminar is not in pending status ! | Status is not P |

---

## 7. External Interfaces

| Program or File | Purpose |
|-----------------|---------|
| STC630 | Seminar search helper (Cmd 03; called with 'P' status filter) |
| STC638 | Seminar stock inquiry drill-down (Cmd 05) |
| STC648 | Report generation program (Cmd 07) |
| Seminar Master (STCSEM) | Seminar header data |
| Course Code Table (SGMCCT) | Course name |
| Teacher Master (STCMST) | Trainer name |
| Store/Location Reference (TBLSTR) | Location name |

---

## 8. Known Gaps and Business Risks

| Area | What Business Needs to Know |
|------|-----------------------------|
| No authority check | Any user who can access the menu option can print the approval report. Business should consider adding an authority check. |
| No CL controller | The module is called directly. There is no wrapping CL for pre-processing or error handling. |
| Pending status only | Only P-status seminars can be reported. Business should confirm what moves a seminar to Pending status. |

---

*End of Business Rules Wiki — STC647 Teacher Textbook Req Approval Report*
