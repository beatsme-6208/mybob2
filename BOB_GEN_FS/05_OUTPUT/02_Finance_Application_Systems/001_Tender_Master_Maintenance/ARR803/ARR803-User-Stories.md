# ARR803 - Tender Type Master Maintenance
## User Stories

**System:** Finance Application Systems
**Module:** Tender Type Master Maintenance
**Program:** ARR803
**Document Version:** 1.0
**Generated:** December 2026

---

## Metadata

| Item | Value |
|---|---|
| Module | Tender Type Master Maintenance |
| Menu | Finance Application Systems |
| Business Area | Finance / Cashiering Configuration |
| Primary Users | Finance Manager, Finance Administrator |
| Document Version | 1.0 |
| Generated | December 2026 |

---

## How to Access This Module

This module is accessed from the Finance Application Systems menu by selecting option 1.

| Menu | Option | Called Program |
|---|---|---|
| Finance Application Systems | 1 | ARR803 |

The opening screen (green-screen title: 'Tender Type Master Maintenance') displays a search field for the Tender Type code and a Tender Code field. Users may also use Roll Up / Roll Down to browse records.

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Menu access and authority check |
| Epic 2: Finding and Browsing Records | US-001, US-002 | Search by tender type or tender code |
| Epic 3: Maintaining Tender Type Data | US-003, US-004, US-005 | Add, update, delete tender types |
| Epic 4: Supporting Configuration | US-006, US-007, US-008, US-009 | Commission rates, prefix limits, reference fields, voucher ranges |
| Epic 5: Reporting | US-010 | Print tender type listing |

---

## Epic 1: Access and Security

### US-001 - Access the Tender Type Maintenance Screen

**As a** Finance Administrator,
**I want to** open the Tender Type Master Maintenance screen from the Finance menu,
**so that** I can manage the payment methods available to cashiers.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I am an authorised finance user, when I select option 1 from the Finance menu, then the Tender Type search screen (green-screen title: 'Tender Type Master Maintenance') is displayed.
- Given I do not have Finance menu access, when I attempt to access the program, then access is denied.

**Business Rules Covered:** BR-001

**User Interface:** Tender Type Search screen (green-screen title: 'Tender Type Master Maintenance')
- Mode: Key Entry / Browse
- Fields visible: Tender Code, Tender Type
- Action keys: Cmd 01 = Return, Cmd 02 = Tender Code Search, Cmd 03 = Tender/Txn Type Search, Cmd 05 = Print File, Roll Up / Roll Down

---

## Epic 2: Finding and Browsing Records

### US-002 - Search for a Tender Type by Code

**As a** Finance Administrator,
**I want to** enter a Tender Type code or Tender Code to find an existing record,
**so that** I can review or update it.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I enter a valid Tender Type code, when I press Enter, then the detail screen is displayed with the matching record.
- Given I enter an invalid code, when I press Enter, then an error message is displayed and the screen remains.
- Given I press Cmd 02, when the tender code search screen opens, then I can select a code and it populates the entry screen.
- Given I press Cmd 03, when the tender/transaction type search opens, then I can select a combination and it populates the entry screen.

**Business Rules Covered:** BR-001, BR-002

**User Interface:** Tender Type Search screen (green-screen title: 'Tender Type Master Maintenance')
- Mode: Key Entry
- Fields: Tender Code (4A), Tender Type

---

## Epic 3: Maintaining Tender Type Data

### US-003 - Add a New Tender Type

**As a** Finance Manager,
**I want to** create a new Tender Type with its G/L accounts and cashiering settings,
**so that** a new payment method is available to cashiers system-wide.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I enter a Tender Type that does not exist, when I complete all mandatory fields and press Cmd 07 to accept, then the record is saved.
- Given I leave a mandatory field blank, when I press Cmd 07, then an error is displayed and saving is prevented.
- Given I enter a Transaction Type that does not exist in the transaction reference table, when I press Cmd 07, then an error is displayed.
- Given I enter a G/L account that does not exist, when I press Cmd 07, then an error is displayed.
- Given the Tender Code is a voucher type, when I save the record, then the system automatically prompts for voucher range setup.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-007

**User Interface:** Tender Type Detail screen (green-screen title: 'Tender Type Master Maintenance')
- Mode: Detail / Add
- Fields: Tender Type, Tender Code, Transaction Type, Description, G/L Debit Account, G/L Credit Account, Drawer Open Required (Y/N), Project Code, Print Bank-In Slip (Y/N), Create Bank-In Transaction (Y/N), Consolidate (Y/N), Bank-In Payment Group, Maintain Reference Field (Y/N), Customer Number, Voucher Type, Voucher Amount, Status
- Action keys: Cmd 01 = Return, Cmd 02 = Project Ref Search, Cmd 03 = G/L Account Search, Cmd 04 = Maintain Ref Length, Cmd 05 = Maintain Commission Rates, Cmd 06 = Maintain Prefix Limit / Voucher Range, Cmd 07 = Accept

