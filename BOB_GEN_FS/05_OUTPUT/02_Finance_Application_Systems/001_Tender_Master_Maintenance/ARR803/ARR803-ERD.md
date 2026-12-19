# ARR803 - Tender Type Master Maintenance
## Entity Relationship Diagram

**System:** Finance Application Systems
**Module:** Tender Type Master Maintenance
**Program:** ARR803
**Document Version:** 1.0
**Generated:** December 2026

---

## Entities and Relationships

The following diagram shows the data entities accessed or maintained by the Tender Type Master Maintenance module. Business names are used throughout; technical file names are shown in parentheses for traceability.

```mermaid
erDiagram
    TENDER_TYPE_MASTER {
        string TenderType PK "Unique payment method code"
        string TenderCode FK "Grouping code"
        string Description "Business name of the tender type"
        string TransactionType FK "A/R transaction classification"
        string GLDebitMajor FK "G/L Debit account major"
        string GLDebitMinor "G/L Debit account minor"
        string GLDebitSub "G/L Debit sub-account"
        string GLCreditMajor FK "G/L Credit account major"
        string GLCreditMinor "G/L Credit account minor"
        string GLCreditSub "G/L Credit sub-account"
        string DrawerOpenRequired "Y/N - must cashier drawer be open"
        string ProjectCode "Cost centre for this tender type"
        string PrintBankInSlip "Y/N - print bank-in slip on close"
        string CreateBankInTxn "Y/N - auto-create bank-in record"
        string Consolidate "Y-Consolidate / N-Details"
        string BankInPaymentGroup "Bank-in grouping code"
        string MaintainReferenceField "Y/N - reference number required"
        number CustomerNumber "Customer account for CC/ecommerce"
        string VoucherType "Voucher classification"
        number VoucherAmount "Face value of voucher"
        string Status "A-Active / I-Inactive / S-System"
    }

    TRANSACTION_TYPE_REFERENCE {
        string TransactionType PK "A/R transaction code"
        string Description "Transaction type description"
    }

    GL_ACCOUNT_MASTER {
        string AccountMajor PK "G/L major account code"
        string AccountMinor PK "G/L minor account code"
        string SubAccount PK "G/L sub-account code"
        string Description "Account description"
    }

    BANK_IN_SLIP_CONTROL {
        string TenderType FK "Links to Tender Type Master"
        string TransactionType FK "Transaction type"
        string PaymentGroup "Bank-in payment group"
        string ConsolidateFlag "Y/N consolidation flag"
    }

    TENDER_TYPE_CONTROL {
        string TenderType FK "Links to Tender Type Master"
        string TransactionType FK "Transaction type"
        number ReferenceFieldLength "Length of required reference field"
        string ReferenceFieldType "Type of reference field"
    }

    TENDER_TYPE_LIST {
        string TenderCode PK "Tender code grouping"
        string Description "Tender code description"
    }

    CUSTOMER_MASTER {
        number CustomerNumber PK "Customer account number"
        string CustomerName "Customer business name"
    }

    TENDER_TYPE_MASTER ||--o{ TENDER_TYPE_CONTROL : "has reference rules"
    TENDER_TYPE_MASTER ||--o{ BANK_IN_SLIP_CONTROL : "controls bank-in"
    TENDER_TYPE_MASTER }o--|| TRANSACTION_TYPE_REFERENCE : "classified by"
    TENDER_TYPE_MASTER }o--|| GL_ACCOUNT_MASTER : "debits to"
    TENDER_TYPE_MASTER }o--|| GL_ACCOUNT_MASTER : "credits to"
    TENDER_TYPE_MASTER }o--o| TENDER_TYPE_LIST : "grouped under"
    TENDER_TYPE_MASTER }o--o| CUSTOMER_MASTER : "linked to customer"
```

---

## Entity Descriptions

| Entity (Business Name) | File Name | Description |
|---|---|---|
| Tender Type Master | ARTMST | Primary record defining each payment method |
| Transaction Type Reference | ARCTRN | Reference table of valid A/R transaction types |
| G/L Account Master | GLMSTR | General Ledger chart of accounts |
| Bank-In Slip Control | BNKCTL | Controls bank-in slip printing and grouping per tender/transaction |
| Tender Type Control | ARTCTL | Reference field length rules per tender/transaction type |
| Tender Type List | ARTENDL | Enumeration list of tender codes |
| Customer Master | ARCUST | Customer account master (used for credit card / ecommerce tender types) |

---

## Key Relationships

- One **Tender Type** is classified by exactly one **Transaction Type**.
- One **Tender Type** may be linked to one or zero **Customer Master** records (for credit card and ecommerce types only).
- One **Tender Type** may have zero or more **Bank-In Slip Control** records (one per transaction type combination).
- One **Tender Type** may have zero or more **Tender Type Control** records defining reference field rules.
- One **Tender Type** may belong to zero or one **Tender Type List** (grouping code).
- One **Tender Type** posts transactions to one **G/L Debit Account** and one **G/L Credit Account**.

---

## Diagram Placeholder - Component Interaction

> **[DIAGRAM PLACEHOLDER]** A component interaction diagram showing ARR803 calling ARR920 (commission rates), ARR808 (GST control), and the reference search programs is to be created separately.

---

*Note: Mermaid diagram above shows logical business entity relationships. Actual physical file names are listed in the Entity Descriptions table.*
