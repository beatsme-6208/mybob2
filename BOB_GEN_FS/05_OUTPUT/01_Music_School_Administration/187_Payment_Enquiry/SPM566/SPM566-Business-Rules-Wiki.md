# SPM566 Business Rules Wiki
## Payment Enquiry

**Program:** SPM566CL / SPM566  
**Domain:** Refund and Payment Management  
**Module S No:** S187  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The Payment Enquiry (SPM566) is a general-purpose payment enquiry allowing an authorised school user to review payment transactions across all payment types. The CL controller authenticates via SGM580 before invoking the interactive RPG enquiry program.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | SGM580 |
| User Group | SCH (School) |
| Minimum Access Level | 1 |
| Program Name Passed | SPM566 |

---

## 3. CL Controller Pattern

SPM566CL follows the standard maintenance pattern:
- CMD parameter for navigation
- FLAG/INCNTR loop
- SGM580 authentication before loop

---

## 4. Business Rules

### BR-001: General Payment Enquiry
SPM566 displays payment transactions across all payment types (cash, cheque, GIRO, credit card). This provides a consolidated view compared to type-specific enquiry programs.

### BR-002: SGM580 Authentication
Access requires school-level authentication (SCH, level 1).

### BR-003: CMD Navigation Pattern
The CMD parameter allows the user to navigate between records within the FLAG/INCNTR session loop.

### BR-004: Student and Transaction Filters
The enquiry allows filtering by student number and/or transaction reference to locate specific payment records.

### BR-005: Read-Only View
SPM566 is an enquiry function; no payment records are created or modified.

### BR-006: Multiple Payment Sources
The enquiry reads from multiple payment-related files (SPMPYH Payment Header and related detail files) to provide a consolidated view.

---

## 5. Data Files

| File | Role |
|---|---|
| SPMPYH | Payment Header |
| MENUCTL | Screen Header Control |
| MENUPRF | Menu User Profile |

---

## 6. Source Download Status

None. All source files already staged locally.
