# ARR803 - Tender Type Master Maintenance
## Business Rules Wiki

**System:** Finance Application Systems
**Module:** Tender Type Master Maintenance
**Program:** ARR803
**Source Library:** BIBASSRC/FASRC
**Document Version:** 1.0
**Generated:** December 2026

---

## 1. System Overview

This module allows authorised finance staff to create, update, and delete Tender Types used across all cashiering and payment collection operations. A Tender Type defines the method of payment (e.g. cash, cheque, credit card, NETS, voucher) together with the General Ledger accounts to which transactions are posted, bank-in slip behaviour, and optional voucher configuration.

| Program | Type | Purpose |
|---|---|---|
| ARR803 | RPG (OPM) | Main interactive screen for Tender Type maintenance |
| ARR803FM | DSPF | Display file - two screen formats (search/entry) |
| ARR920 | RPG | Credit card commission rate maintenance (called from ARR803) |
| ARR808 | RPG | GST computation control for free-voucher tender types |

---

## 2. How to Access

This module is accessed from the Finance Application Systems menu.

| Menu | Option | Called Program |
|---|---|---|
| Finance Application Systems | 1 | ARR803 |

---

## 3. User Stories Summary

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Search for a Tender Type | P1 | BR-001 |
| US-002 | Search by Tender Code | P1 | BR-002 |
| US-003 | Add a New Tender Type | P0 | BR-003, BR-004, BR-005 |
| US-004 | Update Tender Type Details | P0 | BR-003, BR-006, BR-007 |
| US-005 | Delete a Tender Type | P1 | BR-008 |
| US-006 | Maintain Credit Card Commission Rates | P1 | BR-009 |
| US-007 | Maintain Credit Card Prefix Limits | P2 | BR-010 |
| US-008 | Maintain Reference Field Length | P2 | BR-011 |
| US-009 | Maintain Voucher Range | P2 | BR-012 |
| US-010 | Print Tender Type File Listing | P2 | BR-013 |

---

## 4. Business Rules

### BR-001 - Tender Type Search
A user may search for existing tender types using the Tender Type code or by scrolling using Roll Up / Roll Down keys. The system retrieves matching records from the Tender Type Master file. If no match is found, an error is displayed.

### BR-002 - Tender Code Search
A user may press Cmd 02 to search for a Tender Code. The Tender Code is a short classification code (up to 4 characters) that groups tender types (e.g. all credit card types share a code). Selecting a code from search populates the entry screen.

### BR-003 - Mandatory Fields on Add/Update
When creating or updating a tender type, the following fields are mandatory:
- Tender Type (unique identifier)
- Transaction Type (must exist in the Transaction Type reference file)
- Description
- G/L Debit Account (Major, Minor, Sub-account)
- G/L Credit Account (Major, Minor, Sub-account)
- Drawer Open Required (Y/N)

### BR-004 - G/L Account Validation
Both the Debit and Credit G/L accounts entered must exist in the G/L Master file. If either account is not found, the system displays an error and prevents saving.

### BR-005 - Transaction Type Validation
The Transaction Type entered must exist in the A/R Transaction Type reference file (ARCTRN). The system displays the transaction description alongside the entered code for user confirmation.

### BR-006 - Bank-In Slip Control
Three bank-in fields control whether and how cash is grouped for bank-in slips:
- Print Bank-In Slip (Y/N): whether a bank-in slip is printed upon drawer closing
- Create Bank-In Transaction (Y/N): whether a bank-in record is created
- Consolidate (Y-Consolidate, N-Details): whether drawer totals are consolidated or listed in detail
- Bank-In Payment Group: a 4-character code grouping tender types for bank-in reporting

### BR-007 - Voucher Type Maintenance
If the Tender Code is a voucher type (excluding external voucher), the system automatically prompts for voucher range maintenance. Valid voucher types are validated against the TBLFLD table (table TMTTYP). A voucher amount may be specified. Voucher types include:
- Standard internal voucher
- External voucher (no reference number validation)
- Free voucher without reference number validation (type V)

### BR-008 - Delete Restrictions
A tender type cannot be deleted if:
- Other transaction types linked to this tender type have reference field length details set up (the ARTCTL record cannot be removed while dependents exist)
The system checks for dependent records before allowing deletion.

### BR-009 - Credit Card Commission Rates
For credit card tender types, Cmd 05 opens the credit card commission rate maintenance screen (ARR920). Commission rates may be maintained as percentages. The interest rate returned from ARR920 is stored against the tender type.

### BR-010 - Credit Card Prefix Limits
For non-voucher tender types, Cmd 06 opens the credit card number prefix limit maintenance screen. This controls which card number prefixes are accepted for a given tender type.

### BR-011 - Reference Field Length Maintenance
Cmd 04 opens the reference field length maintenance screen. This controls whether a reference field is required during cashiering for this tender type, and the allowed length. The Maintain Reference Field flag (Y/N) must be set to Y first to access this function.

### BR-012 - Voucher Range Maintenance
For voucher tender codes (excluding external voucher type), Cmd 06 prompts for voucher range maintenance to define the valid voucher number series for this tender type.

### BR-013 - Print Tender Type Listing
Cmd 05 from the search screen (SCRN1) triggers a print job for the full tender type file listing.

---

## 5. Process Flow

1. User accesses the Tender Type Master Maintenance screen (SCRN1 - search/selection screen).
2. User enters a Tender Type code or Tender Code to locate an existing record, or presses Roll keys to browse.
3. If the record is found, the detail screen (SCRN2) is displayed with existing values.
4. User modifies fields as required, or enters new values for a new tender type.
5. System validates all mandatory fields: Transaction Type against ARCTRN, G/L accounts against GLMSTR.
6. If validation passes, user presses Cmd 07 to accept and save the record.
7. For credit card types, system prompts for commission rate maintenance via ARR920.
8. For voucher types, system prompts for voucher range setup.
9. User may press Cmd 24 to delete the tender type (subject to dependency check).
10. User presses Cmd 01 to return to the calling menu.

