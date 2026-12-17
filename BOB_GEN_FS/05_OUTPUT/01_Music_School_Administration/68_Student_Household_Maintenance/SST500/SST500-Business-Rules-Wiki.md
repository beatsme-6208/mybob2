# Business Rules Wiki: Student/Household Maintenance

**Module:** Student/Household Maintenance
**Primary Program:** SST500
**CL Controller:** SST500CL
**Display File:** SST500FM
**Menu Option S No:** 68
**Created:** 14/03/2000 (TeeCH)
**Key Modifications:**
- 01/10/2015 (TAYLH) — Check on membership lock and existence
- 09/05/2016 (TAYLH) — Add page 6: Safra Membership Maintenance
- 30/06/2016 (TAYLH) — Page 6: Add Home Team in external member
- 15/10/2018 (TAYLH) — Page 3: Allow add if going to page 3 direct
- 27/07/2022 (TAYLH) — Do not allow user to maintain/view if ECMMBR status = 'I' or 'J'
- 17/11/2022 (TAYLH) — Remove pages 2, 4, 5; add Gender field; remove HP and Email
- 13/01/2023 (TAYLH) — Change household to HHY and other adjustments
- 20/02/2025 (TAYLH) — Add page 5: LMS email
- 09/07/2025 (TAYLH) — Temporarily remove check on LMS course unit
- 05/08/2025 (TAYLH) — Add check logic
- 22/04/2026 (TAYLH) — Do not allow staff to maintain their own student master

---

## 1. Module Overview

The Student/Household Maintenance module is the primary module for creating and maintaining student master records. It is a multi-page screen application with pages for personal information, household linkage, Safra membership, and LMS email. Access is restricted to SCH users at minimum level 1. The module enforces membership lock checking, prevents staff from maintaining their own student records, and validates multiple data fields.

---

## 2. Access Control

| Rule ID | Rule | Source |
|---|---|---|
| BR-SST500-001 | Access requires SCH group membership at minimum level 1, enforced by SGM580 | SST500CL source |
| BR-SST500-002 | CL passes PRGNM='SST500' to SGM580 | SST500CL source |
| BR-SST500-003 | Staff members are not permitted to maintain their own student master record (Apr 2026) | SST500 source |

---

## 3. Membership Lock Checking

| Rule ID | Rule | Source |
|---|---|---|
| BR-SST500-004 | Before displaying a student record, the program checks ECMMBR for membership status | SST500 source (Oct 2015) |
| BR-SST500-005 | If ECMMBR status is 'I' (Inactive) or 'J' (Joined-then-left), the user is not allowed to view or maintain the record | SST500 source (Jul 2022) |
| BR-SST500-006 | ECMLCK is used as a record lock file to prevent concurrent updates | SST500 source |
| BR-SST500-007 | SSTLCK is used as a student record lock file | SST500 source |

---

## 4. Student Master Pages

| Rule ID | Rule | Source |
|---|---|---|
| BR-SST500-008 | Page 1 — Personal information: name, date of birth, gender, address details | SST500 source |
| BR-SST500-009 | Page 3 — Household and membership linkage (direct page 3 add allowed since Oct 2018) | SST500 source |
| BR-SST500-010 | Page 5 — LMS email maintenance (added Feb 2025) | SST500 source |
| BR-SST500-011 | Page 6 — Safra/external membership maintenance including Home Team (added May 2016, updated Jun 2016) | SST500 source |
| BR-SST500-012 | Pages 2, 4, 5 (original layout) were removed in Nov 2022; Gender field added, HP and Email removed | SST500 source |

---

## 5. Data and Lookup Sources

| Rule ID | Rule | Source |
|---|---|---|
| BR-SST500-013 | Student master records are read from and written to SSTMST | SST500 source |
| BR-SST500-014 | Household linkage is via SSTHHYL1 (household logical view) | SST500 source |
| BR-SST500-015 | Member/customer cross-reference is via MKTCIDL1 | SST500 source |
| BR-SST500-016 | External member (Safra etc.) details are from ECMMBR | SST500 source |
| BR-SST500-017 | Company number is retrieved from GLCNTL at startup | SST500 source |
| BR-SST500-018 | The system date is retrieved via DATE10 (century-inclusive) and converted via DAT507 | SST500 source |
| BR-SST500-019 | Age limit is read from OPTIONS at key 8220 | SST500 source |
| BR-SST500-020 | Staff validation uses SYSEMP | SST500 source |

---

## 6. CL Parameters

| Rule ID | Rule | Source |
|---|---|---|
| BR-SST500-021 | The CL passes CTLFLG (from class registration flow) and ADDFLG (add record flag) to SST500 | SST500CL source |
| BR-SST500-022 | The CL also accepts and returns STD# (student number) and XMEM# (member number) | SST500CL source |
