import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../utils/assets.dart';

class AdvancedMediaUploader extends StatefulWidget {
  final bool isProfile;

  final bool allowMultipleSelection;

  final Function(File?)? onFileSelected;

  final Function(List<File>)? onMultipleFilesSelected;

  final String? title;

  final String? subtitle;

  final String? existingImageUrl;

  final List<String>? existingImageUrls;

  final double? avatarSize;

  final double maxFileSizeMB;

  final List<String> allowedExtensions;

  final int? maxImageCount;

  const AdvancedMediaUploader({
    super.key,
    required this.isProfile,
    this.allowMultipleSelection = false,
    this.onFileSelected,
    this.onMultipleFilesSelected,
    this.title,
    this.subtitle,
    this.existingImageUrl,
    this.existingImageUrls,
    this.avatarSize,
    this.maxFileSizeMB = 5.0,
    this.allowedExtensions = const ['jpg', 'jpeg', 'png'],
    this.maxImageCount,
  }) : assert(
            (!allowMultipleSelection && onFileSelected != null) ||
                (allowMultipleSelection && onMultipleFilesSelected != null),
            'Provide appropriate callback for single or multiple selection mode');

  @override
  State<AdvancedMediaUploader> createState() => _AdvancedMediaUploaderState();
}

class _AdvancedMediaUploaderState extends State<AdvancedMediaUploader> {
  File? _selectedFile;
  final List<File> _selectedFiles = [];
  List<String> _existingUrls = [];
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // Initialize existing URLs for multiple selection
    if (widget.allowMultipleSelection && widget.existingImageUrls != null) {
      _existingUrls = List.from(widget.existingImageUrls!);
    }
  }

  /// Check and request necessary permissions
  Future<bool> _checkPermissions(ImageSource source) async {
    Permission permission;

    if (source == ImageSource.camera) {
      permission = Permission.camera;
    } else {
      // For gallery access
      if (Platform.isAndroid) {
        // Android 13+ uses different permissions
        if (await Permission.photos.isGranted) return true;
        if (await Permission.storage.isGranted) return true;

        var photosStatus = await Permission.photos.request();
        if (photosStatus.isGranted) return true;

        var storageStatus = await Permission.storage.request();
        return storageStatus.isGranted;
      } else {
        permission = Permission.photos;
      }
    }

    var status = await permission.status;
    if (status.isGranted) return true;

    if (status.isDenied) {
      status = await permission.request();
      return status.isGranted;
    }

    if (status.isPermanentlyDenied) {
      _showPermissionDialog();
      return false;
    }

    return false;
  }

  /// Show dialog when permission is permanently denied
  void _showPermissionDialog() {
    final locale = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(locale.permissionRequired),
        content: Text(locale.cameraPermissionMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(locale.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: Text(locale.settings),
          ),
        ],
      ),
    );
  }

  /// Show source selection dialog
  void _showSourceDialog() {
    final locale = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.lightGray,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            30.verticalSpace,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSourceOption(
                  icon: Icons.camera_alt,
                  label: locale.camera,
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                _buildSourceOption(
                  icon: Icons.photo_library,
                  label: locale.gallery,
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
            30.verticalSpace,
          ],
        ),
      ),
    );
  }

  /// Build source selection option
  Widget _buildSourceOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120.w,
        padding: EdgeInsets.symmetric(vertical: 20.h),
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: AppColors.primaryColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 40.w,
              color: AppColors.primaryColor,
            ),
            10.verticalSpace,
            Text(
              label,
              style: AppStyles.font14w600.copyWith(
                color: AppColors.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Pick image from source
  Future<void> _pickImage(ImageSource source) async {
    final locale = AppLocalizations.of(context);

    try {
      setState(() => _isLoading = true);

      // Check permissions
      bool hasPermission = await _checkPermissions(source);
      if (!hasPermission) {
        setState(() => _isLoading = false);
        return;
      }

      if (widget.allowMultipleSelection) {
        await _pickMultipleImages(source);
      } else {
        await _pickSingleImage(source);
      }
    } catch (e) {
      _showErrorMessage('${locale.failedToPickImage}: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// Pick single image
  Future<void> _pickSingleImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      final File file = File(pickedFile.path);

      // Validate file
      if (await _validateFile(file)) {
        setState(() {
          _selectedFile = file;
        });
        widget.onFileSelected?.call(file);
      }
    }
  }

  /// Pick multiple images
  Future<void> _pickMultipleImages(ImageSource source) async {
    // Check if we can add more images
    int currentCount = _selectedFiles.length + _existingUrls.length;
    int maxCount = widget.maxImageCount ?? 5;
    final locale = AppLocalizations.of(context);

    if (currentCount >= maxCount) {
      _showErrorMessage('${locale.maximumImagesAllowed} $maxCount');
      return;
    }

    List<XFile> pickedFiles = [];

    if (source == ImageSource.camera) {
      // For camera, pick one image at a time
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        pickedFiles.add(pickedFile);
      }
    } else {
      // For gallery, pick multiple images
      pickedFiles = await _picker.pickMultiImage(
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
    }

    if (pickedFiles.isNotEmpty) {
      List<File> validFiles = [];
      final locale = AppLocalizations.of(context);

      for (XFile pickedFile in pickedFiles) {
        // Check if we haven't exceeded the limit
        if (currentCount + validFiles.length >= maxCount) {
          _showErrorMessage('${locale.maximumImagesAllowed} $maxCount');
          break;
        }

        final File file = File(pickedFile.path);

        // Validate file
        if (await _validateFile(file)) {
          validFiles.add(file);
        }
      }

      if (validFiles.isNotEmpty) {
        setState(() {
          _selectedFiles.addAll(validFiles);
        });
        widget.onMultipleFilesSelected?.call(_selectedFiles);
      }
    }
  }

  /// Validate selected file
  Future<bool> _validateFile(File file) async {
    final locale = AppLocalizations.of(context);

    // Check if file exists
    if (!await file.exists()) {
      _showErrorMessage(locale.fileNotFound);
      return false;
    }

    // Check file size
    final int fileSizeInBytes = await file.length();
    final double fileSizeInMB = fileSizeInBytes / (1024 * 1024);

    if (fileSizeInMB > widget.maxFileSizeMB) {
      _showErrorMessage(
          '${locale.fileTooLargeMessage} ${widget.maxFileSizeMB}MB');
      return false;
    }

    // Check file extension
    final String fileName = file.path.toLowerCase();
    final bool isValidExtension = widget.allowedExtensions.any(
      (ext) => fileName.endsWith('.$ext'),
    );

    if (!isValidExtension) {
      _showErrorMessage(
          '${locale.invalidFileTypeMessage} ${widget.allowedExtensions.join(', ')}');
      return false;
    }

    return true;
  }

  /// Show error message
  void _showErrorMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.redColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
      );
    }
  }

  /// Remove selected file
  void _removeFile() {
    if (widget.allowMultipleSelection) {
      setState(() {
        _selectedFiles.clear();
      });
      widget.onMultipleFilesSelected?.call(_selectedFiles);
    } else {
      setState(() {
        _selectedFile = null;
      });
      widget.onFileSelected?.call(null);
    }
  }

  /// Remove specific file from multiple selection
  void _removeSpecificFile(int index, {bool isExisting = false}) {
    setState(() {
      if (isExisting) {
        _existingUrls.removeAt(index);
      } else {
        _selectedFiles.removeAt(index);
      }
    });

    if (widget.allowMultipleSelection) {
      widget.onMultipleFilesSelected?.call(_selectedFiles);
    }
  }

  /// Get readable file size
  String _getReadableFileSize(File file) {
    final int bytes = file.lengthSync();
    final double kb = bytes / 1024;
    if (kb < 1024) {
      return '${kb.toStringAsFixed(0)} KB';
    }
    return '${(kb / 1024).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    if (widget.isProfile) {
      return _buildProfileUploader(locale);
    } else if (widget.allowMultipleSelection) {
      return _buildMultipleIdentityUploader(locale);
    } else {
      return _buildIdentityUploader(locale);
    }
  }

  /// Build profile uploader (circular avatar)
  Widget _buildProfileUploader(AppLocalizations locale) {
    final double size = 110.w;
    return GestureDetector(
      onTap: _isLoading ? null : _showSourceDialog,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              // border: Border.all(
              //   color: AppColors.grey.withOpacity(0.3),
              //   width: 1.w,
              // ),
              color: AppColors.backgroundColor,
            ),
            child: ClipOval(
              child: _buildImageContent(size),
            ),
          ),

          // Loading indicator
          if (_isLoading)
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withOpacity(0.3),
              ),
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),

          // Remove button
          if (_selectedFile != null)
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                onTap: _removeFile,
                child: Container(
                  width: 30.w,
                  height: 30.w,
                  decoration: BoxDecoration(
                    color: AppColors.redColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 2.w,
                    ),
                  ),
                  child: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 16.w,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Build identity uploader (container)
  Widget _buildIdentityUploader(AppLocalizations locale) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.title != null)
          Text(
            widget.title!,
            style: AppStyles.font16w600.copyWith(
              color: AppColors.blackColor,
            ),
          ),
        if (widget.subtitle != null) ...[
          8.verticalSpace,
          Text(
            widget.subtitle!,
            style: AppStyles.font14w600.copyWith(
              color: AppColors.darkGray,
            ),
          ),
        ],
        16.verticalSpace,
        GestureDetector(
          onTap: _isLoading ? null : _showSourceDialog,
          child: DottedBorder(
            options: RoundedRectDottedBorderOptions(
              radius: Radius.circular(12.r),
              color: _selectedFile != null
                  ? AppColors.primaryColor
                  : AppColors.grey,
              dashPattern: const [6, 3], // Adjust the dash and gap lengths
            ),
            child: Container(
              width: double.infinity,
              height: _selectedFile != null ||
                      (widget.existingImageUrl != null &&
                          widget.existingImageUrl!.isNotEmpty)
                  ? 200.h
                  : 150.h,
              decoration: BoxDecoration(
                // color: _selectedFile != null
                //     ? AppColors.primaryColor.withOpacity(0.05)
                //     : AppColors.white700,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _selectedFile != null ||
                          (widget.existingImageUrl != null &&
                              widget.existingImageUrl!.isNotEmpty)
                      ? _buildSelectedFilePreview()
                      : _buildUploadPlaceholder(locale),
            ),
          ),
        ),
      ],
    );
  }

  /// Build multiple identity uploader (container with grid)
  Widget _buildMultipleIdentityUploader(AppLocalizations locale) {
    bool hasImages = _selectedFiles.isNotEmpty || _existingUrls.isNotEmpty;
    int totalImages = _selectedFiles.length + _existingUrls.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.title != null)
          Text(
            widget.title!,
            style: AppStyles.font16w600.copyWith(
              color: AppColors.blackColor,
            ),
          ),

        if (widget.subtitle != null) ...[
          8.verticalSpace,
          Text(
            widget.subtitle!,
            style: AppStyles.font14w600.copyWith(
              color: AppColors.darkGray,
            ),
          ),
        ],
        16.verticalSpace,
        // Upload Area
        GestureDetector(
          onTap: _isLoading || totalImages >= (widget.maxImageCount ?? 5)
              ? null
              : _showSourceDialog,
          child: DottedBorder(
            options: RoundedRectDottedBorderOptions(
              color: hasImages ? AppColors.primaryColor : AppColors.white700,
              radius: Radius.circular(12.r),
              dashPattern: const [6, 3],
            ),
            child: Container(
              width: double.infinity,
              height: hasImages ? 120.h : 150.h,
              decoration: BoxDecoration(
                color: hasImages
                    ? AppColors.primaryColor.withOpacity(0.05)
                    : AppColors.lightGray.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : hasImages
                      ? _buildAddMoreButton(totalImages)
                      : _buildUploadPlaceholder(locale),
            ),
          ),
        ),
        // Selected Images Grid
        if (hasImages) ...[
          16.verticalSpace,
          Text(
            '${locale.selectedImages} ($totalImages/${widget.maxImageCount ?? 5})',
            style: AppStyles.font14w600.copyWith(
              color: AppColors.blackColor,
            ),
          ),
          12.verticalSpace,
          _buildImagesGrid(),
        ],
      ],
    );
  }

  /// Build add more button
  Widget _buildAddMoreButton(int totalImages) {
    int maxCount = widget.maxImageCount ?? 5;
    bool canAddMore = totalImages < maxCount;
    final locale = AppLocalizations.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            canAddMore ? Icons.add_photo_alternate : Icons.check_circle,
            size: 40.w,
            color: canAddMore ? AppColors.primaryColor : AppColors.lightGray,
          ),
          8.verticalSpace,
          Text(
            canAddMore ? locale.addMoreImages : locale.maximumImagesReached,
            style: AppStyles.font14w600.copyWith(
              color: canAddMore ? AppColors.primaryColor : AppColors.lightGray,
            ),
          ),
          if (canAddMore) ...[
            4.verticalSpace,
            Text(
              '${maxCount - totalImages} ${locale.moreAllowed}',
              style: AppStyles.font12w500.copyWith(),
            ),
          ],
        ],
      ),
    );
  }

  /// Build images grid
  Widget _buildImagesGrid() {
    List<Widget> imageWidgets = [];

    // Add existing images from URLs
    for (int i = 0; i < _existingUrls.length; i++) {
      imageWidgets.add(_buildImageGridItem(
        index: i,
        isExisting: true,
        imageUrl: _existingUrls[i],
      ));
    }

    // Add selected files
    for (int i = 0; i < _selectedFiles.length; i++) {
      imageWidgets.add(_buildImageGridItem(
        index: i,
        isExisting: false,
        file: _selectedFiles[i],
      ));
    }

    return Wrap(
      spacing: 8.w,
      runSpacing: 8.w,
      children: imageWidgets,
    );
  }

  /// Build individual image grid item
  Widget _buildImageGridItem({
    required int index,
    required bool isExisting,
    String? imageUrl,
    File? file,
  }) {
    return Container(
      width: 80.w,
      height: 80.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: AppColors.primaryColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(7.r),
            child: isExisting && imageUrl != null
                ? Image.network(
                    imageUrl,
                    width: 80.w,
                    height: 80.w,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: AppColors.lightGray.withOpacity(0.3),
                        child: Icon(
                          Icons.error,
                          size: 30.w,
                          color: AppColors.redColor,
                        ),
                      );
                    },
                  )
                : file != null
                    ? Image.file(
                        file,
                        width: 80.w,
                        height: 80.w,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        color: AppColors.lightGray.withOpacity(0.3),
                        child: Icon(
                          Icons.image,
                          size: 30.w,
                          color: AppColors.lightGray,
                        ),
                      ),
          ),

          // Remove button
          Positioned(
            top: 2.w,
            right: 2.w,
            child: GestureDetector(
              onTap: () => _removeSpecificFile(index, isExisting: isExisting),
              child: Container(
                width: 20.w,
                height: 20.w,
                decoration: const BoxDecoration(
                  color: AppColors.redColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 12.w,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build image content for both types
  Widget _buildImageContent(double size) {
    if (_selectedFile != null) {
      return Image.file(
        _selectedFile!,
        width: size,
        height: size,
        fit: BoxFit.cover,
      );
    } else if (widget.existingImageUrl != null &&
        widget.existingImageUrl!.isNotEmpty) {
      return Image.network(
        widget.existingImageUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return SvgPicture.asset(
            Assets.user,
            height: size * 0.6,
            color: AppColors.lightGray,
          );
        },
      );
    } else {
      // Show regular/default image for profile when existingImageUrl is null
      return widget.isProfile
          ? Image.asset(
              Assets.pick,
              // height: size * 0.6,
              // color: AppColors.lightGray,
        fit: BoxFit.fill,
            )
          : Icon(
              Icons.insert_drive_file,
              size: size * 0.4,
              color: AppColors.lightGray,
            );
    }
  }

  /// Build selected file preview for identity type
  Widget _buildSelectedFilePreview() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10.r),
          child: _selectedFile != null
              ? Image.file(
                  _selectedFile!,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                )
              : Image.network(
                  widget.existingImageUrl!,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppColors.lightGray.withOpacity(0.3),
                      child: Icon(
                        Icons.error,
                        size: 50.w,
                        color: AppColors.redColor,
                      ),
                    );
                  },
                ),
        ),

        // File info overlay
        if (_selectedFile != null)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.7),
                    Colors.transparent,
                  ],
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(10.r),
                ),
              ),
              child: Text(
                _getReadableFileSize(_selectedFile!),
                style: AppStyles.font12w500.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ),

        // Remove button
        Positioned(
          top: 8.w,
          right: 8.w,
          child: GestureDetector(
            onTap: _removeFile,
            child: Container(
              width: 30.w,
              height: 30.w,
              decoration: BoxDecoration(
                color: AppColors.redColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withOpacity(0.2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Icon(
                Icons.close,
                color: Colors.white,
                size: 16.w,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Build upload placeholder for identity type
  Widget _buildUploadPlaceholder(AppLocalizations locale) {
    final locale = AppLocalizations.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(
          Assets.upload,
          height: 25.w,
          color: AppColors.grey500,
        ),
        16.verticalSpace,
        Text(
          locale.clickUploadImage,
          style: AppStyles.font16w600.copyWith(
            color: AppColors.grey500,
          ),
        ),
        8.verticalSpace,
        Text(
          '${locale.maximumSize}  ${widget.maxFileSizeMB}MB',
          style: AppStyles.font12w500.copyWith(
            color: AppColors.darkGray,
          ),
        ),
      ],
    );
  }
}
