import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

class FaceCaptureScreen extends StatefulWidget {
  const FaceCaptureScreen({super.key});

  @override
  State<FaceCaptureScreen> createState() => _FaceCaptureScreenState();
}

class _FaceCaptureScreenState extends State<FaceCaptureScreen> {
  List<CameraDescription> cameras = [];
  CameraController? controller;

  bool isLoading = true;
  String status = "Initializing camera...";

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      cameras = await availableCameras();

      if (cameras.isNotEmpty) {
        controller = CameraController(
          cameras.first,
          ResolutionPreset.medium,
          enableAudio: false,
        );

        await controller!.initialize();

        setState(() {
          isLoading = false;
          status = "Camera Ready";
        });
      } else {
        setState(() {
          isLoading = false;
          status = "No Camera Found";
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        status = "Camera Error: $e";
      });
    }
  }

  Future<void> _captureImage() async {
    if (controller == null || !controller!.value.isInitialized) return;

    try {
      setState(() {
        status = "Capturing...";
      });

      final XFile file = await controller!.takePicture();

      setState(() {
        status = "Image Captured";
      });

      // TODO: Navigate to review screen with file.path

    } catch (e) {
      setState(() {
        status = "Capture Error: $e";
      });
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: Row(
        children: [

          /// LEFT — CAMERA
          Expanded(
            flex: 2,
            child: Container(
              color: Colors.black,
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Colors.yellow,
                      ),
                    )
                  : controller == null ||
                          !controller!.value.isInitialized
                      ? Center(
                          child: Text(
                            status,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 18,
                            ),
                          ),
                        )
                      : Stack(
                          alignment: Alignment.center,
                          children: [
                            CameraPreview(controller!),

                            /// FACE ALIGNMENT BOX
                            Container(
                              width: 350,
                              height: 450,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.greenAccent,
                                  width: 4,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ],
                        ),
            ),
          ),

          /// RIGHT — INSTRUCTIONS PANEL
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(40),
              color: const Color(0xFF1E293B),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Face Capture Instructions",
                    style: TextStyle(
                      fontSize: 28,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    "- Align face inside mask\n"
                    "- No glasses or obstruction\n"
                    "- Look straight at camera",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    status,
                    style: const TextStyle(
                      fontSize: 20,
                      color: Colors.greenAccent,
                    ),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFC300),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 18,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _captureImage,
                    child: const Text(
                      "START CAPTURE",
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}