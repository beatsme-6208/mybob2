# Business Rules Wiki — STC817 Class Relief Pay Req Approve Enquiry

**Program:** STC817  
**Menu S No:** 396  
**Module Title:** Class Relief Pay Req Approve Enquiry  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Purpose

STC817 provides a subfile enquiry of Class Relief payment requests that require special approval from Education (EDU). These are cases where the relief teacher's rate exceeds the teacher-on-leave's commission rate, or where a fixed-pay teacher on leave is relieved by a commission-pay teacher. The enquiry shows teacher-on-leave and relief teacher details, and allows drilling down to the full relief record via selection 'I' (STC732).

**No CL Controller:** STC817 is called directly from the menu. User identity is resolved internally via MENUPRF.

---

## 2. User Identity

| Rule ID | Rule |
|---------|------|
| BR-817-001 | MENUPRF is chained by QUSER (from SDS) to resolve INUSR# (internal user number). |

---

## 3. Approval Window Configuration

| Rule ID | Rule |
|---------|------|
| BR-817-010 | On startup, OPTIONS option key 8310 is retrieved to determine the maximum number of days backward from the leave application date for which special approval is applicable. If key 8310 is not found, the program exits immediately. |
| BR-817-011 | BCKDT6 = current system date minus WBDAY (backward days); this gives the earliest leave application date for special approval. |
| BR-817-012 | WLYMD8 is derived from SGMTRD (payroll processing date for current Yr/Mth). It represents the latest relief date eligible for display: if SGMTRD PDAY > current date, latest date = Yr/Mth×100 + 31; otherwise = Yr/Mth×100 + PDAY. |

---

## 4. Subfile Filtering (LDSFLE)

Each record from STCRELL4 (Class Relief logical by status) is included in the subfile only if:

| Rule ID | Condition for inclusion |
|---------|------------------------|
| BR-817-020 | SCRSTS (relief record status) = 'C' (Completed). |
| BR-817-021 | Leave application date (SCLADT) ≥ WBYMD8 (earliest eligible date). |
| BR-817-022 | Relief date (SCRDTE) ≤ WLYMD8 (latest eligible date). |
| BR-817-023 | Relief pay flag (SCRPAY) = 'Y' (not 'N' — relief is paid). |
| BR-817-024 | If school filter WTRNUM ≠ 0, school (SCCSTR) must match. |
| BR-817-025 | User must be authorised for the relief record's school via SGM527. |
| BR-817-026 | Indicator 14 must be set (approval required): Relief teacher rate (SCRRER) > Teacher-on-leave rate (SXRRER), OR Teacher-on-leave is fixed-pay AND relief teacher is commission-pay (June 2017 rule). |
| BR-817-027 | If the STCREX approval timestamp is later than the STCCLP record's create timestamp, the record is excluded (already processed). |

---

## 5. Fixed-Pay vs Commission-Pay Logic

| Rule ID | Rule |
|---------|------|
| BR-817-030 | CHKTCT subroutine checks STCCNT for the relief teacher's contract dates to determine if relief teacher is a fixed-pay contract teacher (WRTCTF = 'Y'). |
| BR-817-031 | CHKMTC subroutine checks STCREX for the teacher-on-leave's fixed-pay status (WMTCTF = 'Y'). |
| BR-817-032 | If relief teacher rate > teacher-on-leave rate → indicator 14 set (approval required). |
| BR-817-033 | If teacher-on-leave is fixed-pay AND relief is not fixed-pay → indicator 14 set (June 2017 rule: approval required). |

---

## 6. School Filter

| Rule ID | Rule |
|---------|------|
| BR-817-040 | If WTRNUM = 0, all schools the user is authorised for are shown. |
| BR-817-041 | Cmd 02 (F2) invokes TBL009 for school search. |
| BR-817-042 | Entered school must be changed from the existing value to trigger a reload. |

---

## 7. Record Selection

| Rule ID | Rule |
|---------|------|
| BR-817-050 | Entering 'I' against a row calls **STC732** with INNUMB, YCAPP# (application number), and YCASQ# (sequence number). |

---

## 8. Screen Descriptions

| Screen | Record Format | Description |
|--------|---------------|-------------|
| SCRN2 | SCRN2 (SFL) | Subfile — one row per relief record needing approval |
| SCRN1 | SCRN1 (SFLCTL) | Subfile control — school filter, earliest leave date |
| SCRN3 | SCRN3 | Footer — command key legends |

**Subfile columns (SCRN2):**

| Column | Description |
|--------|-------------|
| SEL | 'I' = view details |
| Sch | School number (YCCSTR) |
| Course Unit | Course/subject code (YCCRSC) |
| Leave Type (YAPLVT) | Leave type code |
| Leave Date (YCLADT) | Teacher-on-leave date (DD/MM/YYYY) |
| Day (YCCDAY) | Day of week |
| Teacher On Leave Name (MTCHNM) | Teacher name (10 chars) |
| FixPay? (MFIXED) | Fixed-pay flag for teacher on leave |
| Rate % (YXRRER) | Teacher-on-leave rate |
| Relief Date (YCRDTE) | Relief date (DD/MM/YYYY) |
| Relief Day (YCRDAY) | Day of week |
| Relief Teacher Name (RTCHNM) | Relief teacher name (12 chars) |
| FixPay? (RFIXED) | Fixed-pay flag for relief teacher |
| Relief Rate % (YCRRER) | Relief teacher rate |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Return |
| Cmd 02 (F2) | Search School (TBL009) |
| Change (02) | Reload subfile with new school filter |

---

## 9. Related Programs

| Program | Relationship |
|---------|-------------|
| STC732 | Detail view — called with 'I' on a relief record |
| TBL009 | School search |
| SGM527 | Per-school authority check |
| GETDAT | Retrieve current date |
| DATE05 | Calculate backward date |
| DAT505 | Date conversion (DDMMYY → DDMMYYYY) |
| DAT507 | Date format conversion |
| DATE10 | Retrieve system date with century |
| SST508 | Retrieve teacher full name |
