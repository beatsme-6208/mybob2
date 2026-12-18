# Business Rules Wiki — Seminar Stock Requisition (STC633)

**Module:** Seminar Stock Requisition  
**Program Group:** STC633CL → STC633  
**Menu Reference:** S No 369 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Seminars  
**Document Version:** 1.0  
**Generated:** December 2026  
**AS/400 Files Downloaded:** None (all source pre-staged)

---

## 1. System Overview

This module allows authorised Education (EDU) group users to initiate a stock requisition for a seminar. The user enters a seminar number (which must be in Work status and must already have teacher assignments), and specifies a purchase expiry date for the requisition. On acceptance, the system calls STC634CL to process the actual stock requisition creation. The module uses the same SCRN2 layout as STC628 (screen ID shown as 'STC628-2' in the DDS), which displays the full seminar detail.

| Program | Type | Purpose |
|---------|------|---------|
| STC633CL | CL Controller | Entry point; validates EDU user at minimum level C via GETUSR; launches STC633 |
| STC633 | RPG | Seminar stock requisition entry with validation |

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 369 | STC633CL |

---

## 3. Business Rules

### BR-001 — EDU User Authority Required
GETUSR checks EDU group at minimum level C. If not authorised, module exits silently.

### BR-002 — Seminar Number Must Be Valid and in Work Status
The seminar must exist and be in Work status. If not found: *"The requested record is not available."* If not in Work status: *"The Seminar must be Work Status !"*

### BR-003 — Seminar Must Have Teacher Assignments
The seminar must have at least one teacher assignment record. If no assignments exist: *"Please assign Teacher to the seminar first !"*

### BR-004 — Purchase Expiry Date Is Mandatory
The purchase expiry date field must not be zero. Error: *"Purchase Expiry Date must be entered !"*

### BR-005 — Purchase Expiry Date Must Be Valid
The entered date must be a valid calendar date. Error: *"Invalid Purchase Expiry Date entered !"*

### BR-006 — Purchase Expiry Date Must Be in the Future
The expiry date must be greater than the current date. Error: *"Purchase Expiry Date must be greater than current date !"*

### BR-007 — Accept Triggers Requisition Creation
On Cmd 07 (Accept) with all validations passed, STC634CL is called with the seminar number and the converted expiry date to create the stock requisition records.

---

## 4. Process Flow

1. User enters seminar number (or searches via Cmd 03).
2. System validates seminar exists, is in Work status, and has assignments.
3. User enters the purchase expiry date.
4. User presses Cmd 07 — system validates the expiry date.
5. If valid, STC634CL is called to create the requisition.
6. Module exits on completion.

---

## 5. Validation Rules

| Rule | Condition | Failure |
|------|-----------|---------|
| Authority check | EDU user level C | Module exits |
| Seminar must exist | Seminar Number | Error shown |
| Seminar must be Work status | Seminar Status | Error shown |
| Seminar must have assignments | Assignment records | Error shown |
| Expiry date must be entered | Purchase Expiry Date | Error shown |
| Expiry date must be valid | Date validity | Error shown |
| Expiry date must be future | Date vs current date | Error shown |

---

## 6. Security and Authorization

| Action | Required Access | Notes |
|--------|----------------|-------|
| Access the module | GETUSR — EDU group, level C | Enforced by STC633CL |
| Create stock requisition | EDU level C | Via STC634CL on Cmd 07 |

---

## 7. Error Messages

| Message | When Shown |
|---------|-----------|
| The Seminar number can not be zero. | Seminar number field is zero |
| The requested record is not available. | Seminar number not found |
| The Seminar must be Work Status ! | Seminar not in Work status |
| Please assign Teacher to the seminar first ! | No teacher assignments exist for the seminar |
| Purchase Expiry Date must be entered ! | Expiry date is zero |
| Invalid Purchase Expiry Date entered ! | Expiry date is not a valid calendar date |
| Purchase Expiry Date must be greater than current date ! | Expiry date is not in the future |

---

## 8. External Interfaces

| Program or File | Purpose |
|-----------------|---------|
| GETUSR | Authority check — EDU group, level C |
| STC630 | Seminar search helper (Cmd 03) |
| STC634CL | Stock requisition creation — called on Cmd 07 Accept |
| IDATE | Date validity check utility |
| DATCHG | Date format conversion utility |
| DAT505 | Date century extraction utility |
| Seminar Master (STCSEM) | Validates seminar number and status |
| Seminar Session Assignments (STCSES) | Checks for existing teacher assignments |
| Education User Master (EDUUSR) | Provides EDU user number |

---

## 9. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|------|-----------------------------|----------------|
| Work-status dependency | Only Work-status seminars can have requisitions created. | BR-002 |
| Assignment pre-requisite | Teachers must be assigned before requisitions can be created. The order of operations is enforced programmatically. | BR-003 |
| Screen ID shared with STC628 | SCRN2 uses 'STC628-2' as the screen ID in the DDS — both modules share the same display format record. Changes to STC628FM.DSPF affect both STC628 and STC633. | All |

---

## 10. Considerations for Modernisation

1. Surface the prerequisite order of operations (create seminar → assign teachers → create requisition) in a guided workflow.
2. Automate expiry date validation feedback in real time.
3. Provide a confirmation of what SKUs will be requisitioned before Cmd 07 is pressed.

---

*End of Business Rules Wiki — STC633 Seminar Stock Requisition*
