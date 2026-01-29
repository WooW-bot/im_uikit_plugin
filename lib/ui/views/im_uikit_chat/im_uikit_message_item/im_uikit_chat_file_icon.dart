// ignore_for_file: must_be_immutable

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';

class ImUikitFileIcon extends ImUikitStatelessWidget {
  final String? fileFormat;
  final double? size;

  ImUikitFileIcon({this.size, this.fileFormat, super.key});

  Map fileMap = {
    "doc": "images/word.png",
    "docx": "images/word.png",
    "ppt": "images/ppt.png",
    "pptx": "images/ppt.png",
    "xls": "images/excel.png",
    "xlsx": "images/excel.png",
    "pdf": "images/pdf.png",
    "zip": "images/zip.png",
    "rar": "images/zip.png",
    "7z": "images/zip.png",
    "tar": "images/zip.png",
    "gz": "images/zip.png",
    "xz": "images/zip.png",
    "bz2": "images/zip.png",
    "txt": "images/txt.png",
    "jpg": "images/image_icon.png",
    "bmp": "images/image_icon.png",
    "gif": "images/image_icon.png",
    "png": "images/image_icon.png",
    "jpeg": "images/image_icon.png",
    "tif": "images/image_icon.png",
    "wmf": "images/image_icon.png",
    "dib": "images/image_icon.png",
    "mp4": "images/video_icon.png",
    "avi": "images/video_icon.png",
    "mov": "images/video_icon.png",
    "wmv": "images/video_icon.png",
    "flv": "images/video_icon.png",
  };

  Widget _getFileIcon() {
    return Image.asset(
      fileMap[fileFormat?.toLowerCase()] ?? "images/unknown.png",
      package: 'tencent_cloud_chat_uikit',
    );
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    return SizedBox(
      height: size ?? 50,
      width: size ?? 50,
      child: Container(padding: const EdgeInsets.all(4), child: _getFileIcon()),
    );
  }
}
