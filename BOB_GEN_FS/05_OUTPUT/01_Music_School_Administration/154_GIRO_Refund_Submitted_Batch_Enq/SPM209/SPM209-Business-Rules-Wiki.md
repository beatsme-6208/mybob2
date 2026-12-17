# SPM209 Business Rules Wiki
## GIRO Refund Submitted Batch Enquiry

**Program:** SPM209 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S154  
**Source:** BIBASSRC/MMSRC  
**Created:** 05/01/2021 by TAYLH  

---

## 1. Module Overview

The GIRO Refund Submitted Batch Enquiry (SPM209) provides a read-only interactive subfile view of GIRO refund batches that have been submitted for processing. The screen is built on the SFLLOC (location-based) subfile pattern. An amendment on 18/04/2022 by TAYLH modified the load order to show the latest batches first.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None (no SGM580) |
| Access Control | IBM i menu authority |

This is an enquiry-only program with no data modification capability. Access is controlled by the calling menu's object authority.

---

## 3. Source Facts

| Item | Value |
|---|---|
| Created | 05/01/2021 by TAYLH |
| Amended | 18/04/2022 by TAYLH -- load latest batch first |
| Files | SPM209FM (WORKSTN), MENUCTL, MENUPRF, SPMGRH |
| Error messages | 15 defined |
| Subfile type | SFLLOC (location-based subfile) |

---

## 4. Business Rules

### BR-001: Enquiry Only
SPM209 provides read-only access. No GIRO refund batch records can be created, modified, or deleted through this program.

### BR-002: Submitted Batches Only
Only GIRO refund batches that have been formally submitted (batch status indicates submitted/processed) are displayed. Draft or incomplete batches are excluded.

### BR-003: Latest First Display Order
Following the 18/04/2022 amendment, submitted batches are loaded in reverse chronological order (most recent batch first). This allows users to quickly locate recent submissions without scrolling.

### BR-004: SFLLOC Subfile Navigation
The SFLLOC subfile pattern provides location-based scrolling. The user can position to a specific batch number or date range using the SFLLOC field.

### BR-005: 15 Error Messages
The program defines 15 error message conditions. These cover scenarios such as: no records found, invalid position entry, end of file, and start of file.

### BR-006: Screen Header from MENUCTL
The screen header (school name, date, program title) is loaded from MENUCTL via a chain on key=1.

### BR-007: User Profile from MENUPRF
The user's profile details are retrieved from MENUPRF on program entry to personalise the display (e.g., school filter if user is restricted to one school).

### BR-008: SPMGRH is the Source File
The GIRO Refund Batch Header file (SPMGRH) is the primary data source. Each row in the subfile represents one submitted GIRO refund batch.

---

## 5. Data Files

| File | Role |
|---|---|
| SPM209FM | WORKSTN display file (subfile + control) |
| MENUCTL | Screen Header Control |
| MENUPRF | Menu User Profile |
| SPMGRH | GIRO Refund Batch Header |

---

## 6. Key Subfile Fields (inferred)

| Field | Description |
|---|---|
| Batch Number | Unique identifier for the GIRO refund batch |
| Submission Date | Date the batch was submitted |
| Batch Status | Current processing status |
| Total Amount | Sum of all refund amounts in the batch |
| Record Count | Number of refund records in the batch |

---

## 7. Error Conditions

| Condition | Message # | Handling |
|---|---|---|
| No submitted batches found | 1 | Display message; allow exit |
| End of file reached | 2 | Roll stops; bottom of list |
| Start of file reached | 3 | Roll stops; top of list |
| Invalid SFLLOC entry | 4-6 | Reposition error; cursor to SFLLOC field |
| (Additional messages 7-15) | 7-15 | Various navigation/display conditions |

---

## 8. Integration Points

| Program / File | Purpose | Availability |
|---|---|---|
| MENUCTL | Screen header | Available (BIBASSRC/CTLSRC) |
| MENUPRF | User profile | Available (BIBASSRC/CTLSRC) |
| SPMGRH | GIRO Refund Batch Header | Available (BIBASSRC/MMSRC) |

---

## 9. Modification History

| Date | Author | Change |
|---|---|---|
| 05/01/2021 | TAYLH | Initial creation |
| 18/04/2022 | TAYLH | Load latest batch first (reverse chronological order) |

---

## 10. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S155 | GIRO Refund Enquiry By Student | Student-level view of GIRO refunds |
| S167 | Select GIRO Refund Request For Processing | Selects batches for actual processing |
| S169 | Trial Run GIRO Refund Listing | Trial run before actual batch processing |
| S175 | GIRO Refund Submitted Batch Enquiry (dup) | Duplicate menu entry for this module |

---

## 11. Source Download Status

None. All source files already staged locally.
