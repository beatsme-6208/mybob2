# Update Customer Profile Name Only
## User Stories

**Module:** Update Customer Profile Name Only
**Primary Program:** ECM714CL
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School Administrator | Updates customer name fields in the global profile |

---

## User Stories

### US-001: Update Customer Name in Profile
**As a** School Administrator, **I want to** update a customer's name fields in their profile, **so that** the name is correct across all linked system records.
- AC: The interactive screen (ECM714) allows entry/editing of name fields.
- AC: The update propagates to all linked records: ARCUST, CUSINF, ECMMBR, MKTCID, MKTCIR, SSTMST, SSTMSX, STCMST, SXMCAN.
- AC: Maintenance is blocked if the member has a record in ECMMGT.
- AC: Changes are logged to ECMMLG.
- AC: SYSEMP and SYSEMX are no longer updated (removed 21/04/2026).

### US-002: Synchronise Name Change to E-Shop
**As a** School Administrator, **I want to** ensure that name changes are reflected in the e-commerce system (e-shop), **so that** the customer's online profile remains consistent.
- AC: E-commerce activation is checked via MENU55 option 0185; if not active, no e-shop sync occurs.
- AC: If e-commerce is active, ECMMBR and MKTCID details are staged in WRKMCM and WRKMCD (unless citizenship code is '5').
- AC: The YCJ marketing flag from ECMMBX is also staged in WRKMCM (added 25/07/2025).
- AC: If ECM714 returns WCMYN='Y', ECM684 prepares the MQ message and MQM810/MQM811 send it to the e-shop.
- AC: Work files are cleared (ZAPMBR) after processing.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
