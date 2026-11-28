# Doctor app UI updates: backend requests

This file collects the backend changes needed for the current round of doctor-app UI updates. Each numbered section is one feature. New features are added as new sections at the end.

| # | Feature | Backend work | Status |
|---|---|---|---|
| 1 | [Previous prescriptions on the call screen](#1-previous-prescriptions-on-the-call-screen) | 1 new endpoint | Done (backend + mobile) |
| 2 | [Patient files (ملفات المرضى)](#2-patient-files-ملفات-المرضى) | 3 new endpoints | Done (backend + mobile) |
| 3 | [Statistics (إحصائيات)](#3-statistics-إحصائيات) | 1 new endpoint | Done (backend + mobile) |
| 4 | [Account statement (كشوف الحساب)](#4-account-statement-كشوف-الحساب) | 1 new endpoint | Done (backend + mobile) |
| 5 | [Scheduled bookings (الحجوزات المجدولة)](#5-scheduled-bookings-الحجوزات-المجدولة) | 1 new endpoint | Done on backend (not verified with real data yet) |
| 6 | [Patient photo on the prescription screens](#6-patient-photo-on-the-prescription-screens) | 1 new field on 3 existing endpoints | Done (backend + mobile) |
| 7 | [Patient joins only when the doctor is in the room](#7-patient-joins-only-when-the-doctor-is-in-the-room) | 1 new endpoint + 1 new field | Done on backend, mobile done (needs testing) |

---

## 1. Previous prescriptions on the call screen

**Screen:** Doctor app → video call screen → new tile **الروشتات القديمة**.
The old **الروشتة** tile is renamed **كتابة الروشتة**. It still uses `GET`/`PUT /DoctorBookings/bookings/prescription`, and nothing about it changes.

When the doctor taps **الروشتات القديمة**, the app opens **روشتات المريض**:
- A patient card: name, age and country.
- One row per prescription **this doctor** wrote for **this patient** in **earlier bookings**. Each row shows the date and the diagnosis, plus a **عرض الروشتة** button.
- **عرض الروشتة** opens **نسخة الروشتة**, which shows that prescription's page images (the same images saved by `PUT /DoctorBookings/bookings/prescription`). The doctor can share them from there.

**Status:** done on backend and mobile.

One new endpoint is needed.

### Endpoint: `GET /api/DoctorBookings/bookings/previous-prescriptions?bookingId={id}`

- **Auth:** the doctor's bearer token, the same as `patient-access` and `prescription`. If the request carries an `Active-Medical-Profile` header, ignore it.
- **`bookingId`:** the booking of the current call. The backend resolves the patient from it, so the app does not send a `patientId`.

**What to return:** prescriptions saved through `PUT /DoctorBookings/bookings/prescription` where:
- the booking belongs to the **calling doctor**, and
- the booking's patient is the **same patient** as the booking in `bookingId`, and
- the booking is **not** `bookingId` itself (the current one opens from **كتابة الروشتة**).

Order them by booking date, newest first. Return all of them; there is no paging.

**200:**
```json
{
  "success": true,
  "message": "Previous prescriptions fetched successfully",
  "data": {
    "patient": {
      "name": "سارة علي حسن",
      "age": 32,
      "country": "السعودية"
    },
    "prescriptions": [
      {
        "bookingId": "b_101",
        "date": "2026-11-10",
        "diagnosis": "التهاب الجيوب الأنفية",
        "images": ["https://.../page1.png", "https://.../page2.png"]
      },
      {
        "bookingId": "b_087",
        "date": "2026-07-15",
        "diagnosis": "",
        "images": ["https://.../page1.png"]
      }
    ]
  }
}
```

| Field | Type | Notes |
|---|---|---|
| `patient.name` | string | The patient's full name. |
| `patient.age` | int or `null` | Age in whole years today. `null` if the patient has no birth date. |
| `patient.country` | string | Arabic country name. `""` if unknown. |
| `prescriptions` | array | Newest first. Send `[]` when there are none, never `null`. The app then shows "لا توجد روشتات سابقة لهذا المريض". |
| `prescriptions[].bookingId` | string | The earlier booking's id. |
| `prescriptions[].date` | string | The **booking date**, `YYYY-MM-DD`. This is the same date printed on the prescription and used as the ticket's `preDescriptionDate`. |
| `prescriptions[].diagnosis` | string | `prescription.diagnosis` as saved. `""` when empty. |
| `prescriptions[].images` | array of strings | The saved page images in page order, page 1 first. These are the same images sent in the last `PUT`. Skip any prescription that has no images. |

**Errors.** Use the same shape and the same messages as the prescription endpoints:

| Check | Result if it fails |
|---|---|
| The booking in `bookingId` exists and belongs to the calling doctor | **403** `You are not authorized to access this patient's medical file` |
| The booking's data-access window is open (`now < accessExpiresAt`) | **403** `Patient medical file access has expired` |

The app opens this screen only during the call, so a 403 after the window ends is fine.

### Test cases
Setup: doctor `D1`, patient `P1`. `D1` saved prescriptions on `P1`'s earlier bookings `B1` (2026-03-20) and `B2` (2026-07-15). The current call is booking `B3`. Doctor `D2` also saved a prescription for `P1` on booking `B4`.

| # | Request | Expected |
|---|---|---|
| 1 | `D1`: `GET previous-prescriptions?bookingId=B3` | 200. `B2` then `B1`, each with its date, diagnosis and images. `B4` (another doctor) is not included. |
| 2 | `D1` saves a prescription on `B3`, then repeats #1 | Same as #1: the current booking `B3` is never included. |
| 3 | `D1` edits `B2`'s prescription, then repeats #1 | `B2` returns the new images and diagnosis. |
| 4 | `D1`, booking with a patient that has no earlier prescriptions | 200 with `prescriptions: []` and the patient filled in. |
| 5 | `D2`: `GET previous-prescriptions?bookingId=B3` | 403 `You are not authorized to access this patient's medical file` |
| 6 | `D1`: `GET` after `B3`'s `accessExpiresAt` | 403 `Patient medical file access has expired` |

---

## 2. Patient files (ملفات المرضى)

**Screen:** Doctor app → home → quick action **ملفات المرضى**. The screen has two tabs:

- **ملفات مفتوحة بالصلاحية** (open files): bookings whose patient-data access window is still open. Each row shows the patient's photo, name and age, the examination date, the booking status (**مجدول** / **منتهي**), and how much access time is left. The folder icon opens the patient's medical file, limited to the modules the patient allowed. It uses the existing `GET /DoctorBookings/bookings/patient-access?bookingId=`, so nothing changes there.
- **ملفات المرضى القدامى** (previous patients): every patient the doctor has examined at least once, one row per patient, even if that patient also has an open file. Each row shows the patient's photo, name, age and country, plus the date and type (**كشف** / **استشارة**) of their **last** booking with this doctor. **الروشتات** opens **روشتات المريض** with every prescription this doctor wrote for that patient. Tapping a prescription shows its page images (the same screens as section 1).

Both tabs have a name search and one filter: **حالة الكشف** on open files and **نوع الكشف** on previous patients.
- **Search runs on the backend.** 2a and 2b take an optional `search` query parameter. The app sends it after the doctor stops typing for half a second (debounced), so you get one request per pause, not one per letter.
- **Filters run in the app** on the list the endpoint returned. Both start on **الكل**, so the endpoints take no filter parameters.

**Status:** done on backend and mobile.

All three endpoints use the doctor's bearer token. If the request carries an `Active-Medical-Profile` header, ignore it. A patient's `profileImage` is `null` when there is no photo, the same as in `GET /DoctorBookings/bookings`.

### 2a. `GET /api/DoctorBookings/patient-files/open?search={text}`

Returns the calling doctor's bookings whose data-access window is open right now (`now < accessExpiresAt`). Include upcoming and finished bookings. Leave out cancelled bookings, and bookings where the patient allowed no modules. Order them by `accessExpiresAt`, soonest first.

**`search`** (optional): keep only rows whose patient name contains this text. See [Search rules](#search-rules-2a-and-2b). When it is missing or empty, return every row.

```json
{
  "success": true,
  "message": "Open patient files fetched successfully",
  "data": [
    {
      "bookingId": "b_201",
      "patient": { "name": "أحمد محمد علي", "profileImage": null, "age": 45 },
      "examinationDate": "2026-11-23T10:00:00+02:00",
      "status": "scheduled",
      "accessExpiresAt": "2026-11-26T10:00:00+02:00"
    }
  ]
}
```

| Field | Type | Notes |
|---|---|---|
| `bookingId` | string | Used with `patient-access` to open the medical file. |
| `patient.name` | string | |
| `patient.profileImage` | string or `null` | |
| `patient.age` | int or `null` | Age in whole years today. `null` if the patient has no birth date. |
| `examinationDate` | string | The booking's start time, ISO 8601 with an offset. |
| `status` | string | `scheduled`: the examination hasn't ended (**مجدول**). `completed`: it ended (**منتهي**). Use the same rule that moves a booking to `completedAppointments`. |
| `accessExpiresAt` | string | The end of the data-access window, ISO 8601 with an offset. It must match `patient-access`. The app shows the time left from it. |

Send `[]` when there are none, never `null`.

### 2b. `GET /api/DoctorBookings/patient-files/previous?search={text}`

Returns one row for each patient who has at least one **completed** booking with the calling doctor. Order them by `lastExaminationDate`, newest first.

**`search`** (optional): same as 2a.

```json
{
  "success": true,
  "message": "Previous patients fetched successfully",
  "data": [
    {
      "patientId": "p_77",
      "patient": {
        "name": "محمد محمود عبد الرحمن",
        "profileImage": "https://.../p77.jpg",
        "age": 38,
        "country": "مصر"
      },
      "lastExaminationDate": "2026-11-14T18:30:00+02:00",
      "lastType": "freeFollowUpConsultation"
    }
  ]
}
```

| Field | Type | Notes |
|---|---|---|
| `patientId` | string | Sent back to 2c. |
| `patient.name`, `patient.profileImage`, `patient.age` | | Same as 2a. |
| `patient.country` | string | Arabic country name. `""` if unknown. |
| `lastExaminationDate` | string | Start time of the patient's latest completed booking with this doctor, ISO 8601 with an offset. |
| `lastType` | string | That booking's `type`: `onlineExamination` (**كشف**) or `freeFollowUpConsultation` (**استشارة**). |

Send `[]` when there are none, never `null`.

### Search rules (2a and 2b)
- Match a patient whose full name **contains** the text anywhere, not only at the start. For example, `محمد` matches both `محمد محمود` and `أحمد محمد علي`.
- Ignore case, and trim spaces at both ends of the text.
- Treat these Arabic letter variants as the same, so the doctor finds the patient however the name was typed: `أ` `إ` `آ` `ا`, then `ة` `ه`, then `ى` `ي`.
- A search with no matches returns 200 with `data: []`, not 404.
- Keep the same ordering as without a search.

### 2c. `GET /api/DoctorBookings/patient-files/prescriptions?patientId={id}`

Returns every prescription the calling doctor saved (through `PUT /DoctorBookings/bookings/prescription`) on any booking with this patient. Order them by booking date, newest first.

**The response is exactly the same shape as section 1** (`data.patient` with `name`, `age`, `country`, and `data.prescriptions[]` with `bookingId`, `date`, `diagnosis`, `images`). The only differences are:
- It is looked up by `patientId`, not `bookingId`.
- No booking is left out, because there is no current booking.
- **No access-window check.** These are the doctor's own prescriptions, and old patients' windows have usually ended.

| Check | Result if it fails |
|---|---|
| The patient has at least one booking with the calling doctor | **403** `You are not authorized to access this patient's medical file` |

### Test cases
Setup: doctor `D1`.
- Patient `P1`: completed booking `B1` (2026-10-01, `onlineExamination`), with a prescription. Completed booking `B2` (2026-11-14, `freeFollowUpConsultation`), with a prescription; its window is still open.
- Patient `P2`: upcoming booking `B3` with an open window.
- Patient `P3`: completed booking `B4` whose window ended.
- Doctor `D2` has a completed booking with `P4`.

| # | Request | Expected |
|---|---|---|
| 1 | `D1`: `GET patient-files/open` | `B2` (`completed`) and `B3` (`scheduled`), ordered by `accessExpiresAt`. `B1` and `B4` are not included (window ended). |
| 2 | `D1`: `GET patient-files/previous` | `P1` (last booking `B2`, `freeFollowUpConsultation`), then `P3`. `P2` is not included (no completed booking). `P4` is not included (another doctor). |
| 3 | `D1`: `GET patient-files/prescriptions?patientId=P1` | 200. `B2`'s prescription, then `B1`'s. |
| 4 | `D1`: same as #3 after every window has ended | Still 200 with both prescriptions. |
| 5 | `D1`: `GET patient-files/prescriptions?patientId=P4` | 403 `You are not authorized to access this patient's medical file` |
| 6 | A doctor with no bookings: `open` and `previous` | 200 with `data: []` |
| 7 | `D1`: `GET patient-files/previous?search=` followed by part of `P3`'s name | Only `P3` |
| 8 | `D1`: `GET patient-files/open?search=xyz` | 200 with `data: []` |

---

## 3. Statistics (إحصائيات)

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

## 4. Account statement (كشوف الحساب)

**Screen:** Doctor app → home → quick action **كشوف الحساب**. The doctor picks a year and a month (no "show" button: picking loads right away) and sees four totals and a table of that month's bookings. The screen opens on the current month. A download button exports the loaded month as a PDF on the device (no backend work for the PDF).

**Status:** done on backend and mobile.

### Endpoint: `GET /api/DoctorHome/account-statement?month={1-12}&year={yyyy}`

- **Auth:** the doctor's bearer token, the same as the other `DoctorHome` endpoints.
- **`month`:** 1 to 12. **`year`:** four digits. Both are required.
- **Time zone:** group bookings by their start time in Egypt time (`Africa/Cairo`), the same as section 3.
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

---

## 5. Scheduled bookings (الحجوزات المجدولة)

**Screen:** Doctor app → home → quick action **الحجوزات المجدولة**. The doctor sees their upcoming bookings grouped by day ("السبت 22 نوفمبر 2026"). Each row shows the patient's photo, name, age, **booking time**, country and booking type (كشف / استشارة). There is a search by patient name and a "نوع الكشف" filter (the filter runs on the phone, no backend work).

**Status:** done on backend and mobile.

### Endpoint: `GET /api/DoctorBookings/scheduled?search={text}`

- **Auth:** the doctor's bearer token, the same as the other `DoctorBookings` endpoints.
- **`search`:** optional. Same rules as section 2 (case-insensitive "contains" on the patient's name; empty or missing = everyone).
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
| `patient.country` | البلد | string | Arabic country name, the same as section 2b. |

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

## 6. Patient photo on the prescription screens

**Screens:** the patient card on two screens now shows the patient's photo in a circle. When there is no photo, it shows the first letter of the name.
- **كتابة الروشتة** (video call → كتابة الروشتة).
- **روشتات المريض**, opened from **الروشتات القديمة** on the call screen (section 1) and from **الروشتات** in **ملفات المرضى القدامى** (section 2c).

**Mobile status:** done. Until the fields are sent, the cards show the first letter.

Every new field is the patient's photo URL, the same one sent as `profileImage` in `GET /DoctorBookings/bookings` and the patient files endpoints. It is `null` when the patient has no photo. Nothing else in these endpoints changes.

### 6a. Add `patientProfileImage` to `GET /api/DoctorBookings/bookings/patient-access?bookingId={id}`

The app calls this when the call screen opens and takes `patientName` from it for the **كتابة الروشتة** card. Add the photo next to it.

```json
{
  "success": true,
  "data": {
    "patientId": "p_77",
    "patientName": "أشرف السيد أمين",
    "patientProfileImage": "https://.../p77.jpg",
    "accessExpiresAt": "2026-11-26T10:00:00+02:00",
    "modulePermissions": [ ... ]
  }
}
```

### 6b. Add `profileImage` to `data.patient` in sections 1 and 2c

Both endpoints below fill the **روشتات المريض** card from `data.patient`. Add `profileImage` to that object in both:
- `GET /api/DoctorBookings/bookings/previous-prescriptions?bookingId={id}` (section 1)
- `GET /api/DoctorBookings/patient-files/prescriptions?patientId={id}` (section 2c)

```json
"patient": {
  "name": "أشرف السيد أمين",
  "profileImage": "https://.../p77.jpg",
  "age": 51,
  "country": "مصر"
}
```

| Field | Endpoint | Type |
|---|---|---|
| `patientProfileImage` | `patient-access` | string or `null` |
| `patient.profileImage` | `previous-prescriptions`, `patient-files/prescriptions` | string or `null` |

### Test cases

| # | Request | Expected |
|---|---|---|
| 1 | `patient-access` for a booking whose patient has a photo | `patientProfileImage` is that photo's URL |
| 2 | `previous-prescriptions` and `patient-files/prescriptions` for that same patient | `data.patient.profileImage` is the same URL |
| 3 | The three requests for a patient with no photo | The photo field is `null` in all three |

---

## 7. Patient joins only when the doctor is in the room

**Screen:** Patient app → booking → **الكشف** (room screen). The **دخول إلى الكشف** button no longer depends on the appointment time. It is enabled only while the doctor is inside the Jitsi room, which lets the patient join early when the doctor starts early. While the doctor is not in, the card says the doctor is busy and the button turns on by itself when they join.

**Status:** done on backend. Mobile done, needs end-to-end testing.

### 7a. New: `POST /api/Video/presence?appointmentId={id}&state={joined|heartbeat|left}`

- Doctor only. The patient and participants get 403.
- `joined` and `heartbeat` set `lastDoctorPresenceAt = now`. `left` clears it.
- The doctor app sends `joined` when the doctor enters the Jitsi room, `heartbeat` every 20 seconds while inside, and `left` when they leave the room or close the call screen.

### 7b. New field `isDoctorInRoom` on every meeting response

Returned by `GET /api/Video?appointmentId=`, `POST create`, `POST start` and `POST end` (all use `ToMeetingResponse`). It is computed at request time: `true` only if `status == started` and the last `joined`/`heartbeat` was less than 45 seconds ago. If the doctor app crashes or loses connection, it turns `false` by itself.

The patient's room screen calls `GET /api/Video` every 10 seconds and enables the button while `isDoctorInRoom` is `true`. A 404 (the doctor hasn't created the meeting yet) counts as `false`.

### Test cases

| # | Steps | Expected `isDoctorInRoom` |
|---|---|---|
| 1 | Doctor calls `start`, then `presence?state=joined`; patient calls `GET /Video` | `true` |
| 2 | Doctor sends `left`; patient calls `GET` | `false`, status still `started` |
| 3 | Doctor sends `joined`, then nothing for 60 seconds; patient calls `GET` | `false` |
| 4 | Doctor sends `heartbeat` every 20 seconds for 2 minutes; patient calls `GET` | `true` the whole time |
| 5 | Doctor calls `end`; patient calls `GET` | `false`, status `ended` |
| 6 | Patient calls `POST /presence` | 403 |
