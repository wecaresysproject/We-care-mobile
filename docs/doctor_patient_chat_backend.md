# Doctor ⇄ Patient chat: backend contract

Text chat between a patient and a doctor they have examined with. There is **one conversation per (doctor, patient) pair**, no matter how many bookings they have.

**Status (Dec 1, 2026): everything is done and tested.**
- **REST §1–§6:** done on backend and mobile. Every endpoint was tested against the server with a patient and a doctor token and matches this contract.
- **SignalR hub:** done. Tested on the server with the patient and doctor connected at the same time, with a raw WebSocket client and with the app's `signalr_netcore` client. All 4 events reach the right side with the right `isMine`, `unreadCount` and `totalUnreadCount`. Connecting without a token returns 401.

**Screens:**
- **Patient app → طبيبك أونلاين → السجل السابق.** Each completed booking card has a **تواصل مع الطبيب عبر الرسائل** link that opens the chat with that booking's doctor.
- **Patient app → المحادثات (my conversations).** Opened from a messages icon in the home app bar, next to the bell. Lists every doctor the patient has messaged, with an unread badge per row.
- **Doctor app → home → رسائل المرضى (المحادثات).** Lists the patients who have messaged the doctor: photo, name, age, country, **آخر كشف** date and an unread badge. There is a search by patient name.
- **Chat screen (both sides).** Message bubbles grouped by day, send time, ✓ / ✓✓ ticks on the sender's own messages, and a text box. Text only.

**Postponed to a later phase:** FCM push notifications for new messages. This phase covers only the REST endpoints and the SignalR hub, so messages arrive live only while the app is open.

**Out of scope:** attachments, images, voice, editing, deleting messages or conversations, typing indicators, online presence.

---

## Summary

