# ARR803 - Tender Type Master Maintenance
## Complete Functional Specification

**System:** Finance Application Systems
**Module:** Tender Type Master Maintenance
**Program:** ARR803
**Source Library:** BIBASSRC/FASRC
**Document Version:** 1.0
**Generated:** December 2026

---

## 1. Module Overview

The Tender Type Master Maintenance module allows authorised Finance staff to create, update, and delete Tender Types. A Tender Type defines a payment method (cash, cheque, credit card, NETS, voucher, etc.) including its General Ledger posting accounts, bank-in slip behaviour, voucher configuration, and credit card commission settings. This configuration drives all cashiering and payment collection operations across the organisation.

| Item | Detail |
|---|---|
| Program | ARR803 |
| Display File | ARR803FM (2 screen formats) |
| Source Library | BIBASSRC/FASRC |
| Calling Menu | Finance Application Systems, Option 1 |
| Access Control | ARR015 (security / access level check) |

---

## 2. How to Access

| Menu | Option | Called Program |
|---|---|---|
| Finance Application Systems | 1 | ARR803 |

---

## 3. Screen Descriptions

### Screen 1 - Tender Type Search (green-screen title: 'Tender Type Master Maintenance')

The opening search screen. The user enters a Tender Type code or Tender Code to locate an existing record, or uses Roll keys to browse.

| Field | Type | Description |
|---|---|---|
| Tender Code | Input (4A) | Short grouping code to filter or locate tender types |
| Tender Type | Input | Unique identifier of the tender type to retrieve |
| System Date | Output | Displayed in DD/MM/YYYY format |

**Available Function Keys:**
| Key | Action |
|---|---|
| Cmd 01 | Return to menu |
| Cmd 02 | Open Tender Code search |
| Cmd 03 | Open Tender/Transaction Type search |
| Cmd 05 | Print Tender Type file listing |
| Roll Up | Scroll to next records |
| Roll Down | Scroll to previous records |

---

### Screen 2 - Tender Type Detail (green-screen title: 'Tender Type Master Maintenance')

The detail entry/update screen. Displays all configurable fields for the selected or new tender type.

| Field | Type | Description |
|---|---|---|
| Tender Type | Output (from SCRN1) | Unique payment method code |
| Tender Code | Output | Grouping code (from ARTENDL) |
| Transaction Type | Input/Output | A/R transaction classification |
| Description | Input | Business name of the tender type |
| G/L Debit Account | Input (Major-Minor-Sub) | General Ledger debit account for payments |
| G/L Credit Account | Input (Major-Minor-Sub) | General Ledger credit account for payments |
| Drawer Open Required | Input (Y/N) | Whether cashier drawer must be open |
| Project Code | Input | Optional cost centre code |
| Print Bank-In Slip | Input (Y/N) | Whether bank-in slip is printed on close |
| Create Bank-In Transaction | Input (Y/N) | Whether bank-in record is auto-created |
| Consolidate | Input (Y/N) | Whether bank-in amounts are consolidated |
| Bank-In Payment Group | Input (4A) | Grouping code for bank-in batching |
| Maintain Reference Field | Input (Y/N) | Whether reference number is required |
| Customer Number | Conditional Input | Customer account for CC/ecommerce types |
| Voucher Type | Conditional Input | Voucher classification (if voucher tender) |
| Voucher Amount | Conditional Input | Face value of voucher |
| Status | Input | A-Active, I-Inactive, S-System Use |

**Available Function Keys:**
| Key | Action |
|---|---|
| Cmd 01 | Return to search screen |
| Cmd 02 | Open Project Reference search |
| Cmd 03 | Open G/L Account search |
| Cmd 04 | Maintain Reference Field Length |
| Cmd 05 | Maintain Credit Card Commission Rates (ARR920) |
| Cmd 06 | Maintain Credit Card Prefix Limits or Voucher Range |
| Cmd 07 | Accept (save record) |
| Cmd 24 | Delete (shown only for existing records, not new) |

---

## 4. User Stories

