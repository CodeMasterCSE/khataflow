import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme.dart';
import '../../core/localization.dart';
import '../../providers/data_providers.dart';

import '../../services/ai_parser_service.dart';
import '../../models/customer.dart';
import 'ai_confirmation_screen.dart';
import 'customer_detail_screen.dart';

class VoiceEntryScreen extends ConsumerStatefulWidget {
  const VoiceEntryScreen({super.key});

  @override
  ConsumerState<VoiceEntryScreen> createState() => _VoiceEntryScreenState();
}

class _VoiceEntryScreenState extends ConsumerState<VoiceEntryScreen> {
  bool _isListening = false;
  String _speechResult = '';

  late stt.SpeechToText _speech;
  bool _isSpeechAvailable = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initSpeech();
  }

  void _initSpeech() async {
    _isSpeechAvailable = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          setState(() {
            _isListening = false;
          });
        }
      },
      onError: (errorNotification) {
        setState(() {
          _isListening = false;
          _speechResult = "Error: ${errorNotification.errorMsg}";
        });
      },
    );
    setState(() {});
  }

  void _toggleListening() async {
    if (!_isListening) {
      if (_isSpeechAvailable) {
        setState(() {
          _isListening = true;
          _speechResult = ''; // Clear previous text
        });

        // Read the global language
        String? localeId;
        final currentLang = ref.read(languageProvider);
        if (currentLang == 'hi') localeId = 'hi_IN';
        if (currentLang == 'bn') localeId = 'bn_IN';
        if (currentLang == 'en') localeId = 'en_US';

        await _speech.listen(
          onResult: (result) {
            setState(() {
              _speechResult = result.recognizedWords;
            });
          },
          listenOptions: stt.SpeechListenOptions(
            localeId: localeId,
            listenFor: const Duration(seconds: 30),
            pauseFor: const Duration(seconds: 5),
            partialResults: true,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Speech recognition not available or permission denied.',
            ),
          ),
        );
      }
    } else {
      setState(() {
        _isListening = false;
      });
      await _speech.stop();
    }
  }

  void _processEntry() async {
    if (_speechResult.isEmpty || _speechResult.startsWith('Error')) return;

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final aiService = AiParserService();
      final result = await aiService.parseSpeechInput(_speechResult);

      if (mounted) {
        Navigator.pop(context); // Dismiss loading
        
        if (result['intent'] == 'query') {
          final customerName = result['customerName']?.toString().trim().toLowerCase() ?? '';
          final db = ref.read(databaseProvider);
          final customers = await db.getAllCustomers();
          Customer? matchedCustomer;
          try {
            matchedCustomer = customers.firstWhere(
              (c) {
                final dbName = c.name.toLowerCase().trim();
                return dbName == customerName || 
                       dbName.contains(customerName) || 
                       customerName.contains(dbName);
              }
            );
          } catch (_) {}

          if (!mounted) return;
          if (matchedCustomer != null) {
            _showQueryResultDialog(matchedCustomer);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Customer "\$customerName" not found.')),
            );
          }
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AiConfirmationScreen(parsedData: result),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Dismiss loading
        
        final errorMsg = e.toString().toLowerCase();
        if (errorMsg.contains('429') || 
            errorMsg.contains('quota') || 
            errorMsg.contains('api key') || 
            errorMsg.contains('api_key') || 
            errorMsg.contains('invalid') || 
            errorMsg.contains('suspended') || 
            errorMsg.contains('permission denied')) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('API Key Expired/Invalid'),
              content: const Text(
                'It seems your Gemini API key has expired, reached its limit, or is invalid. Please generate a new one.',
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(ctx); // Close dialog
                    final url = Uri.parse('https://aistudio.google.com/app/apikey');
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url);
                    }
                  },
                  child: const Text('Get New Key'),
                ),
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
        }
      }
    }
  }

  void _speakBalance(String langCode, String name, double amount) async {
    FlutterTts flutterTts = FlutterTts();
    await flutterTts.awaitSpeakCompletion(true);
    await flutterTts.setVolume(1.0);
    await flutterTts.setPitch(1.0);
    
    try {
      // Use Google TTS for clearer, natural voice if available
      await flutterTts.setEngine("com.google.android.tts");
    } catch (_) {}
    
    String languageString = 'en-US';
    String textToSpeak = '';
    final amountInt = amount.toInt();
    
    if (langCode == 'hi') {
      languageString = 'hi-IN';
      textToSpeak = '$name ka baki hai $amountInt';
    } else if (langCode == 'bn') {
      languageString = 'bn-IN';
      textToSpeak = '$name er baki aache $amountInt';
    } else {
      languageString = 'en-US';
      textToSpeak = '$name owe you $amountInt';
    }

    await flutterTts.setLanguage(languageString);
    await flutterTts.speak(textToSpeak);
  }



  void _showQueryResultDialog(Customer customer) {
    final lang = ref.read(languageProvider);
    _speakBalance(lang, customer.name, customer.totalDue);
    
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(customer.name),
          content: Text(
            'Outstanding Due: ₹${customer.totalDue.toStringAsFixed(0)}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CustomerDetailScreen(customer: customer),
                  ),
                );
              },
              child: const Text('View Ledger'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.translate('voice_entry', lang)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Languages are now handled in the Settings globally
            const Spacer(),
            Center(
              child: GestureDetector(
                onTap: _toggleListening,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: _isListening ? 200 : 150,
                  height: _isListening ? 200 : 150,
                  decoration: BoxDecoration(
                    color: _isListening ? Colors.red : AppTheme.primaryColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color:
                            (_isListening ? Colors.red : AppTheme.primaryColor)
                                .withValues(alpha: 0.4),
                        blurRadius: 20,
                        spreadRadius: _isListening ? 10 : 5,
                      ),
                    ],
                  ),
                  child: Icon(
                    _isListening ? Icons.mic : Icons.mic_none,
                    size: _isListening ? 80 : 60,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              _isListening
                  ? AppTranslations.translate('listening', lang)
                  : AppTranslations.translate('tap_to_start', lang),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Spacer(),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(
                _speechResult.isEmpty
                    ? 'Speech result will appear here'
                    : _speechResult,
                style: TextStyle(
                  color: _speechResult.isEmpty
                      ? Colors.grey
                      : AppTheme.textDark,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    (_speechResult.isNotEmpty &&
                        !_isListening &&
                        !_speechResult.startsWith('Error'))
                    ? _processEntry
                    : null,
                child: Text(AppTranslations.translate('process_entry', lang)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
