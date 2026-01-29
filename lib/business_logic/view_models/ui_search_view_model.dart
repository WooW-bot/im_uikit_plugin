import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/data_services/conversation/conversation_services.dart';
import 'package:im_uikit_plugin/data_services/friendship/friendship_services.dart';
import 'package:im_uikit_plugin/data_services/group/group_services.dart';
import 'package:im_uikit_plugin/data_services/message/message_services.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';

enum KeywordListMatchType {
  IM_KEYWORD_LIST_MATCH_TYPE_OR,
  IM_KEYWORD_LIST_MATCH_TYPE_AND,
}

class UiSearchViewModel extends ChangeNotifier {
  final FriendshipServices _friendshipServices =
      serviceLocator<FriendshipServices>();
  final MessageService _messageService = serviceLocator<MessageService>();
  final ConversationService _conversationService =
      serviceLocator<ConversationService>();
  final GroupServices _groupServices = serviceLocator<GroupServices>();

  List<ImFriendInfoResult>? friendList = [];

  List<ImMessageSearchResultItem>? msgList = [];
  int msgPage = 0;
  int totalMsgCount = 0;

  int totalMsgInConversationCount = 0;
  List<ImMessage> currentMsgListForConversation = [];

  List<ImGroupInfo>? groupList = [];

  List<ImConversation?> conversationList = [];

  Future<List<ImConversation?>?> initConversationMsg() async {
    final conversationResult = await _conversationService.getConversationList(
      nextSeq: "0",
      count: 500,
    );
    final conversationListData = conversationResult?.conversationList;
    conversationList = conversationListData ?? [];
    notifyListeners();
    return conversationListData;
  }

  void initSearch() {
    friendList = [];
    msgList = [];
    groupList = [];
    totalMsgCount = 0;
    notifyListeners();
  }

  void searchFriendByKey(String searchKey) async {
    final searchResult = await _friendshipServices.searchFriends(
      searchParam: ImFriendSearchParam(keywordList: [searchKey]),
    );
    friendList = searchResult;
    notifyListeners();
  }

  void searchGroupByKey(String searchKey) async {
    final searchResult = await _groupServices.searchGroups(
      searchParam: ImGroupSearchParam(keywordList: [searchKey]),
    );
    groupList = searchResult.data ?? [];
    notifyListeners();
  }

  void getMsgForConversation(
    String keyword,
    String conversationId,
    int page,
  ) async {
    void clearData() {
      currentMsgListForConversation = [];
      totalMsgInConversationCount = 0;
    }

    if (page == 0) {
      clearData();
    }
    if (keyword.isEmpty) {
      clearData();
      return;
    }
    final searchResult = await _messageService.searchLocalMessages(
      searchParam: ImMessageSearchParam(
        keywordList: [keyword],
        pageIndex: page,
        pageSize: 30,
        searchTimePeriod: 0,
        searchTimePosition: 0,
        conversationID: conversationId,
        type: KeywordListMatchType.IM_KEYWORD_LIST_MATCH_TYPE_OR.index,
      ),
    );
    if (searchResult.code == 0 && searchResult.data != null) {
      final messageSearchResultItems = searchResult
          .data!
          .messageSearchResultItems!
          .firstWhereOrNull(
            (element) => element.conversationID == conversationId,
          );
      totalMsgInConversationCount = messageSearchResultItems?.messageCount ?? 0;
      currentMsgListForConversation = [
        ...currentMsgListForConversation,
        ...(messageSearchResultItems?.messageList ?? []),
      ];
    }
    notifyListeners();
  }

  void searchMsgByKey(String searchKey, bool isFirst) async {
    if (isFirst == true) {
      msgPage = 0;
      msgList = [];
      totalMsgCount = 0;
    }
    final searchResult = await _messageService.searchLocalMessages(
      searchParam: ImMessageSearchParam(
        keywordList: [searchKey],
        pageIndex: msgPage,
        pageSize: 5,
        searchTimePeriod: 0,
        searchTimePosition: 0,
        type: KeywordListMatchType.IM_KEYWORD_LIST_MATCH_TYPE_OR.index,
      ),
    );
    if (searchResult.code == 0 && searchResult.data != null) {
      msgPage++;
      msgList = [...?msgList, ...?searchResult.data!.messageSearchResultItems];
      totalMsgCount = searchResult.data!.totalCount ?? 0;
    }
    notifyListeners();
  }

  void searchByKey(String? searchKey) async {
    if (searchKey == null || searchKey.isEmpty) {
      friendList = [];
      groupList = [];
      msgList = [];
      totalMsgCount = 0;
      notifyListeners();
    } else {
      searchFriendByKey(searchKey);
      searchMsgByKey(searchKey, true);
      searchGroupByKey(searchKey);
    }
  }
}