The following user stories define the business requirements for this module. Full story details are in the User Stories document.

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Access the Tender Type Maintenance Screen | P0 |
| US-002 | Search for a Tender Type by Code | P1 |
| US-003 | Add a New Tender Type | P0 |
| US-004 | Update an Existing Tender Type | P0 |
| US-005 | Delete a Tender Type | P1 |
| US-006 | Maintain Credit Card Commission Rates | P1 |
| US-007 | Maintain Credit Card Prefix Limits | P2 |
| US-008 | Maintain Reference Field Length | P2 |
| US-009 | Maintain Voucher Range | P2 |
| US-010 | Print Tender Type File Listing | P2 |

---

## 5. Business Rules

The following business rules govern this module. Full rule descriptions are in the Business Rules Wiki document.

| Rule ID | Summary |
|---|---|
| BR-001 | Tender Type search by code or browse via Roll keys |
| BR-002 | Tender Code search via Cmd 02 |
| BR-003 | Mandatory fields: Tender Type, Transaction Type, Description, G/L Accounts, Drawer Open |
| BR-004 | G/L Debit and Credit accounts must exist in G/L Master |
| BR-005 | Transaction Type must exist in A/R Transaction Type reference |
| BR-006 | Bank-in slip fields: Print, Create, Consolidate, Payment Group |
| BR-007 | Voucher Type validated against TBLFLD/TMTTYP; triggers voucher range prompt |
| BR-008 | Delete blocked if dependent ARTCTL reference-length records exist |
| BR-009 | Credit card commission rates maintained via ARR920 |
| BR-010 | Credit card prefix limits configurable per tender type |
| BR-011 | Reference field length configured via Cmd 04 when flag is Y |
| BR-012 | Voucher range auto-prompted on save for voucher tender codes |
| BR-013 | Print listing via Cmd 05 on search screen |

---

## 6. Process Flow

```mermaid
flowchart TD
    A[User opens Finance menu option 1] --> B[ARR015 - Security Check]
    B --> C{Authorised}
    C -- No --> Z[Access Denied]
    C -- Yes --> D[SCRN1 - Tender Type Search screen]
    D --> E{User action}
    E -- Cmd 01 --> Z2[Return to menu]
    E -- Cmd 02 --> F[Tender Code Search popup]
    E -- Cmd 03 --> G[Tender/Txn Type Search popup]
    E -- Cmd 05 --> H[Print Tender Type Listing]
    E -- Enter code --> I{Record found in ARTMST}
    I -- Not found --> J[New record mode]
    I -- Found --> K[SCRN2 - Tender Type Detail screen]
    J --> K
    K --> L{User action on SCRN2}
    L -- Cmd 07 Accept --> M[Validate all fields]
    M --> N{Validation passed}
    N -- No --> O[Display error on SCRN2]
    O --> K
    N -- Yes --> P[Save to ARTMST and BNKCTL]
    P --> Q{Voucher tender code}
    Q -- Yes --> R[Prompt Voucher Range Maintenance]
    Q -- No --> D
    L -- Cmd 24 Delete --> S{Dependent ARTCTL records}
    S -- Exist --> T[Error - cannot delete]
    T --> K
    S -- None --> U[Delete from ARTMST and BNKCTL]
    U --> D
    L -- Cmd 05 --> V[Open ARR920 Commission Rates]
    V --> K
    L -- Cmd 01 --> D
```

---

## 7. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Tender Type required | Tender Type blank | Error; save prevented |
| Transaction Type must exist | Not in ARCTRN | Error; save prevented |
| G/L Debit Account must exist | Not in GLMSTR | Error; save prevented |
| G/L Credit Account must exist | Not in GLMSTR | Error; save prevented |
| Drawer Open Required Y or N | Invalid value | Error; save prevented |
| Voucher Type valid | Not in TBLFLD/TMTTYP | Error; save prevented |
| Customer Number valid | Not in ARCUST for CC/ecommerce | Error; save prevented |
| Delete - no dependents | ARTCTL records exist | Error; delete prevented |
| Status S records | Attempting to edit System Use record | Fields protected; edit prevented |

---

## 8. Security and Authorisation

| Action | Required Access | Notes |
|---|---|---|
| View tender types | Finance menu access | ARR015 called at startup |
| Add / Update | Finance authorised user | Standard menu authority |
| Delete | Finance authorised user | Cmd 24 shown only for existing records |
| Maintain commission rates | Finance authorised user | ARR920 sub-call |

