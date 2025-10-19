// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:intl/intl.dart';

// final FirebaseFirestore _firestore = FirebaseFirestore.instance;
// final FirebaseAuth _auth = FirebaseAuth.instance;

// class DbService {
//   static final Map<String, Map<String, int>> _creneauStatsCache = {};
//   static final Map<String, List<Map<String, dynamic>>> _subscriptionCache = {};

//   // List of months for subscription calculations
//   static const List<String> _months = [
//     'Janvier',
//     'Février',
//     'Mars',
//     'Avril',
//     'Mai',
//     'Juin',
//     'Juillet',
//     'Août',
//     'Septembre',
//     'Octobre',
//     'Novembre',
//     'Décembre',
//   ];

//   // Articles Management
//   Future<List<Map<String, dynamic>>> getAllArticles() async {
//     final snapshot = await _firestore.collection('articles').get();
//     return snapshot.docs.map((doc) {
//       final data = doc.data();
//       data['id'] = doc.id;
//       return data;
//     }).toList();
//   }

//   Future<void> addArticle(Map<String, dynamic> article) async {
//     await _firestore.collection('articles').add(article);
//   }

//   Future<void> updateArticle(String id, Map<String, dynamic> article) async {
//     await _firestore.collection('articles').doc(id).update(article);
//   }

//   Future<void> deleteArticle(String id) async {
//     await _firestore.collection('articles').doc(id).delete();
//   }

//   // Settings Management (for WhatsApp number)
//   Future<Map<String, dynamic>> getSettings() async {
//     final doc = await _firestore.collection('settings').doc('general').get();
//     return doc.data() ?? {};
//   }

//   Future<void> updateSettings(Map<String, dynamic> settings) async {
//     await _firestore.collection('settings').doc('general').set(settings, SetOptions(merge: true));
//   }

//   /// Get the Firebase UID for an adherentId from the auth_mapping collection
//   Future<String?> getUidForAdherentId(String adherentId) async {
//     try {
//       final doc = await _firestore.collection('auth_mapping').doc(adherentId).get();
//       if (doc.exists) {
//         return doc.data()?['uid'] as String?;
//       }
//       return null;
//     } catch (e) {
//       print('Error retrieving UID for adherentId $adherentId: $e');
//       throw Exception('Failed to retrieve UID: $e');
//     }
//   }

//   /// Get the email for an adherentId from the auth_mapping collection
//   Future<String?> getEmailForAdherentId(String adherentId) async {
//     try {
//       final doc = await _firestore.collection('auth_mapping').doc(adherentId).get();
//       if (doc.exists) {
//         return doc.data()?['email'] as String?;
//       }
//       return null;
//     } catch (e) {
//       print('Error retrieving email for adherentId $adherentId: $e');
//       throw Exception('Failed to retrieve email: $e');
//     }
//   }

//   /// Récupérer les adhérents avec pagination
//   Future<List<Map<String, dynamic>>> getAllAdherentsPaginated({
//     int limit = 20,
//     DocumentSnapshot? startAfter,
//   }) async {
//     try {
//       Query<Map<String, dynamic>> query = _firestore
//           .collection('adherents')
//           .orderBy('timestamp')
//           .limit(limit);

//       if (startAfter != null) {
//         query = query.startAfterDocument(startAfter);
//       }

//       final snapshot = await query.get();
//       return snapshot.docs.map((doc) {
//         final data = doc.data();
//         return {
//           'id': doc.id,
//           ...data,
//         };
//       }).toList();
//     } catch (e) {
//       throw Exception('Échec de la récupération des adhérents paginés : $e');
//     }
//   }

//   /// Récupérer toutes les séances globales
//   Future<List<Map<String, dynamic>>> getAllSeances() async {
//     try {
//       final snapshot = await _firestore
//           .collectionGroup('seances')
//           .orderBy('date', descending: true)
//           .get();

//       return snapshot.docs.map((doc) {
//         final data = doc.data() as Map<String, dynamic>;
//         final adherentId = doc.reference.parent.parent?.parent.parent?.id;
//         final subscriptionId = doc.reference.parent.parent?.id;
//         return {
//           'id': doc.id,
//           'adherentId': adherentId,
//           'subscriptionId': subscriptionId,
//           ...data,
//         };
//       }).toList();
//     } catch (e) {
//       throw Exception('Échec de la récupération de toutes les séances : $e');
//     }
//   }

//   /// Récupère toutes les séances d'un adhérent en parcourant ses subscriptions, avec pagination
//   Future<List<Map<String, dynamic>>> getAllSeancesByAdherent(String adherentId) async {
//     try {
//       final subscriptionsSnapshot = await _firestore
//           .collection('adherents')
//           .doc(adherentId)
//           .collection('subscriptions')
//           .get();

//       List<Map<String, dynamic>> allSeances = [];
//       DocumentSnapshot? lastDocument;
//       bool hasMore = true;

//       for (var subscriptionDoc in subscriptionsSnapshot.docs) {
//         final subscriptionId = subscriptionDoc.id;
//         hasMore = true;
//         lastDocument = null;

//         while (hasMore) {
//           final seances = await getSeancesBySubscription(
//             adherentId,
//             subscriptionId,
//             startAfter: lastDocument,
//           );

//           if (seances.isEmpty) {
//             hasMore = false;
//             break;
//           }

//           allSeances.addAll(seances);
//           lastDocument = await FirebaseFirestore.instance
//               .collection('adherents')
//               .doc(adherentId)
//               .collection('subscriptions')
//               .doc(subscriptionId)
//               .collection('seances')
//               .doc(seances.last['id'])
//               .get();
//         }
//       }

//       allSeances.sort((a, b) => (b['date'] as Timestamp).compareTo(a['date'] as Timestamp));

//       return allSeances;
//     } catch (e) {
//       throw Exception('Échec de la récupération de toutes les séances : $e');
//     }
//   }

//   /// Récupère les séances d'une subscription avec pagination
//   Future<List<Map<String, dynamic>>> getSeancesBySubscription(
//     String adherentId,
//     String subscriptionId, {
//     DocumentSnapshot? startAfter,
//   }) async {
//     try {
//       Query query = FirebaseFirestore.instance
//           .collection('adherents')
//           .doc(adherentId)
//           .collection('subscriptions')
//           .doc(subscriptionId)
//           .collection('seances')
//           .orderBy('date', descending: true)
//           .limit(20);

//       if (startAfter != null) {
//         query = query.startAfterDocument(startAfter);
//       }

//       final querySnapshot = await query.get();
//       return querySnapshot.docs
//           .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
//           .toList();
//     } catch (e) {
//       throw Exception('Failed to fetch seances: $e');
//     }
//   }

//   /// Met à jour les scores et la distance totale d'un adhérent
//   Future<void> updateAdherentScores(String adherentId) async {
//     try {
//       final phaseCoefficients = {
//         'Initiation': 1,
//         'Crawl': 2,
//         'Dos': 3,
//         'Brasse': 4,
//         'Papillon': 5,
//         'Entraînement d\'élite': 6,
//       };

//       print('Fetching sessions for adherent $adherentId...');
//       final seances = await getAllSeancesByAdherent(adherentId);
//       print('Found ${seances.length} sessions for adherent $adherentId');

//       int totalScore = 0;
//       int totalDistance = 0;

//       for (var seance in seances) {
//         print('Processing session ${seance['id']} for adherent $adherentId');
//         print('Session data: $seance');

//         if (seance['assiduite'] != 'Présent') {
//           print('Skipping session ${seance['id']}: assiduite is ${seance['assiduite']}');
//           continue;
//         }

//         if (!seance.containsKey('phase') || seance['phase'] == null) {
//           print('Séance sans phase pour adhérent $adherentId, séance ID: ${seance['id']}');
//           continue;
//         }
//         if (!seance.containsKey('competences') || seance['competences'] == null) {
//           print('Séance sans compétences pour adhérent $adherentId, séance ID: ${seance['id']}');
//           continue;
//         }

//         final competences = seance['competences'] as Map<String, dynamic>? ?? {};
//         final phase = seance['phase'] as String;
//         final coefficient = phaseCoefficients[phase] ?? 1;

//         if (!phaseCoefficients.containsKey(phase)) {
//           print('Phase inconnue "$phase" pour adhérent $adherentId, séance ID: ${seance['id']}, coefficient par défaut: 1');
//         }

//         int scoreSum = 0;
//         competences.forEach((key, value) {
//           if (value is String) {
//             final parts = value.split('/');
//             final current = int.tryParse(parts[0]) ?? 0;
//             scoreSum += current;
//             print('Competence $key: $value, adding $current to scoreSum (now $scoreSum)');
//           } else {
//             print('Valeur de compétence invalide pour $key dans séance ${seance['id']}');
//           }
//         });

//         totalScore += scoreSum * coefficient;
//         totalDistance += (seance['distanceNagee'] as int? ?? 0);
//         print('After session ${seance['id']}: totalScore=$totalScore, totalDistance=$totalDistance');
//       }

//       await _firestore.collection('adherents').doc(adherentId).update({
//         'totalScore': totalScore,
//         'totalDistance': totalDistance,
//       });

//       print('Scores mis à jour pour adhérent $adherentId: totalScore=$totalScore, totalDistance=$totalDistance');
//     } catch (e) {
//       print('Erreur lors de la mise à jour des scores pour l\'adhérent $adherentId : $e');
//       throw Exception('Échec de la mise à jour des scores : $e');
//     }
//   }

//   /// Met à jour les scores de tous les adhérents (pour les données historiques)
//   Future<void> updateAllAdherentScores() async {
//     try {
//       DocumentSnapshot? lastDocument;
//       bool hasMore = true;

//       while (hasMore) {
//         final adherents = await getAllAdherentsPaginated(
//           limit: 100,
//           startAfter: lastDocument,
//         );

//         if (adherents.isEmpty) {
//           hasMore = false;
//           break;
//         }

//         lastDocument = await FirebaseFirestore.instance
//             .collection('adherents')
//             .doc(adherents.last['id'])
//             .get();

//         for (var adherent in adherents) {
//           final adherentId = adherent['id'];
//           print('Updating scores for adherent $adherentId');
//           await updateAdherentScores(adherentId);
//         }
//       }
//       print('All adherent scores updated successfully');
//     } catch (e) {
//       print('Error updating adherent scores: $e');
//       throw Exception('Échec de la mise à jour des scores pour tous les adhérents : $e');
//     }
//   }

//   /// Insère une nouvelle séance pour une subscription donnée
//   Future<void> insertSeance(
//       String adherentId, String subscriptionId, Map<String, dynamic> seanceData) async {
//     try {
//       if (adherentId.isEmpty || subscriptionId.isEmpty) {
//         throw Exception('AdherentId ou SubscriptionId ne peut pas être vide.');
//       }
//       if (seanceData.isEmpty ||
//           !seanceData.containsKey('date') ||
//           !seanceData.containsKey('assiduite') ||
//           !seanceData.containsKey('phase') ||
//           !seanceData.containsKey('competences')) {
//         throw Exception('Les données de la séance sont incomplètes.');
//       }

//       final adherentDoc = await _firestore.collection('adherents').doc(adherentId).get();
//       if (!adherentDoc.exists) {
//         throw Exception('Adhérent non trouvé.');
//       }
//       final subscriptionDoc = await _firestore
//           .collection('adherents')
//           .doc(adherentId)
//           .collection('subscriptions')
//           .doc(subscriptionId)
//           .get();
//       if (!subscriptionDoc.exists) {
//         throw Exception('Subscription non trouvée.');
//       }

//       final seanceRef = _firestore
//           .collection('adherents')
//           .doc(adherentId)
//           .collection('subscriptions')
//           .doc(subscriptionId)
//           .collection('seances')
//           .doc();
//       await seanceRef.set({
//         ...seanceData,
//         'timestamp': FieldValue.serverTimestamp(),
//       });

//       await updateAdherentScores(adherentId);
//     } catch (e) {
//       throw Exception('Échec de l\'insertion de la séance : $e');
//     }
//   }

//   /// Met à jour une séance existante
//   Future<void> updateSeance(String adherentId, String subscriptionId, String seanceId,
//       Map<String, dynamic> updatedData) async {
//     try {
//       if (adherentId.isEmpty || subscriptionId.isEmpty || seanceId.isEmpty) {
//         throw Exception('AdherentId, SubscriptionId ou SeanceId ne peut pas être vide.');
//       }
//       if (updatedData.isEmpty ||
//           !updatedData.containsKey('date') ||
//           !updatedData.containsKey('assiduite') ||
//           !updatedData.containsKey('phase') ||
//           !updatedData.containsKey('competences')) {
//         throw Exception('Les données mises à jour sont incomplètes.');
//       }

//       final seanceDoc = await _firestore
//           .collection('adherents')
//           .doc(adherentId)
//           .collection('subscriptions')
//           .doc(subscriptionId)
//           .collection('seances')
//           .doc(seanceId)
//           .get();
//       if (!seanceDoc.exists) {
//         throw Exception('Séance non trouvée.');
//       }

