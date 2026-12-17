# SES109 Business Rules Wiki
## School eService Payment Enquiry

**Program:** SES109 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S191  
**Source:** BIBASSRC/MMSRC  
**Created:** 21/08/2023 by TAYLH  

---

## 1. Module Overview

The School eService Payment Enquiry (SES109) is a subfile enquiry of eService (online payment) transactions by school. This is a very recent program (August 2023) with multiple amendments in quick succession, reflecting active development of the eService payment platform.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None (no CLP, no SGM580) |
| Access Control | IBM i menu authority |

---

## 3. Source Facts

| Item | Value |
|---|---|
| Created | 21/08/2023 by TAYLH |
| Amendment 1 | 11/09/2023: Default status='P', skip 'S' (skipped/settled) records |
| Amendment 2 | 22/09/2023: Amount field set to display-only |
| Amendment 3 | 27/09/2023: Show total amount in footer |
| Amendment 4 | 04/10/2023: Added search by school |
| Program type | Direct RPG, no CLP |

---

## 4. Business Rules

### BR-001: eService Transactions
SES109 displays online payment transactions received through the eService (web/mobile payment gateway). These are distinct from counter-collected cash, cheque, or GIRO payments.

### BR-002: Default Status Filter
Following the 11/09/2023 amendment, the default status filter is 'P' (Pending). Records with status 'S' (Settled/Skipped) are excluded from the default display.

### BR-003: Amount Display-Only
Following the 22/09/2023 amendment, the amount field is display-only and cannot be edited or selected for processing from this screen.

### BR-004: Total Amount in Footer
Following the 27/09/2023 amendment, a total amount is calculated and displayed in the screen footer, showing the sum of all displayed eService transactions.

### BR-005: School Filter
Following the 04/10/2023 amendment, the user can search/filter by school code to restrict the display to transactions for a specific school.

### BR-006: No Authentication
Called directly without CLP; IBM i menu authority.

---

## 5. Data Files

| File | Role |
|---|---|
| (eService transaction file) | eService payment transactions (file name not confirmed from staged source) |
| MENUCTL | Screen Header Control |
| MENUPRF | Menu User Profile |

---

## 6. Modification History

| Date | Author | Change |
|---|---|---|
| 21/08/2023 | TAYLH | Initial creation |
| 11/09/2023 | TAYLH | Default status='P'; skip 'S' records |
| 22/09/2023 | TAYLH | Amount field display-only |
| 27/09/2023 | TAYLH | Show total amount in footer |
| 04/10/2023 | TAYLH | Added search by school |

---

## 7. Source Download Status

None. All source files already staged locally.
