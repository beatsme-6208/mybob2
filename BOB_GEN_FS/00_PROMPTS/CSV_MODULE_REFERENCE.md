# Yamaha Music School Administration — CSV Program Reference
**Source:** `Menu and Programs - 14122026 SCH - Fritz.csv`
**Total Entries:** 542 (S No 1-542, excluding blank row 544)
**Generated:** December 2026
**Purpose:** Complete program-level reference derived directly from the CSV menu manifest.
Every row in the CSV is a callable menu entry point. Programs are grouped below by functional
area based on program prefix and description patterns.

---

## How to Read This Document

| Column | Meaning |
|---|---|
| S No | Row number in the CSV (use for batch download planning) |
| Called Program | The CLP or RPG entry-point program name |
| Parameter 1 | Optional parameter passed on call (e.g. `SGM700JQ`) |
| Description | Menu label as it appears to the user |

---

## Group 1 — School Administration Setup (S No 1-13)

Core school configuration tables and maintenance programs.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 1 | SGM534CL | | Opening Hour Code Maintenance |
| 2 | SGM535CL | | Opening Hour Information |
| 3 | KSC502CL | | Upload KIOSK Schedule |
| 4 | SGM544CL | | Closing Hour Information |
| 5 | SGM570CL | | Discount Master Maintenance |
| 6 | SGM571CL | | Discount Details Maintenance |
| 7 | SGM607CL | | School Operation Hours Maintenance |
| 8 | SGM581CL | | Age Group Table |
| 9 | SEN515CL | | Enrolment Age Group Table |
| 10 | SGM503CL | | Reason Table |
| 11 | SST611CL | | Student Movement Table |
| 12 | SGM618CL | | School OPTIONS Maint. for O&M |
| 13 | SGM599CL | | Tchr Payroll/Royalty Dates Maint |

---

## Group 2 — Refunds & Special Payments (S No 14-15)

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 14 | SPM008CL | | Special Refund Authorisation |
| 15 | SPM172 | | Cash Refund Enquiry |

---

## Group 3 — Course & Class Administration (S No 16-56)

Course base, course unit, subject, fee, and class master maintenance and enquiry programs.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 16 | SGM537CL | | Course Base Maintenance |
| 17 | SGM560CL | | School Fee Term Code Maintenance |
| 18 | SGM506CL | | Course Master Maintenance |
| 19 | SGM586CL | | Course Unit Conversion Master |
| 20 | SGM589CL | | Course Unit Subject Details |
| 21 | SGM530CL | | Course Unit Maintenance |
| 22 | SGM637CL | | Course Unit Extension Maintenance |
| 23 | SGM528CL | | Course Unit Fee Maintenance |
| 24 | SGM680 | | Suspend Course Unit Maintenance |
| 25 | SGM596CL | | Subject Master Maintenance |
| 26 | SGM648CL | | CourseUnit Books/Material Maintain |
| 27 | SGM664CL | | Course Referral Maintenance |
| 28 | SGM539CL | | Course Base Enquiry |
| 29 | SGM507CL | | Course Code Enquiry |
| 30 | SGM551CL | | Course Unit Enquiry |
| 31 | SGM638CL | | Course Unit Extension Enquiry |
| 32 | SGM513CL | | Course Fee Enquiry |
| 33 | SGM682CL | | Course Fee Enquiry By School |
| 34 | SGM681CL | | Suspended Course Unit Enquiry |
| 35 | SPM854CL | | Course Income Extract & Download |
| 36 | SGM578CL | | On Demand Course Unit Enquiry |
| 37 | SGM690CL | | Course Unit Fee Listing |
| 38 | SGM653CL | | Listing Of Courses Conducted By YMS |
| 39 | SST943CL | | Course Unit With No Active Student |
| 40 | SST946CL | | Active/Inactive Student By CrsUnit |
| 41 | SGM672CL | | Course Product IU Maintenance |
| 42 | SGM677 | | Course Product IU Inactive/Void |
| 43 | SGM679 | | Print Course IU Approval Request |
| 44 | SGM674CL | | Course Product IU Enquiry |
| 45 | SGM676 | | Approve Course Product IU |
| 46 | SST920CL | | Student CourseProductIU Generation |
| 47 | SST926CL | | Printing Of Students IU Check List |
| 48 | SST929CL | | Exclusion Of Students Fr IU Batch |
| 49 | SST923CL | | Process Student Course Product IU |
| 50 | SST930CL | | Print Students IU Completion Listing |
| 51 | SST937CL | | Student IU Transaction Enquiry |
| 52 | SGM698C2 | | New Course Fee Request Enquiry |
| 53 | SGM698CL | | New Course Fee Request Maintenance |
| 54 | SGM704 | | Approve New Course Fee Request |
| 55 | SGM703 | | Print New Course Fee Request List |
| 56 | SBMPGM | SGM700JQ | Print New Fee Req Payment/OS List |

---

## Group 4 — Studio Administration (S No 57-67)

Studio master, booking charges, occupancy, and extract programs.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 57 | SRM500CL | | Studio Master/Instrument Maint |
| 58 | SRM508CL | | Studio Booking Charge Header Maint |
| 59 | SRM520CL | | Studio Booking Charge Detail Maint |
| 60 | SRM525CL | | Organization Studio Booking Charge |
| 61 | SRM509CL | | Studio Occupancy Enquiry |
| 62 | SRM524 | | Studio Charges Enquiry |
| 63 | SRM529CL | | Organization Studio Charge Enquiry |
| 64 | SRM515CL | | Studio Occupancy Listing |
| 65 | SRM537CL | | Studio Occupancy Download By Mth |
| 66 | SRM531CL | | Studio Occupancy Summary Download |
| 67 | SRM536CL | | Studio Booking Extract By Period |

---

## Group 5 — Student Administration (S No 68-98)