//       await _firestore
//           .collection('adherents')
//           .doc(adherentId)
//           .collection('subscriptions')
//           .doc(subscriptionId)
//           .collection('seances')
//           .doc(seanceId)
//           .update({
//         ...updatedData,
//         'timestamp': FieldValue.serverTimestamp(),
//       });

//       await updateAdherentScores(adherentId);
//     } catch (e) {
//       throw Exception('Erreur lors de la mise à jour de la séance : $e');
//     }
//   }

//   /// Supprime une séance existante
//   Future<void> deleteSeance(
//       String adherentId, String subscriptionId, String seanceId) async {
//     try {
//       if (adherentId.isEmpty || subscriptionId.isEmpty || seanceId.isEmpty) {
//         throw Exception('AdherentId, SubscriptionId ou SeanceId ne peut pas être vide.');
//       }

//       final seanceDoc = await _firestore
//           .collection('adherents')
//           .doc(adherentId)
//           .collection('subscriptions')
//           .doc(subscriptionId)
//           .collection('seances')
//           .doc(seanceId)
//           .get();
//       if (!seanceDoc.exists) {
//         throw Exception('Séance non trouvée.');
//       }

//       await _firestore
//           .collection('adherents')
//           .doc(adherentId)
//           .collection('subscriptions')
//           .doc(subscriptionId)
//           .collection('seances')
//           .doc(seanceId)
//           .delete();

//       await updateAdherentScores(adherentId);
//     } catch (e) {
//       throw Exception('Échec de la suppression de la séance : $e');
//     }
//   }

//   /// Récupérer tous les adhérents avec limite
//   Future<List<Map<String, dynamic>>> getAllAdherents({int limit = 100}) async {
//     final snapshot = await FirebaseFirestore.instance
//         .collection('adherents')
//         .limit(limit)
//         .get();
//     return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
//   }

//   /// Récupérer toutes les subscriptions avec collectionGroup (optimisé)
//   Future<List<Map<String, dynamic>>> getAllSubscriptions({int limit = 1000}) async {
//     String cacheKey = 'allSubscriptions_limit_$limit';
//     if (_subscriptionCache.containsKey(cacheKey)) {
//       return _subscriptionCache[cacheKey]!;
//     }

//     final snapshot = await FirebaseFirestore.instance
//         .collectionGroup('subscriptions')
//         .limit(limit)
//         .get();

//     final allSubscriptions = snapshot.docs.map((doc) {
//       final data = doc.data() as Map<String, dynamic>;
//       final adherentId = doc.reference.parent.parent?.id;
//       return {
//         'id': doc.id,
//         'adherentId': adherentId,
//         ...data,
//       };
//     }).toList();

//     _subscriptionCache[cacheKey] = allSubscriptions;
//     return allSubscriptions;
//   }

//   /// Récupérer les subscriptions filtrées par mois (optimisé)
//   Future<List<Map<String, dynamic>>> getSubscriptionsByMonth(String mois) async {
//     if (_subscriptionCache.containsKey(mois)) {
//       return _subscriptionCache[mois]!;
//     }

//     final snapshot = await FirebaseFirestore.instance
//         .collectionGroup('subscriptions')
//         .where('mois', isEqualTo: mois)
//         .get();

//     final allSubscriptions = snapshot.docs.map((doc) {
//       final data = doc.data() as Map<String, dynamic>;
//       final adherentId = doc.reference.parent.parent?.id;
//       return {
//         'id': doc.id,
//         'adherentId': adherentId,
//         ...data,
//       };
//     }).toList();

//     _subscriptionCache[mois] = allSubscriptions;
//     return allSubscriptions;
//   }

//   /// Récupérer le nombre total d'adhérents
//   Future<int> getAdherentsCount() async {
//     try {
//       final doc = await _firestore.collection('stats').doc('adherents_count').get();
//       if (doc.exists) {
//         return doc.data()!['total'] as int? ?? 0;
//       }
//       return 0;
//     } catch (e) {
//       print('Erreur lors de la récupération du compteur d\'adhérents : $e');
//       throw Exception('Échec de la récupération du compteur : $e');
//     }
//   }

//   /// Initialiser le compteur d'adhérents
//   Future<void> initializeAdherentsCount() async {
//     try {
//       final adherentsSnapshot = await _firestore.collection('adherents').get();
//       final totalAdherents = adherentsSnapshot.docs.length;

//       await _firestore.collection('stats').doc('adherents_count').set({
//         'total': totalAdherents,
//       });
//       print('Compteur d\'adhérents initialisé à $totalAdherents');
//     } catch (e) {
//       print('Erreur lors de l\'initialisation du compteur : $e');
//       throw Exception('Échec de l\'initialisation du compteur : $e');
//     }
//   }

//   /// Supprimer un adhérent
//   Future<void> deleteAdherent(String adherentId, {bool deleteSubscriptions = true}) async {
//     print('Début de deleteAdherent pour adherentId: $adherentId');
//     try {
//       final batch = _firestore.batch();
//       print('Ajout de la suppression de l\'adhérent avec ID: $adherentId');
//       batch.delete(_firestore.collection('adherents').doc(adherentId));

//       if (deleteSubscriptions) {
//         print('Suppression des subscriptions demandée pour adherentId: $adherentId');
//         final subscriptionsSnapshot = await _firestore
//             .collection('adherents')
//             .doc(adherentId)
//             .collection('subscriptions')
//             .get();
//         print('Nombre de subscriptions trouvés: ${subscriptionsSnapshot.docs.length}');
//         if (subscriptionsSnapshot.docs.isNotEmpty) {
//           for (var doc in subscriptionsSnapshot.docs) {
//             print('Tentative de suppression de la subscription avec ID: ${doc.id}');
//             try {
//               batch.delete(doc.reference);
//               print('Subscription avec ID ${doc.id} marqué pour suppression');
//             } catch (e) {
//               print('Erreur lors de la suppression de la subscription ${doc.id}: $e');
//             }
//           }
//         } else {
//           print('Aucune subscription trouvée pour adherentId: $adherentId');
//         }
//       }

//       final counterRef = _firestore.collection('stats').doc('adherents_count');
//       batch.set(
//         counterRef,
//         {'total': FieldValue.increment(-1)},
//         SetOptions(merge: true),
//       );

//       print('Exécution du batch pour adherentId: $adherentId');
//       await batch.commit();
//       print('Batch exécuté avec succès pour adherentId: $adherentId');
//       print('Suppression réussie pour adherentId: $adherentId');
//       _subscriptionCache.clear();
//     } catch (e) {
//       print('Erreur dans deleteAdherent pour adherentId: $adherentId - $e');
//       throw Exception('Erreur lors de la suppression de l\'adhérent : $e');
//     }
//   }

//   /// Insérer un adhérent avec timestamp
//   Future<String> insertAdherent(Map<String, dynamic> adherent) async {
//     try {
//       final batch = _firestore.batch();

//       final docRef = _firestore.collection('adherents').doc();
//       batch.set(docRef, {
//         ...adherent,
//         'timestamp': FieldValue.serverTimestamp(),
//       });

//       final counterRef = _firestore.collection('stats').doc('adherents_count');
//       batch.set(
//         counterRef,
//         {'total': FieldValue.increment(1)},
//         SetOptions(merge: true),
//       );

//       await batch.commit();
//       print('Adhérent inséré avec ID: ${docRef.id}');
//       return docRef.id;
//     } catch (e) {
//       print('Erreur dans insertAdherent: $e');
//       throw Exception('Échec de l\'insertion de l\'adhérent : $e');
//     }
//   }

//   /// Insérer une subscription avec vérification et batch
//   Future<void> insertSubscription(String adherentId, Map<String, dynamic> subscription) async {
//     try {
//       final type = subscription['type'] as String? ?? 'starter';
//       final moisDebut = subscription['mois'] as String;
//       final groupeId = subscription['groupeId'] as String?;
//       if (groupeId == null) {
//         throw Exception('groupeId est requis.');
//       }

//       int nombreMois = 1;
//       switch (type.toLowerCase()) {
//         case 'silver':
//           nombreMois = 3;
//           break;
//         case 'gold':
//           nombreMois = 6;
//           break;
//         case 'diamond':
//           nombreMois = 12;
//           break;
//       }

//       List<Map<String, dynamic>> subscriptionsToInsert = [];
//       for (int i = 0; i < nombreMois; i++) {
//         final mois = _getMoisSuivant(moisDebut, i);
//         final startDate = _calculateStartDate(mois);
//         final endDate = _calculateEndDate(mois);

//         subscriptionsToInsert.add({
//           'type': type,
//           'mois': mois,
//           'groupeId': groupeId,
//           'startDate': startDate.toIso8601String(),
//           'endDate': endDate.toIso8601String(),
//           'timestamp': FieldValue.serverTimestamp(),
//         });
//       }

//       await insertMultipleSubscriptions(adherentId, subscriptionsToInsert);
//     } catch (e) {
//       throw Exception('Échec de l\'insertion de la subscription : $e');
//     }
//   }

//   // Helper pour calculer la date de début (1er jour du mois)
//   DateTime _calculateStartDate(String mois) {
//     final moisIndex = _months.indexOf(mois) + 1;
//     final currentYear = DateTime.now().year;
//     return DateTime(currentYear, moisIndex, 1);
//   }

//   // Helper pour calculer la date de fin (dernier jour du mois)
//   DateTime _calculateEndDate(String mois) {
//     final moisIndex = _months.indexOf(mois) + 1;
//     final currentYear = DateTime.now().year;
//     return DateTime(currentYear, moisIndex + 1, 0); // 0 donne le dernier jour du mois précédent
//   }

//   // Fonction helper pour calculer le mois suivant
//   String _getMoisSuivant(String moisDebut, int offset) {
//     final moisList = _months;
//     final indexDebut = moisList.indexOf(moisDebut);
//     final newIndex = (indexDebut + offset) % 12;
//     return moisList[newIndex];
//   }

//   /// Insérer plusieurs subscriptions
//   Future<void> insertMultipleSubscriptions(String adherentId, List<Map<String, dynamic>> subscriptions) async {
//     try {
//       final batch = _firestore.batch();
//       final moisSet = <String>{};

//       for (var subscription in subscriptions) {
//         final mois = subscription['mois'] as String;
//         final groupeId = subscription['groupeId'] as String;

//         // Vérifier les doublons basés sur mois et groupeId
//         final existingSnapshot = await _firestore
//             .collection('adherents')
//             .doc(adherentId)
//             .collection('subscriptions')
//             .where('mois', isEqualTo: mois)
//             .where('groupeId', isEqualTo: groupeId)
//             .limit(1)
//             .get();

//         if (existingSnapshot.docs.isNotEmpty) {
//           throw Exception('Une subscription existe déjà pour $mois et ce groupe.');
//         }

//         final subscriptionRef = _firestore
//             .collection('adherents')
//             .doc(adherentId)
//             .collection('subscriptions')
//             .doc();
//         batch.set(subscriptionRef, {
//           ...subscription,
//           'adherentId': adherentId,
//         });
//         moisSet.add(mois);
//       }

//       await batch.commit();
//       for (var mois in moisSet) {
//         _subscriptionCache.remove(mois); // Mettre à jour le cache
//       }
//     } catch (e) {
//       throw Exception('Échec de l\'insertion des subscriptions multiples : $e');
//     }
//   }

//   /// Mettre à jour une subscription
//   Future<void> updateSubscription(String adherentId, String subscriptionId, Map<String, dynamic> data) async {
//     try {
//       await _firestore
//           .collection('adherents')
//           .doc(adherentId)
//           .collection('subscriptions')
//           .doc(subscriptionId)
//           .update(data);
//       final mois = data['mois'] as String?;
//       if (mois != null) _subscriptionCache.remove(mois);
//     } catch (e) {
//       throw Exception('Erreur lors de la mise à jour de la subscription : $e');
//     }
//   }

//   /// Récupérer un adhérent par ID
//   Future<Map<String, dynamic>?> getAdherentById(String adherentId) async {
//     try {
//       final doc = await _firestore.collection('adherents').doc(adherentId).get();
//       return doc.exists ? {'id': doc.id, ...doc.data()!} : null;
//     } catch (e) {
//       throw Exception('É однимément de la récupération de l\'adhérent : $e');
//     }
//   }

//   /// Mettre à jour un adhérent
//   Future<void> updateAdherent(String adherentId, Map<String, dynamic> updatedData) async {
//     try {
//       await _firestore.collection('adherents').doc(adherentId).update(updatedData);
//     } catch (e) {
//       throw Exception('Erreur lors de la mise à jour de l\'adhérent : $e');
//     }
//   }

//   /// Récupérer les subscriptions par adhérent
//   Future<List<Map<String, dynamic>>> getSubscriptionsByAdherentId(String adherentId) async {
//     try {
//       final snapshot = await _firestore
//           .collection('adherents')
//           .doc(adherentId)
//           .collection('subscriptions')
//           .get();
//       return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
//     } catch (e) {
//       throw Exception('Erreur lors de la récupération des subscriptions: $e');
//     }
//   }

