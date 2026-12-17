# Update Customer Profile Name Only
## Complete Functional Specification

**Module:** Update Customer Profile Name Only
**Primary Program:** ECM714CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026
**Status:** Draft

---

## Table of Contents

1. Executive Summary
2. Scope
3. Business Context
4. User Roles and Permissions
5. System Architecture
6. Program Inventory
7. Screen Descriptions
8. Business Rules
9. User Stories
10. Process Flow
11. Component Architecture
12. Data Model
13. Validation Rules
14. Error Messages
15. External Dependencies
16. Security
17. Performance Considerations
18. Modification History
19. Known Gaps and Risks
20. Appendix A - Dependency Table

---

## Section 1: Executive Summary

Update Customer Profile Name Only (ECM714CL) allows school staff to update the name fields of a customer profile across all linked system records. When e-commerce (e-shop) is active (MENU55 option 0185), changes are staged in work files and synchronised to the e-shop via MQ messaging (ECM684, MQM810, MQM811). The module has no SGM580 authentication. It was created 11/06/2019 and amended 20/12/2021 for new eshop integration.

---

## Section 2: Scope

**In scope:**
- Interactive name update for customer profile
- Propagation to ARCUST, CUSINF, ECMMBR, MKTCID, MKTCIR, SSTMST, SSTMSX, STCMST, SXMCAN
- E-shop synchronisation via MQ when active
- Audit log to ECMMLG

**Out of scope:**
- Updating other profile fields (address, contact, etc.)
- Employee record update (removed 21/04/2026)
- Members with citizenship code '5' (excluded from e-shop sync)

---

## Section 3: Business Context

Name corrections or legal name changes must propagate consistently across all customer-linked records. The e-shop integration ensures that the online customer account also reflects the updated name. The module restricts changes to name fields only, reducing the risk of unintended profile modifications.

---

## Section 4: User Roles and Permissions

| Role | Access |
|---|---|
| School Administrator | Terminal sign-on; no SGM580 restriction |

---

## Section 5: System Architecture

ECM714CL is a CL controller that manages e-commerce work files and calls the main RPG (ECM714), then conditionally calls MQ messaging programs. All interactive name change logic is in ECM714.

---

## Section 6: Program Inventory

| Program | Type | Description |
|---|---|---|
| ECM714CL | CL | Controller: e-com check; work files; call chain |
| ECM714 | RPG OPM | Interactive name change with subfile and audit |
| ECM684 | RPG OPM | MQ message preparation |
| MQM810 | RPG/CL | MQ send to e-shop |
| MQM811 | RPG/CL | MQ send to e-shop |

---

## Section 7: Screen Descriptions

The display file ECM714FM contains SCRN5 (subfile). Full screen field descriptions require additional analysis of the display file and RPG source.

(green-screen title: 'UPDATE CUSTOMER PROFILE NAME ONLY')

---

## Section 8: Business Rules

| Rule | Description | Reference |
|---|---|---|
| BR-001 | No SGM580 authentication | ECM714CL-Business-Rules-Wiki.md |
| BR-002 | E-commerce checked via MENU55 option 0185 | ECM714CL-Business-Rules-Wiki.md |
| BR-003 | Work files WRKMCM/WRKMCD created when e-com active | ECM714CL-Business-Rules-Wiki.md |
| BR-004 | ECM714 called with ECMYN and returns WCMYN | ECM714CL-Business-Rules-Wiki.md |
| BR-005 | MQ messaging triggered when WCMYN='Y' | ECM714CL-Business-Rules-Wiki.md |
| BR-006 | Work files cleared after processing | ECM714CL-Business-Rules-Wiki.md |
| BR-007 | ECMMGT record blocks maintenance (added 20/12/2021) | ECM714CL-Business-Rules-Wiki.md |
| BR-008 | ECMMBR and MKTCID staged in work files if EMBCTZ != '5' | ECM714CL-Business-Rules-Wiki.md |
| BR-009 | YCJ marketing flag from ECMMBX written to WRKMCM (added 25/07/2025) | ECM714CL-Business-Rules-Wiki.md |
| BR-010 | SYSEMP/SYSEMX update removed (21/04/2026) | ECM714CL-Business-Rules-Wiki.md |
| BR-011 | Changes logged in ECMMLG | ECM714CL-Business-Rules-Wiki.md |
| BR-012 | 9 files updated on name change | ECM714CL-Business-Rules-Wiki.md |

---

## Section 9: User Stories

| Story | Title | Reference |
|---|---|---|
| US-001 | Update Customer Name in Profile | ECM714CL-User-Stories.md |
| US-002 | Synchronise Name Change to E-Shop | ECM714CL-User-Stories.md |

---

## Section 10: Process Flow