Student and household maintenance, registration, movement, discounts, comments, name change, and leave applications.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 68 | SST500CL | | Student/Household Maintenance |
| 69 | SST600CL | | Student Registration |
| 70 | SST607CL | | Student Movement |
| 71 | SST613CL | | Student Special Discount Maint. |
| 72 | SST617CL | | FOC/Discount Student Registration |
| 73 | SGM600CL | | Class Master Maintenance |
| 74 | SST838CL | | Student General Comments Entry |
| 75 | SST989 | | Waiting List Maintenance |
| 76 | SST638CL | | Student Movement Adjustment |
| 77 | SST512CL | | New Student Referral Entry |
| 78 | SST517CL | | Process Student Referral Payment |
| 79 | SST554CL | | Student Master Change Name |
| 80 | ECM714CL | | Update Customer Profile Name Only |
| 81 | SST645CL | | Student Master Enquiry |
| 82 | SST825CL | | Student Details Enquiry |
| 83 | SST604CL | | Student Class Enquiry |
| 84 | SST710 | | Foc/Disc Student Class Enquiry |
| 85 | SPM049CL | | On Demand Student Enquiry |
| 86 | SST961 | | On Demand Lesson Enquiry |
| 87 | CPD515CL | | Student Crse Product Discount Enq |
| 88 | SGM602CL | | Class Master Enquiry |
| 89 | SGM611CL | | Active Class End Date Enquiry |
| 90 | SGM688CL | | Class Enquiry By End Month |
| 91 | SST516CL | | New Student Referral Enquiry |
| 92 | SST205 | | Student Leave Application Entry |
| 93 | SST206 | | Student Leave Application Enquiry |
| 94 | SST210 | | Void Student Leave Application |
| 95 | SST208 | | Approve Student Leave Application |
| 96 | SST212 | | Update Student Relief Details |
| 97 | SST214 | | SH Authorise Payment Req/Confirm |
| 98 | SST216 | | Merge Student Relief Pay To AdjPay |

---

## Group 6 — Teacher Adjustment & On-Demand Courses (S No 99-112)

Teacher adjustments, on-demand course registration, booking, lesson plan and attendance.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 99 | STC542CL | | Teacher Adjustment |
| 100 | SST853CL | | On Demand Course Registration |
| 101 | SST858CL | | Cancel On Demand Course Registered |
| 102 | SPM038CL | | Book-a-Lesson (Courses On Demand) |
| 103 | SPM051CL | | Print Lesson Plan |
| 104 | SPM052CL | | Re-Print Registration Confirmation |
| 105 | SST885CL | | Cancel On Demand Lesson & Send SMS |
| 106 | SST873CL | | Confirm On Demand Class Attendance |
| 107 | SST911CL | | Transfer On Demand Cls To Oth Sch |
| 108 | SPM049CL | | On Demand Student Enquiry |
| 109 | SST961 | | On Demand Lesson Enquiry |
| 110 | SGM578CL | | On Demand Course Unit Enquiry |
| 111 | SPM059CL | | On Demand Course RIA Detail Report |
| 112 | SWS565CL | | OnDemand MusicLessonSchedule Entry |

---

## Group 7 — Student Reports & Listings (S No 113-125)

Attendance registers, active student listings, extracts, card labels, confirmation slips.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 113 | SST521CL | | Student Attendance Register |
| 114 | STC572CL | | Active Student Listing |
| 115 | SST682CL | | Active Student Information Listing |
| 116 | SST555CL | | Extract Students Recs By PostalDis |
| 117 | SPM157CL | | Act Student Other Member ExpDt Lst |
| 118 | SST856CL | | Prt Student W Invalid Mobile List |
| 119 | SST543CL | | New Intake Prospecting Listing |
| 120 | SST551CL | | New Intake Ownership Survey Summry |
| 121 | SST734CL | | Individual Std Card Label Printing |
| 122 | SST742CL | | Re-print Class Confirmation Slip |
| 123 | SST828CL | | List Of Student W/O Identity No |
| 124 | SST834CL | | Student Contact Purification List |
| 125 | SST843CL | | Student Enrolment & Income Listing |

---

## Group 8 — School Payment Administration (S No 126-145)

Miscellaneous charges, general payments, bounce cheques, vouchers, receipt reference, payment statements.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 126 | SPM504CL | | Misc. Charge Cd Header Maintenance |
| 127 | SPM520CL | | Misc. Charge Cd Detail Maintenance |
| 128 | SGM608CL | | Administration Charge Maintenance |
| 129 | SPM749 | | General Payment Maintenance |
| 130 | SPM993CL | | Waive School General Payment |
| 131 | SPM621CL | | Update Bounced Cheque |
| 132 | SPM949CL | | Student Outstanding Comments Entry |
| 133 | SPM101CL | | Void Old & Create New O/S Deposit |
| 134 | SCHCOLCL | | Payment Transaction |
| 135 | ARR893 | | Change Tender Type |
| 136 | ARR768 | | Voucher No. Maintenance |
| 137 | ARR560 | | Receipt Reference No. Maintenance |
| 138 | SGM631CL | | Pymt Statement Generation Date Mtd |
| 139 | SGM641CL | | Payment Statement Message Mtd |
| 140 | SGM693CL | | Payment Due Date SMS Send Date Mtd |
| 141 | VOC502 | | Yamaha Voucher Issue Entry |
| 142 | VOC504 | | Yamaha Voucher Tracking Enquiry |
| 143 | BNK623CL | | Setup Cash Deposit Bag Serial No. |
| 144 | BNK624CL | U | Change Cash Deposit Bag Serial No. |
| 145 | BNK624CL | V | Change Cash Deposit Bag Serial No. |

---

## Group 9 — Cash Deposit & School AP (S No 146-155)

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 146 | BNK627 | | Cash Deposit Bag Serial No. Inquiry |
| 147 | SPM671CL | | School AP Enquiry |
| 148 | SPM965CL | | Students AP Comments Entry |
| 149 | SPM630CL | | School AP Re-application |
| 150 | SPM727CL | | CHQ/GIRO Refund Req Maintenance |
| 151 | SPM935CL | | Cancel CHQ/GIRO Refund Request |
| 152 | SPM588CL | | Authorise InterSchool Refund |
| 153 | SPM849CL | | Authorise Deposit Refund |
| 154 | SPM209 | | GIRO Refund Submitted Batch Enq |
| 155 | SPM957CL | | GIRO Refund Enquiry - By Student |

