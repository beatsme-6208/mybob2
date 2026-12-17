# SES110 Business Rules Wiki
## School eService Payment Enquiry By School

**Program:** SES110CL / SES110  
**Domain:** Refund and Payment Management  
**Module S No:** S192  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The School eService Payment Enquiry By School (SES110) is a date-range-driven eService payment enquiry filtered to a specific school. The CL controller is very simple: no authentication, just two date parameters (start and end date), passing directly to SES110.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None (no SGM580) |
| Access Control | IBM i menu authority |

---

## 3. CL Controller Parameters

| Parameter | Type | Description |
|---|---|---|
| STRDT | 8,0 | Start date (YYYYMMDD numeric) |
| ENDDT | 8,0 | End date (YYYYMMDD numeric) |

---

## 4. Business Rules

### BR-001: Date Range Filter
SES110 filters eService payment records by the date range specified by STRDT and ENDDT. Only records within the range are displayed.

### BR-002: School-Level View
The enquiry is restricted to the calling school's transactions (filtered by school code from the user's context).

### BR-003: No Authentication
SES110CL does not call SGM580. Access via IBM i menu authority.

### BR-004: Subset of SES109
SES110 provides a school-focused date-range view that is a subset of the broader enquiry in SES109. The relationship between S191 and S192 is that SES109 (S191) added a school search in October 2023, while SES110 (S192) is a separate school-specific program.

### BR-005: Read-Only Enquiry
Enquiry function; no eService records are modified.

---

## 5. Data Files

| File | Role |
|---|---|
| (eService transaction file) | eService transactions |
| MENUCTL | Screen Header Control |

---

## 6. Modification History

| Date | Author | Change |
|---|---|---|
| Original | TAYLH | Initial creation |

---

## 7. Source Download Status

None. All source files already staged locally.
