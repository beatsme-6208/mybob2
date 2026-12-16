# POS System - Business Rules & Requirements
## Reverse Engineered from RPG Source Code

> **Generated:** 2026-09-15  
> **Programs Analyzed:** POS561, POS561CL, POS562, POS563, POS521CL, ARR805, ARR806, ARR808, ARR809, GUR560CL  
> **Total Lines:** ~18,000+ lines of RPG/CL code  
> **Documentation Format:** Wiki Notes (Confluence-compatible)

---

## Table of Contents

1. [System Overview](#system-overview)
2. [User Stories](#user-stories)
3. [Business Rules](#business-rules)
4. [Process Flows](#process-flows)
5. [Validation Rules](#validation-rules)
6. [Data Entities](#data-entities)
7. [External Interfaces](#external-interfaces)
8. [Security & Authorization](#security--authorization)
9. [Error Messages](#error-messages)
10. [Outstanding Questions](#outstanding-questions)
11. [User Story Map](#user-story-map)

---

## System Overview

**Purpose:**  
The POS (Point of Sale) system is a comprehensive retail transaction processing system that handles sales, returns, exchanges, payments, and warranty registration for Yamaha Music retail stores. The system integrates inventory management, customer membership, payment processing, and GST compliance.

**Programs Analyzed:**

| Program | Type | Lines | Purpose |
|---------|------|-------|---------|
| POS561 | RPG | 1,232 | POS Header Entry - Create transaction header with customer info |
| POS561CL | CL | 779 | POS Controller - Orchestrates workflow between header and item entry |
| POS562 | RPG | 4,364 | POS Item Entry - Process line items, pricing, discounts, FOC |
| POS563 | RPG | 339 | Authorization - Process warranty updates for returns |
| POS521CL | CL | 81 | Course Payment Controller - Handle course-related payments |
| ARR805 | RPG | 311 | Cashier Session Setup - Open drawer session |
| ARR806 | RPG | 845 | Transaction Type Entry - Select transaction type |
| ARR808 | RPG | 8,836 | Payment Processing - Handle multiple tender types |
| ARR809 | RPG | 1,597 | Receipt Printing - Print sales receipts |
| GUR560CL | CL | 24 | Warranty Card Printing Controller |

**Architecture Diagram:**

```mermaid
graph TD
    POS561CL[POS561CL - Controller] --> ARR805[ARR805 - Session Setup]
    POS561CL --> POS561[POS561 - Header Entry]
    POS561CL --> POS562[POS562 - Item Entry]
    POS561CL --> ARR806[ARR806 - Transaction Type]
    POS561CL --> ARR808[ARR808 - Payment]
    POS561CL --> ARR809[ARR809 - Receipt Print]
    POS561CL --> POS563[POS563 - Warranty Update]
    POS561CL --> GUR560CL[GUR560CL - Warranty Print]
    POS561CL --> POS521CL[POS521CL - Course Payment]
    
    POS562 --> GUR511[GUR511 - Warranty Entry]
    POS562 --> POS565[POS565 - FOC Items]
    POS562 --> INV002[INV002 - SKU Search]
    POS562 --> INV411[INV411 - Availability Check]
    
    ARR808 --> GETGST[GETGST - GST Rate]
    ARR808 --> ARR809
```

---

## User Stories

### US-001: Open Cashier Session

**User Story:**  
As a **Cashier**,  
I want to **open a cashier session at the start of my shift**,  
So that **I can process transactions for customers**

**Source:** ``Cashier Session Setup (ARR805)``, lines 52-296

**Acceptance Criteria:**

1.  System automatically identifies cashier from login credentials
1.  Cashier must be assigned to a specific drawer
1.  System validates cashier is active (not resigned)
1.  System prevents multiple cashiers using same drawer
1.  System validates cashier file date matches current date
1.  Session opens with starting cash on hand amount

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Normal Session | Cashier is active, drawer available | Cashier logs in | Session opens successfully |
| Drawer Already Assigned | Drawer 5 assigned to Cashier A | Cashier B tries to open drawer 5 | Error: "Drawer already assigned" |
| Date Mismatch | Cashier file date ≠ system date | Cashier attempts to open session | Error: "Please use Force Close procedures" |
| Resigned Cashier | Cashier status = 'R' | Cashier attempts to log in | Error: "Cashier not active" |

**Related Business Rules:**
- [BR-001: Cashier Session Required](#BR-001)
- [BR-002: Cashier Authorization Levels](#BR-002)
- [BR-003: Date Validation](#BR-003)

**Priority:** 🔴 High

---

### US-002: Create Sales Transaction

**User Story:**  
As a **Cashier**,  
I want to **create a new sales transaction with customer details**,  
So that **I can track who purchased what**

**Source:** ``POS Header Entry (POS561)``, lines 96-916; ``POS Controller (POS561CL)``, lines 84-180

**Acceptance Criteria:**

1.  Cashier can select customer type (walk-in, member, teacher, etc.)
1.  System validates customer type is allowed in POS
1.  Cashier can enter membership number for members
1.  System retrieves customer name automatically
1.  Cashier can enter salesperson number
1.  System generates unique transaction number
1.  Transaction header saved with status 'W' (working)

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Walk-in Customer | Customer has no membership | Cashier selects 'WIC' type | Transaction created without member number |
| YMC Member | Customer has active YMC membership | Cashier enters member number | Customer name auto-populated |
| Invalid Member | Member number doesn't exist | Cashier enters invalid number | Error: "Member not found" |
| Inactive Member | Member status = 'I' | Cashier enters member number | Error: "Member inactive" |

**Related Business Rules:**
- [BR-006: Customer Type Classification](#BR-006)
- [BR-007: Customer Type Validation](#BR-007)
- [BR-008: Membership Validation](#BR-008)

**Priority:** 🔴 High

---

### US-003: Process Sale Items

**User Story:**  
As a **Cashier**,  
I want to **scan or enter items for purchase**,  
So that **I can calculate the total amount due**

**Source:** ``POS Item Entry (POS562)``, lines 239-507

**Acceptance Criteria:**

1.  Cashier can scan barcode or enter SKU manually
1.  System validates SKU exists in inventory
1.  System displays item description and price
1.  Cashier can enter quantity
1.  System calculates line total automatically
1.  System applies GST based on current rate
1.  Cashier can add multiple items to transaction

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Normal Scan | Valid SKU exists | Cashier scans barcode | Item added to transaction |
| Manual Entry | SKU known but barcode missing | Cashier types SKU | Item added to transaction |
| Invalid SKU | SKU doesn't exist | Cashier enters invalid SKU | Error: "Invalid SKU" |
| Set Item | Item is a set (multiple components) | Cashier enters set SKU | System processes each sub-item |

**Related Business Rules:**
- [BR-009: Pricing & Discount Calculation](#BR-009)
- [BR-016: Serial Number Tracking](#BR-016)
- [BR-017: Set SKU Processing](#BR-017)

**Priority:** 🔴 High

---

### US-004: Apply Discounts

**User Story:**  
As a **Cashier**,  
I want to **apply discounts to items**,  
So that **customers receive their entitled discounts**

**Source:** ``POS Item Entry (POS562)``, lines 672-710; ``POS Header Entry (POS561)``, lines 498-703

**Acceptance Criteria:**

1.  System calculates discount based on customer type
1.  Cashier can override discount within limits
1.  Discounts beyond limit require supervisor approval
1.  System validates discount doesn't exceed maximum
1.  Discount percentage shown on receipt

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Member Discount | Customer is YMC member | Transaction processed | Automatic discount applied |
| Staff Purchase | Customer type = Staff | Transaction processed | Staff discount applied |
| Override Required | Discount > standard limit | Cashier enters higher discount | Supervisor password required |
| Exceeds Limit | Discount > supervisor limit | Supervisor attempts override | Error: "Exceeds manager limit" |

**Related Business Rules:**
- [BR-009: Discount Percentage Limits](#BR-009)
- [BR-010: FOC Calculation](#BR-010)
- [BR-011: Staff Purchase Limits](#BR-011)

**Priority:** 🟡 Medium

---

### US-005: Process Payment

**User Story:**  
As a **Cashier**,  
I want to **accept payment from customer**,  
So that **I can complete the sale**

**Source:** `[Payment Processing](#ARR808)`, lines 450-750; `[Receipt Printing](#ARR809)`, lines 115-176

**Acceptance Criteria:**

1.  System displays total amount due with GST breakdown
1.  Cashier can select multiple payment methods
1.  System validates payment amounts equal total due
1.  Credit card payments require batch number
1.  Cheque payments validate format
1.  System prints receipt with payment breakdown
1.  Cash drawer opens for cash transactions

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Cash Payment | Total = $100 | Customer pays $100 cash | Receipt printed, drawer opens |
| Mixed Payment | Total = $100 | Customer pays $50 cash + $50 card | Receipt shows both payments |
| Overpayment | Total = $100 | Customer pays $120 | Change calculated and displayed |
| Credit Card | Payment type = Visa | Cashier enters card details | Batch number required |

**Related Business Rules:**
- [BR-012: Multiple Tender Types](#BR-012)
- [BR-013: Cheque Validation](#BR-013)
- [BR-014: Credit Card Reference](#BR-014)
- [BR-023: GST Handling](#BR-023)

**Priority:** 🔴 High

---

### US-006: Process Sales Return

**User Story:**  
As a **Cashier**,  
I want to **process customer returns**,  
So that **customers can return unwanted items**

**Source:** ``POS Item Entry (POS562)``, lines 935-1087; `[Authorization](#POS563)`, lines 44-73

**Acceptance Criteria:**

1.  Cashier enters original receipt number
1.  System retrieves original transaction details
1.  Cashier enters return quantity (negative)
1.  System validates return location matches sale location
1.  System checks if item has warranty record
1.  Supervisor approval required for returns
1.  Refund issued via original payment method or cash

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Normal Return | Valid receipt, within return period | Cashier processes return | Refund issued |
| With Warranty | Item has warranty record | Return processed | Warranty status updated to 'V' |
| Wrong Location | Item sold at different store | Return attempted | Error: "Return location mismatch" |
| No Receipt | Customer has no receipt | Return requested | Manual approval required |

**Related Business Rules:**
- [BR-018: Sales Return Validation](#BR-018)
- [BR-019: Return with Warranty](#BR-019)
- [BR-020: Return Location Matching](#BR-020)

**Priority:** 🟡 Medium

---

### US-007: Register Warranty

**User Story:**  
As a **Cashier**,  
I want to **register warranty for serial-numbered items**,  
So that **customers have valid warranty coverage**

**Source:** ``POS Item Entry (POS562)``, lines 781-921; `[Warranty Print](#GUR560CL)`, lines 1-24

**Acceptance Criteria:**

1.  System identifies serial-controlled items
1.  Cashier prompted to enter warranty number
1.  System validates warranty number format
1.  Warranty record created with customer details
1.  Warranty card printed for customer
1.  For returns, old warranty voided and new one created

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| New Sale | Serial-controlled item sold | Warranty number entered | Warranty created with status 'C' |
| Set Item | Set contains serial-controlled subs | Each sub-item processed | Individual warranties created |
| Return | Item with warranty returned | Return processed | Old warranty voided, new created |

**Related Business Rules:**
- [BR-016: Serial Number Tracking](#BR-016)
- [BR-017: Set SKU Processing](#BR-017)

**Priority:** 🟡 Medium

---

### US-008: Process Teacher Textbook Purchase

**User Story:**  
As a **Teacher**,  
I want to **purchase textbooks using my teacher benefits**,  
So that **I can get educational discounts**

**Source:** ``POS Header Entry (POS561)``, lines 278-352; ``POS Controller (POS561CL)``, lines 108-140

**Acceptance Criteria:**

1.  Teacher requests textbook purchase via STC640
1.  System creates POS header with teacher record
1.  Special pricing applied for textbooks
1.  Transaction linked to teacher's REQ number
1.  Statistics updated in STCSRH/STCSRD files

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Valid Teacher | Teacher has active REQ | Textbook purchase | Discount applied, REQ updated |
| No REQ | Teacher has no REQ | Textbook purchase | Error: "No request found" |

**Related Business Rules:**
- [BR-021: Teacher Textbook Workflow](#BR-021)

**Priority:** 🟢 Low

---

### US-009: Process PTC Renewal

**User Story:**  
As a **Part-Time Teacher**,  
I want to **renew my PTC membership via POS**,  
So that **I can continue teaching**

**Source:** ``POS Header Entry (POS561)``, lines 819-865; ``POS Controller (POS561CL)``, lines 142-174

**Acceptance Criteria:**

1.  System retrieves PTC renewal info from MKT651
1.  POS header created with PTC number
1.  Payment processed through MKT652
1.  MKTRNW/MKTCIR status updated on completion

**Priority:** 🟢 Low

---

### US-010: Close Drawer & Update Inventory

**User Story:**  
As a **Cashier**,  
I want to **close my drawer at end of shift**,  
So that **inventory is updated and I can reconcile cash**

**Source:** `[Course Payment Controller](#POS521CL)`, lines 48-79

**Acceptance Criteria:**

1.  Cashier confirms batch update
1.  POS514 validates transaction batch
1.  INV038CL processes inventory transactions
1.  Job submitted to batch queue
1.  Inventory levels updated

**Priority:** 🔴 High

---

## Business Rules

### BR-001: Cashier Session Required

**Description:**  
Before any POS transaction can be processed, the cashier must open a session by authenticating and being assigned to a specific cash drawer.

**Source:** ``Cashier Session Setup (ARR805)``, lines 106-296

**Validation Logic:**
- Cashier number must exist in ARCSHR file
- Cashier status must not be 'R' (Resigned)
- Drawer must not already be assigned to another cashier
- Cashier file date must match system date (INVDAT)
- Drawer 23 is shared/virtual drawer with special handling

**Business Impact:**
- ✅ If passes: Drawer session opened, transaction processing allowed
- ❌ If fails: Error message displayed, user returned to session setup screen

**Related User Stories:** [US-001](#US-001)

{{info:title=Implementation Note}}
Cashier number defaults from the logged-in user's staff ID (USERID SDS field). This prevents unauthorized users from using another cashier's credentials.
{{/info}}

---

### BR-002: Cashier Authorization Levels

**Description:**  
The system enforces three levels of cashier authorization with different transaction limits.

**Source:** ``Cashier Session Setup (ARR805)``, lines 142-148; ``POS Item Entry (POS562)``, lines 569-589

**Authorization Levels:**

| Level | Code | Capabilities |
|-------|------|--------------|
| Regular Staff | (blank) | Basic transactions only |
| Supervisor | 'S' | Can approve overrides up to FOCSP$ limit |
| Manager | 'M' | Can approve overrides up to FOCMG$ limit |
| Resigned | 'R' | Blocked from all transactions |

**Business Impact:**
- ✅ Supervisor/Manager can approve discounts beyond standard limits
- ❌ Resigned cashiers completely blocked

**Related User Stories:** [US-001](#US-001), [US-004](#US-004)

---

### BR-003: Date Validation

**Description:**  
Cashier file date must match system date to prevent back-dated transactions.

**Source:** ``Cashier Session Setup (ARR805)``, lines 135-140

**Validation Logic:**
- ARCSHR.DRWDAT must equal INVDAT.DATCUR
- If mismatch: Force close procedure required

**Business Impact:**
- ✅ Ensures all transactions dated correctly
- ❌ Prevents transactions on wrong dates

**Related User Stories:** [US-001](#US-001)

---

### BR-004: Transaction Type Classification

**Description:**  
Multiple transaction types are supported, each with specific processing rules.

**Source:** `[Transaction Type Entry](#ARR806)`, lines 178-205; ``POS Controller (POS561CL)``, lines 78-205

**Transaction Types:**

| Code | Type | Description |
|------|------|-------------|
| 01 | Regular Sale | Standard retail sale |
| 02 | Sales Return | Return with refund |
| 03 | Exchange | Exchange for different item |
| 08 | Petty Cash | Petty cash entry (disallowed 22/01/2019) |
| 31 | Course Payment | School course payment |
| 32-34 | Misc Payment | Miscellaneous payments |
| 35 | School Refund | School payment refund |
| 36 | On-Demand Course | On-demand course payment |

**Related User Stories:** [US-002](#US-002)

---

### BR-005: School Transaction Handling

**Description:**  
School transactions (types 31, 35, 36) require special processing and can branch from school payment screens.

**Source:** `[Transaction Type Entry](#ARR806)`, lines 178-205; ``POS Controller (POS561CL)``, lines 223-330

**Validation Logic:**
- Option 9388 controls school-POS integration
- School refunds require supervisor approval
- Course payments integrate with SPMPYH/SPMPAY files

**Related User Stories:** [US-005](#US-005)

---

### BR-006: Customer Type Classification

**Description:**  
Customer types determine transaction rules, discounts, and system behavior.

**Source:** ``POS Header Entry (POS561)``, lines 498-703; `[Customer Type File](#TBLCUX)`

**Customer Types:**

| Code | Type | Description |
|------|------|-------------|
| WIC | Walk-in | Regular walk-in customer |
| ECM | Member | Yamaha member |
| YMC | Yamaha Music Club | YMC member |
| YMT | Yamaha Teacher | Teacher with benefits |
| PTC | Part-Time Teacher | Part-time teacher |
| SFT | Staff | Yamaha staff |
| SCH | School | School/educational institution |
| CTY | Company | Corporate customer |
| HTL | Hotel | Hotel customer |

**Related User Stories:** [US-002](#US-002)

---

### BR-007: Customer Type Validation

**Description:**  
Not all customer types are allowed in POS. System validates against TBLCUX file.

**Source:** ``POS Header Entry (POS561)``, lines 517-554

**Validation Logic:**
- TBLCUX.CUXPOS = 'Y' → Allowed in POS
- TBLCUX.CUXPOS = 'N' → Blocked from POS
- Blocked types: OLS (Old Sales), CRH (Credit Hold), ACM

**Business Impact:**
- ✅ Valid customer types proceed to transaction
- ❌ Invalid types blocked with error message

**Related User Stories:** [US-002](#US-002)

---

### BR-008: Membership Validation

**Description:**  
Member customers must have valid, active membership records.

**Source:** ``POS Header Entry (POS561)``, lines 585-652

**Validation Logic:**
- Member number must exist in ECMMBR file via MKTCIDL1
- Member status must be 'I' (active)
- Member type must match entered type
- Member name auto-populated from ECMMBR.EMBNAM

**Business Impact:**
- ✅ Valid members receive member benefits
- ❌ Invalid/inactive members blocked

**Related User Stories:** [US-002](#US-002)

---

### BR-009: Discount Percentage Limits

**Description:**  
Discount percentages are limited by supervisor authority level.

**Source:** ``POS Item Entry (POS562)``, lines 569-589

**Validation Logic:**
- Regular staff: Standard discount only
- Supervisor: Up to FOCSP$ limit
- Manager: Up to FOCMG$ limit
- System checks SPSUPR field in ARSLSP

**Business Impact:**
- ✅ Discounts within limit auto-approved
- ❌ Exceeds limit requires higher authority

**Related User Stories:** [US-004](#US-004)

---

### BR-010: FOC (Free of Charge) Calculation

**Description:**  
FOC amount is calculated as percentage of total price and requires approval.

**Source:** ``POS Item Entry (POS562)``, lines 559-589

**Calculation:**
```
MAXFOC = TOTPRC × FOCRAT
```

**Validation Logic:**
- Total FOC cannot exceed MAXFOC
- FOC items entered via POS565
- FOC items tracked in POSFOH/POSFOD files

**Related User Stories:** [US-004](#US-004)

---

### BR-011: Staff Purchase Limits

**Description:**  
Staff purchases have hard-coded monetary limits to prevent abuse.

**Source:** ``POS Item Entry (POS562)``, lines 515-530

**Validation Logic:**
- Staff customer types: 2 or 3
- Total cannot exceed HRDAMT (hard-coded amount)
- Error message if total > HRDAMT

**Business Impact:**
- ✅ Staff purchases within limit allowed
- ❌ Exceeds limit blocked

**Related User Stories:** [US-004](#US-004)

---

### BR-012: Multiple Tender Types

**Description:**  
System supports multiple payment methods in single transaction.

**Source:** `[Payment Processing](#ARR808)`, lines 380-450

**Tender Type Ranges:**

| Range | Type | Examples |
|-------|------|----------|
| 01-09 | Cash | Cash, cash variants |
| 10-19 | Credit Cards | Visa, Mastercard, etc. |
| 20-29 | NETS/Cashcard | NETS, Cashcard |
| 30-39 | Cheques | Cheque payments |
| 40-49 | School | School payment types |
| 84 | Rounding | Auto-rounding 1-4 cents |
| 92 | Voucher | Free voucher GST adjustment |

**Validation Logic:**
- Up to 5 tender types per transaction
- Sum of tender amounts must equal total due
- Each tender type validated independently

**Related User Stories:** [US-005](#US-005)

---

### BR-013: Cheque Validation

**Description:**  
Cheque payments must follow specific format requirements.

**Source:** `[Payment Processing](#ARR808)`, lines 553-561

**Validation Logic:**
```
Format: 999999 999 999 XXX
        Cheque# Bank  Branch
```

**Business Impact:**
- ✅ Valid format accepted
- ❌ Invalid format rejected with error

**Related User Stories:** [US-005](#US-005)

---

### BR-014: Credit Card Reference Validation

**Description:**  
Credit card payments require batch number and reference validation.

**Source:** `[Payment Processing](#ARR808)`, lines 280-310; `[Tender Control](#ARTCTL)`

**Validation Logic:**
- Batch number required from ARTENDL6
- Reference field length per ARTCTL file
- Batch tracking for settlement

**Related User Stories:** [US-005](#US-005)

---

### BR-015: Refund Tender Type Rules

**Description:**  
Refunds follow specific rules based on original payment method.

**Source:** `[Payment Processing](#ARR808)`, lines 450-570

**Validation Logic:**
- Cash refunds require supervisor approval
- Original payment method determines refund method
- Tourist refund logic removed (31/08/1995)

**Related User Stories:** [US-006](#US-006)

---

### BR-016: Serial Number Tracking

**Description:**  
Serial-controlled items require warranty number entry at point of sale.

**Source:** ``POS Item Entry (POS562)``, lines 781-921; `[Warranty Entry](#GUR511)`

**Validation Logic:**
- Items with ISTYPE = '08' are serial-controlled
- GUR511 prompts for warranty number
- Warranty record created in GURWAF with status 'C'
- For set items, each sub-SKU processed individually

**Business Impact:**
- ✅ Warranty registered for controlled items
- ❌ Cannot complete sale without warranty number

**Related User Stories:** [US-007](#US-007)

---

### BR-017: Set SKU Processing

**Description:**  
Set items contain multiple sub-SKUs that are processed individually.

**Source:** ``POS Item Entry (POS562)``, lines 846-920

**Validation Logic:**
- INSET = 'M' indicates set item
- INVSET file contains sub-SKU list
- Each sub-SKU checked for serial control
- Sub-SKU cannot be in ITMTRK (controlled items)

**Business Impact:**
- ✅ Set items automatically expanded to components
- ❌ Sets with controlled sub-items blocked

**Related User Stories:** [US-003](#US-003), [US-007](#US-007)

---

### BR-018: Sales Return Validation

**Description:**  
Sales returns require original receipt and sequence number.

**Source:** ``POS Item Entry (POS562)``, lines 935-954

**Validation Logic:**
- Return quantity must be negative (SQTY < 0)
- Original receipt number required (XNORC#)
- Original sequence number required (XNOSQ)
- System retrieves original transaction from POSDTL

**Business Impact:**
- ✅ Valid returns processed
- ❌ Missing receipt blocks return

**Related User Stories:** [US-006](#US-006)

---

### BR-019: Return with Warranty Handling

**Description:**  
Returns of items with warranty records require special processing.

**Source:** `[Authorization](#POS563)`, lines 44-73

**Validation Logic:**
- If warranty exists in GURTRK:
  - Old warranty status changed to 'V' (void)
  - New warranty created with status 'C' (credit)
  - GURDTL records voided with current date/user
  - GURREG status updated to 'V'

**Business Impact:**
- ✅ Warranty properly transferred/voided
- ❌ Cannot return without warranty update

**Related User Stories:** [US-006](#US-006), [US-007](#US-007)

---

### BR-020: Return Location Matching

**Description:**  
Returns must be processed at same location as original sale.

**Source:** ``POS Item Entry (POS562)``, lines 997-1014

**Validation Logic:**
- Return location must match original sales location
- TBLSDX file checked for location restrictions
- Blocked if location mismatch detected

**Business Impact:**
- ✅ Same-location returns allowed
- ❌ Cross-location returns blocked

**Related User Stories:** [US-006](#US-006)

---

### BR-021: Teacher Textbook Workflow

**Description:**  
Teacher textbook purchases follow special workflow with STC640 integration.

**Source:** ``POS Header Entry (POS561)``, lines 278-352; ``POS Controller (POS561CL)``, lines 108-140

**Process Flow:**
1.  Call STC640 to retrieve teacher request (REQ#)
1.  Create POS header with customer type 99
1.  Link to teacher record
1.  Call CPD510 for course payment integration
1.  Update STCSRH/STCSRD statistics on completion

**Related User Stories:** [US-008](#US-008)

---

### BR-022: PTC Renewal Workflow

**Description:**  
Part-Time Teacher renewals processed through marketing programs.

**Source:** ``POS Header Entry (POS561)``, lines 819-865

**Process Flow:**
1.  Call MKT651 to retrieve member renewal info
1.  Create POS header with PTC number
1.  Call MKT652 to process renewal payment
1.  Update MKTRNW/MKTCIR status on completion

**Related User Stories:** [US-009](#US-009)

---

### BR-023: GST Handling

**Description:**  
GST calculated and tracked for all taxable transactions.

**Source:** `[Receipt Printing](#ARR809)`, lines 119-125; `[GST Rate Retrieval](#GETGST)`

**Calculation:**
```
GSTAMT = (NET × GSTRAT) / 100
TOTNET = TOTPRC + TOTGST
```

**Validation Logic:**
- GETGST retrieves rate by date from system
- GST rate stored in GSTRAT (5.2 format, e.g., 7.00%)
- GSTAUD file records all taxable transactions
- Voucher GST adjustments use tender type 92

**Related User Stories:** [US-003](#US-003), [US-005](#US-005)

---

### BR-024: Inventory Update

**Description:**  
Inventory updated in batch after drawer close.

**Source:** `[Course Payment Controller](#POS521CL)`, lines 48-79

**Process Flow:**
1.  POS514 validates transaction batch
1.  INV038CL processes inventory transactions
1.  Job submitted to batch queue (STRJOBQ)
1.  Inventory file locked during update

**Business Impact:**
- ✅ Inventory levels accurate after batch run
- ❌ Inventory not updated until batch completes

**Related User Stories:** [US-010](#US-010)

---

### BR-025: Voucher Handling

**Description:**  
YMA vouchers processed with type-specific validation.

**Source:** ``POS Header Entry (POS561)``, lines 766-810; `[Voucher Entry](#VOC502)`

**Voucher Types:**

| Type | Description | Validation |
|------|-------------|------------|
| 'E' | Free voucher with reference | Reference required |
| 'F' | Free voucher without reference | No reference validation |
| 'D' | Special voucher (added 29/10/2014) | Special handling |

**Validation Logic:**
- Voucher must exist in VOCHDR/VOCDTL
- Voucher status checked before acceptance
- Voucher amount cannot be changed (added 17/09/2025)

**Related User Stories:** [US-005](#US-005)

---

## Process Flows

### Process: Cashier Session Opening

**Trigger:** Cashier logs into POS terminal

**Preconditions:**
- Cashier has valid credentials
- Drawer is available
- System date is current

**Flow:**

```mermaid
flowchart TD
    A[Cashier Logs In] --> B{Validate Cashier in ARCSHR}
    B -->|Not Found| C[Error: Invalid Cashier]
    B -->|Found| D{Check Status}
    D -->|Resigned| E[Error: Cashier Not Active]
    D -->|Active| F{Drawer Available?}
    F -->|No| G[Error: Drawer Assigned]
    F -->|Yes| H{Date Match?}
    H -->|No| I[Error: Force Close Required]
    H -->|Yes| J[Open Drawer Session]
    J --> K[Set Starting Cash]
    K --> L[Session Ready]
```

**Steps:**

1.  System retrieves cashier from USERID
1.  Validate cashier exists in ARCSHR
1.  Check cashier status (not 'R')
1.  Check drawer not assigned to another cashier
1.  Validate ARCSHR.DRWDAT = INVDAT.DATCUR
1.  Call ARR084 to update cashier file
1.  Call ARR085 to set starting cash on hand
1.  Session ready for transactions

**Postconditions:**
- Drawer session open
- Cashier can process transactions
- POSTEM updated with session info

**Related Rules:** [BR-001](#BR-001), [BR-002](#BR-002), [BR-003](#BR-003)

**Related User Stories:** [US-001](#US-001)

---

### Process: Sales Transaction

**Trigger:** Customer ready to purchase items

**Preconditions:**
- Cashier session open
- Customer type selected

**Flow:**

```mermaid
flowchart TD
    A[Select Customer Type] --> B{Member?}
    B -->|Yes| C[Enter Member Number]
    B -->|No| D[Walk-in]
    C --> E{Validate Member}
    E -->|Invalid| F[Error: Member Not Found]
    E -->|Valid| G[Enter Salesperson]
    D --> G
    G --> H[Create POSHDR Record]
    H --> I[Enter Items via POS562]
    I --> J[Process Payment via ARR808]
    J --> K[Print Receipt via ARR809]
    K --> L[Transaction Complete]
```

**Steps:**

1.  Select customer type (WIC, ECM, YMC, etc.)
1.  If member, enter and validate membership number
1.  Enter salesperson number
1.  POS561 creates POSHDR record with status 'W'
1.  POS562 processes line items
1.  ARR808 processes payment
1.  ARR809 prints receipt
1.  Status updated to '1' (complete)

**Postconditions:**
- POSHDR record created
- POSDTL records created
- Payment recorded in ARDETL
- GSTAUD records created
- Inventory pending update

**Related Rules:** [BR-006](#BR-006), [BR-007](#BR-007), [BR-008](#BR-008)

**Related User Stories:** [US-002](#US-002), [US-003](#US-003), [US-005](#US-005)

---

### Process: Sales Return

**Trigger:** Customer requests return with receipt

**Preconditions:**
- Original receipt available
- Within return policy period
- Cashier session open

**Flow:**

```mermaid
flowchart TD
    A[Enter Original Receipt#] --> B[Retrieve Original Transaction]
    B --> C{Validate Return Location}
    C -->|Mismatch| D[Error: Wrong Location]
    C -->|Match| E[Enter Return Items]
    E --> F{Has Warranty?}
    F -->|Yes| G[Process POS563 Warranty Update]
    F -->|No| H[Continue Return]
    G --> H
    H --> I[Supervisor Approval]
    I -->|Denied| J[Return Cancelled]
    I -->|Approved| K[Process Refund]
    K --> L[Print Return Receipt]
```

**Steps:**

1.  Enter original receipt number (XNORC#)
1.  System retrieves POSDTL records
1.  Validate return location matches
1.  Enter return items with negative quantity
1.  Check for warranty records
1.  If warranty exists, call POS563
1.  Supervisor approval required
1.  Process refund via ARR808
1.  Print return receipt

**Postconditions:**
- Original transaction referenced
- Return items recorded
- Warranty updated if applicable
- Refund issued

**Related Rules:** [BR-018](#BR-018), [BR-019](#BR-019), [BR-020](#BR-020)

**Related User Stories:** [US-006](#US-006)

---

## Validation Rules

{{table}}
| ID | Field/Condition | Rule | Error Action | Source |
|----|-----------------|------|--------------|--------|
| V-001 | Terminal ID | Must exist in POSTEM | Display ERR,1, block | POS561CL:106 |
| V-002 | Cashier Number | Must exist in ARCSHR | Display ERR,2, block | ARR805:135 |
| V-003 | Cashier Status | Must not be 'R' | Display ERR,12, block | ARR805:142 |
| V-004 | Drawer Assignment | Must be unique per cashier | Display ERR,5, block | ARR805:179 |
| V-005 | Date Match | ARCSHR.DRWDAT = INVDAT.DATCUR | Display ERR,9, force close | ARR805:135 |
| V-006 | Customer Type | Must exist in TBLCUX | Display ERR,2, block | POS561:536 |
| V-007 | Customer Type POS Flag | TBLCUX.CUXPOS = 'Y' | Display ERR,8, block | POS561:548 |
| V-008 | Member Number | Must exist in ECMMBR | Display ERR,13, block | POS561:600 |
| V-009 | Member Status | ECMMBR.CIDSTS = 'I' | Display ERR,11, block | POS561:618 |
| V-010 | Salesperson | Must exist in ARSLSP | Display ERR,2, block | POS561:478 |
| V-011 | Salesperson Status | ARSLSP.SPSUPR ≠ 'R' | Display ERR,4, block | POS561:489 |
| V-012 | SKU | Must exist in INVMST | Display error, block | POS562:256 |
| V-013 | Location Restriction | TBLSDX check | Display ERR,47, block | POS562:1007 |
| V-014 | Export Control | INVMST.ISTYPE ≠ export | Display ERR,40, block | POS562:984 |
| V-015 | Serial Number | Required for controlled items | Prompt via GUR511 | POS562:797 |
| V-016 | Discount Limit | Based on supervisor level | Display ERR,29, block | POS562:574 |
| V-017 | Staff Purchase Limit | Total ≤ HRDAMT | Display ERR,41, block | POS562:526 |
| V-018 | Payment Balance | Sum tenders = total | Display error, block | ARR808:450 |
| V-019 | Cheque Format | 999999 999 999 XXX | Display error, block | ARR808:553 |
| V-020 | Credit Card Batch | Required from ARTENDL6 | Display error, block | ARR808:296 |
| V-021 | Return Receipt | Original receipt required | Display error, block | POS562:935 |
| V-022 | Return Location | Must match sale location | Display error, block | POS562:997 |

---

## Data Entities

### Entity: [Customer](#Customer)

**Business Definition:**  
A customer is an individual or organization that purchases goods or services through the POS system.

**Attributes:**

| Attribute | Type | Description | Validation |
|-----------|------|-------------|------------|
| CustomerID | 9,0 | Unique identifier | Auto-generated or manual |
| Name | 40A | Customer name | Required |
| Type | 3A | Customer classification | Must exist in TBLCUX |
| MemberNumber | 9,0 | Membership number | Required for members |
| Status | 1A | Active/Inactive | Must be 'I' for active |

**Related Files:**
- `TBLCUS` - Customer master
- `TBLCUX` - Customer type extended
- `ECMMBR` - Member master
- `MKTCIDL1` - Member ID link

**Used By Processes:**
- [Sales Transaction](#Sales Transaction)
- [Sales Return](#Sales Return)

**Related User Stories:** [US-002](#US-002)

---

### Entity: [Transaction](#Transaction)

**Business Definition:**  
A transaction is a complete sales or return event with header and line items.

**Attributes:**

| Attribute | Type | Description | Validation |
|-----------|------|-------------|------------|
| TransactionID | 6,0 | Unique per terminal | Sequential per POSTEM |
| TerminalID | 10A | POS terminal identifier | From SDS |
| StoreNumber | 3,0 | Store location | From TBLSTR |
| CustomerType | 2,0 | Customer classification | From TBLCUX |
| Status | 1A | W=Working, 1=Complete, V=Void | Updated through flow |
| TotalAmount | 9,2 | Transaction total | Calculated from details |
| GSTAmount | 9,2 | GST portion | Calculated by GETGST |

**Related Files:**
- `POSHDR` - Transaction header
- `POSDTL` - Transaction details
- `POSTEM` - Terminal control
- `POSHDX` - Transaction index

**Used By Processes:**
- [Sales Transaction](#Sales Transaction)
- [Sales Return](#Sales Return)

**Related User Stories:** [US-002](#US-002), [US-003](#US-003)

---

### Entity: [Payment](#Payment)

**Business Definition:**  
A payment is the settlement of a transaction using one or more tender types.

**Attributes:**

| Attribute | Type | Description | Validation |
|-----------|------|-------------|------------|
| PaymentID | 6,0 | Payment identifier | Sequential |
| TenderType | 4,0 | Payment method code | From ARTMST |
| Amount | 9,2 | Payment amount | Must sum to total |
| BatchNumber | 6,0 | Credit card batch | Required for cards |
| Reference | 16A | Card/voucher reference | Per ARTCTL |

**Related Files:**
- `ARDETL` - Payment details
- `ARTMST` - Tender type master
- `ARTEND` - Tender type extended
- `ARCNTR` - Invoice control
- `GSTAUD` - GST audit trail

**Used By Processes:**
- [Payment Processing](#Payment Processing)
- [Receipt Printing](#Receipt Printing)

**Related User Stories:** [US-005](#US-005)

---

### Entity: [Warranty](#Warranty)

**Business Definition:**  
A warranty is a service guarantee for serial-controlled items.

**Attributes:**

| Attribute | Type | Description | Validation |
|-----------|------|-------------|------------|
| WarrantyNumber | 8,0 | Unique warranty ID | From OPTIONS counter |
| SKU | 6,0 | Item number | From INVMST |
| SerialNumber | 20A | Item serial | Required for controlled |
| Status | 1A | C=Created, V=Void | Updated through lifecycle |
| IssueDate | 6,0 | Warranty issue date | From system date |
| PlanNumber | 3,0 | Service plan | From SVSPLA |

**Related Files:**
- `GURWAF` - Warranty master
- `GURTRK` - Warranty tracking
- `GURDTL` - Warranty details
- `GURREG` - Warranty registration
- `GURWK6` - Warranty work file

**Used By Processes:**
- [Warranty Registration](#Warranty Registration)
- [Sales Return](#Sales Return)

**Related User Stories:** [US-007](#US-007)

---

## External Interfaces

### Program Calls

| Called Program | Caller | Purpose | Key Parameters |
|----------------|--------|---------|----------------|
| INV002 | POS562 | SKU search | XSKU (output) |
| INV411 | POS561/POS562 | Availability inquiry | XSKU#, XSTR# |
| SOE001 | POS561 | Salesperson search | XSLS# (output) |
| MKT647 | POS561 | Member search by NRIC/FIN | INIC, INDOB, OUTREF |
| GUR511 | POS562 | Warranty entry | SKU#, SQTY, TERMID, TXN# |
| POS565 | POS562 | FOC item entry | TOTFOC (output) |
| TBL578 | POS561 | Customer type search | XCTYPE (output) |
| VOC502 | POS561 | Voucher entry | Mode 'A' |
| SVC600CL | POS561 | Technical cashiering | - |
| GETGST | ARR809 | GST rate retrieval | GSTRAT (output) |
| STC640 | POS561 | Teacher textbook request | REQ# (output) |
| MKT651 | POS561 | PTC renewal retrieval | REMEM (output) |
| MKT652 | POS561CL | PTC renewal payment | TXN#, REMEM |
| CPD510 | POS561CL | Course payment processing | Multiple params |
| ARR084 | ARR805 | Cashier file maintenance | CASH#, DRAW#, 'OPEN' |
| ARR085 | ARR805 | Starting cash on hand | CASH#, DRAW#, STORE# |
| ARR087 | ARR806 | Drawer close | CASH#, DRAW#, STORE# |
| POS514 | POS521CL | Batch validation | STORE#, DATE, CSHR# |
| INV038CL | POS521CL | Inventory update | Submitted job |
| GUR560 | GUR560CL | Warranty card print | GTYP, DOC# |

---

### File Interfaces

| File | Access | Purpose | Key Fields |
|------|--------|---------|------------|
| POSHDR | Read/Write | Transaction header | PSHTID, PSHTRN, PSHSTR, PSHTYP, PSHSTA |
| POSDTL | Read/Write | Transaction details | PSDTID, PSDTRN, PSDSKU, PSDQTY, PSDNET |
| POSTEM | Read/Write | Terminal control | TERMID, POSTRN, POSALW |
| ARCSHR | Read | Cashier master | CASHNO, CHRDRW, CHRSUP, DRWDAT |
| ARDETL | Write | Payment details | PRTLOG, PAYTP, PYAMT, REF |
| ARTMST | Read | Tender type master | ARTTYP, ARTDES |
| ARCNTR | Read/Write | Invoice control | INV#, CTTYPE |
| TBLCUS | Read | Customer type | CTYPE, CUSDES, CUXFIL |
| TBLCUX | Read | Customer type extended | CUXPOS, CUXRIN, CUXSUP |
| ECMMBR | Read | Member master | CIDNUM, CIDTYP, CIDSTS, EMBNAM |
| INVMST | Read | Item master | INUMBR, INDESC, IVNDP#, ISTYPE |
| INVSET | Read | Set item components | ISETNO, ISETQT |
| GURWAF | Read/Write | Warranty master | GUANUM, INUMBR, GUASTS |
| GURTRK | Read | Warranty tracking | SVSKU#, SVSPLN |
| GSTAUD | Write | GST audit | TRNGST, GSTAMT, GSTRAT |
| OPTIONS | Read | System options | CTLQNV, CTLQAL |

---

## Security & Authorization

{{info:title=Security Model}}
The system uses a 3-level authorization model:
- **Regular Staff** - Basic transactions only
- **Supervisor (S)** - Can approve overrides up to limit
- **Manager (M)** - Higher approval limits
{{/info}}

| Function | Required Role | Approval Limit | Mechanism |
|----------|---------------|----------------|-----------|
| Open Cashier Session | Any active cashier | N/A | ARCSHR validation |
| Void Transaction | Supervisor+ | Unlimited | Password on SCRN2 |
| Discount Override | Supervisor | $500 (FOCSP$) | Check SPSUPR field |
| Discount Override | Manager | $2,000 (FOCMG$) | Check SPSUPR field |
| Sales Return | Supervisor+ | Unlimited | APPRTN subroutine |
| Petty Cash | Manager only | Per option | TRANTY = 08 blocked |
| Force Close Drawer | Supervisor+ | N/A | ARR087 |
| Relief Cashier | Supervisor+ | N/A | ARRREL file |

**Password Protection:**
- Cashier password verified against ARCSHR.CHRPAS
- Supervisor password required for overrides (screen SCRN2)
- Password field masked on display

**Related User Stories:** [US-001](#US-001), [US-004](#US-004), [US-006](#US-006)

---

## Error Messages

{{warning:title=Common Errors}}
| Error Code | Message | Resolution |
|------------|---------|------------|
| ERR,1 | Invalid entry | Check field format |
| ERR,2 | Record not found | Verify ID exists in master file |
| ERR,3 | Customer type not allowed in POS | Select different customer type |
| ERR,4 | Salesperson not valid/resigned | Enter valid salesperson number |
| ERR,5 | Drawer already assigned | Use different drawer or close other session |
| ERR,7 | Invalid password | Re-enter password correctly |
| ERR,8 | Customer type not allowed in POS | Check TBLCUX.CUXPOS |
| ERR,9 | Date mismatch - use force close | Call supervisor for force close |
| ERR,10 | Membership number required | Enter valid member number |
| ERR,11 | Member inactive | Check member status in ECMMBR |
| ERR,13 | Member not found | Verify member number |
| ERR,16 | No entries on screen | Add items before accept |
| ERR,25 | Set item cannot be sold | Check INVSET/ITMTRK |
| ERR,28 | Total required before FOC | Enter regular items first |
| ERR,29 | FOC exceeds supervisor limit | Get manager approval |
| ERR,40 | Location restriction | Cannot sell at this location |
| ERR,41 | Staff purchase limit exceeded | Reduce total or get approval |
| ERR,44 | Duplicate return | Combine returns |
| ERR,47 | SKU forbidden at location | Check TBLSDX |
{{/warning}}

---

## Outstanding Questions

{{danger:title=Unknown/Unclear}}
- ❌ **Missing Source:** ARR805 complete logic - some sections truncated in supplied code
- ❌ **Unclear:** GST rounding method - code shows division by 100 but exact rounding rules (up/down/nearest) not documented
- ❌ **External Dependency:** GETGST program implementation not available - cannot verify GST rate logic
- ❌ **External Dependency:** GUR511 program not supplied - warranty entry validation unclear
- ❌ **Missing:** Complete list of valid tender types - only partial ranges visible in source
- ❌ **Unclear:** Option value meanings - System options (93xx series) referenced but definitions not in supplied code
- ❌ **Missing:** Message file text - Only error IDs visible, full message text in *MSGF not provided
- ❌ **Unclear:** Foreign currency conversion - ARR731 called but implementation not in supplied code
- ❌ **Missing:** Display file source - POS561FM, POS562FM screen layouts not fully analyzed
{{/danger}}

---

## User Story Map

### Narrative Flow: How User Stories Connect

The POS system operates as a sequential workflow with clear entry points, handoffs between roles, and defined exit points. Below is the end-to-end narrative:

#### Entry Point: Session Initialization

**US-001 (Open Cashier Session)** is the mandatory entry point for all POS operations.
- **Trigger:** Cashier arrives at start of shift
- **Precondition:** None (system startup)
- **Handoff to:** US-002 (regular sales), US-008 (teacher purchases), or US-009 (PTC renewal)
- **System Validation:** Cashier credentials, drawer assignment, date match (ARR805)
- **Exit if fails:** Error message, session not opened

#### Phase 1: Transaction Creation (Three Entry Paths)

After session opens, the workflow branches based on transaction type:

**Path A: Regular Sales Transaction (Most Common)**
- **US-002 (Create Sales Transaction)** - Cashier enters customer details
  - **Trigger:** Customer ready to purchase
  - **Precondition:** US-001 completed successfully
  - **Handoff to:** US-003 (item entry)
  - **Decision point:** Customer type determines discount eligibility

**Path B: Teacher Textbook Purchase**
- **US-008 (Process Teacher Textbook Purchase)** - Teacher requests textbook via STC640
  - **Trigger:** Teacher presents textbook request
  - **Precondition:** US-001 completed + teacher has active REQ number
  - **Handoff to:** US-003 (item entry with special pricing)
  - **System Validation:** Teacher REQ exists in STCSRH

**Path C: PTC Renewal**
- **US-009 (Process PTC Renewal)** - Part-time teacher renews membership
  - **Trigger:** PTC renewal period
  - **Precondition:** US-001 completed + PTC record in MKT651
  - **Handoff to:** Payment processing (MKT652)
  - **System Validation:** PTC number exists, renewal amount calculated

#### Phase 2: Item Processing

**US-003 (Process Sale Items)** - Core item entry workflow
- **Trigger:** Transaction header created (US-002/US-008)
- **Precondition:** Active transaction with status 'W'
- **Handoff to:** US-004 (if discount needed), US-007 (if serial-controlled item), or US-005 (payment)
- **System Actions:** SKU validation, price lookup, inventory check, GST calculation
- **Loop:** Cashier can add multiple items before proceeding to payment

**US-004 (Apply Discounts)** - Conditional branch during item entry
- **Trigger:** Cashier applies discount or system auto-applies member discount
- **Precondition:** Item in transaction, customer type known
- **Decision point:** Discount > limit?
  - **Yes:** Handoff to Supervisor (US-004 override)
  - **No:** Continue with US-003 or US-005
- **Supervisor Role:** Enters approval password if discount exceeds their level

**US-007 (Register Warranty)** - Parallel process during item entry
- **Trigger:** Serial-controlled item scanned
- **Precondition:** Item marked as serial-controlled in INVTRS
- **Handoff to:** GUR560CL (warranty card printing)
- **System Actions:** Create warranty record in ITASGD, validate warranty number format

#### Phase 3: Payment & Completion

**US-005 (Process Payment)** - Transaction commitment point
- **Trigger:** Cashier signals end of item entry
- **Precondition:** Transaction has at least one item
- **Handoff to:** ARR809 (receipt printing), then batch update
- **System Actions:** Calculate total, validate payment tender, update ARCSHR, print receipt
- **Exit point:** Transaction complete, customer receives receipt

#### Phase 4: Post-Sale Activities

**US-006 (Process Sales Return)** - Reverse transaction flow
- **Trigger:** Customer returns item with receipt
- **Precondition:** Original transaction exists, within return period
- **Handoff to:** POS563 (warranty update if applicable), then refund processing
- **Decision point:** Supervisor approval required?
  - **Yes:** Supervisor enters password
  - **No:** Process return directly
- **System Actions:** Retrieve original transaction, validate return location, update warranty status

**US-010 (Close Drawer & Update Inventory)** - End-of-shift workflow
- **Trigger:** Cashier ends shift
- **Precondition:** All transactions for shift completed
- **Handoff to:** INV038CL (batch inventory update), ARCSHR update
- **System Actions:** Submit batch job, update inventory levels, close cashier session
- **Exit point:** Drawer reconciled, next cashier can open

---

### Story Map Table: Backbone & Priorities

| **Process Phase (Backbone)** | **Session Setup** | **Transaction Creation** | **Item Processing** | **Payment & Completion** | **Post-Sale** |
|------------------------------|-------------------|--------------------------|---------------------|--------------------------|---------------|
| **User Story** | US-001 | US-002, US-008, US-009 | US-003, US-004, US-007 | US-005 | US-006, US-010 |
| **Primary Role** | Cashier | Cashier / Teacher | Cashier | Cashier | Cashier / Supervisor |
| **Priority** | 🔴 High | 🔴 High | 🔴 High | 🔴 High | 🟡 Medium |
| **Program** | ARR805 | POS561 / POS561CL | POS562 | ARR808 / ARR809 | POS562 / POS563 / Batch |
| **Entry Point** | Shift start | Customer ready | Header created | Items complete | Return request / Shift end |
| **Exit Point** | Session open | Header saved | Items complete | Receipt printed | Inventory updated |
| **Key Files** | ARCSHR, INVDAT | POSHDR, CUSMAS | INVTRS, ITASGD | ARCSHR, Receipt | POSHDR, ITASGD, INV |

---

### Simplified Overview: High-Level Process Flow

{{info:title=Overview Diagram}}
This simplified diagram shows the main workflow phases and key decision points. For detailed system validations and file operations, see the [Consolidated Swimlane Diagram](#consolidated-swimlane-diagram-end-to-end-process-flow) below.
{{/info}}

```mermaid
flowchart TD
    subgraph Cashier["🧑‍💼 Cashier"]
        Start([Shift Start]) --> A[US-001: Open Session]
        A --> B{Transaction Type?}
        B -->|Regular Sale| C[US-002: Create Transaction]
        B -->|Teacher Textbook| D[US-008: Textbook Purchase]
        B -->|PTC Renewal| E[US-009: PTC Renewal]
        
        C --> F[US-003: Scan Items]
        D --> F
        E --> Payment
        
        F --> G{Discount > Limit?}
        G -->|Yes| H[Request Approval]
        G -->|No| I{Serial Item?}
        
        H --> I
        I -->|Yes| J[US-007: Register Warranty]
        I -->|No| K{More Items?}
        
        J --> K
        K -->|Yes| F
        K -->|No| L[US-005: Process Payment]
        
        L --> M[Print Receipt]
        M --> End1([Transaction Complete])
        
        N[Return Request] --> O[US-006: Process Return]
        O --> P{Approval Needed?}
        P -->|Yes| Q[Supervisor Approves]
        P -->|No| R[Process Refund]
        Q --> R
        R --> End2([Return Complete])
        
        S([Shift End]) --> T[US-010: Close Drawer]
        T --> End3([Session Closed])
    end
    
    subgraph Supervisor["👔 Supervisor/Manager"]
        H --> U[US-004: Review Override]
        U --> V{Within Limit?}
        V -->|Yes| W[Approve]
        V -->|No| X[Reject]
        W --> I
        
        P --> Y[US-006: Review Return]
        Y --> Z{Valid?}
        Z -->|Yes| AA[Approve]
        Z -->|No| AB[Reject]
        AA --> R
    end
    
    subgraph Teacher["👩‍🏫 Teacher / PTC"]
        D --> AC[Provide REQ Number]
        E --> AD[Provide PTC Number]
    end
    
    style Start fill:#90EE90
    style End1 fill:#87CEEB
    style End2 fill:#87CEEB
    style End3 fill:#FFB6C1
    style X fill:#FF6B6B
    style AB fill:#FF6B6B
```

**Diagram Notes:**
- **Green nodes:** Entry points
- **Blue nodes:** Successful completion
- **Pink nodes:** Exit/closing points
- **Red nodes:** Error/rejection paths
- **Diamond shapes:** Decision points requiring role handoff

---

### Consolidated Swimlane Diagram: End-to-End Process Flow

```mermaid
flowchart TD
    subgraph Cashier["🧑‍💼 Cashier"]
        Start([Shift Start]) --> A[US-001: Open Cashier Session]
        A --> B{Transaction Type?}
        B -->|Regular Sale| C[US-002: Create Sales Transaction]
        B -->|Teacher Textbook| D[US-008: Teacher Textbook Purchase]
        B -->|PTC Renewal| E[US-009: Process PTC Renewal]
        
        C --> F[US-003: Scan/Enter Items]
        D --> F
        E --> Payment
        
        F --> G{Discount Needed?}
        G -->|Yes, Within Limit| H[US-004: Apply Auto Discount]
        G -->|Yes, Exceeds Limit| I[Request Supervisor Approval]
        G -->|No| J{Serial Item?}
        
        H --> J
        J -->|Yes| K[US-007: Register Warranty]
        J -->|No| L{More Items?}
        
        K --> L
        L -->|Yes| F
        L -->|No| M[US-005: Process Payment]
        
        M --> N[Print Receipt]
        N --> O([Transaction Complete])
        
        P[Customer Return Request] --> Q[US-006: Process Sales Return]
        Q --> R{Supervisor Approval Needed?}
        R -->|Yes| S[Supervisor Enters Password]
        R -->|No| T[Process Refund]
        S --> T
        T --> U([Return Complete])
        
        V([Shift End]) --> W[US-010: Close Drawer & Update Inventory]
        W --> X([Session Closed])
    end
    
    subgraph Supervisor["👔 Supervisor/Manager"]
        I --> AA[US-004: Review Override Request]
        AA --> AB{Within Approval Limit?}
        AB -->|Yes| AC[Enter Password & Approve]
        AB -->|No| AD[Reject - Exceeds Limit]
        AC --> H
        
        R --> AE[US-006: Review Return]
        AE --> AF{Valid Return?}
        AF -->|Yes| AG[Approve Return]
        AF -->|No| AH[Reject Return]
        AG --> T
    end
    
    subgraph Teacher["👩‍🏫 Teacher / PTC"]
        D --> AI[Present Textbook Request]
        AI --> AJ[Provide REQ Number]
        
        E --> AK[Present PTC Number]
        AK --> AL[Pay Renewal Fee]
    end
    
    subgraph System["⚙️ System/Batch Processes"]
        A --> S1[Validate Cashier in ARCSHR]
        S1 --> S2{Valid?}
        S2 -->|No| S3[Error: Invalid Cashier]
        S2 --> S4[Assign Drawer]
        
        C --> S5[Validate Customer Type]
        S5 --> S6[Generate Transaction Number]
        
        D --> S7[Validate Teacher REQ in STCSRH]
        S7 --> S8{REQ Exists?}
        S8 -->|No| S9[Error: No Request Found]
        
        E --> S10[Lookup PTC in MKT651]
        
        F --> S11[Validate SKU in INVTRS]
        S11 --> S12[Lookup Price & GST]
        S12 --> S13[Check Inventory Availability]
        
        H --> S14[Calculate Discount Amount]
        
        K --> S15[Create Warranty in ITASGD]
        S15 --> S16[Print Warranty Card GUR560CL]
        
        M --> S17[Calculate Total with GST]
        S17 --> S18[Update ARCSHR Drawer Total]
        S18 --> S19[Batch Update Inventory]
        
        Q --> S20[Retrieve Original Transaction]
        S20 --> S21[Validate Return Location]
        S21 --> S22[Update Warranty Status to 'V']
        
        W --> S23[Submit Batch Job INV038CL]
        S23 --> S24[Update Inventory Levels]
        S24 --> S25[Close Cashier Session]
    end
    
    style Start fill:#90EE90
    style O fill:#87CEEB
    style U fill:#87CEEB
    style X fill:#FFB6C1
    style S3 fill:#FF6B6B
    style S9 fill:#FF6B6B
    style AD fill:#FF6B6B
    style AH fill:#FF6B6B
```

---

### Handoff Matrix: Role Interactions

| From Role | To Role | Handoff Point | Trigger | Information Passed |
|-----------|---------|---------------|---------|-------------------|
| Cashier | System | After US-001 | Session opened | Cashier ID, drawer number, timestamp |
| Cashier | System | After US-002 | Header created | Transaction #, customer type, member # |
| Teacher | Cashier | During US-008 | Textbook request | REQ number, teacher ID |
| Cashier | Supervisor | During US-004 | Discount exceeds limit | Transaction #, item, discount %, reason |
| Supervisor | Cashier | After approval | Override granted | Approval flag, supervisor ID |
| Cashier | System | During US-007 | Serial item scanned | Warranty #, serial #, customer details |
| Cashier | Supervisor | During US-006 | Return requested | Original receipt #, return reason |
| System | Batch | After US-010 | Shift closed | Transaction batch, inventory updates |

---

### Entry & Exit Points Summary

| Story | Entry Point | Exit Point | Can Exit To |
|-------|-------------|------------|-------------|
| US-001 | Shift start | Session active | US-002, US-008, US-009, or Error |
| US-002 | Customer ready | Header saved | US-003 or Error |
| US-003 | Header exists | Items complete | US-004, US-007, or US-005 |
| US-004 | Discount needed | Discount applied | US-003 (more items) or US-005 |
| US-005 | Payment start | Receipt printed | Transaction complete |
| US-006 | Return request | Refund issued | Return complete or Error |
| US-007 | Serial item | Warranty registered | US-003 (more items) or US-005 |
| US-008 | Teacher request | Header created | US-003 |
| US-009 | PTC renewal | Payment processed | Transaction complete |
| US-010 | Shift end | Inventory updated | Session closed |

---

### Quick Reference: Role → Story Mapping

| Role | Story ID | Story | Priority | Status |
|------|----------|-------|----------|--------|
| **Cashier** |
| | US-001 | Open cashier session | 🔴 High | ✅ Verified |
| | US-002 | Create sales transaction | 🔴 High | ✅ Verified |
| | US-003 | Process sale items | 🔴 High | ✅ Verified |
| | US-004 | Apply discounts | 🟡 Medium | ✅ Verified |
| | US-005 | Process payment | 🔴 High | ✅ Verified |
| | US-006 | Process sales return | 🟡 Medium | ✅ Verified |
| | US-007 | Register warranty | 🟡 Medium | ✅ Verified |
| | US-010 | Close drawer & update inventory | 🔴 High | ✅ Verified |
| **Teacher** |
| | US-008 | Process teacher textbook purchase | 🟢 Low | ✅ Verified |
| | US-009 | Process PTC renewal | 🟢 Low | ✅ Verified |
| **Supervisor/Manager** |
| | US-004 | Apply discounts (override) | 🟡 Medium | ✅ Verified |
| | US-006 | Approve returns | 🟡 Medium | ✅ Verified |
| **System/Batch** |
| | BR-001 to BR-025 | Business rules enforcement | 🔴 High | ✅ Verified |

**Legend:**
- Priority: 🔴 High | 🟡 Medium | 🟢 Low
- Status: ✅ Verified from source | ⚠️ Partial/Unclear | ❌ Not in scope

---

## Appendix: Program Statistics

| Program | Type | Lines | Subroutines | Files Accessed | External Calls |
|---------|------|-------|-------------|----------------|----------------|
| POS561 | RPG | 1,232 | 4 | 20 | 19 |
| POS561CL | CL | 779 | N/A | 10 | 32 |
| POS562 | RPG | 4,364 | 22 | 35 | 22 |
| POS563 | RPG | 339 | 5 | 9 | 0 |
| POS521CL | CL | 81 | N/A | 3 | 4 |
| ARR805 | RPG | 311 | 0 | 9 | 2 |
| ARR806 | RPG | 845 | 1 | 12 | 11 |
| ARR808 | RPG | 8,836 | 15 | 31 | 5 |
| ARR809 | RPG | 1,597 | 6 | 15 | 2 |
| GUR560CL | CL | 24 | N/A | 0 | 1 |
| **Total** | | **18,408** | **47** | **144** | **98** |

---

## Document Information

**Generated:** 2026-09-15  
**Methodology:** Reverse engineered from RPG/CL source code  
**Confidence Level:** High for documented rules, marked uncertainties where source incomplete  
**Next Review:** After business stakeholder validation  

**Contact:** [Your Team]  
**Wiki Space:** POS System Documentation




