import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/image/image_save.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/stat/stat.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_h.dart';
import 'package:PiliPlus/common/widgets/video_popup_menu.dart';
import 'package:PiliPlus/models/model_hot_video_item.dart';
import 'package:PiliPlus/utils/date_utils.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

// 视频卡片 - 相关推荐（竖卡：封面在上、文字在下）
class RelatedVideoCard extends StatelessWidget {
  const RelatedVideoCard({
    super.key,
    required this.videoItem,
    this.onRemove,
  });

  final HotVideoItemModel videoItem;
  final VoidCallback? onRemove;

  void onLongPress() => imageSaveDialog(
    title: videoItem.title,
    cover: videoItem.cover,
    bvid: videoItem.bvid,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Card(
          child: InkWell(
            onTap: () => pushVideoH(videoItem),
            onLongPress: onLongPress,
            onSecondaryTap: PlatformUtils.isMobile ? null : onLongPress,
            borderRadius: const .all(.circular(12)),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                AspectRatio(
                  aspectRatio: Style.aspectRatio,
                  child: LayoutBuilder(
                    builder: (context, boxConstraints) {
                      final maxWidth = boxConstraints.maxWidth;
                      final maxHeight = boxConstraints.maxHeight;
                      final progress = videoItem.progress;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          NetworkImgLayer(
                            src: videoItem.cover,
                            width: maxWidth,
                            height: maxHeight,
                            borderRadius: const .vertical(top: .circular(12)),
                          ),
                          if (videoItem.badge case final badge?)
                            PBadge(
                              text: badge,
                              top: 6,
                              right: 6,
                              type: switch (badge) {
                                '充电专属' => .error,
                                _ => .primary,
                              },
                            ),
                          if (progress != null && progress != 0)
                            PBadge(
                              text: progress == -1
                                  ? '已看完'
                                  : '${DurationUtils.formatDuration(progress)}/${DurationUtils.formatDuration(videoItem.duration)}',
                              right: 6,
                              bottom: 6,
                              type: .gray,
                            )
                          else if (videoItem.duration > 0)
                            PBadge(
                              text: DurationUtils.formatDuration(
                                videoItem.duration,
                              ),
                              right: 6,
                              bottom: 6,
                              type: .gray,
                            ),
                        ],
                      );
                    },
                  ),
                ),
                content(theme),
              ],
            ),
          ),
        ),
        Positioned(
          right: -5,
          bottom: -2,
          width: 29,
          height: 29,
          child: VideoPopupMenu(
            iconSize: 17,
            videoItem: videoItem,
            onRemove: onRemove,
          ),
        ),
      ],
    );
  }

  Widget content(ThemeData theme) {
    return Expanded(
      child: Padding(
        padding: const .fromLTRB(6, 5, 6, 5),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Expanded(
              child: Text(
                videoItem.title,
                maxLines: 2,
                overflow: .ellipsis,
                style: const TextStyle(height: 1.38),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    videoItem.owner.name ?? '',
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ),
                if (videoItem.pubdate case final pubdate? when pubdate != 0)
                  Text(
                    DateFormatUtils.dateFormat(pubdate),
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: theme.colorScheme.outline,
                    ),
                  ),
              ],
            ),
            if (videoItem.isLive != true) ...[
              const SizedBox(height: 2),
              Row(
                spacing: 8,
                children: [
                  StatWidget(type: .play, value: videoItem.stat.view),
                  StatWidget(type: .danmaku, value: videoItem.stat.danmu),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
