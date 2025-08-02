import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:ayurscan/nearby_hospitals_screen.dart';
import 'package:ayurscan/skin_condition_screen.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends StatefulWidget {
  final CameraDescription camera;

  const HomePage({super.key, required this.camera});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  late AnimationController _pulseController;
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late Animation<double> _pulseAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  File? _imageFile;
  String _diagnosis = "Ready to analyze your skin ✨";
  bool _isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    _controller = CameraController(
      widget.camera,
      ResolutionPreset.high,
      enableAudio: false,
    );
    _initializeControllerFuture = _controller.initialize();

    // Initialize animations
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _slideController, curve: Curves.elasticOut),
        );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));

    _slideController.forward();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _pulseController.dispose();
    _slideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 90,
      );

      if (pickedFile != null) {
        final imageFile = File(pickedFile.path);
        if (await imageFile.exists()) {
          final fileSize = await imageFile.length();
          if (fileSize > 0) {
            setState(() {
              _imageFile = imageFile;
              _diagnosis = "Perfect! Your image is ready for AI analysis 🔬";
            });
            _slideController.reset();
            _slideController.forward();
          } else {
            _showError('Selected image appears to be corrupted');
          }
        } else {
          _showError('Image file not accessible');
        }
      }
    } catch (e) {
      _showError('Failed to select image: ${e.toString().split('.').first}');
    }
  }

  Future<void> _takePicture() async {
    try {
      await _initializeControllerFuture;
      final image = await _controller.takePicture();
      final capturedFile = File(image.path);

      if (await capturedFile.exists()) {
        final fileSize = await capturedFile.length();
        if (fileSize > 0) {
          final directory = await getApplicationDocumentsDirectory();
          final name = 'ayurscan_${DateTime.now().millisecondsSinceEpoch}.jpg';
          final savedImage = await capturedFile.copy('${directory.path}/$name');

          if (await savedImage.exists()) {
            setState(() {
              _imageFile = savedImage;
              _diagnosis =
                  "Excellent capture! Ready for professional analysis 📸";
            });
            _slideController.reset();
            _slideController.forward();
          } else {
            throw Exception('Image processing failed');
          }
        } else {
          throw Exception('Camera capture error - empty file');
        }
      } else {
        throw Exception('Camera capture failed');
      }
    } catch (e) {
      _showError('Camera error: ${e.toString().split('.').first}');
    }
  }

  Future<String> _processImageToBase64(File imageFile) async {
    try {
      final Uint8List imageBytes = await imageFile.readAsBytes();
      if (imageBytes.isEmpty) throw Exception('Image processing failed');

      final img.Image? image = img.decodeImage(imageBytes);
      if (image == null) throw Exception('Invalid image format');

      const int maxDimension = 1024;
      img.Image resizedImage = image;
      if (image.width > maxDimension || image.height > maxDimension) {
        resizedImage = (image.width > image.height)
            ? img.copyResize(image, width: maxDimension)
            : img.copyResize(image, height: maxDimension);
      }

      final List<int> jpegBytes = img.encodeJpg(resizedImage, quality: 92);
      if (jpegBytes.isEmpty) throw Exception('Image optimization failed');

      final String base64String = base64Encode(jpegBytes);
      if (base64String.isEmpty) throw Exception('Image encoding failed');

      return base64String;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _analyzeImage() async {
    if (_imageFile == null) {
      _showError("Please capture or select an image first");
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _diagnosis =
          "🧠 AI Doctor analyzing your skin...\n\nProcessing medical assessment...";
    });

    try {
      if (!await _imageFile!.exists()) throw Exception('Image file corrupted');
      final fileSize = await _imageFile!.length();
      if (fileSize == 0) throw Exception('Empty image file');

      final base64Image = await _processImageToBase64(_imageFile!);

      final prefs = await SharedPreferences.getInstance();
      final togetherApiKey =
          prefs.getString('together_api_key') ??
          'c06b8ec6f27f7e189ae35f39e4b82260b30096be0d3eecf8188da41ac2c07744';
      const togetherApiUrl = 'https://api.together.xyz/v1/chat/completions';

      final url = Uri.parse(togetherApiUrl);

      final requestBody = {
        "model": "meta-llama/Llama-Vision-Free",
        "messages": [
          {
            "role": "user",
            "content": [
              {
                "type": "text",
                "text":
                    """You are an experienced dermatologist with 20+ years of clinical practice. Analyze this skin image using your extensive medical knowledge and provide a comprehensive assessment:

1. **Clinical Skin Assessment**: Detailed evaluation of skin condition, texture, tone, and overall dermatological health
2. **Pathological Analysis**: Identify any lesions, discolorations, inflammatory conditions, or abnormal skin manifestations
3. **Differential Diagnosis**: List possible conditions based on visual findings with confidence levels
4. **Skin Type Classification**: Determine Fitzpatrick skin type and specific skin characteristics (oily, dry, combination, sensitive)
5. **Treatment Recommendations**: 
   - Specific topical treatments and active ingredients
   - Skincare regimen with product recommendations
   - Lifestyle modifications
   - Expected treatment timeline and outcomes
6. **Preventive Measures**: Long-term skin health strategies and risk factor management

Provide your professional medical opinion with the same authority and detail you would give to a patient in your clinic. Use your complete dermatological knowledge base to deliver actionable medical advice.""",
              },
              {
                "type": "image_url",
                "image_url": {"url": "data:image/jpeg;base64,$base64Image"},
              },
            ],
          },
        ],
        "max_tokens": 1200,
        "temperature": 0.2,
        "top_p": 0.8,
        "stream": false,
      };

      setState(() {
        _diagnosis =
            "🔬 Connecting to AI Medical Expert...\n\nAnalyzing skin patterns and conditions...";
      });

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $togetherApiKey',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final analysisResult = _formatTogetherAiResult(data);
        await _saveToHistory(_imageFile!.path, analysisResult);
        setState(() {
          _diagnosis = analysisResult;
        });
        _showSuccess("✅ Professional analysis completed!");
      } else {
        throw Exception(
          'API Error ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      _showError('Analysis failed: ${e.toString().split('.').first}');
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  Future<void> _saveToHistory(String imagePath, String diagnosis) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> savedList = prefs.getStringList('history') ?? [];
      final historyItem = {
        'imagePath': imagePath,
        'diagnosis': diagnosis,
        'timestamp': DateTime.now().toIso8601String(),
      };
      savedList.add(jsonEncode(historyItem));

      // Keep only last 100 analyses
      if (savedList.length > 100) {
        savedList.removeAt(0);
      }

      await prefs.setStringList('history', savedList);
    } catch (e) {
      print('History save error: $e');
    }
  }

  String _formatTogetherAiResult(Map<String, dynamic> data) {
    try {
      if (data.containsKey('error')) {
        return "❌ Medical Analysis Error:\n${data['error'].toString()}";
      }
      if (data.containsKey('choices') &&
          data['choices'] is List &&
          data['choices'].isNotEmpty) {
        final content = data['choices'][0]['message']['content'].toString();
        return "🩺 **Professional Dermatological Assessment**\n\n$content";
      }
      return "Unexpected response format from medical AI";
    } catch (e) {
      return "Error processing medical analysis: $e";
    }
  }

  void _showError(String message) {
    setState(() {
      _diagnosis = "❌ $message\n\nPlease try again with a clear skin image";
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text(message),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildGlassCard({required Widget child, double opacity = 0.1}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(opacity),
                Colors.white.withOpacity(opacity * 0.5),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildCameraView() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue.shade900, Colors.purple.shade800],
        ),
      ),
      child: _imageFile == null
          ? FutureBuilder<void>(
              future: _initializeControllerFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(30),
                            bottomRight: Radius.circular(30),
                          ),
                          child: CameraPreview(_controller),
                        ),
                      ),
                      // Scanning overlay effect
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(30),
                                  bottomRight: Radius.circular(30),
                                ),
                                border: Border.all(
                                  color: Colors.cyan.withOpacity(
                                    _pulseAnimation.value * 0.5,
                                  ),
                                  width: 3,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      // Scanning line effect
                      Positioned(
                        bottom: 50,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: _buildGlassCard(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedBuilder(
                                    animation: _pulseAnimation,
                                    builder: (context, child) {
                                      return Icon(
                                        Icons.center_focus_weak,
                                        color: Colors.cyan,
                                        size: 20 * _pulseAnimation.value,
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Position skin area in frame',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                } else {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.cyan,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Initializing AI Camera...',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }
              },
            )
          : Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                    child: Image.file(_imageFile!, fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  top: 20,
                  right: 20,
                  child: _buildGlassCard(
                    child: IconButton(
                      icon: const Icon(Icons.fullscreen, color: Colors.white),
                      onPressed: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    _FullScreenImageViewer(
                                      imageFile: _imageFile!,
                                    ),
                            transitionsBuilder:
                                (
                                  context,
                                  animation,
                                  secondaryAnimation,
                                  child,
                                ) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  );
                                },
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  bool _isValidDiagnosis() {
    return _diagnosis.startsWith(
      "🩺 **Professional Dermatological Assessment**",
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue.shade50, Colors.purple.shade50],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              Padding(
                padding: const EdgeInsets.all(20),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Row(
                    children: [
                      _buildGlassCard(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.health_and_safety,
                                color: Colors.blue.shade700,
                                size: 28,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'AyurScan',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      _buildGlassCard(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.history,
                                color: Colors.blue.shade700,
                              ),
                              onPressed: () =>
                                  Navigator.pushNamed(context, '/history'),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.settings,
                                color: Colors.blue.shade700,
                              ),
                              onPressed: () =>
                                  Navigator.pushNamed(context, '/settings'),
                            ),
                            if (_imageFile != null)
                              IconButton(
                                icon: Icon(
                                  Icons.clear,
                                  color: Colors.red.shade600,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _imageFile = null;
                                    _diagnosis = "Ready to analyze your skin ✨";
                                  });
                                  _slideController.reset();
                                  _slideController.forward();
                                },
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Camera/Image Section
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: _buildCameraView(),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Analysis Result Section
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: _buildGlassCard(
                      opacity: 0.1,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.teal.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                ShaderMask(
                                  shaderCallback: (bounds) =>
                                      const LinearGradient(
                                        colors: [Colors.purple, Colors.blue],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ).createShader(bounds),
                                  child: const Icon(
                                    Icons.psychology,
                                    size: 26,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Text(
                                  'Medical Analysis',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),

                            // If valid diagnosis, show button
                            if (_isValidDiagnosis()) ...[
                              Align(
                                alignment: Alignment.center,
                                child: _buildActionButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      PageRouteBuilder(
                                        pageBuilder:
                                            (
                                              context,
                                              animation,
                                              secondaryAnimation,
                                            ) => MedicalAdviceScreen(
                                              advice: _diagnosis,
                                            ),
                                        transitionsBuilder:
                                            (
                                              context,
                                              animation,
                                              secondaryAnimation,
                                              child,
                                            ) {
                                              return FadeTransition(
                                                opacity: animation,
                                                child: child,
                                              );
                                            },
                                      ),
                                    );
                                  },
                                  icon: Icons.description_outlined,
                                  label: 'View Full Advice',
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF00BFA6),
                                      Color(0xFF00796B),
                                    ],
                                  ),
                                ),
                              ),
                            ] else ...[
                              const Text(
                                'No advice available.',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Action Buttons
              Padding(
                padding: const EdgeInsets.all(20),
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionButton(
                              onPressed: _isAnalyzing ? null : _takePicture,
                              icon: Icons.camera_alt,
                              label: 'Capture',
                              gradient: LinearGradient(
                                colors: [
                                  Colors.blue.shade600,
                                  Colors.blue.shade800,
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildActionButton(
                              onPressed: _isAnalyzing
                                  ? null
                                  : _pickImageFromGallery,
                              icon: Icons.photo_library,
                              label: 'Gallery',
                              gradient: LinearGradient(
                                colors: [
                                  Colors.green.shade600,
                                  Colors.green.shade800,
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildActionButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const SkinConditionsScreen(),
                                  ),
                                );
                              },
                              icon: Icons.search,
                              label: 'Conditions',
                              gradient: LinearGradient(
                                colors: [
                                  Colors.purple.shade600,
                                  Colors.purple.shade800,
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildActionButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const NearbyHospitalsScreen(),
                                  ),
                                );
                              },
                              icon: Icons.location_on,
                              label: 'Nearby Hospitals',
                              gradient: LinearGradient(
                                colors: [
                                  Colors.purple.shade600,
                                  Colors.purple.shade800,
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: _buildActionButton(
                          onPressed: (_imageFile == null || _isAnalyzing)
                              ? null
                              : _analyzeImage,
                          icon: _isAnalyzing ? null : Icons.psychology,
                          label: _isAnalyzing
                              ? 'Analyzing...'
                              : 'AI Medical Analysis',
                          gradient: LinearGradient(
                            colors: [
                              Colors.purple.shade600,
                              Colors.purple.shade800,
                            ],
                          ),
                          isLoading: _isAnalyzing,
                          isPrimary: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '🤖 Powered by Advanced AI • Llama Vision',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required VoidCallback? onPressed,
    IconData? icon,
    required String label,
    required Gradient gradient,
    bool isLoading = false,
    bool isPrimary = false,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: isPrimary ? 60 : 50,
      child: Container(
        decoration: BoxDecoration(
          gradient: onPressed == null
              ? LinearGradient(
                  colors: [Colors.grey.shade400, Colors.grey.shade500],
                )
              : gradient,
          borderRadius: BorderRadius.circular(isPrimary ? 20 : 15),
          boxShadow: onPressed != null
              ? [
                  BoxShadow(
                    color: gradient.colors.first.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(isPrimary ? 20 : 15),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: isLoading
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            label,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isPrimary ? 18 : 14,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(
                            icon,
                            color: Colors.white,
                            size: isPrimary ? 22 : 18,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            label,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isPrimary ? 18 : 14,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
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

class _FullScreenImageViewer extends StatelessWidget {
  final File imageFile;

  const _FullScreenImageViewer({required this.imageFile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Skin Analysis Image',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: Image.file(imageFile),
        ),
      ),
    );
  }
}

class MedicalAdviceScreen extends StatefulWidget {
  final String advice;

  const MedicalAdviceScreen({super.key, required this.advice});

  @override
  State<MedicalAdviceScreen> createState() => _MedicalAdviceScreenState();
}

class _MedicalAdviceScreenState extends State<MedicalAdviceScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildElegantCard({
    required Widget child,
    Color? backgroundColor,
    List<BoxShadow>? boxShadow,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: backgroundColor ?? Colors.white,
        boxShadow:
            boxShadow ??
            [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
                spreadRadius: 0,
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
                spreadRadius: 0,
              ),
            ],
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              // Clean app bar
              SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: _buildElegantCard(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: IconButton(
                              icon: Icon(
                                Icons.arrow_back_ios_new,
                                color: Colors.grey.shade700,
                                size: 20,
                              ),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.blue.shade400,
                                  Colors.blue.shade600,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.medical_services_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Medical Analysis',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Content area
              Expanded(
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildElegantCard(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.08),
                          blurRadius: 25,
                          offset: const Offset(0, 10),
                          spreadRadius: 0,
                        ),
                      ],
                      child: Column(
                        children: [
                          // Header
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.blue.shade50,
                                  Colors.blue.shade50,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(20),
                                topRight: Radius.circular(20),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.teal.shade400,
                                        Colors.teal.shade600,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.teal.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.psychology_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'AI Dermatological Report',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      Text(
                                        'Professional Assessment',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.black54,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.green.shade400,
                                        Colors.green.shade500,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(15),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.green.withOpacity(0.2),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.verified_rounded,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Verified',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Content
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              child: SingleChildScrollView(
                                physics: const BouncingScrollPhysics(),
                                child: Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: Colors.grey.shade200,
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    widget.advice,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      height: 1.7,
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w400,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Footer
              SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: _buildElegantCard(
                    backgroundColor: Colors.grey.shade50,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) => LinearGradient(
                              colors: [
                                Colors.orange.shade400,
                                Colors.deepOrange.shade500,
                              ],
                            ).createShader(bounds),
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Powered by Advanced AI • Llama Vision',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
