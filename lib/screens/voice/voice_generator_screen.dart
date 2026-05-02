import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class VoiceGeneratorScreen extends StatefulWidget {
  const VoiceGeneratorScreen({super.key});

  @override
  State<VoiceGeneratorScreen> createState() => _VoiceGeneratorScreenState();
}

class _VoiceGeneratorScreenState extends State<VoiceGeneratorScreen> {
  final TextEditingController _textController = TextEditingController();
  final FlutterTts _flutterTts = FlutterTts();

  double _speed = 0.5;
  double _pitch = 1.0;
  dynamic _selectedVoice;
  List<dynamic> _voices = [];
  bool _isPlaying = false;
  bool _isLoadingVoices = true;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() async {
    _flutterTts.setStartHandler(() => setState(() => _isPlaying = true));
    _flutterTts.setCompletionHandler(() => setState(() => _isPlaying = false));
    _flutterTts.setErrorHandler((msg) => setState(() => _isPlaying = false));

    try {
      final voices = await _flutterTts.getVoices;
      if (voices != null) {
        setState(() {
          _voices = voices;
          _selectedVoice = voices.firstWhere((v) => v['locale'].contains('en'), orElse: () => voices.first);
          _isLoadingVoices = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching voices: $e");
      setState(() => _isLoadingVoices = false);
    }
  }

  Future<void> _speak() async {
    if (_textController.text.isEmpty) return;
    if (_selectedVoice != null) {
      await _flutterTts.setVoice({"name": _selectedVoice["name"], "locale": _selectedVoice["locale"]});
    }
    await _flutterTts.setSpeechRate(_speed);
    await _flutterTts.setPitch(_pitch);
    await _flutterTts.speak(_textController.text);
  }

  Future<void> _saveVoice() async {
    if (_textController.text.isEmpty) return;
    
    final status = await Permission.storage.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Storage permission required to save audio")),
      );
      return;
    }

    try {
      final directory = await getExternalStorageDirectory();
      if (directory == null) throw Exception("Could not access external storage");
      
      final String fileName = "siddhabot_${DateTime.now().millisecondsSinceEpoch}.wav";
      
      if (_selectedVoice != null) {
        await _flutterTts.setVoice({"name": _selectedVoice["name"], "locale": _selectedVoice["locale"]});
      }
      await _flutterTts.setSpeechRate(_speed);
      await _flutterTts.setPitch(_pitch);
      
      await _flutterTts.synthesizeToFile(_textController.text, fileName);
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Saved to: $fileName"),
          backgroundColor: Colors.green,
          action: SnackBarAction(label: "OK", textColor: Colors.white, onPressed: () {}),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving: $e"), backgroundColor: Colors.redAccent),
      );
    }
  }

  Future<void> _stop() async {
    await _flutterTts.stop();
    setState(() => _isPlaying = false);
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text("Voice Studio"),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primaryColor.withValues(alpha: 0.1), Colors.transparent],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader("Input Text", Icons.text_fields),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.2)),
              ),
              child: TextField(
                controller: _textController,
                maxLines: 4,
                style: GoogleFonts.outfit(fontSize: 16),
                decoration: InputDecoration(
                  hintText: "Enter the script for AI to speak...",
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(20),
                  hintStyle: TextStyle(color: AppTheme.textSecondary.withValues(alpha: 0.5)),
                ),
              ),
            ),
            const SizedBox(height: 30),
            _buildSectionHeader("Select Voice", Icons.record_voice_over),
            const SizedBox(height: 12),
            _buildVoiceGrid(),
            const SizedBox(height: 30),
            _buildSectionHeader("Voice Tuning", Icons.tune),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  _buildControlSlider("Speed", _speed, (val) => setState(() => _speed = val)),
                  const Divider(height: 30, color: Colors.white10),
                  _buildControlSlider("Pitch", _pitch, (val) => setState(() => _pitch = val)),
                ],
              ),
            ),
            const SizedBox(height: 40),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 20),
        const SizedBox(width: 10),
        Text(
          title,
          style: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        GestureDetector(
          onTap: _isPlaying ? _stop : _speak,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isPlaying 
                  ? [Colors.redAccent, Colors.red.shade900]
                  : [AppTheme.primaryColor, AppTheme.secondaryColor],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: (_isPlaying ? Colors.red : AppTheme.primaryColor).withValues(alpha: 0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_isPlaying ? Icons.stop_circle : Icons.play_circle_fill, color: Colors.white),
                const SizedBox(width: 12),
                Text(
                  _isPlaying ? "Stop Playback" : "Generate & Play",
                  style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: _saveVoice,
          icon: const Icon(Icons.download_for_offline_outlined, color: AppTheme.secondaryColor),
          label: Text("Save to local storage", style: TextStyle(color: AppTheme.secondaryColor)),
        ),
      ],
    );
  }

  Widget _buildVoiceGrid() {
    if (_isLoadingVoices) {
      return Container(
        height: 200,
        decoration: BoxDecoration(color: AppTheme.surfaceColor, borderRadius: BorderRadius.circular(16)),
        child: const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor)),
      );
    }

    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListView.builder(
        itemCount: _voices.length,
        itemBuilder: (context, index) {
          final voice = _voices[index];
          bool isSelected = _selectedVoice?["name"] == voice["name"];
          return ListTile(
            title: Text(voice["name"], style: TextStyle(color: isSelected ? AppTheme.primaryColor : Colors.white)),
            subtitle: Text(voice["locale"], style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            trailing: isSelected ? const Icon(Icons.check_circle, color: AppTheme.primaryColor) : null,
            onTap: () => setState(() => _selectedVoice = voice),
          );
        },
      ),
    );
  }

  Widget _buildControlSlider(String label, double value, Function(double) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 16)),
              Text(value.toStringAsFixed(1), style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        Slider(
          value: value,
          min: 0.1,
          max: 1.0,
          onChanged: onChanged,
          activeColor: AppTheme.primaryColor,
          inactiveColor: Colors.white10,
        ),
      ],
    );
  }
}
