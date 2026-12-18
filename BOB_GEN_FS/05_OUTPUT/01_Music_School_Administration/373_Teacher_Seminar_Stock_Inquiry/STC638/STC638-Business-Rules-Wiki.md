# Business Rules Wiki — Teacher Seminar Stock Inquiry (STC638)

**Module:** Teacher Seminar Stock Inquiry  
**Program Group:** STC638CL → STC638  
**Menu Reference:** S No 373 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Textbook Requisitions  
**Document Version:** 1.0  
**Generated:** December 2026  
**AS/400 Files Downloaded:** None (all source pre-staged)

---

## 1. System Overview

This module displays a list of teacher textbook requisition records associated with a seminar. Users enter or search for a seminar number; the system shows the seminar's course, requestor, trainer, and location, then lists all assigned members with their requisition details (member number, name, type, start/expiry dates, requisition number, and status). Users can view individual requisition details (via "I") or select a record for downstream processing (via "X"). The module can also be called directly from STC637 or STC647.

| Program | Type | Purpose |
|---------|------|---------|
| STC638CL | CL Controller | Entry point; validates EDU user at minimum level C via GETUSR; launches STC638 |
| STC638 | RPG Enquiry | Seminar stock requisition subfile list; supports selection and detail inquiry |

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 373 | STC638CL |

> **Note:** STC638 is also called directly by STC637 (Cmd 03 on detail) and STC647 (Cmd 05).

---

## 3. Business Rules

### BR-001 — EDU User Authority Required
GETUSR checks EDU group at minimum level C.

### BR-002 — Seminar Number Must Be Valid
If the seminar number is not found, error: *"Serminar# is not valid."* (note: "Serminar" is a verbatim source typo).

### BR-003 — Subfile Shows All Requisition Records for the Seminar
Each row shows: Member Number, Member Name (from member master), Requisition Type, Start Date, Expiry Date, Requisition Number, and Requisition Status.

### BR-004 — "I" Selection Opens Requisition Detail
Entering "I" beside a row opens STC639 for the full requisition detail inquiry.

### BR-005 — "X" Selection Returns the Record to the Calling Program
If the module is called in selection mode (not inquiry mode), entering "X" returns the requisition's member number to the calling program.

### BR-006 — When in Inquiry Mode, "X" Is Not Available
When STC638 is called with the inquiry flag ('Y'), selection mode is suppressed. Only "I" for detail inquiry is available.

### BR-007 — Cmd 03 Opens Seminar Search
From the main screen, Cmd 03 is available only when NOT in inquiry mode, to search for a seminar using STC630.

---

## 4. Screen Description

### Screen STC638 — Teacher Seminar Textbook Request Inquiry
*(green-screen title: 'Teacher Seminar Textbook Request Inquiry')*

Header fields: Seminar Number, Course, Requestor, Trainer, Location.

Subfile columns: Sel | Member# | Name | Type | Start Date | Expiry Date | Request# | Status

**Commands:** Cmd 01 = End, Cmd 03 = Seminar Search (not in inquiry mode), I = Detail Inquiry (STC639)

---

## 5. Validation Rules

| Rule | Condition | Failure |
|------|-----------|---------|
| Authority check | EDU user level C | Module exits |
| Seminar must be valid | Seminar Number | Error shown |
| Selection must be blank, 'I', or 'X' | Sel column | Non-I/X values cleared |

---

## 6. Error Messages

| Message | When Shown |
|---------|-----------|
| Serminar# is not valid. | Seminar number not found (note: "Serminar" is a verbatim typo) |

---

## 7. External Interfaces

| Program or File | Purpose |
|-----------------|---------|
| GETUSR | Authority check |
| STC630 | Seminar search helper |
| STC639 | Requisition detail inquiry (I selection) |
| Seminar Master (STCSEM) | Seminar header data |
| Seminar Requisition Header logical file (STCSRHL1) | Lists all requisitions by seminar |
| Member Master (MKTCIR) | Member names |
| Course Code Table (SGMCCT) | Course name |
| Location Reference (TBLSTR) | Location name |
| Teacher Master (STCMST) | Requestor and trainer names |
| Menu User Profile (MENUPRF) | Current user profile lookup |

---

## 8. Known Gaps

| Area | What Business Needs to Know |
|------|-----------------------------|
| Typo in error message | "Serminar# is not valid." is a verbatim typo visible to users. |
| Dual-mode design | STC638 operates in inquiry or selection mode depending on the calling flag. The same program is used both for the menu entry and for drill-down from STC637/STC647. |

---

*End of Business Rules Wiki — STC638 Teacher Seminar Stock Inquiry*
