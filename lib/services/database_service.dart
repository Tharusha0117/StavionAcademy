import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/content_model.dart';

class DatabaseService {
  // Firestore හි 'contents' එකතුව (Collection) වෙත යොමුව ලබා ගැනීම
  final CollectionReference contentCollection =
  FirebaseFirestore.instance.collection('contents');

  // පරිපාලක (Admin) විසින් නව දත්ත Firebase වෙත ඇතුළත් කිරීම
  Future<void> addContentDetailed({
    required String title,
    required String desc,
    required String type,
    required String url,
    required String grade,
    required String medium,
    required String subject,
    required String criteria,
  }) async {
    try {
      // දත්ත Map එකක් ලෙස Firestore වෙත ස්වයංක්‍රීයව සුරැකීම
      await contentCollection.add({
        'title': title,
        'description': desc,
        'type': type,
        'url': url,
        'grade': grade,
        'medium': medium,
        'subject': subject,
        'criteria': criteria,
        'timestamp': FieldValue.serverTimestamp(), // සුරකින වේලාව සටහන් කිරීම
      });
    } catch (e) {
      print("දත්ත ඇතුළත් කිරීමේ දෝෂය: $e");
      rethrow;
    }
  }

  // දෝෂය විසඳීම සඳහා එක් කළ නව ශ්‍රිතය:
  // අදාළ ශ්‍රේණියට සහ මාධ්‍යයට (SM/EM/TM) පවතින විෂයන් පමණක් පෙරීම
  Stream<List<String>> getAvailableSubjects(String grade, String medium) {
    return contentCollection
        .where('grade', isEqualTo: grade)
        .where('medium', isEqualTo: medium)
        .snapshots()
        .map((snapshot) {
      // දත්ත වලින් විෂය නාමයන් (subject names) පමණක් වෙන් කර ගෙන අද්විතීය ලැයිස්තුවක් සාදයි
      return snapshot.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['subject'] as String)
          .toSet() // එකම විෂය කිහිප වරක් පෙන්වීම වැළැක්වීමට
          .toList();
    });
  }

  // සියලුම දත්ත ලබා ගැනීමට (පරිපාලක පුවරුව සඳහා)
  Stream<List<ContentModel>> get allContents {
    return contentCollection
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ContentModel.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    });
  }

  // ශිෂ්‍යයා තෝරාගන්නා නිර්ණායක (Grade, Medium, Subject, Criteria) අනුව දත්ත පෙරීම
  Stream<List<ContentModel>> getFilteredContents({
    required String grade,
    required String medium,
    String? subject,
    String? criteria,
  }) {
    // මූලික පෙරීම: ශ්‍රේණිය සහ මාධ්‍යය අනුව
    Query query = contentCollection
        .where('grade', isEqualTo: grade)
        .where('medium', isEqualTo: medium);

    // විෂය තෝරාගෙන ඇත්නම් පමණක් එය එක් කිරීම
    if (subject != null) {
      query = query.where('subject', isEqualTo: subject);
    }

    // වර්ගීකරණය (Criteria - පොදු/ඒකක/ප්‍රශ්න පත්‍ර) තෝරාගෙන ඇත්නම් පමණක් එය එක් කිරීම
    if (criteria != null) {
      query = query.where('criteria', isEqualTo: criteria);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ContentModel.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    });
  }

  // දත්තයක් මැකීමට (Delete)
  Future<void> deleteContent(String id) async {
    try {
      await contentCollection.doc(id).delete();
    } catch (e) {
      print("දත්ත මැකීමේ දෝෂය: $e");
      rethrow;
    }
  }
}