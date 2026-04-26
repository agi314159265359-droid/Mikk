import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mikk/Demo/MessageClass.dart';
import 'package:mikk/View/ChatScreenExample.dart';
import 'package:mikk/View/DashboardScreens/UserSearchScreen.dart';
import 'package:mikk/View_Model/Chat/DatabaseService.dart';
import 'package:mikk/resources/CustomTextField.dart';
import 'package:mikk/resources/Custom_InkWell.dart';
import 'package:mikk/resources/GradientBorder.dart';
import 'package:mikk/resources/TextWidget.dart';
import 'package:mikk/utils/CommonMethods.dart';
import 'package:mikk/utils/LogHelper.dart';
import 'package:mikk/values/AppFontStyleAndSize.dart';
import 'package:mikk/values/ImageUrl.dart';
import 'package:mikk/values/StaticText.dart';
import 'package:provider/provider.dart';
import '../Demo/AvatarUploadStatus.dart';
import '../Demo/avatar_sync_indicator.dart';
import '../Model/UserProfileModel.dart';
import '../View_Model/Chat/FirestoreChatService.dart';
import '../View_Model/DashboardViewModel.dart';
import '../View_Model/ProfileViewModel.dart';
import '../View_Model/SettingsDetailViewModel/PersonalInformationViewModel.dart';
import '../View_Model/SettingsViewModel.dart';
import '../utils/SessionManager.dart';
import '../values/Color.dart';
import 'DashboardScreens/Contact.dart';
import 'Profile.dart';
import 'UnityChatScreen.dart';
import 'chat_screen.dart';




import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';



