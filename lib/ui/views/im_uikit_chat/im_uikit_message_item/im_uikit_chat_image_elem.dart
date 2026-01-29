// ignore_for_file: prefer_typing_uninitialized_variables,  unused_import

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:collection/collection.dart';
import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_callback.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_chat_separate_view_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_chat_global_model.dart';
import 'package:im_uikit_plugin/data_services/message/message_services.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/constants/history_message_constant.dart';
import 'package:im_uikit_plugin/ui/utils/common_utils.dart';
import 'package:im_uikit_plugin/ui/utils/message.dart';
import 'package:im_uikit_plugin/ui/utils/permission.dart';
import 'package:im_uikit_plugin/ui/utils/platform.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_message_reaction/im_uikit_message_reaction_wrapper.dart';
import 'package:im_uikit_plugin/ui/widgets/image_screen.dart';
import 'package:im_uikit_plugin/ui/widgets/wide_popup.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';
import 'package:transparent_image/transparent_image.dart';
import 'package:universal_html/html.dart' as html;
import 'package:url_launcher/url_launcher.dart';

class ImUikitImageElem extends StatefulWidget {
  final ImMessage message;
  final bool isShowJump;
  final VoidCallback? clearJump;
  final String? isFrom;
  final bool? isShowMessageReaction;
  final UiChatSeparateViewModel chatModel;

  const ImUikitImageElem({
    required this.message,
    this.isShowJump = false,
    required this.chatModel,
    this.clearJump,
    this.isFrom,
    super.key,
    this.isShowMessageReaction,
  });

  @override
  State<StatefulWidget> createState() => _TIMUIKitImageElem();
}

class _TIMUIKitImageElem extends ImUikitState<ImUikitImageElem> {
  final UiChatGlobalModel globalModel = serviceLocator<UiChatGlobalModel>();
  final UiChatGlobalModel model = serviceLocator<UiChatGlobalModel>();
  final MessageService _messageService = serviceLocator<MessageService>();
  Widget? imageItem;

