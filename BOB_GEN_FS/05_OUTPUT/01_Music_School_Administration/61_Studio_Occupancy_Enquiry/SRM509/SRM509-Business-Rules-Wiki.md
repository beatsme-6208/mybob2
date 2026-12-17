# Business Rules Wiki: Studio Occupancy Enquiry

**Module:** Studio Occupancy Enquiry
**Primary Program:** SRM509
**CL Controller:** SRM509CL
**Display File:** SRM509FM
**Menu Option S No:** 61
**Last Modified:** 24/04/2011 (TAYLH — load studio charge table by fee status)
**Created:** 30/10/2000 (Janice Tay)

---

## 1. Module Overview

The Studio Occupancy Enquiry module provides a scrollable subfile of Studio Booking Charge Header records. Users can filter the list by status (Active, Inactive, or both), position the list by entering a charge number, and select a record for detail view (Option I calls SRM510) or for return to a calling program (Option X). The module is read-only — no modifications are possible from this screen.

---

## 2. Access Control

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM509-001 | Access requires SCH group membership at minimum level 1, enforced by SGM580 | SRM509CL source |
| BR-SRM509-002 | CL passes PRGNM='SRM509' to SGM580 for access control | SRM509CL source |

---

## 3. Status Filter

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM509-003 | Status filter defaults to 'A' (Active) on initial load | SRM509 source |
| BR-SRM509-004 | Status field accepts blank (all), 'A' (Active), or 'I' (Inactive) | SRM509 source |
| BR-SRM509-005 | Any status value other than blank, 'A', or 'I' triggers error "Status must be A, I or Blank." | SRM509 source |

---

## 4. Subfile Loading

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM509-006 | The subfile reads SGMSRH (Studio Booking Charge Header) sequentially from the entered position | SRM509 source |
| BR-SRM509-007 | Records where SRHSTU (organisation student identifier) is blank are skipped — these are organisation-only records not applicable to this listing | SRM509 source (Apr 2011 amendment) |
| BR-SRM509-008 | For status = 'A', records are included only if SGMSRD has an active detail where start date is not in the future and end date has not passed (or end date is zero — treated as 99999999) | SRM509 source |
| BR-SRM509-009 | For status = 'I', records are included only if no currently active SGMSRD detail exists for that charge | SRM509 source |
| BR-SRM509-010 | The instrument department short name (DPTSHT) is retrieved from INVDPT for each header row | SRM509 source |
| BR-SRM509-011 | The booking mode type description is retrieved from the STIMOD table via TBLF04 | SRM509 source |
| BR-SRM509-012 | End date of zero in SGMSRD is treated as 99999999 (no expiry) | SRM509 source |

---

## 5. Record Selection

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM509-013 | Option X selects the charge number and returns it to the calling program (XNNUMB parameter) | SRM509 source |
| BR-SRM509-014 | Option I opens SRM510 (Studio Booking Charge Detail View) for the selected record in enquiry mode | SRM509 source |
| BR-SRM509-015 | When Option I is used, the charge number, school number, peak hour indicator, and start date are passed to SRM510 | SRM509 source |

---

## 6. Navigation

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM509-016 | Cmd 02 triggers a new search (NEWOPT subroutine) — refreshes the subfile from the entered charge number | SRM509 source |
| BR-SRM509-017 | Roll Up (Cmd 03) loads the next page of subfile records | SRM509 source |
| BR-SRM509-018 | Cmd 01 (KA) exits the program | SRM509 source |

---

## 7. Audit and Display

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM509-019 | System date is retrieved via DATE10 (century-inclusive) and converted to YMD format via DAT507 for use in active date comparisons | SRM509 source |
| BR-SRM509-020 | Screen header control values are read from MENUCTL (chained at key 1) | SRM509 source |
