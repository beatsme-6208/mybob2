# SPM726 Business Rules Wiki
## Payment Mode Enquiry

**Program:** SPM726CL / SPM726  
**Domain:** Refund and Payment Management  
**Module S No:** S188  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The Payment Mode Enquiry (SPM726) is a focused enquiry showing the payment mode details (cash, GIRO, cheque) for a specific student transaction. The CL is very simple — no SGM580 auth — called with just three parameters: student number (STUD#), transaction type (TYPE), and reference number (REF#).

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None (no SGM580) |
| Access Control | IBM i menu authority; parameters passed by calling program |

**Note:** SPM726CL is not authenticated via SGM580. It is typically called from another program (not directly from the menu) with STUD#, TYPE, REF# pre-populated.

---

## 3. CL Controller Parameters

| Parameter | Type | Description |
|---|---|---|
| STUD# | 8,0 | Student number |
| TYPE | 1A | Transaction type (payment mode filter) |
| REF# | 16A | Transaction reference number |

---

## 4. Business Rules

### BR-001: Parameters-Driven Enquiry
SPM726 is driven entirely by the three CL parameters. No interactive search screen is presented — the program displays the payment mode details for the specific student/type/reference combination.

### BR-002: Payment Mode Detail
The enquiry shows the breakdown of a payment by mode: how much was paid in cash, how much by GIRO, how much by cheque, for the given reference.

### BR-003: No Authentication
SPM726CL does not call SGM580. This program is designed to be called from another program that has already authenticated the user.

### BR-004: Single Transaction View
The enquiry displays one transaction at a time (the one identified by STUD# + TYPE + REF#). It is not a subfile of multiple transactions.

### BR-005: Read-Only
Enquiry only; no data modification.

---

## 5. Data Files

| File | Role |
|---|---|
| SPMPYH | Payment Header |
| MENUCTL | Screen Header Control |

---

## 6. Source Download Status

None. All source files already staged locally.
