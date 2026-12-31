// Copyright 2019 The FlutterCandies author. All rights reserved.
// Use of this source code is governed by an Apache license that can be found
// in the LICENSE file.

import 'package:material_ui/material_ui.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';
import 'package:wechat_camera_picker/wechat_camera_picker.dart';

import 'extensions.dart';

Future<AssetEntity?> _pickFromCamera(BuildContext c) {
  return CameraPicker.pickFromCamera(
    c,
    pickerConfig: const CameraPickerConfig(enableRecording: true),
  );
}

/// Define a regular pick method.
class PickMethod {
  const PickMethod({
    required this.icon,
    required this.name,
    required this.description,
    required this.method,
    this.onLongPress,
  });

  factory PickMethod.common(BuildContext context, int maxAssetsCount) {
    return PickMethod(
      icon: '📹',
      name: context.l10n.pickMethodCommonName,
      description: context.l10n.pickMethodCommonDescription,
      method: (BuildContext context, List<AssetEntity> assets) {
        return AssetPicker.pickAssets(
          context,
          pickerConfig: AssetPickerConfig(
            maxAssets: maxAssetsCount,
            selectedAssets: assets,
          ),
        );
      },
    );
  }

  factory PickMethod.image(BuildContext context, int maxAssetsCount) {
    return PickMethod(
      icon: '🖼️',
      name: context.l10n.pickMethodImageName,
      description: context.l10n.pickMethodImageDescription,
      method: (BuildContext context, List<AssetEntity> assets) {
        return AssetPicker.pickAssets(
          context,
          pickerConfig: AssetPickerConfig(
            maxAssets: maxAssetsCount,
            selectedAssets: assets,
            requestType: RequestType.image,
          ),
        );
      },
    );
  }

  factory PickMethod.video(BuildContext context, int maxAssetsCount) {
    return PickMethod(
      icon: '🎞',
      name: context.l10n.pickMethodVideoName,
      description: context.l10n.pickMethodVideoDescription,
      method: (BuildContext context, List<AssetEntity> assets) {
        return AssetPicker.pickAssets(
          context,
          pickerConfig: AssetPickerConfig(
            maxAssets: maxAssetsCount,
            selectedAssets: assets,
            requestType: RequestType.video,
          ),
        );
      },
    );
  }

  factory PickMethod.audio(BuildContext context, int maxAssetsCount) {
    return PickMethod(
      icon: '🎶',
      name: context.l10n.pickMethodAudioName,
      description: context.l10n.pickMethodAudioDescription,
      method: (BuildContext context, List<AssetEntity> assets) {
        return AssetPicker.pickAssets(
          context,
          pickerConfig: AssetPickerConfig(
            maxAssets: maxAssetsCount,
            selectedAssets: assets,
            requestType: RequestType.audio,
          ),
        );
      },
    );
  }

  factory PickMethod.livePhoto(BuildContext context, int maxAssetsCount) {
    return PickMethod(
      icon: '🎬',
      name: context.l10n.pickMethodLivePhotoName,
      description: context.l10n.pickMethodLivePhotoDescription,
      method: (BuildContext context, List<AssetEntity> assets) {
        return AssetPicker.pickAssets(
          context,
          pickerConfig: AssetPickerConfig(
            maxAssets: maxAssetsCount,
            selectedAssets: assets,
            requestType: RequestType.image,
            filterOptions: CustomFilter.sql(
              where:
                  '${CustomColumns.base.mediaType} = 1'
                  ' AND '
                  '${CustomColumns.darwin.mediaSubtypes} & (1 << 3) = (1 << 3)',
            ),
          ),
        );
      },
    );
  }

