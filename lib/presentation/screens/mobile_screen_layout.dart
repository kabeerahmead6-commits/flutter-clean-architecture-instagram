import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:instagram/core/resources/assets_manager.dart';
import 'package:instagram/core/resources/color_manager.dart';
import 'package:instagram/core/utility/injector.dart';
import 'package:instagram/presentation/cubit/postInfoCubit/post_cubit.dart';
import 'package:instagram/presentation/pages/profile/personal_profile_page.dart';
import 'package:instagram/presentation/pages/shop/shop_page.dart';
import 'package:instagram/presentation/pages/time_line/all_user_time_line/all_users_time_line.dart';
import 'package:instagram/presentation/pages/time_line/my_own_time_line/home_page.dart';
import 'package:instagram/presentation/pages/video/videos_page.dart';
import 'package:instagram/presentation/widgets/global/screens_w.dart';

class MobileScreenLayout extends StatefulWidget {
  final String userId;
  const MobileScreenLayout(this.userId, {super.key});

  @override
  State<MobileScreenLayout> createState() => _MobileScreenLayoutState();
}

class _MobileScreenLayoutState extends State<MobileScreenLayout> {
  final ValueNotifier<bool> playHomeVideo = ValueNotifier(false);
  final ValueNotifier<bool> playMainReelVideos = ValueNotifier(false);
  final CupertinoTabController controller = CupertinoTabController();

  @override
  void dispose() {
    playHomeVideo.dispose();
    playMainReelVideos.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: playMainReelVideos,
      builder: (BuildContext context, bool isReelTab, _) {
        final Color barBg =
            isReelTab ? ColorManager.black : ColorManager.white;
        return CupertinoTabScaffold(
          tabBar: CupertinoTabBar(
            backgroundColor: barBg,
            activeColor: isReelTab ? ColorManager.white : ColorManager.black,
            inactiveColor:
                isReelTab ? ColorManager.grey : ColorManager.black54,
            height: 48,
            border: const Border(
              top: BorderSide(color: ColorManager.lowOpacityGrey, width: 0.6),
            ),
            items: [
              navigationBarItem(IconsAssets.home, isReelTab),
              navigationBarItem(IconsAssets.search, isReelTab),
              navigationBarItem(IconsAssets.video, isReelTab, smallIcon: true),
              navigationBarItem(IconsAssets.shop, isReelTab),
              personalImageItem(),
            ],
          ),
          controller: controller,
          tabBuilder: (context, index) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              playMainReelVideos.value = controller.index == 2;
              playHomeVideo.value = controller.index == 0;
            });
            switch (index) {
              case 0:
                return homePage();
              case 1:
                return allUsersTimeLinePage();
              case 2:
                return videoPage(isReelTab);
              case 3:
                return shopPage();
              default:
                return personalProfilePage();
            }
          },
        );
      },
    );
  }

  Widget allUsersTimeLinePage() => CupertinoTabView(
        builder: (context) => const CupertinoPageScaffold(
          backgroundColor: ColorManager.white,
          child: AllUsersTimeLinePage(),
        ),
      );

  Widget shopPage() => CupertinoTabView(
        builder: (context) => const CupertinoPageScaffold(
          backgroundColor: ColorManager.white,
          child: ShopPage(),
        ),
      );

  Widget personalProfilePage() => CupertinoTabView(
        builder: (context) => CupertinoPageScaffold(
          backgroundColor: ColorManager.white,
          child: BlocProvider<PostCubit>(
            create: (context) => injector<PostCubit>(),
            child: PersonalProfilePage(personalId: widget.userId),
          ),
        ),
      );

  Widget videoPage(bool value) => CupertinoTabView(
        builder: (context) => CupertinoPageScaffold(
          backgroundColor: ColorManager.black,
          child: BlocProvider<PostCubit>(
            create: (context) => injector<PostCubit>(),
            child: VideosPage(stopVideo: playMainReelVideos),
          ),
        ),
      );

  Widget homePage() => CupertinoTabView(
        builder: (context) => CupertinoPageScaffold(
          backgroundColor: ColorManager.white,
          child: BlocProvider<PostCubit>(
            create: (context) => injector<PostCubit>(),
            child: ValueListenableBuilder<bool>(
              valueListenable: playHomeVideo,
              builder: (context, bool playVideoValue, child) => HomePage(
                userId: widget.userId,
                playVideo: playVideoValue,
              ),
            ),
          ),
        ),
      );

  BottomNavigationBarItem personalImageItem() =>
      const BottomNavigationBarItem(icon: PersonalImageIcon());

  BottomNavigationBarItem navigationBarItem(String icon, bool isReelTab,
      {bool smallIcon = false}) {
    return BottomNavigationBarItem(
      icon: SvgPicture.asset(
        icon,
        height: smallIcon ? 23 : 25,
        colorFilter: ColorFilter.mode(
          isReelTab ? ColorManager.white : ColorManager.black,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}
