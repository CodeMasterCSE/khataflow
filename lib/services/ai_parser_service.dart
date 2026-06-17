import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/database_helper.dart';

class AiParserService {
  Future<Map<String, dynamic>> parseSpeechInput(String input) async {
    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString('gemini_api_key');

    // If the API key is not set, use a fallback mock parsing logic for testing
    if (apiKey == null || apiKey.isEmpty) {
      return _mockParse(input);
    }

    try {
      final model = GenerativeModel(
        model: 'gemini-3.5-flash',
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
        ),
      );

      final prompt =
          '''
You are an AI assistant for a digital ledger app for Indian shopkeepers.
The speech input may be in English, Hindi, Bengali, or a mix of these languages.
CRITICAL: You MUST ALWAYS translate and normalize the customerName and productName into English spelling (Latin alphabet).

TASK: Extract the transaction details from the speech input and return ONLY a valid JSON object.

RULES FOR INTENT:
1. "query" = User ONLY wants to know the current balance.
   Examples: "how much is baki", "koto due", "what is the balance", "khata batao".
   DO NOT use query if the user mentions specific items or specific money amounts being added/paid.
2. "transaction" = User is adding a NEW sale, credit, or a payment.
   Examples: paid, gave, diya, dilo, took, bought, le gaya.
   CRITICAL: If the user says an amount like "50 rupees due", "50 baki", or "add 50", it means they are adding a CREDIT transaction of 50 rupees. It is NOT a query.

RULES FOR PAYMENT TYPE (if intent is "transaction"):
- "paid" = Customer gave money to the shopkeeper.
- "credit" = Customer took items and will pay later, or a due amount is being added.

Speech: "$input"

Return EXACTLY this JSON format (choose the correct values based on the rules):
{
  "intent": "transaction", 
  "customerName": "Extracted Name",
  "items": [
    {
      "productName": "Product Name",
      "quantity": 1,
      "unitPrice": 0,
      "totalPrice": 0 
    }
  ],
  "totalAmount": 0, 
  "paymentType": "credit"
}
''';

      final response = await model.generateContent([Content.text(prompt)]);

      if (response.text != null) {
        var parsedData = jsonDecode(response.text!);

        if (parsedData['intent'] == 'query') {
            return parsedData;
        }

        try {
          final db = DatabaseHelper.instance;
          final products = await db.getAllProducts();

          List<dynamic> items = parsedData['items'] ?? [];
          double calculatedTotal = 0.0;

          for (var item in items) {
            String productName =
                item['productName']?.toString().toLowerCase() ?? '';
            double unitPrice =
                double.tryParse(item['unitPrice']?.toString() ?? '0') ?? 0.0;
            int quantity =
                int.tryParse(item['quantity']?.toString() ?? '1') ?? 1;

            if (unitPrice == 0 || unitPrice == 0.0) {
              final matchedProduct = products.where((p) {
                final aliases = p.aliases
                    .split(',')
                    .map((e) => e.trim().toLowerCase())
                    .where((e) => e.isNotEmpty)
                    .toList();
                final pName = p.name.toLowerCase();

                if (pName == productName ||
                    productName.contains(pName) ||
                    pName.contains(productName)) {
                  return true;
                }

                for (var alias in aliases) {
                  if (productName.contains(alias) ||
                      alias.contains(productName)) {
                    return true;
                  }
                }
                return false;
              }).firstOrNull;

              if (matchedProduct != null) {
                unitPrice = matchedProduct.price;
                item['unitPrice'] = unitPrice;
                item['productName'] = matchedProduct.name; // Use standard name
              }
            }

            item['totalPrice'] = unitPrice * quantity;
            calculatedTotal += (unitPrice * quantity);
          }

          if (items.isNotEmpty) {
            double currentTotal =
                double.tryParse(parsedData['totalAmount']?.toString() ?? '0') ??
                0.0;
            if (currentTotal == 0 || currentTotal != calculatedTotal) {
              parsedData['totalAmount'] = calculatedTotal;
            }
          }
        } catch (e) {
          debugPrint('Error fetching prices from DB: \$e');
        }

        return parsedData;
      } else {
        throw Exception("Failed to generate content");
      }
    } catch (e) {
      debugPrint("Gemini API Error: $e");
      throw Exception("Gemini API Error: $e");
    }
  }

  Map<String, dynamic> _mockParse(String input) {
    String lowerInput = input.toLowerCase();
    
    // Extract a potential name by finding capitalized words
    String extractedName = "Unknown";
    final words = input.split(' ');
    for (var w in words) {
        if (w.isNotEmpty && w[0].toUpperCase() == w[0] && !['How','Much','Does','Owe','Me','Baki','Koto','What','Is','Ka','Khata','Batao', 'Gave', 'Paid', 'Took'].contains(w)) {
            extractedName = w;
            break;
        }
    }
    
    if (extractedName == "Unknown" && words.isNotEmpty) {
      extractedName = words[0]; // fallback
    }

    // Is it a query?
    // Only query if they use question words, NOT if they give an amount.
    final numRegex = RegExp(r'\d+');
    final match = numRegex.firstMatch(input);
    double amount = 0.0;
    if (match != null) {
      amount = double.parse(match.group(0)!);
    }

    if (amount == 0.0 && (lowerInput.contains("how much") || lowerInput.contains("what") || lowerInput.contains("koto") || lowerInput.contains("kitna") || lowerInput.contains("khata batao"))) {
      return {
        "intent": "query",
        "customerName": extractedName
      };
    }

    // Is it a payment?
    if (lowerInput.contains("paid") || lowerInput.contains("gave") || lowerInput.contains("diye") || lowerInput.contains("dilo") || lowerInput.contains("jama")) {
      return {
        "intent": "transaction",
        "customerName": extractedName,
        "items": [],
        "totalAmount": amount,
        "paymentType": "paid",
      };
    }

    // Otherwise, assume it's a credit sale
    String product = "Item";
    final nameLower = extractedName.toLowerCase();
    final parts = lowerInput.split(nameLower);
    if (parts.length > 1) {
       String rest = parts[1].trim();
       rest = rest.replaceAll("took", "").replaceAll("bought", "").replaceAll("le gaya", "").replaceAll(match?.group(0) ?? "", "").trim();
       if (rest.isNotEmpty) {
           product = rest;
       }
    }

    return {
      "intent": "transaction",
      "customerName": extractedName,
      "items": [
        {
          "productName": product,
          "quantity": 1,
          "unitPrice": amount,
          "totalPrice": amount,
        }
      ],
      "totalAmount": amount,
      "paymentType": "credit",
    };
  }
}