  factory PickMethod.camera({
    required BuildContext context,
    required int maxAssetsCount,
    required Function(BuildContext, AssetEntity) handleResult,
  }) {
    return PickMethod(
      icon: '📷',
      name: context.l10n.pickMethodCameraName,
      description: context.l10n.pickMethodCameraDescription,
      method: (BuildContext context, List<AssetEntity> assets) {
        const AssetPickerTextDelegate textDelegate = AssetPickerTextDelegate();
        return AssetPicker.pickAssets(
          context,
          pickerConfig: AssetPickerConfig(
            maxAssets: maxAssetsCount,
            selectedAssets: assets,
            specialItems: [
              SpecialItem(
                position: SpecialItemPosition.prepend,
                builder:
                    (
                      BuildContext context,
                      AssetPathEntity? path,
                      PermissionState permissionState,
                    ) {
                      if (path?.isAll != true) {
                        return null;
                      }
                      return Semantics(
                        label: textDelegate.sActionUseCameraHint,
                        button: true,
                        onTapHint: textDelegate.sActionUseCameraHint,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () async {
                            Feedback.forTap(context);
                            final AssetEntity? result = await _pickFromCamera(
                              context,
                            );
                            if (result != null) {
                              handleResult(context, result);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(28.0),
                            color: Theme.of(context).dividerColor,
                            child: const FittedBox(
                              fit: BoxFit.fill,
                              child: Icon(Icons.camera_enhance),
                            ),
                          ),
                        ),
                      );
                    },
              ),
            ],
          ),
        );
      },
    );
  }