**Risk:** No second-level approval for changes. Any authorised user can modify system-wide payment methods.

---

## 9. Data Entities and ERD

Refer to the separate ERD document (`ARR803-ERD.md`) for the full entity relationship diagram.

**Key entities:**

| Entity | File | Role |
|---|---|---|
| Tender Type Master | ARTMST | Primary maintenance target |
| Transaction Type Reference | ARCTRN | Validation lookup |
| G/L Account Master | GLMSTR | Account validation |
| Bank-In Slip Control | BNKCTL | Bank-in configuration |
| Tender Type Control | ARTCTL | Reference field rules |
| Tender Type List | ARTENDL | Tender code grouping |
| Customer Master | ARCUST | Credit card / ecommerce customer link |

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| ARR920 | Credit card commission rate maintenance | Available (FASRC) |
| ARR808 | GST computation control for free-voucher types | Available (FASRC) |
| DATE10 | System date retrieval | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| ARR015 | Security access level check | Available (FASRC) |
| GETCMP | Get default company number | Available (CTLSRC) |
| TBLFLD | Table field lookup (voucher type validation) | Available (MMSRC) |

---

## 11. Error Messages

| Message | When Shown |
|---|---|
| "Transaction type not valid" | Entered Transaction Type not in ARCTRN |
| "G/L account not found" | Debit or Credit G/L account not in GLMSTR |
| "Customer number not found" | Customer Number not in ARCUST for credit card type |
| "Cannot delete - dependent records exist" | ARTCTL records with reference-length details exist |
| "Voucher type not valid" | Voucher type not in TBLFLD/TMTTYP |

---

## 12. Modification History

| Date | Modifier | Change |
|---|---|---|
| 31/03/1993 | Ng Yen Hing | Initial creation |
| 19/10/1994 | Jacinta Kong | Commission rate storage changed from decimal to percentage |
| 15/11/1995 | Jacinta Kong | ARR920 called for credit card commission; customer and commission removed from ARTMST direct entry |
| 25/03/1996 | Lee Lay Eng | BNKCTL extension added for bank-in slip printing on drawer close |
| 07/10/1998 | Chua Ee Shan | Date display changed to DD/MM/YYYY format |
| 02/01/2002 | Chua Ee Shan | Transaction type validation added against ARCTRN |
| 30/10/2002 | Chua Ee Shan | Prompt added for reference field length and type maintenance |
| 18/12/2003 | Chua Ee Shan | Set code field length extended from 5 to 12 characters |
| 23/04/2004 | Chua Ee Shan | Customer number prompt added for credit card tender types |
| 05/09/2006 | Chua Ee Shan | Cmd 06 added for credit card prefix limit maintenance |
| 09/07/2007 | Chua Ee Shan | Tender type field length extended; bank-in payment group added |
| 18/07/2007 | Chua Ee Shan | Tender code field added |
| 22/01/2008 | Chua Ee Shan | BNKCTL records deleted when tender/transaction type is deleted |
| 15/12/2009 | Chua Ee Shan | Voucher type, amount, and status added; Cmd 05 for print listing |
| 21/04/2010 | Lim Swee Ann | New voucher type V (free voucher without reference validation) added |
| 07/06/2010 | Chua Ee Shan | Status S (System Use) added |
| 31/08/2010 | Chua Ee Shan | Customer number prompt added for ecommerce tender types |
| 13/08/2020 | Chua Ee Shan | Support for new range of credit card tender types added |

---

## 13. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| No change approval | Any authorised user can modify system-wide payment methods | US-003, US-004 |
| Delete impact | Deleting a live tender type causes GL posting discrepancies in reports | US-005 |
| Status S records | System Use tender types must not be modified by business users | US-004 |
| Commission rate format | Stored as percentage; ensure integrations interpret correctly | US-006 |

---

## 14. Considerations for Modernisation

1. Implement a change-approval workflow for modifications to live tender types.
2. Replace green-screen interface with a web-based Finance configuration portal.
3. Add a full audit trail for tender type changes (who, what, when).
4. Consolidate commission rates, prefix limits, and voucher ranges into a single tabbed interface.
5. Enforce separation of duties for tender type creation and approval.
6. Replace MENUCTL file-based security with role-based access control.
