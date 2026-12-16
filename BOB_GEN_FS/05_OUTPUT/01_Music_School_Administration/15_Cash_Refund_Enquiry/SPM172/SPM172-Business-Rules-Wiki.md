# School Cash Refund Enquiry
## Business Rules Wiki

**Module:** School Cash Refund Enquiry
**Primary Program:** SPM172
**CSV S No:** 15
**Standard:** Business View v2
**Date:** December 2026

---

## 1. Module Purpose

This screen allows school staff to search for and review cash refund transactions within a specified date range. The results list shows each refund with the refund date, school, reference number, type, name, amount, and approval details. A detailed drill-down view is available for any individual refund record.

---

## 2. User Interface Overview

**Screen 1 -- Cash Refund Enquiry**
(green-screen title: 'SPM172', DDS record format: SCRN1 as subfile controller)

The user enters search criteria at the top of the screen: a from and to date range, an optional student or payer number, and an optional refund type. The list of matching refunds is displayed below the criteria.

**Subfile rows** show: Sel (input), Date, School, Reference, Type, Name, Amount, Approved By.

---

## 3. Navigation and Access

| Action | Key / Entry |
|---|---|
| Return to main menu | Cmd 01 |
| Search for student number | Cmd 02 |
| Search for payer number | Cmd 03 |
| Search for refund type | '?' in the Type field |
| Accept and load results | Cmd 07 |
| Load next page | Cmd 08 |
| Drill into refund detail | Enter 'I' in the selection column |

**Access:** No explicit login check at program entry. Each row in the results list is filtered by school access -- the user can only see refunds for schools they are authorised to view.

---

## 4. Business Rules

### BR-001: Cash Transactions Only

**Rule:** The enquiry shows only cash refund transactions. Other refund types or non-cash tender types are excluded.

**Business Impact:**
- Pass: Only cash refunds appear in the list.
- Fail: Unable to determine from source code.

**Related Stories:** US-001

---

### BR-002: School Access Filter Per Row

**Rule:** Each row in the results list is checked against the user's school access permissions. Refunds for schools the user cannot access are silently excluded from the results.

**Detail:** This check occurs during the subfile load, not at program entry. The same user may see refunds from some schools but not others.

**Business Impact:**
- Pass: The row is included in the results.
- Fail: The row is silently skipped; no error is shown.

**Related Stories:** US-001

---

### BR-003: From Date Minimum Cutoff

**Rule:** The From Date must be on or after 1 January 2001. Earlier dates are rejected.

**Business Impact:**
- Pass: The date range is accepted.
- Fail: 'From Date must be >= 01/01/2001.'

**Related Stories:** US-002

---

### BR-004: To Date Cannot Exceed Today

**Rule:** The To Date must not be greater than the current system date. Future dates are not permitted.

**Business Impact:**
- Pass: The date range is accepted.
- Fail: 'To Date must be <= System Date.'

**Related Stories:** US-002

---

### BR-005: To Date Must Follow From Date

**Rule:** The To Date must be greater than or equal to the From Date.

**Business Impact:**
- Pass: The date range is accepted.
- Fail: 'To Date must be >= From Date.'

**Related Stories:** US-002

---

### BR-006: Reference Number and Type Are Optional Filters

**Rule:** The user may optionally enter a student or payer reference number and a refund type to narrow the results. If left blank, all records within the date range (subject to school access) are shown.

**Business Impact:**
- Pass: Matching records are listed.
- Fail (invalid number): 'Student/Payer # is invalid.'
- Fail (invalid type): 'Student/Payer Type is invalid.'

**Related Stories:** US-003

---

### BR-007: Drill-Down to Refund Detail

**Rule:** Entering 'I' in the selection column of a results row opens the full refund detail screen for that record.

**Business Impact:**
- Pass: The refund detail screen is shown.
- Fail: Unable to determine from source code.

**Related Stories:** US-004

---

## 5. Validation Rules

