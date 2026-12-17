# Student Course Product Discount Enquiry
## User Stories

**Module:** Student Course Product Discount Enquiry
**Primary Program:** CPD515CL
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School Administrator | Views student course product discount records (read-only) |

---

## User Stories

### US-001: Authenticate and View Course Product Discounts
**As a** School Administrator, **I want to** view course product discount records, **so that** I can review which students have discounts on specific course products.
- AC: SGM580 must return 'OK'; program terminates if not.
- AC: CPD header and detail records are loaded into the subfile.
- AC: Up to 14 rows displayed per page.

### US-002: Filter Discounts by Course Code
**As a** School Administrator, **I want to** filter the discount list by course code, **so that** I can focus on a specific course's discount records.
- AC: Course code filter narrows the subfile.
- AC: Two search modes available via KEY01/KEY02 selectors.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