  factory PickMethod.cameraAndStay(BuildContext context, int maxAssetsCount) {
    return PickMethod(
      icon: '📸',
      name: context.l10n.pickMethodCameraAndStayName,
      description: context.l10n.pickMethodCameraAndStayDescription,
      method: (BuildContext context, List<AssetEntity> assets) {
        const AssetPickerTextDelegate textDelegate = AssetPickerTextDelegate();
        return AssetPicker.pickAssets(
          context,
          pickerConfig: AssetPickerConfig(
            maxAssets: maxAssetsCount,
            selectedAssets: assets,
            specialItems: [
              SpecialItem(
                position: SpecialItemPosition.prepend,
                builder:
                    (
                      BuildContext context,
                      AssetPathEntity? path,
                      PermissionState permissionState,
                    ) {
                      if (path?.isAll != true) {
                        return null;
                      }
                      return Semantics(
                        label: textDelegate.sActionUseCameraHint,
                        button: true,
                        onTapHint: textDelegate.sActionUseCameraHint,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () async {
                            final AssetEntity? result = await _pickFromCamera(
                              context,
                            );
                            if (result == null) {
                              return;
                            }
                            final picker = context
                                .findAncestorWidgetOfExactType<
                                  AssetPicker<
                                    AssetEntity,
                                    AssetPathEntity,
                                    DefaultAssetPickerBuilderDelegate
                                  >
                                >()!;
                            final p = picker.builder.provider;
                            await p.switchPath(
                              PathWrapper<AssetPathEntity>(
                                path: await p.currentPath!.path
                                    .obtainForNewProperties(),
                              ),
                            );
                            p.selectAsset(result);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(28.0),
                            color: Theme.of(context).dividerColor,
                            child: const FittedBox(
                              fit: BoxFit.fill,
                              child: Icon(Icons.camera_enhance),
                            ),
                          ),
                        ),
                      );
                    },
              ),
            ],
          ),
        );
      },
    );
  }

  factory PickMethod.threeItemsGrid(BuildContext context, int maxAssetsCount) {
    return PickMethod(
      icon: '🔲',
      name: context.l10n.pickMethodThreeItemsGridName,
      description: context.l10n.pickMethodThreeItemsGridDescription,
      method: (BuildContext context, List<AssetEntity> assets) {
        return AssetPicker.pickAssets(
          context,
          pickerConfig: AssetPickerConfig(
            gridCount: 3,
            pageSize: 120,
            maxAssets: maxAssetsCount,
            selectedAssets: assets,
            requestType: RequestType.all,
          ),
        );
      },
    );
  }

  factory PickMethod.customFilterOptions(
    BuildContext context,
    int maxAssetsCount,
  ) {
    return PickMethod(
      icon: '⏳',
      name: context.l10n.pickMethodCustomFilterOptionsName,
      description: context.l10n.pickMethodCustomFilterOptionsDescription,
      method: (BuildContext context, List<AssetEntity> assets) {
        return AssetPicker.pickAssets(
          context,
          pickerConfig: AssetPickerConfig(
            maxAssets: maxAssetsCount,
            selectedAssets: assets,
            requestType: RequestType.video,
            filterOptions: FilterOptionGroup(
              videoOption: const FilterOption(
                durationConstraint: DurationConstraint(
                  max: Duration(minutes: 1),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  factory PickMethod.prependItem(BuildContext context, int maxAssetsCount) {
    return PickMethod(
      icon: '➕',
      name: context.l10n.pickMethodPrependItemName,
      description: context.l10n.pickMethodPrependItemDescription,
      method: (BuildContext context, List<AssetEntity> assets) {
        return AssetPicker.pickAssets(
          context,
          pickerConfig: AssetPickerConfig(
            maxAssets: maxAssetsCount,
            selectedAssets: assets,
            specialItems: [
              SpecialItem(
                position: SpecialItemPosition.prepend,
                builder:
                    (
                      BuildContext context,
                      AssetPathEntity? path,
                      PermissionState permissionState,
                    ) {
                      return const Center(
                        child: Text(
                          'Custom Widget',
                          textAlign: TextAlign.center,
                        ),
                      );
                    },
              ),
            ],
          ),
        );
      },
    );
  }

  factory PickMethod.multiSpecialItems(
    BuildContext context,
    int maxAssetsCount,
  ) {
    return PickMethod(
      icon: '💡',
      name: context.l10n.pickMethodMultiSpecialItemsName,
      description: context.l10n.pickMethodMultiSpecialItemsDescription,
      method: (BuildContext context, List<AssetEntity> assets) {
        return AssetPicker.pickAssets(
          context,
          pickerConfig: AssetPickerConfig(
            maxAssets: maxAssetsCount,
            selectedAssets: assets,
            specialItems: [
              SpecialItem(
                position: SpecialItemPosition.prepend,
                builder:
                    (
                      BuildContext context,
                      AssetPathEntity? path,
                      PermissionState permissionState,
                    ) {
                      return const Center(
                        child: Text(
                          'Prepand Widget',
                          textAlign: TextAlign.center,
                        ),
                      );
                    },
              ),
              SpecialItem(
                position: SpecialItemPosition.append,
                builder:
                    (
                      BuildContext context,
                      AssetPathEntity? path,
                      PermissionState permissionState,
                    ) {
                      return const Center(
                        child: Text(
                          'Append Widget',
                          textAlign: TextAlign.center,
                        ),
                      );
                    },
              ),
              //builder which return null will not be shown.
              SpecialItem(
                position: SpecialItemPosition.append,
                builder:
                    (
                      BuildContext context,
                      AssetPathEntity? path,
                      PermissionState permissionState,
                    ) {
                      return null;
                    },
              ),
              SpecialItem(
                position: SpecialItemPosition.prepend,
                builder:
                    (
                      BuildContext context,
                      AssetPathEntity? path,
                      PermissionState permissionState,
                    ) {
                      return null;
                    },
              ),
            ],
          ),
        );
      },
    );
  }

  factory PickMethod.noPreview(BuildContext context, int maxAssetsCount) {
    return PickMethod(
      icon: '👁️‍🗨️',
      name: context.l10n.pickMethodNoPreviewName,
      description: context.l10n.pickMethodNoPreviewDescription,
      method: (BuildContext context, List<AssetEntity> assets) {
        return AssetPicker.pickAssets(
          context,
          pickerConfig: AssetPickerConfig(
            maxAssets: maxAssetsCount,
            selectedAssets: assets,
            specialPickerType: SpecialPickerType.noPreview,
          ),
        );
      },
    );
  }

  factory PickMethod.keepScrollOffset({
    required BuildContext context,
    required DefaultAssetPickerBuilderDelegate Function() delegate,
    required Function(PermissionState state) onPermission,
    GestureLongPressCallback? onLongPress,
  }) {
    return PickMethod(
      icon: '💾',
      name: context.l10n.pickMethodKeepScrollOffsetName,
      description: context.l10n.pickMethodKeepScrollOffsetDescription,
      method: (BuildContext context, List<AssetEntity> assets) async {
        final PermissionState ps = await PhotoManager.requestPermissionExtend();
        if (ps != PermissionState.authorized && ps != PermissionState.limited) {
          throw StateError('Permission state error with $ps.');
        }
        onPermission(ps);
        return AssetPicker.pickAssetsWithDelegate(
          context,
          delegate: delegate(),
        );
      },
      onLongPress: onLongPress,
    );
  }

  factory PickMethod.changeLanguages(BuildContext context, int maxAssetsCount) {
    return PickMethod(
      icon: '🔤',
      name: context.l10n.pickMethodChangeLanguagesName,
      description: context.l10n.pickMethodChangeLanguagesDescription,
      method: (BuildContext context, List<AssetEntity> assets) {
        return AssetPicker.pickAssets(
          context,
          pickerConfig: AssetPickerConfig(
            maxAssets: maxAssetsCount,
            selectedAssets: assets,
            textDelegate: const EnglishAssetPickerTextDelegate(),
          ),
        );
      },
    );
  }

  factory PickMethod.preventGIFPicked(
    BuildContext context,
    int maxAssetsCount,
  ) {
    return PickMethod(
      icon: '🈲',
      name: context.l10n.pickMethodPreventGIFPickedName,
      description: context.l10n.pickMethodPreventGIFPickedDescription,
      method: (BuildContext context, List<AssetEntity> assets) {
        return AssetPicker.pickAssets(
          context,
          pickerConfig: AssetPickerConfig(
            maxAssets: maxAssetsCount,
            selectedAssets: assets,
            selectPredicate: (BuildContext c, AssetEntity a, bool isSelected) {
              debugPrint('Asset title: ${a.title}');
              return a.title?.endsWith('.gif') != true;
            },
          ),
        );
      },
    );
  }

  factory PickMethod.customizableTheme(
    BuildContext context,
    int maxAssetsCount,
  ) {
    return PickMethod(
      icon: '🎨',
      name: context.l10n.pickMethodCustomizableThemeName,
      description: context.l10n.pickMethodCustomizableThemeDescription,
      method: (BuildContext context, List<AssetEntity> assets) {
        return AssetPicker.pickAssets(
          context,
          pickerConfig: AssetPickerConfig(
            maxAssets: maxAssetsCount,
            selectedAssets: assets,
            pickerTheme: AssetPicker.themeData(
              Colors.lightBlueAccent,
              light: true,
            ),
          ),
        );
      },
    );
  }

  factory PickMethod.pathNameBuilder(BuildContext context, int maxAssetsCount) {
    return PickMethod(
      icon: '🈸',
      name: context.l10n.pickMethodPathNameBuilderName,
      description: context.l10n.pickMethodPathNameBuilderDescription,
      method: (BuildContext context, List<AssetEntity> assets) {
        return AssetPicker.pickAssets(
          context,
          pickerConfig: AssetPickerConfig(
            maxAssets: maxAssetsCount,
            selectedAssets: assets,
            pathNameBuilder: (AssetPathEntity path) => '${path.name}🍭',
          ),
        );
      },
    );
  }

  factory PickMethod.disableLivePhoto(
    BuildContext context,
    int maxAssetsCount,
  ) {
    return PickMethod(
      icon: '❄️',
      name: context.l10n.pickMethodDisableLivePhotoName,
      description: context.l10n.pickMethodDisableLivePhotoDescription,
      method: (BuildContext context, List<AssetEntity> assets) {
        return AssetPicker.pickAssets(
          context,
          pickerConfig: AssetPickerConfig(
            maxAssets: maxAssetsCount,
            selectedAssets: assets,
            enableLivePhoto: false,
          ),
        );
      },
    );
  }

  final String icon;
  final String name;
  final String description;

  /// The core function that defines how to use the picker.
  final Future<List<AssetEntity>?> Function(
    BuildContext context,
    List<AssetEntity> selectedAssets,
  )
  method;

  final GestureLongPressCallback? onLongPress;
}
