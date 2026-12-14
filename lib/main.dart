import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const BirrGuardApp());
}

class BirrGuardApp extends StatelessWidget {
  const BirrGuardApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BirrGuard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: const Color(0xFFF7F8F5),
      ),
      home: const MainScreen(),
    );
  }
}

class ScanRecord {
  final String denomination;
  final String verdict;
  final double confidence;
  final DateTime time;
  final String imagePath;

  const ScanRecord({
    required this.denomination,
    required this.verdict,
    required this.confidence,
    required this.time,
    required this.imagePath,
  });
}

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  final ImagePicker _picker = ImagePicker();
  final List<ScanRecord> _history = [];
  bool _isAnalyzing = false;
  String? _currentImagePath;

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 92);
    if (picked == null) return;

    setState(() {
      _currentImagePath = picked.path;
      _isAnalyzing = true;
    });
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;

    final record = ScanRecord(
      denomination: '200 Birr',
      verdict: 'Likely Genuine',
      confidence: 94.8,
      time: DateTime.now(),
      imagePath: picked.path,
    );
    setState(() {
      _history.insert(0, record);
      _isAnalyzing = false;
    });
  }

  void _showResult() {
    if (_history.isEmpty) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ResultSheet(record: _history.first),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ScanPage(
        isAnalyzing: _isAnalyzing,
        currentImagePath: _currentImagePath,
        onCamera: () => _pickImage(ImageSource.camera),
        onGallery: () => _pickImage(ImageSource.gallery),
        onViewResult: _history.isEmpty ? null : _showResult,
      ),
      HistoryPage(records: _history),
      const GuidePage(),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_selectedIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF145D3A),
        unselectedItemColor: const Color(0xFF7A847E),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner_outlined),
            activeIcon: Icon(Icons.qr_code_scanner),
            label: 'Scan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            activeIcon: Icon(Icons.menu_book),
            label: 'Guide',
          ),
        ],
      ),
    );
  }
}

class ScanPage extends StatelessWidget {
  const ScanPage({
    Key? key,
    required this.isAnalyzing,
    required this.currentImagePath,
    required this.onCamera,
    required this.onGallery,
    required this.onViewResult,
  }) : super(key: key);

  final bool isAnalyzing;
  final String? currentImagePath;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback? onViewResult;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: Color(0xFF145D3A),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.security, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('BirrGuard',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF173828))),
                    Text('Fake note detector',
                        style:
                            TextStyle(fontSize: 12, color: Color(0xFF7A847E))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          const Text('Check an Ethiopian',
              style: TextStyle(
                  fontSize: 26,
                  height: 1.05,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF173828))),
          const Text('200 Birr note',
              style: TextStyle(
                  fontSize: 32,
                  height: 1.12,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF145D3A))),
          const SizedBox(height: 18),
          Container(
            height: 310,
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFFE3EAE5),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFFD3DED6), width: 2),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (currentImagePath != null)
                  Image.file(File(currentImagePath!), fit: BoxFit.cover)
                else
                  CustomPaint(painter: _BanknotePainter()),
                if (isAnalyzing)
                  Container(
                    color: Colors.black38,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 3),
                          SizedBox(height: 14),
                          Text('Analyzing note...',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                Positioned(
                  left: 36,
                  right: 36,
                  top: 78,
                  bottom: 78,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                          color: isAnalyzing
                              ? Colors.white
                              : const Color(0xFF2E7D50),
                          width: 3),
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onGallery,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Gallery'),
                  style: ElevatedButton.styleFrom(
                    primary: Colors.white,
                    onPrimary: const Color(0xFF173828),
                    elevation: 0,
                    minimumSize: const Size(0, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFFDCE3DE)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: onCamera,
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Scan note'),
                  style: ElevatedButton.styleFrom(
                    primary: const Color(0xFF145D3A),
                    onPrimary: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(0, 56),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
          ),
          if (onViewResult != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onViewResult,
                style: OutlinedButton.styleFrom(
                  primary: const Color(0xFF145D3A),
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('View latest result'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ResultSheet extends StatelessWidget {
  const ResultSheet({Key? key, required this.record}) : super(key: key);
  final ScanRecord record;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 80),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                  color: const Color(0xFFD4DBD6),
                  borderRadius: BorderRadius.circular(8))),
          const SizedBox(height: 24),
          Container(
            width: 82,
            height: 82,
            decoration: const BoxDecoration(
                color: Color(0xFFE6F3EB), shape: BoxShape.circle),
            child: const Icon(Icons.verified_rounded,
                size: 48, color: Color(0xFF208452)),
          ),
          const SizedBox(height: 14),
          const Text('Likely Genuine',
              style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF173828))),
          const SizedBox(height: 6),
          Text('${record.confidence.toStringAsFixed(1)}% confidence',
              style: const TextStyle(
                  color: Color(0xFF208452), fontWeight: FontWeight.w700)),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: const Color(0xFFF3F6F4),
                borderRadius: BorderRadius.circular(16)),
            child: const Text(
              'Prototype result only. This demo is not a trained model and cannot confirm whether currency is genuine.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, height: 1.45),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                primary: const Color(0xFF145D3A),
                onPrimary: Colors.white,
                minimumSize: const Size(0, 54),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }
}

