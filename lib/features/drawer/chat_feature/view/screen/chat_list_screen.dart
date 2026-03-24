import 'package:delivery/core/MainWidgets/Button/custom_back_button.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/features/drawer/chat_feature/logic/cubit/chat_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/utils/assets.dart';
import '../../../../../core/utils/skeleton_loaders.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../routes/app_routes.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Setup scroll listener for pagination
    _scrollController.addListener(_onScroll);

    // Fetch initial data only if not already loaded
    Future.microtask(() {
      final currentState = context.read<ChatCubit>().state;
      // Only fetch if we don't have chats already loaded
      if (currentState is! GetChatsSuccess) {
        context.read<ChatCubit>().getChatList();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh chat list when returning from messages screen
    Future.microtask(() {
    
      context.read<ChatCubit>().refreshChatListOnReturn();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // Load more when user scrolls near the bottom
      context.read<ChatCubit>().loadMoreChats();
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    return Scaffold(
      appBar: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: AppBar(
            title: Text(locale.chat),
            centerTitle: true,
            leading: CustomBackButton(
              onTap: () {
                context.go(Routes.home);
              },
            ),
          )),
      body: BlocBuilder<ChatCubit, ChatState>(
        builder: (context, state) {
          if (state is GetChatsLoading) {
            return SkeletonLoaders.chats(count: 10);
          } else if (state is GetChatsFailure) {
            return Center(
              child: Text(
                state.errorMessage,
                style: AppStyles.font16w500.copyWith(color: AppColors.redColor),
              ),
            );
          } else if (state is GetChatsSuccess) {
            final chats = state.chats;
            final pagination = state.pagination;
            final isLoadingMore = state.isLoadingMore;

            if (chats.isEmpty) {
              return Center(
                child: Text(
                  locale.no_chats_available,
                  style:
                      AppStyles.font16w500.copyWith(color: AppColors.darkGray),
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () async {
                await context.read<ChatCubit>().getChatList(refresh: true);
              },
              color: AppColors.primaryColor,
              child: Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      controller: _scrollController,
                      padding: EdgeInsets.zero,
                      itemCount: chats.length +
                          (pagination?.hasMorePages == true ? 1 : 0),
                      separatorBuilder: (context, index) => Divider(
                        color: const Color(0xffd9d9d9).withOpacity(0.3),
                      ),
                      itemBuilder: (context, index) {
                        // Show loading indicator at the bottom
                        if (index == chats.length) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primaryColor,
                              ),
                            ),
                          );
                        }

                        final data = chats[index];
                        return ListTile(
                          onTap: () {
                            context.push(Routes.chat, extra: {
                              'tripId': data.tripId,
                              'chatRoomId': data.chatRoomId,
                              'customerName': data.participantName,
                              'customerImage': data.participantAvatar,
                            });
                          },
                          leading: ClipOval(
                            child: Image.network(
                              chats[index].participantAvatar,
                              height: 60.sp,
                              width: 60.sp,
                              errorBuilder: (context, error, stackTrace) {
                                return SvgPicture.asset(Assets.user);
                              },
                            ),
                          ),
                          title: FittedBox(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 140.w,
                                  child: Text(
                                    chats[index].participantName,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppStyles.font18w600,
                                  ),
                                ),
                                const SizedBox(width: 10),
                              ],
                            ),
                          ),
                          subtitle: Text(
                            chats[index].lastMessage,
                            style: AppStyles.font12w500.copyWith(
                              color: AppColors.darkGray,
                            ),
                          ),
                          trailing: Text(
                            chats[index].lastMessageAt,
                            style: AppStyles.font14w600.copyWith(
                              color: index % 2 == 0
                                  ? AppColors.blackColor
                                  : AppColors.darkGray,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}