  @override
  didUpdateWidget(oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  String getOriginImgURL() {
    // 实际拿的是原图
    ImImage? img = MessageUtils.getImageFromImgList(
      widget.message.imageElem!.imageList,
      HistoryMessageDartConstant.oriImgPrior,
    );
    return img == null ? widget.message.imageElem!.path! : img.url!;
  }

  Widget errorDisplay(BuildContext context, UiTheme? theme) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(5)),
        border: Border.all(
          width: 2,
          color: theme?.weakDividerColor ?? Colors.grey,
        ),
      ),
      height: 170,
      width: 170,
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LoadingAnimationWidget.staggeredDotsWave(
              color: theme?.weakTextColor ?? Colors.grey,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }

  Widget getImage(image, {imageElem}) {
    Widget res = ClipRRect(clipper: ImageClipper(), child: image);

    return res;
  }

  //保存网络图片到本地
  Future<void> _saveImageToLocal(
    context,
    String imageUrl, {
    bool isLocalResource = true,
    UiTheme? theme,
  }) async {
    if (PlatformUtils().isWeb) {
      download(imageUrl) async {
        final http.Response r = await http.get(Uri.parse(imageUrl));
        final data = r.bodyBytes;
        final base64data = base64Encode(data);
        final a = html.AnchorElement(
          href: 'data:image/jpeg;base64,$base64data',
        );
        a.download = md5.convert(utf8.encode(imageUrl)).toString();
        a.click();
        a.remove();
      }

      download(imageUrl);
      return;
    }

    if (PlatformUtils().isIOS) {
      if (!await Permissions.checkPermission(
        context,
        Permission.photosAddOnly.value,
        theme!,
        false,
      )) {
        return;
      }
    } else {
      final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      if (PlatformUtils().isMobile) {
        if ((androidInfo.version.sdkInt) >= 33) {
          final photos = await Permissions.checkPermission(
            context,
            Permission.photos.value,
            theme,
          );
          if (!photos) {
            return;
          }
        } else {
          final storage = await Permissions.checkPermission(
            context,
            Permission.storage.value,
          );
          if (!storage) {
            return;
          }
        }
      }
    }

    if (!isLocalResource) {
      if (widget.message.msgID == null || widget.message.msgID!.isEmpty) {
        return;
      }

      if (model.getMessageProgress(widget.message.msgID) == 100) {
        String savePath;
        if (widget.message.imageElem!.path != null &&
            widget.message.imageElem!.path != '' &&
            File(widget.message.imageElem!.path!).existsSync()) {
          savePath = widget.message.imageElem!.path!;
        } else {
          savePath = model.getFileMessageLocation(widget.message.msgID);
        }
        File f = File(savePath);
        if (f.existsSync()) {
          var result = await ImageGallerySaverPlus.saveFile(savePath);

          if (PlatformUtils().isIOS) {
            if (result['isSuccess']) {
              onImCallback(
                ImUikitCallback(
                  type: CallbackType.info,
                  infoRecommendText: TIM_t("图片保存成功"),
                  infoCode: 6660406,
                ),
              );
            } else {
              onImCallback(
                ImUikitCallback(
                  type: CallbackType.info,
                  infoRecommendText: TIM_t("图片保存失败"),
                  infoCode: 6660407,
                ),
              );
            }
          } else {
            if (result != null) {
              onImCallback(
                ImUikitCallback(
                  type: CallbackType.info,
                  infoRecommendText: TIM_t("图片保存成功"),
                  infoCode: 6660406,
                ),
              );
            } else {
              onImCallback(
                ImUikitCallback(
                  type: CallbackType.info,
                  infoRecommendText: TIM_t("图片保存失败"),
                  infoCode: 6660407,
                ),
              );
            }
          }
          return;
        }
      } else {
        onImCallback(
          ImUikitCallback(
            type: CallbackType.info,
            infoRecommendText: TIM_t("the message is downloading"),
            infoCode: -1,
          ),
        );
      }
      return;
    }

    var result = await ImageGallerySaverPlus.saveFile(imageUrl);

    if (PlatformUtils().isIOS) {
      if (result['isSuccess']) {
        onImCallback(
          ImUikitCallback(
            type: CallbackType.info,
            infoRecommendText: TIM_t("图片保存成功"),
            infoCode: 6660406,
          ),
        );
      } else {
        onImCallback(
          ImUikitCallback(
            type: CallbackType.info,
            infoRecommendText: TIM_t("图片保存失败"),
            infoCode: 6660407,
          ),
        );
      }
    } else {
      if (result != null) {
        onImCallback(
          ImUikitCallback(
            type: CallbackType.info,
            infoRecommendText: TIM_t("图片保存成功"),
            infoCode: 6660406,
          ),
        );
      } else {
        onImCallback(
          ImUikitCallback(
            type: CallbackType.info,
            infoRecommendText: TIM_t("图片保存失败"),
            infoCode: 6660407,
          ),
        );
      }
    }
    return;
  }

  Future<void> _saveImg(UiTheme theme) async {
    try {
      String? imageUrl;
      bool isAssetBool = false;
      final imageElem = widget.message.imageElem;

      if (imageElem != null) {
        final originUrl = getOriginImgURL();
        final localUrl = imageElem.imageList?.firstOrNull?.localUrl;
        final filePath = imageElem.path;
        final isWeb = PlatformUtils().isWeb;

        if (!isWeb && filePath != null && File(filePath).existsSync()) {
          imageUrl = filePath;
          isAssetBool = true;
        } else if (localUrl != null &&
            (!isWeb && File(localUrl).existsSync())) {
          imageUrl = localUrl;
          isAssetBool = true;
        } else {
          imageUrl = originUrl;
          isAssetBool = false;
        }
      }

      if (imageUrl != null) {
        return await _saveImageToLocal(
          context,
          imageUrl,
          isLocalResource: isAssetBool,
          theme: theme,
        );
      }
    } catch (e) {
      onImCallback(
        ImUikitCallback(
          type: CallbackType.info,
          infoCode: 6660414,
          infoRecommendText: TIM_t("正在下载中"),
        ),
      );
      return;
    }
  }

  ImImage? getImageFromList(ImImageTypes imgType) {
    ImImage? img = MessageUtils.getImageFromImgList(
      widget.message.imageElem!.imageList,
      HistoryMessageDartConstant.imgPriorMap[imgType] ??
          HistoryMessageDartConstant.oriImgPrior,
    );

    return img;
  }

  void launchDesktopFile(String path) {
    if (PlatformUtils().isWindows) {
      OpenFilex.open(path);
    } else {
      launchUrl(Uri.file(path));
    }
  }

  Widget errorPage(theme) => Container(
    height: MediaQuery.of(context).size.height,
    color: theme.black,
    child: GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
      },
      child: errorDisplay(context, theme),
    ),
  );

  bool checkIfDownloadSuccess() {
    final localUrl =
        CommonUtils.checkString(
          model.getFileMessageLocation(widget.message.msgID),
        ) ??
        widget.message.imageElem!.imageList![0]!.localUrl;
    return CommonUtils.checkString(localUrl) != null &&
        File(localUrl!).existsSync();
  }

  _onClickOpenImageInNewWindow() {
    final localUrl =
        CommonUtils.checkString(
          model.getFileMessageLocation(widget.message.msgID),
        ) ??
        widget.message.imageElem!.imageList![0]!.localUrl;
    Future.delayed(const Duration(milliseconds: 0), () async {
      final isDownloaded = checkIfDownloadSuccess();
      if (isDownloaded) {
        launchDesktopFile(localUrl ?? "");
      } else {
        onImCallback(
          ImUikitCallback(
            type: CallbackType.info,
            infoCode: 6660414,
            infoRecommendText: TIM_t("正在下载原始资源，请稍候..."),
          ),
        );
      }
    });
  }

  _handleOnTapPreviewImageOnDesktop({
    double? positionRadio,
    String? originImgUrl,
  }) {
    final localUrl =
        CommonUtils.checkString(
          model.getFileMessageLocation(widget.message.msgID),
        ) ??
        widget.message.imageElem!.imageList![0]!.localUrl;
    if (checkIfDownloadSuccess()) {
      UikitWidePopup.showMedia(
        aspectRatio: positionRadio,
        context: context,
        mediaLocalPath: localUrl ?? "",
        onClickOrigin: () => _onClickOpenImageInNewWindow(),
      );
    } else {
      if (CommonUtils.checkString(originImgUrl) != null) {
        UikitWidePopup.showMedia(
          aspectRatio: positionRadio,
          context: context,
          mediaURL: originImgUrl,
          onClickOrigin: () => _onClickOpenImageInNewWindow(),
        );
      } else {
        onImCallback(
          ImUikitCallback(
            type: CallbackType.info,
            infoCode: 6660414,
            infoRecommendText: TIM_t("正在下载中"),
          ),
        );
      }
    }
  }

  Future<double> calculateAspectRatio(ImageProvider imageProvider) async {
    Completer<double> completer = Completer<double>();

    final imageStream = imageProvider.resolve(const ImageConfiguration());
    imageStream.addListener(
      ImageStreamListener(
        (imageInfo, synchronousCall) {
          if (imageInfo.image.width != 0 && imageInfo.image.height != 0) {
            double aspectRatio = imageInfo.image.width / imageInfo.image.height;
            completer.complete(aspectRatio);
          } else {
            // If unable to calculate aspect ratio, return default value of 0.5
            completer.complete(0.5);
          }
        },
        onError: (Object exception, StackTrace? stackTrace) {
          // If there's an error, return default value of 0.5
          completer.complete(1);
        },
      ),
    );

    return await completer.future;
  }

  void onClickImage({
    required bool isNetworkImage,
    dynamic heroTag,
    required UiTheme theme,
    String? imgUrl,
    String? imgPath,
  }) {
    if (isNetworkImage) {
      if (PlatformUtils().isWeb) {
        UikitWidePopup.showMedia(
          context: context,
          mediaURL: widget.message.imageElem?.path ?? "",
          onClickOrigin: () => launchUrl(
            Uri.parse(widget.message.imageElem?.path ?? ""),
            mode: LaunchMode.externalApplication,
          ),
        );
        return;
      }
      if (PlatformUtils().isDesktop) {
        _handleOnTapPreviewImageOnDesktop(originImgUrl: imgUrl);
      } else {
        Navigator.of(context).push(
          PageRouteBuilder(
            opaque: false,
            pageBuilder: (_, __, ___) => ImageScreen(
              imageProvider: CachedNetworkImageProvider(
                imgUrl ?? "",
                cacheKey: widget.message.msgID,
              ),
              heroTag: heroTag,
              messageID: widget.message.msgID,
              downloadFn: () async {
                return await _saveImg(theme);
              },
            ),
          ),
        );
      }
    } else {
      if (PlatformUtils().isDesktop) {
        UikitWidePopup.showMedia(
          mediaLocalPath: imgPath,
          context: context,
          onClickOrigin: () => launchDesktopFile(imgPath ?? ""),
        );
      } else {
        Navigator.of(context).push(
          PageRouteBuilder(
            opaque: false, // set to false
            pageBuilder: (_, __, ___) => ImageScreen(
              imageProvider: FileImage(File(imgPath ?? "")),
              heroTag: heroTag,
              messageID: widget.message.msgID,
              downloadFn: () async {
                return await _saveImg(theme);
              },
            ),
          ),
        );
      }
    }
  }

  Widget _renderAllImage({
    dynamic heroTag,
    double? positionRadio,
    required UiTheme theme,
    bool isNetworkImage = false,
    String? webPath,
    ImImage? originalImg,
    ImImage? smallImg,
    String? smallLocalPath,
    String? originLocalPath,
  }) {
    Widget getImageWidget() {
      if (isNetworkImage) {
        return Hero(
          tag: heroTag,
          child: PlatformUtils().isWeb
              ? Image.network(
                  webPath ?? smallImg?.url ?? originalImg!.url!,
                  fit: BoxFit.contain,
                )
              : CachedNetworkImage(
                  alignment: Alignment.topCenter,
                  imageUrl: webPath ?? smallImg?.url ?? originalImg!.url!,
                  errorWidget: (context, error, stackTrace) => errorPage(theme),
                  fit: BoxFit.contain,
                  cacheKey: smallImg?.uuid ?? originalImg!.uuid,
                  placeholder: (context, url) =>
                      Image(image: MemoryImage(kTransparentImage)),
                  fadeInDuration: const Duration(milliseconds: 0),
                ),
        );
      } else {
        final imgPath = (CommonUtils.checkString(smallLocalPath) != null
            ? smallLocalPath
            : originLocalPath)!;
        return Hero(
          tag: heroTag,
          child: Image.file(File(imgPath), fit: BoxFit.contain),
        );
      }
    }

    double? currentPositionRadio;
    // File imgF = File((CommonUtils.checkString(originLocalPath) != null
    //         ? originLocalPath
    //         : smallLocalPath) ??
    //     "");
    // bool isExist = imgF.existsSync();
    //
    // if (!isExist) {
    //   return errorDisplay(context, theme);
    // }
    // Image image = Image.file(imgF);
    //
    // image.image
    //     .resolve(const ImageConfiguration())
    //     .addListener(ImageStreamListener((image, synchronousCall) {
    //   if (image.image.width != 0 && image.image.height != 0) {
    //     currentPositionRadio = image.image.width / image.image.height;
    //   }
    // }));

    return GestureDetector(
      onTap: () => onClickImage(
        theme: theme,
        heroTag: heroTag,
        isNetworkImage: isNetworkImage,
        imgUrl: webPath ?? smallImg?.url ?? originalImg?.url ?? "",
        imgPath:
            (CommonUtils.checkString(originLocalPath) != null
                ? originLocalPath
                : smallLocalPath) ??
            "",
      ),
      child: Stack(
        children: [
          if (positionRadio != null)
            AspectRatio(
              aspectRatio: (currentPositionRadio ?? positionRadio)!,
              child: Container(
                decoration: const BoxDecoration(color: Colors.transparent),
              ),
            ),
          getImageWidget(),
        ],
      ),
    );
  }

  void initImages() async {
    final zeroImageLocal = CommonUtils.checkString(
      widget.message.imageElem?.imageList
          ?.firstWhereOrNull((element) => element?.type == 0)
          ?.localUrl,
    );
    final oneImageLocal = CommonUtils.checkString(
      widget.message.imageElem?.imageList
          ?.firstWhereOrNull((element) => element?.type == 1)
          ?.localUrl,
    );
    final twoImageLocal = CommonUtils.checkString(
      widget.message.imageElem?.imageList
          ?.firstWhereOrNull((element) => element?.type == 2)
          ?.localUrl,
    );

    if (!PlatformUtils().isWeb &&
        CommonUtils.checkString(widget.message.msgID) != null) {
      if ((widget.message.imageElem?.imageList) == null ||
          widget.message.imageElem!.imageList!.isEmpty) {
        final response = await _messageService.getMessageOnlineUrl(
          msgID: widget.message.msgID!,
        );
        final elem = response.data;
        if (elem != null && elem.imageElem != null) {
          widget.message.imageElem = elem.imageElem;
        }
      }
      if (oneImageLocal == null || !File(oneImageLocal).existsSync()) {
        _messageService.downloadMessage(
          msgID: widget.message.msgID!,
          messageType: 3,
          imageType: 1,
          isSnapshot: false,
        );
      }
      if (twoImageLocal == null || !File(twoImageLocal).existsSync()) {
        _messageService.downloadMessage(
          msgID: widget.message.msgID!,
          messageType: 3,
          imageType: 2,
          isSnapshot: false,
        );
      }
      if (zeroImageLocal == null || !File(zeroImageLocal).existsSync()) {
        _messageService.downloadMessage(
          msgID: widget.message.msgID!,
          messageType: 3,
          imageType: 0,
          isSnapshot: false,
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    initImages();
  }

  Widget? _renderImage(
    dynamic heroTag,
    UiTheme theme, {
    ImImage? originalImg,
    ImImage? smallImg,
  }) {
    double positionRadio = 1.0;
    if (smallImg?.width != null &&
        smallImg?.height != null &&
        smallImg?.width != 0 &&
        smallImg?.height != 0) {
      positionRadio = (smallImg!.width! / smallImg.height!);
    }

    if (PlatformUtils().isWeb && widget.message.imageElem!.path != null) {
      // Displaying on Web only
      return _renderAllImage(
        heroTag: heroTag,
        theme: theme,
        isNetworkImage: true,
        smallImg: smallImg,
        originalImg: originalImg,
        positionRadio: positionRadio,
        webPath: widget.message.imageElem!.path,
      );
    }

    try {
      if ((widget.message.isSelf! &&
          widget.message.imageElem!.path != null &&
          widget.message.imageElem!.path!.isNotEmpty &&
          File(widget.message.imageElem!.path!).existsSync())) {
        return _renderAllImage(
          smallLocalPath: widget.message.imageElem!.path!,
          heroTag: heroTag,
          theme: theme,
          positionRadio: positionRadio,
          originLocalPath: widget.message.imageElem!.path!,
        );
      }
    } catch (e) {
      // ignore: avoid_print
      Logger.info(e.toString());
    }

    try {
      if ((CommonUtils.checkString(smallImg?.localUrl) != null &&
              File((smallImg?.localUrl!)!).existsSync()) ||
          (CommonUtils.checkString(originalImg?.localUrl) != null &&
              File((originalImg?.localUrl!)!).existsSync())) {
        return _renderAllImage(
          smallLocalPath: smallImg?.localUrl ?? "",
          heroTag: heroTag,
          theme: theme,
          positionRadio: positionRadio,
          originLocalPath: originalImg?.localUrl,
        );
      }
    } catch (e) {
      // ignore: avoid_print
      Logger.info(e.toString());
      return _renderAllImage(
        heroTag: heroTag,
        theme: theme,
        isNetworkImage: true,
        smallImg: smallImg,
        positionRadio: positionRadio,
        originalImg: originalImg,
      );
    }

    if ((smallImg?.url ?? originalImg?.url) != null &&
        (smallImg?.url ?? originalImg?.url)!.isNotEmpty) {
      return _renderAllImage(
        heroTag: heroTag,
        theme: theme,
        isNetworkImage: true,
        positionRadio: positionRadio,
        smallImg: smallImg,
        originalImg: originalImg,
      );
    }

    return errorDisplay(context, theme);
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final theme = value.theme;
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;
    final heroTag =
        "${widget.message.msgID ?? widget.message.id ?? widget.message.timestamp ?? DateTime.now().millisecondsSinceEpoch}${widget.isFrom}";

    ImImage? originalImg = getImageFromList(ImImageTypes.original);
    ImImage? smallImg = getImageFromList(ImImageTypes.small);
    return ImUikitMessageReactionWrapper(
      chatModel: widget.chatModel,
      isShowJump: widget.isShowJump,
      clearJump: widget.clearJump,
      isFromSelf: widget.message.isSelf ?? true,
      isShowMessageReaction: widget.isShowMessageReaction ?? true,
      message: widget.message,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: constraints.maxWidth * (isDesktopScreen ? 0.4 : 0.5),
              minWidth: 64,
              maxHeight: 256,
            ),
            child: _renderImage(
              heroTag,
              theme,
              originalImg: originalImg,
              smallImg: smallImg,
            ),
          );
        },
      ),
    );
  }
}

class ImageClipper extends CustomClipper<RRect> {
  @override
  RRect getClip(Size size) {
    return RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, min(size.height, 256)),
      const Radius.circular(5),
    );
  }

  @override
  bool shouldReclip(CustomClipper<RRect> oldClipper) {
    return oldClipper != this;
  }
}
