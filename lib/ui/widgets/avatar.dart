import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/models/im_user_status.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_self_info_view_model.dart';
import 'package:im_uikit_plugin/data_services/core/core_services_implements.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/common_utils.dart';
import 'package:im_uikit_plugin/ui/widgets/image_screen.dart';

class Avatar extends ImUikitStatelessWidget {
  final String faceUrl;
  final String showName;
  final bool isFromLocalAsset;
  final CoreServicesImpl coreService = serviceLocator<CoreServicesImpl>();
  final BorderRadius? borderRadius;
  final ImUserStatus? onlineStatus;
  final int? type; // 1 c2c 2 group
  final bool isShowBigWhenClick;
  final UiSelfInfoViewModel selfInfoViewModel =
      serviceLocator<UiSelfInfoViewModel>();

  Avatar({
    Key? key,
    required this.faceUrl,
    this.onlineStatus,
    required this.showName,
    this.isShowBigWhenClick = false,
    this.isFromLocalAsset = false,
    this.borderRadius,
    this.type = 1,
  }) : super(key: key);

  Widget getImageWidget(BuildContext context, UiTheme theme) {
    Widget defaultAvatar() {
      if (type == 1) {
        return Image.asset(
          CommonUtils.checkString(
                selfInfoViewModel.globalConfig?.defaultAvatarAssetPath,
              ) ??
              'images/default_c2c_head.png',
          fit: BoxFit.cover,
          package:
              selfInfoViewModel.globalConfig?.defaultAvatarAssetPath != null
              ? null
              : 'Common_cloud_chat_uikit',
        );
      } else {
        return Image.asset(
          CommonUtils.checkString(
                selfInfoViewModel.globalConfig?.defaultAvatarAssetPath,
              ) ??
              'images/default_group_head.png',
          fit: BoxFit.cover,
          package:
              selfInfoViewModel.globalConfig?.defaultAvatarAssetPath != null
              ? null
              : 'Common_cloud_chat_uikit',
        );
      }
    }

    // final emptyAvatarBuilder = coreService.emptyAvatarBuilder;
    if (faceUrl != "") {
      if (isFromLocalAsset) {
        return Image.asset(faceUrl, fit: BoxFit.cover);
      }
      return CachedNetworkImage(
        imageUrl: faceUrl,
        fadeInDuration: const Duration(milliseconds: 0),
        errorWidget: (BuildContext context, String c, dynamic s) {
          return defaultAvatar();
        },
      );
    } else {
      return defaultAvatar();
    }
  }

  ImageProvider getImageProvider() {
    ImageProvider defaultAvatar() {
      if (type == 1) {
        return Image.asset(
          CommonUtils.checkString(
                selfInfoViewModel.globalConfig?.defaultAvatarAssetPath,
              ) ??
              'images/default_c2c_head.png',
          fit: BoxFit.cover,
          package:
              selfInfoViewModel.globalConfig?.defaultAvatarAssetPath != null
              ? null
              : 'Common_cloud_chat_uikit',
        ).image;
      } else {
        return Image.asset(
          CommonUtils.checkString(
                selfInfoViewModel.globalConfig?.defaultAvatarAssetPath,
              ) ??
              'images/default_group_head.png',
          fit: BoxFit.cover,
          package:
              selfInfoViewModel.globalConfig?.defaultAvatarAssetPath != null
              ? null
              : 'Common_cloud_chat_uikit',
        ).image;
      }
    }

    if (faceUrl != "") {
      if (isFromLocalAsset) {
        return Image.asset(faceUrl).image;
      }
      return CachedNetworkImageProvider(faceUrl);
    } else {
      return defaultAvatar();
    }
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        if (isShowBigWhenClick)
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  opaque: false, // set to false
                  pageBuilder: (_, __, ___) => ImageScreen(
                    imageProvider: getImageProvider(),
                    heroTag: faceUrl,
                  ),
                ),
              );
            },
            child: Hero(
              tag: faceUrl,
              child: ClipRRect(
                borderRadius:
                    borderRadius ??
                    selfInfoViewModel.globalConfig?.defaultAvatarBorderRadius ??
                    BorderRadius.circular(4.8),
                child: getImageWidget(context, theme),
              ),
            ),
          ),
        if (!isShowBigWhenClick)
          ClipRRect(
            borderRadius:
                borderRadius ??
                selfInfoViewModel.globalConfig?.defaultAvatarBorderRadius ??
                BorderRadius.circular(4.8),
            child: getImageWidget(context, theme),
          ),
        if (onlineStatus?.statusType != null && onlineStatus?.statusType != 0)
          Positioned(
            bottom: -4,
            right: -4,
            child: Container(
              width: 12,
              height: 12,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.0),
                color: onlineStatus?.statusType == 1
                    ? theme.conversationItemOnlineStatusBgColor
                    : theme.conversationItemOfflineStatusBgColor,
              ),
              child: null,
            ),
          ),
      ],
    );
  }
}