---

## Group 10 — GIRO & Cheque Refund Management (S No 156-186)

GIRO refund enquiries, cheque refunds, auto-cheque processing, manual cheque refunds.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 156 | SPM185 | | GIRO Refund Enquiry - By Account# |
| 157 | SPM199 | | GIRO Refund Enquiry - By Cust Ref# |
| 158 | SPM659CL | | School Void Cheque Refund |
| 159 | SPM115 | | Cheque Pending For EOD Process Enq |
| 160 | SPM103 | | Cheque Refund Enquiry-By Cheque# |
| 161 | SPM102 | | Cheque Refund Enquiry - By Student |
| 162 | SPM107 | | Auto-Cheque Information |
| 163 | SPM957C2 | | Refund Request Enquiry |
| 164 | SPM172 | | Cash Refund Enquiry |
| 165 | SPM229CL | | Cash Refund List With Sel Reason |
| 166 | SPM173CL | | Download School Cash Refund Detail |
| 167 | SPM196 | | Sel GIRO Refund Req For Process |
| 168 | SPM197 | | GIRO Refund Request For Process |
| 169 | SPM188CL | | Trial Run GIRO Refund & Listing |
| 170 | SPM190CL | | Actual Run For GIRO Refund Process |
| 171 | SPM204 | | Upload/Update GIRO Return Frm Bank |
| 172 | SPM957CL | | GIRO Refund Enquiry - By Student |
| 173 | SPM185 | | GIRO Refund Enquiry - By Account# |
| 174 | SPM199 | | GIRO Refund Enquiry - By Cust Ref# |
| 175 | SPM209 | | GIRO Refund Submitted Batch Enq |
| 176 | SPM070 | | Sel Chq Refund Req For Auto-Chq |
| 177 | SPM072 | | Chq Refund Request For Auto-Chq |
| 178 | SPM074CL | | Produce Auto-Chq Register&Listing |
| 179 | SPM088CL | | Print School Auto-Cheque |
| 180 | SPM105 | | Update Cheque Refund Sent Date |
| 181 | SPM626CL | | School Manual Cheque Refund Entry |
| 182 | SPM977CL | | School Manual Cheque Refund Update |
| 183 | SPM115 | | Cheque Pending For EOD Process Enq |
| 184 | SPM103 | | Cheque Refund Enquiry-By Cheque# |
| 185 | SPM102 | | Cheque Refund Enquiry - By Student |
| 186 | SPM107 | | Auto-Cheque Information |

---

## Group 11 — Payment Enquiries & School AR (S No 187-214)

Payment mode, receipt, bounced cheque, eService, AR, and collection enquiries.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 187 | SPM566CL | | Payment Enquiry |
| 188 | SPM726CL | | Payment Mode Enquiry |
| 189 | SPM704CL | | School Payment Receipt Enquiry |
| 190 | SPM733CL | | Bounced Cheque Enquiry |
| 191 | SES109 | | School eService Payment Enquiry |
| 192 | SES110CL | | School eService Payment Enq By Sch |
| 193 | SPM671CL | | School AP Enquiry |
| 194 | SPM689C2 | | Student AR Enquiry |
| 195 | SPM172 | | Cash Refund Enquiry |
| 196 | SPM102 | | Cheque Refund Enquiry - By Student |
| 197 | SPM103 | | Cheque Refund Enquiry-By Cheque# |
| 198 | SPM957CL | | GIRO Refund Enquiry - By Student |
| 199 | SPM185 | | GIRO Refund Enquiry - By Account# |
| 200 | SPM199 | | GIRO Refund Enquiry - By Cust Ref# |
| 201 | SPM209 | | GIRO Refund Submitted Batch Enq |
| 202 | ARR957 | | Daily Collections Enquiry |
| 203 | SPM791CL | | GIRO Deduction Dates Enquiry |
| 204 | SPM758CL | | GIRO Waiting Account Enquiry |
| 205 | SPM227CL | | GIRO eDDA Confirmed A/C Enquiry |
| 206 | SPM922CL | | GIRO Payment Submission Enquiry |
| 207 | SPM696CL | | Miscellaneous Charge Code Enquiry |
| 208 | SRM509CL | | Studio Occupancy Enquiry |
| 209 | SGM609CL | | Admin. Charge Generation Date Enq |
| 210 | SGM632CL | | Pymt Statement Generation Date Enq |
| 211 | SPM752CL | | General Payment History Enquiry |
| 212 | SPM099CL | | Cancelled Voucher Enquiry |
| 213 | SPM881 | | Debit Note Enquiry By Customer |
| 214 | SPM868CL | | School Debit Note Enquiry |

---

## Group 12 — School Financial Reports & Listings (S No 215-244)

Debtor ageing, outstanding listings, payment listings, refund listings, GST, GL check.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 215 | SPM675CL | | School Debtor Ageing Report As At |
| 216 | SPM610CL | | School Debtor Ageing Report |
| 217 | SPM738CL | | Student O/S Listing (Comments) |
| 218 | SPM133CL | | Student O/S Listing By Teacher/Day |
| 219 | SPM692CL | | Print O/S Paymt Listing by Sch/Bse |
| 220 | SPM146CL | | Active Student Deposit/GIRO Status |
| 221 | SPM583CL | | Student Account Payable Detail |
| 222 | SPM852CL | | FOC/Discounted Payment Listing |
| 223 | SPM740CL | | Miscellaneous Payment Listing |
| 224 | SPM735CL | | Admin Charges / Reg Fee Listing |
| 225 | SPM792CL | | School Deposit Receipt Listing |
| 226 | SPM802CL | | Registration Fee Payment Listing |
| 227 | SPM804CL | | Administration Fee Payment Listing |
| 228 | SXM683CL | | Exam Payment By Sch/Period/Grade |
| 229 | SXM514CL | | Exam Payment By Period/Exam Grade |
| 230 | SPM819CL | | O/S Course Income Adj Listing |
| 231 | SPM821CL | | Late Crse Income Creation Listing |
| 232 | SPM817CL | | Terminated Student O/S Adj Listing |
| 233 | SPM943CL | | O/S Waived Listing |
| 234 | SPM700CL | | Bad Debt Listing |
| 235 | SPM720CL | | Bounced Cheque Listing |
| 236 | SPM097CL | | Cancel Voucher Listing |
| 237 | SPM564CL | | Re-Print CHQ/GIRO Refund Form |
| 238 | SPM859CL | | School Refund Transaction Listing |
| 239 | SPM229CL | | Cash Refund List With Sel Reason |
| 240 | SPM779CL | | Print Payment Statement |
| 241 | SPM249CL | | Print Payment Statement-Full Addr |
| 242 | SPM148CL | | Crse Payment List For All/Safra |
| 243 | SPM836CL | | Print Sch GST Discrepancy Chk List |
| 244 | SPM029CL | | Print G/L Balance Check List |

