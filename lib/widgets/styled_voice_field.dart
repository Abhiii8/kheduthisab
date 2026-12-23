import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import 'package:easy_localization/easy_localization.dart';

class StyledVoiceField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final int? maxLines;

  const StyledVoiceField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.maxLines = 1,
  });

  @override
  State<StyledVoiceField> createState() => _StyledVoiceFieldState();
}

class _StyledVoiceFieldState extends State<StyledVoiceField> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _currentLocaleId = 'gu_IN'; // Default to Gujarati

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  void _initSpeech() async {
    // Determine current app locale to set speech recognizer language
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appLocale = context.locale.languageCode;
      setState(() {
        _currentLocaleId = appLocale == 'en' ? 'en_US' : 'gu_IN';
      });
    });
  }

  void _listen() async {
    if (!_isListening) {
      bool micGranted = await Permission.microphone.request().isGranted;
      
      if (micGranted) {
        bool available = await _speech.initialize(
          onStatus: (val) {
            if (val == 'done' || val == 'notListening') {
              setState(() => _isListening = false);
            }
          },
          onError: (val) {
            setState(() => _isListening = false);
          },
        );
        
        if (available) {
          setState(() => _isListening = true);
          
          // Get the current text before appending
          String currentText = widget.controller.text;
          String separator = currentText.isNotEmpty ? " " : "";
          
          _speech.listen(
            onResult: (val) {
              setState(() {
                widget.controller.text = currentText + separator + val.recognizedWords;
                // Move cursor to end
                widget.controller.selection = TextSelection.fromPosition(
                  TextPosition(offset: widget.controller.text.length),
                );
              });
            },
            localeId: _currentLocaleId,
          );
        } else {
          // Speech recognition not available on this device
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Speech recognition not available')),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Microphone permission denied')),
          );
        }
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            widget.label,
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        TextField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          maxLines: widget.maxLines,
          style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            prefixIcon: Icon(widget.icon, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                color: _isListening ? Colors.redAccent : const Color(0xFF1B4332),
              ),
              onPressed: _listen,
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFF1B4332), width: 2),
            ),
            contentPadding: const EdgeInsets.all(18),
          ),
        ),
      ],
    );
  }
}
