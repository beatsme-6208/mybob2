# Business Rules Wiki -- FOC/Discounted Payment Listing

**Program:** SPM852 (Controller: SPM852CL)
**Menu Entry:** S No 222, Menu 8 -- FOC/Discounted Payment Listing
**Type:** Interactive + Batch Report (no SGM580 auth)
**Created:** 5 Jan 2005 by Janice Tay

---

## 1. Authentication

| Rule | Description |
|---|---|
| BR-001 | NO SGM580 authentication. Work files set up before calling SPM852. |

---

## 2. Business Rules

| ID | Rule |
|---|---|
| BR-002 | Work files WRKDLC and WRKDPT set up via MBRGET/ADDMBR/OVRDBF |
| BR-003 | SPM852 receives: FRYM (from year-month), TOYM (to year-month), FOCDS (FOC/discount type), CDE (discount code), XRUNDT/XRUNTM, CANCOD |
| BR-004 | CANCOD='CANCEL  ' (8-char) exits with ZAPMBR cleanup |
| BR-005 | Job queue from MENU16 option 9322 (not 8228 -- different from most other reports) |
| BR-006 | Batch program SPM853JQ submitted with 5 params including MBR1 |
| BR-007 | Supports scheduled run via XRUNDT/XRUNTM |
| BR-008 | DLTOVR FILE(*ALL) always executed on exit |

---

## 3. Notes

- Unusually uses MENU16 option 9322 instead of the standard 8228.
- FOCDS = FOC (Free of Charge) or Discount type selector.
- CDE = specific discount code.