---

## Group 13 — GIRO Setup & Processing (S No 245-279)

GIRO schedule, waiting accounts, eDDA, mass submission, batch upload, rejection, termination.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 245 | SPM500CL | | GIRO Schedule Date Table |
| 246 | SPM756CL | | GIRO Waiting Account Maintenance |
| 247 | SPM773CL | | Invalid GIRO Waiting Application |
| 248 | SPM755CL | | Mass Submission Of GIRO Form-Bank |
| 249 | SPM887CL | | Batch Upload eDDA From IDEAL |
| 250 | SPM890CL | | Manual Update eDDA GIRO Account |
| 251 | SPM745CL | | GIRO Account Confirmation |
| 252 | SPM529CL | | Student Electronic Payment Maint |
| 253 | SPM536CL | | Confirm Student GIRO Class Payment |
| 254 | SPM910CL | | Upload IDEAL GIRO Batch From BANK |
| 255 | SPM906CL | | GIRO Payment Rejection Update |
| 256 | SPM913CL | | Update GIRO Payment (IDEAL) |
| 257 | SPM851CL | | RePrt GIRO Failure Letter+Crt Deposit |
| 258 | BNK528CL | E | Bank Address Detail Maintenance |
| 259 | SPM750CL | | Print GIRO Application Forms |
| 260 | SPM777CL | | GIRO Applications Waiting Listing |
| 261 | SPM771CL | | GIRO Applns Submission Check List |
| 262 | SPM892CL | | eDDA Confirmed By School Listing |
| 263 | SST728CL | | GIRO Waiting w No Active Cls List |
| 264 | SPM760CL | | GIRO Termination Form Printing |
| 265 | SST805CL | | Students With No GIRO/Deposit List |
| 266 | SPM925CL | | GIRO Submission Detail Listing |
| 267 | SPM920CL | | GIRO Submission Summary Listing |
| 268 | SPM916CL | | GIRO Payment Rejection Listing |
| 269 | SPM945CL | | GIRO Paymt Rejection Monitoring Ls |
| 270 | SPM915CL | | GIRO Successful Listing |
| 271 | SPM918CL | | GIRO Payment Process Summary Rpt |
| 272 | SPM896CL | | Print eDDA Payment Costing Summary |
| 273 | SPM940CL | | GIRO Acc Confirmation Letter Re-rp |
| 274 | SPM791CL | | GIRO Deduction Dates Enquiry |
| 275 | SGM710 | | GIRO eDDA NETs Terminal ID Enquiry |
| 276 | SPM227CL | | GIRO eDDA Confirmed A/C Enquiry |
| 277 | SPM758CL | | GIRO Waiting Account Enquiry |
| 278 | SPM922CL | | GIRO Payment Submission Enquiry |
| 279 | SPM974CL | | GIRO Class Record Changed Inquiry |

---

## Group 14 — On-Demand Courses (S No 280-292)

On-demand course registration, booking, lesson plan, attendance, transfer.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 280 | SST853CL | | On Demand Course Registration |
| 281 | SST858CL | | Cancel On Demand Course Registered |
| 282 | SPM038CL | | Book-a-Lesson (Courses On Demand) |
| 283 | SPM051CL | | Print Lesson Plan |
| 284 | SPM052CL | | Re-Print Registration Confirmation |
| 285 | SST885CL | | Cancel On Demand Lesson & Send SMS |
| 286 | SST873CL | | Confirm On Demand Class Attendance |
| 287 | SST911CL | | Transfer On Demand Cls To Oth Sch |
| 288 | SPM049CL | | On Demand Student Enquiry |
| 289 | SST961 | | On Demand Lesson Enquiry |
| 290 | SGM578CL | | On Demand Course Unit Enquiry |
| 291 | SPM059CL | | On Demand Course RIA Detail Report |
| 292 | SWS565CL | | OnDemand MusicLessonSchedule Entry |

---

## Group 15 — Teacher Master & Qualification (S No 293-313)

Teacher master, qualifications, commission rates, teaching course/school, fee codes, MOE registration, contract, letter of appointment, deployment hours, general comments, extracts.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 293 | STC500CL | | Teacher Master File Maintenance |
| 294 | STC508CL | | Teacher Qualification Maintenance |
| 295 | STC505CL | | Teacher Commission Rate Table |
| 296 | STC516CL | | Teacher Teaching Course |
| 297 | STC503CL | | Teacher Teaching School Course |
| 298 | STC756CL | | Teacher Fee Code Request |
| 299 | STC760CL | | Teacher Fee Code Confirmation |
| 300 | STC535CL | | Teacher Fee Code Maintenance |
| 301 | STC531CL | | Teacher MOE Registration Maint |
| 302 | STC525CL | | Payroll Adjustment Code Maint |
| 303 | STC521CL | | Teacher Contract Maintenance |
| 304 | STC653CL | | Teacher Letter Of Appointment Mtd |
| 305 | STC693CL | | Maintain Tchr Quit/Rejoin Remarks |
| 306 | STC883CL | | Comm. Teacher Deployment Hrs Mtd |
| 307 | STC838CL | | Teacher Deployment Hrs Mtd (EDU) |
| 308 | STC681CL | | Teacher General Comments Input |
| 309 | STC673CL | | Extract Teacher Info & 6 Mths Avg |
| 310 | STC664CL | | Extract 6/12 Months Teaching Hours |
| 311 | STC833CL | | Extract Teaching Day/Course/AvgHrs |
| 312 | STC707CL | | Tchr Entitlement Type Entitlement |
| 313 | STC708CL | | Maintain Relief Teacher Fee Code |