| # | Flow | Endpoint | Who |
|---|---|---|---|
| 1 | [Conversations list](#1-conversations-list) | `GET /api/DoctorPatientChat/conversations?search=&page=&limit=` | Patient, doctor |
| 2 | [Open or create a conversation](#2-open-or-create-a-conversation) | `POST /api/DoctorPatientChat/conversations` | Patient only |
| 3 | [Message history](#3-message-history) | `GET /api/DoctorPatientChat/conversations/{id}/messages?before=&limit=` | Patient, doctor |
| 4 | [Send a message](#4-send-a-message) | `POST /api/DoctorPatientChat/conversations/{id}/messages` | Patient, doctor |
| 5 | [Mark as read](#5-mark-as-read) | `PUT /api/DoctorPatientChat/conversations/{id}/read` | Patient, doctor |
| 6 | [Total unread count](#6-total-unread-count) | `GET /api/DoctorPatientChat/unread-count` | Patient, doctor |
| — | [SignalR hub](#signalr-hub) | `/hubs/doctor-patient-chat` | Patient, doctor |

**Common to all endpoints:**
- **Auth:** the caller's bearer token. The server knows from the token whether the caller is a doctor or a patient, so there is one set of endpoints for both.
- **Care mode is ignored.** Chat always belongs to the account that owns the token. Ignore the `Active-Medical-Profile` header on these endpoints. Mobile hides chat while care mode is on.
- **Response:** the usual `{ "success", "message", "data" }` envelope. Errors use the usual `{ "success": false, "errors": [...] }` body, and the app shows `errors[0]`.
- **Keys:** `camelCase`. **Ids:** strings. **Times:** ISO 8601 UTC with `Z`, for example `2026-11-20T09:15:00Z`. The phone converts them to device time.
- **Empty results:** 200 with an empty list, never 404.

---

## Who can chat with whom

- **Only the patient starts a conversation.** A patient can open a conversation (§2) with a doctor when they have **at least one completed booking together** (status completed, either an examination or a free follow-up).
- **The doctor only replies.** A doctor cannot open a conversation. They see a patient on their list (§1) only after that patient has sent at least one message, and then both sides can send freely.
- Once the pair is eligible, it stays eligible. There is no time limit after the booking.

---

## Shared models

### `ChatPeer`: the other participant

| Field | Type | Meaning |
|---|---|---|
| `id` | string | The **doctor id** when the caller is a patient (the same id as `GET /OnlineDoctor/profile?doctorId=`). The **patient id** when the caller is a doctor (the same `patientId` as `GET /DoctorBookings/patient-files/previous`). |
| `type` | string | `"doctor"` or `"patient"`. A raw enum value, never a display label. |
| `name` | string | Full name. |
| `profileImage` | string or null | Absolute URL. Null or empty means no photo. |
| `specialty` | string or null | The doctor's specialty in Arabic, for example `"استشاري أمراض الباطنة"`. Doctors only, null for patients. |
| `age` | int or null | In years. Patients only. Null for doctors and when there is no birth date. |
| `country` | string or null | Arabic country name, the same as the patient files endpoints. Patients only. |

### `ConversationListItem`: one row of the list

| Field | Type | Meaning |
|---|---|---|
| `conversationId` | string | The conversation id. |
| `peer` | `ChatPeer` | The other participant. |
| `lastExaminationDate` | ISO 8601 or null | Start time of the latest **completed** booking between the two. Shown as "آخر كشف". Null when there is none, and the app then hides that line. |
| `lastMessagePreview` | string or null | Text of the latest message. Null when there are no messages. |
| `lastMessageAt` | ISO 8601 or null | Time of the latest message. Null when there are no messages. |
| `lastMessageIsMine` | bool | `true` when the caller sent the latest message. `false` when there are no messages. |
| `unreadCount` | int | Messages the **peer** sent that the **caller** has not read yet. |

### `ChatMessage`

| Field | Type | Meaning |
|---|---|---|
| `id` | string | Server-assigned id. |
| `clientMessageId` | string or null | The id the sender's phone generated (see §4), echoed back. Null on messages the peer sent. |
| `conversationId` | string | The conversation this message belongs to. |
| `text` | string | The message body. |
| `createdAt` | ISO 8601 | When the server stored the message. |
| `isMine` | bool | `true` when the **caller** sent it. Worked out for each caller, not stored. See [How to broadcast](#how-to-broadcast-this-decides-whether-ismine-is-correct). |
| `isRead` | bool | Only meaningful when `isMine` is `true`: whether the peer has read it (✓✓). Send `false` on the peer's messages. |

---

## 1. Conversations list

```
GET /api/DoctorPatientChat/conversations?search={text}&page={page}&limit={limit}
```

| Param | Required | Default | Meaning |
|---|---|---|---|
| `search` | No | — | Case-insensitive "contains" on `peer.name`. Empty or missing means everyone. |
| `page` | No | `1` | 1-based page number. |
| `limit` | No | `20` | Page size. |

**What each side gets:** only conversations that have **at least one message**.
- **Patient:** the doctors they have messaged.
- **Doctor:** the patients who have messaged them. A patient does **not** appear just because they had a booking with this doctor.

**Order:** `lastMessageAt`, newest first.

```json
{
  "success": true,
  "message": "Conversations fetched successfully",
  "data": {
    "items": [
      {
        "conversationId": "674a1c2e9b1d4f0012ab3401",
        "peer": {
          "id": "8812",
          "type": "patient",
          "name": "أحمد محمد",
          "profileImage": "https://.../photo.jpg",
          "specialty": null,
          "age": 42,
          "country": "مصر"
        },
        "lastExaminationDate": "2026-11-20T16:00:00Z",
        "lastMessagePreview": "لا، فقط تعب عام.",
        "lastMessageAt": "2026-11-20T07:27:00Z",
        "lastMessageIsMine": false,
        "unreadCount": 3
      }
    ],
    "page": 1,
    "hasMore": false
  }
}
```

---

## 2. Open or create a conversation

The patient taps **تواصل مع الطبيب عبر الرسائل** on a booking card in السجل السابق. **Patients only.**

```
POST /api/DoctorPatientChat/conversations
```

```json
{ "participantId": "3" }
```

- `participantId` is the **doctor id**: the `doctor.id` that `GET /PatientBooking/bookings/history` already returns on each booking.
- **Idempotent.** It returns the existing conversation when there is one, and creates one otherwise. Return **200 in both cases**, never 409. Calling it twice must never create two conversations for the same pair.
- Creating the conversation does **not** send a message. A new conversation appears on neither list (§1) until it has a message.

Returns a `ConversationListItem`:

```json
{
  "success": true,
  "message": "OK",
  "data": {
    "conversationId": "674a1c2e9b1d4f0012ab3401",
    "peer": {
      "id": "3",
      "type": "doctor",
      "name": "أشرف أحمد أمين",
      "profileImage": "https://.../doctor.jpg",
      "specialty": "كبد وجهاز هضمي - أمراض الكبد",
      "age": null,
      "country": null
    },
    "lastExaminationDate": "2026-11-24T17:40:00Z",
    "lastMessagePreview": null,
    "lastMessageAt": null,
    "lastMessageIsMine": false,
    "unreadCount": 0
  }
}
```

| Scenario | HTTP | Example `errors[0]` |
|---|---|---|
| `participantId` missing | 422 | `المستخدم مطلوب.` |
| No such doctor or patient | 404 | `هذا المستخدم غير موجود.` |
| No completed booking together | 403 | `لا يمكنك مراسلة هذا الطبيب قبل إتمام كشف معه.` |
| Caller is a doctor | 403 | `بدء المحادثة متاح للمريض فقط.` |

---

## 3. Message history

The chat opens on the newest message, and scrolling up loads older ones.

```
GET /api/DoctorPatientChat/conversations/{id}/messages?before={messageId}&limit={limit}
```

| Param | In | Required | Default | Meaning |
|---|---|---|---|---|
| `id` | path | Yes | — | Conversation id. |
| `before` | query | No | — | Return messages **older than** this message id. Missing returns the newest page. |
| `limit` | query | No | `30` | Page size. |

- Messages within a page are **oldest first**.
- `hasMore` is `true` when there are older messages.
- Reading the history does **not** mark messages as read. The app calls §5 for that.

```json
{
  "success": true,
  "message": "OK",
  "data": {
    "messages": [
      {
        "id": "674a1d009b1d4f0012ab3410",
        "clientMessageId": null,
        "conversationId": "674a1c2e9b1d4f0012ab3401",
        "text": "دكتور، أشعر ببعض التعب منذ يومين، هل هذا طبيعي؟",
        "createdAt": "2026-11-20T07:15:00Z",
        "isMine": false,
        "isRead": false
      },
      {
        "id": "674a1d4a9b1d4f0012ab3411",
        "clientMessageId": "b3f1c8e2-4a77-4f0e-9c1d-2a5e8d0b7431",
        "conversationId": "674a1c2e9b1d4f0012ab3401",
        "text": "هل يمكنك توضيح طبيعة التعب ومتى بدأ؟",
        "createdAt": "2026-11-20T07:20:00Z",
        "isMine": true,
        "isRead": true
      }
    ],
    "hasMore": false
  }
}
```

| Scenario | HTTP | Example `errors[0]` |
|---|---|---|
| Caller is not in this conversation | 403 | `غير مسموح لك بعرض هذه المحادثة.` |
| Conversation not found | 404 | `المحادثة غير موجودة.` |

---

## 4. Send a message

1. The phone generates a UUID (`clientMessageId`), shows the message right away with a pending state, and posts it.
2. The server stores the message and returns it.
3. The phone replaces its pending copy with the returned message, matching on `clientMessageId`.
4. The server sends the hub events (see [SignalR hub](#signalr-hub)).

```
POST /api/DoctorPatientChat/conversations/{id}/messages
```

```json
{
  "clientMessageId": "b3f1c8e2-4a77-4f0e-9c1d-2a5e8d0b7431",
  "text": "هل يمكنك توضيح طبيعة التعب ومتى بدأ؟"
}
```

- `clientMessageId`: required, a UUID string.
- `text`: required. Trim it; it must not be empty afterwards. Maximum **2000** characters.
- **Idempotent on `clientMessageId`.** When the phone retries after a timeout, the server can get the same `clientMessageId` twice in one conversation. Return the **existing** message with 200. Do not create a duplicate and do not return an error.

Returns **201** with the stored `ChatMessage` (`isMine: true`, `isRead: false`, `clientMessageId` echoed back). A repeated `clientMessageId` returns **200** with the stored message.

| Scenario | HTTP | Example `errors[0]` |
|---|---|---|
| Empty `text` | 422 | `لا يمكن إرسال رسالة فارغة.` |
| `text` over 2000 characters | 422 | `الرسالة طويلة جدًا.` |
| Caller is not in this conversation | 403 | `غير مسموح لك بالإرسال في هذه المحادثة.` |
| Conversation not found | 404 | `المحادثة غير موجودة.` |
| Too many messages too fast | 429 | `أنت ترسل الرسائل بسرعة كبيرة.` |

---

## 5. Mark as read

The phone calls this when the chat screen opens, and again whenever a new message from the peer arrives while the chat is open.

```
PUT /api/DoctorPatientChat/conversations/{id}/read
```

No body. Marks **every message the peer sent** in this conversation as read by the caller. Calling it again changes nothing and still returns 200.

```json
{ "success": true, "message": "OK", "data": null }
```

When at least one message actually changed to read, the server also sends:
- `MessagesRead` to the **peer**, so their ✓ turns into ✓✓.
- `ConversationUpdated` (with `unreadCount: 0`) and `UnreadCountChanged` to the **caller**, so the caller's other devices update too.

Errors: the same 403 and 404 as §3.

---

## 6. Total unread count

Used for the unread badge on the entry points: the patient's home screen and the doctor's **رسائل المرضى** tile.

```
GET /api/DoctorPatientChat/unread-count
```

```json
{ "success": true, "message": "OK", "data": { "totalUnreadCount": 7 } }
```

`totalUnreadCount` is the sum of `unreadCount` over all of the caller's conversations.

---

## SignalR hub

**Hub URL:** `http://147.93.57.70/hubs/doctor-patient-chat`, on the same host as the REST API.

Please make this a **new hub**. Do not reuse the support hub `/hubs/chat`: that hub uses a `SendMessage` target in both directions with a different payload, and mixing the two would confuse both features.

The phone uses `signalr_netcore`, a standard ASP.NET Core SignalR client: negotiate, JSON protocol, keep-alive and automatic reconnect. A plain SignalR hub is all that is needed.

### Authentication
The phone sends the JWT on the `access_token` query parameter, because a WebSocket upgrade request cannot carry headers. Configure `JwtBearerEvents.OnMessageReceived` to read it for paths that start with `/hubs/`. Without that, every connection is anonymous.

### Server → client events
All events are one-way. The phone never invokes anything on the hub; it sends through §4.

| Event | Argument | Sent to | When |
|---|---|---|---|
| `MessageCreated` | `ChatMessage` | Sender and recipient | A message was stored (§4). |
| `ConversationUpdated` | `ConversationListItem` | Sender and recipient | Last message or unread count changed (§4, §5). |
| `MessagesRead` | `{ "conversationId": "...", "readAt": "2026-11-20T07:30:00Z" }` | The other participant | The reader called §5 and at least one message changed. The phone marks all of its own messages in that conversation with `createdAt <= readAt` as read. |
| `UnreadCountChanged` | `{ "totalUnreadCount": 7 }` | The user whose total changed | After §4 (recipient) and §5 (reader). |

The `ChatMessage` and `ConversationListItem` payloads are **exactly** the models above, from the point of view of the user who receives them.

### How to broadcast: this decides whether `isMine` is correct
Send to each participant **separately** with `Clients.User(...)`. Each side gets its own `isMine`, `peer` and `unreadCount`:

```csharp
await Clients.User(senderUserId).SendAsync("MessageCreated", message with { IsMine = true });
await Clients.User(recipientUserId).SendAsync("MessageCreated", message with { IsMine = false });
```

- **Do not use `Clients.Group(...)` or `Clients.All`.** One identical payload makes `isMine` wrong for one of the two sides, so every message shows on the wrong side of the screen.
- **`Clients.User()` needs the right `IUserIdProvider`.** `ChatPeer.id` is a doctor id or a patient id, which can differ from the account's user id in the JWT. Map each to the **account user id that the hub connection is authenticated as**. Otherwise `Clients.User()` silently delivers to nobody.
- Do not target connection ids. `Clients.User()` reaches every device the user is signed in on.

### Reliability
REST is the source of truth, and the hub only makes updates arrive faster. The server does not need to buffer or replay events. After a reconnect, the phone fetches the list and the open chat again.

---

## Test cases

Setup: doctor `D1`, patients `P1`, `P2` and `P3`. `P1` and `P3` have a completed booking with `D1`. `P2` has only an upcoming booking with `D1`.

| # | Request | Expected |
|---|---|---|
| 1 | `P1`: `POST conversations {participantId: D1}` | 200 with a new `conversationId` |
| 2 | Repeat #1 | 200 with the **same** `conversationId` |
| 3 | `P2`: `POST conversations {participantId: D1}` | 403 |
| 4 | `P1`: `GET conversations` before any message | `data.items` is `[]` |
| 5 | `D1`: `GET conversations` before any message | `data.items` is `[]`. Neither `P1` nor `P3` appears. |
| 5b | `D1`: `POST conversations {participantId: P1}` | 403 |
| 6 | `P1` sends "مرحبا" | 201. `P1` gets `MessageCreated` with `isMine: true`, `D1` gets it with `isMine: false`. `D1` gets `UnreadCountChanged {1}`. |
| 7 | `P1` sends again with the same `clientMessageId` | 200 with the same message. Still one message in the history. |
| 8 | `D1`: `GET conversations` | Only the `P1` row, with `unreadCount` 1 and `lastMessagePreview` "مرحبا". No `P3`. |
| 9 | `D1`: `PUT conversations/{id}/read` | 200. `P1` gets `MessagesRead`. Then `P1`'s history shows `isRead: true` on "مرحبا". |
| 10 | `D1`: `GET conversations?search=أحمد` | Only patients whose name contains "أحمد" |
| 11 | `P2`: `GET conversations/{P1's id}/messages` | 403 |
| 12 | Send a request with an `Active-Medical-Profile` header | Ignored. The result is for the token owner. |

---

## Open items for backend

1. Confirm that the hub sends with **`Clients.User(...)` to each side**, never `Clients.Group(...)`.
2. Confirm that `IUserIdProvider` maps doctor ids and patient ids to the **account user id** the hub connection uses.
3. Confirm that `JwtBearerEvents.OnMessageReceived` reads `access_token` for `/hubs/doctor-patient-chat`.
4. Confirm the 2000-character limit and the rate limit for §4.
