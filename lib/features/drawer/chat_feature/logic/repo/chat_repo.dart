import 'dart:io';

import 'package:delivery/core/Network/network.dart';
import 'package:delivery/core/Network/response_handler.dart';
import 'package:delivery/core/helpers/hive_helper.dart';
import 'package:delivery/features/drawer/chat_feature/logic/models/chat_list_model.dart';
import 'package:delivery/features/drawer/chat_feature/logic/models/messages_model.dart';
import 'package:delivery/features/drawer/chat_feature/logic/models/pagination_metadata.dart';

class ChatRepo{
  final NetworkService _networkService = NetworkService.instance;

  // get list of chats with pagination
  Future<ApiResponse> getChats({
    int page = 1,
    int limit = 10,
  }) async {
    final token = HiveHelper.getToken();
    final response = await _networkService.get(
      '${ApiEndpoints.listConversations}?page=$page&limit=$limit',
      headers: {
        'Accept': 'application/json',
        'Cache-Control': 'no-cache, no-store, must-revalidate',
        'Pragma': 'no-cache',
        'Expires': '0',
        'Authorization': 'Bearer $token',
        'lang': HiveHelper.getLanguage() ?? 'ar',
      },
    );
    if(response.statusCode==200||response.status){
      List<ChatList> chats = [];
      PaginationMetadata? pagination;
      
      if (response.data != null && response.data is List) {
        chats = (response.data as List)
            .map((item) => ChatList.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      
      // Parse pagination metadata if available
      // Note: The API response structure shows 'paginate' key
      final rawResponse = response.toJson();
      if (rawResponse.containsKey('paginate') && rawResponse['paginate'] != null) {
        pagination = PaginationMetadata.fromJson(rawResponse['paginate'] as Map<String, dynamic>);
      }
      
      return ApiResponse(
        status: true,
        message: response.message,
        data: {
          'chats': chats,
          'pagination': pagination,
        },
      );
    } else {
      return ApiResponse(
        status: false,
        message: response.message!,
        data: null,
      );
    }
  }


 // get list of messages with pagination
  Future<ApiResponse> getMessages({
    required String tripId,
    int page = 1,
    int limit = 10,
  }) async {
    final token = HiveHelper.getToken();

    final response = await _networkService.get(
      '${ApiEndpoints.getMessages}?tripId=$tripId&page=$page&limit=$limit&t=${DateTime.now().millisecondsSinceEpoch}',
      headers: {
        'Accept': 'application/json',
        'Cache-Control': 'no-cache, no-store, must-revalidate',
        'Pragma': 'no-cache',
        'Expires': '0',
        'Authorization': 'Bearer $token',
        'lang': HiveHelper.getLanguage() ?? 'ar',
      },
    );
    
    if(response.statusCode==200||response.status){
      List<ChatMessage> messages = [];
      PaginationMetadata? pagination;
      
      if (response.data != null && response.data is List) {
        messages = (response.data as List)
            .map((item) => ChatMessage.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      
      // Parse pagination from response.paginate
      if (response.paginate != null) {
        pagination = PaginationMetadata.fromJson(response.paginate!);
      } else {
      }
      
      return ApiResponse(
        status: true,
        message: response.message,
        data: {
          'messages': messages,
          'pagination': pagination,
        },
      );
    } else {
      return ApiResponse(
        status: false,
        message: response.message!,
        data: null,
      );
    }
  }

// send photo
Future<ApiResponse<dynamic>> sendFile({
  required String tripId,
  required File selectedFile,
  required bool isImage,
}) async {
  try {
    final token = HiveHelper.getToken();
    final data = isImage? {
      'tripId': tripId,
      'type': 'image',
    }: {
      'tripId': tripId,
      'type': 'record',
    };
    final response = await _networkService.uploadFile(
      ApiEndpoints.sendMedia,
      fileName: selectedFile.path
          .split('/')
          .last,
      selectedFile.path,
      fileFieldName: 'file',
      data: data,
      headers: {
        'Authorization': 'Bearer $token',
        'lang': HiveHelper.getLanguage() ?? 'ar',
      },
    );

    return ResponseHandler.handleResponse(response: response);
  } catch (e) {
    return ApiResponse(
      status: false,
      message: e.toString(),
    );
  }
}
}