---

## Group 16 — Course Unit Additional Info (S No 314)

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 314 | SGM518CL | | Maintain CourseUnit AddnInfo-Lessn |

---

## Group 17 — Teacher Leave & Relief (S No 315-338)

Teacher leave entitlement, applications (hour/day/no-pay), exceptional classes, void, approval, class relief entry, merge, leave enquiries.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 315 | STC858 | | Teacher Leave Entitlement Mtd(Day) |
| 316 | STC705CL | | Teacher Leave Application (Hour) |
| 317 | STC772CL | | Teacher Leave Application (Day) |
| 318 | STC746CL | | Teacher No Pay Leave Application |
| 319 | STC743CL | | Adding Exceptional Classes |
| 320 | STC741CL | | Void Teacher Leave Application |
| 321 | STC823 | | Approval Of Tchr Leave Application |
| 322 | STC721CL | | Tchr Class Relief Entry |
| 323 | STC774CL | | Tchr Class Relief Entry By Class# |
| 324 | STC725CL | | Merge TchrReliefPayment Adjustment |
| 325 | STC770CL | | Teacher Leave Entitlement Enquiry |
| 326 | STC867 | | Leave Application Enq By LeaveType |
| 327 | STC775CL | | Teacher Leave Enquiry By Date |
| 328 | STC730CL | | Teacher Leave Application Enquiry |
| 329 | STC773CL | | Teacher Relieved Class Enquiry |
| 330 | STC826 | | Medical Reimbursement Gen Date Mtd |
| 331 | STC806CL | | Teacher Medical Reimbursement List |
| 332 | STC801CL | | Download Medical Reimbursement Rec |
| 333 | STC827CL | | Medical Reimbursement Gen Date Enq |
| 334 | STC818 | | Teacher Medical Reimbursement Enq |
| 335 | STC587CL | | Teaching Hours Summary (6 Mths) |
| 336 | STC591CL | | Teaching Hrs Summary by Crse/Sch |
| 337 | STC626CL | | Tchr Hrs Summary by Tchr Sch Bse |
| 338 | STC595CL | | Teachers' Active Class Report |

---

## Group 18 — Teacher Reports & Enquiries (S No 339-367)

Teacher master listing, teaching report, schedule, class list, qualification listing, search, fee code enquiry, payroll dates, class enquiry, leave enquiries, medical reimbursement.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 339 | STC597CL | | Teacher Master Listing |
| 340 | STC651CL | | Active Teacher Listing |
| 341 | STC598CL | | Teacher Teaching Report |
| 342 | STC671CL | | Teaching Fee Code Table Listing |
| 343 | STC619CL | | Teacher Schedule Listing |
| 344 | STC786CL | | Teacher Class List By End Month |
| 345 | STC511CL | | Teacher Qualification Listing |
| 346 | STC556CL | | Teacher Teaching Sch/Crse Enquiry |
| 347 | STC564CL | | Teacher Search / Enquiry |
| 348 | STC566CL | | Teacher Fee Code Enquiry |
| 349 | SGM585CL | | Tchr Payroll/Royalty Dates Enquiry |
| 350 | STC571CL | | Teacher Class Enquiry |
| 351 | STC773CL | | Teacher Relieved Class Enquiry |
| 352 | SFC576CL | | Franchise Teacher Class Enquiry |
| 353 | STC777CL | | Teacher Active Student Count Enq |
| 354 | STC567CL | | Teacher Teaching Hours Enquiry |
| 355 | STC836CL | | Teaching Day Vs Deployment Hrs Enq |
| 356 | STC839CL | | Tchr Deployment Hrs Enq |
| 357 | STC580CL | | Teacher Teaching Course Enquiry |
| 358 | STC581CL | | Teacher Teaching School Enquiry |
| 359 | STC582CL | | Teacher Qualification Enquiry |
| 360 | STC654CL | | Tchr Letter Of Appointment Enquiry |
| 361 | STC524CL | | Teacher Contract Enquiry |
| 362 | STC775CL | | Teacher Leave Enquiry By Date |
| 363 | STC730CL | | Teacher Leave Application Enquiry |
| 364 | STC867 | | Leave Application Enq By LeaveType |
| 365 | STC770CL | | Teacher Leave Entitlement Enquiry |
| 366 | STC818 | | Teacher Medical Reimbursement Enq |

---

## Group 19 — Teacher Seminar & Textbook Requisition (S No 367-376)

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 367 | STC628CL | | Teacher Seminar Master Maintenance |
| 368 | STC631CL | | Teacher Seminar Assignment |
| 369 | STC633CL | | Seminar SKU Selection Process |
| 370 | STC643CL | | Teacher Req Expiry Extension |
| 371 | STC646CL | | Void Teacher Textbook Requisition |
| 372 | STC637CL | | Teacher Seminar Master Inquiry |
| 373 | STC638CL | | Teacher Seminar Stock Inquiry |
| 374 | STC642CL | | Teacher Past Textbook Purchase |
| 375 | STC647 | | Teacher Textbk Req Approval Report |
| 376 | STC645CL | | Teacher Textbook Req Approval |

---

## Group 20 — Teacher Payroll & Adjustments (S No 377-420)

