import 'package:cloud_firestore/cloud_firestore.dart';

class NaiveBayesService {
  static Future<Map<String, List<String>>> getTrainingData() async {
    Map<String, List<String>> data = {};

    final snapshot = await FirebaseFirestore.instance
        .collection('training_data')
        .where('isValid', isEqualTo: true)
        .get();

    for (var doc in snapshot.docs) {
      final item = doc.data();

      final label = item['label'] ?? '';
      final text = item['text'] ?? '';

      if (!data.containsKey(label)) {
        data[label] = [];
      }

      data[label]!.add(text.toLowerCase());
    }

    return data;
  }

  static Future<List<Map<String, dynamic>>> classifyLaporan(
    List<Map<String, dynamic>> kegiatan,
  ) async {
    try {
      List<Map<String, dynamic>> hasil = [];

      final trainingFirestore = await getTrainingData();

      for (var item in kegiatan) {
        final bentuk = item['bentuk']?.toString().trim() ?? '';

        final cleaned = _preprocessing(bentuk);

        final kategori = _naiveBayesClassification(cleaned, trainingFirestore);

        hasil.add({'kegiatan': bentuk, 'fitur': cleaned, 'kategori': kategori});
      }

      return hasil;
    } catch (e) {
      print('Naive Bayes Error: $e');

      return [];
    }
  }

  static String _preprocessing(String text) {
    text = text.toLowerCase();
    final stopwords = [
      'melaksanakan',
      'menyiapkan',
      'pelaksanaan',
      'kegiatan',
      'dan',
      'di',
      'ke',
      'untuk',
      'pada',
      'dengan',
      'serta',
      'yang',
      'dalam',
    ];
    for (var word in stopwords) {
      text = text.replaceAll(RegExp('\\b$word\\b'), '');
    }
    text = text
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return text;
  }

  static String _naiveBayesClassification(
    String input,
    Map<String, List<String>> trainingFirestore,
  ) {
    Map<String, int> scores = {};

    for (var category in trainingFirestore.keys) {
      scores[category] = 0;

      for (var keyword in trainingFirestore[category]!) {
        final cleanedKeyword = _preprocessing(keyword);

        final words = cleanedKeyword.split(' ');

        for (var word in words) {
          if (word.length > 3 && input.contains(word)) {
            scores[category] = scores[category]! + 1;
          }
        }
      }
    }

    String bestCategory = 'Tidak Diketahui';
    int highestScore = 0;

    scores.forEach((category, score) {
      if (score > highestScore) {
        highestScore = score;
        bestCategory = category;
      }
    });

    print('INPUT : $input');
    print('SCORES : $scores');
    print('HASIL : $bestCategory');

    return bestCategory;
  }
}