```mermaid
flowchart TD
    A[ECM714CL called] --> B[MENU55 option 0185]
    B --> C{ECMYN=Y}
    C -- Yes --> D[MBRGET - ADDMBR WRKMCM WRKMCD]
    C -- No --> E[Call ECM714 ECMYN WCMYN]
    D --> E
    E --> F{WCMYN=Y}
    F -- Yes --> G[ECM684 prepare MQ]
    G --> H[MQM810 MQM811 send]
    H --> I{ECMYN=Y}
    F -- No --> I
    I -- Yes --> J[ZAPMBR WRKMCM WRKMCD]
    I -- No --> K[End]
    J --> K
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 11: Component Architecture

```mermaid
flowchart LR
    ECM714CL --> MENU55
    ECM714CL --> MBRGET
    ECM714CL --> ADDMBR
    ECM714CL --> ZAPMBR
    ECM714CL --> ECM714[ECM714 RPG]
    ECM714CL --> ECM684
    ECM714CL --> MQM810
    ECM714CL --> MQM811
    ECM714 --> ECMMBR[(Global Membership)]
    ECM714 --> SSTMST[(Student Master)]
    ECM714 --> ARCUST[(Account Record)]
    ECM714 --> ECMMLG[(Audit Log)]
    ECM714 --> WRKMCM[(Work MCM)]
    ECM714 --> WRKMCD[(Work MCD)]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 12: Data Model

| Entity | File | Access | Key |
|---|---|---|---|
| Global Membership | ECMMBR | Update | Member Number |
| Global Membership Extension | ECMMBX | Read | Member Number |
| Membership Migration | ECMMGT | Read | Member Number |
| Member Lock | ECMLCK | Read/Write/Delete | Member Number |
| Audit Log | ECMMLG | Write | - |
| Account Record | ARCUST | Update | Customer Number |
| Customer Info | CUSINF | Update | Customer Number |
| Member Cross-Reference | MKTCID | Update | Member Number |
| Member Relationship | MKTCIR | Update | - |
| Student Master | SSTMST | Update | Student Number |
| Student Name Xref | SSTMSX | Update | Student Number |
| Teacher Master | STCMST | Update | Teacher Number |
| Session Work MCM | WRKMCM | Write | Session member |
| Session Work MCD | WRKMCD | Write | Session member |

---

## Section 13: Validation Rules

Full validation requires complete RPG source analysis (ERR array 15 elements x 65 characters). Key known rule: ECMMGT record blocks maintenance.

---

## Section 14: Error Messages

Full error message list requires complete source analysis of ECM714.rpg (ERR array 15 elements x 65 chars).

---

## Section 15: External Dependencies

| Program / File | Purpose | Availability |
|---|---|---|
| MENU55 | Option/config retrieval | Available |
| MBRGET | Unique member name | Not confirmed in BIBASSRC |
| ADDMBR | Work file member create | Not confirmed in BIBASSRC |
| ZAPMBR | Work file clear | Not confirmed in BIBASSRC |
| ECM684 | MQ preparation | Available |
| MQM810 | MQ send | Available |
| MQM811 | MQ send | Available |
| DATGET | System date | Available (CTLSRC) |
| DATCHG | Date conversion | Available (CTLSRC) |
| DATE10 | Date with century | Available (CTLSRC) |

---

## Section 16: Security

No SGM580 authentication. Access by terminal sign-on only.

---

## Section 17: Performance Considerations

Name update propagates to 9 files. If any file operation fails mid-chain, some records may be updated while others are not. No transaction control mechanism visible in the source.

---

## Section 18: Modification History

| Date | Author | Description |
|---|---|---|
| 11/06/2019 | Chua Ee Shan | Program created |
| 20/12/2021 | Chua Ee Shan | New eshop: write ECMMBR/MKTCID to WRKMCM/WRKMCD; block if ECMMGT exists; replaced WRKWCM/WRKWCD with WRKMCM/WRKMCD; replaced MQM610/MQM611 with MQM810/MQM811 |
| 25/07/2025 | Chua Ee Shan | Write YCJ marketing flag from ECMMBX to WRKMCM |
| 21/04/2026 | Chua Ee Shan | Remove updating SYSEMP and SYSEMX |

---

## Section 19: Known Gaps and Risks

| Gap | Risk |
|---|---|
| No SGM580 authentication | Unrestricted access |
| Multi-file update without transaction control | Partial update risk on error |
| MBRGET / ADDMBR / ZAPMBR not confirmed | Program fails if e-com active |
| Full RPG validation rules not enumerated | Gaps in error handling documentation |

---

## Appendix A: Dependency Table

| Program | Description | Location | Availability |
|---|---|---|---|
| MENU55 | Option config | BIBASSRC/SCSRC | Available |
| MBRGET | Member name generator | BIBASSRC | Not confirmed |
| ADDMBR | Work file create | BIBASSRC | Not confirmed |
| ZAPMBR | Work file clear | BIBASSRC | Not confirmed |
| ECM684 | MQ prep | BIBASSRC/SCSRC | Available |
| MQM810 | MQ send | BIBASSRC/SCSRC | Available |
| MQM811 | MQ send | BIBASSRC/SCSRC | Available |
| DATGET | Current date | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DATCHG | Date conversion | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DATE10 | Date century | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