| Field | Validation | Error Message |
|---|---|---|
| From Date | Must not be zero | 'From Date must be entered.' |
| From Date | Must be >= 01/01/2001 | 'From Date must be >= 01/01/2001.' |
| From Date | Must be a valid date | 'From Date is not valid.' |
| To Date | Must not be zero | 'To Date must be entered.' |
| To Date | Must be a valid date | 'To Date is not valid.' |
| To Date | Must be >= From Date | 'To Date must be >= From Date.' |
| To Date | Must be <= system date | 'To Date must be <= System Date.' |
| Refund Type | If entered, must be a valid type code | 'Student/Payer Type is invalid.' |
| Reference Number | If entered, must exist in the relevant master | 'Student/Payer # is invalid.' |

---

## 6. Process Flow (Business View)

1. The user opens the Cash Refund Enquiry screen. The system pre-fills the From Date with the first day of the current month and the To Date with today.
2. The user may change the date range, enter a student or payer number (optional), and select a refund type (optional).
3. After pressing Cmd 07 (Accept), the system validates the search criteria and loads matching refund records.
4. For each record loaded, the system checks the user's school access. Records for inaccessible schools are excluded without notification.
5. The user reviews the results list. Each row shows the refund date, school, reference, type, name, amount, and approval details.
6. To view the full detail of a refund, the user enters 'I' in the selection column of the row and presses Enter.
7. The refund detail screen opens. After closing the detail, the user returns to the results list.

---

## 7. Data Entities (Business View)

| Entity | Business Purpose |
|---|---|
| Cash Refund Transactions | The source records read to populate the results list (AR tender records, cash type only) |
| Payment Reference Header | Links each tender record to the refund reference and type |
| Refund Approval Header | Provides the approval number and approver name for each refund |
| Student Master | Resolves a student reference number to a name |
| Payer Master | Resolves a non-student payer reference number to a name |
| Refund Type Reference | Validates and describes the refund type code |
| School Access Control | Determines which schools' records the user can see |

---

## 8. External Interfaces

| Program / File | Purpose |
|---|---|
| SGM527 (School Access Check) | Per-row check; records for inaccessible schools are excluded |
| SST501 (Student Number Search) | Popup for finding a student number |
| SPM512 (Payer Number Search) | Popup for finding a non-student payer number |
| SPM957 (Refund Detail Drill-down) | Full detail view opened on 'I' selection |
| SST508 (Get Name) | Resolves student or payer number to full name |
| Refund Type Reference Table | Validates and describes the type code |

---

## 9. Error Handling

Error messages are displayed on row 20 of the screen in red blinking format. The user must correct the offending field and press Cmd 07 again.

---

## 10. Known Gaps and Open Questions

- Two error messages (ERR,7 'please enter number' and ERR,8 'type must be entered') are defined but no explicit triggering condition was identified in the visible RPG source. They may be triggered by edge cases not reached in the analysed code path.
- SPM957 (the detail drill-down) was available as a staged source file but was not fully analysed for this document.
- The screen shows a maximum of 10 rows per page. The 'load more' (Cmd 08) loads the next page; there is no 'previous page' navigation in the standard READC pattern.

---

## 11. Modernisation Notes

- The enquiry performs multiple chain/read operations per row during the subfile load (SPMPYHL3, SPMRFHL1, SSTMST/SPMPAY, SCHUSR). For high-volume date ranges, this creates a sequential-read-with-chain pattern that would benefit significantly from an SQL-based query.
- The school access check (SGM527) is performed per row during the load. If the user has access to only a few schools, many records may be read and discarded before the page is filled.

---

## 12. Glossary

| Term | Definition |
|---|---|
| Cash Refund | A refund transaction settled in cash (tender type = 1) with transaction type 35 |
| Reference Number | The student number (type 1) or payer account number (type 0) associated with the refund |
| Refund Type | Indicates whether the refund is for a student ('1') or a non-student payer ('0') |
| Approval | The authorisation number and approver name recorded when the refund was approved |
| School Access | The list of schools the current user is permitted to view, enforced per row |
