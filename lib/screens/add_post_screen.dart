
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../services/cloudinary_service.dart';
import '../services/database_service.dart';
import '../theme/plantpal_colors.dart';

// Count words in the post description.
int _countPostWords(String text) {
  return RegExp(r'\S+').allMatches(text).length;
}

// Prevent users from entering more than 10,000 words.
class _PostWordLimitFormatter extends TextInputFormatter {
  const _PostWordLimitFormatter({
    required this.onLimitReached,
  });

  final VoidCallback onLimitReached;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (_countPostWords(newValue.text) > 10000) {
      onLimitReached();
      return oldValue;
    }

    return newValue;
  }
}

class AddPostScreen extends StatefulWidget {
  const AddPostScreen({super.key});

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  final _databaseService = DatabaseService();
  final _cloudinaryService = CloudinaryService();
  final _imagePicker = ImagePicker();

  final List<XFile> _selectedImages = [];

  bool _isPosting = false;
  bool _isSelectingImage = false;
  bool _showPhotoTips = true;
  bool _wordLimitWarningQueued = false;

  int _descriptionWordCount = 0;

  static const int _maxPhotos = 5;
  static const int _maxImageBytes = 10 * 1024 * 1024;
  static const int _maxWords = 10000;

  static const Color _forest = PlantPalColors.forest;

  bool get _busy => _isPosting || _isSelectingImage;