//   /// Supprimer une subscription
//   Future<void> deleteSubscription(String adherentId, String subscriptionId) async {
//     try {
//       final doc = await _firestore
//           .collection('adherents')
//           .doc(adherentId)
//           .collection('subscriptions')
//           .doc(subscriptionId)
//           .get();
//       if (doc.exists) {
//         final mois = doc.data()?['mois'] as String?;
//         await doc.reference.delete();
//         if (mois != null) {
//           await decrementCreneauStats(mois, (doc.data()?['creneaux'] as List<dynamic>?)?.cast<String>() ?? []);
//           _subscriptionCache.remove(mois);
//         }
//       }
//     } catch (e) {
//       throw Exception('Échec de la suppression de la subscription : $e');
//     }
//   }

//   /// Décrémenter les statistiques des créneaux
//   Future<void> decrementCreneauStats(String mois, List<String> creneaux) async {
//     try {
//       final docRef = _firestore.collection('creneau_stats').doc(mois);
//       final doc = await docRef.get();

//       Map<String, int> creneauStats = doc.exists
//           ? (doc.data() as Map<String, dynamic>).map((k, v) => MapEntry(k, v as int))
//           : {};

//       for (String creneau in creneaux) {
//         creneauStats[creneau] = (creneauStats[creneau] ?? 0) > 0 ? creneauStats[creneau]! - 1 : 0;
//       }

//       await docRef.set(creneauStats);
//       _creneauStatsCache[mois] = creneauStats;
//       print('Statistiques des créneaux décrementées pour $mois');
//     } catch (e) {
//       print('Erreur dans decrementCreneauStats : $e');
//     }
//   }

//   /// Vider le cache
//   void clearCache() {
//     _creneauStatsCache.clear();
//     _subscriptionCache.clear();
//     print('Cache vidé');
//   }

//   /// Comparer deux listes
//   bool listEquals(List<String> list1, List<String> list2) {
//     if (list1.length != list2.length) return false;
//     for (int i = 0; i < list1.length; i++) {
//       if (list1[i] != list2[i]) return false;
//     }
//     return true;
//   }

//   /// Incrémenter les statistiques des créneaux
//   Future<void> updateCreneauStats(String mois, List<String> creneaux) async {
//     try {
//       final docRef = _firestore.collection('creneau_stats').doc(mois);
//       final doc = await docRef.get();

//       Map<String, int> creneauStats = doc.exists
//           ? (doc.data() as Map<String, dynamic>).map((k, v) => MapEntry(k, v as int))
//           : {};

//       for (String creneau in creneaux) {
//         creneauStats[creneau] = (creneauStats[creneau] ?? 0) + 1;
//       }

//       await docRef.set(creneauStats);
//       _creneauStatsCache[mois] = creneauStats;
//       print('Statistiques des créneaux mises à jour pour $mois');
//     } catch (e) {
//       print('Erreur dans updateCreneauStats : $e');
//     }
//   }

//   /// Rechercher des adhérents
//   Future<List<Map<String, dynamic>>> searchAdherents(String searchTerm) async {
//     try {
//       final searchLower = searchTerm.toLowerCase();
//       QuerySnapshot querySnapshot = await _firestore.collection('adherents').get();

//       return querySnapshot.docs.map((doc) {
//         final data = doc.data() as Map<String, dynamic>;
//         data['id'] = doc.id;
//         return data;
//       }).where((adherent) {
//         final nom = adherent['nom']?.toString().toLowerCase() ?? '';
//         final prenom = adherent['prenom']?.toString().toLowerCase() ?? '';
//         final matricule = adherent['matricule']?.toString().toLowerCase() ?? '';
//         final telephone = adherent['telephone']?.toString().toLowerCase() ?? '';
//         final email = adherent['email']?.toString().toLowerCase() ?? '';
//         final nomComplet = '$nom $prenom';
//         final nomCompletInverse = '$prenom $nom';

//         return nom.contains(searchLower) ||
//             prenom.contains(searchLower) ||
//             matricule.contains(searchLower) ||
//             telephone.contains(searchLower) ||
//             email.contains(searchLower) ||
//             nomComplet.contains(searchLower) ||
//             nomCompletInverse.contains(searchLower);
//       }).toList();
//     } catch (e) {
//       print('Erreur lors de la récupération des données : $e');
//       throw Exception('Échec de la recherche des adhérents: $e');
//     }
//   }

//   /// Récupérer les adhérents par mois et créneau (optimisé avec collectionGroup)
//   Future<List<Map<String, dynamic>>> getAdherentsByMoisAndCreneau(String mois, String creneau) async {
//     try {
//       final subscriptionsSnapshot = await _firestore
//           .collectionGroup('subscriptions')
//           .where('mois', isEqualTo: mois)
//           .where('creneaux', arrayContains: creneau)
//           .get();

//       List<Map<String, dynamic>> adherents = [];
//       Set<String> processedAdherentIds = {};

//       for (var subscriptionDoc in subscriptionsSnapshot.docs) {
//         final subscriptionData = subscriptionDoc.data();
//         final adherentId = subscriptionDoc.reference.parent.parent?.id;

//         if (adherentId == null || processedAdherentIds.contains(adherentId)) continue;

//         final adherentDoc = await _firestore.collection('adherents').doc(adherentId).get();
//         if (adherentDoc.exists) {
//           adherents.add({
//             ...adherentDoc.data() as Map<String, dynamic>,
//             'idAdherent': adherentId,
//             'subscriptions': subscriptionData,
//           });
//           processedAdherentIds.add(adherentId);
//         }
//       }

//       return adherents;
//     } catch (e) {
//       throw Exception('Erreur lors de la récupération des adhérents : $e');
//     }
//   }

//   /// Create a Firebase Authentication account and adherent document with adherentId = uid
//   Future<String> createAdherentAccount({
//     required String email,
//     required String password,
//     required String nom,
//     required String prenom,
//     required String matricule,
//     String? telephone,
//     int totalScore = 0,
//     int totalDistance = 0,
//     bool createDefaultSubscription = false,
//   }) async {
//     try {
//       print('Creating adherent with email: $email');
//       final userCredential = await _auth.createUserWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
//       final String uid = userCredential.user!.uid;
//       print('User created with UID: $uid');

//       await _firestore.collection('adherents').doc(uid).set({
//         'nom': nom,
//         'prenom': prenom,
//         'matricule': matricule,
//         'telephone': telephone,
//         'totalScore': totalScore,
//         'totalDistance': totalDistance,
//         'uid': uid,
//         'email': email,
//         'timestamp': FieldValue.serverTimestamp(),
//       });
//       print('Adherent document created with ID: $uid');

//       await _firestore.collection('auth_mapping').doc(uid).set({
//         'adherentId': uid,
//         'uid': uid,
//         'email': email,
//         'timestamp': FieldValue.serverTimestamp(),
//       });
//       print('auth_mapping entry created for adherentId: $uid');

//       print('Adherent account created with adherentId: $uid');
//       return uid;
//     } catch (e) {
//       print('Error creating adherent: $e');
//       throw Exception('Échec de la création de l\'adhérent : $e');
//     }
//   }

//   /// Récupère l'évolution des scores totaux et la dernière séance pour toutes les subscriptions jusqu'à une date
//   Future<Map<DateTime, Map<String, dynamic>>> getScoreEvolutionByAdherent(
//     String adherentId, {
//     DateTime? untilDate,
//   }) async {
//     try {
//       const phaseCoefficients = {
//         'Initiation': 1,
//         'Crawl': 2,
//         'Dos': 3,
//         'Brasse': 4,
//         'Papillon': 5,
//         'Entraînement d\'élite': 6,
//       };

//       final subscriptions = await getSubscriptionsByAdherentId(adherentId);
//       final scoreEvolution = <DateTime, Map<String, dynamic>>{};

//       for (var subscription in subscriptions) {
//         final subscriptionId = subscription['id'] as String;
//         final seances = await getSeancesBySubscription(adherentId, subscriptionId);

//         seances.sort((a, b) => (a['date'] as Timestamp).compareTo(b['date']));

//         int cumulativeScore = 0;
//         Timestamp? lastSeanceDate;

//         for (var seance in seances) {
//           final seanceDate = (seance['date'] as Timestamp).toDate();
//           if (untilDate != null && seanceDate.isAfter(untilDate)) continue;

//           if (seance['assiduite'] == 'Présent') {
//             final competences = seance['competences'] as Map<String, dynamic>? ?? {};
//             final phase = seance['phase'] as String;
//             final coefficient = phaseCoefficients[phase] ?? 1;
//             int scoreSum = 0;

//             competences.forEach((key, value) {
//               if (value is String) {
//                 final parts = value.split('/');
//                 final current = int.tryParse(parts[0]) ?? 0;
//                 scoreSum += current;
//               }
//             });

//             cumulativeScore += scoreSum * coefficient;
//           }

//           lastSeanceDate = seance['date'] as Timestamp;

//           final dateKey = DateTime(seanceDate.year, seanceDate.month, seanceDate.day);
//           scoreEvolution[dateKey] = {
//             'totalScore': cumulativeScore,
//             'lastSeanceDate': lastSeanceDate,
//             'subscriptionId': subscriptionId,
//             'mois': subscription['mois'],
//           };
//         }

//         await updateSubscriptionSummary(adherentId, subscriptionId, cumulativeScore, lastSeanceDate);
//       }

//       return scoreEvolution;
//     } catch (e) {
//       print('Erreur lors de la récupération de l\'évolution des scores : $e');
//       throw Exception('Échec de la récupération de l\'évolution : $e');
//     }
//   }

//   /// Met à jour le score total et la date de la dernière séance dans Firestore
//   Future<void> updateSubscriptionSummary(
//     String adherentId,
//     String subscriptionId,
//     int totalScore,
//     Timestamp? lastSeanceDate,
//   ) async {
//     try {
//       await FirebaseFirestore.instance
//           .collection('adherents')
//           .doc(adherentId)
//           .collection('subscriptions')
//           .doc(subscriptionId)
//           .update({
//         'totalScore': totalScore,
//         'lastSeanceDate': lastSeanceDate,
//         'updatedAt': FieldValue.serverTimestamp(),
//       });
//     } catch (e) {
//       print('Erreur lors de la mise à jour du résumé de la subscription : $e');
//       throw Exception('Échec de la mise à jour du résumé : $e');
//     }
//   }

//   // Piscines Management
//   Future<List<Map<String, dynamic>>> getAllPiscines() async {
//     try {
//       final snapshot = await _firestore.collection('piscines').orderBy('timestamp', descending: true).get();
//       return snapshot.docs.map((doc) {
//         final data = doc.data();
//         data['id'] = doc.id;
//         return data;
//       }).toList();
//     } catch (e) {
//       print('Erreur lors de la récupération des piscines: $e');
//       throw Exception('Échec de la récupération des piscines: $e');
//     }
//   }

//   Future<void> addPiscine(Map<String, dynamic> piscine) async {
//     try {
//       await _firestore.collection('piscines').add({
//         ...piscine,
//         'timestamp': FieldValue.serverTimestamp(),
//       });
//     } catch (e) {
//       print('Erreur lors de l\'ajout de la piscine: $e');
//       throw Exception('Échec de l\'ajout de la piscine: $e');
//     }
//   }

//   Future<void> updatePiscine(String id, Map<String, dynamic> piscine) async {
//     try {
//       await _firestore.collection('piscines').doc(id).update({
//         ...piscine,
//         'timestamp': FieldValue.serverTimestamp(),
//       });
//     } catch (e) {
//       print('Erreur lors de la mise à jour de la piscine: $e');
//       throw Exception('Échec de la mise à jour de la piscine: $e');
//     }
//   }

//   Future<void> deletePiscine(String id) async {
//     try {
//       await _firestore.collection('piscines').doc(id).delete();
//     } catch (e) {
//       print('Erreur lors de la suppression de la piscine: $e');
//       throw Exception('Échec de la suppression de la piscine: $e');
//     }
//   }

//   // Coaches Management
//   Future<List<Map<String, dynamic>>> getAllCoaches() async {
//     try {
//       final snapshot = await _firestore.collection('coaches').orderBy('timestamp', descending: true).get();
//       return snapshot.docs.map((doc) {
//         final data = doc.data();
//         data['id'] = doc.id;
//         return data;
//       }).toList();
//     } catch (e) {
//       print('Erreur lors de la récupération des coaches: $e');
//       throw Exception('Échec de la récupération des coaches: $e');
//     }
//   }

//   Future<void> addCoach(Map<String, dynamic> coach) async {
//     try {
//       await _firestore.collection('coaches').add({
//         ...coach,
//         'timestamp': FieldValue.serverTimestamp(),
//       });
//     } catch (e) {
//       print('Erreur lors de l\'ajout du coach: $e');
//       throw Exception('Échec de l\'ajout du coach: $e');
//     }
//   }