---

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Tender Type required | Tender Type field blank | Error message displayed; screen not accepted |
| Transaction Type must exist | Transaction Type not in ARCTRN | Error displayed; save prevented |
| G/L Debit Account must exist | Account not in G/L Master | Error displayed; save prevented |
| G/L Credit Account must exist | Account not in G/L Master | Error displayed; save prevented |
| Drawer Open flag Y or N | Invalid value entered | Error displayed |
| Voucher Type valid | Type not in TBLFLD/TMTTYP | Error displayed; save prevented |
| Delete - no dependents | Dependent ARTCTL records exist | Error displayed; delete prevented |
| Customer Number (credit card) | Customer not in ARCUST | Error displayed; save prevented |

---

## 7. Security and Authorisation

| Action | Required Access | Notes |
|---|---|---|
| View tender types | Finance menu access | Read-only browsing allowed |
| Add / Update tender type | Finance authorised user | Standard menu authority check via ARR015 |
| Delete tender type | Finance authorised user | Delete option (Cmd 24) only shown when record is not new |
| Maintain commission rates | Finance authorised user | ARR920 called as sub-program |

**Risk Note:** No password or additional approval is required beyond menu-level security. Any user with access to menu option 1 can modify tender type master records which affect all cashiering transactions system-wide.

---

## 8. Data Entities

| Field | Description | Rule |
|---|---|---|
| Tender Type | Unique code identifying the payment method | Mandatory; primary key |
| Tender Code | Short grouping code for tender types | Optional; validated against TBLFLD |
| Description | Business name of the tender type | Mandatory |
| Transaction Type | A/R transaction classification code | Mandatory; must exist in ARCTRN |
| G/L Debit Account | General Ledger account debited on payment | Mandatory; must exist in GLMSTR |
| G/L Credit Account | General Ledger account credited on payment | Mandatory; must exist in GLMSTR |
| Drawer Open Required | Whether cashier drawer must be open (Y/N) | Mandatory |
| Project Code | Optional project cost centre for this tender type | Optional |
| Print Bank-In Slip | Whether to print bank-in slip on drawer close (Y/N) | Optional |
| Create Bank-In Transaction | Whether to auto-create bank-in record (Y/N) | Optional |
| Consolidate | Whether to consolidate bank-in amounts (Y/N) | Optional |
| Bank-In Payment Group | Grouping code for bank-in slip batching | Optional |
| Maintain Reference Field | Whether reference number is required (Y/N) | Optional |
| Customer Number | Customer account for credit card / ecommerce types | Conditional |
| Voucher Type | Type of voucher for voucher tender types | Conditional on tender code |
| Voucher Amount | Fixed face value of voucher | Conditional on voucher type |
| Status | Active (A), Inactive (I), or System Use (S) | Mandatory |

---

## 9. Error Messages

| Message | When Shown |
|---|---|
| "Transaction type not valid" | Transaction Type entered is not in ARCTRN |
| "G/L account not found" | Debit or Credit G/L account not in GLMSTR |
| "Customer number not found" | Customer Number not in ARCUST for credit card type |
| "Cannot delete - dependent records exist" | ARTCTL records with reference length details exist |
| "Voucher type not valid" | Voucher type not in TBLFLD/TMTTYP table |

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| ARTMST | Tender Type Master file (primary table) | Available (FASRC) |
| ARCTRN | Transaction Type reference file | Available (FASRC) |
| ARCUST | Customer Master file | Available (FASRC) |
| ARTCTL | Tender type control / reference length file | Available (FASRC) |
| ARTENDL | Tender type enumeration list | Available (FASRC) |
| BNKCTL | Bank-in slip control file | Available (FASRC) |
| GLMSTR | General Ledger Master file | Available (FASRC) |
| GLSETH | G/L Set Header file | Available (FASRC) |
| MENUCTL | Menu control file (company/session info) | Available (CTLSRC) |
| MENUPRF | Menu user profile file | Available (CTLSRC) |
| ARR920 | Credit Card Commission Rate Maintenance | Available (FASRC) |
| ARR808 | GST computation control (free voucher) | Available (FASRC) |
| DATE10 | System date retrieval utility | Available (CTLSRC) |
| DAT507 | Date format conversion utility | Available (CTLSRC) |
| ARR015 | Security / access level check | Available (FASRC) |
| GETCMP | Get default company number | Available (CTLSRC) |
| TBLFLD | Table field lookup | Available (MMSRC) |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| No approval workflow | Any authorised user can add or change tender types affecting all cashiering; no second-level approval | US-003, US-004 |
| Delete risk | Deleting a tender type affects all historical cashiering reports and GL postings for that type | US-005 |
| Status S (System Use) | Tender types with Status = S cannot be changed by users; business should not attempt to edit these | US-004 |
| Commission rate | Commission rates are stored as percentages, not decimals; external reporting tools must account for this | US-006 |
| Credit card prefix limits | ARR program for prefix limits was not staged; functionality confirmed from source but not fully documented | US-007 |

---

## 12. Considerations for Modernisation

1. Replace OPM RPG cycle-based program with ILE free-format RPG using service programs for validation.
2. Introduce an approval workflow for changes to tender types used in live cashiering.
3. Replace MENUCTL file-based security with modern role-based access control.
4. Provide a web-based maintenance screen to replace the green-screen interface.
5. Add an audit trail table to record who changed tender type configuration and when.
6. Consolidate voucher type, range, and commission rate maintenance into a single tabbed interface.