class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard>
    with SingleTickerProviderStateMixin {
  bool isSearch = false;
  String avatarUrl = "";
  double screenWidth = 0.0;
  double screenHeight = 0.0;

  late TabController _tabController;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentTabIndex = _tabController.index;
      });
    });
    fillData();

    // ✅ Retry any pending avatar uploads when Dashboard loads
    AvatarUploadManager().retryPendingUploads();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  fillData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FirestoreChatService>(context, listen: false)
          .getDashboardMessageData();
      getCurrentUserData();
    });
  }

  void getCurrentUserData() async {
    final profileVM = Provider.of<ProfileViewModel>(context, listen: false);
    await profileVM.getCurrentUserData();
    avatarUrl = profileVM.currentUser!.modelURL.toString();



    final chatService =
    Provider.of<FirestoreChatService>(context, listen: false);
    chatService.updateCurrentUserName(
      newCurrentUserName: profileVM.currentUser?.name ?? '',
    );
  }

  /// Get current user UID safely
  String? get _currentUid => FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    screenWidth = MediaQuery.of(context).size.width;
    screenHeight = MediaQuery.of(context).size.height;

    return Consumer<DashboardViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF0A0A0A),
          body: Column(
            children: [
              _buildAppBar(viewModel: viewModel),
              _buildTabBar(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildMessagesList(),
                    _buildRandomChatList(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppBar({required DashboardViewModel viewModel}) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF0A0A0A),
            const Color(0xFF0A0A0A).withOpacity(0.95),
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 12.h),
          child: Row(
            // Center the content of the Row horizontally
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App title
              TextWidget(
                txt: "MiKK",
                fontSize: 28,
                fontWeight: FontSizeAndWidth.bold,
                color: Colors.white,
                fontFamily: ConstantLabels.Montserrat,
              ),

              // The Spacer was removed to allow centering.
              // If you wanted to add the Avatar back to the right,
              // you would need a more complex layout, like a Stack.
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white.withOpacity(0.09),Colors.white.withOpacity(0.09)],
          ),
          borderRadius: BorderRadius.circular(10.r),
        /*  boxShadow: [
            BoxShadow(
              color: Colors.white.withOpacity(0.15),
              blurRadius: 2,
              offset: const Offset(0, 2),
            ),
          ],*/
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white60,
        labelStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.emergency_outlined, size: 18.r),
                SizedBox(width: 6.w),
                const Text('Express'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.chat_bubble_outline, size: 18.r),
                SizedBox(width: 6.w),
                const Text('Quick'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList() {
    return Consumer<FirestoreChatService>(
      builder: (context, chatService, child) {
        if (chatService.isLoader) {
          return Center(
            child: CircularProgressIndicator(color: primaryColor2),
          );
        }

        if (chatService.dashboardMessageList.isEmpty) {
          return _buildEmptyState(
            icon: Icons.emergency_outlined,
            title: "Search for friends Id",
            subtitle: "Chat using 3d Avatar",
          );
        }

        return ListView.builder(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 100.h),
          physics: const BouncingScrollPhysics(),
          itemCount: chatService.dashboardMessageList.length,
          itemBuilder: (context, index) {
            return _buildMessageItem(
              index: index,
              item: chatService.dashboardMessageList[index],
              chatService: chatService,
            );
          },
        );
      },
    );
  }

  Widget _buildRandomChatList() {
   /* return _buildEmptyState(
      icon: Icons.messenger_outline,
      title: "Search for friends Id",
      subtitle: "Start a conversation with them",
    );*/

    return Consumer<FirestoreChatService>(
      builder: (context, chatService, child) {
        if (chatService.isLoader) {
          return Center(
            child: CircularProgressIndicator(color: primaryColor2),
          );
        }

        if (chatService.dashboardMessageList.isEmpty) {
          return _buildEmptyState(
            icon: Icons.messenger_outline,
            title: "Search for friends Id",
            subtitle: "Start a conversation with them",
          );
        }

        return ListView.builder(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 100.h),
          physics: const BouncingScrollPhysics(),
          itemCount: chatService.dashboardMessageList.length,
          itemBuilder: (context, index) {
            return _buildNormalChatItem(
              index: index,
              item : chatService.dashboardMessageList[index],
              chatService:chatService
            );

           /* return _buildMessageItem(
              index: index,
              item: chatService.dashboardMessageList[index],
              chatService: chatService,
            );*/
          },
        );
      },
    );




  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(40.r),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 80.r, color: Colors.white70),
          ),
          SizedBox(height: 24.h),
          TextWidget(
            txt: title,
            fontSize: 20,
            fontWeight: FontSizeAndWidth.bold,
            color: Colors.white70,
          ),
          SizedBox(height: 12.h),
          TextWidget(
            txt: subtitle,
            fontSize: 14,
            fontWeight: FontSizeAndWidth.regular,
            color: Colors.white70,
          ),
        ],
      ),
    );
  }

  Widget _buildMessageItem({
    required int index,
    required MessageClass item,
    required FirestoreChatService chatService,
  }) {
    return GestureDetector(
      onTap: () {
        chatService.updateReceiverUser(newReceiverUser: item).then((value) {
          CommonMethods.goToNext(
            context,
            UnityChatScreen(
              receiverUser: item,
              roomName: item.roomName.toString(),
              avatarUrl: avatarUrl,
              profilePicUrl: item.profilePic.toString(),
              name: item.name.toString(),
            ),
          );
        });
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.08),
              Colors.white.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 0,
          ),
        ),
        child: Row(
          children: [
            // Profile Picture
            Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.white12, Colors.white12],
                    ),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  padding: EdgeInsets.all(2.r),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: SizedBox(
                      height: 56.h,
                      width: 56.h,
                      child: CachedNetworkImage(
                        imageUrl: item.profilePic.toString(),
                        placeholder: (context, url) => Container(
                          color: const Color(0xFF1E1E1E),
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => Container(
                          color: const Color(0xFF1E1E1E),
                          child: Icon(Icons.person,
                              size: 30.r, color: Colors.white30),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 14.r,
                    height: 14.r,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF0A0A0A),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(width: 12.w),
            // Message Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: TextWidget(
                          txt: item.name.toString(),
                          fontSize: 16,
                          fontWeight: FontSizeAndWidth.semiBold,
                          color: Colors.white,
                          maxLines: 1,
                        ),
                      ),
                      TextWidget(
                        txt: item.getFormattedTime(),
                        fontSize: 11,
                        fontWeight: FontSizeAndWidth.regular,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Expanded(
                        child: TextWidget(
                          txt: item.message.toString(),
                          fontSize: 13,
                          fontWeight: FontSizeAndWidth.regular,
                          color: item.isRead == true
                              ? Colors.white.withOpacity(0.6)
                              : Colors.blue,
                          maxLines: 1,
                        ),
                      ),
                      if ((item.unreadCount ?? 0) > 0)
                        Container(
                          margin: EdgeInsets.only(left: 8.w),
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.teal,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            item.unreadCount! > 99
                                ? '99+'
                                : item.unreadCount.toString(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }




  Widget _buildNormalChatItem({
    required int index,
    required MessageClass item,
    required FirestoreChatService chatService,
  }) {
    return GestureDetector(
      onTap: () {
        chatService.updateReceiverUser(newReceiverUser: item).then((value) {
          CommonMethods.goToNext(
            context,
            ChatScreen(
              receiverUser: item,
              roomName: item.roomName.toString(),
              profilePicUrl: item.profilePic.toString(),
              name: item.name.toString(),
            ),
          );
        });
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.08),
              Colors.white.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 0,
          ),
        ),
        child: Row(
          children: [
            // Profile Picture
            Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.white12, Colors.white12],
                    ),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  padding: EdgeInsets.all(2.r),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: SizedBox(
                      height: 56.h,
                      width: 56.h,
                      child: CachedNetworkImage(
                        imageUrl: item.profilePic.toString(),
                        placeholder: (context, url) => Container(
                          color: const Color(0xFF1E1E1E),
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => Container(
                          color: const Color(0xFF1E1E1E),
                          child: Icon(Icons.person,
                              size: 30.r, color: Colors.white30),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 14.r,
                    height: 14.r,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF0A0A0A),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(width: 12.w),
            // Message Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: TextWidget(
                          txt: item.name.toString(),
                          fontSize: 16,
                          fontWeight: FontSizeAndWidth.semiBold,
                          color: Colors.white,
                          maxLines: 1,
                        ),
                      ),
                      TextWidget(
                        txt: item.getFormattedTime(),
                        fontSize: 11,
                        fontWeight: FontSizeAndWidth.regular,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Expanded(
                        child: TextWidget(
                          txt: item.message.toString(),
                          fontSize: 13,
                          fontWeight: FontSizeAndWidth.regular,
                          color: item.isRead == true
                              ? Colors.white.withOpacity(0.6)
                              : Colors.blue,
                          maxLines: 1,
                        ),
                      ),
                      if ((item.unreadCount ?? 0) > 0)
                        Container(
                          margin: EdgeInsets.only(left: 8.w),
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.teal,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            item.unreadCount! > 99
                                ? '99+'
                                : item.unreadCount.toString(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }









  getUserData() async {
    String name =
    await SessionManager.getStringData(SessionManager.FORM_PHONE_NAME);
    LogHelper("name $name");
    String number =
    await SessionManager.getStringData(SessionManager.FORM_PHONE_NO);
    LogHelper("number $number");
    SessionManager.setStringData(SessionManager.FORM_PHONE_NO, "");
    SessionManager.setStringData(SessionManager.FORM_PHONE_NAME, "");
    setState(() {});
  }
}



// dashboard.dart
/*
class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with SingleTickerProviderStateMixin {
  bool isSearch = false;
  String avatarUrl = "";
  double screenWidth = 0.0;
  double screenHeight = 0.0;

  late TabController _tabController;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentTabIndex = _tabController.index;
      });
    });
    fillData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  fillData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // ✅ Changed: DatabaseService → FirestoreChatService
      Provider.of<FirestoreChatService>(context, listen: false)
          .getDashboardMessageData();
      getCurrentUserData();
    });
  }

  void getCurrentUserData() async {
    final profileVM = Provider.of<ProfileViewModel>(context, listen: false);
    await profileVM.getCurrentUserData();
    avatarUrl = profileVM.currentUser!.id.toString();

    // ✅ Also update the current user name in the chat service
    // This is used when sending messages to show your name to the receiver
    final chatService = Provider.of<FirestoreChatService>(context, listen: false);
    chatService.updateCurrentUserName(
      newCurrentUserName: profileVM.currentUser?.name ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    screenWidth = MediaQuery.of(context).size.width;
    screenHeight = MediaQuery.of(context).size.height;

    return Consumer<DashboardViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF0A0A0A),
          body: Column(
            children: [
              _buildAppBar(viewModel: viewModel),
              _buildTabBar(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildMessagesList(), // Private Chat
                    _buildRandomChatList(), // Random Chat
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppBar({required DashboardViewModel viewModel}) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF0A0A0A),
            const Color(0xFF0A0A0A).withOpacity(0.95),
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 12.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextWidget(
                txt: "MiKK",
                fontSize: 28,
                fontWeight: FontSizeAndWidth.bold,
                color: Colors.white,
                fontFamily: ConstantLabels.Montserrat,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          gradient: LinearGradient(
            colors: [primaryColor2, primaryColor2],
          ),
          borderRadius: BorderRadius.circular(10.r),
          boxShadow: [
            BoxShadow(
              color: primaryColor1.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white60,
        labelStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline, size: 18.r),
                SizedBox(width: 6.w),
                const Text('Private Chat'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shuffle, size: 18.r),
                SizedBox(width: 6.w),
                const Text('Open World'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Changed: Consumer<DatabaseService> → Consumer<FirestoreChatService>
  Widget _buildMessagesList() {
    return Consumer<FirestoreChatService>(
      builder: (context, chatService, child) {
        // ✅ Show loading state
        if (chatService.isLoader) {
          return const Center(
            child: CircularProgressIndicator(
              color: Colors.teal,
            ),
          );
        }

        if (chatService.dashboardMessageList.isEmpty) {
          return _buildEmptyState(
            icon: Icons.chat_bubble_outline,
            title: "Search for friends Id",
            subtitle: "Start a conversation with them",
          );
        }

        return ListView.builder(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 100.h),
          physics: const BouncingScrollPhysics(),
          itemCount: chatService.dashboardMessageList.length,
          itemBuilder: (context, index) {
            return _buildMessageItem(
              index: index,
              item: chatService.dashboardMessageList[index],
              chatService: chatService, // ✅ Changed parameter name
            );
          },
        );
      },
    );
  }

  Widget _buildRandomChatList() {
    // TODO: Implement random chat list
    return _buildEmptyState(
      icon: Icons.shuffle,
      title: "No random chats",
      subtitle: "Connect with random people",
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(40.r),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 80.r,
              color: Colors.white70,
            ),
          ),
          SizedBox(height: 24.h),
          TextWidget(
            txt: title,
            fontSize: 20,
            fontWeight: FontSizeAndWidth.bold,
            color: Colors.white70,
          ),
          SizedBox(height: 12.h),
          TextWidget(
            txt: subtitle,
            fontSize: 14,
            fontWeight: FontSizeAndWidth.regular,
            color: Colors.white70,
          ),
        ],
      ),
    );
  }

  // ✅ Changed: DatabaseService dbServices → FirestoreChatService chatService
  Widget _buildMessageItem({
    required int index,
    required MessageClass item,
    required FirestoreChatService chatService,
  }) {
    return GestureDetector(
      onTap: () {
        chatService.updateReceiverUser(newReceiverUser: item).then((value) {
          CommonMethods.goToNext(
            context,
            ChatScreen(
              receiverUser: item,
              roomName: item.roomName.toString(),
              avatarUrl: item.otherUserId.toString(),
              profilePicUrl: item.profilePic.toString(),
              name: item.name.toString(),
            ),
          );
        });
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.08),
              Colors.white.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 0,
          ),
        ),
        child: Row(
          children: [
            // Profile Picture with Online Status
            Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.white12, Colors.white12],
                    ),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  padding: EdgeInsets.all(2.r),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: SizedBox(
                      height: 56.h,
                      width: 56.h,
                      child: CachedNetworkImage(
                        imageUrl: item.profilePic.toString(),
                        placeholder: (context, url) => Container(
                          color: const Color(0xFF1E1E1E),
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => Container(
                          color: const Color(0xFF1E1E1E),
                          child: Icon(
                            Icons.person,
                            size: 30.r,
                            color: Colors.white30,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Online Indicator
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 14.r,
                    height: 14.r,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF0A0A0A),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(width: 12.w),

            // Message Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: TextWidget(
                          txt: item.name.toString(),
                          fontSize: 16,
                          fontWeight: FontSizeAndWidth.semiBold,
                          color: Colors.white,
                          maxLines: 1,
                        ),
                      ),
                      TextWidget(
                        txt: item.getFormattedTime(),
                        fontSize: 11,
                        fontWeight: FontSizeAndWidth.regular,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Expanded(
                        child: TextWidget(
                          txt: item.message.toString(),
                          fontSize: 13,
                          fontWeight: FontSizeAndWidth.regular,
                          color: item.isRead == true
                              ? Colors.white.withOpacity(0.6)
                              : Colors.blue,
                          maxLines: 1,
                        ),
                      ),
                      // ✅ NEW: Show unread count badge
                      if ((item.unreadCount ?? 0) > 0)
                        Container(
                          margin: EdgeInsets.only(left: 8.w),
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.teal,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            item.unreadCount! > 99
                                ? '99+'
                                : item.unreadCount.toString(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  getUserData() async {
    String name = await SessionManager.getStringData(SessionManager.FORM_PHONE_NAME);
    LogHelper("name $name");
    String number = await SessionManager.getStringData(SessionManager.FORM_PHONE_NO);
    LogHelper("number $number");
    SessionManager.setStringData(SessionManager.FORM_PHONE_NO, "");
    SessionManager.setStringData(SessionManager.FORM_PHONE_NAME, "");
    setState(() {});
  }
}*/



/*
class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with SingleTickerProviderStateMixin {
  bool isSearch = false;
  String avatarUrl = "";
  double screenWidth = 0.0;
  double screenHeight = 0.0;

  late TabController _tabController;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentTabIndex = _tabController.index;
      });
    });
    fillData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  fillData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DatabaseService>(context, listen: false).getDashboardMessageData();
      getCurrentUserData();
    });
  }

  void getCurrentUserData() async {

    final profileVM = Provider.of<ProfileViewModel>(context, listen: false);

    await profileVM.getCurrentUserData();

    avatarUrl = profileVM.currentUser!.id.toString();






    *//*final personalInfoVM = Provider.of<PersonalInformationViewModel>(context, listen: false);
    UserProfileModel? userProfile = await personalInfoVM.getUserProfile();
    if (userProfile != null) {
      avatarUrl = userProfile.avatarUrl.toString();
    } else {
      avatarUrl = "https://models.readyplayer.me/682e1240092177c0ba355fde.glb";
    }*//*
  }

  @override
  Widget build(BuildContext context) {
    screenWidth = MediaQuery.of(context).size.width;
    screenHeight = MediaQuery.of(context).size.height;

    return Consumer<DashboardViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF0A0A0A),
          body: Column(
            children: [
              _buildAppBar(viewModel: viewModel),
              _buildTabBar(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildMessagesList(), // Private Chat
                    _buildRandomChatList(), // Random Chat
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppBar({required DashboardViewModel viewModel}) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF0A0A0A),
            const Color(0xFF0A0A0A).withOpacity(0.95),
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 12.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextWidget(
                txt: "MiKK",
                fontSize: 28,
                fontWeight: FontSizeAndWidth.bold,
                color: Colors.white,
                fontFamily: ConstantLabels.Montserrat,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          gradient: LinearGradient(
            colors: [primaryColor2, primaryColor2],
          ),
          borderRadius: BorderRadius.circular(10.r),
          boxShadow: [
            BoxShadow(
              color: primaryColor1.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white60,
        labelStyle: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline, size: 18.r),
                SizedBox(width: 6.w),
                Text('Private Chat'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shuffle, size: 18.r),
                SizedBox(width: 6.w),
                Text('Open World'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList() {
    return Consumer<DatabaseService>(
      builder: (context, dbServices, child) {
        if (dbServices.dashboardMessageList.isEmpty) {
          return _buildEmptyState(
            icon: Icons.chat_bubble_outline,
            title: "Search for friends Id",
            subtitle: "Start a conversation with them",
          );
        }

        return ListView.builder(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 100.h),
          physics: const BouncingScrollPhysics(),
          itemCount: dbServices.dashboardMessageList.length,
          itemBuilder: (context, index) {
            return _buildMessageItem(
              index: index,
              item: dbServices.dashboardMessageList[index],
              dbServices: dbServices,
            );
          },
        );
      },
    );
  }

  Widget _buildRandomChatList() {
    // TODO: Implement random chat list
    return _buildEmptyState(
      icon: Icons.shuffle,
      title: "No random chats",
      subtitle: "Connect with random people",
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(40.r),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 80.r,
              color: Colors.white70,
            ),
          ),
          SizedBox(height: 24.h),
          TextWidget(
            txt: title,
            fontSize: 20,
            fontWeight: FontSizeAndWidth.bold,
            color: Colors.white70,
          ),
          SizedBox(height: 12.h),
          TextWidget(
            txt: subtitle,
            fontSize: 14,
            fontWeight: FontSizeAndWidth.regular,
            color: Colors.white70,
          ),
        ],
      ),
    );
  }

  Widget _buildMessageItem({
    required int index,
    required MessageClass item,
    required DatabaseService dbServices,
  }) {
    return GestureDetector(
      onTap: () {
        dbServices.updateReceiverUser(newReceiverUser: item).then((value) {
          CommonMethods.goToNext(
            context,
        // ChatScreenExample(receiverId: item.otherUserId.toString(), receiverName: "okal", receiverProfilePic:item.profilePic.toString())
            ChatScreen(
              receiverUser: item,
              roomName: item.roomName.toString(),
              avatarUrl: avatarUrl,
              profilePicUrl: item.profilePic.toString(),
              name: item.name.toString(),
            ),
          );
        });
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.08),
              Colors.white.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 0,
          ),
        ),

        child: Row(
          children: [
            // Profile Picture with Online Status
            Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.white12, Colors.white12],
                    ),
                    borderRadius: BorderRadius.circular(14.r),

                  ),
                  padding: EdgeInsets.all(2.r),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: SizedBox(
                      height: 56.h,
                      width: 56.h,
                      child: CachedNetworkImage(
                        imageUrl: item.profilePic.toString(),
                        placeholder: (context, url) => Container(
                          color: const Color(0xFF1E1E1E),
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => Container(
                          color: const Color(0xFF1E1E1E),
                          child: Icon(
                            Icons.person,
                            size: 30.r,
                            color: Colors.white30,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Online Indicator
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 14.r,
                    height: 14.r,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF0A0A0A),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(width: 12.w),

            // Message Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: TextWidget(
                          txt: item.name.toString(),
                          fontSize: 16,
                          fontWeight: FontSizeAndWidth.semiBold,
                          color: Colors.white,
                          maxLines: 1,
                        ),
                      ),
                      TextWidget(
                        txt: item.getFormattedTime(),
                        fontSize: 11,
                        fontWeight: FontSizeAndWidth.regular,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  TextWidget(
                    txt: item.message.toString(),
                    fontSize: 13,
                    fontWeight: FontSizeAndWidth.regular,
                    color: item.isRead == true ? Colors.white.withOpacity(0.6) :  Colors.blue,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      )
    );
  }

  getUserData() async {
    String name = await SessionManager.getStringData(SessionManager.FORM_PHONE_NAME);
    LogHelper("name $name");
    String number = await SessionManager.getStringData(SessionManager.FORM_PHONE_NO);
    LogHelper("number $number");
    SessionManager.setStringData(SessionManager.FORM_PHONE_NO, "");
    SessionManager.setStringData(SessionManager.FORM_PHONE_NAME, "");
    setState(() {});
  }
}*/
