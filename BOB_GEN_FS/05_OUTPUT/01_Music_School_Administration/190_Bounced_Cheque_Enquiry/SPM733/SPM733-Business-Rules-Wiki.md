# SPM733 Business Rules Wiki
## Bounced Cheque Enquiry

**Program:** SPM733CL / SPM733  
**Domain:** Refund and Payment Management  
**Module S No:** S190  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The Bounced Cheque Enquiry (SPM733) allows an authorised school user to view cheque records that have been returned (bounced) by the bank. This enquiry is used to identify students whose payments need to be reversed and to track the resolution process.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | SGM580 (standard assumption) |
| User Group | SCH (School) |
| Minimum Access Level | 1 |
| Program Name Passed | SPM733 |

---

## 3. Business Rules

### BR-001: Bounced Cheque Records
SPM733 displays cheque payment records that have been returned by the bank (insufficient funds, stale cheque, etc.). These are distinct from void cheque REFUND records (handled by SPM659).

### BR-002: SGM580 Authentication
Standard school-level authentication.

### BR-003: Payment Reversal Context
When a cheque bounces, the original payment must be reversed in the student's account. SPM733 provides visibility into which payments are in bounced status to support this process.

### BR-004: Bank Return Reason
The bounced cheque record stores the bank's return reason code. SPM733 displays this reason to allow staff to communicate the specific reason to the student.

### BR-005: Read-Only Enquiry
Enquiry function; no records are created or modified. Reversal processing is handled by a separate program (S131 Update Bounced Cheque).

---

## 4. Data Files

| File | Role |
|---|---|
| SPMPYH | Payment Header (bounced cheques) |
| MENUCTL | Screen Header Control |
| MENUPRF | Menu User Profile |

---

## 5. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S131 | Update Bounced Cheque | Processes the reversal; this module is the enquiry companion |

---

## 6. Source Download Status

None. All source files already staged locally.