Teacher adjustment, payroll listing, payroll detail, downloads, merge, confirmation, payout, fixed pay, token pay.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 377 | STC548CL | | Student Detail Payment Listing |
| 378 | STC542CL | | Teacher Adjustment |
| 379 | STC662CL | | Print Approved Teacher Adjustments |
| 380 | STC793CL | | Teacher Adjustment Confirmation-HR |
| 381 | STC751CL | | ClassReliefPayout Confirmation-HRD |
| 382 | STC812 | | Class Relief Special Approval |
| 383 | STC546CL | | Teacher Adjustment Listing |
| 384 | STC687CL | | Merging Of Tchr Comm&Adj (YMS+CRH) |
| 385 | STC548CL | | Student Detail Payment Listing |
| 386 | STC557CL | | Teacher Payroll Listing |
| 387 | STC828CL | | Teacher Payroll Details By Tchr# |
| 388 | STC800CL | | Tchr ML/PL/SP Leave Class Pay List |
| 389 | STC578CL | | Payroll Not Downloaded Listing |
| 390 | STC622CL | | Teacher Payroll by All Courses Rpt |
| 391 | STC866 | | Teacher Adjustment Batch Enquiry |
| 392 | STC574CL | | Teacher Payroll Enquiry |
| 393 | STC676CL | | View/Print Individual Tchr Payroll |
| 394 | STC854CL | | YMS/Lic/Sat Teacher Pay Status Enq |
| 395 | STC702CL | | Tcher Payroll NonPayout By Classes |
| 396 | STC817 | | Class Relief Pay Req Approve Enq |
| 397 | STC736CL | | Teacher Commission Payout Printing |
| 398 | STC583CL | | Teacher Adj Conf/Unconf Listing |
| 399 | STC856CL | | Teacher Payment Detail A/F Merge |
| 400 | STC871CL | | Merge Fixed Pay Incentive To Adj |
| 401 | STC542CL | | Teacher Adjustment |
| 402 | STC907 | | Fixed Pay Incentive Pay Rate Mtd |
| 403 | STC906CL | | Fixed Pay Tchr Incentive Rate Enq |
| 404 | STC873CL | | Fixed Pay Teacher Incentive Enq |
| 405 | STC875CL | | Fixed Pay Teacher Incentive-ByTchr |
| 406 | STC676CL | | View/Print Individual Tchr Payroll |
| 407 | STC888CL | | Merge Comm Pay Tchr Token To Adj |
| 408 | STC888C2 | | Merge Fixed Pay Tchr Token To Adj |
| 409 | STC888C3 | | Merge Lic/Sat Tchr Token To Adj |
| 410 | STC542CL | | Teacher Adjustment |
| 411 | STC904 | | Teacher Token Rate Maintenance |
| 412 | SFC818 | | Lic/SAT Teacher Token Rate Mtd |
| 413 | STC893 | | YMS Tchr Token Pay Generate Dt Enq |
| 414 | STC894CL | | YMS Teacher Token Pay Rate Enq |
| 415 | SBMPGM | STC905 | Print New Fee Req Payment/OS List |
| 416 | SFC814 | | LIC/SAT Tchr Token Pay Gen Dt Enq |
| 417 | SFC815CL | | LIC/SAT Teacher Token Pay Rate Enq |
| 418 | SBMPGM | SFC819 | Print New Fee Req Payment/OS List |
| 419 | STC887 | | Teacher Token Payment Enquiry |
| 420 | STC676CL | | View/Print Individual Tchr Payroll |

---

## Group 21 — Teacher Entitlement & Leave (Repeat Block) (S No 421-438)

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 421 | STC707CL | | Tchr Entitlement Type Entitlement |
| 422 | STC708CL | | Maintain Relief Teacher Fee Code |
| 423 | SGM518CL | | Maintain CourseUnit AddnInfo-Lessn |
| 424 | STC858 | | Teacher Leave Entitlement Mtd(Day) |
| 425 | STC705CL | | Teacher Leave Application (Hour) |
| 426 | STC772CL | | Teacher Leave Application (Day) |
| 427 | STC746CL | | Teacher No Pay Leave Application |
| 428 | STC743CL | | Adding Exceptional Classes |
| 429 | STC741CL | | Void Teacher Leave Application |
| 430 | STC823 | | Approval Of Tchr Leave Application |
| 431 | STC721CL | | Tchr Class Relief Entry |
| 432 | STC774CL | | Tchr Class Relief Entry By Class# |
| 433 | STC725CL | | Merge TchrReliefPayment Adjustment |
| 434 | STC770CL | | Teacher Leave Entitlement Enquiry |
| 435 | STC867 | | Leave Application Enq By LeaveType |
| 436 | STC775CL | | Teacher Leave Enquiry By Date |
| 437 | STC730CL | | Teacher Leave Application Enquiry |
| 438 | STC773CL | | Teacher Relieved Class Enquiry |

---

## Group 22 — Exam Administration (S No 439-505)