//   Future<void> updateCoach(String id, Map<String, dynamic> coach) async {
//     try {
//       await _firestore.collection('coaches').doc(id).update({
//         ...coach,
//         'timestamp': FieldValue.serverTimestamp(),
//       });
//     } catch (e) {
//       print('Erreur lors de la mise à jour du coach: $e');
//       throw Exception('Échec de la mise à jour du coach: $e');
//     }
//   }

//   Future<void> deleteCoach(String id) async {
//     try {
//       await _firestore.collection('coaches').doc(id).delete();
//     } catch (e) {
//       print('Erreur lors de la suppression du coach: $e');
//       throw Exception('Échec de la suppression du coach: $e');
//     }
//   }

//   // Groupes Management
//   Future<List<Map<String, dynamic>>> getAllGroupes() async {
//     try {
//       final snapshot = await _firestore.collection('groupes').orderBy('timestamp', descending: true).get();
//       return snapshot.docs.map((doc) {
//         final data = doc.data();
//         data['id'] = doc.id;
//         return data;
//       }).toList();
//     } catch (e) {
//       print('Erreur lors de la récupération des groupes: $e');
//       throw Exception('Échec de la récupération des groupes: $e');
//     }
//   }

//   Future<void> addGroupe(Map<String, dynamic> groupe) async {
//     try {
//       await _firestore.collection('groupes').add({
//         ...groupe,
//         'timestamp': FieldValue.serverTimestamp(),
//       });
//     } catch (e) {
//       print('Erreur lors de l\'ajout du groupe: $e');
//       throw Exception('Échec de l\'ajout du groupe: $e');
//     }
//   }

//   Future<void> updateGroupe(String id, Map<String, dynamic> groupe) async {
//     try {
//       await _firestore.collection('groupes').doc(id).update({
//         ...groupe,
//         'timestamp': FieldValue.serverTimestamp(),
//       });
//     } catch (e) {
//       print('Erreur lors de la mise à jour du groupe: $e');
//       throw Exception('Échec de la mise à jour du groupe: $e');
//     }
//   }

//   Future<void> deleteGroupe(String id) async {
//     try {
//       await _firestore.collection('groupes').doc(id).delete();
//     } catch (e) {
//       print('Erreur lors de la suppression du groupe: $e');
//       throw Exception('Échec de la suppression du groupe: $e');
//     }
//   }

//   Future<void> addSubscription({
//     required String adherentId,
//     required DateTime startDate,
//     required DateTime endDate,
//     required String subscriptionType,
//     required String group,
//   }) async {
//     try {
//       final mois = DateFormat('MMMM', 'fr_FR').format(startDate); // Ex: "Septembre"
//       await FirebaseFirestore.instance
//           .collection('adherents')
//           .doc(adherentId)
//           .collection('subscriptions')
//           .add({
//         'startDate': Timestamp.fromDate(startDate),
//         'endDate': Timestamp.fromDate(endDate),
//         'subscriptionType': subscriptionType,
//         'mois': mois,
//         'group': group,
//         'createdAt': Timestamp.now(),
//       });
//     } catch (e) {
//       throw Exception('Échec de l\'ajout de la subscription : $e');
//     }
//   }
// }




/////////////avec multipe choix


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

final FirebaseFirestore _firestore = FirebaseFirestore.instance;
final FirebaseAuth _auth = FirebaseAuth.instance;

class DbService {
  static final Map<String, Map<String, int>> _creneauStatsCache = {};
  static final Map<String, List<Map<String, dynamic>>> _subscriptionCache = {};

  // List of months for subscription calculations
  static const List<String> _months = [
    'Janvier',
    'Février',
    'Mars',
    'Avril',
    'Mai',
    'Juin',
    'Juillet',
    'Août',
    'Septembre',
    'Octobre',
    'Novembre',
    'Décembre',
  ];

  // Articles Management
  Future<List<Map<String, dynamic>>> getAllArticles() async {
    final snapshot = await _firestore.collection('articles').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();
  }

  Future<void> addArticle(Map<String, dynamic> article) async {
    await _firestore.collection('articles').add(article);
  }

  Future<void> updateArticle(String id, Map<String, dynamic> article) async {
    await _firestore.collection('articles').doc(id).update(article);
  }

  Future<void> deleteArticle(String id) async {
    await _firestore.collection('articles').doc(id).delete();
  }

  // Settings Management (for WhatsApp number)
  Future<Map<String, dynamic>> getSettings() async {
    final doc = await _firestore.collection('settings').doc('general').get();
    return doc.data() ?? {};
  }

  Future<void> updateSettings(Map<String, dynamic> settings) async {
    await _firestore.collection('settings').doc('general').set(settings, SetOptions(merge: true));
  }

  /// Get the Firebase UID for an adherentId from the auth_mapping collection
  Future<String?> getUidForAdherentId(String adherentId) async {
    try {
      final doc = await _firestore.collection('auth_mapping').doc(adherentId).get();
      if (doc.exists) {
        return doc.data()?['uid'] as String?;
      }
      return null;
    } catch (e) {
      print('Error retrieving UID for adherentId $adherentId: $e');
      throw Exception('Failed to retrieve UID: $e');
    }
  }

  /// Get the email for an adherentId from the auth_mapping collection
  Future<String?> getEmailForAdherentId(String adherentId) async {
    try {
      final doc = await _firestore.collection('auth_mapping').doc(adherentId).get();
      if (doc.exists) {
        return doc.data()?['email'] as String?;
      }
      return null;
    } catch (e) {
      print('Error retrieving email for adherentId $adherentId: $e');
      throw Exception('Failed to retrieve email: $e');
    }
  }

