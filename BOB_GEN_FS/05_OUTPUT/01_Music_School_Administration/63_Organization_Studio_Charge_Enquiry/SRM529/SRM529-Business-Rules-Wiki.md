# Business Rules Wiki: Organization Studio Charge Enquiry

**Module:** Organization Studio Charge Enquiry
**Primary Program:** SRM529
**CL Controller:** SRM529CL
**Display File:** SRM529FM
**Menu Option S No:** 63
**Created:** 09/11/2011 (TeeCH)
**Last Modified:** 24/04/2011 (TAYLH — search by status input, add CLP)

---

## 1. Module Overview

The Organization Studio Charge Enquiry module presents a subfile of Organisation Studio Occupancy records (from SGMOSD). The user can filter by status and optionally by school store number. Option X returns the selected charge number to the calling program. The module is read-only — no modifications are possible.

---

## 2. Access Control

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM529-001 | Access requires SCH group membership at minimum level 1, enforced by SGM580 | SRM529CL source |
| BR-SRM529-002 | CL passes PRGNM='SRM529' to SGM580 | SRM529CL source |

---

## 3. Status Filter

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM529-003 | Status filter defaults to 'A' (Active) on initial load | SRM529 source |
| BR-SRM529-004 | Status field accepts blank (all), 'A' (Active), or 'I' (Inactive) | SRM529 source |
| BR-SRM529-005 | Any value other than blank, 'A', or 'I' triggers error "Status must be A, I or Blank." | SRM529 source |

---

## 4. Store Filter

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM529-006 | The CL passes a school store number (&STR#) to SRM529 | SRM529CL source |
| BR-SRM529-007 | When XSTR# is non-zero, only records for that store (SORSTR) are shown | SRM529 source |
| BR-SRM529-008 | When XSTR# is zero, records for all stores are shown | SRM529 source |

---

## 5. Subfile Loading

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM529-009 | The subfile reads SGMOSD (Organisation Studio Occupancy Detail) keyed by charge number | SRM529 source |
| BR-SRM529-010 | For status = 'A', records where end date (XORNDT) has already passed are skipped | SRM529 source |
| BR-SRM529-011 | For status = 'I', records where end date (XORNDT) is still in the future or zero are skipped | SRM529 source |
| BR-SRM529-012 | End date of zero is treated as 99999999 (no expiry) | SRM529 source |
| BR-SRM529-013 | Effective start and end dates are converted from YMD to DMY via DAT507 for display | SRM529 source |
| BR-SRM529-014 | The charge description is retrieved from SGMSRH for each row | SRM529 source |

---

## 6. Record Selection

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM529-015 | Option X selects the charge number (WRHNUM) and returns it in the XNNUMB parameter | SRM529 source |
| BR-SRM529-016 | No I (detail view) option is available in this module — only X for selection | SRM529 source |

---

## 7. Navigation

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM529-017 | Cmd 02 triggers a new search from the entered charge number | SRM529 source |
| BR-SRM529-018 | Roll Up (Cmd 03) loads the next page | SRM529 source |
| BR-SRM529-019 | Cmd 01 (KA) exits the program | SRM529 source |

---

## 8. Audit and Display

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM529-020 | System date is retrieved via DATE10 and converted to YMD via DAT507 for active date comparisons | SRM529 source |
| BR-SRM529-021 | Screen header values are read from MENUCTL | SRM529 source |
