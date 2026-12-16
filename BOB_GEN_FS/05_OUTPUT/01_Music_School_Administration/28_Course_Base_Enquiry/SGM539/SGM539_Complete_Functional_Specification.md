# SGM539 - Course Base Enquiry
## Complete Functional Specification

**Module:** SGM539  
**Menu Description:** Course Base Enquiry  
**Primary Controller:** SGM539CL  
**Area:** Music School Administration  
**Document Version:** 1.0  
**Generated:** December 2026 (Session 27)  
**Source:** Live IBM i - BIBASSRC/SCSRC  

---

## 1. Executive Summary

Course Base Enquiry (SGM539) is a read-only search/selection subfile program for the Course Base Classification Master file (SGMBSE). It allows users to search for and select course base classification entries by number, subsystem, category, and subcategory. This program is used as a search popup by other programs; it is also accessible as a standalone menu entry for enquiry purposes.

**Screen structure:**
- **SCRN1** (DDS record format: SCRN1) - subfile control header with search/filter fields.
- **SCRN2** (DDS record format: SCRN2) - subfile rows showing course base classification results.
- **SCRN3** (DDS record format: SCRN3) - bottom/footer row (written before SCRN1).

---

## 2. System Context

| Item | Value |
|---|---|
| Program ID | SGM539 |
| Controller CLP | SGM539CL |
| Menu entry | Course Base Enquiry |
| Original author | Yuey Low (July 1986) |
| AS/400 adaptation | TEECH (FR INV005, May 2000) |
| Source file | BIBASSRC/SCSRC |
| Lines of source | ~230 |

---

## 3. Source Files Inventory

| File | Type | Lines | Description |
|---|---|---|---|
| SGM539CL | CLP | 15 | Controller - no auth, calls SGM539 with 5 output parameters |
| SGM539 | RPG OPM | ~230 | Course Base Classification search subfile |
| SGM539FM | DDS DSPF | ~180 | SCRN1 (control) + SCRN2 (subfile) + SCRN3 (footer) |

---

## 4. Program Architecture

SGM539CL passes 5 parameters to SGM539:
- &XGBNUM (3,0) - output: selected classification number
- &XGBSBS (3,0) - output: selected subsystem
- &XGBCAT (3,0) - output: selected category
- &XGBSCT (3,0) - output: selected subcategory
- &XGBDSC (8A) - output: description code

No authentication is performed. The program is stateless and read-only.

---

## 5. Screen Flow

```
SGM539CL (no auth)
  |
  +-- SGM539 (Main Program)
       |
       +-- SCRN3 (footer) + SCRN1 (control header)
       |
       +-- Display subfile of SGMBSE records
       |
       +-- User actions:
             +-- Cmd01: Return (no selection)
             +-- KE: Toggle subsystem/category/subcategory filter
             +-- Indicator 02: Search field changed (reload subfile)
             +-- Indicator 03: Roll up (load next page)
             +-- Select 'X': Return selected record to caller
```

---

## 6. Screen Descriptions

### SCRN1 - Search Control Header
Displays search/filter fields: Base Number (BSENUM), Subsystem filter (indicators 22/23/24). The filter toggle (KE) cycles through filter states: none, subsystem only, subsystem+category, subsystem+category+subcategory.

### SCRN2 - Subfile Rows
Each row shows the course base classification at its level in the hierarchy, with an 'X' selection column. Highlighting indicates level (base, subsystem, category, subcategory) via indicators 31/32/33/34.

---

## 7. Business Rules

### BR-001: Read-only - no data modification
SGM539 is a pure enquiry program. It never writes, updates, or deletes any database record.

### BR-002: Hierarchical display with toggle filter
The KE key cycles through four display modes: show all levels, show subsystem level only, show subsystem+category, show all four levels. This filters which SGMBSE records are loaded into the subfile.

### BR-003: Selection returns four numeric keys
When the user selects a row ('X'), the four hierarchical keys (SGBNUM, SGBSBS, SGBCAT, SGBSCT) are returned to the calling program via the *ENTRY PLIST OUT parameters, and the program terminates.

### BR-004: Default position to entered base number
If the caller passes a non-zero base number in &XGBNUM, the subfile is positioned at that number on initial load.

### BR-005: Screen size is 12 rows
SCRNSZ=12; each page loads up to 12 subfile records. Roll up advances to the next 12 records.

---

## 8. Database Files

| File | Type | Key | Access | Description |
|---|---|---|---|---|
| SGM539FM | DSPF | -- | CF | Display file (SCRN1/SCRN2/SCRN3 subfile) |
| MENUCTL | PF | 1 | OPEN/CHAIN/CLOSE | Screen header |
| SGMBSE | PF | SGBNUM+SGBSBS+SGBCAT+SGBSCT | READ | Course Base Classification Master |

---

## 9. External Dependencies

| Program | Library | Status | Purpose |
|---|---|---|---|
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) | System date |

No other external program calls found in source.

---

## 10. Diagram Index

| Figure | Filename | Description |
|---|---|---|
| Fig 1 | diagrams/fig1_process_flow.jpg | Search subfile flow |
| Fig 2 | diagrams/fig2_component_graph.jpg | Component graph |
| Fig 3 | diagrams/fig3_call_hierarchy.jpg | Call hierarchy |
| Fig 4 | diagrams/fig4_erd.jpg | ERD |

---

## 11. Process Flow Diagram

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 12. Component Graph Diagram

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 13. Call Hierarchy Diagram

![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

---

## 14. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)