Exam result update, download, reminders, grade/fee/payment enquiries, examiner maintenance, exam board/master/grade/fee table maintenance, candidate application, scheduling, listings, certificate printing, payment reports.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 439 | SXM554CL | | Exam Result Update |
| 440 | SXM697CL | | Exam Result/Comments Download |
| 441 | SST957CL | | To Remind Exam Schedule |
| 442 | SXM508CL | | Exam Grade Enquiry |
| 443 | SXM517CL | | Exam Fee Enquiry |
| 444 | SXM686CL | | Exam Payment Set Enquiry |
| 445 | SXM694CL | | Exam Advice Comments Enquiry |
| 446 | SXM589CL | | Examiner Master Enquiry |
| 447 | SXM546CL | | Examiner Invigilate Grade Enquiry |
| 448 | SXM657CL | | Examiner Fee Rate Enquiry |
| 449 | SXM625CL | | Exam Candidate Application Enquiry |
| 450 | SXM571 | | Exam Application Detail Enquiry |
| 451 | SXM541CL | | Exam Schedule Details Enquiry |
| 452 | SXM558CL | | Exam Schedule Batch Enquiry |
| 453 | SXM658CL | | Exam Royalty Payable Enquiry |
| 454 | SXM500CL | | Exam Board Code Maintenance |
| 455 | SXM504CL | | Exam Master Maintenance |
| 456 | SXM526CL | | Exam Category Master Maintenance |
| 457 | SXM507CL | | Exam Grade Master Maintenance |
| 458 | SXM518CL | | Exam Grade Duration Maintenance |
| 459 | SXM529CL | | Exam Subjects Master Maintenance |
| 460 | SXM586CL | | Exam Grade Subjects Master Maint |
| 461 | SXM510CL | | Exam Fee Table Maintenance |
| 462 | SXM687CL | | Exam Payment Set Maintenance |
| 463 | SXM693 | | Exam Advice Comments Maintenance |
| 464 | SXM540CL | | Examiner Master Maintenance |
| 465 | SXM545CL | | Examiner Invigilate Grade Maint |
| 466 | SXM659CL | | Examiner Fee Rate Maintenance |
| 467 | SXM660CL | | Exam Royalty Rate Maintenance |
| 468 | SXM532CL | | Exam Studio & Model Maintenance |
| 469 | SXM650CL | | Gen YMS Examiner/Royalty Details |
| 470 | SXM653 | | YMS Exam Fee Collection Reports |
| 471 | SXM655 | | YMS Exam Royalty Payable Reports |
| 472 | SXM679 | | Satellite Exam Royalty Reports |
| 473 | SXM652 | | YMS Examiner Payment Reports |
| 474 | SXM666CL | | Examiner Pay Dtl By Tchr/Summary |
| 475 | SXM690CL | | Examiner Paymt Summary By Exm Ctr |
| 476 | SXM672CL | | Exam Royalty Summary By Exam Ctr |
| 477 | SXM674CL | | Exam Payment-ExamCde(Af ResultUpd) |
| 478 | SXM657CL | | Examiner Fee Rate Enquiry |
| 479 | SXM658CL | | Exam Royalty Payable Enquiry |
| 480 | SXM558CL | | Exam Schedule Batch Enquiry |
| 481 | SXM660CL | | Exam Royalty Rate Maintenance |
| 482 | SXM659CL | | Examiner Fee Rate Maintenance |
| 483 | SXM661CL | | Merge YMS Examiner Fee To AdjBatch |
| 484 | STC542CL | | Teacher Adjustment |
| 485 | SXM699 | | Generate Exam Grade Incentive Rec |
| 486 | SXM701 | | Merge Grade Incentive To Adj Batch |
| 487 | STC542CL | | Teacher Adjustment |
| 488 | SXM716 | | Exam Grade Incentive Generate Enq |
| 489 | SXM711 | | Exam Grade Incentive Enquiry |
| 490 | STC676CL | | View/Print Individual Tchr Payroll |
| 491 | SXM535CL | | Studio/Model Availability Listing |
| 492 | SXM538CL | | Exam Candidate Application Listing |
| 493 | SXM574CL | | Pre_Exam Preparation Report |
| 494 | SXM555CL | | Print Exam Schedule Listing |
| 495 | SXM597CL | | Print YMA Lower Grade Exam Notice |
| 496 | SXM595CL | | Print YMA Higher Grade Exam Notice |
| 497 | SXM623CL | | Print Fundamental Exam Notice |
| 498 | SXM561CL | | Exam Result Analysis Report |
| 499 | SXM559CL | | Print Certificate Collection List |
| 500 | SXM599CL | | HG Grade Exam Result Notice Letter |
| 501 | SXM590CL | | Exam Certificates Printing |
| 502 | SFC734CL | | Prt Licencee Cert Collection List |
| 503 | SXM568CL | | Examination Fee Table Listing |
| 504 | SXM683CL | | Exam Payment By Sch/Period/Grade |
| 505 | SXM580CL | | Exam History Records Entry |

---

## Group 23 — Course Income & G/L Interface (S No 506-514)

Course income listing, extract, download, G/L interface maintenance and posting.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 506 | SPM806CL | | Course Income Listing |
| 507 | SPM854CL | | Course Income Extract & Download |
| 508 | SPM165CL | | Course Income Download By Sch/Base |
| 509 | SPM202CL | | CI Download By Sch/Base/Course |
| 510 | SCH500 | | Maint School Transaction Code |
| 511 | SCH504 | | Maint G/L Interface Number |
| 512 | SCH506CL | | Post SCH Transactions to G/L |
| 513 | SCI500CL | | Course Income Analysis Inquiry |
| 514 | SCH504 | | Maint G/L Interface Number |

---

## Group 24 — Enrolment Data Extract & Download (S No 515-527)

Enrolment downloads by school, course, extract, YCJ, term course, 3-year downloads, generate date enquiry, student/class counts.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 515 | SEN506CL | | Enrolment Data Extract & Download |
| 516 | SEN522CL | | Enrolment/Budget Download By Sch |
| 517 | SEN530CL | | Enrolment/Budget Download By Crse |
| 518 | SST888CL | | Active Student Extract & Download |
| 519 | SST555CL | | Extract Students Recs By PostalDis |
| 520 | SST100CL | | Extract TRM Students With Exit Rsn |
| 521 | SST200CL | | Extract Data For YCJ Cnt By Class# |
| 522 | SST985CL | | Act Student Exist/Init Cls DwnLoad |
| 523 | SST996CL | | Term Course Enrolment Download |
| 524 | SEN525CL | | School Enrolment Download (3 Yrs) |
| 525 | SEN533CL | | Enrol Download By Sel Course(3Yrs) |
| 526 | SGM632C2 | | Enrolment Generate Date Enquiry |
| 527 | SST643CL | | Enrolment Student/Class Count |

---

## Group 25 — Enrolment Analysis & Retention Reports (S No 528-542)

Age group distribution, dropout, retention, extension, intake, active student by school/base/course.

| S No | Called Program | Parameter 1 | Description |
|---|---|---|---|
| 528 | SST644CL | | Age Group Distribution & Dropout |
| 529 | SST720CL | | Enrolment By Course Unit Book |
| 530 | SST761CL | | Student Cnt By Age Grp/Lvl/Cls Typ |
| 531 | SST626CL | | Retention and Dropout Report |
| 532 | SST693CL | | Retention To Extension Crses |
| 533 | SST912CL | | Active Student By Sch/Base/Course |
| 534 | SST777CL | | Retention To Extension By Teacher |
| 535 | SST783CL | | Enrolment & Dropout By Comm. Month |
| 536 | SST972CL | | Dropout Report |
| 537 | SST787CL | | Enrolment & Dropout By Active Mth |
| 538 | SST792CL | | Intake/Rejoin Report By Teacher |
| 539 | SST820CL | | Retention To Extension By End Mth |
| 540 | SST867CL | | New Intake Report Fr Student Class |
| 541 | SST567CL | | Intake Rpt By Student Cls Crt Date |
| 542 | SST965CL | | Intake Rpt By StudentCls Comm.Mth |