class HistoryPage extends StatelessWidget {
  const HistoryPage({Key? key, required this.records}) : super(key: key);
  final List<ScanRecord> records;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Scan history',
            style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Color(0xFF173828))),
        const SizedBox(height: 18),
        if (records.isEmpty)
          Container(
            height: 220,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(24)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.history, size: 52, color: Color(0xFFA2ADA6)),
                SizedBox(height: 10),
                Text('No scans yet'),
              ],
            ),
          )
        else
          ...records.map((record) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18)),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                          color: Color(0xFFE6F3EB), shape: BoxShape.circle),
                      child:
                          const Icon(Icons.verified, color: Color(0xFF208452)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(record.denomination,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF173828))),
                          Text(
                              '${record.verdict} • ${record.confidence.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                  fontSize: 12, color: Color(0xFF718078))),
                        ],
                      ),
                    ),
                    Text(
                        '${record.time.hour}:${record.time.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF718078))),
                  ],
                ),
              )),
      ],
    );
  }
}

class GuidePage extends StatelessWidget {
  const GuidePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final tips = [
      ['Use bright, even light', 'Avoid harsh shadows and glare.'],
      ['Capture the full note', 'Keep all four corners inside the frame.'],
      ['Keep the phone steady', 'Hold the camera flat above the note.'],
      ['Check security features', 'Inspect watermark, texture, and print.'],
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Safety guide',
            style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Color(0xFF173828))),
        const SizedBox(height: 18),
        ...tips.map((tip) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline,
                      color: Color(0xFF208452)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tip[0],
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF173828))),
                        const SizedBox(height: 3),
                        Text(tip[1],
                            style: const TextStyle(
                                fontSize: 12, color: Color(0xFF718078))),
                      ],
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }
}

class _BanknotePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFFC9D6CC));

    final note = RRect.fromRectAndRadius(
      Rect.fromLTWH(30, 72, size.width - 60, size.height - 144),
      const Radius.circular(16),
    );
    canvas.drawRRect(note, Paint()..color = const Color(0xFF779C82));
    canvas.drawRRect(
      note,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xFF4E7560),
    );
    canvas.drawCircle(
      Offset(size.width * 0.31, size.height * 0.50),
      42,
      Paint()..color = const Color(0xFF9EB7A5),
    );
    canvas.drawCircle(
      Offset(size.width * 0.31, size.height * 0.50),
      24,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = const Color(0xFF587F69),
    );

    final textPainter = TextPainter(
      text: const TextSpan(
        text: '200',
        style: TextStyle(
            color: Color(0xFF355E49),
            fontSize: 62,
            fontWeight: FontWeight.w900),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas,
        Offset(size.width * 0.58, size.height * 0.50 - textPainter.height / 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