  /// Récupérer les adhérents avec pagination
  Future<List<Map<String, dynamic>>> getAllAdherentsPaginated({
    int limit = 20,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _firestore
          .collection('adherents')
          .orderBy('timestamp')
          .limit(limit);

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot = await query.get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          ...data,
        };
      }).toList();
    } catch (e) {
      throw Exception('Échec de la récupération des adhérents paginés : $e');
    }
  }

  /// Récupérer toutes les séances globales
  Future<List<Map<String, dynamic>>> getAllSeances() async {
    try {
      final snapshot = await _firestore
          .collectionGroup('seances')
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        final adherentId = doc.reference.parent.parent?.parent.parent?.id;
        final subscriptionId = doc.reference.parent.parent?.id;
        return {
          'id': doc.id,
          'adherentId': adherentId,
          'subscriptionId': subscriptionId,
          ...data,
        };
      }).toList();
    } catch (e) {
      throw Exception('Échec de la récupération de toutes les séances : $e');
    }
  }

  /// Récupère toutes les séances d'un adhérent en parcourant ses subscriptions, avec pagination
  Future<List<Map<String, dynamic>>> getAllSeancesByAdherent(String adherentId) async {
    try {
      final subscriptionsSnapshot = await _firestore
          .collection('adherents')
          .doc(adherentId)
          .collection('subscriptions')
          .get();

      List<Map<String, dynamic>> allSeances = [];
      DocumentSnapshot? lastDocument;
      bool hasMore = true;

      for (var subscriptionDoc in subscriptionsSnapshot.docs) {
        final subscriptionId = subscriptionDoc.id;
        hasMore = true;
        lastDocument = null;

        while (hasMore) {
          final seances = await getSeancesBySubscription(
            adherentId,
            subscriptionId,
            startAfter: lastDocument,
          );

          if (seances.isEmpty) {
            hasMore = false;
            break;
          }

          allSeances.addAll(seances);
          lastDocument = await FirebaseFirestore.instance
              .collection('adherents')
              .doc(adherentId)
              .collection('subscriptions')
              .doc(subscriptionId)
              .collection('seances')
              .doc(seances.last['id'])
              .get();
        }
      }

      allSeances.sort((a, b) => (b['date'] as Timestamp).compareTo(a['date'] as Timestamp));

      return allSeances;
    } catch (e) {
      throw Exception('Échec de la récupération de toutes les séances : $e');
    }
  }

  /// Récupère les séances d'une subscription avec pagination
  Future<List<Map<String, dynamic>>> getSeancesBySubscription(
    String adherentId,
    String subscriptionId, {
    DocumentSnapshot? startAfter, DateTime? dateFilter,
  }) async {
    try {
      Query query = FirebaseFirestore.instance
          .collection('adherents')
          .doc(adherentId)
          .collection('subscriptions')
          .doc(subscriptionId)
          .collection('seances')
          .orderBy('date', descending: true)
          .limit(20);

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final querySnapshot = await query.get();
      return querySnapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch seances: $e');
    }
  }

  /// Met à jour les scores et la distance totale d'un adhérent
  // Future<void> updateAdherentScores(String adherentId) async {
  //   try {
  //     final phaseCoefficients = {
  //       'Initiation': 1,
  //       'Crawl': 2,
  //       'Dos': 3,
  //       'Brasse': 4,
  //       'Papillon': 5,
  //       'Entraînement d\'élite': 6,
  //     };

  //     print('Fetching sessions for adherent $adherentId...');
  //     final seances = await getAllSeancesByAdherent(adherentId);
  //     print('Found ${seances.length} sessions for adherent $adherentId');

  //     int totalScore = 0;
  //     int totalDistance = 0;

  //     for (var seance in seances) {
  //       print('Processing session ${seance['id']} for adherent $adherentId');
  //       print('Session data: $seance');

  //       if (seance['assiduite'] != 'Présent') {
  //         print('Skipping session ${seance['id']}: assiduite is ${seance['assiduite']}');
  //         continue;
  //       }

  //       if (!seance.containsKey('phase') || seance['phase'] == null) {
  //         print('Séance sans phase pour adhérent $adherentId, séance ID: ${seance['id']}');
  //         continue;
  //       }
  //       if (!seance.containsKey('competences') || seance['competences'] == null) {
  //         print('Séance sans compétences pour adhérent $adherentId, séance ID: ${seance['id']}');
  //         continue;
  //       }

  //       final competences = seance['competences'] as Map<String, dynamic>? ?? {};
  //       final phase = seance['phase'] as String;
  //       final coefficient = phaseCoefficients[phase] ?? 1;

  //       if (!phaseCoefficients.containsKey(phase)) {
  //         print('Phase inconnue "$phase" pour adhérent $adherentId, séance ID: ${seance['id']}, coefficient par défaut: 1');
  //       }

  //       int scoreSum = 0;
  //       competences.forEach((key, value) {
  //         if (value is String) {
  //           final parts = value.split('/');
  //           final current = int.tryParse(parts[0]) ?? 0;
  //           scoreSum += current;
  //           print('Competence $key: $value, adding $current to scoreSum (now $scoreSum)');
  //         } else {
  //           print('Valeur de compétence invalide pour $key dans séance ${seance['id']}');
  //         }
  //       });

  //       totalScore += scoreSum * coefficient;
  //       totalDistance += (seance['distanceNagee'] as int? ?? 0);
  //       print('After session ${seance['id']}: totalScore=$totalScore, totalDistance=$totalDistance');
  //     }

  //     await _firestore.collection('adherents').doc(adherentId).update({
  //       'totalScore': totalScore,
  //       'totalDistance': totalDistance,
  //     });

  //     print('Scores mis à jour pour adhérent $adherentId: totalScore=$totalScore, totalDistance=$totalDistance');
  //   } catch (e) {
  //     print('Erreur lors de la mise à jour des scores pour l\'adhérent $adherentId : $e');
  //     throw Exception('Échec de la mise à jour des scores : $e');
  //   }
  // }


  Future<void> updateAdherentScores(String adherentId) async {
  try {
    final phases = await getPhases();
    final phaseCoefficients = <String, int>{};
    final phaseMaxScores = <String, int>{};

    for (var phase in phases) {
      phaseCoefficients[phase['nom']] = phase['coefficient'] ?? 1;
      phaseMaxScores[phase['nom']] = phase['maxScore'] ?? 3;
      print('Phase: ${phase['nom']}, Coefficient: ${phase['coefficient']}, MaxScore: ${phase['maxScore']}');
    }

    print('Fetching sessions for adherent $adherentId...');
    final seances = await getAllSeancesByAdherent(adherentId);
    print('Found ${seances.length} sessions for adherent $adherentId');

    int totalScore = 0;
    int totalDistance = 0;

    for (var seance in seances) {
      print('Processing session ${seance['id']} for adherent $adherentId');
      print('Session data: $seance');

      if (seance['assiduite'] != 'Présent') {
        print('Skipping session ${seance['id']}: assiduite is ${seance['assiduite']}');
        continue;
      }

      if (!seance.containsKey('phase') || seance['phase'] == null) {
        print('Séance sans phase pour adhérent $adherentId, séance ID: ${seance['id']}');
        continue;
      }
      if (!seance.containsKey('competences') || seance['competences'] == null) {
        print('Séance sans compétences pour adhérent $adherentId, séance ID: ${seance['id']}');
        continue;
      }

      final phase = seance['phase'] as String;
      final coefficient = phaseCoefficients[phase] ?? 1;
      final maxScore = phaseMaxScores[phase] ?? 3;
      print('Phase: $phase, Coefficient: $coefficient, MaxScore: $maxScore');

      final competences = seance['competences'] as Map<String, dynamic>? ?? {};
      int scoreSum = 0;

      competences.forEach((key, value) {
        if (value is String) {
          final parts = value.split('/');
          final current = int.tryParse(parts[0]) ?? 0;
          final max = int.tryParse(parts[1]) ?? maxScore;
          print('Competence $key: $value, Current: $current, Max: $max');
          if (current <= max) {
            scoreSum += current;
            print('Adding $current to scoreSum (now $scoreSum)');
          } else {
            print('Score invalide pour $key dans séance ${seance['id']}: $current > $max');
          }
        } else {
          print('Valeur de compétence invalide pour $key dans séance ${seance['id']}');
        }
      });

      totalScore += scoreSum * coefficient;
      totalDistance += (seance['distanceNagee'] as int? ?? 0);
      print('After session ${seance['id']}: scoreSum=$scoreSum, coefficient=$coefficient, totalScore=$totalScore, totalDistance=$totalDistance');
    }

    print('Final totalScore for adherent $adherentId: $totalScore');
    await _firestore.collection('adherents').doc(adherentId).update({
      'totalScore': totalScore,
      'totalDistance': totalDistance,
    });

    print('Scores mis à jour pour adhérent $adherentId: totalScore=$totalScore, totalDistance=$totalDistance');
  } catch (e) {
    print('Erreur lors de la mise à jour des scores pour l\'adhérent $adherentId : $e');
    throw Exception('Échec de la mise à jour des scores : $e');
  }
}

  /// Met à jour les scores de tous les adhérents (pour les données historiques)
  Future<void> updateAllAdherentScores() async {
    try {
      DocumentSnapshot? lastDocument;
      bool hasMore = true;

      while (hasMore) {
        final adherents = await getAllAdherentsPaginated(
          limit: 100,
          startAfter: lastDocument,
        );

        if (adherents.isEmpty) {
          hasMore = false;
          break;
        }

        lastDocument = await FirebaseFirestore.instance
            .collection('adherents')
            .doc(adherents.last['id'])
            .get();

        for (var adherent in adherents) {
          final adherentId = adherent['id'];
          print('Updating scores for adherent $adherentId');
          await updateAdherentScores(adherentId);
        }
      }
      print('All adherent scores updated successfully');
    } catch (e) {
      print('Error updating adherent scores: $e');
      throw Exception('Échec de la mise à jour des scores pour tous les adhérents : $e');
    }
  }

  /// Insère une nouvelle séance pour une subscription donnée
  Future<void> insertSeance(
      String adherentId, String subscriptionId, Map<String, dynamic> seanceData) async {
    try {
      if (adherentId.isEmpty || subscriptionId.isEmpty) {
        throw Exception('AdherentId ou SubscriptionId ne peut pas être vide.');
      }
      if (seanceData.isEmpty ||
          !seanceData.containsKey('date') ||
          !seanceData.containsKey('assiduite') ||
          !seanceData.containsKey('phase') ||
          !seanceData.containsKey('competences')) {
        throw Exception('Les données de la séance sont incomplètes.');
      }

      final adherentDoc = await _firestore.collection('adherents').doc(adherentId).get();
      if (!adherentDoc.exists) {
        throw Exception('Adhérent non trouvé.');
      }
      final subscriptionDoc = await _firestore
          .collection('adherents')
          .doc(adherentId)
          .collection('subscriptions')
          .doc(subscriptionId)
          .get();
      if (!subscriptionDoc.exists) {
        throw Exception('Subscription non trouvée.');
      }

      final seanceRef = _firestore
          .collection('adherents')
          .doc(adherentId)
          .collection('subscriptions')
          .doc(subscriptionId)
          .collection('seances')
          .doc();
      await seanceRef.set({
        ...seanceData,
        'timestamp': FieldValue.serverTimestamp(),
      });

      await updateAdherentScores(adherentId);
    } catch (e) {
      throw Exception('Échec de l\'insertion de la séance : $e');
    }
  }

  /// Met à jour une séance existante
  Future<void> updateSeance(String adherentId, String subscriptionId, String seanceId,
      Map<String, dynamic> updatedData) async {
    try {
      if (adherentId.isEmpty || subscriptionId.isEmpty || seanceId.isEmpty) {
        throw Exception('AdherentId, SubscriptionId ou SeanceId ne peut pas être vide.');
      }
      if (updatedData.isEmpty ||
          !updatedData.containsKey('date') ||
          !updatedData.containsKey('assiduite') ||
          !updatedData.containsKey('phase') ||
          !updatedData.containsKey('competences')) {
        throw Exception('Les données mises à jour sont incomplètes.');
      }

      final seanceDoc = await _firestore
          .collection('adherents')
          .doc(adherentId)
          .collection('subscriptions')
          .doc(subscriptionId)
          .collection('seances')
          .doc(seanceId)
          .get();
      if (!seanceDoc.exists) {
        throw Exception('Séance non trouvée.');
      }

      await _firestore
          .collection('adherents')
          .doc(adherentId)
          .collection('subscriptions')
          .doc(subscriptionId)
          .collection('seances')
          .doc(seanceId)
          .update({
        ...updatedData,
        'timestamp': FieldValue.serverTimestamp(),
      });

      await updateAdherentScores(adherentId);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour de la séance : $e');
    }
  }

  /// Supprime une séance existante
  Future<void> deleteSeance(
      String adherentId, String subscriptionId, String seanceId) async {
    try {
      if (adherentId.isEmpty || subscriptionId.isEmpty || seanceId.isEmpty) {
        throw Exception('AdherentId, SubscriptionId ou SeanceId ne peut pas être vide.');
      }

      final seanceDoc = await _firestore
          .collection('adherents')
          .doc(adherentId)
          .collection('subscriptions')
          .doc(subscriptionId)
          .collection('seances')
          .doc(seanceId)
          .get();
      if (!seanceDoc.exists) {
        throw Exception('Séance non trouvée.');
      }

      await _firestore
          .collection('adherents')
          .doc(adherentId)
          .collection('subscriptions')
          .doc(subscriptionId)
          .collection('seances')
          .doc(seanceId)
          .delete();

      await updateAdherentScores(adherentId);
    } catch (e) {
      throw Exception('Échec de la suppression de la séance : $e');
    }
  }

  /// Récupérer tous les adhérents avec limite
  Future<List<Map<String, dynamic>>> getAllAdherents({int limit = 100, required int page, required int pageSize}) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('adherents')
        .limit(limit)
        .get();
    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  }

  /// Récupérer toutes les subscriptions avec collectionGroup (optimisé)
  Future<List<Map<String, dynamic>>> getAllSubscriptions({int limit = 1000}) async {
    String cacheKey = 'allSubscriptions_limit_$limit';
    if (_subscriptionCache.containsKey(cacheKey)) {
      return _subscriptionCache[cacheKey]!;
    }

    final snapshot = await FirebaseFirestore.instance
        .collectionGroup('subscriptions')
        .limit(limit)
        .get();

    final allSubscriptions = snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final adherentId = doc.reference.parent.parent?.id;
      return {
        'id': doc.id,
        'adherentId': adherentId,
        ...data,
      };
    }).toList();

    _subscriptionCache[cacheKey] = allSubscriptions;
    return allSubscriptions;
  }

  /// Récupérer les subscriptions filtrées par mois (optimisé)
  Future<List<Map<String, dynamic>>> getSubscriptionsByMonth(String mois) async {
    if (_subscriptionCache.containsKey(mois)) {
      return _subscriptionCache[mois]!;
    }

    final snapshot = await FirebaseFirestore.instance
        .collectionGroup('subscriptions')
        .where('mois', isEqualTo: mois)
        .get();

    final allSubscriptions = snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final adherentId = doc.reference.parent.parent?.id;
      return {
        'id': doc.id,
        'adherentId': adherentId,
        ...data,
      };
    }).toList();

    _subscriptionCache[mois] = allSubscriptions;
    return allSubscriptions;
  }

  /// Récupérer le nombre total d'adhérents
  Future<int> getAdherentsCount() async {
    try {
      final doc = await _firestore.collection('stats').doc('adherents_count').get();
      if (doc.exists) {
        return doc.data()!['total'] as int? ?? 0;
      }
      return 0;
    } catch (e) {
      print('Erreur lors de la récupération du compteur d\'adhérents : $e');
      throw Exception('Échec de la récupération du compteur : $e');
    }
  }

  /// Initialiser le compteur d'adhérents
  Future<void> initializeAdherentsCount() async {
    try {
      final adherentsSnapshot = await _firestore.collection('adherents').get();
      final totalAdherents = adherentsSnapshot.docs.length;

      await _firestore.collection('stats').doc('adherents_count').set({
        'total': totalAdherents,
      });
      print('Compteur d\'adhérents initialisé à $totalAdherents');
    } catch (e) {
      print('Erreur lors de l\'initialisation du compteur : $e');
      throw Exception('Échec de l\'initialisation du compteur : $e');
    }
  }

  /// Supprimer un adhérent
  // Future<void> deleteAdherent(String adherentId, {bool deleteSubscriptions = true}) async {
  //   print('Début de deleteAdherent pour adherentId: $adherentId');
  //   try {
  //     final batch = _firestore.batch();
  //     print('Ajout de la suppression de l\'adhérent avec ID: $adherentId');
  //     batch.delete(_firestore.collection('adherents').doc(adherentId));

  //     if (deleteSubscriptions) {
  //       print('Suppression des subscriptions demandée pour adherentId: $adherentId');
  //       final subscriptionsSnapshot = await _firestore
  //           .collection('adherents')
  //           .doc(adherentId)
  //           .collection('subscriptions')
  //           .get();
  //       print('Nombre de subscriptions trouvés: ${subscriptionsSnapshot.docs.length}');
  //       if (subscriptionsSnapshot.docs.isNotEmpty) {
  //         for (var doc in subscriptionsSnapshot.docs) {
  //           print('Tentative de suppression de la subscription avec ID: ${doc.id}');
  //           try {
  //             batch.delete(doc.reference);
  //             print('Subscription avec ID ${doc.id} marqué pour suppression');
  //           } catch (e) {
  //             print('Erreur lors de la suppression de la subscription ${doc.id}: $e');
  //           }
  //         }
  //       } else {
  //         print('Aucune subscription trouvée pour adherentId: $adherentId');
  //       }
  //     }

  //     final counterRef = _firestore.collection('stats').doc('adherents_count');
  //     batch.set(
  //       counterRef,
  //       {'total': FieldValue.increment(-1)},
  //       SetOptions(merge: true),
  //     );

  //     print('Exécution du batch pour adherentId: $adherentId');
  //     await batch.commit();
  //     print('Batch exécuté avec succès pour adherentId: $adherentId');
  //     print('Suppression réussie pour adherentId: $adherentId');
  //     _subscriptionCache.clear();
  //   } catch (e) {
  //     print('Erreur dans deleteAdherent pour adherentId: $adherentId - $e');
  //     throw Exception('Erreur lors de la suppression de l\'adhérent : $e');
  //   }
  // }


