import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoritesService {
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static DocumentReference<Map<String, dynamic>>? get _userDoc {
    final uid = _uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  static Future<List<String>> getFavorites() async {
    final doc = _userDoc;
    if (doc == null) return [];

    final snapshot = await doc.get();
    final data = snapshot.data();
    if (data == null || data['favoriteLigands'] == null) return [];

    return List<String>.from(data['favoriteLigands']);
  }

  static Future<void> toggleFavorite(String ligandId) async {
    final doc = _userDoc;
    if (doc == null) return;

    final current = await getFavorites();

    if (current.contains(ligandId)) {
      current.remove(ligandId);
    } else {
      current.add(ligandId);
    }

    await doc.set({'favoriteLigands': current}, SetOptions(merge: true));
  }

  static Future<bool> isFavorite(String ligandId) async {
    final favorites = await getFavorites();
    return favorites.contains(ligandId);
  }
}