  // Colors automatically change based on appearance.
  Color get _background => PlantPalColors.background(context);
  Color get _card => PlantPalColors.card(context);
  Color get _text => PlantPalColors.text(context);
  Color get _secondary => PlantPalColors.secondaryText(context);
  Color get _accent => PlantPalColors.accent(context);
  Color get _border => PlantPalColors.border(context);
  Color get _soft => PlantPalColors.softBackground(context);

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // Display messages to the user.
  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Warn when a user attempts to exceed the word limit.
  void _warnWordLimit() {
    if (_wordLimitWarningQueued) return;

    _wordLimitWarningQueued = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _wordLimitWarningQueued = false;

      if (!mounted) return;

      _showMessage(
        'You have reached the 10,000-word limit. '
        'Remove words before adding more.',
      );
    });
  }

  // Check file size and image format.
  Future<bool> _validateImage(XFile image) async {
    try {
      final size = await image.length();

      if (size == 0 || size > _maxImageBytes) {
        _showMessage(
          'Each picture must be larger than 0 bytes '
          'and no more than 10 MB.',
        );
        return false;
      }

      final extension = image.name.split('.').last.toLowerCase();

      const allowed = {
        'jpg',
        'jpeg',
        'png',
        'heic',
        'heif',
        'webp',
      };

      if (!allowed.contains(extension)) {
        _showMessage(
          'Choose a JPG, PNG, HEIC, HEIF, or WebP picture.',
        );
        return false;
      }

      return true;
    } catch (e) {
      _showMessage('Unable to check this picture: $e');
      return false;
    }
  }

  // Add valid images to the selected photos.
  Future<void> _addSelectedImages(List<XFile> images) async {
    var added = 0;
    var skipped = 0;

    for (final image in images) {
      if (!mounted) return;

      if (_selectedImages.length >= _maxPhotos) {
        skipped++;
        continue;
      }

      if (_selectedImages.any(
        (selected) => selected.path == image.path,
      )) {
        skipped++;
        continue;
      }

      if (!await _validateImage(image)) {
        skipped++;
        continue;
      }

      if (!mounted) return;

      setState(() {
        _selectedImages.add(image);
      });

      added++;
    }

    if (skipped > 0) {
      _showMessage(
        'Added $added picture(s). Some were skipped. '
        'You can use up to 5 pictures.',
      );
    }
  }

  // Select multiple photos from the gallery.
  Future<void> _pickImageFromGallery() async {
    if (_busy) return;

    if (_selectedImages.length >= _maxPhotos) {
      _showMessage('You already have 5 pictures.');
      return;
    }

    setState(() {
      _isSelectingImage = true;
    });

    try {
      final images = await _imagePicker.pickMultiImage(
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (!mounted || images.isEmpty) return;

      await _addSelectedImages(images);
    } catch (e) {
      _showMessage('Unable to select pictures: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSelectingImage = false;
        });
      }
    }
  }

  // Review a photo after taking it.
  // Responsive layout prevents overflow on smaller screens.
  Future<String?> _reviewCapturedPhoto(XFile image) async {
    final bytes = await image.readAsBytes();

    if (!mounted) return null;

    return showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final screenSize = MediaQuery.sizeOf(dialogContext);

        return Dialog(
          backgroundColor: _card,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 420,
              maxHeight: screenSize.height * 0.85,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'How does your picture look?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _text,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Photo preview.
                  SizedBox(
                    width: double.infinity,
                    height: screenSize.height * 0.38,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: InteractiveViewer(
                        minScale: 1,
                        maxScale: 4,
                        child: Center(
                          child: Image.memory(
                            bytes,
                            fit: BoxFit.contain,
                            errorBuilder: (
                              context,
                              error,
                              stackTrace,
                            ) {
                              return Text(
                                'Unable to display the preview.',
                                style: TextStyle(color: _text),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'You can use this picture even if '
                    'the lighting is not perfect.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _secondary,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Buttons wrap on smaller screens.
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 10,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext, 'cancel');
                        },
                        child: const Text('Cancel'),
                      ),

                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(dialogContext, 'retake');
                        },
                        icon: const Icon(
                          Icons.refresh,
                          size: 18,
                        ),
                        label: const Text('Retake'),
                      ),

                      FilledButton.icon(
                        onPressed: () {
                          Navigator.pop(dialogContext, 'use');
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: _forest,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(
                          Icons.check,
                          size: 18,
                        ),
                        label: const Text('Use Photo'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Take a photo and allow retaking it.
  Future<void> _takePhoto() async {
    if (_busy) return;

    if (_selectedImages.length >= _maxPhotos) {
      _showMessage('You can add up to 5 pictures per post.');
      return;
    }

    setState(() {
      _isSelectingImage = true;
    });

    try {
      bool takingPhoto = true;

      while (takingPhoto && mounted) {
        final image = await _imagePicker.pickImage(
          source: ImageSource.camera,
          imageQuality: 80,
          maxWidth: 1600,
        );

        if (!mounted || image == null) break;

        if (!await _validateImage(image)) break;
        if (!mounted) break;

        final decision = await _reviewCapturedPhoto(image);

        if (!mounted) break;

        if (decision == 'use') {
          await _addSelectedImages([image]);
          takingPhoto = false;
        } else if (decision == 'retake') {
          takingPhoto = true;
        } else {
          takingPhoto = false;
        }
      }
    } catch (e) {
      _showMessage(
        'Could not open the camera. '
        'Check camera permissions or use Gallery. $e',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSelectingImage = false;
        });
      }
    }
  }

  // Remove one selected photo.
  void _removeImage(int index) {
    if (_busy) return;

    if (index < 0 || index >= _selectedImages.length) {
      return;
    }

    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  // Open a larger photo preview.
  Future<void> _openPhotoPreview(XFile image) async {
    try {
      final bytes = await image.readAsBytes();

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return Dialog(
            backgroundColor: Colors.black,
            insetPadding: const EdgeInsets.all(12),
            child: Stack(
              children: [
                SizedBox(
                  width: double.infinity,
                  height:
                      MediaQuery.sizeOf(dialogContext).height * 0.75,
                  child: InteractiveViewer(
                    minScale: 1,
                    maxScale: 5,
                    child: Center(
                      child: Image.memory(
                        bytes,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),

                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () =>
                        Navigator.pop(dialogContext),
                    icon: const Icon(Icons.close),
                  ),
                ),
              ],
            ),
          );
        },
      );
    } catch (e) {
      _showMessage('Could not open picture: $e');
    }
  }

  // Upload all pictures to Cloudinary,
  // then save the Community post to Firebase.
  Future<void> _createPost() async {
    if (_busy) return;

    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (title.isEmpty || description.isEmpty) {
      _showMessage('Please enter a title and description.');
      return;
    }

    if (title.length > 100) {
      _showMessage('Title cannot exceed 100 characters.');
      return;
    }

    // Validate word count before posting.
    if (_countPostWords(description) > _maxWords) {
      _showMessage(
        'Description cannot exceed 10,000 words.',
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      _showMessage('Please sign in to create a post.');
      return;
    }

    setState(() {
      _isPosting = true;
    });

    try {
      final imageUrls = <String>[];

      for (final image in _selectedImages) {
        if (!await _validateImage(image)) {
          return;
        }

        final imageUrl =
            await _cloudinaryService.uploadImage(image);

        if (imageUrl.trim().isEmpty) {
          throw StateError('An image upload failed.');
        }

        imageUrls.add(imageUrl);
      }

      await _databaseService.addPost(
        userId: user.uid,
        userEmail: user.email ?? '',
        title: title,
        description: description,
        imageUrl: imageUrls.isEmpty ? '' : imageUrls.first,
        imageUrls: imageUrls,
      );

      if (!mounted) return;

      _showMessage('Post created successfully!');

      Navigator.pop(context);
    } catch (e) {
      _showMessage('Unable to create post: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isPosting = false;
        });
      }
    }
  }

  // One small preview card for a selected photo.
  Widget _selectedPhotoCard(int index) {
    final image = _selectedImages[index];

    return Container(
      key: ValueKey(image.path),
      width: 150,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: _soft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _openPhotoPreview(image),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: FutureBuilder<Uint8List>(
                  future: image.readAsBytes(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: _accent,
                        ),
                      );
                    }

                    if (!snapshot.hasData) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: _accent,
                        ),
                      );
                    }

                    return Image.memory(
                      snapshot.data!,
                      width: double.infinity,
                      fit: BoxFit.contain,
                    );
                  },
                ),
              ),
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'Photo ${index + 1}',
            style: TextStyle(
              color: _text,
              fontWeight: FontWeight.bold,
            ),
          ),

          TextButton.icon(
            onPressed: _busy ? null : () => _removeImage(index),
            icon: const Icon(
              Icons.close,
              size: 16,
            ),
            label: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  // Show selected photos or an empty placeholder.
  Widget _imagePreview() {
    if (_selectedImages.isEmpty) {
      return Container(
        height: 170,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _soft,
          border: Border.all(color: _border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              color: _accent,
              size: 48,
            ),

            const SizedBox(height: 10),

            Text(
              'Add up to 5 pictures',
              style: TextStyle(
                color: _text,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              'Take a photo or select from your gallery.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _secondary),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${_selectedImages.length} of 5 photos selected',
          style: TextStyle(
            color: _text,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        SizedBox(
          height: 215,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _selectedImages.length,
            itemBuilder: (context, index) =>
                _selectedPhotoCard(index),
          ),
        ),

        const SizedBox(height: 5),

        Text(
          'Tap a photo to enlarge it. Swipe to see more.',
          style: TextStyle(
            fontSize: 12,
            color: _secondary,
          ),
        ),
      ],
    );
  }

  // Optional photo tips.
  Widget _photoTips() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _soft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: _accent,
              ),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  'Optional Photo Tips',
                  style: TextStyle(
                    color: _text,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              IconButton(
                tooltip: 'Hide photo tips',
                onPressed: () {
                  setState(() {
                    _showPhotoTips = false;
                  });
                },
                icon: Icon(
                  Icons.close,
                  color: _text,
                  size: 19,
                ),
              ),
            ],
          ),

          Text(
            '• Try moving closer to a window for more light.\n'
            '• Hold the camera steady for a clearer picture.\n'
            '• Tap the screen to focus if your camera supports it.\n'
            '• You can post any picture you like, even '
            'if the lighting is not perfect.',
            style: TextStyle(
              color: _secondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // Main Community Photos section.
  Widget _photoSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.camera_alt_outlined,
                color: _accent,
              ),

              const SizedBox(width: 8),

              Text(
                'Community Photos',
                style: TextStyle(
                  color: _text,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Text(
            'Share your plants, your garden, or anything '
            'you want to show the Community.',
            style: TextStyle(color: _secondary),
          ),

          const SizedBox(height: 16),

          if (_showPhotoTips) ...[
            _photoTips(),
            const SizedBox(height: 16),
          ] else ...[
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _showPhotoTips = true;
                });
              },
              icon: const Icon(Icons.lightbulb_outline),
              label: const Text('Show Photo Tips'),
            ),
          ],

          _imagePreview(),

          const SizedBox(height: 12),

          Text(
            'Up to 5 pictures, 10 MB each. Photos are optional.',
            style: TextStyle(
              fontSize: 12,
              color: _secondary,
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      _busy ? null : _pickImageFromGallery,
                  icon: const Icon(
                    Icons.photo_library_outlined,
                  ),
                  label: const Text('Gallery'),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: FilledButton.icon(
                  onPressed: _busy ? null : _takePhoto,
                  style: FilledButton.styleFrom(
                    backgroundColor: _forest,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(
                    Icons.camera_alt_outlined,
                  ),
                  label: const Text('Camera'),
                ),
              ),
            ],
          ),

          if (kIsWeb) ...[
            const SizedBox(height: 10),

            Text(
              'On Chrome, the Camera button may open a '
              'file picker depending on browser support.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: _secondary,
              ),
            ),
          ],

          if (_isSelectingImage) ...[
            const SizedBox(height: 12),

            Center(
              child: CircularProgressIndicator(
                color: _accent,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseTheme = Theme.of(context);
    final isDark = PlantPalColors.isDark(context);

    return Theme(
      // Keep the active brightness.
      data: baseTheme.copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _forest,
          brightness: baseTheme.brightness,
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: _accent,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: _accent,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: isDark
              ? const Color(0xFF304237)
              : Colors.white,
          labelStyle: TextStyle(color: _secondary),
          hintStyle: TextStyle(color: _secondary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: _border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: _accent,
              width: 2,
            ),
          ),
        ),
      ),
      child: Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          title: Text(
            'Create Post',
            style: TextStyle(
              color: _text,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          backgroundColor: _background,
          foregroundColor: _text,
          surfaceTintColor: Colors.transparent,
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 700,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Welcome banner.
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: _soft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.spa_outlined,
                          color: _accent,
                          size: 30,
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Share with PlantPal!',
                                style: TextStyle(
                                  color: _text,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 6),

                              Text(
                                'Share a picture, a growing tip, '
                                'or a question with the Community.',
                                style: TextStyle(
                                  color: _secondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Post title and description.
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Post Details',
                          style: TextStyle(
                            color: _text,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Post Title
                        TextField(
                          controller: _titleController,
                          enabled: !_isPosting,
                          maxLength: 100,
                          textCapitalization:
                              TextCapitalization.sentences,
                          style: TextStyle(color: _text),
                          cursorColor: _accent,
                          decoration: const InputDecoration(
                            labelText: 'Post Title',
                            hintText:
                                'What would you like to share?',
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Post Description with 10,000-word limit.
                        TextField(
                          controller: _descriptionController,
                          enabled: !_isPosting,

                          // Prevent more than 10,000 words.
                          inputFormatters: [
                            _PostWordLimitFormatter(
                              onLimitReached: _warnWordLimit,
                            ),
                          ],

                          // Update the live word counter.
                          onChanged: (value) {
                            setState(() {
                              _descriptionWordCount =
                                  _countPostWords(value);
                            });
                          },

                          minLines: 5,
                          maxLines: null,
                          style: TextStyle(color: _text),
                          cursorColor: _accent,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            hintText:
                                'Tell the Community about your post...',
                            alignLabelWithHint: true,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Live word counter.
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            '$_descriptionWordCount / 10,000 words',
                            style: TextStyle(
                              color: _descriptionWordCount >=
                                      _maxWords
                                  ? (isDark
                                      ? const Color(0xFFFFC36B)
                                      : const Color(0xFF9A4A00))
                                  : _secondary,
                              fontWeight:
                                  _descriptionWordCount >=
                                          _maxWords
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                            ),
                          ),
                        ),

                        // Show a warning when the limit is reached.
                        if (_descriptionWordCount >=
                            _maxWords) ...[
                          const SizedBox(height: 5),

                          Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                size: 18,
                                color: isDark
                                    ? const Color(0xFFFFC36B)
                                    : const Color(0xFF9A4A00),
                              ),

                              const SizedBox(width: 6),

                              Expanded(
                                child: Text(
                                  'Word limit reached. '
                                  'Remove words to add more.',
                                  style: TextStyle(
                                    color: isDark
                                        ? const Color(0xFFFFC36B)
                                        : const Color(0xFF9A4A00),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Photos and camera.
                  _photoSection(),

                  const SizedBox(height: 20),

                  if (_isPosting) ...[
                    Center(
                      child: CircularProgressIndicator(
                        color: _accent,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Uploading photos and sharing your post...',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _text),
                    ),

                    const SizedBox(height: 12),
                  ],

                  // Submit Community post.
                  FilledButton.icon(
                    onPressed: _busy ? null : _createPost,
                    style: FilledButton.styleFrom(
                      backgroundColor: _forest,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                      ),
                    ),
                    icon: const Icon(Icons.send_outlined),
                    label: Text(
                      _isPosting ? 'Posting...' : 'Share Post',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