### US-004 - Update an Existing Tender Type

**As a** Finance Administrator,
**I want to** update the description, G/L accounts, or bank-in settings of an existing tender type,
**so that** changes in business requirements are reflected in cashiering operations.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given an existing tender type is displayed, when I modify a field and press Cmd 07, then the record is updated.
- Given the status is System Use (S), when I attempt to edit it, then the field is protected and cannot be changed.
- Given I change the G/L account to one that does not exist, when I press Cmd 07, then an error is displayed.

**Business Rules Covered:** BR-003, BR-006, BR-007

**Notes for Business Owners:** Changing G/L accounts on a live tender type affects all future postings. Historical transactions retain their original GL mapping. Consult Finance before changing.

### US-005 - Delete a Tender Type

**As a** Finance Manager,
**I want to** delete a tender type that is no longer used,
**so that** it is removed from the cashiering options.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given a tender type with no dependent reference-length records exists, when I press Cmd 24 and confirm, then the record is deleted.
- Given dependent ARTCTL records exist for this tender type, when I press Cmd 24, then an error message is displayed and deletion is prevented.
- Given the record is new (not yet saved), when I view the screen, then Cmd 24 is not shown.

**Business Rules Covered:** BR-008

**Notes for Business Owners:** Deleting a tender type does not remove historical cashiering transactions that used it. Reports may show an unmapped tender type code if the master is deleted.

---

## Epic 4: Supporting Configuration

### US-006 - Maintain Credit Card Commission Rates

**As a** Finance Administrator,
**I want to** set or update the commission rate percentages for a credit card tender type,
**so that** the correct commission is computed on credit card transactions.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given a credit card tender type is displayed, when I press Cmd 05, then the commission rate maintenance screen (ARR920) opens.
- Given I update the commission rate and return, then the new rate is reflected on the tender type record.

**Business Rules Covered:** BR-009

### US-007 - Maintain Credit Card Prefix Limits

**As a** Finance Administrator,
**I want to** define which card number prefixes are accepted for a credit card tender type,
**so that** only cards belonging to the correct scheme are accepted at the cashier.

**Priority:** P2 | **Confidence:** Medium

**Acceptance Criteria:**
- Given a non-voucher tender type is displayed, when I press Cmd 06, then the prefix limit maintenance screen opens.
- Given I save a prefix, then only card numbers starting with that prefix are accepted for this tender type.

**Business Rules Covered:** BR-010

### US-008 - Maintain Reference Field Length

**As a** Finance Administrator,
**I want to** configure whether a reference number is required during cashiering for a tender type,
**so that** the correct reference capture rules are enforced at point of sale.

**Priority:** P2 | **Confidence:** High

**Acceptance Criteria:**
- Given the Maintain Reference Field flag is Y, when I press Cmd 04, then the reference field length maintenance screen opens.
- Given the flag is N, when I press Cmd 04, then an error or no-action occurs.

**Business Rules Covered:** BR-011

### US-009 - Maintain Voucher Range

**As a** Finance Administrator,
**I want to** define the valid voucher number series for a voucher tender type,
**so that** only vouchers within the authorised range are accepted at cashiering.

**Priority:** P2 | **Confidence:** High

**Acceptance Criteria:**
- Given the tender code is a voucher type (not external), when I save the record, then the system automatically prompts for voucher range maintenance.
- Given I press Cmd 06 on a voucher tender type, then the voucher range maintenance screen opens.

**Business Rules Covered:** BR-012

---

## Epic 5: Reporting

### US-010 - Print Tender Type File Listing

**As a** Finance Manager,
**I want to** print a listing of all tender types and their settings,
**so that** I can review the configuration for audit or verification purposes.

**Priority:** P2 | **Confidence:** High

**Acceptance Criteria:**
- Given I am on the Tender Type search screen, when I press Cmd 05, then a print job is submitted for the full tender type listing.
- Given the print job completes, then a spool file containing all tender types is available.

**Business Rules Covered:** BR-013

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No change approval | Any authorised user can modify system-wide payment methods without a second approval | US-003, US-004 |
| Delete impact | Deleting a live tender type causes GL posting discrepancies in reports | US-005 |
| System Use status | Tender types with Status S are system-managed; business must not attempt to modify them | US-004 |
| Commission rate format | Rates stored as percentage (e.g. 2.5 = 2.5%); ensure integrations read correctly | US-006 |

---

## Considerations for Modernisation

1. Implement a change-approval workflow for modifications to tender types used in live cashiering transactions.
2. Replace green-screen maintenance with a web-based configuration portal for Finance administrators.
3. Add an audit log recording who changed tender types, what was changed, and when.
4. Consolidate commission rate, prefix limit, and voucher range maintenance into a single unified screen.
5. Enforce separation of duties: a user who creates a tender type should not be able to approve it.
6. Replace MENUCTL file-based security with LDAP or role-based access control.
