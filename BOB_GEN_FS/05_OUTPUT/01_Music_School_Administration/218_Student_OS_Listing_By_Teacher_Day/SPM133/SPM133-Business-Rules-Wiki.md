# Business Rules Wiki -- Student O/S Listing By Teacher/Day

**Program:** SPM133 (Controller: SPM133CL)
**Menu Entry:** S No 218, Menu 4 -- Student O/S Listing By Teacher/Day
**Type:** Interactive + Batch Report (SGM580 authenticated)
**Created:** 17 Feb 2015 by Janice Tay. Amended Nov/Dec 2023 TAYLH: allow course code selection.

---

## 1. Authentication

SGM580 auth: SCH, minlvl=1, pgm='SPM133'. CANCOD must be 'OK'.

---

## 2. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth required |
| BR-002 | YYMM = year-month for the report period |
| BR-003 | STR# = school number filter |
| BR-004 | CHOICE = user-selected grouping option (by teacher or day) |
| BR-005 | MBR1 = unique work file member name from MBRGET |
| BR-006 | Work file WRKDPT set up via ADDMBR + OVRDBF before calling SPM133 |
| BR-007 | On cancel (KEY1='KA'), ZAPMBR cleans up WRKDPT member |
| BR-008 | Batch program SPM134JQ submitted with 5 params: INNBRC, YYMMC, STR#C, CHOICE, MBR1 |
| BR-009 | DLTOVR FILE(*ALL) always executed on completion |
| BR-010 | Nov 2023 amendment: CHOICE now includes course code selection |

---

## 3. External Dependencies

| Program | Description | Availability |
|---|---|---|
| SGM580 | School user auth | Available |
| MBRGET | Generate unique work file member name | Available (not in BIBASSRC) |
| ADDMBR | Add member to work file | Available (not in BIBASSRC) |
| ZAPMBR | Delete work file member | Available (not in BIBASSRC) |
| MENU16 | Job queue lookup option 8228 | Available (CTLSRC) |
| MSGJOBQ | Job notification | Available (CTLSRC) |
| SPM134JQ | Batch report program | Available (BIBASSRC/SCSRC) |
