import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:universal_html/html.dart' as html;

class PdfGenerator {
  static Future<void> downloadTopicQaPdf(
      String topicName, List<Map<String, dynamic>> questions) async {
    // Load Arabic-supporting fonts
    final arabicFont = await PdfGoogleFonts.cairoRegular();
    final arabicBold = await PdfGoogleFonts.cairoBold();

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: arabicFont,
        bold: arabicBold,
      ),
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          final content = <pw.Widget>[
            pw.Header(
              level: 0,
              child: pw.Text(
                '$topicName - Q&A Master Guide',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue900,
                ),
              ),
            ),
            pw.SizedBox(height: 20),
          ];

          if (questions.isEmpty) {
            content.add(pw.Text('No questions available for this topic.'));
          } else {
            for (int i = 0; i < questions.length; i++) {
              final q = questions[i];
              final questionText = q['text'] ?? q['question_text'] ?? 'Question ${i + 1}';
              
              // Handle different answer option formats
              List<String> choices = [];
              if (q.containsKey('option_a')) {
                choices = [
                  (q['option_a'] ?? '').toString(),
                  (q['option_b'] ?? '').toString(),
                  (q['option_c'] ?? '').toString(),
                  (q['option_d'] ?? '').toString(),
                ];
              } else {
                final optionsStr = q['options'] as String?;
                choices = optionsStr != null && optionsStr.isNotEmpty
                    ? optionsStr.split(',')
                    : (q['choices'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [];
              }

              final correctOptionStr = q['correct_option']?.toString() ?? q['correct_answer']?.toString() ?? 'A';
              
              // Map correctOptionStr ('A', 'B', etc.) to the actual answer text if possible
              String correctAnswerText = correctOptionStr;
              if (choices.isNotEmpty) {
                 final idx = correctOptionStr.codeUnitAt(0) - 'A'.codeUnitAt(0);
                 if (idx >= 0 && idx < choices.length) {
                   correctAnswerText = choices[idx].trim();
                 }
              }

              content.add(
                pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 24),
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey100,
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                    border: pw.Border.all(color: PdfColors.grey300),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Directionality(
                        textDirection: _containsArabic(questionText) ? pw.TextDirection.rtl : pw.TextDirection.ltr,
                        child: pw.Text(
                          'Q${i + 1}. $questionText',
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 12),
                      pw.Directionality(
                        textDirection: _containsArabic(correctAnswerText) ? pw.TextDirection.rtl : pw.TextDirection.ltr,
                        child: pw.Text(
                          'Answer: $correctAnswerText',
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.green800,
                          ),
                        ),
                      ),
                      if (q['explanation'] != null && q['explanation'].toString().isNotEmpty) ...[
                        pw.SizedBox(height: 4),
                        pw.Directionality(
                          textDirection: _containsArabic(q['explanation'].toString()) ? pw.TextDirection.rtl : pw.TextDirection.ltr,
                          child: pw.Text(
                            'Explanation: ${q['explanation']}',
                            style: const pw.TextStyle(
                              fontSize: 10,
                              color: PdfColors.grey700,
                            ),
                          ),
                        ),
                      ]
                    ],
                  ),
                ),
              );
            }
          }

          return content;
        },
      ),
    );

    final bytes = await pdf.save();
    final filename = '${topicName.replaceAll(' ', '_')}_QA.pdf';

    // Create a blob URL and trigger download via universal_html
    final blob = html.Blob([bytes], 'application/pdf');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', filename)
      ..click();
    html.Url.revokeObjectUrl(url);
  }

  static bool _containsArabic(String text) {
    // Simple check for Arabic unicode block
    final RegExp arabicRegex = RegExp(r'[\u0600-\u06FF]');
    return arabicRegex.hasMatch(text);
  }
}