---

## Program Prefix Summary

| Prefix | Domain | Count (approx.) |
|---|---|---|
| SGM | School/Class/Course Management | ~60 |
| SST | Student Administration & Transactions | ~90 |
| SPM | School Payment Management | ~110 |
| STC | Teacher Administration & Payroll | ~110 |
| SXM | Exam Administration | ~70 |
| SRM | Studio Resource Management | ~11 |
| SEN | Enrolment Analysis | ~10 |
| SFC | Franchise/Licencee Teacher | ~8 |
| SWS | Web Services / On-Demand Schedule | ~1 |
| SCI | Course Income Analysis | ~1 |
| SCH | School G/L Interface | ~4 |
| SES | eService Payment | ~2 |
| SXM | Exam (see above) | - |
| KSC | Kiosk Schedule | ~1 |
| CPD | Course Product Discount | ~1 |
| ARR | Accounts Receivable | ~3 |
| BNK | Banking / Cash Deposit | ~4 |
| VOC | Vouchers | ~2 |
| SBMPGM | Batch Job Submission | ~3 |
| SCHCOLCL | School Collection | ~1 |
| ECM | e-Commerce / Customer Master | ~1 |

---

## Duplicate Programs (Appear More Than Once in CSV)

These programs appear on multiple menu paths — same program, different context or user group:

| Called Program | S No Occurrences | Description |
|---|---|---|
| SPM049CL | 85, 108, 288 | On Demand Student Enquiry |
| SST961 | 86, 109, 289 | On Demand Lesson Enquiry |
| SGM578CL | 36, 110, 290 | On Demand Course Unit Enquiry |
| SPM172 | 15, 164, 195 | Cash Refund Enquiry |
| SPM957CL | 155, 172, 198 | GIRO Refund Enquiry - By Student |
| SPM185 | 156, 173, 199 | GIRO Refund Enquiry - By Account# |
| SPM199 | 157, 174, 200 | GIRO Refund Enquiry - By Cust Ref# |
| SPM209 | 154, 175, 201 | GIRO Refund Submitted Batch Enq |
| SPM671CL | 147, 193 | School AP Enquiry |
| SPM102 | 161, 185, 196 | Cheque Refund Enquiry - By Student |
| SPM103 | 160, 184, 197 | Cheque Refund Enquiry-By Cheque# |
| SPM107 | 162, 186 | Auto-Cheque Information |
| SPM115 | 159, 183 | Cheque Pending For EOD Process Enq |
| SRM509CL | 61, 208 | Studio Occupancy Enquiry |
| SPM791CL | 203, 274 | GIRO Deduction Dates Enquiry |
| SPM227CL | 205, 276 | GIRO eDDA Confirmed A/C Enquiry |
| SPM758CL | 204, 277 | GIRO Waiting Account Enquiry |
| SPM922CL | 206, 278 | GIRO Payment Submission Enquiry |
| SPM854CL | 35, 507 | Course Income Extract & Download |
| STC542CL | 99, 378, 401, 410, 484, 487 | Teacher Adjustment |
| STC676CL | 393, 406, 420, 490 | View/Print Individual Tchr Payroll |
| STC773CL | 329, 351, 438 | Teacher Relieved Class Enquiry |
| STC770CL | 325, 365, 434 | Teacher Leave Entitlement Enquiry |
| STC775CL | 327, 362, 436 | Teacher Leave Enquiry By Date |
| STC730CL | 328, 363, 437 | Teacher Leave Application Enquiry |
| STC867 | 326, 364, 435 | Leave Application Enq By LeaveType |
| STC818 | 334, 366 | Teacher Medical Reimbursement Enq |
| STC548CL | 377, 385 | Student Detail Payment Listing |
| SXM683CL | 228, 504 | Exam Payment By Sch/Period/Grade |
| SXM657CL | 448, 478 | Examiner Fee Rate Enquiry |
| SXM658CL | 453, 479 | Exam Royalty Payable Enquiry |
| SXM558CL | 452, 480 | Exam Schedule Batch Enquiry |
| SXM660CL | 467, 481 | Exam Royalty Rate Maintenance |
| SXM659CL | 466, 482 | Examiner Fee Rate Maintenance |
| SGM518CL | 314, 423 | Maintain CourseUnit AddnInfo-Lessn |
| STC707CL | 312, 421 | Tchr Entitlement Type Entitlement |
| STC708CL | 313, 422 | Maintain Relief Teacher Fee Code |
| SCH504 | 511, 514 | Maint G/L Interface Number |
| SPM229CL | 165, 239 | Cash Refund List With Sel Reason |
| SST555CL | 116, 519 | Extract Students Recs By PostalDis |
| SST853CL | 100, 280 | On Demand Course Registration |
| SST858CL | 101, 281 | Cancel On Demand Course Registered |
| SPM038CL | 102, 282 | Book-a-Lesson (Courses On Demand) |
| SPM051CL | 103, 283 | Print Lesson Plan |
| SPM052CL | 104, 284 | Re-Print Registration Confirmation |
| SST885CL | 105, 285 | Cancel On Demand Lesson & Send SMS |
| SST873CL | 106, 286 | Confirm On Demand Class Attendance |
| SST911CL | 107, 287 | Transfer On Demand Cls To Oth Sch |
| SPM059CL | 111, 291 | On Demand Course RIA Detail Report |
| SWS565CL | 112, 292 | OnDemand MusicLessonSchedule Entry |
| BNK624CL | 144 (U), 145 (V) | Change Cash Deposit Bag Serial No. |

---

*End of CSV_MODULE_REFERENCE.md — 542 entries, 25 functional groups*
