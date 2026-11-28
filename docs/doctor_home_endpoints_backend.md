# Doctor app: backend endpoints for scheduled bookings, statistics and account statement

This file lists the 3 endpoints the doctor app needs for these home screens. All three are done on backend and mobile.

| # | Screen | Endpoint | Status |
|---|---|---|---|
| 1 | [Scheduled bookings (الحجوزات المجدولة)](#1-scheduled-bookings-الحجوزات-المجدولة) | `GET /api/DoctorBookings/scheduled?search=` | Done |
| 2 | [Statistics (إحصائيات)](#2-statistics-إحصائيات) | `GET /api/DoctorHome/statistics?month=&year=` | Done |
| 3 | [Account statement (كشوف الحساب)](#3-account-statement-كشوف-الحساب) | `GET /api/DoctorHome/account-statement?month=&year=` | Done |

**Common to all three:**
- **Auth:** the doctor's bearer token. Every result is for the calling doctor only.
- **Response:** the usual `{ "success", "message", "data" }` envelope. Errors use the usual error body.
- **Empty results:** 200 with zeros or an empty list, never 404.

---

## 1. Scheduled bookings (الحجوزات المجدولة)

**Screen:** Doctor app → home → quick action **الحجوزات المجدولة**. The doctor sees their upcoming bookings grouped by day ("السبت 22 نوفمبر 2026"). Each row shows the patient's photo, name, age, **booking time**, country and booking type (كشف / استشارة). There is a search by patient name and a "نوع الكشف" filter (the filter runs on the phone, no backend work).

**Status:** done on backend and mobile.

### Endpoint: `GET /api/DoctorBookings/scheduled?search={text}`

- **Auth:** the doctor's bearer token, the same as the other `DoctorBookings` endpoints.
- **`search`:** optional. Same rules as the patient files search (case-insensitive "contains" on the patient's name; empty or missing = everyone).
- Returns the calling doctor's **upcoming** bookings only: start time now or later, not cancelled, not refunded, not completed. Both paid examinations and free follow-ups.
- Sorted by `startsAt`, earliest first. No paging.
- No upcoming bookings returns 200 with `data: []`.

```json
{
  "success": true,
  "message": "Scheduled bookings fetched successfully",
  "data": [
    {
      "bookingId": "6745f0c2a1b2c3d4e5f60718",
      "startsAt": "2026-11-22T16:00:00Z",
      "type": "onlineExamination",
      "patient": {
        "name": "احمد محمد السعيد",
        "profileImage": "https://.../photo.jpg",
        "age": 50,
        "country": "مصر"
      }
    }
  ]
}
```

| Field | Shown as | Type | Meaning |
|---|---|---|---|
| `bookingId` | — | string | The booking's id. |
| `startsAt` | day header + booking time ("09:00 م") | ISO 8601 UTC | The booking's start time. The phone groups by day in device time. |
| `type` | نوع الكشف | string | `"onlineExamination"` (كشف) or `"freeFollowUpConsultation"` (استشارة), the same values as the bookings screen. |
| `patient.name` | name | string | The patient's full name. |
| `patient.profileImage` | photo | string or null | Null or empty = no photo. |
| `patient.age` | العمر | int or null | In years; null when there is no birth date. |
| `patient.country` | البلد | string | Arabic country name, the same as the patient files endpoints. |

### Test cases
Setup: doctor `D1`, now = Nov 22, 2026 12:00.
- `B1`: احمد, examination, Nov 22 18:00.
- `B2`: أسامة, follow-up, Nov 23 17:00.
- `B3`: كريم, examination, Nov 21 (past).
- `B4`: عبدالله, examination, Nov 24, cancelled.

| # | Request | Expected |
|---|---|---|
| 1 | `D1`: `GET scheduled` | `B1` then `B2` (`B2` has `type` `freeFollowUpConsultation`) |
| 2 | `D1`: `GET scheduled?search=أسامة` | `B2` only |
| 3 | Doctor with no upcoming bookings | 200, `data` `[]` |
| 4 | Another doctor: `GET scheduled` | None of `D1`'s bookings |

---

## 2. Statistics (إحصائيات)

**Screen:** Doctor app → home → quick action **إحصائيات**. The doctor picks a month and a year, taps **عرض**, and sees 11 numbers for that month. The screen opens on the current month and loads it right away.

**Status:** done on backend and mobile.

### Endpoint: `GET /api/DoctorHome/statistics?month={1-12}&year={yyyy}`

- **Auth:** the doctor's bearer token, the same as the other `DoctorHome` endpoints.
- **`month`:** 1 to 12. **`year`:** four digits. Both are required.
- **Time zone:** count everything by the booking's start time in Egypt time (`Africa/Cairo`), so a booking at 00:30 on the 1st belongs to the new month.
- A month with no activity returns 200 with every number set to `0`.

```json
{
  "success": true,
  "message": "Statistics fetched successfully",
  "data": {
    "consultationsValue": 245800,
    "currency": "EGP",
    "totalBookings": 1562,
    "paidConsultations": 1248,
    "followUps": 486,
    "followUpRatio": 31.1,
    "repeatPatientsWithoutFollowUp": 126,
    "repeatPatientRatio": 8.2,
    "consultationDays": 22,
    "consultationHours": 36,
    "averageConsultationMinutes": 18,
    "unexaminedWaitingPatients": 152
  }
}
```

Every field is for the requested month only, and for the calling doctor only.

| Field | Card | Type | How to calculate it |
|---|---|---|---|
| `consultationsValue` | قيمة الكشوفات | number | Total amount patients paid for **paid examinations** (`onlineExamination` bookings that were paid). Free follow-ups add nothing. Refunded bookings are not counted. |
| `currency` | (after the value) | string | Currency of `consultationsValue`, e.g. `"EGP"`. |
| `totalBookings` | عدد الحجوزات الاجمالية | int | Every booking in the month, of any type and any status except cancelled. |
| `paidConsultations` | عدد الكشوفات المدفوعة | int | Paid `onlineExamination` bookings, not refunded. |
| `followUps` | عدد المتابعات | int | `freeFollowUpConsultation` bookings, not cancelled. |
| `followUpRatio` | نسبة المتابعات للكشوفات | number | `followUps ÷ paidConsultations × 100`, rounded to 1 decimal. `0` when `paidConsultations` is 0. |
| `repeatPatientsWithoutFollowUp` | عدد المرضى المكررين بدون المتابعات | int | Patients with **2 or more paid examinations** with this doctor in the month. Follow-ups don't count toward the 2. Count each patient once. |
| `repeatPatientRatio` | نسبة المرضى المكررين لإجمالي المرضى | number | `repeatPatientsWithoutFollowUp ÷ distinct patients with any booking in the month × 100`, rounded to 1 decimal. `0` when there are no patients. |
| `consultationDays` | عدد أيام الكشوفات | int | Number of distinct days in the month on which the doctor completed at least one session (examination or follow-up). |
| `consultationHours` | عدد ساعات الكشوفات | number | Total time of the completed sessions in the month, in hours, rounded to 1 decimal. A session's time is from the doctor starting the meeting to the doctor ending it. |
| `averageConsultationMinutes` | متوسط مدة الكشف | number | Total session time ÷ number of completed sessions, in minutes, rounded to a whole number. `0` when there are none. |
| `unexaminedWaitingPatients` | عدد مرضى الانتظار الذين لم يتم الكشف عليهم | int | Patients who joined the waiting list during the month and were never seen: rejected, or never accepted before the day ended. |

> **Please confirm or correct:** the formulas above are our reading of the card titles. Tell us before building if the business meant something else, for example whether **عدد المرضى المكررين** should also count follow-ups, or whether **نسبة المتابعات** should divide by total bookings instead of paid examinations.

**Errors:**

| Case | Result |
|---|---|
| `month` missing or outside 1–12, or `year` missing or not 4 digits | **400** with the usual error body |

### Test cases
Setup: doctor `D1`, November 2026.
- Patient `P1`: two paid examinations (500 EGP each) on Nov 3 and Nov 20, plus one follow-up on Nov 10.
- Patient `P2`: one paid examination (500 EGP) on Nov 3, refunded.
- Patient `P3`: joined the waiting list on Nov 5 and was rejected.
- Sessions completed: Nov 3 (30 min), Nov 10 (15 min), Nov 20 (45 min).

| # | Request | Expected |
|---|---|---|
| 1 | `D1`: `GET statistics?month=11&year=2026` | `consultationsValue` 1000, `totalBookings` 4, `paidConsultations` 2, `followUps` 1, `followUpRatio` 50, `repeatPatientsWithoutFollowUp` 1, `repeatPatientRatio` 50 (1 of `P1`/`P2`), `consultationDays` 3, `consultationHours` 1.5, `averageConsultationMinutes` 30, `unexaminedWaitingPatients` 1 |
| 2 | `D1`: `GET statistics?month=10&year=2026` (no activity) | 200, every number `0` |
| 3 | `D1`: `GET statistics?month=13&year=2026` | 400 |
| 4 | Another doctor: `GET statistics?month=11&year=2026` | Only that doctor's numbers, none of `D1`'s |

---

## 3. Account statement (كشوف الحساب)

**Screen:** Doctor app → home → quick action **كشوف الحساب**. The doctor picks a year and a month (no "show" button: picking loads right away) and sees four totals and a table of that month's bookings. The screen opens on the current month. A download button exports the loaded month as a PDF on the device (no backend work for the PDF).

**Status:** done on backend and mobile.

### Endpoint: `GET /api/DoctorHome/account-statement?month={1-12}&year={yyyy}`

- **Auth:** the doctor's bearer token, the same as the other `DoctorHome` endpoints.
- **`month`:** 1 to 12. **`year`:** four digits. Both are required.
- **Time zone:** group bookings by their start time in Egypt time (`Africa/Cairo`), the same as section 2.
- A month with no bookings returns 200 with every total `0` and `bookings: []`.

```json
{
  "success": true,
  "message": "Account statement fetched successfully",
  "data": {
    "doctorName": "أحمد محمود",
    "currency": "EGP",
    "bookingsCount": 8,
    "bookingsValue": 3950,
    "transferredAmount": 2850,
    "dueAmount": 1100,
    "bookings": [
      {
        "bookingId": "6745f0c2a1b2c3d4e5f60718",
        "date": "2026-11-18T16:00:00Z",
        "patientName": "محمد علي",
        "consultationFee": 500,
        "transferredAmount": 500,
        "dueAmount": 0,
        "paymentMethod": "bank"
      },
      {
        "bookingId": "6745f0c2a1b2c3d4e5f60719",
        "date": "2026-11-15T14:30:00Z",
        "patientName": "خالد حسن",
        "consultationFee": 600,
        "transferredAmount": 0,
        "dueAmount": 600,
        "paymentMethod": "wallet"
      }
    ]
  }
}
```

Everything is for the requested month only, and for the calling doctor only.

| Field | Shown as | Type | Meaning |
|---|---|---|---|
| `doctorName` | under the title, as "د. …" | string | The calling doctor's name, without the `د.` prefix. |
| `currency` | "ج.م" under each amount | string | Currency of every amount, e.g. `"EGP"`. |
| `bookingsCount` | عدد الحجوزات | int | Number of rows in `bookings`. |
| `bookingsValue` | قيمة الحجوزات | number | Sum of `consultationFee` over `bookings`. |
| `transferredAmount` | المحول على الحساب | number | Sum of `transferredAmount` over `bookings`. |
| `dueAmount` | المستحق | number | Sum of `dueAmount` over `bookings`. |
| `bookings` | تفاصيل الحجوزات | array | One row per **paid** booking (paid `onlineExamination`, not refunded, not cancelled). Free follow-ups are left out because they carry no money. Newest first. |
| `bookings[].bookingId` | — | string | The booking's id. |
| `bookings[].date` | التاريخ ("18/11") | ISO 8601 UTC | The booking's start time. |
| `bookings[].patientName` | اسم المريض | string | The patient's full name. |
| `bookings[].consultationFee` | قيمة الكشف | number | What the patient paid for this booking. |
| `bookings[].transferredAmount` | المحول على الحساب | number | The part of this booking already paid out to the doctor's bank account. |
| `bookings[].dueAmount` | المستحق (highlighted when > 0) | number | The part of this booking still owed to the doctor. |
| `bookings[].paymentMethod` | وسيلة السداد | string | One of `"bank"`, `"instapay"`, `"wallet"` (lowercase). Anything else shows as "-". |

> **Please confirm or correct:** in the design, `transferredAmount + dueAmount = consultationFee` on every row, so we read them as "already paid out to the doctor" and "not paid out yet". If the platform takes a commission, tell us whether these two amounts are before or after it, and whether you'd rather send a separate `commission` field.

**Errors:**

| Case | Result |
|---|---|
| `month` missing or outside 1–12, or `year` missing or not 4 digits | **400** with the usual error body |

### Test cases
Setup: doctor `D1`, November 2026.
- `P1`: paid examination, 500 EGP by bank card on Nov 18, already paid out to `D1`.
- `P2`: paid examination, 600 EGP by wallet on Nov 15, not paid out yet.
- `P3`: free follow-up on Nov 12.
- `P4`: paid examination, 400 EGP on Nov 10, refunded.

| # | Request | Expected |
|---|---|---|
| 1 | `D1`: `GET account-statement?month=11&year=2026` | `bookingsCount` 2, `bookingsValue` 1100, `transferredAmount` 500, `dueAmount` 600; `bookings` = `P1` (Nov 18, `bank`, 500/500/0) then `P2` (Nov 15, `wallet`, 600/0/600) |
| 2 | `D1`: `GET account-statement?month=10&year=2026` (no activity) | 200, totals `0`, `bookings` `[]` |
| 3 | `D1`: `GET account-statement?month=0&year=2026` | 400 |
| 4 | Another doctor: `GET account-statement?month=11&year=2026` | Only that doctor's bookings, none of `D1`'s |