Future<void> deleteAdherent(String adherentId, {bool deleteSubscriptions = true}) async {
  print('Début de deleteAdherent pour adherentId: $adherentId, deleteSubscriptions: $deleteSubscriptions');
  try {
    // Liste pour stocker les batches
    List<WriteBatch> batches = [];
    WriteBatch currentBatch = _firestore.batch();
    int operationCount = 0;
    const int maxBatchSize = 400; // Limite conservatrice pour éviter les erreurs

    // Supprimer le document de l'adhérent
    final adherentRef = _firestore.collection('adherents').doc(adherentId);
    currentBatch.delete(adherentRef);
    operationCount++;
    print('Ajout de la suppression de l\'adhérent avec ID: $adherentId');

    if (deleteSubscriptions) {
      print('Récupération des subscriptions pour adherentId: $adherentId');
      final subscriptionsSnapshot = await _firestore
          .collection('adherents')
          .doc(adherentId)
          .collection('subscriptions')
          .get();
      print('Nombre de subscriptions trouvées: ${subscriptionsSnapshot.docs.length}');

      for (var subscriptionDoc in subscriptionsSnapshot.docs) {
        final subscriptionId = subscriptionDoc.id;
        print('Traitement de la subscription avec ID: $subscriptionId');

        // Récupérer les séances de cette subscription
        final seancesSnapshot = await _firestore
            .collection('adherents')
            .doc(adherentId)
            .collection('subscriptions')
            .doc(subscriptionId)
            .collection('seances')
            .get();
        print('Nombre de séances trouvées pour subscription $subscriptionId: ${seancesSnapshot.docs.length}');

        // Ajouter la suppression des séances au batch
        for (var seanceDoc in seancesSnapshot.docs) {
          if (operationCount >= maxBatchSize) {
            batches.add(currentBatch);
            currentBatch = _firestore.batch();
            operationCount = 0;
            print('Création d\'un nouveau batch, opérations: $operationCount');
          }
          print('Marquage de la séance ${seanceDoc.id} pour suppression');
          currentBatch.delete(seanceDoc.reference);
          operationCount++;
        }

        // Ajouter la suppression de la subscription au batch
        if (operationCount >= maxBatchSize) {
          batches.add(currentBatch);
          currentBatch = _firestore.batch();
          operationCount = 0;
          print('Création d\'un nouveau batch pour subscription $subscriptionId');
        }
        currentBatch.delete(subscriptionDoc.reference);
        operationCount++;
        print('Subscription avec ID $subscriptionId marquée pour suppression');

        // Mettre à jour les statistiques des créneaux si nécessaire
        final mois = subscriptionDoc.data()['mois'] as String?;
        final creneaux = (subscriptionDoc.data()['creneaux'] as List<dynamic>?)?.cast<String>() ?? [];
        if (mois != null && creneaux.isNotEmpty) {
          print('Mise à jour des statistiques des créneaux pour mois: $mois, créneaux: $creneaux');
          await decrementCreneauStats(mois, creneaux);
        }
      }
    }

    // Mettre à jour le compteur d'adhérents
    if (operationCount >= maxBatchSize) {
      batches.add(currentBatch);
      currentBatch = _firestore.batch();
      operationCount = 0;
      print('Création d\'un nouveau batch pour le compteur');
    }
    final counterRef = _firestore.collection('stats').doc('adherents_count');
    currentBatch.set(
      counterRef,
      {'total': FieldValue.increment(-1)},
      SetOptions(merge: true),
    );
    operationCount++;
    print('Mise à jour du compteur d\'adhérents');

    // Ajouter le dernier batch
    batches.add(currentBatch);

    // Exécuter tous les batches
    print('Exécution de ${batches.length} batch(s) pour adherentId: $adherentId');
    for (var batch in batches) {
      await batch.commit();
      print('Batch exécuté avec succès');
    }

    // Nettoyer le cache
    _subscriptionCache.clear();
    print('Cache des subscriptions vidé');
    print('Suppression réussie pour adherentId: $adherentId');
  } catch (e) {
    print('Erreur dans deleteAdherent pour adherentId: $adherentId - $e');
    throw Exception('Erreur lors de la suppression de l\'adhérent : $e');
  }
}

//   Future<void> deleteAdherent(String adherentId, {bool deleteSubscriptions = true}) async {
//   print('Début de deleteAdherent pour adherentId: $adherentId');
//   try {
//     final batch = _firestore.batch();
//     print('Ajout de la suppression de l\'adhérent avec ID: $adherentId');
//     batch.delete(_firestore.collection('adherents').doc(adherentId));

//     if (deleteSubscriptions) {
//       print('Suppression des subscriptions demandée pour adherentId: $adherentId');
//       final subscriptionsSnapshot = await _firestore
//           .collection('adherents')
//           .doc(adherentId)
//           .collection('subscriptions')
//           .get();
//       print('Nombre de subscriptions trouvés: ${subscriptionsSnapshot.docs.length}');
      
//       for (var subscriptionDoc in subscriptionsSnapshot.docs) {
//         final subscriptionId = subscriptionDoc.id;
//         print('Tentative de suppression de la subscription avec ID: $subscriptionId');
        
//         // Récupérer toutes les séances de cette subscription
//         final seancesSnapshot = await _firestore
//             .collection('adherents')
//             .doc(adherentId)
//             .collection('subscriptions')
//             .doc(subscriptionId)
//             .collection('seances')
//             .get();
//         print('Nombre de séances trouvées pour subscription $subscriptionId: ${seancesSnapshot.docs.length}');
        
//         // Supprimer chaque séance
//         for (var seanceDoc in seancesSnapshot.docs) {
//           print('Marquage de la séance ${seanceDoc.id} pour suppression');
//           batch.delete(seanceDoc.reference);
//         }

//         // Supprimer l'abonnement
//         batch.delete(subscriptionDoc.reference);
//         print('Subscription avec ID $subscriptionId marqué pour suppression');
//       }
//     }

//     final counterRef = _firestore.collection('stats').doc('adherents_count');
//     batch.set(
//       counterRef,
//       {'total': FieldValue.increment(-1)},
//       SetOptions(merge: true),
//     );

