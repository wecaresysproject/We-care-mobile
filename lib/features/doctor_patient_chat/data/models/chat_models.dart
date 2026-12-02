import 'package:equatable/equatable.dart';

/// موديلات شات الطبيب ⇄ المريض — نفس أشكال
/// `docs/doctor_patient_chat_backend.md` § Shared models، وهى نفسها اللى
/// بتيجى فى أحداث الـ hub فبتتقرى بنفس الكود.

DateTime? _instantOrNull(dynamic value) {
  final raw = value?.toString();
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw)?.toLocal();
}

String? _textOrNull(dynamic value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

enum ChatPeerType {
  doctor,
  patient;

  static ChatPeerType fromApi(String? value) =>
      value == 'doctor' ? ChatPeerType.doctor : ChatPeerType.patient;
}

/// الطرف التانى فى المحادثة.
class ChatPeerModel extends Equatable {
  const ChatPeerModel({
    required this.id,
    required this.type,
    required this.name,
    this.profileImage,
    this.specialty,
    this.age,
    this.country,
  });

  factory ChatPeerModel.fromJson(Map<String, dynamic> json) => ChatPeerModel(
        id: json['id']?.toString() ?? '',
        type: ChatPeerType.fromApi(json['type']?.toString()),
        name: json['name']?.toString().trim() ?? '',
        profileImage: _textOrNull(json['profileImage']),
        specialty: _textOrNull(json['specialty']),
        age: (json['age'] as num?)?.toInt(),
        country: _textOrNull(json['country']),
      );

  /// رقم الطبيب لو المستخدم مريض، ورقم المريض لو المستخدم طبيب.
  final String id;
  final ChatPeerType type;
  final String name;
  final String? profileImage;

  /// للطبيب بس.
  final String? specialty;

  /// للمريض بس.
  final int? age;
  final String? country;

  bool get isDoctor => type == ChatPeerType.doctor;

  /// "د. أحمد محمد" للطبيب، والاسم زى ما هو للمريض.
  String get displayName {
    if (name.isEmpty) return isDoctor ? "الطبيب" : "مريض";
    if (!isDoctor || name.startsWith("د")) return name;
    return "د. $name";
  }

  /// "42 سنة • مصر" — للمريض بس.
  String get ageAndCountryLabel => [
        if (age != null) "$age سنة",
        if (country != null) country!,
      ].join("  •  ");

  @override
  List<Object?> get props =>
      [id, type, name, profileImage, specialty, age, country];
}

/// صف واحد فى قايمة المحادثات.
class ChatConversationModel extends Equatable {
  const ChatConversationModel({
    required this.conversationId,
    required this.peer,
    this.lastExaminationDate,
    this.lastMessagePreview,
    this.lastMessageAt,
    this.lastMessageIsMine = false,
    this.unreadCount = 0,
  });

  factory ChatConversationModel.fromJson(Map<String, dynamic> json) =>
      ChatConversationModel(
        conversationId: json['conversationId']?.toString() ?? '',
        peer: ChatPeerModel.fromJson(
          json['peer'] as Map<String, dynamic>? ?? const {},
        ),
        lastExaminationDate: _instantOrNull(json['lastExaminationDate']),
        lastMessagePreview: _textOrNull(json['lastMessagePreview']),
        lastMessageAt: _instantOrNull(json['lastMessageAt']),
        lastMessageIsMine: json['lastMessageIsMine'] as bool? ?? false,
        unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
      );

  final String conversationId;
  final ChatPeerModel peer;
  final DateTime? lastExaminationDate;
  final String? lastMessagePreview;
  final DateTime? lastMessageAt;
  final bool lastMessageIsMine;
  final int unreadCount;

  ChatConversationModel copyWith({int? unreadCount}) => ChatConversationModel(
        conversationId: conversationId,
        peer: peer,
        lastExaminationDate: lastExaminationDate,
        lastMessagePreview: lastMessagePreview,
        lastMessageAt: lastMessageAt,
        lastMessageIsMine: lastMessageIsMine,
        unreadCount: unreadCount ?? this.unreadCount,
      );

  @override
  List<Object?> get props => [
        conversationId,
        peer,
        lastExaminationDate,
        lastMessagePreview,
        lastMessageAt,
        lastMessageIsMine,
        unreadCount,
      ];
}

/// حالة رسالة من رسايلى على الشاشة.
enum ChatMessageStatus {
  /// اتبعتت ولسه السيرفر مردش.
  sending,

  /// الإرسال فشل — الرسالة فاضلة وفيها زرار إعادة.
  failed,

  /// السيرفر خزنها (✓).
  sent,

  /// الطرف التانى قراها (✓✓).
  read,
}

class ChatMessageModel extends Equatable {
  const ChatMessageModel({
    required this.id,
    required this.conversationId,
    required this.text,
    required this.createdAt,
    required this.isMine,
    this.clientMessageId,
    this.isRead = false,
    this.isPending = false,
    this.isFailed = false,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) =>
      ChatMessageModel(
        id: json['id']?.toString() ?? '',
        clientMessageId: _textOrNull(json['clientMessageId']),
        conversationId: json['conversationId']?.toString() ?? '',
        text: json['text']?.toString() ?? '',
        createdAt: _instantOrNull(json['createdAt']) ?? DateTime.now(),
        isMine: json['isMine'] as bool? ?? false,
        isRead: json['isRead'] as bool? ?? false,
      );

  /// نسخة مؤقتة بتظهر فورًا لحد ما السيرفر يرد — بتتبدل بالرسالة المتخزنة
  /// بمطابقة [clientMessageId].
  factory ChatMessageModel.pending({
    required String clientMessageId,
    required String conversationId,
    required String text,
  }) =>
      ChatMessageModel(
        id: clientMessageId,
        clientMessageId: clientMessageId,
        conversationId: conversationId,
        text: text,
        createdAt: DateTime.now(),
        isMine: true,
        isPending: true,
      );

  /// رقم السيرفر — أو [clientMessageId] للنسخة المؤقتة.
  final String id;
  final String? clientMessageId;
  final String conversationId;
  final String text;
  final DateTime createdAt;
  final bool isMine;
  final bool isRead;

  /// حالات محلية مش جاية من السيرفر.
  final bool isPending;
  final bool isFailed;

  ChatMessageStatus get status {
    if (isFailed) return ChatMessageStatus.failed;
    if (isPending) return ChatMessageStatus.sending;
    return isRead ? ChatMessageStatus.read : ChatMessageStatus.sent;
  }

  ChatMessageModel copyWith({
    bool? isRead,
    bool? isPending,
    bool? isFailed,
  }) =>
      ChatMessageModel(
        id: id,
        clientMessageId: clientMessageId,
        conversationId: conversationId,
        text: text,
        createdAt: createdAt,
        isMine: isMine,
        isRead: isRead ?? this.isRead,
        isPending: isPending ?? this.isPending,
        isFailed: isFailed ?? this.isFailed,
      );

  @override
  List<Object?> get props => [
        id,
        clientMessageId,
        conversationId,
        text,
        createdAt,
        isMine,
        isRead,
        isPending,
        isFailed,
      ];
}

/// صفحة من قايمة المحادثات.
class ChatConversationsPage {
  const ChatConversationsPage({
    required this.items,
    required this.page,
    required this.hasMore,
  });

  factory ChatConversationsPage.fromJson(Map<String, dynamic> json) =>
      ChatConversationsPage(
        items: (json['items'] as List? ?? const [])
            .map((e) =>
                ChatConversationModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        page: (json['page'] as num?)?.toInt() ?? 1,
        hasMore: json['hasMore'] as bool? ?? false,
      );

  final List<ChatConversationModel> items;
  final int page;
  final bool hasMore;
}

/// صفحة من تاريخ الرسائل — الأقدم الأول جوه الصفحة.
class ChatMessagesPage {
  const ChatMessagesPage({required this.messages, required this.hasMore});

  factory ChatMessagesPage.fromJson(Map<String, dynamic> json) =>
      ChatMessagesPage(
        messages: (json['messages'] as List? ?? const [])
            .map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        hasMore: json['hasMore'] as bool? ?? false,
      );

  final List<ChatMessageModel> messages;

  /// فيه رسائل أقدم من الصفحة دى.
  final bool hasMore;
}

/// حدث `MessagesRead` — الطرف التانى قرا كل رسايلى لحد [readAt].
class ChatMessagesReadEvent {
  const ChatMessagesReadEvent({
    required this.conversationId,
    required this.readAt,
  });

  factory ChatMessagesReadEvent.fromJson(Map<String, dynamic> json) =>
      ChatMessagesReadEvent(
        conversationId: json['conversationId']?.toString() ?? '',
        readAt: _instantOrNull(json['readAt']) ?? DateTime.now(),
      );

  final String conversationId;
  final DateTime readAt;
}
