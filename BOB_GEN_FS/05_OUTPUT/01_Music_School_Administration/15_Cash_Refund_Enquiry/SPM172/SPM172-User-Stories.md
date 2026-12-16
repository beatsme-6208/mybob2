# School Cash Refund Enquiry
## User Stories

**Module:** School Cash Refund Enquiry
**Primary Program:** SPM172
**CSV S No:** 15
**Standard:** Business View v2
**Date:** December 2026

---

## Epic Summary

| Epic | Description | Stories |
|---|---|---|
| EP-01 | Access | US-001 |
| EP-02 | Date Range Search | US-002 |
| EP-03 | Filtered Search | US-003 |
| EP-04 | Drill-Down | US-004 |

---

## EP-01: Access

### US-001: View Cash Refunds Filtered by School Access

**As a** school cashier or administrator,
**I want** to see cash refunds only for schools I am authorised to access,
**So that** I cannot view or extract refund data from schools outside my responsibility.

**Given** I open the Cash Refund Enquiry screen,
**When** the system loads refund records,
**Then** only records from schools I am authorised to access are shown; records from other schools are excluded without notification.

**Screen:** (green-screen title: 'SPM172', DDS record format: SCRN1)

---

## EP-02: Date Range Search

### US-002: Search Refunds by Date Range

**As a** school cashier or administrator,
**I want** to search for cash refunds within a specified date range,
**So that** I can review all refunds processed in a given period.

**Given** I enter a valid From Date and To Date and press Cmd 07,
**When** matching records exist,
**Then** the results list shows all accessible cash refunds within the date range.

**Given** I enter a From Date before 01/01/2001,
**When** I press Cmd 07,
**Then** the system shows 'From Date must be >= 01/01/2001.'

**Given** I enter a To Date greater than today,
**When** I press Cmd 07,
**Then** the system shows 'To Date must be <= System Date.'

**Given** I enter a To Date that is earlier than the From Date,
**When** I press Cmd 07,
**Then** the system shows 'To Date must be >= From Date.'

**Screen:** (green-screen title: 'SPM172', DDS record format: SCRN1)

---

## EP-03: Filtered Search

### US-003: Narrow Results by Student, Payer, or Refund Type

**As a** school cashier or administrator,
**I want** to filter the results by student number, payer number, or refund type,
**So that** I can quickly find a specific person's refund transactions.

**Given** I enter a student number and press Cmd 07,
**When** the student number is valid,
**Then** only refunds associated with that student are shown.

**Given** I press Cmd 02 to search for a student number,
**When** I select a student from the popup,
**Then** the student number and type are populated and the results are filtered accordingly.

**Given** I press Cmd 03 to search for a payer number,
**When** I select a payer from the popup,
**Then** the payer number and type are populated and the results are filtered accordingly.

**Given** I enter a type code that is not valid,
**When** I press Cmd 07,
**Then** the system shows 'Student/Payer Type is invalid.'

**Given** I enter a reference number that does not exist in the student or payer master,
**When** I press Cmd 07,
**Then** the system shows 'Student/Payer # is invalid.'

**Screen:** (green-screen title: 'SPM172', DDS record format: SCRN1)

---

## EP-04: Drill-Down

### US-004: View Full Details of a Specific Refund

**As a** school cashier or administrator,
**I want** to open the full detail view for a specific refund record,
**So that** I can see all information about that refund including payment references and approval status.

**Given** I see a refund record in the results list that I want to investigate,
**When** I enter 'I' in the selection column for that row and press Enter,
**Then** the full refund detail screen opens showing all associated refund information.

**Given** I close the refund detail screen,
**When** I return to the results list,
**Then** the results list is still shown with the same search criteria.

**Screen:** (green-screen title: 'SPM172', DDS record format: SCRN1 / subfile SCRN2)

---

## Dependency Summary

| Program | Availability |
|---|---|
| SGM527 (School Access Check) | Available |
| SST501 (Student Number Search) | Available |
| SPM512 (Payer Number Search) | Available |
| SPM957 (Refund Detail Drill-down) | Available |
| SST508 (Get Name) | Available |
| DAT507 (Date Format Conversion) | Available (CTLSRC) |
| DAT508 (Current Date) | Available (CTLSRC) |
| DAT512 (8-digit Date Builder) | Available (CTLSRC) |
| TBLF03/TBLF04 (Type Reference) | Available (MMSRC) |
