import 'package:cloud_firestore/cloud_firestore.dart';

class TrainingDataService {
  static Future<List<Map<String, dynamic>>> getTrainingData() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('training_data')
          .where('isValid', isEqualTo: true)
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('Training Data Error: $e');
      return [];
    }
  }
}
