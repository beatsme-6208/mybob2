# Business Rules Wiki -- Payment Statement Generation Date Enquiry

**Program:** SGM632 (Controller: SGM632CL)
**Menu Entry:** S No 210, Menu 25 -- Payment Statement Generation Date Enquiry
**Type:** Interactive Enquiry (no SGM580 auth)
**Created:** 16 Jun 2004 by Janice Tay. Amended 02/05/17 TAYLH: change item YM to 999999.

---

## 1. Authentication

| Rule | Description |
|---|---|
| BR-001 | No SGM580 authentication. Direct call to SGM632. |

---

## 2. CLP Parameters

| Variable | Type | Description |
|---|---|---|
| &PBPGM | CHAR(8) | Batch print program name, initialised to 'SPM649' |
| &PBIYM | DEC(6,0) | Item year-month, initialised to 999999 (enquiry-only sentinel) |
| &PBDAY | DEC(2,0) | Payment day |

---

## 3. Business Rules

| Rule | Description |
|---|---|
| BR-002 | PBIYM=999999 is a sentinel meaning enquiry-only mode (amended May 2017 by TAYLH). |
| BR-003 | Date calculation calls (GETDAT, DATCHG, DAT505, DAT507) are commented out in source -- not active. |
| BR-004 | PBPGM='SPM649' identifies the batch print program for payment statements. |
| BR-005 | Read-only display of payment statement generation dates. |
| BR-006 | Related to SGM631CL (Payment Statement Generation Date Maintenance -- S138). |

---

## 4. External Dependencies

| Program | Description | Availability |
|---|---|---|
| SGM632 | Main enquiry RPG | Available (BIBASSRC/SCSRC) |

Note: GETDAT, DATCHG, DAT505, DAT507 are referenced but commented out in CLP.
