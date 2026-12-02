import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:we_care/features/doctor_patient_chat/doctor_patient_chat_api_constants.dart';

part 'doctor_patient_chat_services.g.dart';

@RestApi(baseUrl: DoctorPatientChatApiConstants.baseUrl)
abstract class DoctorPatientChatServices {
  factory DoctorPatientChatServices(Dio dio, {String baseUrl}) =
      _DoctorPatientChatServices;

  @GET(DoctorPatientChatApiConstants.conversations)
  Future<dynamic> getConversations(
    @Query("search") String? search,
    @Query("page") int page,
    @Query("limit") int limit,
  );

  @POST(DoctorPatientChatApiConstants.conversations)
  Future<dynamic> openConversation(
    @Body() Map<String, dynamic> requestBody,
  );

  @GET(DoctorPatientChatApiConstants.conversationMessages)
  Future<dynamic> getMessages(
    @Path("id") String conversationId,
    @Query("before") String? before,
    @Query("limit") int limit,
  );

  @POST(DoctorPatientChatApiConstants.conversationMessages)
  Future<dynamic> sendMessage(
    @Path("id") String conversationId,
    @Body() Map<String, dynamic> requestBody,
  );

  @PUT(DoctorPatientChatApiConstants.markConversationRead)
  Future<dynamic> markConversationRead(
    @Path("id") String conversationId,
  );

  @GET(DoctorPatientChatApiConstants.unreadCount)
  Future<dynamic> getUnreadCount();
}
