# SPM173 Business Rules Wiki
## Download School Cash Refund Detail

**Program:** SPM173CL / SPM173  
**Domain:** Refund and Payment Management  
**Module S No:** S166  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The Download School Cash Refund Detail function (SPM173) exports school cash refund detail records to a downloadable file or IFS stream. This provides a data extract of cash refund transactions for use in spreadsheet analysis, reconciliation, or external reporting.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | SGM580 |
| User Group | SCH (School) |
| Minimum Access Level | 1 (standard) |

---

## 3. Business Rules

### BR-001: School-Level Extract
The download is scoped to a specific school. The school code parameter restricts the extracted records to that school's cash refund transactions.

### BR-002: SGM580 Authentication
Access requires school-level authentication (SCH, level 1).

### BR-003: Output Format
The downloaded file is typically a flat file (CSV or similar delimited format) written to the IFS or a spool file, suitable for import into spreadsheet or accounting software.

### BR-004: Date Range Filter
The CL parameters likely include a date range (start/end date) to limit the extract to a specific period.

### BR-005: SPMCSH as Source
The extract reads from SPMCSH (Cash Refund Record), which stores all cash refund transactions. Only records matching the school and date range parameters are included.

### BR-006: Non-Interactive (Batch)
SPM173 produces output in batch mode (no interactive screen beyond parameter entry). The extract runs and completes without further user interaction.

---

## 4. Data Files

| File | Role |
|---|---|
| SPMCSH | Cash Refund Record |
| MENUCTL | Screen Header Control |

---

## 5. Process Flow

```
1. SGM580 authenticates user
2. CL calls SPM173 with school and date range parameters
3. SPM173 reads SPMCSH filtered by school and date
4. Output written to IFS or spool file
5. Return to menu
```

---

## 6. Integration Points

| Program / File | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available (BIBASSRC/SCSRC) |
| SPMCSH | Cash Refund Record | Available (BIBASSRC/MMSRC) |
| MENUCTL | Screen header | Available (BIBASSRC/CTLSRC) |

---

## 7. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S164 | Cash Refund Enquiry | Interactive view of same data |
| S165 | Cash Refund List With Selected Reason | Filtered report (non-download) |

---

## 8. Source Download Status

None. All source files already staged locally.
