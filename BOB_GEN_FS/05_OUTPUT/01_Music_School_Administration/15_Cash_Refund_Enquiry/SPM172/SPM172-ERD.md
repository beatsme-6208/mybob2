# School Cash Refund Enquiry
## Entity Relationship Document (ERD)

**Module:** School Cash Refund Enquiry
**Primary Program:** SPM172
**CSV S No:** 15
**Standard:** Business View v2
**Date:** December 2026

---

## 1. Overview

The enquiry reads AR tender records (physical file accessed via ARTENDL4) filtered to cash refund transaction type. Each record is linked to a payment reference header (SPMPYHL3) and optionally to a refund approval header (SPMRFHL1). Names are resolved from the Student Master (SSTMST) or Payer Master (SPMPAY). School access is controlled per row via SGM527.

---

## 2. Entity Relationship Diagram

```mermaid
erDiagram
    CashRefundTransaction {
        int Century PK
        int Date PK
        int TransactionCount PK
        int CustomerNumber
        int SchoolCode
        decimal Amount
        int TransactionType
        int TenderType
    }

    PaymentReferenceHeader {
        int TransactionCount PK
        string RefundType
        int PaymentNumber
        int SchoolCode
    }

    RefundApprovalHeader {
        int SchoolCode PK
        int PaymentNumber PK
        int ApprovalNumber
        int ApproverUserNumber
    }

    StudentMaster {
        int StudentNumber PK
        string FirstName
        string LastName
    }

    PayerMaster {
        int PayerNumber PK
        string FirstName
        string LastName
    }

    SchoolUserAccess {
        int UserNumber PK
        string SchoolGroup
    }

    CashRefundTransaction ||--|| PaymentReferenceHeader : linked
    PaymentReferenceHeader ||--o| RefundApprovalHeader : optional
    PaymentReferenceHeader }o--o| StudentMaster : type1
    PaymentReferenceHeader }o--o| PayerMaster : type0
    SchoolUserAccess ||--o{ CashRefundTransaction : accessFilter
```

**Diagram 4 -- ERD:**

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

*Figure 4: ERD -- Cash Refund transactions with payment reference, approval, and name resolution.*

---

## 3. Entity Descriptions

### 3.1 Cash Refund Transaction (physical file accessed via ARTENDL4)

**Business Purpose:** Stores individual AR tender transactions. This module reads only those with transaction type 35 and tender type 1 (cash).

| Business Name | Type | Notes |
|---|---|---|
| Century | 1-digit number | Key part 1 (with Date forms YYYYMMDD) |
| Date | 6-digit number | Key part 2 (YYMMDD) |
| Transaction Count | Number | Internal reference |
| Customer Number | Number | Student or payer number |
| School Code | 3-digit number | Identifies the school |
| Amount | Decimal | Refund amount |
| Transaction Type | Number | 35 = cash refund (only type shown) |
| Tender Type | Number | 1 = cash |

---

### 3.2 Payment Reference Header (accessed via SPMPYHL3)

**Business Purpose:** Provides the refund type (student or non-student) and payment number for each transaction.

---

### 3.3 Refund Approval Header (accessed via SPMRFHL1)

**Business Purpose:** Provides the approval reference number and the name of the person who authorised the refund.

---

### 3.4 Student Master (physical file: SSTMST)

**Business Purpose:** Resolves a student number to a full name for display in the results list.

---

### 3.5 Payer Master (physical file: SPMPAY)

**Business Purpose:** Resolves a non-student payer number to a full name for display in the results list.

---

### 3.6 School User Access

**Business Purpose:** Determines which schools the current user is permitted to view. Used per-row during the subfile load.

---

## 4. Relationships Summary

| Relationship | Type | Description |
|---|---|---|
| CashRefundTransaction to PaymentReferenceHeader | One-to-one | Each AR tender record has one payment reference |
| PaymentReferenceHeader to RefundApprovalHeader | One-to-zero-or-one | Approval may not exist for all refunds |
| PaymentReferenceHeader to StudentMaster | Optional | Used when refund type = '1' (student) |
| PaymentReferenceHeader to PayerMaster | Optional | Used when refund type = '0' (non-student) |

---

## 5. Database Design Findings

| # | Finding |
|---|---|
| F-001 | The date is stored as century + 6-digit (YYMMDD) across two separate fields, requiring DAT512 to construct the 8-digit YYYYMMDD. This is a Y2K-era split-date pattern. |
| F-002 | The From Date key uses the century+6-digit composite key format for the ARTENDL4 logical file. The To Date comparison is done application-side by comparing the read date against WTOCEN+WTODT6. |
| F-003 | School access is checked per-row during the load (not at program entry). This means the program reads all records in the date range and silently skips inaccessible ones, which is inefficient for large date ranges with limited school access. |
| F-004 | The transaction type filter (type 35, tender 1) is applied application-side during the sequential read. There is no keyed access to pre-filter by type at the database level. |
| F-005 | SPM957 (drill-down) receives only the YPFNUM (payment number) parameter. The refund detail view is entirely managed by SPM957; SPM172 has no knowledge of the detail content. |