//     print('Exécution du batch pour adherentId: $adherentId');
//     await batch.commit();
//     print('Batch exécuté avec succès pour adherentId: $adherentId');
//     print('Suppression réussie pour adherentId: $adherentId');
//     _subscriptionCache.clear();
//   } catch (e) {
//     print('Erreur dans deleteAdherent pour adherentId: $adherentId - $e');
//     throw Exception('Erreur lors de la suppression de l\'adhérent : $e');
//   }
// }

  /// Insérer un adhérent avec timestamp
  Future<String> insertAdherent(Map<String, dynamic> adherent) async {
    try {
      final batch = _firestore.batch();

      final docRef = _firestore.collection('adherents').doc();
      batch.set(docRef, {
        ...adherent,
        'timestamp': FieldValue.serverTimestamp(),
      });

      final counterRef = _firestore.collection('stats').doc('adherents_count');
      batch.set(
        counterRef,
        {'total': FieldValue.increment(1)},
        SetOptions(merge: true),
      );

      await batch.commit();
      print('Adhérent inséré avec ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('Erreur dans insertAdherent: $e');
      throw Exception('Échec de l\'insertion de l\'adhérent : $e');
    }
  }

  /// Insérer une subscription avec vérification et batch
  Future<void> insertSubscription(String adherentId, Map<String, dynamic> subscription) async {
    try {
      final type = subscription['type'] as String? ?? 'starter';
      final moisDebut = subscription['mois'] as String;
      final groupeId = subscription['groupeId'] as String?;
      if (groupeId == null) {
        throw Exception('groupeId est requis.');
      }

      int nombreMois = 1;
      switch (type.toLowerCase()) {
        case 'silver':
          nombreMois = 3;
          break;
        case 'gold':
          nombreMois = 6;
          break;
        case 'diamond':
          nombreMois = 9;
          break;
      }

      List<Map<String, dynamic>> subscriptionsToInsert = [];
      for (int i = 0; i < nombreMois; i++) {
        final mois = _getMoisSuivant(moisDebut, i);
        final startDate = _calculateStartDate(mois);
        final endDate = _calculateEndDate(mois);

        subscriptionsToInsert.add({
          'type': type,
          'mois': mois,
          'groupeId': groupeId,
          'startDate': startDate.toIso8601String(),
          'endDate': endDate.toIso8601String(),
          'timestamp': FieldValue.serverTimestamp(),
        });
      }

      await insertMultipleSubscriptions(adherentId, subscriptionsToInsert);
    } catch (e) {
      throw Exception('Échec de l\'insertion de la subscription : $e');
    }
  }

  // Helper pour calculer la date de début (1er jour du mois)
  DateTime _calculateStartDate(String mois) {
    final moisIndex = _months.indexOf(mois) + 1;
    final currentYear = DateTime.now().year;
    return DateTime(currentYear, moisIndex, 1);
  }

  // Helper pour calculer la date de fin (dernier jour du mois)
  DateTime _calculateEndDate(String mois) {
    final moisIndex = _months.indexOf(mois) + 1;
    final currentYear = DateTime.now().year;
    return DateTime(currentYear, moisIndex + 1, 0); // 0 donne le dernier jour du mois précédent
  }

  // Fonction helper pour calculer le mois suivant
  String _getMoisSuivant(String moisDebut, int offset) {
    final moisList = _months;
    final indexDebut = moisList.indexOf(moisDebut);
    final newIndex = (indexDebut + offset) % 12;
    return moisList[newIndex];
  }

  /// Insérer plusieurs subscriptions
  Future<void> insertMultipleSubscriptions(String adherentId, List<Map<String, dynamic>> subscriptions) async {
    try {
      final batch = _firestore.batch();
      final moisSet = <String>{};

      for (var subscription in subscriptions) {
        final mois = subscription['mois'] as String;
        final groupeId = subscription['groupeId'] as String;

        // Vérifier les doublons basés sur mois et groupeId
        final existingSnapshot = await _firestore
            .collection('adherents')
            .doc(adherentId)
            .collection('subscriptions')
            .where('mois', isEqualTo: mois)
            .where('groupeId', isEqualTo: groupeId)
            .limit(1)
            .get();

        if (existingSnapshot.docs.isNotEmpty) {
          throw Exception('Une subscription existe déjà pour $mois et ce groupe.');
        }

        final subscriptionRef = _firestore
            .collection('adherents')
            .doc(adherentId)
            .collection('subscriptions')
            .doc();
        batch.set(subscriptionRef, {
          ...subscription,
          'adherentId': adherentId,
        });
        moisSet.add(mois);
      }

      await batch.commit();
      for (var mois in moisSet) {
        _subscriptionCache.remove(mois); // Mettre à jour le cache
      }
    } catch (e) {
      throw Exception('Échec de l\'insertion des subscriptions multiples : $e');
    }
  }

  /// Mettre à jour une subscription
  // Future<void> updateSubscription(String adherentId, String subscriptionId, Map<String, dynamic> data) async {
  //   try {
  //     await _firestore
  //         .collection('adherents')
  //         .doc(adherentId)
  //         .collection('subscriptions')
  //         .doc(subscriptionId)
  //         .update(data);
  //     final mois = data['mois'] as String?;
  //     if (mois != null) _subscriptionCache.remove(mois);
  //   } catch (e) {
  //     throw Exception('Erreur lors de la mise à jour de la subscription : $e');
  //   }
  // }

  /// Récupérer un adhérent par ID
  Future<Map<String, dynamic>?> getAdherentById(String adherentId) async {
    try {
      final doc = await _firestore.collection('adherents').doc(adherentId).get();
      return doc.exists ? {'id': doc.id, ...doc.data()!} : null;
    } catch (e) {
      throw Exception('É однимément de la récupération de l\'adhérent : $e');
    }
  }

  /// Mettre à jour un adhérent
  Future<void> updateAdherent(String adherentId, Map<String, dynamic> updatedData) async {
    try {
      await _firestore.collection('adherents').doc(adherentId).update(updatedData);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour de l\'adhérent : $e');
    }
  }

  /// Récupérer les subscriptions par adhérent
  Future<List<Map<String, dynamic>>> getSubscriptionsByAdherentId(String adherentId) async {
    try {
      final snapshot = await _firestore
          .collection('adherents')
          .doc(adherentId)
          .collection('subscriptions')
          .get();
      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des subscriptions: $e');
    }
  }

  /// Supprimer une subscription
  Future<void> deleteSubscription(String adherentId, String subscriptionId) async {
    try {
      final doc = await _firestore
          .collection('adherents')
          .doc(adherentId)
          .collection('subscriptions')
          .doc(subscriptionId)
          .get();
      if (doc.exists) {
        final mois = doc.data()?['mois'] as String?;
        await doc.reference.delete();
        if (mois != null) {
          await decrementCreneauStats(mois, (doc.data()?['creneaux'] as List<dynamic>?)?.cast<String>() ?? []);
          _subscriptionCache.remove(mois);
        }
      }
    } catch (e) {
      throw Exception('Échec de la suppression de la subscription : $e');
    }
  }

  /// Décrémenter les statistiques des créneaux
  Future<void> decrementCreneauStats(String mois, List<String> creneaux) async {
    try {
      final docRef = _firestore.collection('creneau_stats').doc(mois);
      final doc = await docRef.get();

      Map<String, int> creneauStats = doc.exists
          ? (doc.data() as Map<String, dynamic>).map((k, v) => MapEntry(k, v as int))
          : {};

      for (String creneau in creneaux) {
        creneauStats[creneau] = (creneauStats[creneau] ?? 0) > 0 ? creneauStats[creneau]! - 1 : 0;
      }

      await docRef.set(creneauStats);
      _creneauStatsCache[mois] = creneauStats;
      print('Statistiques des créneaux décrementées pour $mois');
    } catch (e) {
      print('Erreur dans decrementCreneauStats : $e');
    }
  }

  /// Vider le cache
  void clearCache() {
    _creneauStatsCache.clear();
    _subscriptionCache.clear();
    print('Cache vidé');
  }

  /// Comparer deux listes
  bool listEquals(List<String> list1, List<String> list2) {
    if (list1.length != list2.length) return false;
    for (int i = 0; i < list1.length; i++) {
      if (list1[i] != list2[i]) return false;
    }
    return true;
  }

  /// Incrémenter les statistiques des créneaux
  Future<void> updateCreneauStats(String mois, List<String> creneaux) async {
    try {
      final docRef = _firestore.collection('creneau_stats').doc(mois);
      final doc = await docRef.get();

      Map<String, int> creneauStats = doc.exists
          ? (doc.data() as Map<String, dynamic>).map((k, v) => MapEntry(k, v as int))
          : {};

      for (String creneau in creneaux) {
        creneauStats[creneau] = (creneauStats[creneau] ?? 0) + 1;
      }

      await docRef.set(creneauStats);
      _creneauStatsCache[mois] = creneauStats;
      print('Statistiques des créneaux mises à jour pour $mois');
    } catch (e) {
      print('Erreur dans updateCreneauStats : $e');
    }
  }

  /// Rechercher des adhérents
  Future<List<Map<String, dynamic>>> searchAdherents(String searchTerm) async {
    try {
      final searchLower = searchTerm.toLowerCase();
      QuerySnapshot querySnapshot = await _firestore.collection('adherents').get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).where((adherent) {
        final nom = adherent['nom']?.toString().toLowerCase() ?? '';
        final prenom = adherent['prenom']?.toString().toLowerCase() ?? '';
        final matricule = adherent['matricule']?.toString().toLowerCase() ?? '';
        final telephone = adherent['telephone']?.toString().toLowerCase() ?? '';
        final email = adherent['email']?.toString().toLowerCase() ?? '';
        final nomComplet = '$nom $prenom';
        final nomCompletInverse = '$prenom $nom';

        return nom.contains(searchLower) ||
            prenom.contains(searchLower) ||
            matricule.contains(searchLower) ||
            telephone.contains(searchLower) ||
            email.contains(searchLower) ||
            nomComplet.contains(searchLower) ||
            nomCompletInverse.contains(searchLower);
      }).toList();
    } catch (e) {
      print('Erreur lors de la récupération des données : $e');
      throw Exception('Échec de la recherche des adhérents: $e');
    }
  }

  /// Récupérer les adhérents par mois et créneau (optimisé avec collectionGroup)
  Future<List<Map<String, dynamic>>> getAdherentsByMoisAndCreneau(String mois, String creneau) async {
    try {
      final subscriptionsSnapshot = await _firestore
          .collectionGroup('subscriptions')
          .where('mois', isEqualTo: mois)
          .where('creneaux', arrayContains: creneau)
          .get();

      List<Map<String, dynamic>> adherents = [];
      Set<String> processedAdherentIds = {};

      for (var subscriptionDoc in subscriptionsSnapshot.docs) {
        final subscriptionData = subscriptionDoc.data();
        final adherentId = subscriptionDoc.reference.parent.parent?.id;

        if (adherentId == null || processedAdherentIds.contains(adherentId)) continue;

        final adherentDoc = await _firestore.collection('adherents').doc(adherentId).get();
        if (adherentDoc.exists) {
          adherents.add({
            ...adherentDoc.data() as Map<String, dynamic>,
            'idAdherent': adherentId,
            'subscriptions': subscriptionData,
          });
          processedAdherentIds.add(adherentId);
        }
      }

      return adherents;
    } catch (e) {
      throw Exception('Erreur lors de la récupération des adhérents : $e');
    }
  }

  /// Create a Firebase Authentication account and adherent document with adherentId = uid
  Future<String> createAdherentAccount({
    required String email,
    required String password,
    required String nom,
    required String prenom,
    required String matricule,
    String? telephone,
    int totalScore = 0,
    int totalDistance = 0,
    bool createDefaultSubscription = false,
  }) async {
    try {
      print('Creating adherent with email: $email');
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final String uid = userCredential.user!.uid;
      print('User created with UID: $uid');

      await _firestore.collection('adherents').doc(uid).set({
        'nom': nom,
        'prenom': prenom,
        'matricule': matricule,
        'telephone': telephone,
        'totalScore': totalScore,
        'totalDistance': totalDistance,
        'uid': uid,
        'email': email,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print('Adherent document created with ID: $uid');

      await _firestore.collection('auth_mapping').doc(uid).set({
        'adherentId': uid,
        'uid': uid,
        'email': email,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print('auth_mapping entry created for adherentId: $uid');

      print('Adherent account created with adherentId: $uid');
      return uid;
    } catch (e) {
      print('Error creating adherent: $e');
      throw Exception('Échec de la création de l\'adhérent : $e');
    }
  }

  /// Récupère l'évolution des scores totaux et la dernière séance pour toutes les subscriptions jusqu'à une date
  Future<Map<DateTime, Map<String, dynamic>>> getScoreEvolutionByAdherent(
    String adherentId, {
    DateTime? untilDate,
  }) async {
    try {
      const phaseCoefficients = {
        'Initiation': 1,
        'Crawl': 2,
        'Dos': 3,
        'Brasse': 4,
        'Papillon': 5,
        'Entraînement d\'élite': 6,
      };

      final subscriptions = await getSubscriptionsByAdherentId(adherentId);
      final scoreEvolution = <DateTime, Map<String, dynamic>>{};

      for (var subscription in subscriptions) {
        final subscriptionId = subscription['id'] as String;
        final seances = await getSeancesBySubscription(adherentId, subscriptionId);

        seances.sort((a, b) => (a['date'] as Timestamp).compareTo(b['date']));

        int cumulativeScore = 0;
        Timestamp? lastSeanceDate;

        for (var seance in seances) {
          final seanceDate = (seance['date'] as Timestamp).toDate();
          if (untilDate != null && seanceDate.isAfter(untilDate)) continue;

          if (seance['assiduite'] == 'Présent') {
            final competences = seance['competences'] as Map<String, dynamic>? ?? {};
            final phase = seance['phase'] as String;
            final coefficient = phaseCoefficients[phase] ?? 1;
            int scoreSum = 0;

            competences.forEach((key, value) {
              if (value is String) {
                final parts = value.split('/');
                final current = int.tryParse(parts[0]) ?? 0;
                scoreSum += current;
              }
            });

            cumulativeScore += scoreSum * coefficient;
          }

          lastSeanceDate = seance['date'] as Timestamp;

          final dateKey = DateTime(seanceDate.year, seanceDate.month, seanceDate.day);
          scoreEvolution[dateKey] = {
            'totalScore': cumulativeScore,
            'lastSeanceDate': lastSeanceDate,
            'subscriptionId': subscriptionId,
            'mois': subscription['mois'],
          };
        }

        await updateSubscriptionSummary(adherentId, subscriptionId, cumulativeScore, lastSeanceDate);
      }

      return scoreEvolution;
    } catch (e) {
      print('Erreur lors de la récupération de l\'évolution des scores : $e');
      throw Exception('Échec de la récupération de l\'évolution : $e');
    }
  }

  /// Met à jour le score total et la date de la dernière séance dans Firestore
  Future<void> updateSubscriptionSummary(
    String adherentId,
    String subscriptionId,
    int totalScore,
    Timestamp? lastSeanceDate,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('adherents')
          .doc(adherentId)
          .collection('subscriptions')
          .doc(subscriptionId)
          .update({
        'totalScore': totalScore,
        'lastSeanceDate': lastSeanceDate,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Erreur lors de la mise à jour du résumé de la subscription : $e');
      throw Exception('Échec de la mise à jour du résumé : $e');
    }
  }

  // Piscines Management
  Future<List<Map<String, dynamic>>> getAllPiscines() async {
    try {
      final snapshot = await _firestore.collection('piscines').orderBy('timestamp', descending: true).get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Erreur lors de la récupération des piscines: $e');
      throw Exception('Échec de la récupération des piscines: $e');
    }
  }

  Future<void> addPiscine(Map<String, dynamic> piscine) async {
    try {
      await _firestore.collection('piscines').add({
        ...piscine,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Erreur lors de l\'ajout de la piscine: $e');
      throw Exception('Échec de l\'ajout de la piscine: $e');
    }
  }

  Future<void> updatePiscine(String id, Map<String, dynamic> piscine) async {
    try {
      await _firestore.collection('piscines').doc(id).update({
        ...piscine,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Erreur lors de la mise à jour de la piscine: $e');
      throw Exception('Échec de la mise à jour de la piscine: $e');
    }
  }

  // Future<void> deletePiscine(String id) async {
  //   try {
  //     await _firestore.collection('piscines').doc(id).delete();
  //   } catch (e) {
  //     print('Erreur lors de la suppression de la piscine: $e');
  //     throw Exception('Échec de la suppression de la piscine: $e');
  //   }
  // }
  


Future<void> deletePiscine(String id) async {
  try {
    final batch = _firestore.batch();

    // Fetch all coaches
    final coachesSnapshot = await _firestore.collection('coaches').get();

    // Update coaches to remove the deleted piscineId from piscinesIds
    for (var doc in coachesSnapshot.docs) {
      List<String> piscinesIds = List<String>.from(doc.data()['piscinesIds'] ?? []);
      if (piscinesIds.contains(id)) {
        piscinesIds.remove(id);
        batch.update(doc.reference, {
          'piscinesIds': piscinesIds,
          'timestamp': FieldValue.serverTimestamp(),
        });
      }
    }

    // Delete the piscine
    final piscineRef = _firestore.collection('piscines').doc(id);
    batch.delete(piscineRef);

    // Commit the batch
    await batch.commit();
    print('Piscine $id supprimée et coaches mis à jour avec succès');
  } catch (e) {
    print('Erreur lors de la suppression de la piscine: $e');
    throw Exception('Échec de la suppression de la piscine: $e');
  }
}


  // Coaches Management
  Future<List<Map<String, dynamic>>> getAllCoaches() async {
    try {
      final snapshot = await _firestore.collection('coaches').orderBy('timestamp', descending: true).get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Erreur lors de la récupération des coaches: $e');
      throw Exception('Échec de la récupération des coaches: $e');
    }
  }

  Future<void> addCoach(Map<String, dynamic> coach) async {
    try {
      await _firestore.collection('coaches').add({
        ...coach,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Erreur lors de l\'ajout du coach: $e');
      throw Exception('Échec de l\'ajout du coach: $e');
    }
  }

  Future<void> updateCoach(String id, Map<String, dynamic> coach) async {
    try {
      await _firestore.collection('coaches').doc(id).update({
        ...coach,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Erreur lors de la mise à jour du coach: $e');
      throw Exception('Échec de la mise à jour du coach: $e');
    }
  }

  Future<void> deleteCoach(String id) async {
    try {
      await _firestore.collection('coaches').doc(id).delete();
    } catch (e) {
      print('Erreur lors de la suppression du coach: $e');
      throw Exception('Échec de la suppression du coach: $e');
    }
  }

  // Groupes Management
  Future<List<Map<String, dynamic>>> getAllGroupes() async {
    try {
      final snapshot = await _firestore.collection('groupes').orderBy('timestamp', descending: true).get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Erreur lors de la récupération des groupes: $e');
      throw Exception('Échec de la récupération des groupes: $e');
    }
  }

  Future<void> addGroupe(Map<String, dynamic> groupe) async {
    try {
      await _firestore.collection('groupes').add({
        ...groupe,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Erreur lors de l\'ajout du groupe: $e');
      throw Exception('Échec de l\'ajout du groupe: $e');
    }
  }

  Future<void> updateGroupe(String id, Map<String, dynamic> groupe) async {
    try {
      await _firestore.collection('groupes').doc(id).update({
        ...groupe,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Erreur lors de la mise à jour du groupe: $e');
      throw Exception('Échec de la mise à jour du groupe: $e');
    }
  }

  // Future<void> deleteGroupe(String id) async {
  //   try {
  //     await _firestore.collection('groupes').doc(id).delete();
  //   } catch (e) {
  //     print('Erreur lors de la suppression du groupe: $e');
  //     throw Exception('Échec de la suppression du groupe: $e');
  //   }
  // }



  Future<void> deleteGroupe(String id) async {
  try {
    final batch = _firestore.batch();

    // Fetch all adherents
    final adherentsSnapshot = await _firestore.collection('adherents').get();

    // Update subscriptions for each adherent
    for (var adherentDoc in adherentsSnapshot.docs) {
      final subscriptionsSnapshot = await _firestore
          .collection('adherents')
          .doc(adherentDoc.id)
          .collection('subscriptions')
          .get();

      for (var subscriptionDoc in subscriptionsSnapshot.docs) {
        List<String> groupIds = List<String>.from(subscriptionDoc.data()['groupIds'] ?? []);
        if (groupIds.contains(id)) {
          groupIds.remove(id);
          batch.update(subscriptionDoc.reference, {
            'groupIds': groupIds,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }
    }

    // Delete the groupe
    final groupeRef = _firestore.collection('groupes').doc(id);
    batch.delete(groupeRef);

    // Commit the batch
    await batch.commit();
    print('Groupe $id supprimé et subscriptions mises à jour avec succès');
  } catch (e) {
    print('Erreur lors de la suppression du groupe: $e');
    throw Exception('Échec de la suppression du groupe: $e');
  }
}

Future<void> addSubscription({
    required String adherentId,
    required DateTime startDate,
    required DateTime endDate,
    required String subscriptionType,
    required List<String> groupIds, // Liste des IDs de groupes
  }) async {
    try {
      final batch = _firestore.batch();
      final mois = DateFormat('MMMM', 'fr_FR').format(startDate); // Ex: "Septembre"

      // Créer un seul document avec tous les groupIds
      final subscriptionRef = _firestore
          .collection('adherents')
          .doc(adherentId)
          .collection('subscriptions')
          .doc();
      batch.set(subscriptionRef, {
        'startDate': Timestamp.fromDate(startDate),
        'endDate': Timestamp.fromDate(endDate),
        'subscriptionType': subscriptionType,
        'mois': mois,
        'groupIds': groupIds, // Stocker tous les groupIds dans une liste
        'createdAt': Timestamp.now(),
      });

      await batch.commit();
    } catch (e) {
      throw Exception('Échec de l\'ajout de la subscription : $e');
    }
  }

Future<void> updateSubscription(String adherentId, String subscriptionId, Map<String, dynamic> subscriptionData) async {
  try {
    await _firestore
        .collection('adherents')
        .doc(adherentId)
        .collection('subscriptions')
        .doc(subscriptionId)
        .update({
      ...subscriptionData,
      'updatedAt': Timestamp.now(),
    });
  } catch (e) {
    print('Erreur lors de la mise à jour de la subscription : $e');
    throw Exception('Échec de la mise à jour de la subscription : $e');
  }
}


Future<List<Map<String, dynamic>>> getPhases() async {
  try {
    final snapshot = await FirebaseFirestore.instance.collection('phases').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'id': doc.id,
        'nom': data['nom'] as String? ?? 'Non spécifié',
        'competences': List<String>.from(data['competences'] ?? []),
        'coefficient': data['coefficient'] as int? ?? 1,
        'maxScore': data['maxScore'] as int? ?? 3,
      };
    }).toList();
  } catch (e) {
    print('Erreur lors du chargement des phases: $e');
    return [];
  }
}

Future<void> addPhase(Map<String, dynamic> phaseData) async {
  try {
    await FirebaseFirestore.instance.collection('phases').doc(phaseData['id']).set(phaseData);
  } catch (e) {
    print('Erreur lors de l\'ajout de la phase: $e');
    rethrow;
  }
}

Future<void> updatePhase(String phaseId, Map<String, dynamic> phaseData) async {
  try {
    await FirebaseFirestore.instance.collection('phases').doc(phaseId).update(phaseData);
  } catch (e) {
    print('Erreur lors de la mise à jour de la phase: $e');
    rethrow;
  }
}

Future<void> deletePhase(String phaseId) async {
  try {
    await FirebaseFirestore.instance.collection('phases').doc(phaseId).delete();
  } catch (e) {
    print('Erreur lors de la suppression de la phase: $e');
    rethrow;
  }
}



// /// Récupérer les adhérents par groupeId (optimisé avec collectionGroup)
  Future<List<Map<String, dynamic>>> getAdherentsByGroupeId(String groupeId) async {
    try {
      final subscriptionsSnapshot = await _firestore
          .collectionGroup('subscriptions')
          .where('groupIds', arrayContains: groupeId)
          .get();

      List<Map<String, dynamic>> adherents = [];
      Set<String> processedAdherentIds = {};

      for (var subscriptionDoc in subscriptionsSnapshot.docs) {
        final subscriptionData = subscriptionDoc.data();
        final adherentId = subscriptionDoc.reference.parent.parent?.id;

        if (adherentId == null || processedAdherentIds.contains(adherentId)) continue;

        final adherentDoc = await _firestore.collection('adherents').doc(adherentId).get();
        if (adherentDoc.exists) {
          adherents.add({
            ...adherentDoc.data() as Map<String, dynamic>,
            'id': adherentId,
            'subscriptions': subscriptionData,
          });
          processedAdherentIds.add(adherentId);
        }
      }

      return adherents;
    } catch (e) {
      print('Erreur lors de la récupération des adhérents par groupeId: $e');
      throw Exception('Échec de la récupération des adhérents par groupeId: $e');
    }
  }

// Ajoutez ces méthodes optimisées à votre classe DbService

/// Récupérer les adhérents par groupeId (version optimisée avec pagination)
Future<Map<String, dynamic>> getAdherentsByGroupeIdPaginated(
  String groupeId, {
  int page = 1,
  int limit = 20,
  String? searchQuery,
}) async {
  try {
    // Première étape: récupérer tous les IDs des adhérents du groupe
    final subscriptionsSnapshot = await _firestore
        .collectionGroup('subscriptions')
        .where('groupIds', arrayContains: groupeId)
        .get();

    Set<String> adherentIds = {};
    Map<String, Map<String, dynamic>> subscriptionsMap = {};

    // Collecter les IDs des adhérents et leurs données de subscription
    for (var subscriptionDoc in subscriptionsSnapshot.docs) {
      final subscriptionData = subscriptionDoc.data();
      final adherentId = subscriptionDoc.reference.parent.parent?.id;
      
      if (adherentId != null) {
        adherentIds.add(adherentId);
        subscriptionsMap[adherentId] = subscriptionData;
      }
    }

    if (adherentIds.isEmpty) {
      return {
        'adherents': <Map<String, dynamic>>[],
        'totalCount': 0,
        'currentPage': page,
        'totalPages': 0,
        'hasMore': false,
      };
    }

    // Deuxième étape: récupérer les données des adhérents par batch
    List<Map<String, dynamic>> allAdherents = [];
    List<String> adherentIdsList = adherentIds.toList();
    
    // Firestore limite les requêtes "in" à 10 éléments, donc on fait des batches
    for (int i = 0; i < adherentIdsList.length; i += 10) {
      final batch = adherentIdsList.skip(i).take(10).toList();
      
      final adherentsSnapshot = await _firestore
          .collection('adherents')
          .where(FieldPath.documentId, whereIn: batch)
          .get();

      for (var adherentDoc in adherentsSnapshot.docs) {
        if (adherentDoc.exists) {
          final adherentData = adherentDoc.data();
          final adherentId = adherentDoc.id;
          
          // Appliquer la recherche côté client si nécessaire
          if (searchQuery != null && searchQuery.isNotEmpty) {
            final searchLower = searchQuery.toLowerCase();
            final nom = (adherentData['nom'] ?? '').toLowerCase();
            final prenom = (adherentData['prenom'] ?? '').toLowerCase();
            final matricule = (adherentData['matricule'] ?? '').toLowerCase();
            final telephone = (adherentData['telephone'] ?? '').toLowerCase();
            
            if (!nom.contains(searchLower) &&
                !prenom.contains(searchLower) &&
                !matricule.contains(searchLower) &&
                !telephone.contains(searchLower) &&
                !'$prenom $nom'.contains(searchLower)) {
              continue;
            }
          }

          allAdherents.add({
            ...adherentData,
            'id': adherentId,
            'subscriptions': subscriptionsMap[adherentId],
          });
        }
      }
    }

    // Tri par nom
    allAdherents.sort((a, b) {
      final aName = '${a['prenom'] ?? ''} ${a['nom'] ?? ''}'.toLowerCase();
      final bName = '${b['prenom'] ?? ''} ${b['nom'] ?? ''}'.toLowerCase();
      return aName.compareTo(bName);
    });

    final totalCount = allAdherents.length;
    final totalPages = (totalCount / limit).ceil();
    final startIndex = (page - 1) * limit;
    final endIndex = (startIndex + limit).clamp(0, totalCount);
    
    final paginatedAdherents = startIndex < totalCount 
        ? allAdherents.sublist(startIndex, endIndex)
        : <Map<String, dynamic>>[];

    return {
      'adherents': paginatedAdherents,
      'totalCount': totalCount,
      'currentPage': page,
      'totalPages': totalPages,
      'hasMore': page * limit < totalCount,
    };
  } catch (e) {
    print('Erreur lors de la récupération des adhérents paginés: $e');
    throw Exception('Échec de la récupération des adhérents: $e');
  }
}

/// Version optimisée de la méthode originale avec cache simple
Future<List<Map<String, dynamic>>> getAdherentsByGroupeIdOptimized(String groupeId) async {
  try {
    // Cache simple pour éviter les requêtes répétées
    final cacheKey = 'adherents_$groupeId';
    
    // Première étape: récupérer les subscriptions
    final subscriptionsSnapshot = await _firestore
        .collectionGroup('subscriptions')
        .where('groupIds', arrayContains: groupeId)
        .get();

    if (subscriptionsSnapshot.docs.isEmpty) {
      return [];
    }

    List<Map<String, dynamic>> adherents = [];
    Set<String> processedAdherentIds = {};
    Map<String, Map<String, dynamic>> subscriptionsMap = {};

    // Collecter les données de subscription et les IDs
    for (var subscriptionDoc in subscriptionsSnapshot.docs) {
      final subscriptionData = subscriptionDoc.data();
      final adherentId = subscriptionDoc.reference.parent.parent?.id;

      if (adherentId != null && !processedAdherentIds.contains(adherentId)) {
        subscriptionsMap[adherentId] = subscriptionData;
        processedAdherentIds.add(adherentId);
      }
    }

    // Récupérer les adhérents par batches pour optimiser les requêtes
    List<String> adherentIds = processedAdherentIds.toList();
    
    for (int i = 0; i < adherentIds.length; i += 10) {
      final batch = adherentIds.skip(i).take(10).toList();
      
      final adherentsSnapshot = await _firestore
          .collection('adherents')
          .where(FieldPath.documentId, whereIn: batch)
          .get();

      for (var adherentDoc in adherentsSnapshot.docs) {
        if (adherentDoc.exists) {
          final adherentId = adherentDoc.id;
          adherents.add({
            ...adherentDoc.data() as Map<String, dynamic>,
            'id': adherentId,
            'subscriptions': subscriptionsMap[adherentId],
          });
        }
      }
    }

    // Tri par nom
    adherents.sort((a, b) {
      final aName = '${a['prenom'] ?? ''} ${a['nom'] ?? ''}'.toLowerCase();
      final bName = '${b['prenom'] ?? ''} ${b['nom'] ?? ''}'.toLowerCase();
      return aName.compareTo(bName);
    });

    return adherents;
  } catch (e) {
    print('Erreur lors de la récupération des adhérents optimisée: $e');
    throw Exception('Échec de la récupération des adhérents: $e');
  }
}

/// Compter rapidement le nombre d'adhérents d'un groupe
Future<int> countAdherentsByGroupeId(String groupeId) async {
  try {
    final subscriptionsSnapshot = await _firestore
        .collectionGroup('subscriptions')
        .where('groupIds', arrayContains: groupeId)
        .get();

    Set<String> uniqueAdherentIds = {};
    for (var doc in subscriptionsSnapshot.docs) {
      final adherentId = doc.reference.parent.parent?.id;
      if (adherentId != null) {
        uniqueAdherentIds.add(adherentId);
      }
    }

    return uniqueAdherentIds.length;
  } catch (e) {
    print('Erreur lors du comptage des adhérents: $e');
    return 0;
  }
}

/// Rechercher des adhérents dans un groupe spécifique
Future<List<Map<String, dynamic>>> searchAdherentsInGroupe(
  String groupeId,
  String searchQuery, {
  int limit = 20,
}) async {
  try {
    if (searchQuery.trim().isEmpty) {
      return await getAdherentsByGroupeIdOptimized(groupeId);
    }

    // Utiliser la méthode paginée avec recherche
    final result = await getAdherentsByGroupeIdPaginated(
      groupeId,
      page: 1,
      limit: limit,
      searchQuery: searchQuery,
    );

    return List<Map<String, dynamic>>.from(result['adherents']);
  } catch (e) {
    print('Erreur lors de la recherche d\'adhérents: $e');
    throw Exception('Échec de la recherche: $e');
  }
}

/// Récupérer les statistiques d'un groupe (optimisé)
Future<Map<String, dynamic>> getGroupeStatistics(String groupeId) async {
  try {
    final adherents = await getAdherentsByGroupeIdOptimized(groupeId);
    
    int activeCount = 0;
    int expiredCount = 0;
    
    for (var adherent in adherents) {
      final subscription = adherent['subscriptions'];
      if (subscription != null && subscription['endDate'] != null) {
        final endDate = subscription['endDate'] is DateTime
            ? subscription['endDate'] as DateTime
            : (subscription['endDate'].toDate() as DateTime);
        
        if (endDate.isAfter(DateTime.now())) {
          activeCount++;
        } else {
          expiredCount++;
        }
      } else {
        expiredCount++;
      }
    }
    
    return {
      'totalAdherents': adherents.length,
      'activeAdherents': activeCount,
      'expiredAdherents': expiredCount,
      'activePercentage': adherents.isEmpty ? 0.0 : (activeCount / adherents.length * 100),
    };
  } catch (e) {
    print('Erreur lors de la récupération des statistiques: $e');
    return {
      'totalAdherents': 0,
      'activeAdherents': 0,
      'expiredAdherents': 0,
      'activePercentage': 0.0,
    };
  }
}

}