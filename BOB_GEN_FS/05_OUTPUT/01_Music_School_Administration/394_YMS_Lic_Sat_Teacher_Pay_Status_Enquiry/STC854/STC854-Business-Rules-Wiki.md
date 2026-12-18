# Business Rules Wiki — STC854 YMS/Lic/Sat Teacher Pay Status Enquiry

**Program:** STC854  
**Menu S No:** 394  
**Module Title:** YMS/Lic/Sat Teacher Pay Status Enquiry  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Purpose

STC854 provides a subfile enquiry of teacher commission payroll amounts for Licensee and Satellite schools, showing pending (not-approved) and approved amounts for a specified payment year/month. It is used as a pre-step review before the Teacher Commission Merge (STC687CL) and can also be called standalone. The enquiry shows each Licensee/Satellite with their pending and approved commission amounts for the period.

---

## 2. Access Control

| Rule ID | Rule |
|---------|------|
| BR-854-001 | Standard school-level authority SGM580 (level 1) is enforced; note the program name passed to SGM580 is 'STC849', not 'STC854'. |
| BR-854-002 | User identity is resolved from the system profile via MENUPRF at startup. |

---

## 3. Payroll Already Merged Check

| Rule ID | Rule |
|---------|------|
| BR-854-010 | On startup, STCLPR is scanned for the entered Yr/Mth. If a record is found with STCPRF = 'C' (completed), STCTYP = 'C' or 'M', STCITM = 'M', the system sets an error flag indicating the payroll has already been merged. |
| BR-854-011 | If the already-merged flag is set, the error message is displayed and the user can only return (Cmd 01); Cmd 07 (Accept) is not available. |

---

## 4. Subfile Display

| Rule ID | Rule |
|---------|------|
| BR-854-020 | The subfile displays up to 12 records per page (SFLSIZ=13, SFLPAG=12). |
| BR-854-021 | Each row shows: Lic/Sat code, school number, licensee/satellite name, short name, pending approval amount, and approved amount. |
| BR-854-022 | Rows with both pending and approved amounts = 0 are skipped (not displayed). |
| BR-854-023 | Roll keys are available for paging. |

---

## 5. Record Selection

| Rule ID | Rule |
|---------|------|
| BR-854-030 | Entering 'I' (Enquiry Details) against a Licensee row calls **SFC801** with Yr/Mth and Licensee ID. |
| BR-854-031 | Entering 'I' against a Satellite row calls **STC852** with Yr/Mth and Satellite school number. |
| BR-854-032 | A row is identified as Licensee if YFLLID ≠ 0; otherwise it is treated as Satellite. |

---

## 6. Accept Action

| Rule ID | Rule |
|---------|------|
| BR-854-040 | Cmd 07 (Accept) is only available when the subfile has records (indicator 51) AND the already-merged flag is NOT set (indicator 61 off). |
| BR-854-041 | Pressing Cmd 07 sets WSTS = 'OK' and returns to the calling CL (STC687CL) to proceed with the merge. |

---

## 7. Return (Cancel)

| Rule ID | Rule |
|---------|------|
| BR-854-050 | Cmd 01 (F1) sets WSTS = 'KA' and exits. The calling CL (STC687CL) will then abort the merge process. |

---

## 8. Payment Yr/Mth

| Rule ID | Rule |
|---------|------|
| BR-854-060 | If WYYMM is passed in as 0 from the calling program, it is pre-filled with the current system Yr/Mth. |

---

## 9. Screen Descriptions

| Screen | Record Format | Description |
|--------|---------------|-------------|
| SCRN2 | SCRN2 (SFL) | Subfile — one row per Licensee/Satellite |
| SCRN1 | SCRN1 (SFLCTL) | Subfile control — Payment Yr/Mth filter |
| SCRN3 | SCRN3 | Footer — command key legends |

**Filter fields (SCRN1):**

| Field | Description |
|-------|-------------|
| Payment Yr/Mth (WYYMM) | Six-digit payroll year/month |

**Subfile columns:**

| Column | Description |
|--------|-------------|
| SEL | Selection field: 'I' = view details |
| Lic/Sat | Licensee/Satellite code |
| School | School number |
| Licensee/Satellite Name | Full name |
| ShortName | Short name |
| Pending Amt | Amount not yet approved |
| Approved Amt | Amount approved |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Return (sets WSTS = 'KA') |
| Cmd 07 (F7) | Accept (sets WSTS = 'OK') — available only when records exist and not already merged |
| Roll Up | Load next page |

---

## 10. Error Messages

| Msg # | Text |
|-------|------|
| 01 | (Payroll already merged — Cmd 07 not available) |

---

## 11. Related Programs

| Program | Relationship |
|---------|-------------|
| STC854CL | CL controller |
| SFC801 | Licensee payroll detail view (called with 'I' on Licensee row) |
| STC852 | Satellite payroll detail view (called with 'I' on Satellite row) |
| SGM580 | Authority check |
| DAT508 | Retrieve system date |
| DAT507 | Date conversion |
